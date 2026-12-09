// TsukiyomiLauncher/src/hwid.hpp
// Stable per-machine hardware id: MachineGuid + system volume serial, hashed.
// Used to bind one license key to one machine.
#pragma once
#include <windows.h>
#include <string>
#include "sha256.hpp"

namespace hwid {

inline std::string machineGuid() {
    HKEY h;
    const wchar_t* sub = L"SOFTWARE\\Microsoft\\Cryptography";
    if (RegOpenKeyExW(HKEY_LOCAL_MACHINE, sub, 0, KEY_READ | KEY_WOW64_64KEY, &h) != ERROR_SUCCESS)
        return "";
    wchar_t buf[128]; DWORD sz = sizeof(buf); DWORD type = 0;
    LONG r = RegQueryValueExW(h, L"MachineGuid", nullptr, &type, (LPBYTE)buf, &sz);
    RegCloseKey(h);
    if (r != ERROR_SUCCESS) return "";
    std::wstring w(buf, wcsnlen(buf, 128));
    std::string s; s.reserve(w.size());
    for (wchar_t c : w) s += (char)(c & 0x7f);
    return s;
}

inline unsigned long systemVolumeSerial() {
    wchar_t win[MAX_PATH] = {0};
    GetWindowsDirectoryW(win, MAX_PATH);
    wchar_t root[4] = { win[0], L':', L'\\', 0 };
    DWORD serial = 0;
    GetVolumeInformationW(root, nullptr, 0, &serial, nullptr, nullptr, nullptr, 0);
    return serial;
}

// 16 uppercase hex chars, grouped: XXXX-XXXX-XXXX-XXXX
inline std::string get() {
    char tail[32];
    std::snprintf(tail, sizeof(tail), "|%08lX", systemVolumeSerial());
    std::string seed = machineGuid() + tail;
    std::string hex = sha256ns::ofString(seed); // 64 hex chars
    std::string up = hex.substr(0, 16);
    for (auto& c : up) c = (char)std::toupper((unsigned char)c);
    return up.substr(0,4) + "-" + up.substr(4,4) + "-" + up.substr(8,4) + "-" + up.substr(12,4);
}

} // namespace hwid
