// TsukiyomiLauncher/src/detect.hpp
// Locate the Hassle Online install, validate the build via PE SizeOfImage,
// derive the UE4SS Mods directory and report whether UE4SS is present.
#pragma once
#include <windows.h>
#include <tlhelp32.h>
#include <string>
#include <vector>
#include <filesystem>
#include <fstream>
#include <cstdint>
#include "config.hpp"

namespace detect {

namespace fs = std::filesystem;

struct Result {
    bool        found = false;
    fs::path    exePath;        // ...\Binaries\Win64\HassleOnline-Win64-Shipping.exe
    fs::path    win64Dir;       // ...\Binaries\Win64
    fs::path    modsDir;        // ...\Binaries\Win64\ue4ss\Mods
    uint32_t    sizeOfImage = 0;
    bool        sizeMatches = false;
    bool        ue4ssPresent = false;
    std::string ue4ssHint;      // what we saw (dll / folder)
    std::string source;         // how it was located (steam/scan/override)
};

// ---- registry --------------------------------------------------------------
inline bool regStr(HKEY root, const wchar_t* sub, const wchar_t* name, std::wstring& out) {
    HKEY h;
    if (RegOpenKeyExW(root, sub, 0, KEY_READ | KEY_WOW64_64KEY, &h) != ERROR_SUCCESS) {
        if (RegOpenKeyExW(root, sub, 0, KEY_READ | KEY_WOW64_32KEY, &h) != ERROR_SUCCESS)
            return false;
    }
    wchar_t buf[1024]; DWORD sz = sizeof(buf); DWORD type = 0;
    LONG r = RegQueryValueExW(h, name, nullptr, &type, (LPBYTE)buf, &sz);
    RegCloseKey(h);
    if (r != ERROR_SUCCESS || (type != REG_SZ && type != REG_EXPAND_SZ)) return false;
    out.assign(buf, wcsnlen(buf, 1024));
    return true;
}

// ---- PE SizeOfImage --------------------------------------------------------
inline bool readSizeOfImage(const fs::path& exe, uint32_t& outSize) {
    std::ifstream f(exe, std::ios::binary);
    if (!f) return false;
    uint8_t dos[64];
    f.read((char*)dos, sizeof(dos));
    if (!f || dos[0] != 'M' || dos[1] != 'Z') return false;
    uint32_t e_lfanew = dos[60] | (dos[61] << 8) | (dos[62] << 16) | (dos[63] << 24);
    f.seekg(e_lfanew, std::ios::beg);
    uint8_t pe[24];
    f.read((char*)pe, sizeof(pe)); // PE sig(4) + file header(20)
    if (!f || pe[0] != 'P' || pe[1] != 'E' || pe[2] != 0 || pe[3] != 0) return false;
    uint16_t magic = 0;
    f.read((char*)&magic, 2);
    if (!f) return false;
    // SizeOfImage lives at optional-header offset 56 for both PE32 and PE32+.
    f.seekg((std::streamoff)e_lfanew + 24 + 56, std::ios::beg);
    uint8_t s[4];
    f.read((char*)s, 4);
    if (!f) return false;
    outSize = s[0] | (s[1] << 8) | (s[2] << 16) | (s[3] << 24);
    return true;
}

// ---- Steam library discovery ----------------------------------------------
inline void collectSteamLibraries(std::vector<fs::path>& out) {
    std::wstring steamPath;
    if (!regStr(HKEY_CURRENT_USER, L"Software\\Valve\\Steam", L"SteamPath", steamPath))
        regStr(HKEY_LOCAL_MACHINE, L"SOFTWARE\\Valve\\Steam", L"InstallPath", steamPath);
    if (steamPath.empty()) return;
    fs::path steam = fs::path(steamPath);
    out.push_back(steam / "steamapps" / "common");

    fs::path vdf = steam / "steamapps" / "libraryfolders.vdf";
    std::ifstream f(vdf);
    if (!f) return;
    std::string content((std::istreambuf_iterator<char>(f)), std::istreambuf_iterator<char>());
    // Pull every  "path"   "X:\\..."  entry.
    size_t pos = 0;
    const std::string key = "\"path\"";
    while ((pos = content.find(key, pos)) != std::string::npos) {
        size_t q1 = content.find('"', pos + key.size());
        if (q1 == std::string::npos) break;
        size_t q2 = content.find('"', q1 + 1);
        if (q2 == std::string::npos) break;
        std::string raw = content.substr(q1 + 1, q2 - q1 - 1);
        std::string clean;
        for (size_t i = 0; i < raw.size(); ++i) {
            if (raw[i] == '\\' && i + 1 < raw.size() && raw[i + 1] == '\\') { clean += '\\'; ++i; }
            else clean += raw[i];
        }
        if (!clean.empty())
            out.push_back(fs::path(clean) / "steamapps" / "common");
        pos = q2 + 1;
    }
}

// Search `base` (bounded depth) for the target exe filename.
inline bool findExeUnder(const fs::path& base, int maxDepth, fs::path& out) {
    std::error_code ec;
    if (!fs::exists(base, ec)) return false;
    fs::recursive_directory_iterator it(base,
        fs::directory_options::skip_permission_denied, ec), end;
    for (; it != end; it.increment(ec)) {
        if (ec) { ec.clear(); continue; }
        if (it.depth() > maxDepth) { it.disable_recursion_pending(); continue; }
        if (!it->is_regular_file(ec)) continue;
        if (_stricmp(it->path().filename().string().c_str(), cfg::kBuildExe) == 0) {
            out = it->path();
            return true;
        }
    }
    return false;
}

// ---- UE4SS presence --------------------------------------------------------
inline void probeUe4ss(Result& r) {
    std::error_code ec;
    const char* dlls[] = { "ue4ss.dll", "UE4SS.dll", "dwmapi.dll", "xinput1_3.dll" };
    for (const char* d : dlls) {
        if (fs::exists(r.win64Dir / d, ec)) { r.ue4ssPresent = true; r.ue4ssHint = d; return; }
    }
    if (fs::exists(r.win64Dir / "ue4ss", ec)) { r.ue4ssPresent = true; r.ue4ssHint = "ue4ss/"; return; }
    r.ue4ssPresent = false;
    r.ue4ssHint = "not found";
}

inline void fillPaths(Result& r) {
    r.win64Dir = r.exePath.parent_path();
    r.modsDir  = r.win64Dir / "ue4ss" / "Mods";
    uint32_t sz = 0;
    if (readSizeOfImage(r.exePath, sz)) {
        r.sizeOfImage = sz;
        r.sizeMatches = (sz == cfg::kBuildSize);
    }
    probeUe4ss(r);
}

// Validate a user-supplied or discovered exe path.
inline bool acceptExe(const fs::path& exe, Result& r, const std::string& how) {
    std::error_code ec;
    if (!fs::is_regular_file(exe, ec)) return false;
    if (_stricmp(exe.filename().string().c_str(), cfg::kBuildExe) != 0) return false;
    r.found = true; r.exePath = exe; r.source = how;
    fillPaths(r);
    return true;
}

// Full automatic discovery. deepScan walks every fixed drive if Steam misses.
inline Result locate(bool deepScan) {
    Result r;
    std::vector<fs::path> commons;
    collectSteamLibraries(commons);
    for (const auto& c : commons) {
        fs::path exe;
        if (findExeUnder(c, 4, exe)) { acceptExe(exe, r, "steam"); return r; }
    }
    if (deepScan) {
        DWORD mask = GetLogicalDrives();
        for (int i = 0; i < 26; ++i) {
            if (!(mask & (1u << i))) continue;
            wchar_t root[4] = { (wchar_t)(L'A' + i), L':', L'\\', 0 };
            UINT t = GetDriveTypeW(root);
            if (t != DRIVE_FIXED) continue;
            fs::path exe;
            if (findExeUnder(fs::path(root), 6, exe)) { acceptExe(exe, r, "drive-scan"); return r; }
        }
    }
    return r;
}


// Steam app id from steam_appid.txt (next to the exe or in the game root).
inline std::string steamAppId(const Result& r) {
    std::error_code ec;
    fs::path proj = r.win64Dir.parent_path().parent_path();
    fs::path root = proj.parent_path();
    for (const fs::path& d : { r.win64Dir, proj, root }) {
        fs::path f = d / "steam_appid.txt";
        if (fs::exists(f, ec)) {
            std::ifstream in(f); std::string s; std::getline(in, s);
            std::string digits; for (char c : s) if (c >= '0' && c <= '9') digits += c;
            if (!digits.empty()) return digits;
        }
    }
    return "";
}

// The game's own launcher exe (not the Shipping binary): anti-cheat bootstrap or
// a root launcher. Empty if none found.
inline fs::path launcherExe(const Result& r) {
    std::error_code ec;
    fs::path win64 = r.win64Dir;
    fs::path proj  = win64.parent_path().parent_path();   // ...\HassleOnline
    fs::path root  = proj.parent_path();                  // ...\common\Hassle Online
    const char* names[] = {
        "start_protected_game.exe", "HassleOnline.exe", "Hassle Online.exe",
        "Launcher.exe", "launcher.exe"
    };
    for (const fs::path& base : { root, proj, win64 })
        for (const char* n : names) {
            fs::path f = base / n;
            if (fs::exists(f, ec) && _stricmp(f.filename().string().c_str(), cfg::kBuildExe) != 0)
                return f;
        }
    for (const fs::path& base : { root, proj }) {
        if (!fs::exists(base, ec)) continue;
        for (fs::directory_iterator it(base, ec), end; it != end; it.increment(ec)) {
            if (ec) break;
            if (!it->is_regular_file(ec)) continue;
            std::string fn = it->path().filename().string();
            std::string low = fn; for (auto& c : low) c = (char)std::tolower((unsigned char)c);
            if (low.size() > 4 && low.substr(low.size() - 4) == ".exe"
                && _stricmp(fn.c_str(), cfg::kBuildExe) != 0
                && (low.find("launch") != std::string::npos || low.find("protected") != std::string::npos))
                return it->path();
        }
    }
    return fs::path();
}


inline void killProcess(const std::string& exeName) {
    HANDLE snap = CreateToolhelp32Snapshot(TH32CS_SNAPPROCESS, 0);
    if (snap == INVALID_HANDLE_VALUE) return;
    PROCESSENTRY32W pe; pe.dwSize = sizeof(pe);
    if (Process32FirstW(snap, &pe)) {
        do {
            char name[260] = {0};
            WideCharToMultiByte(CP_UTF8, 0, pe.szExeFile, -1, name, sizeof(name), nullptr, nullptr);
            if (_stricmp(name, exeName.c_str()) == 0) {
                HANDLE h = OpenProcess(PROCESS_TERMINATE, FALSE, pe.th32ProcessID);
                if (h) { TerminateProcess(h, 0); CloseHandle(h); }
            }
        } while (Process32NextW(snap, &pe));
    }
    CloseHandle(snap);
}

// Is a process with this exe name currently running?
inline bool processRunning(const std::string& exeName) {
    HANDLE snap = CreateToolhelp32Snapshot(TH32CS_SNAPPROCESS, 0);
    if (snap == INVALID_HANDLE_VALUE) return false;
    PROCESSENTRY32W pe; pe.dwSize = sizeof(pe);
    bool found = false;
    if (Process32FirstW(snap, &pe)) {
        do {
            char name[260] = {0};
            WideCharToMultiByte(CP_UTF8, 0, pe.szExeFile, -1, name, sizeof(name), nullptr, nullptr);
            if (_stricmp(name, exeName.c_str()) == 0) { found = true; break; }
        } while (Process32NextW(snap, &pe));
    }
    CloseHandle(snap);
    return found;
}

// Find the game's own launcher (e.g. "Hassle Launcher.exe"): cheap search near
// the game first (parents + a Launcher subfolder), then a drive scan fallback.
inline fs::path findGameLauncher(const Result& r) {
    std::error_code ec;
    const char* names[] = { cfg::kLauncherName, "HassleLauncher.exe", "Launcher.exe" };
    std::vector<fs::path> bases;
    fs::path p = r.win64Dir;
    for (int i = 0; i < 7 && !p.empty(); ++i) {
        bases.push_back(p);
        bases.push_back(p / "Launcher");
        p = p.parent_path();
    }
    for (const auto& b : bases)
        for (const char* n : names) {
            fs::path f = b / n;
            if (fs::exists(f, ec) && _stricmp(f.filename().string().c_str(), cfg::kBuildExe) != 0)
                return f;
        }
    // drive scan fallback for the exact launcher name
    DWORD mask = GetLogicalDrives();
    for (int i = 0; i < 26; ++i) {
        if (!(mask & (1u << i))) continue;
        wchar_t root[4] = { (wchar_t)(L'A' + i), L':', L'\\', 0 };
        if (GetDriveTypeW(root) != DRIVE_FIXED) continue;
        fs::recursive_directory_iterator it(fs::path(root),
            fs::directory_options::skip_permission_denied, ec), end;
        for (; it != end; it.increment(ec)) {
            if (ec) { ec.clear(); continue; }
            if (it.depth() > 6) { it.disable_recursion_pending(); continue; }
            if (!it->is_regular_file(ec)) continue;
            if (_stricmp(it->path().filename().string().c_str(), cfg::kLauncherName) == 0)
                return it->path();
        }
    }
    return fs::path();
}

} // namespace detect
