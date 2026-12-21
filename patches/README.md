# deltaport patches

## zos.patch
Applied to the git-delta v0.25.0 source for z/OS cross-compilation:

1. **Cargo.toml**:
   - bat features: `regex-fancy` (pure Rust) instead of `regex-onig`;
     `paging` dropped (delta does its own pager spawning)
   - default features `gitu`/`rgi` (TUI modes) disabled
   - `terminal-colorsaurus` requirement aligned to 1.0.3 (single stub
     version for both delta's and bat's edges)
   - `[profile.release] lto = false`; `[patch.crates-io]` overlay section
2. **src/main.rs**: rustc 1.86-nightly feature gates
   (round_char_boundary, unsigned_is_multiple_of)

## Native C dependencies (linked on z/OS)
- **libgit2 1.9.4** — same natively-built archive as gituiport
- **oniguruma** — zopen's native `libonig.a` (bat's syntect regex
  backend via the onig crate)

## New z/OS crate overlays (on LoP, ~/rust_overlays/)
- **minus-zos** — write-through pager stub (content goes to stdout;
  no interactive pager on z/OS)
- **terminal-size-zos** — libc ioctl(TIOCGWINSZ) port
- **terminal-colorsaurus-zos** — stub; reports Dark (no OSC queries)
- **ctrlc-zos** — no-op signal handler registration
Plus the existing overlays (libc, tempfile, time, time-macros, plist,
git2, encoding_rs).

## smoke_test.sh (not a patch)
Renders a fixed unified diff through delta; the output file is
pre-tagged binary (zoslib's CLIB override would otherwise ASCII->EBCDIC
convert shell-tagged files) and matched on raw ASCII bytes.
