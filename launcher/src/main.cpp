// TsukiyomiLauncher/src/main.cpp
// tsukiyomi · Hassle Online · @CUMBOL_BLACTI
// Русское меню, скрытый бэкенд (гитхаб/пути не показываются), запуск игры через
// её лаунчер. Чит тянется и проверяется из GitHub, ставится в ue4ss/Mods.
#include <windows.h>
#include <string>
#include <vector>
#include <iostream>
#include <fstream>
#include <filesystem>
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
struct Ini { std::string gamePath, token; };
static Ini readIni(const fs::path& dir) {
    Ini ini; std::ifstream f(dir / "launcher.ini"); if (!f) return ini;
    std::string ln;
    while (std::getline(f, ln)) {
        size_t eq = ln.find('='); if (eq == std::string::npos) continue;
        std::string k = trim(ln.substr(0, eq)), v = trim(ln.substr(eq + 1));
        if (k == "game_path") ini.gamePath = v;
        else if (k == "github_token") ini.token = v;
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

// ---- вход по ключу ---------------------------------------------------------
static bool licenseGate(const gh::Client& client, const std::string& hwid) {
    rule("лицензия");
    status("hwid", hwid, theme::accent2, "#");

    std::string saved = lic::recall();
    if (!saved.empty()) {
        status("вход", "найден сохранённый ключ, проверяю...", theme::muted, "·");
        lic::Result r = lic::validate(client, saved, hwid);
        if (r.good()) { status("вход", "с возвращением", theme::ok, "✔"); return true; }
        if (r.outcome == lic::Outcome::WrongMachine || r.outcome == lic::Outcome::UnknownKey) {
            lic::forget();
            status("вход", "сохранённый ключ отклонён, введи новый", theme::warn, "!");
        } else {
            status("вход", "не удалось проверить сохранённый ключ", theme::warn, "!");
        }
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
                status("hwid", "для сброса отправь продавцу этот HWID: " + hwid, theme::muted, "·");
                break;
            case lic::Outcome::UnknownKey:
                status("вход", "ключ не найден, проверь написание", theme::err, "✖");
                break;
            case lic::Outcome::NoWriteToken:
                status("вход", "ключ верный, но регистрация в этой сборке отключена", theme::err, "✖");
                break;
            case lic::Outcome::NetError:
                status("вход", "ошибка соединения, попробуй ещё раз", theme::warn, "!");
                break;
        }
    }
    status("вход", "слишком много попыток", theme::err, "✖");
    return false;
}

// ---- установка чита (пути и источник не показываем) ------------------------
static bool doInstall(const gh::Client& client, const detect::Result& game) {
    rule("установка");
    std::string manPath = std::string(kRepoPayloadPrefix) + "/" + kManifestName;
    std::string manText, manSha, err; int st = 0;
    status("чит", "получение данных...", theme::muted, "·");
    if (!client.getFile(manPath, manText, manSha, st, err)) {
        status("чит", "не удалось получить данные (" + std::to_string(st) + ")", theme::err, "✖");
        return false;
    }
    installer::Plan plan;
    if (!installer::parsePlan(manText, plan, err)) { status("чит", "ошибка данных", theme::err, "✖"); return false; }

    std::string prefix = std::string(kRepoPayloadPrefix) + "/" + plan.modRoot + "/";
    installer::Fetch fetch = [&](const std::string& rel, std::string& out, std::string& e) {
        std::string sha; int s = 0; return client.getFile(prefix + rel, out, sha, s, e);
    };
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
    status("установка", "чит установлен и проверен", theme::ok, "✔");
    return true;
}

// ---- запуск игры через её лаунчер ------------------------------------------
static void launchGame(const detect::Result& game) {
    if (kAutoStartHelper) {
        fs::path bat = game.modsDir / cfg::kModRoot / "Tools" / "StartVehHelper.bat";
        ShellExecuteW(nullptr, L"open", bat.wstring().c_str(), nullptr,
                      bat.parent_path().wstring().c_str(), SW_HIDE);
    }
    std::string appid = detect::steamAppId(game);
    HINSTANCE h = (HINSTANCE)31;
    if (!appid.empty()) {
        std::string url = "steam://rungameid/" + appid;
        std::wstring w(url.begin(), url.end());
        h = ShellExecuteW(nullptr, L"open", w.c_str(), nullptr, nullptr, SW_SHOWNORMAL);
    } else {
        fs::path L = detect::launcherExe(game);
        if (L.empty()) L = game.exePath; // запасной вариант
        h = ShellExecuteW(nullptr, L"open", L.wstring().c_str(), nullptr,
                          L.parent_path().wstring().c_str(), SW_SHOWNORMAL);
    }
    if ((INT_PTR)h > 32) status("игра", "лаунчер игры запущен", theme::ok, "✔");
    else                 status("игра", "не удалось запустить лаунчер (запусти игру вручную)", theme::warn, "!");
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

    // вход
    std::string hw = hwid::get();
    if (!licenseGate(client, hw)) {
        term::write("\n"); status("выход", "нет лицензии", theme::err, "✖");
        askLine("Нажми Enter, чтобы закрыть.", theme::muted); return 1;
    }

    // поиск игры (путь не показываем)
    rule("игра");
    detect::Result game;
    if (!argPath.empty()) detect::acceptExe(fs::path(argPath), game, "override");
    else if (!ini.gamePath.empty()) detect::acceptExe(fs::path(ini.gamePath), game, "ini");
    if (!game.found) {
        status("поиск", "ищу игру на компьютере...", theme::muted, "·");
        game = detect::locate(kAutoDeepScan);
    }
    while (!game.found) {
        std::string p = askLine("Игра не найдена. Укажи путь к " + std::string(kBuildExe) + " (пусто — выход):", theme::accent);
        if (p.empty()) { status("выход", "игра не найдена", theme::err, "✖"); askLine("Нажми Enter, чтобы закрыть.", theme::muted); return 2; }
        if (!detect::acceptExe(fs::path(p), game, "manual")) status("игра", "это не " + std::string(kBuildExe), theme::warn, "!");
    }
    status("игра", "игра найдена", theme::ok, "✔");
    if (!game.sizeMatches) status("версия", "сборка игры отличается от проверенной — оффсеты могут не подойти", theme::warn, "!");
    if (!game.ue4ssPresent) status("ue4ss", "UE4SS не найден — поставь его в игру", theme::warn, "!");

    // меню
    for (;;) {
        rule("меню");
        term::write("  "); term::line(term::fg(theme::accent).append("[1]").append(term::reset()) + " Установить / обновить чит", theme::text);
        term::write("  "); term::line(term::fg(theme::accent).append("[2]").append(term::reset()) + " Запустить игру", theme::text);
        term::write("  "); term::line(term::fg(theme::accent).append("[0]").append(term::reset()) + " Выход", theme::text);
        std::string c = askLine("Выбор:", theme::accent2);
        if (c == "1") {
            doInstall(client, game);
        } else if (c == "2") {
            rule("запуск");
            launchGame(game);
            status("готово", "в игре: R — починить авто (1000 HP), меню — остальное", theme::accent, "›");
        } else if (c == "0" || c == "q" || c == "exit" || c == "выход") {
            break;
        } else {
            status("меню", "введи 1, 2 или 0", theme::muted, "·");
        }
    }

    term::write("\n"); term::write("  "); term::line(std::string(kOwner), theme::muted);
    return 0;
}
