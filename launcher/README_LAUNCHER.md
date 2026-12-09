# tsukiyomi launcher — Hassle Online

A "naked" terminal downloader for the **tsukiyomi** UE4SS mod. It shows an
animated brand icon, logs the user in by license key (locked one-key-one-PC via
HWID, backed by GitHub), scans the whole PC for the game, then pulls + verifies
(SHA-256) + deploys the obfuscated cheat into `...\Binaries\Win64\ue4ss\Mods\Tsukiyomi\`
and auto-starts the helper and the game. No payload is bundled in the exe — it
all comes from GitHub.

## Backend status — DONE
The repo `fezzesq/zxc-play` is live and already populated: `payload/manifest.json`,
`payload/Tsukiyomi/...`, and `keys.json` (5 keys). The shipped exe points at it and
the download path is verified against the live repo. You only have ONE thing left:

### Embed the write token (for first-time HWID registration)
Login for already-bound keys and all downloads need no token. Binding a NEW machine
to a key writes to `keys.json`, which needs a token. Make a fine-grained PAT
(Contents: Read and write, **zxc-play only**), then:
```
python tools\obf_token.py github_pat_YOURTOKEN
```
Paste the 3 printed lines over `kGhTokenXor / kGhTokenObf / kGhTokenObfLen` in
`src/config.hpp`, rebuild (`build.bat`), and ship `TsukiyomiLauncher.exe`.
(For quick testing you can instead put `github_token = ...` in `launcher.ini`, but
never ship that file with a real token.)

## License keys

`keys.json` already contains 5 keys (plaintext in `KEYS_PLAINTEXT.txt`, which you
keep — it is NOT pushed). To mint more, hash `sha256("tsukiyomi::Hassle::v1" | KEY)`
and add `"<hash>": { "hwid": "", "ts": "", "note": "" }`. Blank a `hwid` to reset a key.

Flow for the user: enter key once → it binds to their HWID (written to GitHub) and is
remembered in the registry for silent auto-login next time. A key used on a second PC
is rejected; the launcher prints that PC's HWID so you can reset it.

## Behaviour (config.hpp)
`kAutoDeepScan`, `kAutoStartHelper`, `kAutoLaunchGame` are all on — no questions.
`--path <exe>` forces the game path; `--no-launch` skips the game launch.

## Build
MSVC (your default): *x64 Native Tools Command Prompt* → `build.bat`, or CMake.
The shipped `TsukiyomiLauncher.exe` was cross-built with mingw-w64 (same Win32 APIs:
WinHTTP, registry, console VT) and runs as-is. Links `winhttp advapi32 shell32`.

## Re-obfuscating the scripts — IMPORTANT
`main.lua` loads `cheat_core.lua` at runtime; your `tslock.exe` always names its
decoder `__tsG`, so obfuscating BOTH with the exe collides them (second load
overwrites the first, keys differ, strings decode wrong). This payload was built
with distinct decoders (`__tsG_m`, `__tsG_c`) via `tslock.py`'s `obfuscate(gdec=...)`.
After re-obfuscating, regenerate `payload/manifest.json` (sha256 per file) or the
launcher's verification will abort the install.

— @CUMBOL_BLACTI
