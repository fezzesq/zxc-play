#!/usr/bin/env python3
# server.py — ключ-сервер nova loader.
#
# Чинит ровно то, на что сам жаловался: раньше SECRET и зашифрованный
# payload лежали ВНУТРИ exe — кто угодно с IDA/x64dbg мог дойти до
# расшифровки в памяти и вытащить чит статически, без единого запроса
# к серверу. Теперь exe не содержит НИ ключа подписи, НИ чита: launcher
# шлёт {key, hwid} сюда по HTTPS, сервер сам решает валиден ли ключ
# (БД, не офлайн-подпись — можно отозвать/сбросить HWID в любой момент
# без переиздания exe) и ТОЛЬКО если всё ок отдаёт payload.lua.
#
# Это не делает чит "невзламываемым" — с валидным ключом кто-то всё
# равно может задампить payload из памяти launcher'а ПОСЛЕ получения
# ответа (это верно для любой защиты, не только твоей). Но:
#   - больше нет статического секрета/чита в exe для оффлайн-анализа
#   - ключ можно отозвать/перепривязать МГНОВЕННО, не трогая exe
#   - сам чит (payload.lua) обновляется на сервере — все клиенты сразу
#     получают новую версию, старый exe переиздавать не нужно
#
# ОБЯЗАТЕЛЬНО держать это за HTTPS в проде (сюда летит ключ + HWID).
# Запуск за TLS: поставь NOVA_SSL_CERT/NOVA_SSL_KEY (см. низ файла),
# либо держи этот Flask за nginx/caddy с реальным сертификатом и слушай
# тут только на 127.0.0.1.
#
# pip install flask
# ADMIN-ключ берётся из переменной окружения NOVA_ADMIN_KEY (обязательна).

import os
import sqlite3
import secrets
import time
import base64
import sys
from flask import Flask, request, Response

DB_PATH = os.environ.get('NOVA_DB', 'nova_keys.db')
PAYLOAD_PATH = os.environ.get('NOVA_PAYLOAD', 'payload.lua')
ADMIN_KEY = os.environ.get('NOVA_ADMIN_KEY')

if not ADMIN_KEY:
    print("ОШИБКА: задай переменную окружения NOVA_ADMIN_KEY (любая длинная случайная строка).")
    print("пример: export NOVA_ADMIN_KEY=$(python3 -c \"import secrets;print(secrets.token_hex(24))\")")
    sys.exit(1)

DURATIONS = {'14': 14 * 86400, '30': 30 * 86400, '90': 90 * 86400, 'forever': None}

app = Flask(__name__)


def db():
    conn = sqlite3.connect(DB_PATH)
    conn.execute('''CREATE TABLE IF NOT EXISTS keys (
        key TEXT PRIMARY KEY,
        duration TEXT NOT NULL,
        first_seen INTEGER,
        hwid TEXT,
        revoked INTEGER NOT NULL DEFAULT 0,
        created INTEGER NOT NULL
    )''')
    return conn


def require_admin():
    return request.headers.get('X-Admin-Key') == ADMIN_KEY


# -----------------------------------------------------------------
#  Клиентский эндпоинт — вызывает launcher.exe
# -----------------------------------------------------------------
@app.post('/activate')
def activate():
    key = (request.form.get('key') or '').strip()
    hwid = (request.form.get('hwid') or '').strip()
    if not key or not hwid:
        return Response("ERR\nнет ключа или hwid", mimetype='text/plain')

    conn = db()
    row = conn.execute('SELECT duration, first_seen, hwid, revoked FROM keys WHERE key=?', (key,)).fetchone()
    if row is None:
        conn.close()
        return Response("ERR\nключ не существует", mimetype='text/plain')

    duration, first_seen, stored_hwid, revoked = row
    if revoked:
        conn.close()
        return Response("ERR\nключ отозван", mimetype='text/plain')

    now = int(time.time())
    if first_seen is None:
        # первая активация — фиксируем время и железо
        conn.execute('UPDATE keys SET first_seen=?, hwid=? WHERE key=?', (now, hwid, key))
        conn.commit()
        first_seen = now
        stored_hwid = hwid
    elif stored_hwid != hwid:
        conn.close()
        return Response("ERR\nключ уже активирован на другой машине", mimetype='text/plain')

    conn.close()

    dur_seconds = DURATIONS.get(duration)
    if dur_seconds is not None and now > first_seen + dur_seconds:
        return Response("ERR\nсрок действия ключа истёк", mimetype='text/plain')

    if not os.path.isfile(PAYLOAD_PATH):
        return Response("ERR\npayload.lua не найден на сервере (это баг продавца, не покупателя)", mimetype='text/plain')
    with open(PAYLOAD_PATH, 'rb') as f:
        payload_b64 = base64.b64encode(f.read()).decode('ascii')
    return Response("OK\n" + payload_b64, mimetype='text/plain')


