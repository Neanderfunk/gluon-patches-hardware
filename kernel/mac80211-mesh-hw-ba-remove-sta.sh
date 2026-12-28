#!/bin/bash
#
# mac80211: Station eines Mesh-Peers entfernen, sobald sein Link ESTAB
# verlaesst, wenn die Firmware die Sende-Aggregation fuehrt (eigener Patch).
#
# Am Geraet getestet 28.12.2026: ath11k (MR80X v2) und ath10k (FRITZ!Box 4040),
# Werte in der README. ath10k-ct am Geraet nicht getestet.
#
# Fehlerbild (Testaufbau, 27.12.2026, zwei MR80X v2, 5 GHz, offenes Mesh):
# Startet ein Geraet sein Radio neu, sendet das andere, durchlaufende danach
# nur noch mit 25 bis 34 statt 120 bis 151 Mbit/s (TCP) zu ihm. Der Empfaenger
# zaehlt "Frame 2k jump". "iw dev <mesh> station del <Nachbar>" am Sender
# heilt sofort.
#
# Ursache: 980 (mac80211-mesh-ba-teardown.sh) baut die Block-Ack-Sitzungen ab.
# Bei Treibern mit IEEE80211_HW_TX_AMPDU_SETUP_IN_HW kennt mac80211 die
# Sendesitzungen aber nicht, die Firmware fuehrt sie selbst und behaelt den
# alten Stand. Deshalb hier: Station entfernen, der naechste Beacon oder OPEN
# des Nachbarn legt sie neu an, auch in der Firmware.
#
# Wirkt auf ath10k, ath10k-ct und ath11k, die alle das Kennzeichen setzen.
# ath9k und mt76 behalten das Verhalten von 980. Nur fuer Mesh mit der
# Peering-Verwaltung im Kernel (offenes Mesh), nicht fuer SAE ueber
# wpa_supplicant.
#
# Legt den Patch nur ab: das mac80211-Paket wendet patches/subsys/ beim Bau
# selbst an. Setzt auf 980 auf. Geprueft 28.12.2026: greift ohne Fuzz auf
# backports 6.18.67 (OpenWrt 25.12.7) nach allen anderen Patches, uebersetzt
# fuer ath79 und arm64, mit mac80211_hwsim getestet (x86).
#
# Abschalten: Zeile in apply.sh entfernen, nichts anderes haengt daran.
#
# Wird aus dem Gluon-Verzeichnis heraus aufgerufen, so wie apply.sh es tut.

. "$(dirname "${BASH_SOURCE[0]}")/../lib-patch.sh"

KPATCH="983-wifi-mac80211-mesh-remove-station-when-the-device-runs-TX-BA.patch"
PKGDIR="package/kernel/mac80211"
TARGET="$PKGDIR/patches/subsys/$KPATCH"
BACKPORTS="6.18.67"

echo "mac80211: Mesh-Station entfernen, wenn die Firmware die Sende-Aggregation fuehrt"

enter_dir openwrt

# Geprueft ist der Patch nur gegen diese backports-Version; bei einem anderen
# Stand neu pruefen statt blind ablegen.
grep -q "^PKG_VERSION:=$BACKPORTS\$" "$PKGDIR/Makefile" \
  || patch_abort "$PKGDIR/Makefile hat nicht PKG_VERSION:=$BACKPORTS - $KPATCH neu pruefen."

[ -f "$PKGDIR/patches/subsys/980-wifi-mac80211-mesh-tear-down-BA-sessions-when-the-peer-link-goes-down.patch" ] \
  || patch_abort "980 (mac80211-mesh-ba-teardown.sh) fehlt - $KPATCH setzt darauf auf."

if [ -f "$TARGET" ] && cmp -s "$PATCH_DIR/$KPATCH" "$TARGET"; then
  echo "  $TARGET: liegt bereits im Baum."
else
  [ -d "$(dirname "$TARGET")" ] \
    || patch_abort "$(dirname "$TARGET") gibt es nicht - passt der Pfad noch zum Baum?"
  cp "$PATCH_DIR/$KPATCH" "$TARGET" || patch_abort "$KPATCH liess sich nicht kopieren."
  echo "  $TARGET: kopiert."
fi
