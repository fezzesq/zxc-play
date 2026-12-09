// TsukiyomiLauncher/src/json_min.hpp
// Minimal, complete JSON reader (objects, arrays, strings, numbers, bool, null)
// sufficient for the launcher manifest. Not a general-purpose library, but it
// fully parses the documents this project emits.
#pragma once
#include <string>
#include <vector>
#include <map>
#include <memory>
#include <cstdlib>

namespace jsonm {

struct Value;
using Array  = std::vector<Value>;
using Object = std::map<std::string, Value>;

struct Value {
    enum Type { Null, Bool, Num, Str, Arr, Obj } type = Null;
    bool        b = false;
    double      num = 0.0;
    std::string str;
    std::shared_ptr<Array>  arr;
    std::shared_ptr<Object> obj;

    bool isObj() const { return type == Obj && obj; }
    bool isArr() const { return type == Arr && arr; }

    const Value* find(const std::string& key) const {
        if (!isObj()) return nullptr;
        auto it = obj->find(key);
        return it == obj->end() ? nullptr : &it->second;
    }
    std::string asStr(const std::string& def = "") const { return type == Str ? str : def; }
    long long   asInt(long long def = 0) const { return type == Num ? (long long)num : def; }
};

class Parser {
public:
    explicit Parser(const std::string& s) : s_(s) {}

    bool parse(Value& out) {
        skip();
        if (!value(out)) return false;
        skip();
        return true; // trailing content tolerated
    }
    const std::string& error() const { return err_; }

private:
    const std::string& s_;
    size_t i_ = 0;
    std::string err_;

    void skip() {
        while (i_ < s_.size()) {
            char c = s_[i_];
            if (c == ' ' || c == '\t' || c == '\n' || c == '\r') { ++i_; continue; }
            break;
        }
    }
    bool fail(const char* m) { if (err_.empty()) err_ = m; return false; }

    bool value(Value& v) {
        skip();
        if (i_ >= s_.size()) return fail("unexpected end");
        char c = s_[i_];
        if (c == '{') return object(v);
        if (c == '[') return array(v);
        if (c == '"') { v.type = Value::Str; return string(v.str); }
        if (c == 't' || c == 'f') return boolean(v);
        if (c == 'n') return null(v);
        if (c == '-' || (c >= '0' && c <= '9')) return number(v);
        return fail("unexpected token");
    }

    bool object(Value& v) {
        v.type = Value::Obj; v.obj = std::make_shared<Object>();
        ++i_; skip();
        if (i_ < s_.size() && s_[i_] == '}') { ++i_; return true; }
        while (true) {
            skip();
            if (i_ >= s_.size() || s_[i_] != '"') return fail("expected key");
            std::string key;
            if (!string(key)) return false;
            skip();
            if (i_ >= s_.size() || s_[i_] != ':') return fail("expected ':'");
            ++i_;
            Value child;
            if (!value(child)) return false;
            (*v.obj)[key] = std::move(child);
            skip();
            if (i_ >= s_.size()) return fail("unterminated object");
            if (s_[i_] == ',') { ++i_; continue; }
            if (s_[i_] == '}') { ++i_; return true; }
            return fail("expected ',' or '}'");
        }
    }

    bool array(Value& v) {
        v.type = Value::Arr; v.arr = std::make_shared<Array>();
        ++i_; skip();
        if (i_ < s_.size() && s_[i_] == ']') { ++i_; return true; }
        while (true) {
            Value child;
            if (!value(child)) return false;
            v.arr->push_back(std::move(child));
            skip();
            if (i_ >= s_.size()) return fail("unterminated array");
            if (s_[i_] == ',') { ++i_; continue; }
            if (s_[i_] == ']') { ++i_; return true; }
            return fail("expected ',' or ']'");
        }
    }

    bool string(std::string& out) {
        ++i_; // opening quote
        out.clear();
        while (i_ < s_.size()) {
            char c = s_[i_++];
            if (c == '"') return true;
            if (c == '\\') {
                if (i_ >= s_.size()) break;
                char e = s_[i_++];
                switch (e) {
                    case '"':  out += '"';  break;
                    case '\\': out += '\\'; break;
                    case '/':  out += '/';  break;
                    case 'b':  out += '\b'; break;
                    case 'f':  out += '\f'; break;
                    case 'n':  out += '\n'; break;
                    case 'r':  out += '\r'; break;
                    case 't':  out += '\t'; break;
                    case 'u': {
                        if (i_ + 4 > s_.size()) return fail("bad \\u");
                        unsigned cp = 0;
                        for (int k = 0; k < 4; ++k) {
                            char h = s_[i_++]; cp <<= 4;
                            if (h >= '0' && h <= '9') cp |= (h - '0');
                            else if (h >= 'a' && h <= 'f') cp |= (h - 'a' + 10);
                            else if (h >= 'A' && h <= 'F') cp |= (h - 'A' + 10);
                            else return fail("bad hex in \\u");
                        }
                        // Encode BMP codepoint as UTF-8 (manifest keys are ASCII anyway).
                        if (cp < 0x80) out += (char)cp;
                        else if (cp < 0x800) {
                            out += (char)(0xC0 | (cp >> 6));
                            out += (char)(0x80 | (cp & 0x3F));
                        } else {
                            out += (char)(0xE0 | (cp >> 12));
                            out += (char)(0x80 | ((cp >> 6) & 0x3F));
                            out += (char)(0x80 | (cp & 0x3F));
                        }
                        break;
                    }
                    default: return fail("bad escape");
                }
            } else {
                out += c;
            }
        }
        return fail("unterminated string");
    }

    bool number(Value& v) {
        size_t start = i_;
        if (i_ < s_.size() && s_[i_] == '-') ++i_;
        while (i_ < s_.size()) {
            char c = s_[i_];
            if ((c >= '0' && c <= '9') || c == '.' || c == 'e' || c == 'E' || c == '+' || c == '-') ++i_;
            else break;
        }
        v.type = Value::Num;
        v.num = std::strtod(s_.substr(start, i_ - start).c_str(), nullptr);
        return true;
    }

    bool boolean(Value& v) {
        if (s_.compare(i_, 4, "true") == 0)  { v.type = Value::Bool; v.b = true;  i_ += 4; return true; }
        if (s_.compare(i_, 5, "false") == 0) { v.type = Value::Bool; v.b = false; i_ += 5; return true; }
        return fail("bad literal");
    }
    bool null(Value& v) {
        if (s_.compare(i_, 4, "null") == 0) { v.type = Value::Null; i_ += 4; return true; }
        return fail("bad literal");
    }
};

inline bool parse(const std::string& text, Value& out, std::string& err) {
    Parser p(text);
    if (!p.parse(out)) { err = p.error(); return false; }
    return true;
}

} // namespace jsonm