# -----------------------------------------------------------------
#  Админ-эндпоинты — только с заголовком X-Admin-Key
# -----------------------------------------------------------------
@app.post('/admin/create')
def admin_create():
    if not require_admin():
        return Response("ERR\nforbidden", status=403, mimetype='text/plain')
    duration = request.form.get('duration', '')
    if duration not in DURATIONS:
        return Response("ERR\nduration must be 14|30|90|forever", mimetype='text/plain')
    key = secrets.token_urlsafe(9).replace('_', 'a').replace('-', 'b')[:12].upper()
    conn = db()
    conn.execute('INSERT INTO keys (key, duration, created) VALUES (?, ?, ?)',
                 (key, duration, int(time.time())))
    conn.commit()
    conn.close()
    return Response(f"OK\n{key}", mimetype='text/plain')


@app.post('/admin/revoke')
def admin_revoke():
    if not require_admin():
        return Response("ERR\nforbidden", status=403, mimetype='text/plain')
    key = request.form.get('key', '')
    conn = db()
    conn.execute('UPDATE keys SET revoked=1 WHERE key=?', (key,))
    conn.commit()
    changed = conn.total_changes
    conn.close()
    return Response("OK\nrevoked" if changed else "ERR\nnot found", mimetype='text/plain')


@app.post('/admin/reset_hwid')
def admin_reset_hwid():
    if not require_admin():
        return Response("ERR\nforbidden", status=403, mimetype='text/plain')
    key = request.form.get('key', '')
    conn = db()
    conn.execute('UPDATE keys SET hwid=NULL, first_seen=NULL WHERE key=?', (key,))
    conn.commit()
    changed = conn.total_changes
    conn.close()
    # сброс first_seen тоже — иначе таймер 14/30/90 дней не перезапустится
    return Response("OK\nhwid+timer reset" if changed else "ERR\nnot found", mimetype='text/plain')


@app.get('/admin/list')
def admin_list():
    if not require_admin():
        return Response("ERR\nforbidden", status=403, mimetype='text/plain')
    conn = db()
    rows = conn.execute('SELECT key, duration, first_seen, hwid, revoked, created FROM keys ORDER BY created DESC').fetchall()
    conn.close()
    lines = ["OK"]
    for key, duration, first_seen, hwid, revoked, created in rows:
        status = 'revoked' if revoked else ('unused' if first_seen is None else 'activated')
        lines.append(f"{key}\t{duration}\t{status}\t{hwid or '-'}\t{first_seen or '-'}")
    return Response("\n".join(lines), mimetype='text/plain')


if __name__ == '__main__':
    host = os.environ.get('NOVA_HOST', '127.0.0.1')
    port = int(os.environ.get('NOVA_PORT', '8443'))
    cert = os.environ.get('NOVA_SSL_CERT')
    key_file = os.environ.get('NOVA_SSL_KEY')
    if cert and key_file:
        app.run(host=host, port=port, ssl_context=(cert, key_file))
    else:
        print("!!! ВНИМАНИЕ: запущено БЕЗ TLS. Ключи и HWID летят открытым текстом.")
        print("!!! Для прода — поставь NOVA_SSL_CERT/NOVA_SSL_KEY или держи за nginx/caddy.")
        app.run(host=host, port=port)
