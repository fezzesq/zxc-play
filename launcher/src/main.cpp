// TsukiyomiLauncher/src/main.cpp
// tsukiyomi · Hassle Online · @CUMBOL_BLACTI
// Русское меню. Проверяет, скачан ли чит. Держит heartbeat: чит работает только
// пока лаунчер включён. Гитхаб/пути скрыты. Запуск игры через её лаунчер.
#include <windows.h>
#include <string>
#include <vector>
#include <iostream>
#include <fstream>
#include <filesystem>
#include <ctime>
#include "config.hpp"
#include "term.hpp"
#include "icon.hpp"
#include "sha256.hpp"
#include "json_min.hpp"
#include "http.hpp"
#include "base64.hpp"
#include "hwid.hpp"
#include "github.hpp"
#include "license.hpp"
#include "detect.hpp"
#include "installer.hpp"

namespace fs = std::filesystem;
using namespace cfg;

static fs::path exeDir() {
    wchar_t buf[MAX_PATH]; DWORD n = GetModuleFileNameW(nullptr, buf, MAX_PATH);
    return fs::path(std::wstring(buf, n)).parent_path();
}
static std::string trim(const std::string& s) {
    size_t a = s.find_first_not_of(" \t\r\n\"");
    size_t b = s.find_last_not_of(" \t\r\n\"");
    return (a == std::string::npos) ? std::string() : s.substr(a, b - a + 1);
}
struct Ini { std::string gamePath, token, launcherPath; };
static Ini readIni(const fs::path& dir) {
    Ini ini; std::ifstream f(dir / "launcher.ini"); if (!f) return ini;
    std::string ln;
    while (std::getline(f, ln)) {
        size_t eq = ln.find('='); if (eq == std::string::npos) continue;
        std::string k = trim(ln.substr(0, eq)), v = trim(ln.substr(eq + 1));
        if (k == "game_path") ini.gamePath = v;
        else if (k == "github_token") ini.token = v;
        else if (k == "launcher_path") ini.launcherPath = v;
    }
    return ini;
}

static void rule(const std::string& label) {
    int cols = 100, rows = 30; term::getSize(cols, rows);
    int w = cols > 90 ? 86 : cols - 6;
    std::string bar = "── " + label + " ";
    for (int i = (int)bar.size(); i < w; ++i) bar += "─";
    term::write("  "); term::line(bar, theme::border);
}
static void status(const std::string& tag, const std::string& msg, term::RGB c, const char* glyph) {
    term::write("  ");
    term::write(term::fg(c) + std::string(glyph) + " " + term::reset());
    term::write(term::fg(theme::muted) + "[" + tag + "] " + term::reset());
    term::line(msg, theme::text);
}
static std::string askLine(const std::string& prompt, term::RGB c) {
    term::write("  " + term::fg(c) + "» " + term::reset() + term::fg(theme::text) + prompt + " " + term::reset());
    term::showCursor(); std::string s; std::getline(std::cin, s); term::hideCursor();
    return trim(s);
}

static void splash() {
    term::sakuraRain(36, 24);
    term::clear();
    icon::animate(8, 2, 30, 45);
    term::gotoxy(1, icon::kIconH + 3);
    static const char* big[] = {
        "  ████████ ███████ ██    ██ ██  ██ ██ ██    ██  ██████  ███  ███ ██",
        "     ██    ██      ██    ██ ████  ██  ██  ██  ██    ██ ████████ ██",
        "     ██    ███████ ██    ██ ████  ██   ████   ██    ██ ██ ██ ██ ██",
        "     ██         ██ ██    ██ ██ █  ██    ██    ██    ██ ██    ██ ██",
        "     ██    ███████  ██████  ██  █ ██    ██     ██████  ██    ██ ██",
    };
    int n = (int)(sizeof(big) / sizeof(big[0]));
    for (int i = 0; i < n; ++i)
        term::line(big[i], term::mix(theme::accent, theme::accent2, n > 1 ? (double)i / (n - 1) : 0.0), true);
    term::write("  ");
    term::typewrite(std::string(kTagline) + "  ·  " + kOwner, theme::muted, 6);
    term::write("\n");
}

