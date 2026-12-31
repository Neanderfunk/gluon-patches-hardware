#!/bin/bash
#
# ath9k: zwei Fehlerbehebungen aus Linux main, die in backports 6.18.67 fehlen.
#
# 990 (Commit 15a174764be1, in 6.18.y seit 19.12.2026): Nach 6.36 Tagen
#     Laufzeit rechnet der Treiber den Beacon-Slot falsch aus, jeder BSS sendet
#     seinen Beacon dann 12.8 ms zu spaet, nach jeweils weiteren 6.36 Tagen
#     noch einmal so viel. Clients mit Stromsparen verpassen ihn. Betrifft jeden
#     AP und jedes Mesh.
# 991 (Commit b1fd0a400f4e, nicht in 6.18.y): Pakete ausserhalb von A-MPDUs,
#     die der TX-Filter fuer schlafende Clients abfaengt, gehen verloren statt
#     noch einmal gesendet zu werden. Der Filter trifft auch wache Clients im
#     selben Achterblock des Key-Cache. Upstream gemessen am Archer C7 v5:
#     45 % Verlust zu einem 802.11g-Client neben mehreren schlafenden.
#
# Legt die Patches nur ab: das mac80211-Paket wendet patches/ath9k/ beim Bau
# selbst an. Beide sind unveraendert aus Linux uebernommen. Geprueft 31.12.2026:
# greifen ohne Fuzz auf backports 6.18.67 nach allen Patches aus build/,
# subsys/, ath/, ath5k/ und ath9k/ von OpenWrt 25.12.7, fuer ath79 uebersetzt.
# Am Geraet nicht getestet.
#
# Beim naechsten backports-Stand bricht das Skript ab. Dann nachsehen, welcher
# der beiden schon enthalten ist (990 kommt mit dem naechsten 6.18.y).
#
# Wird aus dem Gluon-Verzeichnis heraus aufgerufen, so wie apply.sh es tut.

. "$(dirname "${BASH_SOURCE[0]}")/../lib-patch.sh"

KPATCHES=(
  990-wifi-ath9k-fix-beacon-slot-selection-once-TSF-exceeds-2-39-us.patch
  991-wifi-ath9k-let-mac80211-handle-filtered-non-aggregated-frames.patch
)
PKGDIR="package/kernel/mac80211"
BACKPORTS="6.18.67"

echo "ath9k: Beacon-Slot nach 6.36 Tagen, verlorene Pakete neben schlafenden Clients"

enter_dir openwrt

# Geprueft sind die Patches nur gegen diese backports-Version; bei einem anderen
# Stand neu pruefen statt blind ablegen.
grep -q "^PKG_VERSION:=$BACKPORTS\$" "$PKGDIR/Makefile" \
  || patch_abort "$PKGDIR/Makefile hat nicht PKG_VERSION:=$BACKPORTS - ath9k-Patches neu pruefen."

[ -d "$PKGDIR/patches/ath9k" ] \
  || patch_abort "$PKGDIR/patches/ath9k gibt es nicht - passt der Pfad noch zum Baum?"

# Eine veraltete Kopie aus einem frueheren Lauf (unversioniert, ueberlebt
# git reset) wird ersetzt.
for KPATCH in "${KPATCHES[@]}"; do
  TARGET="$PKGDIR/patches/ath9k/$KPATCH"
  if [ -f "$TARGET" ] && cmp -s "$PATCH_DIR/$KPATCH" "$TARGET"; then
    echo "  $TARGET: liegt bereits im Baum."
  else
    cp "$PATCH_DIR/$KPATCH" "$TARGET" || patch_abort "$KPATCH liess sich nicht kopieren."
    echo "  $TARGET: kopiert."
  fi
done
