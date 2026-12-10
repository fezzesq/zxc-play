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
inline const unsigned char kGhTokenObf[] = { 0x19,0x17,0x0A,0x16,0x0B,0x1C,0x21,0x0E,0x1F,0x0A,0x21,0x4F,0x4F,0x3C,0x2F,0x2B,0x4D,0x3C,0x39,0x2F,0x4E,0x3A,0x38,0x38,0x15,0x27,0x29,0x0D,0x2B,0x3D,0x3C,0x08,0x33,0x21,0x1B,0x0B,0x48,0x48,0x48,0x35,0x4B,0x1A,0x2C,0x0E,0x28,0x2F,0x0C,0x2C,0x04,0x1D,0x07,0x4E,0x28,0x12,0x4D,0x07,0x2E,0x06,0x28,0x14,0x2B,0x3B,0x4B,0x1B,0x4D,0x48,0x39,0x48,0x0C,0x0D,0x17,0x32,0x2F,0x17,0x3C,0x31,0x2C,0x3B,0x30,0x2C,0x4B,0x30,0x2A,0x26,0x2F,0x12,0x12,0x1A,0x2C,0x4B,0x38,0x3C,0x46 };
inline const size_t kGhTokenObfLen = sizeof(kGhTokenObf);

// ---- Behaviour ------------------------------------------------------------
inline const bool kAutoDeepScan   = true;  // scan the whole PC, don't ask
inline const bool kAutoStartHelper = true; // start VehRepairHelper without asking
inline const bool kAutoLaunchGame  = true; // launch the game without asking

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
