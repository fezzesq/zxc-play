// TsukiyomiLauncher/src/config.hpp
// Hassle Online · tsukiyomi · @CUMBOL_BLACTI
// Central constants. Fill kBaseUrl to enable remote download/update; leave
// empty to run offline from the bundled ./payload folder.
#pragma once
#include <string>

namespace cfg {

struct RGB { unsigned char r, g, b; };

// ---- Brand -----------------------------------------------------------------
inline const wchar_t* kAppName   = L"tsukiyomi";
inline const wchar_t* kWindowTitle = L"tsukiyomi launcher · Hassle Online";
inline const char*    kOwner     = "@CUMBOL_BLACTI";
inline const char*    kTagline   = "Hassle Online loader";

// ---- Target build (verified) ----------------------------------------------
inline const char*    kBuildExe  = "HassleOnline-Win64-Shipping.exe";
inline const unsigned kBuildSize = 0xB21D000u; // PE SizeOfImage of the verified build
inline const char*    kModRoot   = "Tsukiyomi"; // folder name under ue4ss/Mods
inline const char*    kLauncherName = "Hassle Launcher.exe"; // игровой лаунчер
inline const char*    kShippingProc = "HassleOnline-Win64-Shipping.exe"; // процесс игры

// ---- GitHub backend -------------------------------------------------------
// The launcher pulls the payload and the license file from this repo via the
// GitHub contents API (works for public or private repos; binaries round-trip
// as base64). "files to download" and "keys" both live here.
inline const char* kGhOwner  = "fezzesq";
inline const char* kGhRepo   = "zxc-play";
inline const char* kGhBranch = "main";

// Repo layout: payload/manifest.json, payload/Tsukiyomi/<files>, keys.json
inline const char* kRepoPayloadPrefix = "payload";   // folder in the repo
inline const char* kManifestName       = "manifest.json";
inline const char* kKeysPath           = "keys.json"; // at repo root
inline const char* kModRootDefault     = kModRoot;

// Optional fallback for fully-offline installs from a ./payload folder next to
// the exe. The shipped build is a "naked" downloader, so this is normally unused.
inline const char* kLocalPayloadDir = "payload";

// ---- Licensing ------------------------------------------------------------
// keys.json stores sha256(kKeySalt|key); change the salt and regenerate keys to
// invalidate old ones. kRememberXor obfuscates the remembered key in the registry.
inline const char* kKeySalt     = "tsukiyomi::Hassle::v1";
inline const unsigned char kRememberXor = 0x5A;

// Fine-grained PAT (Contents: Read and write, this repo only), XOR'd with
// kGhTokenXor. Needed ONLY to write a HWID binding on first activation; payload
// download and login for already-bound keys need no token. Generate the array
// with tools/obf_token.py and paste it here. Empty => registration can't persist.
inline const unsigned char kGhTokenXor = 0x7E;
inline const unsigned char kGhTokenObf[] = { 0 }; // REDACTED — run tools/obf_token.py locally
inline const size_t kGhTokenObfLen = 0;

// ---- Behaviour ------------------------------------------------------------
inline const bool kAutoDeepScan   = true;  // scan the whole PC, don't ask
inline const bool kAutoStartHelper = true; // start VehRepairHelper without asking
inline const bool kAutoLaunchGame  = true; // launch the game without asking

// ---- Selectable themes (gradient trio) ------------------------------------
struct Theme { const char* name; RGB accent; RGB accent2; RGB petal; };
inline const Theme kThemes[] = {
    { "tsukiyomi", {232,121,249}, {56,189,248},  {244,114,182} },
    { "sakura",    {244,114,182}, {251,113,133}, {251,207,232} },
    { "cyber",     {34,211,238},  {168,85,247},  {103,232,249} },
    { "emerald",   {52,211,153},  {16,185,129},  {110,231,183} },
    { "gold",      {251,191,36},  {245,158,11},  {253,230,138} },
    { "frost",     {147,197,253}, {56,189,248},  {191,219,254} },
};
inline const int kThemeCount = 6;

// Your nickname shown animated in the splash (override with nick= in launcher.ini).
inline const char* kNick = "CUMBOL_BLACTI";

// Support handle shown in the launcher.
inline const char* kSupport = "@CUMBOL_BLACTI";

// Baked-in config so a single .exe works with no launcher.ini. Used only when the
// matching launcher.ini key is absent AND the path exists on this machine; buyers
// on other paths fall back to auto-detect.
inline const char* kDefGamePath     = "D:\\hassle\\HASSLE GAMES\\Hassle Online\\HassleOnline\\Binaries\\Win64\\HassleOnline-Win64-Shipping.exe";
inline const char* kDefLauncherPath = "D:\\hassle\\HASSLE GAMES\\Launcher\\Hassle Launcher.exe";
inline const char* kDefModsPath     = "D:\\hassle\\HASSLE GAMES\\Hassle Online\\HassleOnline\\Binaries\\Win64\\ue4ss";
inline const char* kDefTheme        = "tsukiyomi";

// ---- Theme (truecolor) -----------------------------------------------------
// Default "tsukiyomi" palette; mirrors the in-game accent set.
namespace theme {
    inline const RGB bg      = { 7, 10, 16 };   // #070A10
    inline const RGB panel   = { 13, 17, 26 };  // #0D111A
    inline const RGB border  = { 40, 48, 66 };
    inline const RGB text    = { 248, 250, 255 }; // #F8FAFF
    inline const RGB muted   = { 136, 149, 176 }; // #8895B0
    inline const RGB accent  = { 232, 121, 249 }; // #E879F9 sakura magenta
    inline const RGB accent2 = { 56, 189, 248 };  // #38BDF8 cyan
    inline const RGB ok      = { 52, 211, 153 };  // #34D399
    inline const RGB warn    = { 251, 191, 36 };  // #FBBF24
    inline const RGB err     = { 244, 63, 94 };   // #F43F5E
    inline const RGB petal   = { 244, 114, 182 }; // #F472B6
}

} // namespace cfg
