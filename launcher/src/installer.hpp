// TsukiyomiLauncher/src/installer.hpp
// Deploy the (obfuscated) payload into <Mods>/Tsukiyomi, verifying every file
// against the manifest sha256. Transport-agnostic: the caller supplies a fetch
// callback (GitHub contents API, or a local folder). Enables the mod via
// enabled.txt and mods.txt.
#pragma once
#include <windows.h>
#include <string>
#include <vector>
#include <fstream>
#include <filesystem>
#include <functional>
#include "config.hpp"
#include "sha256.hpp"
#include "json_min.hpp"

namespace installer {

namespace fs = std::filesystem;

struct FileEntry {
    std::string path;    // relative to mod root, forward slashes
    long long   size = 0;
    std::string sha256;
};

struct Plan {
    std::string modRoot = cfg::kModRoot;
    std::vector<FileEntry> files;
};

// fetch(relPathUnderModRoot, &bytesOut, &err) -> ok
using Fetch = std::function<bool(const std::string&, std::string&, std::string&)>;
// report(index, count, path, phase)
using Reporter = std::function<void(size_t, size_t, const std::string&, const char*)>;

inline bool parsePlan(const std::string& manifestText, Plan& out, std::string& err) {
    jsonm::Value root;
    if (!jsonm::parse(manifestText, root, err)) return false;
    if (!root.isObj()) { err = "manifest is not an object"; return false; }
    if (const jsonm::Value* mr = root.find("mod_root")) out.modRoot = mr->asStr(cfg::kModRoot);
    const jsonm::Value* arr = root.find("files");
    if (!arr || !arr->isArr()) { err = "manifest has no files[]"; return false; }
    for (const auto& v : *arr->arr) {
        FileEntry e;
        if (const jsonm::Value* p = v.find("path"))   e.path   = p->asStr();
        if (const jsonm::Value* s = v.find("size"))   e.size   = s->asInt();
        if (const jsonm::Value* h = v.find("sha256")) e.sha256 = h->asStr();
        if (e.path.empty() || e.sha256.size() != 64) { err = "bad file entry in manifest"; return false; }
        out.files.push_back(std::move(e));
    }
    if (out.files.empty()) { err = "manifest files[] empty"; return false; }
    return true;
}

inline bool readWhole(const fs::path& p, std::string& out) {
    std::ifstream f(p, std::ios::binary);
    if (!f) return false;
    out.assign((std::istreambuf_iterator<char>(f)), std::istreambuf_iterator<char>());
    return true;
}
inline bool writeWhole(const fs::path& p, const std::string& data, std::string& err) {
    std::error_code ec;
    fs::create_directories(p.parent_path(), ec);
    std::ofstream f(p, std::ios::binary | std::ios::trunc);
    if (!f) { err = "cannot write " + p.string(); return false; }
    f.write(data.data(), (std::streamsize)data.size());
    if (!f) { err = "write error " + p.string(); return false; }
    return true;
}

inline void backupExisting(const fs::path& modDir) {
    std::error_code ec;
    if (fs::exists(modDir, ec)) {
        fs::path bak = modDir; bak += ".bak";
        fs::remove_all(bak, ec);
        fs::rename(modDir, bak, ec);
        if (ec) { ec.clear(); fs::copy(modDir, bak, fs::copy_options::recursive, ec); fs::remove_all(modDir, ec); }
    }
}

inline void ensureEnabled(const fs::path& modsDir, const std::string& modRoot) {
    std::error_code ec;
    fs::path modDir = modsDir / modRoot;
    fs::create_directories(modDir, ec);
    { std::ofstream e(modDir / "enabled.txt", std::ios::binary | std::ios::app); }
    fs::path modsTxt = modsDir / "mods.txt";
    if (fs::exists(modsTxt, ec)) {
        std::string body; readWhole(modsTxt, body);
        if (body.find(modRoot) == std::string::npos) {
            if (!body.empty() && body.back() != '\n') body += "\r\n";
            body += modRoot + " : 1\r\n";
            std::string err; writeWhole(modsTxt, body, err);
        }
    }
}

// Pull every file via `fetch`, verify sha256, write under <modsDir>/<modRoot>.
inline bool install(const Plan& plan, const fs::path& modsDir,
                    const Fetch& fetch, const Reporter& report, std::string& err) {
    fs::path modDir = modsDir / plan.modRoot;
    // overwrite in place (no destructive rename) so a locked/running file can't
    // leave the mod folder missing on a partial failure
    size_t i = 0, n = plan.files.size();
    for (const auto& e : plan.files) {
        ++i;
        if (report) report(i, n, e.path, "fetch");
        std::string data;
        if (!fetch(e.path, data, err)) { err = "fetch failed: " + e.path + " (" + err + ")"; return false; }
        if ((long long)data.size() != e.size) {
            char m[96]; std::snprintf(m, sizeof(m), "size mismatch %s: got %lld expected %lld",
                                      e.path.c_str(), (long long)data.size(), e.size);
            err = m; return false;
        }
        if (sha256ns::ofString(data) != e.sha256) { err = "sha256 mismatch: " + e.path; return false; }
        if (!writeWhole(modDir / fs::path(e.path), data, err)) return false;
        if (report) report(i, n, e.path, "done");
    }
    ensureEnabled(modsDir, plan.modRoot);
    return true;
}

// Compare installed files under <modsDir>/<modRoot> against the plan.
enum class State { UpToDate, Missing, Outdated };
inline State checkState(const Plan& plan, const fs::path& modsDir) {
    fs::path modDir = modsDir / plan.modRoot;
    bool anyMissing = false, anyOutdated = false, anyPresent = false;
    for (const auto& e : plan.files) {
        std::string data;
        if (!readWhole(modDir / fs::path(e.path), data)) { anyMissing = true; continue; }
        anyPresent = true;
        if (sha256ns::ofString(data) != e.sha256) anyOutdated = true;
    }
    if (!anyPresent) return State::Missing;
    if (anyMissing || anyOutdated) return State::Outdated;
    return State::UpToDate;
}

// A fetch that reads from a local payload folder: <dir>/<modRoot>/<path>.
inline Fetch localFetch(const fs::path& payloadDir, const std::string& modRoot) {
    return [payloadDir, modRoot](const std::string& rel, std::string& out, std::string& err) {
        fs::path src = payloadDir / modRoot / fs::path(rel);
        if (!readWhole(src, out)) { err = "missing local file"; return false; }
        return true;
    };
}

} // namespace installer
