#!/bin/bash
#
# ath11k: auf Mesh-Interfaces die volle A-MPDU-Laenge ankuendigen (Julius
# Bairaktaris, linux-wireless, 23.12.2026, am 26.12.2026 zurueckgezogen,
# soll gebuendelt wiederkommen).
#
# Am Geraet getestet 28.12.2026 (zwei MR80X v2, zusammen mit
# mac80211-mesh-hw-ba-remove-sta.sh, Werte in der README).
#
# ath11k_mac_filter_he_cap_mesh() loescht zwei Bits im falschen Oktett. Dort
# ist 0x10 das obere Bit der "Maximum A-MPDU Length Exponent Extension": Ein
# Radio, das 3 kann, kuendigt im Mesh 1 an, und die Nachbarn senden ihm nur
# ein Viertel der moeglichen A-MPDU-Laenge. Am MR80X v2 nachgesehen
# (27.12.2026): Mesh meldet 1, AP 3. Der Anteil am Durchsatz ist nicht
# einzeln gemessen.
#
# Legt den Patch nur ab: das mac80211-Paket wendet patches/ath11k/ beim Bau
# selbst an. Geprueft 28.12.2026: greift ohne Fuzz auf backports 6.18.67
# (OpenWrt 25.12.7) nach allen anderen Patches, uebersetzt fuer arm64.
#
# Abschalten: Zeile in apply.sh entfernen, nichts anderes haengt daran.
#
# Wird aus dem Gluon-Verzeichnis heraus aufgerufen, so wie apply.sh es tut.

. "$(dirname "${BASH_SOURCE[0]}")/../lib-patch.sh"

KPATCH="983-wifi-ath11k-keep-the-maximum-A-MPDU-length-of-mesh-interfaces.patch"
PKGDIR="package/kernel/mac80211"
TARGET="$PKGDIR/patches/ath11k/$KPATCH"
BACKPORTS="6.18.67"

echo "ath11k: auf Mesh-Interfaces die volle A-MPDU-Laenge ankuendigen"

enter_dir openwrt

# Geprueft ist der Patch nur gegen diese backports-Version; bei einem anderen
# Stand neu pruefen statt blind ablegen.
grep -q "^PKG_VERSION:=$BACKPORTS\$" "$PKGDIR/Makefile" \
  || patch_abort "$PKGDIR/Makefile hat nicht PKG_VERSION:=$BACKPORTS - $KPATCH neu pruefen."

if [ -f "$TARGET" ] && cmp -s "$PATCH_DIR/$KPATCH" "$TARGET"; then
  echo "  $TARGET: liegt bereits im Baum."
else
  [ -d "$(dirname "$TARGET")" ] \
    || patch_abort "$(dirname "$TARGET") gibt es nicht - passt der Pfad noch zum Baum?"
  cp "$PATCH_DIR/$KPATCH" "$TARGET" || patch_abort "$KPATCH liess sich nicht kopieren."
  echo "  $TARGET: kopiert."
fi