static bool licenseGate(const gh::Client& client, const std::string& hwid) {
    rule("лицензия");
    status("hwid", hwid, theme::accent2, "#");
    std::string saved = lic::recall();
    if (!saved.empty()) {
        status("вход", "найден сохранённый ключ, проверяю...", theme::muted, "·");
        lic::Result r = lic::validate(client, saved, hwid);
        if (r.good()) { status("вход", "с возвращением", theme::ok, "✔"); return true; }
        if (r.outcome == lic::Outcome::WrongMachine || r.outcome == lic::Outcome::UnknownKey) {
            lic::forget(); status("вход", "сохранённый ключ отклонён, введи новый", theme::warn, "!");
        } else status("вход", "не удалось проверить сохранённый ключ", theme::warn, "!");
    }
    for (int tries = 0; tries < 5; ++tries) {
        std::string key = askLine("Введите ключ лицензии (пусто — выход):", theme::accent);
        if (key.empty()) return false;
        status("проверка", "соединение...", theme::muted, "·");
        lic::Result r = lic::validate(client, key, hwid);
        switch (r.outcome) {
            case lic::Outcome::Ok:
            case lic::Outcome::BoundNow:
                lic::remember(key);
                status("вход", (r.outcome == lic::Outcome::BoundNow ? "ключ привязан к этому ПК" : "ключ принят")
                       + std::string(", вход сохранён"), theme::ok, "✔");
                return true;
            case lic::Outcome::WrongMachine:
                status("вход", "ключ уже привязан к другому ПК", theme::err, "✖");
                status("hwid", "для сброса отправь продавцу этот HWID: " + hwid, theme::muted, "·"); break;
            case lic::Outcome::UnknownKey:
                status("вход", "ключ не найден, проверь написание", theme::err, "✖"); break;
            case lic::Outcome::NoWriteToken:
                status("вход", "ключ верный, но регистрация в этой сборке отключена", theme::err, "✖"); break;
            case lic::Outcome::NetError:
                status("вход", "ошибка соединения, попробуй ещё раз", theme::warn, "!"); break;
        }
    }
    status("вход", "слишком много попыток", theme::err, "✖");
    return false;
}

// Качает чит из GitHub и ставит в Mods (источник/пути не показываем).
static bool doInstall(const gh::Client& client, const detect::Result& game, const installer::Plan& plan) {
    rule("установка");
    std::string prefix = std::string(kRepoPayloadPrefix) + "/" + plan.modRoot + "/";
    installer::Fetch fetch = [&](const std::string& rel, std::string& out, std::string& e) {
        std::string sha; int s = 0; return client.getFile(prefix + rel, out, sha, s, e);
    };
    std::string err;
    auto report = [&](size_t i, size_t n, const std::string&, const char* phase) {
        term::progress("Загрузка чита", (double)i / (double)n, 28, theme::accent, theme::border,
                       std::to_string(i) + "/" + std::to_string(n));
        if (i == n && phase == std::string("done")) term::write("\n");
    };
    if (!installer::install(plan, game.modsDir, fetch, report, err)) {
        term::write("\r"); term::clearLine();
        status("установка", "ошибка загрузки, попробуй ещё раз", theme::err, "✖");
        return false;
    }
    term::write("\r"); term::clearLine();
    status("установка", "чит скачан, проверен и установлен", theme::ok, "✔");
    return true;
}

// Ждём, пока игровой лаунчер поднимет процесс игры (с возможностью пропустить).
static bool waitForGame() {
    status("ожидание", "жду, пока лаунчер запустит игру (любая клавиша — пропустить)", theme::muted, "·");
    int spin = 0;
    for (int t = 0; t < 600; ++t) {
        if (detect::processRunning(kShippingProc)) { term::write("\r"); term::clearLine(); return true; }
        term::write("\r  " + term::fg(theme::accent) + term::spinner(spin++) + " " + term::reset()
                    + term::fg(theme::muted) + "ожидание запуска игры..." + term::reset());
        bool skip = false;
        for (int i = 0; i < 10; ++i) { if (term::keyPressed()) { skip = true; break; } Sleep(100); }
        if (skip) break;
    }
    term::write("\r"); term::clearLine();
    return detect::processRunning(kShippingProc);
}

