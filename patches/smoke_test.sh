#!/bin/bash
# delta smoke test: --version, plus a real diff render.
# Output goes to a file (shell $() capture under _BPXK_AUTOCVT converts
# to EBCDIC); the file is untagged and matched as raw bytes.
DELTA="$1"
[ -x "$DELTA" ] || { echo "SMOKE_TOTAL=1 FAIL (binary missing)"; exit 1; }
export LIBPATH="${ZOSLIB_HOME:-/home/haritha/zopen_23may/zopen/usr/local/zopen/zoslib/zoslib-v4.0.5.20260618_120743.zos/lib}:${LIBPATH}"
"$DELTA" --version > /dev/null 2>&1 || { echo "SMOKE_TOTAL=1 FAIL (--version non-zero)"; exit 1; }
TMP=$(mktemp /tmp/delta_smoke.XXXXXX) || { echo "SMOKE_TOTAL=1 FAIL (mktemp)"; exit 1; }
# pre-tag as binary so zoslib's CLIB override does not ASCII->EBCDIC convert
chtag -b "$TMP" 2>/dev/null
printf 'diff --git a/f b/f\nindex 111..222 100644\n--- a/f\n+++ b/f\n@@ -1 +1 @@\n-old line\n+new line\n' | "$DELTA" > "$TMP" 2>/dev/null
chtag -r "$TMP" 2>/dev/null
# match ASCII "new" (6e6577) as raw hex bytes - immune to codepage issues
echo "DEBUG size=$(wc -c < "$TMP") odhead=$(od -An -tx1 "$TMP" 2>/dev/null | head -2 | tr -d "\n")"
if od -An -tx1 "$TMP" 2>/dev/null | tr -d " \n" | grep -q "6e6577"; then
  echo "SMOKE_TOTAL=1 ok"
  rm -f "$TMP"
  exit 0
else
  echo "SMOKE_TOTAL=1 FAIL (no diff output)"
  rm -f "$TMP"
  exit 1
fi
