# Gluon-Patches: Hardware

*Patches für Gluon v2025.1.x / OpenWrt 24.10: zusätzliche Geräte und
Targets, Korrekturen an einzelnen Geräten und an Treibern bestimmter Chips.
Genutzt von Freifunk im Neanderland (Neanderfunk). Jedes Skript lässt sich
einzeln verwenden; `apply.sh` wendet alle in fester Reihenfolge an.*

Nichts davon hängt an den Paketen oder der Site-Konfiguration von
Neanderfunk.

Die Zweige folgen Gluon: dieser Zweig `v2025.1.x` passt zu Gluon v2025.1.x
(OpenWrt 24.10, Kernel 6.6); `v2023.2.x` zu Gluon v2023.2.x (OpenWrt 23.05,
Kernel 5.15).

## Anwenden

Alles auf einmal, aus dem Gluon-Verzeichnis:

```
cd gluon
<dieses Repo>/apply.sh pre-update
make update
<dieses Repo>/apply.sh post-update
```

`pre-update` legt Dateien unter `patches/openwrt` bzw. `patches/packages` im
Gluon-Baum ab, die `make update` einspielt. Alles andere läuft danach, weil
`make update` die Module neu aufsetzt.

Einzeln: das Skript samt seiner Patchdateien und `lib-patch.sh` kopieren,
Struktur `<gruppe>/…` und `lib-patch.sh` eine Ebene darüber beibehalten, und
aus dem Gluon-Verzeichnis aufrufen, etwa `cd gluon && <repo>/kernel/ag71xx-rx-ring-no-bug.sh`.
Einzeln sind die Skripte idempotent (Ausnahme: `devices/add-cudy-3000.sh`,
nachdem spätere Skripte dieselbe Datei geändert haben; `apply.sh post-update`
daher nur auf zurückgesetztem Gluon-Baum): Ist ein Patch schon drin, melden sie das und
machen weiter. Scheitert einer, brechen sie mit Fehler ab.

## Inhalt

