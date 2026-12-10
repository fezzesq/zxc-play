// TsukiyomiLauncher/src/icon.hpp
// Brand icon (baked from Assets/ico_brand.png) rendered as colored ASCII with
// an animated accent sweep. Drawn in the terminal splash.
#pragma once
#include <string>
#include <cmath>
#include "term.hpp"
#include "config.hpp"

namespace icon {

// generated from Assets/ico_brand.png (28x14)
inline const int kIconW = 28;
inline const int kIconH = 14;
inline const char* kIconRamp = " .:-=+*#%@";
inline const unsigned char kIcon[14][28] = {
    {0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0},
    {0,0,0,0,0,0,0,0,0,2,3,2,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0},
    {0,0,0,0,0,0,1,5,8,7,3,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0},
    {0,0,0,0,0,5,9,9,6,0,0,0,0,0,0,0,0,0,4,0,0,0,0,0,0,0,0,0},
    {0,0,0,1,7,9,9,8,0,0,0,0,0,0,0,1,3,5,9,5,2,1,0,0,0,0,0,0},
    {0,0,0,6,9,9,9,7,0,0,0,0,0,0,0,0,1,2,7,2,1,0,0,0,0,0,0,0},
    {0,0,1,9,9,9,9,8,0,0,0,0,0,0,0,0,0,0,1,0,0,0,0,0,0,0,0,0},
    {0,0,1,9,9,9,9,9,5,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0},
    {0,0,0,6,9,9,9,9,9,6,1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0},
    {0,0,0,1,8,9,9,9,9,9,9,6,3,1,0,0,0,0,0,0,0,1,3,5,1,0,0,0},
    {0,0,0,0,1,5,9,9,9,9,9,9,9,8,7,6,5,5,6,6,8,8,6,1,0,0,0,0},
    {0,0,0,0,0,0,2,5,8,9,9,9,9,9,9,9,9,9,9,8,5,2,0,0,0,0,0,0},
    {0,0,0,0,0,0,0,0,0,1,3,4,5,5,5,5,4,3,1,0,0,0,0,0,0,0,0,0},
    {0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0},
};

// Draw the icon once with a sweep phase (0..1) shifting the accent gradient
// diagonally across the glyph.
inline void draw(int originX, int originY, double phase) {
    using cfg::theme::accent; using cfg::theme::accent2; using cfg::theme::petal;
    for (int y = 0; y < kIconH; ++y) {
        term::gotoxy(originX, originY + y);
        std::string row;
        for (int x = 0; x < kIconW; ++x) {
            int v = kIcon[y][x];
            if (v <= 0) { row += " "; continue; }
            double d = ((double)(x + y) / (double)(kIconW + kIconH));
            double t = 0.5 + 0.5 * std::sin((d * 3.14159 * 2.0) - phase * 3.14159 * 2.0);
            term::RGB base = term::mix(accent, accent2, t);
            double bright = (double)v / 9.0;
            term::RGB c = term::mix(base, petal, bright * 0.35);
            // dim the faint edge cells
            if (v <= 2) c = term::mix(cfg::theme::border, c, 0.6);
            char ch[2] = { kIconRamp[v], 0 };
            row += term::fg(c);
            row += ch;
        }
        row += term::reset();
        term::write(row);
    }
}

// Animate the sweep for `frames`, then leave the icon drawn. Skippable.
inline void animate(int originX, int originY, int frames, int frameMs) {
    term::hideCursor();
    for (int f = 0; f < frames; ++f) {
        if (term::keyPressed()) break;
        draw(originX, originY, (double)f / 18.0);
        Sleep(frameMs);
    }
    draw(originX, originY, 0.0);
}

} // namespace icon
