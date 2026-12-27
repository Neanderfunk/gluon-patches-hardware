#!/bin/bash
#
# ath11k: eigener Fragment-Cache fuer die RXDMA-Ringe (Mark Ruvald Pedersen,
# Fassung von Sahil Bakshi aus OpenWrt-PR 27477, offen).
#
# Gleiches Problem wie bei ath10k-rx-ring-frag-cache.sh: Die Buffer der
# RXDMA-Ringe kommen aus dem Fragment-Cache der CPU und liegen dort zwischen
# kurzlebigen Paketen. Jeder Buffer kann dann einen ganzen 32-KB-Block
# festhalten. Gemessen 27.12.2026 am MR80X v2 (IPQ5018, SMALLBUFFERS): rund
# 18 MB in den ersten Sekunden mit Mesh-Verkehr.
#
# Der Patch setzt voraus, dass ath11k_core_reconfigure_on_crash() IRQs und NAPI
# vor dem Abbau abschaltet; das ist in backports 6.18.67 so.
#
# Legt den Patch nur ab: das mac80211-Paket wendet patches/ath11k/ beim Bau
# selbst an, nach 950 (SMALLBUFFERS), 980 und 981. Geprueft 27.12.2026: greift
# ohne Fuzz auf backports 6.18.67 von OpenWrt 25.12.7 (mit
# devices/mercusys-mr80x-v2), uebersetzt fuer arm64 mit SMALLBUFFERS und fuer
# MIPS. Am Geraet getestet 27.12.2026 (26122719bro, Werte in der README).
#
# Wird aus dem Gluon-Verzeichnis heraus aufgerufen, so wie apply.sh es tut.

. "$(dirname "${BASH_SOURCE[0]}")/../lib-patch.sh"

KPATCH="982-wifi-ath11k-use-private-page-frag-caches-for-rxdma.patch"
PKGDIR="package/kernel/mac80211"
TARGET="$PKGDIR/patches/ath11k/$KPATCH"
BACKPORTS="6.18.67"

echo "ath11k: eigener Fragment-Cache fuer die RXDMA-Ringe"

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
