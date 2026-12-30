#!/bin/bash
#
# ath10k: eigener Fragment-Cache fuer die RX-Ringe (spart RAM).
#
# Gleiches Problem wie bei ag71xx-rx-ring-frag-cache.sh: Die Buffer der
# RX-Ringe kommen aus dem Fragment-Cache der CPU und liegen dort zwischen
# kurzlebigen Paketen. Jeder Buffer kann dann einen ganzen 32-KB-Block
# festhalten, bis zu 32 MB je Radio statt 2,5 MB. Gemessen 27.12.2026: rund
# 11 MB am Archer C7 v5 (128 MB), 10 MB am WS-AP3825i, 36 MB an der
# FRITZ!Box 4040 mit zwei Radios. Einzelheiten im Patchkopf.
#
# Gilt fuer kmod-ath10k und kmod-ath10k-smallbuffers. Fuer ath10k-ct gibt es
# ath10k-ct-rx-ring-frag-cache.sh.
#
# Legt den Patch nur ab: das mac80211-Paket wendet patches/ath10k/ beim Bau
# selbst an, nach 990 (SMALLBUFFERS) und 991 aus OpenWrt. Geprueft 27.12.2026:
# greift ohne Fuzz auf backports 6.18.67 von OpenWrt 25.12.7, uebersetzt fuer
# ath79 (auch mit SMALLBUFFERS) und arm64. Am Geraet getestet 27.12.2026
# (26122719bro, Werte in der README).
#
# Wird aus dem Gluon-Verzeichnis heraus aufgerufen, so wie apply.sh es tut.

. "$(dirname "${BASH_SOURCE[0]}")/../lib-patch.sh"

KPATCH="992-ath10k-own-frag-cache-for-rx-rings.patch"
PKGDIR="package/kernel/mac80211"
TARGET="$PKGDIR/patches/ath10k/$KPATCH"
BACKPORTS="6.18.67"

echo "ath10k: eigener Fragment-Cache fuer die RX-Ringe"

enter_dir openwrt

# Geprueft ist der Patch nur gegen diese backports-Version; bei einem anderen
# Stand neu pruefen statt blind ablegen.
grep -q "^PKG_VERSION:=$BACKPORTS\$" "$PKGDIR/Makefile" \
  || patch_abort "$PKGDIR/Makefile hat nicht PKG_VERSION:=$BACKPORTS - $KPATCH neu pruefen."

# Eine veraltete Kopie aus einem frueheren Lauf (unversioniert, ueberlebt
# git reset) wird ersetzt.
if [ -f "$TARGET" ] && cmp -s "$PATCH_DIR/$KPATCH" "$TARGET"; then
  echo "  $TARGET: liegt bereits im Baum."
else
  [ -d "$(dirname "$TARGET")" ] \
    || patch_abort "$(dirname "$TARGET") gibt es nicht - passt der Pfad noch zum Baum?"
  cp "$PATCH_DIR/$KPATCH" "$TARGET" || patch_abort "$KPATCH liess sich nicht kopieren."
  echo "  $TARGET: kopiert."
fi
