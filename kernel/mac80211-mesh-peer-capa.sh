#!/bin/bash
#
# mac80211: dem Treiber geaenderte Faehigkeiten eines Mesh-Peers melden
# (Florian Maurer, wireless-next, patchwork 14930301, eingereicht
# 01.11.2026, upstream noch offen).
#
# Tritt ein Mesh-Peer neu bei, waehrend sein Stationseintrag bestehen
# bleibt, uebernimmt mac80211 die neuen Raten und HT/VHT/HE-Faehigkeiten,
# meldet sie aber nur einer Software-Ratensteuerung (minstrel: ath9k,
# mt7603, mt76x0/x2, mt7615). Bei Hardware-Ratensteuerung
# (IEEE80211_HW_HAS_RATE_CONTROL: ath10k, ath11k, mt7915 samt MT7981/MT7986)
# erfaehrt der Treiber nichts, die Firmware sendet weiter mit den Raten
# des ersten Kontakts, z. B. mit 54 Mbit/s, wenn der Peer zuerst ohne HT
# gesehen wurde, bis der Eintrag geloescht wird. Im Quelltext stand dazu
# "FIXME: this check is wrong without SW rate control" (in 6.12 ohne den
# Kommentar).
#
# Angepasster Backport, nicht unveraendert: 6.12 hat drv_sta_rc_update()
# und rate_control_rate_init(sta) statt der link-Varianten, rx_nss leitet
# dort rate_control_rate_init() ab. Umsetzung wie IBSS in 6.12
# (ieee80211_update_sta_info). Einzelheiten im Patchkopf.
#
# Legt den Patch nur ab: das mac80211-Paket wendet patches/subsys/ beim
# Bau selbst an. Setzt auf 980 (mac80211-mesh-ba-teardown.sh) auf, das
# dieselbe Datei aendert. Geprueft 18.12.2026: greift ohne Fuzz auf
# backports 6.12.96 nach build/ und subsys/ (nach 980, vor 995) des Gluon-
# Pins ac283dfb; mac80211 fuer qualcommax-ipq50xx gebaut (Kompiliertest).
#
# Wird aus dem Gluon-Verzeichnis heraus aufgerufen, so wie apply.sh es tut.

. "$(dirname "${BASH_SOURCE[0]}")/../lib-patch.sh"

KPATCH="981-wifi-mac80211-mesh-notify-driver-of-peer-capability-changes.patch"
PKGDIR="package/kernel/mac80211"
TARGET="$PKGDIR/patches/subsys/$KPATCH"
BACKPORTS="6.12.96"

echo "mac80211: geaenderte Faehigkeiten eines Mesh-Peers an den Treiber melden"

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
