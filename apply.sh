#!/bin/bash
#
# apply.sh <pre-update|post-update>
#
# Wendet die Patches dieses Repos auf einen Gluon-Baum an, in fester
# Reihenfolge. Aufruf aus dem Gluon-Verzeichnis, einmal je Phase:
#
#   cd gluon
#   <dieses Repo>/apply.sh pre-update     vor  "make update"
#   make update
#   <dieses Repo>/apply.sh post-update    nach "make update"
#
# pre-update legt Dateien unter patches/openwrt oder patches/packages im
# Gluon-Baum ab, die "make update" per "git am" auf die Module einspielt.
# Alles andere, insbesondere jeder Patch am OpenWrt-Baum, gehoert nach
# post-update: "make update" setzt die Module neu auf.
#
# Bricht beim ersten fehlgeschlagenen Skript ab. Einzelne Skripte lassen sich
# genauso allein aufrufen, muessen dann aber die Reihenfolge einhalten, die die
# README unter "Abhaengigkeiten" nennt.

set -o errexit -o nounset -o pipefail

REPO_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# OpenWrt-Backports und Paket-Patches: legen ihre Commits unter
# patches/openwrt ab, "make update" spielt sie per git am ein. Die Praefixe
# (5160, 5700, 5710) legen die Reihenfolge fest, nicht diese Liste.
PRE_UPDATE=(
  devices/mercusys-mr80x-v2/openwrt.sh        # Mercusys MR80X v2 / MR3000X v2.0 (qualcommax-ipq50xx, aus main)
  devices/glinet-gl-mg1300/openwrt.sh         # GL.iNet GL-MG1300 (Mango 2, ramips-mt7621, offener OpenWrt-PR)
  kernel/mt76x02-thermal/openwrt.sh           # TEST: MT7610E/MT7612E-Temperatur als Thermal-Zone (Test, Rueckrollen nach dem Test moeglich)
)