// Запуск ИГРОВОГО ЛАУНЧЕРА (не самой игры), затем ожидание запуска игры.
static void launchGame(const detect::Result& game, const std::string& iniLauncher) {
    if (kAutoStartHelper) {
        fs::path bat = game.modsDir / cfg::kModRoot / "Tools" / "StartVehHelper.bat";
        ShellExecuteW(nullptr, L"open", bat.wstring().c_str(), nullptr,
                      bat.parent_path().wstring().c_str(), SW_HIDE);
    }
    fs::path L;
    std::error_code ec;
    if (!iniLauncher.empty() && fs::exists(fs::path(iniLauncher), ec)) L = fs::path(iniLauncher);
    if (L.empty()) { status("лаунчер", "ищу лаунчер игры...", theme::muted, "·"); L = detect::findGameLauncher(game); }
    if (L.empty()) {                       // запасные варианты
        fs::path alt = detect::launcherExe(game);
        L = alt.empty() ? game.exePath : alt;
    }
    HINSTANCE h = ShellExecuteW(nullptr, L"open", L.wstring().c_str(), nullptr,
                                L.parent_path().wstring().c_str(), SW_SHOWNORMAL);
    if ((INT_PTR)h > 32) status("лаунчер", "лаунчер игры запущен", theme::ok, "✔");
    else                 status("лаунчер", "не удалось запустить лаунчер игры", theme::warn, "!");

    if (waitForGame()) status("игра", "игра запущена", theme::ok, "✔");
    else               status("игра", "игра не обнаружена — продолжаю, запусти её вручную", theme::warn, "!");
}

// Резидентный heartbeat: пока крутится — чит активен. Выход по любой клавише.
static void guardLoop(const detect::Result& game) {
    fs::path beat = game.modsDir / cfg::kModRoot / "launcher.beat";
    status("защита", "чит активен — НЕ закрывай лаунчер, иначе чит выключится", theme::ok, "✔");
    status("стоп", "нажми любую клавишу, чтобы остановить чит и вернуться в меню", theme::muted, "·");
    unsigned long long n = 0; int spin = 0;
    for (;;) {
        { std::ofstream f(beat, std::ios::binary | std::ios::trunc); if (f) f << (++n); }
        term::write("\r  " + term::fg(theme::accent) + term::spinner(spin++) + " " + term::reset()
                    + term::fg(theme::muted) + "heartbeat " + std::to_string(n) + term::reset());
        bool stop = false;
        for (int i = 0; i < 10; ++i) { if (term::keyPressed()) { stop = true; break; } Sleep(100); }
        if (stop) break;
    }
    std::error_code ec; fs::remove(beat, ec);
    term::write("\r"); term::clearLine();
    status("защита", "остановлено — чит выключится в игре через ~6 сек", theme::warn, "!");
}

static const char* stateText(installer::State s) {
    switch (s) {
        case installer::State::UpToDate: return "установлен и актуален";
        case installer::State::Outdated: return "требует обновления";
        default:                         return "не установлен";
    }
}

