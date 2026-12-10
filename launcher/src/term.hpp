// TsukiyomiLauncher/src/term.hpp
// VT/ANSI terminal helpers: truecolor, cursor, boxes, animations (sakura rain,
// typewriter, spinner, progress bar). Windows console, UTF-8.
#pragma once
#include <windows.h>
#include <conio.h>
#include <string>
#include <vector>
#include <cstdio>
#include <cstdlib>
#include <ctime>
#include "config.hpp"
#ifdef _MSC_VER
#pragma comment(lib, "user32.lib")
#endif

namespace term {

using cfg::RGB;

inline HANDLE hOut() { return GetStdHandle(STD_OUTPUT_HANDLE); }

// Enable virtual-terminal processing + UTF-8 so ANSI escapes and box glyphs render.
inline bool enable() {
    SetConsoleOutputCP(CP_UTF8);
    SetConsoleCP(CP_UTF8);
    SetConsoleTitleW(cfg::kWindowTitle);
    if (HWND hwnd = GetConsoleWindow()) {
        HINSTANCE hInst = GetModuleHandleW(nullptr);
        HICON hSmall = (HICON)LoadImageW(hInst, MAKEINTRESOURCEW(101), IMAGE_ICON, 16, 16, LR_DEFAULTCOLOR);
        HICON hBig   = (HICON)LoadImageW(hInst, MAKEINTRESOURCEW(101), IMAGE_ICON, 32, 32, LR_DEFAULTCOLOR);
        if (hSmall) SendMessageW(hwnd, WM_SETICON, ICON_SMALL, (LPARAM)hSmall);
        if (hBig)   SendMessageW(hwnd, WM_SETICON, ICON_BIG,   (LPARAM)hBig);
    }
    HANDLE h = hOut();
    if (h == INVALID_HANDLE_VALUE) return false;
    DWORD mode = 0;
    if (!GetConsoleMode(h, &mode)) return false;
    mode |= ENABLE_VIRTUAL_TERMINAL_PROCESSING | ENABLE_PROCESSED_OUTPUT;
    return SetConsoleMode(h, mode) != 0;
}

inline void write(const std::string& s) {
    DWORD n = 0;
    WriteFile(hOut(), s.data(), (DWORD)s.size(), &n, nullptr);
}

inline std::string fg(RGB c) {
    char b[32];
    std::snprintf(b, sizeof(b), "\x1b[38;2;%u;%u;%um", c.r, c.g, c.b);
    return b;
}
inline std::string bg(RGB c) {
    char b[32];
    std::snprintf(b, sizeof(b), "\x1b[48;2;%u;%u;%um", c.r, c.g, c.b);
    return b;
}
inline const char* reset() { return "\x1b[0m"; }
inline const char* bold()  { return "\x1b[1m"; }
inline const char* dim()   { return "\x1b[2m"; }

inline void clear()       { write("\x1b[2J\x1b[3J\x1b[H"); }
inline void home()        { write("\x1b[H"); }
inline void gotoxy(int x, int y) { char b[24]; std::snprintf(b, sizeof(b), "\x1b[%d;%dH", y, x); write(b); }
inline void hideCursor()  { write("\x1b[?25l"); }
inline void showCursor()  { write("\x1b[?25h"); }
inline void clearLine()   { write("\x1b[2K"); }

inline void colored(const std::string& s, RGB c, bool strong = false) {
    write((strong ? std::string(bold()) : std::string()) + fg(c) + s + reset());
}
inline void line(const std::string& s, RGB c, bool strong = false) {
    colored(s, c, strong); write("\n");
}

inline void getSize(int& cols, int& rows) {
    CONSOLE_SCREEN_BUFFER_INFO csbi;
    if (GetConsoleScreenBufferInfo(hOut(), &csbi)) {
        cols = csbi.srWindow.Right - csbi.srWindow.Left + 1;
        rows = csbi.srWindow.Bottom - csbi.srWindow.Top + 1;
    } else { cols = 100; rows = 30; }
}

// Drain any pending key; returns true if a key was waiting (used to skip intro).
inline bool keyPressed() {
    if (_kbhit()) { while (_kbhit()) _getch(); return true; }
    return false;
}

// Blend two colors (t in 0..1).
inline RGB mix(RGB a, RGB b, double t) {
    if (t < 0) t = 0; if (t > 1) t = 1;
    return RGB{
        (unsigned char)(a.r + (int)((b.r - a.r) * t)),
        (unsigned char)(a.g + (int)((b.g - a.g) * t)),
        (unsigned char)(a.b + (int)((b.b - a.b) * t))
    };
}

// Typewriter: prints text char by char with a per-char delay (ms).
inline void typewrite(const std::string& s, RGB c, int delayMs, bool strong = false) {
    write(std::string(strong ? bold() : "") + fg(c));
    for (size_t i = 0; i < s.size(); ++i) {
        char ch[2] = { s[i], 0 };
        write(ch);
        if (delayMs > 0 && (s[i] & 0xC0) != 0x80) { // don't delay on UTF-8 continuation bytes
            if (keyPressed()) { write(s.substr(i + 1)); break; }
            Sleep(delayMs);
        }
    }
    write(reset());
    write("\n");
}

// Spinner frames (braille).
inline const char* spinner(int i) {
    static const char* f[] = { "⠋","⠙","⠹","⠸","⠼","⠴","⠦","⠧","⠇","⠏" };
    return f[((i % 10) + 10) % 10];
}

// Progress bar with label and fraction 0..1.
inline void progress(const std::string& label, double frac, int width,
                     RGB fillCol, RGB restCol, const std::string& suffix = "") {
    if (frac < 0) frac = 0; if (frac > 1) frac = 1;
    int filled = (int)(frac * width + 0.5);
    std::string bar;
    for (int i = 0; i < width; ++i) {
        RGB c = (i < filled) ? fillCol : restCol;
        bar += fg(c);
        bar += (i < filled) ? "█" : "─";
    }
    char pct[16]; std::snprintf(pct, sizeof(pct), "%3d%%", (int)(frac * 100 + 0.5));
    std::string outL = "\r  " + fg(cfg::theme::text) + label + "  " + bar + reset()
                     + "  " + fg(cfg::theme::muted) + pct;
    if (!suffix.empty()) outL += "  " + suffix;
    outL += reset();
    write(outL);
}

// ---- Boxes -----------------------------------------------------------------
inline std::string repeatGlyph(const char* g, int n) {
    std::string s; for (int i = 0; i < n; ++i) s += g; return s;
}

inline void boxTop(int w, RGB c)    { line("╭" + repeatGlyph("─", w - 2) + "╮", c); }
inline void boxBottom(int w, RGB c) { line("╰" + repeatGlyph("─", w - 2) + "╯", c); }

// Print one framed row; text is already "visible" width (no escapes counted).
inline void boxRow(const std::string& textEsc, int visibleLen, int w, RGB frame, RGB) {
    int inner = w - 4;
    std::string pad;
    for (int i = visibleLen; i < inner; ++i) pad += " ";
    write(fg(frame) + "│ " + reset() + textEsc + pad + fg(frame) + " │" + reset() + "\n");
}

// ---- Sakura rain intro -----------------------------------------------------
// Draws falling petals for `frames` steps across the console width. Skippable.
inline void sakuraRain(int frames, int frameMs) {
    int cols = 100, rows = 24;
    getSize(cols, rows);
    if (rows > 24) rows = 24;
    if (cols > 160) cols = 160;
    std::srand((unsigned)std::time(nullptr));
    int n = cols / 4 + 6;
    std::vector<double> px(n), py(n), sp(n);
    std::vector<int> gl(n);
    const char* glyphs[] = { "❀","✿","•","*","·" };
    for (int i = 0; i < n; ++i) {
        px[i] = std::rand() % cols;
        py[i] = -(std::rand() % rows);
        sp[i] = 0.4 + (std::rand() % 100) / 100.0 * 0.9;
        gl[i] = std::rand() % 5;
    }
    hideCursor();
    for (int f = 0; f < frames; ++f) {
        if (keyPressed()) break;
        clear();
        for (int i = 0; i < n; ++i) {
            py[i] += sp[i];
            if (py[i] > rows) { py[i] = 0; px[i] = std::rand() % cols; gl[i] = std::rand() % 5; }
            int x = (int)px[i] + 1, y = (int)py[i] + 1;
            if (x < 1 || x > cols || y < 1 || y > rows) continue;
            double depth = sp[i];
            RGB c = mix(cfg::theme::accent2, cfg::theme::petal, depth);
            gotoxy(x, y);
            write(fg(c) + glyphs[gl[i]] + reset());
        }
        Sleep(frameMs);
    }
    clear();
}

// RAII: restore cursor + reset colors on scope exit.
struct Guard {
    Guard() { enable(); }
    ~Guard() { showCursor(); write(reset()); write("\n"); }
};

} // namespace term
