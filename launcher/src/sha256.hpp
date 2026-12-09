// TsukiyomiLauncher/src/sha256.hpp
// Self-contained SHA-256 (public-domain style). Used to verify payload files
// against the manifest before they are written into the game's Mods folder.
#pragma once
#include <cstdint>
#include <cstddef>
#include <string>
#include <cstdio>

namespace sha256ns {

struct Ctx {
    uint32_t state[8];
    uint64_t bitlen;
    uint8_t  data[64];
    uint32_t datalen;
};

inline uint32_t rotr(uint32_t x, uint32_t n) { return (x >> n) | (x << (32 - n)); }

inline void transform(Ctx& c, const uint8_t* d) {
    static const uint32_t k[64] = {
        0x428a2f98,0x71374491,0xb5c0fbcf,0xe9b5dba5,0x3956c25b,0x59f111f1,0x923f82a4,0xab1c5ed5,
        0xd807aa98,0x12835b01,0x243185be,0x550c7dc3,0x72be5d74,0x80deb1fe,0x9bdc06a7,0xc19bf174,
        0xe49b69c1,0xefbe4786,0x0fc19dc6,0x240ca1cc,0x2de92c6f,0x4a7484aa,0x5cb0a9dc,0x76f988da,
        0x983e5152,0xa831c66d,0xb00327c8,0xbf597fc7,0xc6e00bf3,0xd5a79147,0x06ca6351,0x14292967,
        0x27b70a85,0x2e1b2138,0x4d2c6dfc,0x53380d13,0x650a7354,0x766a0abb,0x81c2c92e,0x92722c85,
        0xa2bfe8a1,0xa81a664b,0xc24b8b70,0xc76c51a3,0xd192e819,0xd6990624,0xf40e3585,0x106aa070,
        0x19a4c116,0x1e376c08,0x2748774c,0x34b0bcb5,0x391c0cb3,0x4ed8aa4a,0x5b9cca4f,0x682e6ff3,
        0x748f82ee,0x78a5636f,0x84c87814,0x8cc70208,0x90befffa,0xa4506ceb,0xbef9a3f7,0xc67178f2
    };
    uint32_t m[64], a, b, cc, dd, e, f, g, h, t1, t2;
    for (uint32_t i = 0, j = 0; i < 16; ++i, j += 4)
        m[i] = (d[j] << 24) | (d[j+1] << 16) | (d[j+2] << 8) | (d[j+3]);
    for (uint32_t i = 16; i < 64; ++i)
        m[i] = (rotr(m[i-2],17) ^ rotr(m[i-2],19) ^ (m[i-2] >> 10)) + m[i-7]
             + (rotr(m[i-15],7) ^ rotr(m[i-15],18) ^ (m[i-15] >> 3)) + m[i-16];
    a = c.state[0]; b = c.state[1]; cc = c.state[2]; dd = c.state[3];
    e = c.state[4]; f = c.state[5]; g = c.state[6]; h = c.state[7];
    for (uint32_t i = 0; i < 64; ++i) {
        t1 = h + (rotr(e,6) ^ rotr(e,11) ^ rotr(e,25)) + ((e & f) ^ (~e & g)) + k[i] + m[i];
        t2 = (rotr(a,2) ^ rotr(a,13) ^ rotr(a,22)) + ((a & b) ^ (a & cc) ^ (b & cc));
        h = g; g = f; f = e; e = dd + t1; dd = cc; cc = b; b = a; a = t1 + t2;
    }
    c.state[0] += a; c.state[1] += b; c.state[2] += cc; c.state[3] += dd;
    c.state[4] += e; c.state[5] += f; c.state[6] += g; c.state[7] += h;
}

inline void init(Ctx& c) {
    c.datalen = 0; c.bitlen = 0;
    c.state[0] = 0x6a09e667; c.state[1] = 0xbb67ae85; c.state[2] = 0x3c6ef372; c.state[3] = 0xa54ff53a;
    c.state[4] = 0x510e527f; c.state[5] = 0x9b05688c; c.state[6] = 0x1f83d9ab; c.state[7] = 0x5be0cd19;
}

inline void update(Ctx& c, const uint8_t* data, size_t len) {
    for (size_t i = 0; i < len; ++i) {
        c.data[c.datalen++] = data[i];
        if (c.datalen == 64) { transform(c, c.data); c.bitlen += 512; c.datalen = 0; }
    }
}

inline void final(Ctx& c, uint8_t hash[32]) {
    uint32_t i = c.datalen;
    if (c.datalen < 56) {
        c.data[i++] = 0x80;
        while (i < 56) c.data[i++] = 0x00;
    } else {
        c.data[i++] = 0x80;
        while (i < 64) c.data[i++] = 0x00;
        transform(c, c.data);
        for (uint32_t z = 0; z < 56; ++z) c.data[z] = 0x00;
    }
    c.bitlen += (uint64_t)c.datalen * 8;
    c.data[63] = (uint8_t)(c.bitlen);
    c.data[62] = (uint8_t)(c.bitlen >> 8);
    c.data[61] = (uint8_t)(c.bitlen >> 16);
    c.data[60] = (uint8_t)(c.bitlen >> 24);
    c.data[59] = (uint8_t)(c.bitlen >> 32);
    c.data[58] = (uint8_t)(c.bitlen >> 40);
    c.data[57] = (uint8_t)(c.bitlen >> 48);
    c.data[56] = (uint8_t)(c.bitlen >> 56);
    transform(c, c.data);
    for (uint32_t z = 0; z < 4; ++z)
        for (uint32_t j = 0; j < 8; ++j)
            hash[z + j * 4] = (uint8_t)((c.state[j] >> (24 - z * 8)) & 0xff);
}

inline std::string hex(const uint8_t hash[32]) {
    static const char* d = "0123456789abcdef";
    std::string s; s.reserve(64);
    for (int i = 0; i < 32; ++i) { s += d[hash[i] >> 4]; s += d[hash[i] & 0xf]; }
    return s;
}

// Hash a memory buffer -> lowercase hex.
inline std::string ofBuffer(const void* data, size_t len) {
    Ctx c; init(c);
    update(c, (const uint8_t*)data, len);
    uint8_t h[32]; final(c, h);
    return hex(h);
}

inline std::string ofString(const std::string& s) { return ofBuffer(s.data(), s.size()); }

} // namespace sha256ns
