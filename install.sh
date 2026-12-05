#!/bin/bash
# Installs Paywarr Stats into Paymenter.
#
#   bash install.sh                      # Paymenter in /opt/paymenter
#   bash install.sh /var/www/paymenter   # Paymenter somewhere else
#   bash install.sh ~/paymenter          # Docker: the folder with Paymenter's
#                                        # docker-compose.yml and extensions/
#
# Safe to run again after updating this repository. The new version is copied
# and checked in a folder beside the installed one first, and only then put in
# its place; the version it replaces is kept as extensions/Others/.PaywarrStats.previous.
# If anything fails on the way, the installed version stays (or is put back).

set -euo pipefail

PAYMENTER="${1:-/opt/paymenter}"
PAYMENTER="${PAYMENTER%/}"
SOURCE="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/extensions/Others/PaywarrStats"
EXTENSIONS="$PAYMENTER/extensions"
TARGET="$EXTENSIONS/Others/PaywarrStats"
PREVIOUS="$EXTENSIONS/Others/.PaywarrStats.previous"

if [ ! -f "$SOURCE/PaywarrStats.php" ]; then
  echo "Cannot find the extension at $SOURCE" >&2
  exit 1
fi
if [ ! -d "$EXTENSIONS/Others" ]; then
  echo "No extensions/Others folder in $PAYMENTER." >&2
  echo "Give the folder that holds Paymenter's extensions/ folder: bash install.sh /path/to/paymenter" >&2
  exit 1
fi
if [ ! -d "$EXTENSIONS/Servers/Wizarr" ]; then
  echo "Note: Paywarr (extensions/Servers/Wizarr) is not installed. Paywarr Stats needs it to know" >&2
  echo "which media server users belong to which customer: https://github.com/Lolles1911/Paywarr" >&2
fi

# 1. The new version in a folder beside the installed one (same disk, so the
#    swap below is a rename). A dot folder: Paymenter doesn't list it.
STAGE="$(mktemp -d "$EXTENSIONS/Others/.PaywarrStats.new.XXXXXX")"
MOVED=""
finish() {
  status=$?
  if [ "$status" -ne 0 ]; then
    # Put the installed version back if it was already moved aside.
    if [ -n "$MOVED" ] && [ ! -e "$TARGET" ] && [ -d "$MOVED" ]; then
      mv "$MOVED" "$TARGET" && echo "Something failed; the version that was installed is back in place." >&2
    elif [ -z "$MOVED" ]; then
      echo "Something failed; nothing was changed in $TARGET." >&2
    else
      echo "The new version is installed, but the one before is left in $MOVED." >&2
    fi
  fi
  rm -rf "$STAGE"
  exit "$status"
}
trap finish EXIT

cp -r "$SOURCE"/. "$STAGE"/
# Same owner as the extensions Paymenter put there itself.
chown -R --reference="$EXTENSIONS/Others" "$STAGE"
chmod -R 755 "$STAGE"

# 2. Every file copied, and each PHP file parses (where PHP is installed here).
if ! diff -rq "$SOURCE" "$STAGE" >/dev/null; then
  echo "The copy in $STAGE differs from $SOURCE (disk full?)." >&2
  exit 1
fi
if command -v php >/dev/null 2>&1; then
  while IFS= read -r -d '' file; do
    if ! php -l "$file" >/dev/null 2>&1; then
      echo "Does not parse: ${file#"$STAGE"/}" >&2
      php -l "$file" >&2 || true
      exit 1
    fi
  done < <(find "$STAGE" -name '*.php' -print0)
fi

# 3. Swap: the installed version aside, the new one in its place.
if [ -e "$TARGET" ]; then
  ASIDE="$EXTENSIONS/Others/.PaywarrStats.old.$$"
  mv "$TARGET" "$ASIDE"
  MOVED="$ASIDE"
fi
mv "$STAGE" "$TARGET"
if [ -n "$MOVED" ]; then
  rm -rf "$PREVIOUS"
  mv "$MOVED" "$PREVIOUS"
  MOVED=""
fi

echo "Installed to $TARGET."
[ -d "$PREVIOUS" ] && echo "The version before is kept in $PREVIOUS (to go back: swap the two folders)."

if [ -f "$PAYMENTER/artisan" ] && command -v php >/dev/null 2>&1; then
  # As the user that owns storage/ (usually www-data): run as root, artisan can
  # leave root-owned files behind that the web server then cannot write.
  OWNER="$(stat -c %U "$PAYMENTER/storage")"
  RELOAD="cd '$PAYMENTER' && php artisan optimize:clear >/dev/null"
  if { [ "$(id -un)" = "$OWNER" ] && bash -c "$RELOAD"; } || su -s /bin/bash "$OWNER" -c "$RELOAD"; then
    echo "Paymenter's caches cleared."
  else
    echo "Could not clear Paymenter's caches. Run:" >&2
    echo "  su -s /bin/bash $OWNER -c \"cd $PAYMENTER && php artisan optimize:clear\"" >&2
  fi
else
  echo
  echo "No artisan here, so this is probably Docker. Restart Paymenter, from the folder with its docker-compose.yml:"
  echo "  docker compose restart paymenter"
fi
echo "First time? Admin -> Extensions -> Available Extensions -> Paywarr Stats -> Install (see the README)."
