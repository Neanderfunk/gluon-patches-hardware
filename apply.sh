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
# (5100 bis 6000) legen die Reihenfolge fest, nicht diese Liste (M3000 v2 5600
# setzt auf AP3000 Wall 5300 auf, GL.iNet 6000 auf ipq50xx 5700).
PRE_UPDATE=(
  devices/aruba-ap-32x/openwrt.sh             # Aruba AP-324/325 (ipq806x, aus 25.12)
  devices/zyxel-nwa90ax/openwrt.sh            # Zyxel NWA90AX und NWA90AX Pro (aus 25.12)
  devices/cudy-ap3000-wall-v1/openwrt.sh      # Cudy AP3000 Wall v1 (aus 25.12)
  devices/cudy-wr3000u-v1/openwrt.sh          # Cudy WR3000U v1 (aus 25.12)
  devices/tplink-eap620-hd-v1/openwrt.sh      # TP-Link EAP620 HD v1 (qualcommax, aus 25.12)
  devices/cudy-m3000-v2-yt8821/openwrt.sh     # Cudy M3000 v2 mit YT8821 (aus 25.12)
  devices/mercusys-mr80x-v2/openwrt.sh        # Mercusys MR80X v2 / MR3000X v2.0, Target qualcommax-ipq50xx (aus main, Kernel 6.6)
  devices/tplink-eap683/openwrt.sh            # TP-Link EAP683-LR/-UR (filogic, aus main)
  devices/zyxel-wx5600-t0/openwrt.sh          # Zyxel WX5600-T0, OpenWrt-U-Boot-Layout (filogic, aus main, mit U-Boot/ATF)
  devices/glinet-axt1800/openwrt.sh           # GL.iNet GL-AX1800/AXT1800, Subtarget ipq60xx (aus main, nach 5700-ipq50xx)
  kernel/mt7915-ps-aql/openwrt.sh             # mt7915/mt798x Power-Save/AQL aus Gluon main (#3673), ersetzt Gluons 0012
  kernel/mt76x02-thermal/openwrt.sh           # TEST: MT7610E/MT7612E-Temperatur als Thermal-Zone (Test, Rueckrollen nach dem Test moeglich)
  kernel/mpc85xx-simpleimage-loader/openwrt.sh # mpc85xx: Loader-Adressen BR200-WP/HiveAP-330/WS-AP3715i (Nachbau #25257; #25541 upstream)
)

# Reihenfolge wie im Neanderfunk-Bau. Einige Skripte setzen auf andere auf
# (Kontextzeilen im Patch), siehe die Kommentare hinter den Eintraegen und die
# README unter "Abhaengigkeiten".
POST_UPDATE=(
  devices/zbit-zb25vq128.sh                   # Zbit-Flash des Totolink X5000R (Kernel-Patch)
  devices/add-nanopi-r2c.sh                   # FriendlyElec NanoPi R2C
  devices/add-lantiq-xrx200-devices.sh        # AVM FRITZ!Box 3390
  devices/add-cudy-3000.sh                    # Cudy AP3000 v1, TR3000 256MB v1
  devices/remove-dlink-m30-recovery.sh        # D-Link M30: kein recovery-Image (Gluon #3816)
  devices/remove-dlink-m60-recovery.sh        # D-Link M60: kein recovery-Image (initramfs, nach M30)
  devices/dlink-aquila-odm-mac.sh             # D-Link M30/M60: MAC aus Odm per Layout-Parser
  devices/add-factory-glinet-netgear.sh       # GL-E750, GL-XE300, WNDR3700 v5: factory.img
  device-fixes/fix-xiaomi-ax6s-bootflags.sh   # Xiaomi Redmi AX6S: Boot-Flags bestaetigen
  device-fixes/fix-xiaomi-ax6s-compat-version.sh # Xiaomi Redmi AX6S: compat_version 2.0 bei Erstinstallation
  targets/additionaltargets.sh                # zusaetzliche Targets und Geraete aus OpenWrt
  devices/erx-ka-imagename.sh                 # EdgeRouter X/X-SFP: Imagename -ka (nach additionaltargets, dessen Patch die alten Zeilen als Kontext hat)
  targets/x86-mbr-sysupgrade.sh               # x86: MBR-Image fuer alte Knoten bis Gluon 2021.1
  devices/aruba-ap-32x/targets.sh             # Gluon-Eintraege der OpenWrt-Backports oben
  devices/zyxel-nwa90ax/targets.sh
  devices/cudy-ap3000-wall-v1/targets.sh
  devices/cudy-wr3000u-v1/targets.sh
  devices/tplink-eap620-hd-v1/targets.sh      # nach additionaltargets.sh (Kontext: Eintrag WAX218)
  devices/cudy-m3000-v2-yt8821/targets.sh
  devices/mercusys-mr80x-v2/targets.sh
  targets/filogic-mt7986.sh                   # MT7986-Geraete aus OpenWrt 24.10, nur Gluon-Eintraege (nach zyxel-nwa90ax/targets.sh)
  devices/tplink-eap683/targets.sh            # nach filogic-mt7986.sh (haengt dahinter an)
  devices/zyxel-wx5600-t0/targets.sh          # nach tplink-eap683/targets.sh
  devices/glinet-axt1800/targets.sh           # Target qualcommax-ipq60xx, nach mercusys-mr80x-v2/targets.sh
  device-fixes/fix-manifest-names.sh          # GL-MT2500, wAPR-2nD, RA75: Autoupdater-Name ins Manifest (nach allen targets-Skripten)
  devices/add-cellular.sh                     # ZTE MF286R
  network/interfaces-patch.sh                 # primaere MACs und Schnittstellen der zusaetzlichen Geraete
  kernel/rtl8221b-skip-mmd30.sh               # RTL8221B: MMD 30 beim PHY-Scan auslassen
  kernel/mtk-eth-small-frag.sh                # TEST: mtk_eth_soc kleine Fragmente auch ab netsys v2 (MediaTek 241d864)
  kernel/mt7530-phy-disable-eee.sh            # MT7530-PHY: EEE aus
  kernel/ag71xx-rx-ring-no-bug.sh             # ag71xx: kein BUG() bei leerem RX-Ring
  kernel/mac80211-mesh-ba-teardown.sh         # mac80211: BA-Sitzungen beim Verlassen von ESTAB abbauen (Mesh-Unicast nach Nachbar-Neustart)
  kernel/ath11k-reo-ssn.sh                    # ath11k: SSN der REO-Queue beim Stoppen der RX-Aggregation verwerfen (Gegenstueck zum mac80211-Patch)
  kernel/ath11k-mesh-no-amsdu.sh              # ath11k: auf Mesh-Interfaces keine A-MSDUs senden (Empfaenger mit Hardware-Zerlegung verlieren sonst Teilrahmen)
  kernel/mac80211-mesh-peer-capa.sh           # mac80211: geaenderte Faehigkeiten eines Mesh-Peers an Treiber mit Hardware-Ratensteuerung melden (nach ba-teardown)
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