int main(int argc, char** argv) {
    term::Guard guard;
    term::hideCursor();
    fs::path here = exeDir();
    Ini ini = readIni(here);
    std::string argPath;
    for (int i = 1; i < argc; ++i) { std::string a = argv[i]; if (a == "--path" && i + 1 < argc) argPath = argv[++i]; }

    splash();

    gh::Client client;
    client.owner = kGhOwner; client.repo = kGhRepo; client.branch = kGhBranch;
    client.token = !ini.token.empty() ? ini.token : lic::writeToken();

    std::string hw = hwid::get();
    if (!licenseGate(client, hw)) {
        term::write("\n"); status("выход", "нет лицензии", theme::err, "✖");
        askLine("Нажми Enter, чтобы закрыть.", theme::muted); return 1;
    }

    rule("игра");
    detect::Result game;
    if (!argPath.empty()) detect::acceptExe(fs::path(argPath), game, "override");
    else if (!ini.gamePath.empty()) detect::acceptExe(fs::path(ini.gamePath), game, "ini");
    if (!game.found) { status("поиск", "ищу игру на компьютере...", theme::muted, "·"); game = detect::locate(kAutoDeepScan); }
    while (!game.found) {
        std::string p = askLine("Игра не найдена. Укажи путь к " + std::string(kBuildExe) + " (пусто — выход):", theme::accent);
        if (p.empty()) { status("выход", "игра не найдена", theme::err, "✖"); askLine("Нажми Enter, чтобы закрыть.", theme::muted); return 2; }
        if (!detect::acceptExe(fs::path(p), game, "manual")) status("игра", "это не " + std::string(kBuildExe), theme::warn, "!");
    }
    status("игра", "игра найдена", theme::ok, "✔");
    if (!game.sizeMatches) status("версия", "сборка игры отличается от проверенной — оффсеты могут не подойти", theme::warn, "!");
    if (!game.ue4ssPresent) status("ue4ss", "UE4SS не найден — поставь его в игру", theme::warn, "!");

    // Манифест один раз -> план + проверка «скачан ли чит».
    installer::Plan plan; bool havePlan = false; installer::State state = installer::State::Missing;
    {
        std::string manPath = std::string(kRepoPayloadPrefix) + "/" + kManifestName;
        std::string manText, manSha, err; int st = 0;
        if (client.getFile(manPath, manText, manSha, st, err) && installer::parsePlan(manText, plan, err)) {
            havePlan = true;
            state = installer::checkState(plan, game.modsDir);
        } else {
            status("чит", "не удалось получить данные о ките (" + std::to_string(st) + ")", theme::err, "✖");
        }
    }

    for (;;) {
        rule("меню");
        term::write("  "); term::line("[чит] " + std::string(stateText(state)),
                     state == installer::State::UpToDate ? theme::ok : theme::warn, false);
        const char* lbl1 = (state == installer::State::UpToDate) ? " Переустановить чит"
                         : (state == installer::State::Outdated) ? " Обновить чит" : " Установить чит";
        term::write("  "); term::line(term::fg(theme::accent).append("[1]").append(term::reset()) + lbl1, theme::text);
        term::write("  "); term::line(term::fg(theme::accent).append("[2]").append(term::reset()) + " Запустить игру + активировать чит", theme::text);
        term::write("  "); term::line(term::fg(theme::accent).append("[0]").append(term::reset()) + " Выход", theme::text);
        term::write("  "); term::line(term::fg(theme::muted).append("/reload").append(term::reset()) + " — перезагрузить чит в игре", theme::muted);
        std::string c = askLine("Выбор:", theme::accent2);

        if (c == "1") {
            if (!havePlan) { status("чит", "нет данных о ките, проверь интернет", theme::err, "✖"); continue; }
            if (doInstall(client, game, plan)) state = installer::checkState(plan, game.modsDir);
        } else if (c == "2") {
            if (!havePlan) { status("чит", "нет данных о ките, проверь интернет", theme::err, "✖"); continue; }
            if (state != installer::State::UpToDate) {
                status("чит", "чит ещё не установлен — ставлю...", theme::warn, "!");
                if (!doInstall(client, game, plan)) continue;
                state = installer::checkState(plan, game.modsDir);
            }
            rule("запуск");
            launchGame(game, ini.launcherPath);
            guardLoop(game);
        } else if (c == "/reload" || c == "reload" || c == "/r") {
            std::error_code ec2;
            fs::path flag = game.modsDir / cfg::kModRoot / "reload.flag";
            std::ofstream f(flag, std::ios::binary | std::ios::trunc);
            if (f) { f << "1"; f.close(); status("reload", "команда отправлена — чит перезагрузится в игре", theme::ok, "✔"); }
            else    status("reload", "не удалось записать (мод не установлен?)", theme::warn, "!");
        } else if (c == "0" || c == "q" || c == "exit" || c == "выход") {
            break;
        } else {
            status("меню", "введи 1, 2 или 0", theme::muted, "·");
        }
    }

    term::write("\n"); term::write("  "); term::line(std::string(kOwner), theme::muted);
    return 0;
}
