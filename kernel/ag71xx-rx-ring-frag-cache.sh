#!/bin/bash
#
# ag71xx: eigener Fragment-Cache fuer den RX-Ring (spart RAM auf ath79).
#
# Der RX-Ring nimmt seine Buffer aus dem Fragment-Cache der CPU, den auch
# ath9k benutzt. Bei wenig Verkehr am Kabel und viel im WLAN haelt dann fast
# jeder der 256 Buffer einen eigenen 32-KB-Block fest, bis zu 8 MB je MAC statt
# 0,5 MB. Gemessen am TL-WR1043ND v2 (64 MB): rund 13 MB in beiden Ringen.
# Einzelheiten im Patchkopf.
#
# Aendert dieselbe Datei wie ag71xx-rx-ring-no-bug.sh (950), aber andere
# Stellen; die Reihenfolge ergibt sich aus der Nummer.
#
# Wird aus dem Gluon-Verzeichnis heraus aufgerufen, so wie apply.sh es tut.

. "$(dirname "${BASH_SOURCE[0]}")/../lib-patch.sh"

KPATCH="951-ag71xx-rx-ring-own-frag-cache.patch"
TARGET="target/linux/ath79/patches-6.12/$KPATCH"

echo "ag71xx: eigener Fragment-Cache fuer den RX-Ring"

enter_dir openwrt

# Eine vorhandene, aber veraltete Kopie (aus einem frueheren Lauf,
# unversioniert, ueberlebt git reset) wird ersetzt.
if [ -f "$TARGET" ] && cmp -s "$PATCH_DIR/$KPATCH" "$TARGET"; then
  echo "  $TARGET: liegt bereits im Baum."
else
  [ -d "$(dirname "$TARGET")" ] \
    || patch_abort "$(dirname "$TARGET") gibt es nicht - passt der Pfad noch zum Baum?"
  cp "$PATCH_DIR/$KPATCH" "$TARGET" || patch_abort "$KPATCH liess sich nicht kopieren."
  echo "  $TARGET: kopiert."
fi

# Der Patch muss auf den Treiber passen, sonst scheitert erst der Kernelbau.
# Probe gegen die Quelle unter files/ (dieselbe Datei, anderer Praefix).
DRV="target/linux/ath79/files"
( cd "$DRV" && patch -p1 -s -f --dry-run "${PATCH_STRICT[@]}" < "$PATCH_DIR/$KPATCH" >/dev/null ) \
  || patch_abort "$KPATCH passt nicht auf $DRV/drivers/net/ethernet/atheros/ag71xx/."
