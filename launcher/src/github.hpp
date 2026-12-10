// TsukiyomiLauncher/src/github.hpp
// Minimal GitHub contents-API client: read a file (base64 -> bytes + sha) and
// create/update a file. Used to pull the payload and to read/write keys.json.
#pragma once
#include <string>
#include <vector>
#include "http.hpp"
#include "base64.hpp"
#include "json_min.hpp"
#include "config.hpp"

namespace gh {

struct Client {
    std::string owner;
    std::string repo;
    std::string branch;
    std::string token; // may be empty for public-read

    bool valid() const { return !owner.empty() && !repo.empty(); }

    std::vector<std::wstring> headers(bool json) const {
        std::vector<std::wstring> h;
        h.push_back(L"User-Agent: tsukiyomi-launcher");
        h.push_back(L"Accept: application/vnd.github+json");
        h.push_back(L"X-GitHub-Api-Version: 2022-11-28");
        if (!token.empty()) {
            std::string a = "Authorization: Bearer " + token;
            h.push_back(std::wstring(a.begin(), a.end()));
        }
        if (json) h.push_back(L"Content-Type: application/json");
        return h;
    }

    std::string contentsUrl(const std::string& path) const {
        return "https://api.github.com/repos/" + owner + "/" + repo + "/contents/" + path;
    }

    // Resolve the current commit sha of the branch, to pin a consistent snapshot.
    bool commitSha(std::string& out, std::string& err) const {
        std::string url = "https://api.github.com/repos/" + owner + "/" + repo + "/commits/" + (branch.empty() ? "main" : branch);
        std::string resp; int st = 0;
        if (!http::request("GET", url, headers(false), "", st, resp, err)) return false;
        if (st != 200) { err = "commits status " + std::to_string(st); return false; }
        jsonm::Value v; std::string je;
        if (!jsonm::parse(resp, v, je)) { err = je; return false; }
        const jsonm::Value* sh = v.find("sha");
        if (!sh) { err = "no sha"; return false; }
        out = sh->asStr();
        return true;
    }

    // GET a file. Returns true on HTTP 200 with decoded bytes + blob sha.
    // status is set for callers (404 => absent). Network failure returns false.
    bool getFile(const std::string& path, std::string& bytesOut,
                 std::string& shaOut, int& status, std::string& err) const {
        bytesOut.clear(); shaOut.clear();
        std::string url = contentsUrl(path) + "?ref=" + (branch.empty() ? "main" : branch);
        std::string resp;
        if (!http::request("GET", url, headers(false), "", status, resp, err)) return false;
        if (status != 200) { err = "github GET " + path + " status " + std::to_string(status); return false; }
        jsonm::Value v; std::string je;
        if (!jsonm::parse(resp, v, je)) { err = "github GET json: " + je; return false; }
        const jsonm::Value* c = v.find("content");
        const jsonm::Value* sv = v.find("sha");
        const jsonm::Value* ev = v.find("encoding");
        if (sv) shaOut = sv->asStr();
        std::string enc = ev ? ev->asStr() : "base64";
        if (enc == "none" || (c && c->asStr().empty() && !shaOut.empty())) {
            // large file (>1MB): fetch the git blob by sha (supports up to 100MB)
            std::string burl = "https://api.github.com/repos/" + owner + "/" + repo + "/git/blobs/" + shaOut;
            std::string bresp; int bs = 0;
            if (!http::request("GET", burl, headers(false), "", bs, bresp, err)) return false;
            if (bs != 200) { err = "github blob status " + std::to_string(bs); return false; }
            jsonm::Value bv; std::string bje;
            if (!jsonm::parse(bresp, bv, bje)) { err = "github blob json: " + bje; return false; }
            const jsonm::Value* bc = bv.find("content");
            if (!bc) { err = "github blob: no content"; return false; }
            if (!b64::decode(bc->asStr(), bytesOut)) { err = "github blob: base64 decode failed"; return false; }
            return true;
        }
        if (!c) { err = "github GET: no content field"; return false; }
        if (!b64::decode(c->asStr(), bytesOut)) { err = "github GET: base64 decode failed"; return false; }
        return true;
    }

    // Escape a string for embedding in a JSON body.
    static std::string jsonEscape(const std::string& s) {
        std::string o; o.reserve(s.size() + 8);
        for (char c : s) {
            switch (c) {
                case '"':  o += "\\\""; break;
                case '\\': o += "\\\\"; break;
                case '\n': o += "\\n";  break;
                case '\r': o += "\\r";  break;
                case '\t': o += "\\t";  break;
                default:
                    if ((unsigned char)c < 0x20) { char b[8]; std::snprintf(b,sizeof(b),"\\u%04x",c); o += b; }
                    else o += c;
            }
        }
        return o;
    }

    // Create or update a file. Pass prevSha when updating (empty to create).
    bool putFile(const std::string& path, const std::string& bytes,
                 const std::string& message, const std::string& prevSha,
                 int& status, std::string& err) const {
        if (token.empty()) { err = "no write token configured"; return false; }
        std::string body = "{";
        body += "\"message\":\"" + jsonEscape(message) + "\",";
        body += "\"content\":\"" + b64::encode(bytes) + "\",";
        body += "\"branch\":\"" + (branch.empty() ? std::string("main") : branch) + "\"";
        if (!prevSha.empty()) body += ",\"sha\":\"" + prevSha + "\"";
        body += "}";
        std::string resp;
        if (!http::request("PUT", contentsUrl(path), headers(true), body, status, resp, err)) return false;
        if (status != 200 && status != 201) {
            err = "github PUT " + path + " status " + std::to_string(status);
            return false;
        }
        return true;
    }
};

} // namespace gh
