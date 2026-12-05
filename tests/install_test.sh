#!/usr/bin/env bash
# install.sh against a pretend Paymenter folder: a first install, an update
# (the version before kept), a version that doesn't parse (nothing changed),
# and the swap failing halfway (the installed version put back).
#
#   bash tests/install_test.sh
set -uo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
fails=0
check() { if eval "$2"; then echo "  ok    $1"; else echo "  FAIL  $1"; fails=$((fails + 1)); fi; }

# A copy of the repository whose extension the tests can change.
REPO="$WORK/repo"
mkdir -p "$REPO"
cp -r "$ROOT/install.sh" "$ROOT/extensions" "$REPO/"
PM="$WORK/paymenter"
mkdir -p "$PM/extensions/Others" "$PM/extensions/Servers/Wizarr"
OTHERS="$PM/extensions/Others"
run() { bash "$REPO/install.sh" "$PM" > "$WORK/out" 2>&1; }

echo
echo "install.sh"
echo
run; status=$?
check "a first install" '[ $status = 0 ] && diff -rq "$REPO/extensions/Others/PaywarrStats" "$OTHERS/PaywarrStats" >/dev/null'
check "no version before, no temporary folders left" '[ ! -e "$OTHERS/.PaywarrStats.previous" ] && [ -z "$(find "$OTHERS" -maxdepth 1 -name ".PaywarrStats.new.*" -o -maxdepth 1 -name ".PaywarrStats.old.*")" ]'
check "Docker: says to restart" 'grep -q "docker compose restart paymenter" "$WORK/out"'

echo "// v2" >> "$REPO/extensions/Others/PaywarrStats/PeopleStats.php"
run; status=$?
check "an update" '[ $status = 0 ] && grep -q "// v2" "$OTHERS/PaywarrStats/PeopleStats.php"'
check "the version before kept" '[ -f "$OTHERS/.PaywarrStats.previous/PeopleStats.php" ] && ! grep -q "// v2" "$OTHERS/.PaywarrStats.previous/PeopleStats.php"'
check "and said" 'grep -q "The version before is kept" "$WORK/out"'

if command -v php >/dev/null 2>&1; then
  cp "$REPO/extensions/Others/PaywarrStats/PeopleStats.php" "$WORK/good.php"
  echo "<?php function (" > "$REPO/extensions/Others/PaywarrStats/PeopleStats.php"
  run; status=$?
  check "a file that doesn't parse: refused" '[ $status != 0 ] && grep -q "Does not parse: PeopleStats.php" "$WORK/out"'
  check "the installed version untouched" 'grep -q "// v2" "$OTHERS/PaywarrStats/PeopleStats.php" && grep -q "nothing was changed" "$WORK/out"'
  check "no temporary folders left" '[ -z "$(find "$OTHERS" -maxdepth 1 -name ".PaywarrStats.new.*")" ]'
  cp "$WORK/good.php" "$REPO/extensions/Others/PaywarrStats/PeopleStats.php"
fi

# The new version can't be moved in (a mv that refuses it): the installed one goes back.
mkdir -p "$WORK/bin"
cat > "$WORK/bin/mv" <<'MV'
#!/bin/bash
case "$1" in *.PaywarrStats.new.*) echo "mv: refused (test)" >&2; exit 1 ;; esac
exec /bin/mv "$@"
MV
chmod +x "$WORK/bin/mv"
echo "// v3" >> "$REPO/extensions/Others/PaywarrStats/PeopleStats.php"
PATH="$WORK/bin:$PATH" run; status=$?
check "the swap fails halfway: an error" '[ $status != 0 ]'
check "the installed version is back in place" '[ -f "$OTHERS/PaywarrStats/PaywarrStats.php" ] && grep -q "// v2" "$OTHERS/PaywarrStats/PeopleStats.php" && ! grep -q "// v3" "$OTHERS/PaywarrStats/PeopleStats.php"'
check "and said" 'grep -q "the version that was installed is back in place" "$WORK/out"'
check "nothing left beside it" '[ -z "$(find "$OTHERS" -maxdepth 1 \( -name ".PaywarrStats.new.*" -o -name ".PaywarrStats.old.*" \))" ]'

echo
if [ "$fails" -gt 0 ]; then echo "$fails failed"; exit 1; fi
echo "All install checks passed."
