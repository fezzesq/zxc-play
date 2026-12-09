# tsukiyomi — obfuscate a GitHub PAT into the C++ array for config.hpp.
# Usage:  python tools/obf_token.py github_pat_XXXXXXXX
# Paste the printed lines over kGhTokenXor / kGhTokenObf / kGhTokenObfLen.
import sys
XOR = 0x7E  # must equal cfg::kGhTokenXor in config.hpp
if len(sys.argv) < 2:
    print("usage: python obf_token.py <PAT>"); raise SystemExit(1)
tok = sys.argv[1].encode("latin-1")
obf = ",".join("0x%02X" % (b ^ XOR) for b in tok)
print("inline const unsigned char kGhTokenXor = 0x%02X;" % XOR)
print("inline const unsigned char kGhTokenObf[] = { %s };" % obf)
print("inline const size_t kGhTokenObfLen = sizeof(kGhTokenObf);")