# Reihenfolge wie im Neanderfunk-Bau. Einige Skripte setzen auf andere auf
# (Kontextzeilen im Patch), siehe die Kommentare hinter den Eintraegen und die
# README unter "Abhaengigkeiten".
POST_UPDATE=(
  devices/zbit-zb25vq128.sh                   # Zbit-Flash des Totolink X5000R (Kernel-Patch)
  devices/add-nanopi-r2c.sh                   # FriendlyElec NanoPi R2C
  devices/add-lantiq-xrx200-devices.sh        # AVM FRITZ!Box 3390
  devices/add-cudy-3000.sh                    # Cudy AP3000 v1, TR3000 256MB v1
  devices/dlink-aquila-odm-mac.sh             # D-Link M30/M60: MAC aus Odm per Layout-Parser
  devices/add-factory-glinet-netgear.sh       # GL-E750, GL-XE300, WNDR3700 v5: factory.img
  device-fixes/fix-xiaomi-ax6s-bootflags.sh   # Xiaomi Redmi AX6S: Boot-Flags bestaetigen
  device-fixes/fix-xiaomi-ax6s-compat-version.sh # Xiaomi Redmi AX6S: compat_version 2.0 bei Erstinstallation
  targets/additionaltargets.sh                # zusaetzliche Targets und Geraete aus OpenWrt
  devices/erx-ka-imagename.sh                 # EdgeRouter X/X-SFP: Imagename -ka (nach additionaltargets, dessen Patch die alten Zeilen als Kontext hat)
  targets/x86-mbr-sysupgrade.sh               # x86: MBR-Image fuer alte Knoten bis Gluon 2021.1
  devices/zyxel-nwa90ax/targets.sh            # ab hier nur Gluon-Eintraege, die Profile hat OpenWrt 25.12
  devices/cudy-ap3000-wall-v1/targets.sh
  devices/cudy-wr3000u-v1/targets.sh
  devices/tplink-eap620-hd-v1/targets.sh      # nach additionaltargets.sh (Kontext: Eintrag WAX218)
  devices/cudy-m3000-v2-yt8821/targets.sh
  devices/mercusys-mr80x-v2/targets.sh
  targets/filogic-mt7986.sh                   # MT7986-Geraete, nur Gluon-Eintraege (nach zyxel-nwa90ax/targets.sh)
  devices/tplink-eap683/targets.sh            # nach filogic-mt7986.sh (haengt dahinter an)
  devices/zyxel-wx5600-t0/targets.sh          # nach tplink-eap683/targets.sh
  devices/glinet-axt1800/targets.sh           # GL.iNet GL-AX1800/AXT1800 (qualcommax-ipq60xx)
  devices/glinet-gl-mg1300/targets.sh         # GL.iNet GL-MG1300 (Mango 2), Profil aus der Serie oben
  device-fixes/fix-manifest-names.sh          # GL-MT2500, wAPR-2nD, RA75, M3000 v1, WHW01, VGV7510KW22: Autoupdater-Name ins Manifest (nach allen targets-Skripten)
  devices/add-cellular.sh                     # ZTE MF286R
  network/interfaces-patch.sh                 # primaere MACs und Schnittstellen der zusaetzlichen Geraete
  kernel/rtl8221b-skip-mmd30.sh               # RTL8221B: MMD 30 beim PHY-Scan auslassen
  kernel/mtk-eth-small-frag.sh                # TEST: mtk_eth_soc kleine Fragmente auch ab netsys v2 (MediaTek 241d864)
  kernel/ag71xx-rx-ring-no-bug.sh             # ag71xx: kein BUG() bei leerem RX-Ring
  kernel/ag71xx-rx-ring-frag-cache.sh         # ag71xx: eigener Fragment-Cache fuer den RX-Ring (RAM)
  kernel/ath10k-rx-ring-frag-cache.sh         # ath10k: eigener Fragment-Cache fuer die RX-Ringe (RAM)
  kernel/ath10k-ct-rx-ring-frag-cache.sh      # TEST: ath10k-ct: dasselbe fuer den Treiber ath10k-ct (RAM)
  kernel/ath9k-upstream-fixes.sh              # TEST: ath9k: Beacon-Slot nach 6.36 Tagen, verlorene Pakete neben schlafenden Clients (aus Linux main)
  kernel/mac80211-mesh-ba-teardown.sh         # mac80211: BA-Sitzungen beim Verlassen von ESTAB abbauen (Mesh-Unicast nach Nachbar-Neustart)
  kernel/ath11k-reo-ssn.sh                    # ath11k: SSN der REO-Queue beim Stoppen der RX-Aggregation verwerfen (Gegenstueck zum mac80211-Patch)
  kernel/ath11k-mesh-no-amsdu.sh              # ath11k: auf Mesh-Interfaces keine A-MSDUs senden (Empfaenger mit Hardware-Zerlegung verlieren sonst Teilrahmen)
  kernel/ath11k-rxdma-frag-cache.sh           # ath11k: eigener Fragment-Cache fuer die RXDMA-Ringe (RAM)
  kernel/mac80211-mesh-peer-capa.sh           # mac80211: geaenderte Faehigkeiten eines Mesh-Peers an Treiber mit Hardware-Ratensteuerung melden (nach ba-teardown)
  kernel/mac80211-mesh-hw-ba-remove-sta.sh    # TEST: mac80211: Mesh-Station entfernen, wenn die Firmware die Sende-Aggregation fuehrt (ath10k, ath11k; nach ba-teardown)
  kernel/ath11k-mesh-ampdu-len.sh             # TEST: ath11k: auf Mesh-Interfaces die volle A-MPDU-Laenge ankuendigen
  targets/ath10k-thermal.sh                   # TEST: ATH10K_THERMAL (Test, Rueckrollen nach dem Test moeglich)
)

PHASE="${1:-}"
case "$PHASE" in
  pre-update)  LISTE=( "${PRE_UPDATE[@]}" ) ;;
  post-update) LISTE=( "${POST_UPDATE[@]}" ) ;;
  *)
    echo "Aufruf: $0 pre-update|post-update (aus dem Gluon-Verzeichnis)" >&2
    exit 2
    ;;
esac

if [ ! -f Makefile ] || [ ! -f modules ] || [ ! -d package ]; then
  echo "apply.sh: $(pwd) sieht nicht nach einem Gluon-Verzeichnis aus." >&2
  exit 2
fi

echo "$(basename "$REPO_DIR"): Phase $PHASE, ${#LISTE[@]} Skript(e)"
for SKRIPT in "${LISTE[@]}"; do
  [ -x "$REPO_DIR/$SKRIPT" ] || { echo "apply.sh: $SKRIPT fehlt oder ist nicht ausfuehrbar." >&2; exit 1; }
  echo "== $SKRIPT"
  # Subshell: ein cd im Skript (etwa nach openwrt) betrifft das naechste nicht.
  ( "$REPO_DIR/$SKRIPT" ) || { echo "apply.sh: $SKRIPT fehlgeschlagen." >&2; exit 1; }
done