| Skript | Phase | Zweck | Herkunft, Ende |
| --- | --- | --- | --- |
| `devices/<geraet>/openwrt.sh` | pre-update | OpenWrt-Backports aus 25.12 fuer neue Geraete: Aruba AP-324/325, Zyxel NWA90AX und NWA90AX Pro, Cudy AP3000 Wall v1, Cudy WR3000U v1, TP-Link EAP620 HD v1, Cudy M3000 v2 mit YT8821. Legt die Commits als `patches/openwrt/5x00-hw-<geraet>-*.patch` ab, `make update` spielt sie per `git am` ein | Original-Commits mit Autor und Signed-off-by; je Geraet `devices/<geraet>/README.md`, Arbeitsstand vom 01.10.2026 in `devices/neue-geraete-2026-10.md` |
| `kernel/mt7915-ps-aql/openwrt.sh` | pre-update | mt7915/mt798x: Power-Save-/AQL-Satz aus Gluon main (PR #3673, Merge `2bfae3d6`): legt die sechs Gluon-Patches 0013-0018 als `patches/openwrt/5150-hw-mt7915-ps-aql-*.patch` ab und entfernt Gluons `0012-mt7915-detect-and-purge-stuck-PLE-queues.patch` (dort per Revert ersetzt). Gegen openwrt/mt76#1009 (TX-Stillstand bei Clients im Power-Save) | Original-Patches von David Bauer u. a., unveraendert |
| `kernel/mt76x02-thermal/openwrt.sh` | pre-update | **Test (10.10.2026):** MT7610E/MT7612E melden ihre Chiptemperatur als Thermal-Zone `mt76x0_phyN`/`mt76x2_phyN` (mt76-Paketpatch 900, als `patches/openwrt/5160-hw-mt76x02-thermal-*.patch`). Wird nach dem Test an C20i/Mi4A behalten oder zurückgerollt | Neanderfunk |
| `kernel/mpc85xx-simpleimage-loader/openwrt.sh` | pre-update | mpc85xx: simpleImage-Loader an der Adresse linken, die der uImage-Header nennt (`patches/openwrt/5170-hw-mpc85xx-simpleimage-loader-*.patch`). Behebt das sysupgrade des WS-AP3715i (bootet seit 24.10 nicht, openwrt/openwrt#23112) und das initramfs des WS-AP3825i (#25302); verschiebt BR200-WP, HiveAP-330, WS-AP3715i auf 0x3000000, damit ein Gluon-initramfs hineinpasst. Ohne Hardware geprueft, siehe dortige README | Nachbau von #25257 fuer 24.10 (Neanderfunk); #25541 ist seit Gluon ac283dfb im Baum |
| `devices/mercusys-mr80x-v2/openwrt.sh` | pre-update | **Test (17.10.2026):** neues Target `qualcommax-ipq50xx` (IPQ5018) mit Mercusys MR80X v2 / MR3000X v2.0, Backport aus OpenWrt main auf Kernel 6.6 (44 Patches als `patches/openwrt/5700-hw-ipq50xx-*.patch`). Ändert auch mac80211/ath11k, qca-ssdk und qca-nss-dp, die `qualcommax-ipq807x` mitbaut. Am Gerät erprobt, Einzelheiten in `devices/mercusys-mr80x-v2/README.md` | OpenWrt 938f67a519 u. a. (Johan Alvarado, George Moussalem); 0043/0044 Neanderfunk |
| `devices/tplink-eap683/openwrt.sh`, `devices/zyxel-wx5600-t0/openwrt.sh` (+ `targets.sh`) | pre-update / post-update | Stand 17.10.2026: Backports aus OpenWrt main auf 24.10: TP-Link EAP683-LR (Alias EAP683-UR; Installation über UART und TFTP) und Zyxel WX5600-T0 im OpenWrt-U-Boot-Layout (mit U-Boot-Patch 471 und ATF-Variante mt7986-spim-nand-4k-ddr3; ersetzt den Bootloader). Präfixe 5800/5900. `09_mount_cfg_part` bekommt für den EAP683 eine eigene Funktion `mount_ubi_vol`, `mount_ubi_part` bleibt unverändert. Kein Gerät vorhanden, ungetestet | OpenWrt f1749142ca, 708dcca80a (Stijn Tintel); 1dbb2d55ac, 09a0462ea8 (Valerio Mancini), 263751111e, 74824d68c6 |
| `devices/glinet-axt1800/openwrt.sh` (+ `targets.sh`) | pre-update / post-update | Stand 18.10.2026: neues Gluon-Target `qualcommax-ipq60xx` mit GL.iNet GL-AX1800 (Flint) und GL-AXT1800 (Slate AX), Backport des ganzen OpenWrt-PR #14950 aus main auf 24.10 (Subtarget ipq60xx gibt es dort schon; PWM-Knoten, SDHCI, cpufreq, DTS-Labels; ändert auch ipq8074-DTS). Präfix 6000; `targets.sh` muss nach `devices/mercusys-mr80x-v2/targets.sh` laufen. Am GL-AXT1800 erprobt, Einzelheiten in `devices/glinet-axt1800/README.md` | OpenWrt PR #14950: ddc4f216c6 bis c3f2bb7afc (Chukun Pan) |
| `targets/filogic-mt7986.sh` | post-update | Stand 17.10.2026: 28 MT7986-Geräte, deren Profil OpenWrt 24.10 schon hat (Acelink EW-7886CAX, Acer Predator W6/W6d, Vero W6m, Adtran SDG-8612/8614/8622/8632, ASUS TUF-AX4200Q, BPi-R3/R3 Mini, ipTIME AX7800M-6E, JDCloud RE-CP-03, MR90X v1 UBI, Netcore N60, Ruijie RG-X60 Pro, Archer AX80 v1, RE6000XD, TL-XDR4288/6086/6088, TL-XTR8488, WAVLINK WL-WN536AX6, Redmi AX6000 in beiden Layouts, Zyxel EX5601-T0 in beiden Layouts, EX5700 Telenor). Nur Gluon-Einträge, ans Ende von `targets/mediatek-filogic`; muss nach `devices/zyxel-nwa90ax/targets.sh` laufen. Bei uns ungetestet; `make config` setzt alle 28 Profile | Image-Arten nach OpenWrt profiles.json 24.10.4/24.10.8 |
| `devices/<geraet>/targets.sh` | post-update | Gluon-Eintrag der Backports darueber; prueft vorher, dass die OpenWrt-Seite im Baum steht | |
| `devices/zbit-zb25vq128.sh` | post-update | Kernel-Patch für den Zbit-ZB25VQ128-Flash (Totolink X5000R ab 2022); das Gerät kennt Gluon 2025.1, die Flash-ID der Kernel nicht | Daniel Palmer 2021, nie gemerged; auf 6.6 portiert, Kompilieren und Gerät ungetestet |
| `devices/add-nanopi-r2c.sh` | post-update | FriendlyElec NanoPi R2C | |
| `devices/add-lantiq-xrx200-devices.sh` | post-update | AVM FRITZ!Box 3390 | |
| `devices/add-cudy-3000.sh` | post-update | Cudy AP3000 v1 und TR3000 256MB v1 (die übrigen kennt Gluon 2025.1) | |
| `devices/remove-dlink-m30-recovery.sh` | post-update | D-Link M30: kein recovery-Image, es installiert nicht | Gluon #3816 |
| `devices/remove-dlink-m60-recovery.sh` | post-update | D-Link M60: kein recovery-Image, Gluon-initramfs taugt nicht als fertige Firmware | wie #3816 |
| `devices/dlink-aquila-odm-mac.sh` | post-update | D-Link AQUILA PRO AI M30 A1 und M60 A1: Basis-MAC aus der Werksdaten-Partition `Odm` per eigenem nvmem-Layout-Parser (Kernel-Patch `451-nvmem-add-layout-for-D-Link-Odm.patch`) statt fester Zelle `0x81`. Geräte aus Mehrfach-Packs (`M60-2`, `M30/CP`) haben den MAC-Eintrag weiter hinten (`0x83`, `0x87`) | eigener Parser, Muster wie OpenWrts Adtran-Layout; OpenWrt PR 23902 und 24967 (geschlossen), 26830 (offen, 26.12.2026) |
| `devices/add-factory-glinet-netgear.sh` | post-update | GL.iNet GL-E750, GL.iNet GL-XE300 und NETGEAR WNDR3700 v5: factory-Image (`factory_ext = '.img'`, OpenWrt `squashfs-factory.img`) statt `factory = false`. Gluon nennt keinen Grund, OpenWrt baut das Image, der RAMpe-Installer baut es für dieselben Geräte schon mit | eigene Änderung |
| `device-fixes/fix-xiaomi-ax6s-bootflags.sh` | post-update | Xiaomi Redmi AX6S: Boot-Flags bestätigen, kein Rückfall auf Stock | |
| `device-fixes/fix-manifest-names.sh` | post-update | GL.iNet GL-MT2500 (MaxLinear-PHY), MikroTik wAPR-2nD, Xiaomi RA75: Name aus dem DTS-Modell zusätzlich ins Manifest (`manifest_aliases`), sonst findet der Autoupdater nie ein Update. Fehler in Gluon selbst, nicht in unseren Einträgen; läuft nach allen `targets`-Skripten | |
| `device-fixes/fix-xiaomi-ax6s-compat-version.sh` | post-update | Xiaomi Redmi AX6S: `board.d/05_compat-version` setzt bei der Erstinstallation `compat_version` 2.0 (wie OpenWrt beim E8450 UBI); sonst steht ein per factory.bin umgestellter Knoten auf 1.0 und bekommt kein Update mehr | |
| `targets/additionaltargets.sh` | post-update | zusätzliche Targets und Geräte aus OpenWrt, die Gluon 2025.1 nicht baut; ipq807x heißt jetzt `qualcommax-ipq807x`. Seit 01.10.2026 auch GL-MT6000, RT-AX59U, WR3000P v1 (filogic) und EAP613 v1 (mt7621), seit 10.10.2026 Mercusys MR80X v3 (filogic), deren Profile OpenWrt 24.10 schon hat | |
| `devices/erx-ka-imagename.sh` | post-update | EdgeRouter X und X SFP heißen `ubiquiti-edgerouter-x-ka` bzw. `-x-sfp-ka` (DTS-`model` "… KA", `compatible` unverändert). Ein noch nicht migrierter ERX (2023.2, Flash-Layout alt) findet damit keine Manifestzeile und lädt nichts; migrierte Knoten melden `-ka` und bekommen normale Updates. Muss nach `additionaltargets.sh` laufen (dessen Patch hat die alten Zeilen als Kontext). Rücknahme im Skriptkopf. | aus FirmwareConfigs b209af2 (09.09.2026), beim Umzug 27.09. verloren |
| `targets/x86-mbr-sysupgrade.sh` | post-update | x86-generic, -legacy, -64: zusätzlich das MBR-Image (OpenWrt `-squashfs-combined`, Bootpartition ext4) als `images/other/...-mbr-sysupgrade.img.gz`. Für alte x86-Knoten bis Gluon 2021.1, die beim Sprung auf das EFI-Image ihre Konfiguration verlieren (Gluon #2967) | |
| `devices/add-cellular.sh` | post-update | Mobilfunkgerät ZTE MF286R | |
| `network/interfaces-patch.sh` | post-update | primäre MACs und Schnittstellenzuordnung für die zusätzlichen Geräte | |
| `kernel/rtl8221b-skip-mmd30.sh` | post-update | beim PHY-Scan MMD 30 des RTL8221B nicht lesen; sonst ist der 2,5G-Port tot, wenn beim Booten ein Kabel steckt (Cudy TR3000/WR3000H) | Backport OpenWrt 88dcd8c |
| `kernel/mt7530-phy-disable-eee.sh` | post-update | EEE am MT7530-PHY aus (Switch des MT7621); unter 6.6 als Target-Patch von ramips, weil mediatek die Datei selbst umbaut | Nachbau OpenWrt PR #25058 |
| `kernel/ag71xx-rx-ring-no-bug.sh` | post-update | ag71xx: kein `BUG()` bei leerem RX-Ring (RAM-Druck) | |
| `kernel/mac80211-mesh-ba-teardown.sh` | post-update | mac80211, alle Targets: Block-Ack-Sitzungen eines Mesh-Peers abbauen, sobald sein Link ESTAB verlässt. Sonst verwirft ein Nachbar nach dem Neustart eines Knotens dessen Unicast minutenlang bis stundenlang (alte RX-Reorder-Sitzung), OGMs kommen weiter an. Legt `patches/subsys/980-*` ab, prüft backports 6.12.96. Für ath11k gehört `kernel/ath11k-reo-ssn.sh` dazu | Florian Maurer, linux-wireless (offen), unverändert |
| `kernel/ath11k-reo-ssn.sh` | post-update | ath11k: beim Stoppen der RX-Aggregation das SSN-valid-Bit der REO-Queue löschen. Sonst behält die Hardware-Reorder-Queue den alten Fensteranfang, und ein Mesh-Peer, der wieder bei Sequenznummer 0 anfängt, bleibt trotz des mac80211-Patches bis zu 2047 Rahmen lang stumm. Legt `patches/ath11k/980-*` ab, prüft backports 6.12.96. **Test (26.11.2026)**, zusammen mit `kernel/mac80211-mesh-ba-teardown.sh` am MR80X v2 gemessen: nach Neustarts 959 von 960 Mesh-Strecken sofort per Unicast erreichbar (`devices/mercusys-mr80x-v2/README.md`) | Florian Maurer, ath-next (offen, eingereicht 25.11.2026), unverändert |
| `kernel/ath11k-mesh-no-amsdu.sh` | post-update | ath11k: auf Mesh-Interfaces keine A-MSDUs senden (per WMI auf einen MSDU begrenzt). Die Firmware zählt die Mesh Control im Teilrahmen mit; Empfänger, die A-MSDUs in Hardware zerlegen, verlieren dann alle Teilrahmen außer dem ersten. Legt `patches/ath11k/981-*` ab, prüft backports 6.12.96. **Test (26.11.2026)**, am MR80X v2 gemessen: Durchsatz zum MT7986 auf 5 GHz 2- bis 5-fach, zu anderen Empfängern bis zu 10 % weniger; die stumme 5-GHz-Strecke MR80X v2 → mt76x2 bleibt (`devices/mercusys-mr80x-v2/README.md`) | Florian Maurer, ath-next (offen, eingereicht 22.11.2026), unverändert |
| `kernel/mac80211-mesh-peer-capa.sh` | post-update | mac80211, alle Targets: Tritt ein Mesh-Peer mit anderer Kanalbreite, HT-Einstellung oder NSS neu bei, während sein Stationseintrag bleibt, erfahren Treiber mit Hardware-Ratensteuerung (ath10k, ath11k, mt7915/MT7981/MT7986) davon nichts; die Firmware bleibt bei den Raten des ersten Kontakts, notfalls Legacy. Minstrel-Treiber (ath9k, mt7603, mt76x0/x2, mt7615) waren nicht betroffen. Legt `patches/subsys/981-*` ab, nach 980 (`kernel/mac80211-mesh-ba-teardown.sh`), prüft backports 6.12.96 | Florian Maurer, wireless-next (offen, patchwork 14930301, eingereicht 01.11.2026). **Angepasst** auf 6.12 (drv_sta_rc_update, rx_nss nach rate_control_rate_init wie IBSS); ohne Fuzz und Versatz nach 980 und vor 995, Kompiliertest qualcommax-ipq50xx (18.12.2026) |
| `kernel/mtk-eth-small-frag.sh` | post-update | **Test (13.10.2026):** mtk_eth_soc behandelt Fragmente unter 16 Byte (segmentieren bzw. linearisieren) auf allen Netsys-Versionen statt nur v1 (`hack-6.6/792-...`). Nach MediaTek mtk-openwrt-feeds `241d8642`; Kandidat gegen TX-Timeouts auf MT7981 (Cudy TR3000) | Mason Chang (MediaTek), auf 6.6 uebertragen |
| `targets/ath10k-thermal.sh` | post-update | **Test (10.10.2026):** `try_config('ATH10K_THERMAL', true)` in `targets/generic`: ath10k-Temperatur über hwmon/thermal, zieht `kmod-hwmon-core` und `kmod-thermal` ins Image. Wird nach dem Test (Flash C25, RAM 64 MB) behalten oder zurückgerollt | |

Nicht angewendet:

| Pfad | Inhalt |
| --- | --- |
| `parked/squashfs-blocksize-per-device.sh` | squashfs-Blockgröße je Gerät (vorbereitet, nicht aktiv) |

## Prüfen am Gerät

* `kernel/mt7530-phy-disable-eee.sh`: an einem MT7621-Gerät (Mi Router 4A
  Gigabit, ERX) zeigt `ethtool --show-eee lan1` keine angekündigten
  EEE-Modi, bzw. MMD 7.60 (EEE-Ankündigung) ist 0. Der Link an einem
  100-Mbit-Port und an einem Kabel mit nur zwei Adernpaaren ist stabil und
  schleift nicht. Sollte der Weg aus PR #25058 nicht reichen: PR #22647
  (DSA-seitig, von #25058 abgelöst) ist getestet, damit funktionierte es
  (Angabe 15.09.2026).

## Abhängigkeiten

`apply.sh` hält die nötige Reihenfolge ein. Wer Skripte einzeln aufruft,
muss sie beachten; alle übrigen Skripte sind voneinander unabhängig.

pre-update (die Präfixe unter `patches/openwrt` legen die Reihenfolge von
`git am` fest, nicht die Liste in `apply.sh`):

* `devices/cudy-m3000-v2-yt8821/openwrt.sh` (5600) setzt
  `devices/cudy-ap3000-wall-v1/openwrt.sh` (5300) voraus: 0002 hat dessen
  Zeilen im Kontext.
* `devices/glinet-axt1800/openwrt.sh` (6000) setzt
  `devices/mercusys-mr80x-v2/openwrt.sh` (5700) voraus: Treiber und Binding
  für PWM kommen aus der ipq50xx-Serie, 0003 lässt den ipq5018-Teil weg, den
  die Serie als 0082 mitbringt. `git am` geht auch ohne sie durch, erst der
  Kernel-Bau fällt dann auf.

post-update:

* `devices/remove-dlink-m60-recovery.sh` nach
  `devices/remove-dlink-m30-recovery.sh` (dessen Ergebnis ist der Kontext).
* `devices/erx-ka-imagename.sh` nach `targets/additionaltargets.sh` (dessen
  Patch für ramips-mt7621 hat die alten ERX-Zeilen als Kontext).
* `devices/tplink-eap620-hd-v1/targets.sh` nach `targets/additionaltargets.sh`
  (Kontext: Eintrag netgear-wax218).
* `device-fixes/fix-manifest-names.sh` nach allen `targets`-Skripten,
* `targets/filogic-mt7986.sh` nach `devices/zyxel-nwa90ax/targets.sh`,
  danach `devices/tplink-eap683/targets.sh`, danach
  `devices/zyxel-wx5600-t0/targets.sh`: Jeder hängt seinen Block hinter den
  des vorigen ans Ende von `targets/mediatek-filogic`.
* `devices/glinet-axt1800/targets.sh` nach
  `devices/mercusys-mr80x-v2/targets.sh` (Kontext: `qualcommax-ipq50xx` in
  `targets/targets.mk`).
* `kernel/mac80211-mesh-peer-capa.sh` nach
  `kernel/mac80211-mesh-ba-teardown.sh`: 981 setzt beim Bau auf 980 auf, das
  Skript prüft, dass 980 im Baum liegt.
* Jedes `devices/<geraet>/targets.sh` braucht das zugehörige `openwrt.sh`
  aus pre-update und `make update` davor; es prüft das selbst.

## Entfernt

* `parked/cudy-rtl8221b-irq-parent.sh` (20.12.2026): OpenWrt 24.10 hat
  `interrupt-parent = <&pio>` für den 2,5G-PHY von TR3000 und M3000 selbst
  (e5f3704f9a, Backport von 82b69dfaf6ca).

Gegenüber `v2023.2.x` (27.09.2026):

* `device-fixes/mi4apatch.sh` mit `mi4ag-migration.patch` (Compat-Level des
  Mi Router 4A Gigabit): unter 2025.1 nicht mehr übernommen.
* `devices/add-totolink-x5000r.sh`, `devices/add-mercusys-mr90x.sh`,
  `devices/add-dlink-m30.sh`: Gluon 2025.1 kennt die Geräte selbst; vom M30
  bleibt nur das Entfernen des recovery-Images.
* `486-02-…F50L1G41LC.patch` (SPI-NAND-ID): in OpenWrt 24.10 als Backport
  422-v6.19 enthalten.
* Cudy- und ipq807x-OpenWrt-Patches, `targets-mk.patch`: in OpenWrt 24.10
  bzw. Gluon 2025.1 enthalten.
* `experiments/mips-tlb-arm-e`: Kernel 6.6 bringt die Korrektur mit.

Aus `v2023.2.x`:

* `kernel/revert-mips-tlb-uniquify.sh` mit `999-mips-tlb-r4k-no-uniquify.patch`
  (27.09.2026): nahm den Aufruf von `r4k_tlb_uniquify()` heraus
  (Kaltstart-Hänger MIPS 74Kc). Seit Kernel 5.15.209 ist der Fehler upstream
  behoben, Gluon v2023.2.x bringt seit 22.09.2026 5.15.211 mit; dort passt der
  Patch nicht mehr. Letzter Stand: `845a95f`.

## Herkunft und Lizenz

Herausgelöst aus Neanderfunk/FirmwareConfigs (bis September 2026
Neanderfunk/firmware), Stand `851194f217a7fb165d101ed9c7b12a2597a9029e`,
Verzeichnis `patches/`. Die Geschichte der einzelnen Dateien steht dort.

`lib-patch.sh` ist eine Kopie; jedes Patch-Repo trägt seine eigene, damit es
allein nutzbar bleibt.

Skripte (`apply.sh`, `lib-patch.sh`, `*/*.sh`): BSD-3-Clause, siehe
`LICENSE`. Patchdateien stehen unter der Lizenz des Projekts, das sie
ändern: Gluon BSD-2-Clause, OpenWrt und Linux GPL-2.0.
