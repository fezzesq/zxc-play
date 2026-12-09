// TsukiyomiLauncher/src/license.hpp
// Key licensing with one-key-one-HWID binding, backed by keys.json in GitHub.
// keys.json stores only sha256(salt|key) so a public repo leaks no usable keys.
// Validated keys are remembered locally (registry, XOR-obfuscated) for auto-login.
#pragma once
#include <windows.h>
#include <string>
#include <vector>
#include <ctime>
#include "config.hpp"
#include "sha256.hpp"
#include "github.hpp"
#include "json_min.hpp"

namespace lic {

struct Entry { std::string hash, hwid, ts, note; };

enum class Outcome { Ok, BoundNow, WrongMachine, UnknownKey, NoWriteToken, NetError };

struct Result {
    Outcome     outcome = Outcome::NetError;
    std::string message;
    bool good() const { return outcome == Outcome::Ok || outcome == Outcome::BoundNow; }
};

// ---- key hashing -----------------------------------------------------------
inline std::string keyHash(const std::string& key) {
    return sha256ns::ofString(std::string(cfg::kKeySalt) + "|" + key);
}

// ---- local remember (registry, XOR-obfuscated) -----------------------------
inline std::string xorStr(const std::string& s, unsigned char k) {
    std::string o = s; for (auto& c : o) c = (char)((unsigned char)c ^ k); return o;
}
inline std::string toHex(const std::string& s) {
    static const char* d = "0123456789abcdef"; std::string o;
    for (unsigned char c : s) { o += d[c >> 4]; o += d[c & 15]; } return o;
}
inline std::string fromHex(const std::string& s) {
    auto nyb = [](char c)->int{ if(c>='0'&&c<='9')return c-'0'; if(c>='a'&&c<='f')return c-'a'+10; if(c>='A'&&c<='F')return c-'A'+10; return 0; };
    std::string o; for (size_t i = 0; i + 1 < s.size(); i += 2) o += (char)((nyb(s[i])<<4)|nyb(s[i+1])); return o;
}

inline void remember(const std::string& key) {
    HKEY h;
    if (RegCreateKeyExW(HKEY_CURRENT_USER, L"Software\\tsukiyomi", 0, nullptr, 0,
            KEY_WRITE, nullptr, &h, nullptr) != ERROR_SUCCESS) return;
    std::string hex = toHex(xorStr(key, cfg::kRememberXor));
    RegSetValueExA(h, "lic", 0, REG_SZ, (const BYTE*)hex.c_str(), (DWORD)hex.size() + 1);
    RegCloseKey(h);
}
inline std::string recall() {
    HKEY h;
    if (RegOpenKeyExW(HKEY_CURRENT_USER, L"Software\\tsukiyomi", 0, KEY_READ, &h) != ERROR_SUCCESS)
        return "";
    char buf[512]; DWORD sz = sizeof(buf); DWORD type = 0;
    LONG r = RegQueryValueExA(h, "lic", nullptr, &type, (BYTE*)buf, &sz);
    RegCloseKey(h);
    if (r != ERROR_SUCCESS) return "";
    std::string hex(buf, sz > 0 ? sz - 1 : 0);
    return xorStr(fromHex(hex), cfg::kRememberXor);
}
inline void forget() {
    RegDeleteKeyValueW(HKEY_CURRENT_USER, L"Software\\tsukiyomi", L"lic");
}

// ---- write token deobfuscation --------------------------------------------
// kGhTokenObf is the PAT XOR'd byte-by-byte with kGhTokenXor (see tools/obf_token.py).
inline std::string writeToken() {
    const unsigned char* o = cfg::kGhTokenObf;
    size_t n = cfg::kGhTokenObfLen;
    if (n == 0) return "";
    std::string t; t.reserve(n);
    for (size_t i = 0; i < n; ++i) t += (char)(o[i] ^ cfg::kGhTokenXor);
    return t;
}

// ---- keys.json (de)serialization ------------------------------------------
inline bool parseKeys(const std::string& text, std::vector<Entry>& out, std::string& err) {
    jsonm::Value root;
    if (!jsonm::parse(text, root, err)) return false;
    const jsonm::Value* keys = root.find("keys");
    if (!keys || !keys->isObj()) { err = "keys.json: no keys{}"; return false; }
    for (const auto& kv : *keys->obj) {
        Entry e; e.hash = kv.first;
        if (const jsonm::Value* h = kv.second.find("hwid")) e.hwid = h->asStr();
        if (const jsonm::Value* t = kv.second.find("ts"))   e.ts   = t->asStr();
        if (const jsonm::Value* n = kv.second.find("note")) e.note = n->asStr();
        out.push_back(std::move(e));
    }
    return true;
}
inline std::string serializeKeys(const std::vector<Entry>& v) {
    std::string o = "{\n  \"keys\": {\n";
    for (size_t i = 0; i < v.size(); ++i) {
        const Entry& e = v[i];
        o += "    \"" + e.hash + "\": { \"hwid\": \"" + e.hwid + "\", \"ts\": \""
           + e.ts + "\", \"note\": \"" + e.note + "\" }";
        o += (i + 1 < v.size()) ? ",\n" : "\n";
    }
    o += "  }\n}\n";
    return o;
}
inline std::string nowStamp() {
    time_t t = time(nullptr); struct tm tmv;
#if defined(_WIN32)
    gmtime_s(&tmv, &t);
#else
    gmtime_r(&t, &tmv);
#endif
    char b[32]; std::strftime(b, sizeof(b), "%Y-%m-%dT%H:%M:%SZ", &tmv); return b;
}

// ---- the gate --------------------------------------------------------------
// Validates `key` for `hwid` against keys.json in the repo, binding on first use.
inline Result validate(const gh::Client& client, const std::string& key, const std::string& hwid) {
    Result res;
    std::string kh = keyHash(key);
    std::string body, sha, err; int status = 0;

    for (int attempt = 0; attempt < 2; ++attempt) {
        if (!client.getFile(cfg::kKeysPath, body, sha, status, err)) {
            res.outcome = Outcome::NetError;
            res.message = (status == 404) ? "keys.json unreachable (404) — make the repo public, or set a token" : err;
            return res;
        }
        std::vector<Entry> entries;
        if (!parseKeys(body, entries, err)) { res.outcome = Outcome::NetError; res.message = err; return res; }

        Entry* found = nullptr;
        for (auto& e : entries) if (e.hash == kh) { found = &e; break; }
        if (!found) { res.outcome = Outcome::UnknownKey; res.message = "key not recognised"; return res; }

        if (found->hwid.empty()) {
            // First activation: bind this HWID and push back.
            found->hwid = hwid;
            found->ts   = nowStamp();
            // Write with whatever token the client carries (ini github_token, else
            // the embedded obfuscated PAT). Empty => cannot register.
            if (client.token.empty()) { res.outcome = Outcome::NoWriteToken;
                res.message = "key valid but HWID registration needs the write token"; return res; }
            gh::Client wc = client;
            std::string newText = serializeKeys(entries);
            int ps = 0; std::string perr;
            if (wc.putFile(cfg::kKeysPath, newText, "bind hwid " + hwid, sha, ps, perr)) {
                res.outcome = Outcome::BoundNow; res.message = "registered to this machine"; return res;
            }
            if (ps == 409 || ps == 422) { continue; } // raced; re-read and retry once
            res.outcome = Outcome::NetError; res.message = perr; return res;
        }
        if (found->hwid == hwid) { res.outcome = Outcome::Ok; res.message = "login ok"; return res; }
        res.outcome = Outcome::WrongMachine; res.message = "key is locked to another machine"; return res;
    }
    res.outcome = Outcome::NetError; res.message = "keys.json write kept racing"; return res;
}

} // namespace lic
