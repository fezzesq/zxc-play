# tsukiyomi (backend)

Served to the tsukiyomi launcher. Do not hand-edit while the launcher is running.

- `payload/manifest.json` — file list + sizes + sha256
- `payload/Tsukiyomi/` — the obfuscated mod the launcher deploys
- `keys.json` — license keys as `sha256("tsukiyomi::Hassle::v1" | KEY)` → `{hwid, ts, note}`.
  The plaintext keys are never stored here. First machine to use a key binds its HWID;
  other machines with the same key are rejected. To reset a key, blank its `hwid`.
