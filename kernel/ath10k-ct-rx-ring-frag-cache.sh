#!/bin/bash
#
# ath10k-ct: eigener Fragment-Cache fuer die RX-Ringe (spart RAM).
#
# Dieselbe Aenderung wie ath10k-rx-ring-frag-cache.sh, aber fuer den Treiber
# ath10k-ct. Der ist ein eigenes Paket mit eigenem Quelltext und legt seine
# Buffer genauso an. Gluon laesst ihn bei QCA9888 auf ath79 und bei QCA9980
# auf ipq806x stehen, zum Beispiel am Archer C6 v2.
#
# Gilt fuer kmod-ath10k-ct und kmod-ath10k-ct-smallbuffers.
#
# Legt den Patch nur ab: das Paket ath10k-ct wendet patches/ beim Bau selbst
# an. Geprueft 30.12.2026: greift ohne Fuzz auf bb84e1597474 (Fassung
# ath10k-6.18, OpenWrt 25.12.7) nach allen Patches des Pakets, uebersetzt fuer
# ipq40xx (gcc, gelinkt) und ath79, je mit und ohne SMALLBUFFERS. TEST: am
# Geraet nicht getestet.
#
# Abschalten: Zeile in apply.sh entfernen, nichts anderes haengt daran.
#
# Wird aus dem Gluon-Verzeichnis heraus aufgerufen, so wie apply.sh es tut.

. "$(dirname "${BASH_SOURCE[0]}")/../lib-patch.sh"

KPATCH="992-ath10k-ct-own-frag-cache-for-rx-rings.patch"
PKGDIR="package/kernel/ath10k-ct"
TARGET="$PKGDIR/patches/$KPATCH"
STAND="bb84e1597474a6db26f7681d6765fd3e69fff37e"
FASSUNG="-6.18"

echo "ath10k-ct: eigener Fragment-Cache fuer die RX-Ringe"

enter_dir openwrt

# Geprueft ist der Patch nur gegen diesen Stand und diese Fassung des
# Treibers; bei einem anderen neu pruefen statt blind ablegen.
grep -q "^PKG_SOURCE_VERSION:=$STAND\$" "$PKGDIR/Makefile" \
  || patch_abort "$PKGDIR/Makefile hat nicht PKG_SOURCE_VERSION:=$STAND - $KPATCH neu pruefen."
grep -q "^CT_KVER=\"$FASSUNG\"\$" "$PKGDIR/Makefile" \
  || patch_abort "$PKGDIR/Makefile hat nicht CT_KVER=\"$FASSUNG\" - $KPATCH neu pruefen."

if [ -f "$TARGET" ] && cmp -s "$PATCH_DIR/$KPATCH" "$TARGET"; then
  echo "  $TARGET: liegt bereits im Baum."
else
  [ -d "$(dirname "$TARGET")" ] \
    || patch_abort "$(dirname "$TARGET") gibt es nicht - passt der Pfad noch zum Baum?"
  cp "$PATCH_DIR/$KPATCH" "$TARGET" || patch_abort "$KPATCH liess sich nicht kopieren."
  echo "  $TARGET: kopiert."
fi
