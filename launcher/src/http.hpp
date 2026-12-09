// TsukiyomiLauncher/src/http.hpp
// Thin WinHTTP client: GET a URL into memory, or download to a file with a
// progress callback. HTTPS and HTTP, with redirects followed by WinHTTP.
#pragma once
#include <windows.h>
#include <winhttp.h>
#include <string>
#include <functional>
#include <vector>
#include <cstdio>

namespace http {

struct Url {
    bool secure = true;
    std::wstring host;
    INTERNET_PORT port = 443;
    std::wstring path = L"/";
    bool ok = false;
};

inline std::wstring widen(const std::string& s) {
    if (s.empty()) return std::wstring();
    int n = MultiByteToWideChar(CP_UTF8, 0, s.data(), (int)s.size(), nullptr, 0);
    std::wstring w(n, 0);
    MultiByteToWideChar(CP_UTF8, 0, s.data(), (int)s.size(), &w[0], n);
    return w;
}

inline Url parseUrl(const std::string& in) {
    Url u;
    std::string s = in;
    if (s.rfind("https://", 0) == 0) { u.secure = true;  u.port = 443; s = s.substr(8); }
    else if (s.rfind("http://", 0) == 0) { u.secure = false; u.port = 80;  s = s.substr(7); }
    else return u; // unknown scheme
    size_t slash = s.find('/');
    std::string hostport = (slash == std::string::npos) ? s : s.substr(0, slash);
    std::string path = (slash == std::string::npos) ? "/" : s.substr(slash);
    size_t colon = hostport.find(':');
    if (colon != std::string::npos) {
        u.port = (INTERNET_PORT)std::strtoul(hostport.substr(colon + 1).c_str(), nullptr, 10);
        hostport = hostport.substr(0, colon);
    }
    if (hostport.empty()) return u;
    u.host = widen(hostport);
    u.path = widen(path);
    u.ok = true;
    return u;
}

// Internal: perform a GET and stream the body to `sink`. Returns false on error.
inline bool getStream(const std::string& url,
                      const std::function<bool(const char*, DWORD)>& sink,
                      long long* totalOut, std::string& err) {
    Url u = parseUrl(url);
    if (!u.ok) { err = "bad url"; return false; }

    HINTERNET hSession = WinHttpOpen(L"tsukiyomi-launcher/1.0",
        WINHTTP_ACCESS_TYPE_AUTOMATIC_PROXY, WINHTTP_NO_PROXY_NAME,
        WINHTTP_NO_PROXY_BYPASS, 0);
    if (!hSession) { err = "WinHttpOpen failed"; return false; }

    bool result = false;
    HINTERNET hConnect = WinHttpConnect(hSession, u.host.c_str(), u.port, 0);
    if (hConnect) {
        DWORD flags = u.secure ? WINHTTP_FLAG_SECURE : 0;
        HINTERNET hReq = WinHttpOpenRequest(hConnect, L"GET", u.path.c_str(),
            nullptr, WINHTTP_NO_REFERER, WINHTTP_DEFAULT_ACCEPT_TYPES, flags);
        if (hReq) {
            DWORD redirect = WINHTTP_OPTION_REDIRECT_POLICY_ALWAYS;
            WinHttpSetOption(hReq, WINHTTP_OPTION_REDIRECT_POLICY, &redirect, sizeof(redirect));
            if (WinHttpSendRequest(hReq, WINHTTP_NO_ADDITIONAL_HEADERS, 0,
                    WINHTTP_NO_REQUEST_DATA, 0, 0, 0) &&
                WinHttpReceiveResponse(hReq, nullptr)) {

                DWORD status = 0, slen = sizeof(status);
                WinHttpQueryHeaders(hReq, WINHTTP_QUERY_STATUS_CODE | WINHTTP_QUERY_FLAG_NUMBER,
                    WINHTTP_HEADER_NAME_BY_INDEX, &status, &slen, WINHTTP_NO_HEADER_INDEX);
                if (status == 200) {
                    long long total = -1;
                    DWORD clen = 0, clenSz = sizeof(clen);
                    if (WinHttpQueryHeaders(hReq,
                            WINHTTP_QUERY_CONTENT_LENGTH | WINHTTP_QUERY_FLAG_NUMBER,
                            WINHTTP_HEADER_NAME_BY_INDEX, &clen, &clenSz, WINHTTP_NO_HEADER_INDEX)) {
                        total = clen;
                    }
                    if (totalOut) *totalOut = total;

                    result = true;
                    char buf[16384];
                    for (;;) {
                        DWORD avail = 0;
                        if (!WinHttpQueryDataAvailable(hReq, &avail)) { result = false; err = "read failed"; break; }
                        if (avail == 0) break;
                        DWORD toRead = avail > sizeof(buf) ? (DWORD)sizeof(buf) : avail;
                        DWORD got = 0;
                        if (!WinHttpReadData(hReq, buf, toRead, &got) || got == 0) { result = false; err = "read failed"; break; }
                        if (!sink(buf, got)) { result = false; err = "sink aborted"; break; }
                    }
                } else {
                    char m[64]; std::snprintf(m, sizeof(m), "http status %lu", (unsigned long)status);
                    err = m;
                }
            } else {
                char m[48]; std::snprintf(m, sizeof(m), "request failed (%lu)", (unsigned long)GetLastError());
                err = m;
            }
            WinHttpCloseHandle(hReq);
        } else { err = "open request failed"; }
        WinHttpCloseHandle(hConnect);
    } else { err = "connect failed"; }
    WinHttpCloseHandle(hSession);
    return result;
}

// GET into a std::string.
inline bool get(const std::string& url, std::string& out, std::string& err) {
    out.clear();
    long long total = -1;
    return getStream(url, [&](const char* p, DWORD n) {
        out.append(p, n); return true;
    }, &total, err);
}

// GET into a std::string with a progress callback (received,total).
inline bool getStreamSink(const std::string& url, std::string& out,
                     const std::function<void(long long, long long)>& progress,
                     std::string& err) {
    out.clear();
    long long total = -1;
    return getStream(url, [&](const char* p, DWORD n) {
        out.append(p, n);
        if (progress) progress((long long)out.size(), total);
        return true;
    }, &total, err);
}

// GET into a file at `path`; progress(received,total) called as data arrives.
inline bool download(const std::string& url, const std::wstring& path,
                     const std::function<void(long long, long long)>& progress,
                     std::string& err) {
    FILE* f = _wfopen(path.c_str(), L"wb");
    if (!f) { err = "cannot open output file"; return false; }
    long long total = -1, recv = 0;
    bool ok = getStream(url, [&](const char* p, DWORD n) {
        if (fwrite(p, 1, n, f) != n) return false;
        recv += n;
        if (progress) progress(recv, total);
        return true;
    }, &total, err);
    fclose(f);
    if (!ok) _wremove(path.c_str());
    return ok;
}


// General request with method, extra headers and optional body. Captures the
// response body for any status code (so callers can read 404/409/422 payloads).
inline bool request(const std::string& method, const std::string& url,
                    const std::vector<std::wstring>& headers, const std::string& body,
                    int& statusOut, std::string& respOut, std::string& err) {
    respOut.clear(); statusOut = 0;
    Url u = parseUrl(url);
    if (!u.ok) { err = "bad url"; return false; }

    HINTERNET hSession = WinHttpOpen(L"tsukiyomi-launcher/1.0",
        WINHTTP_ACCESS_TYPE_AUTOMATIC_PROXY, WINHTTP_NO_PROXY_NAME,
        WINHTTP_NO_PROXY_BYPASS, 0);
    if (!hSession) { err = "WinHttpOpen failed"; return false; }

    bool result = false;
    std::wstring wmethod(method.begin(), method.end());
    HINTERNET hConnect = WinHttpConnect(hSession, u.host.c_str(), u.port, 0);
    if (hConnect) {
        DWORD flags = u.secure ? WINHTTP_FLAG_SECURE : 0;
        HINTERNET hReq = WinHttpOpenRequest(hConnect, wmethod.c_str(), u.path.c_str(),
            nullptr, WINHTTP_NO_REFERER, WINHTTP_DEFAULT_ACCEPT_TYPES, flags);
        if (hReq) {
            DWORD redirect = WINHTTP_OPTION_REDIRECT_POLICY_ALWAYS;
            WinHttpSetOption(hReq, WINHTTP_OPTION_REDIRECT_POLICY, &redirect, sizeof(redirect));
            for (const auto& h : headers)
                WinHttpAddRequestHeaders(hReq, h.c_str(), (DWORD)-1,
                    WINHTTP_ADDREQ_FLAG_ADD | WINHTTP_ADDREQ_FLAG_REPLACE);
            BOOL sent = WinHttpSendRequest(hReq, WINHTTP_NO_ADDITIONAL_HEADERS, 0,
                body.empty() ? WINHTTP_NO_REQUEST_DATA : (LPVOID)body.data(),
                (DWORD)body.size(), (DWORD)body.size(), 0);
            if (sent && WinHttpReceiveResponse(hReq, nullptr)) {
                DWORD status = 0, slen = sizeof(status);
                WinHttpQueryHeaders(hReq, WINHTTP_QUERY_STATUS_CODE | WINHTTP_QUERY_FLAG_NUMBER,
                    WINHTTP_HEADER_NAME_BY_INDEX, &status, &slen, WINHTTP_NO_HEADER_INDEX);
                statusOut = (int)status;
                char buf[16384];
                result = true;
                for (;;) {
                    DWORD avail = 0;
                    if (!WinHttpQueryDataAvailable(hReq, &avail)) { break; }
                    if (avail == 0) break;
                    DWORD toRead = avail > sizeof(buf) ? (DWORD)sizeof(buf) : avail;
                    DWORD got = 0;
                    if (!WinHttpReadData(hReq, buf, toRead, &got) || got == 0) break;
                    respOut.append(buf, got);
                }
            } else {
                char m[48]; std::snprintf(m, sizeof(m), "request failed (%lu)", (unsigned long)GetLastError());
                err = m;
            }
            WinHttpCloseHandle(hReq);
        } else { err = "open request failed"; }
        WinHttpCloseHandle(hConnect);
    } else { err = "connect failed"; }
    WinHttpCloseHandle(hSession);
    return result;
}

} // namespace http
