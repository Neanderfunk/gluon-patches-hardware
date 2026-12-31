# Gluon-Patches: Hardware

*Patches für Gluon v2026.1.x / OpenWrt 25.12: zusätzliche Geräte und
Targets, Korrekturen an einzelnen Geräten und an Treibern bestimmter Chips.
Genutzt von Freifunk im Neanderland (Neanderfunk). Jedes Skript lässt sich
einzeln verwenden; `apply.sh` wendet alle in fester Reihenfolge an.*

Nichts davon hängt an den Paketen oder der Site-Konfiguration von
Neanderfunk.

Die Zweige folgen Gluon: dieser Zweig `v2026.1.x` passt zu Gluon v2026.1.x
(OpenWrt 25.12, Kernel 6.12); `v2025.1.x` zu Gluon v2025.1.x (OpenWrt 24.10,
Kernel 6.6); `v2023.2.x` zu Gluon v2023.2.x (OpenWrt 23.05,
Kernel 5.15).

**Stand 26.12.2026:** Alle Patches greifen auf Gluon main `ee18aeb7`
(v2026.1 plus vier Modul-Aktualisierungen, OpenWrt 25.12.7) ohne Fuzz, alle
26 Targets von Neanderfunk bauen damit. Tests am Gerät stehen aus.
Testergebnisse in den Dateien dieses Zweigs stammen von v2025.1.x, sofern
nichts anderes dabeisteht.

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
| `kernel/mt76x02-thermal/openwrt.sh` | pre-update | **Test (10.10.2026):** MT7610E/MT7612E melden ihre Chiptemperatur als Thermal-Zone `mt76x0_phyN`/`mt76x2_phyN` (mt76-Paketpatch 900, als `patches/openwrt/5160-hw-mt76x02-thermal-*.patch`). Wird nach dem Test an C20i/Mi4A behalten oder zurückgerollt | Neanderfunk |
| `devices/mercusys-mr80x-v2/openwrt.sh` | pre-update | Mercusys MR80X v2 / MR3000X v2.0 (IPQ5018), Backport aus OpenWrt main auf 25.12: 16 Patches als `patches/openwrt/5700-hw-ipq50xx-*.patch`. Das Subtarget ipq50xx bringt 25.12 selbst mit. Ändert auch mac80211/ath11k und qca-ssdk, die andere qualcommax-Targets mitbauen. Unter v2025.1.x am Gerät erprobt, diese Fassung erst kurz (Upgrade, Radios, Mesh); Einzelheiten in `devices/mercusys-mr80x-v2/README.md` | OpenWrt 938f67a519 u. a. (Johan Alvarado, George Moussalem); 0002 und 0014 bis 0016 Neanderfunk |
| `devices/glinet-gl-mg1300/openwrt.sh` | pre-update | **Test (28.12.2026):** GL.iNet GL-MG1300 (Mango 2, MT7621A mit MT7615D), Portierung auf 25.12: 2 Patches als `patches/openwrt/5710-hw-gl-mg1300-*.patch`. Übersetzt, am Gerät noch nicht getestet; Einzelheiten in `devices/glinet-gl-mg1300/README.md` | OpenWrt PR 24886 (GL.iNet, offen, 28.12.2026). Entfällt, sobald OpenWrt und Gluon das Gerät führen |
| `targets/filogic-mt7986.sh` | post-update | 27 MT7986-Geräte, deren Profil OpenWrt schon hat (Acelink EW-7886CAX, Acer Predator W6/W6d, Adtran SDG-8612/8614/8622/8632, ASUS TUF-AX4200Q, BPi-R3/R3 Mini, ipTIME AX7800M-6E, JDCloud RE-CP-03, MR90X v1 UBI, Netcore N60, Ruijie RG-X60 Pro, Archer AX80 v1, RE6000XD, TL-XDR4288/6086/6088, TL-XTR8488, WAVLINK WL-WN536AX6, Redmi AX6000 in beiden Layouts, Zyxel EX5601-T0 in beiden Layouts, EX5700 Telenor). Nur Gluon-Einträge, ans Ende von `targets/mediatek-filogic`; muss nach `devices/zyxel-nwa90ax/targets.sh` laufen. Bei uns ungetestet; den Acer Vero W6m führt Gluon 2026.1 selbst | Image-Arten nach OpenWrt profiles.json |
| `devices/<geraet>/targets.sh` | post-update | nur der Gluon-Eintrag, das Profil hat OpenWrt 25.12 selbst: Zyxel NWA90AX und NWA90AX Pro (Aliase), Cudy AP3000 Wall v1, Cudy WR3000U v1, TP-Link EAP620 HD v1, Cudy M3000 v2 mit YT8821, TP-Link EAP683-LR (Alias EAP683-UR), Zyxel WX5600-T0 im OpenWrt-U-Boot-Layout, GL.iNet GL-AX1800 und GL-AXT1800; dazu MR80X v2 und GL.iNet GL-MG1300 (Profile aus den Serien oben). Prüft vorher, dass das Profil im Baum steht | je Gerät `devices/<geraet>/README.md` |
| `devices/zbit-zb25vq128.sh` | post-update | Kernel-Patch für den Zbit-ZB25VQ128-Flash (Totolink X5000R ab 2022); das Gerät kennt Gluon, die Flash-ID der Kernel nicht | Daniel Palmer 2021, nie gemerged; auf 6.12 portiert und kompiliert, am Gerät ungetestet |
| `devices/add-nanopi-r2c.sh` | post-update | FriendlyElec NanoPi R2C | |
| `devices/add-lantiq-xrx200-devices.sh` | post-update | AVM FRITZ!Box 3390 | |
| `devices/add-cudy-3000.sh` | post-update | Cudy AP3000 v1 und TR3000 256MB v1 (die übrigen kennt Gluon) | |
| `devices/dlink-aquila-odm-mac.sh` | post-update | D-Link AQUILA PRO AI M30 A1 und M60 A1: Basis-MAC aus der Werksdaten-Partition `Odm` per eigenem nvmem-Layout-Parser (Kernel-Patch `451-nvmem-add-layout-for-D-Link-Odm.patch`) statt fester Zelle `0x81`. Geräte aus Mehrfach-Packs (`M60-2`, `M30/CP`) haben den MAC-Eintrag weiter hinten (`0x83`, `0x87`) | eigener Parser, Muster wie OpenWrts Adtran-Layout; OpenWrt PR 23902 und 24967 (geschlossen), 26830 (offen, 26.12.2026) |
| `devices/add-factory-glinet-netgear.sh` | post-update | GL.iNet GL-E750, GL.iNet GL-XE300 und NETGEAR WNDR3700 v5: factory-Image (`factory_ext = '.img'`, OpenWrt `squashfs-factory.img`) statt `factory = false`. Gluon nennt keinen Grund, OpenWrt baut das Image, der RAMpe-Installer baut es für dieselben Geräte schon mit | eigene Änderung |
| `device-fixes/fix-xiaomi-ax6s-bootflags.sh` | post-update | Xiaomi Redmi AX6S: Boot-Flags bestätigen, kein Rückfall auf Stock | |
| `device-fixes/fix-manifest-names.sh` | post-update | GL.iNet GL-MT2500 (MaxLinear-PHY), MikroTik wAPR-2nD, Xiaomi RA75, Cudy M3000 v1, Linksys WHW01, Arcadyan VGV7510KW22: Name aus dem DTS-Modell zusätzlich ins Manifest (`manifest_aliases`), sonst findet der Autoupdater nie ein Update. Fehler in Gluon selbst, nicht in unseren Einträgen; läuft nach allen `targets`-Skripten | |
| `device-fixes/fix-xiaomi-ax6s-compat-version.sh` | post-update | Xiaomi Redmi AX6S: `board.d/05_compat-version` setzt bei der Erstinstallation `compat_version` 2.0 (wie OpenWrt beim E8450 UBI); sonst steht ein per factory.bin umgestellter Knoten auf 1.0 und bekommt kein Update mehr | |
| `targets/additionaltargets.sh` | post-update | zusätzliche Targets und Geräte aus OpenWrt, die Gluon 2026.1 nicht führt. Seit 01.10.2026 auch GL-MT6000, RT-AX59U, WR3000P v1 (filogic) und EAP613 v1 (mt7621), seit 10.10.2026 Mercusys MR80X v3 (filogic), deren Profile OpenWrt schon hat | |
| `devices/erx-ka-imagename.sh` | post-update | EdgeRouter X und X SFP heißen `ubiquiti-edgerouter-x-ka` bzw. `-x-sfp-ka` (DTS-`model` "… KA", `compatible` unverändert). Ein noch nicht migrierter ERX (2023.2, Flash-Layout alt) findet damit keine Manifestzeile und lädt nichts; migrierte Knoten melden `-ka` und bekommen normale Updates. Muss nach `additionaltargets.sh` laufen (dessen Patch hat die alten Zeilen als Kontext). Rücknahme im Skriptkopf. | aus FirmwareConfigs b209af2 (09.09.2026), beim Umzug 27.09. verloren |
| `targets/x86-mbr-sysupgrade.sh` | post-update | x86-generic, -legacy, -64: zusätzlich das MBR-Image (OpenWrt `-squashfs-combined`, Bootpartition ext4) als `images/other/...-mbr-sysupgrade.img.gz`. Für alte x86-Knoten bis Gluon 2021.1, die beim Sprung auf das EFI-Image ihre Konfiguration verlieren (Gluon #2967) | |
| `devices/add-cellular.sh` | post-update | Mobilfunkgerät ZTE MF286R | |
| `network/interfaces-patch.sh` | post-update | primäre MACs und Schnittstellenzuordnung für die zusätzlichen Geräte | |
| `kernel/rtl8221b-skip-mmd30.sh` | post-update | beim PHY-Scan MMD 30 des RTL8221B nicht lesen; sonst ist der 2,5G-Port tot, wenn beim Booten ein Kabel steckt (Cudy TR3000/WR3000H) | Backport OpenWrt 88dcd8c |
| `kernel/ag71xx-rx-ring-no-bug.sh` | post-update | ag71xx: kein `BUG()` bei leerem RX-Ring (RAM-Druck) | |
| `kernel/ag71xx-rx-ring-frag-cache.sh` | post-update | ag71xx: eigener Fragment-Cache für den RX-Ring. Bisher teilen sich die Buffer 32-KB-Blöcke mit kurzlebigen Paketen anderer Treiber (ath9k), und fast jeder der 256 Buffer hält einen ganzen Block fest: gemessen rund 13 MB am TL-WR1043ND v2 mit Verkehr an WAN und LAN, nötig wäre rund 1 MB. Gleiches Verfahren wie im Ralink-Treiber (`fe_rx_ring.frag_cache`). **Am TL-WR1043ND v2 getestet (27.12.2026):** 90 min mit Verkehr am WAN ohne OOM | |
| `kernel/ath10k-rx-ring-frag-cache.sh` | post-update | ath10k (auch SMALLBUFFERS): eigener Fragment-Cache für den HTT-RX-Ring und die RX-Pipes der Copy Engine, gleiches Problem wie bei ag71xx. Gemessen ohne den Patch (27.12.2026), Zuwachs des belegten RAM nach dem Start des Radios: rund 11 MB am Archer C7 v5, 10 MB am WS-AP3825i, 36 MB an der FRITZ!Box 4040 (zwei Radios). Legt `patches/ath10k/992-*` ab, prüft backports 6.18.67. **Am Gerät getestet (27.12.2026)**, nicht zugeordneter Kernelspeicher vorher und nachher: Archer C7 v5 28,7 und 17,5 MB, WS-AP3825i 34,3 und 25,4 MB, FRITZ!Box 4040 79,5 und 37,4 MB. Kein Leck beim An- und Abschalten des WLANs. Wirkt nicht auf ath10k-ct, dafür gibt es `kernel/ath10k-ct-rx-ring-frag-cache.sh` | |
| `kernel/ath10k-ct-rx-ring-frag-cache.sh` | post-update | **Test (30.12.2026):** ath10k-ct (auch SMALLBUFFERS): dieselbe Änderung für den eigenständigen Treiber ath10k-ct, in Gluon bei QCA9888 auf ath79 (etwa Archer C6 v2, EAP225-Outdoor, CPE710) und QCA9980 auf ipq806x. Legt `package/kernel/ath10k-ct/patches/992-*` ab, prüft den Quellstand `bb84e159` und die Fassung 6.18. Übersetzt für ipq40xx und ath79, je mit und ohne SMALLBUFFERS. Am Gerät nicht getestet | eigener Patch |
| `kernel/ath9k-upstream-fixes.sh` | post-update | **Test (31.12.2026):** ath9k, zwei Fehlerbehebungen aus Linux main. 990: Nach 6.36 Tagen Laufzeit gehen Beacons 12.8 ms zu spät raus, je weitere 6.36 Tage noch einmal so viel, Clients mit Stromsparen verpassen sie. 991: Schlafen mehrere Clients, gehen Pakete außerhalb von A-MPDUs auch an wache Clients verloren, betroffen sind vor allem 802.11g-Clients (upstream am Archer C7 v5 45 % Verlust). Legt `patches/ath9k/990-*` und `991-*` ab, prüft backports 6.18.67. Für ath79 übersetzt, am Gerät nicht getestet | Linux [15a174764be1](https://github.com/torvalds/linux/commit/15a174764be1) (Felix K., in 6.18.y seit 19.12.2026) und [b1fd0a400f4e](https://github.com/torvalds/linux/commit/b1fd0a400f4e) (Dominik Engelhardt), unverändert |
| `kernel/mac80211-mesh-ba-teardown.sh` | post-update | mac80211, alle Targets: Block-Ack-Sitzungen eines Mesh-Peers abbauen, sobald sein Link ESTAB verlässt. Sonst verwirft ein Nachbar nach dem Neustart eines Knotens dessen Unicast minutenlang bis stundenlang (alte RX-Reorder-Sitzung), OGMs kommen weiter an. Legt `patches/subsys/980-*` ab, prüft backports 6.18.67. Für ath11k gehört `kernel/ath11k-reo-ssn.sh` dazu | Florian Maurer, linux-wireless (offen), unverändert |
| `kernel/ath11k-reo-ssn.sh` | post-update | ath11k: beim Stoppen der RX-Aggregation das SSN-valid-Bit der REO-Queue löschen. Sonst behält die Hardware-Reorder-Queue den alten Fensteranfang, und ein Mesh-Peer, der wieder bei Sequenznummer 0 anfängt, bleibt trotz des mac80211-Patches bis zu 2047 Rahmen lang stumm. Legt `patches/ath11k/980-*` ab, prüft backports 6.18.67. **Test (26.11.2026)**, zusammen mit `kernel/mac80211-mesh-ba-teardown.sh` am MR80X v2 gemessen: nach Neustarts 959 von 960 Mesh-Strecken sofort per Unicast erreichbar (`devices/mercusys-mr80x-v2/README.md`) | Florian Maurer, ath-next (offen, eingereicht 25.11.2026), unverändert |
| `kernel/ath11k-mesh-no-amsdu.sh` | post-update | ath11k: auf Mesh-Interfaces keine A-MSDUs senden (per WMI auf einen MSDU begrenzt). Die Firmware zählt die Mesh Control im Teilrahmen mit; Empfänger, die A-MSDUs in Hardware zerlegen, verlieren dann alle Teilrahmen außer dem ersten. Legt `patches/ath11k/981-*` ab, prüft backports 6.18.67. **Test (26.11.2026)**, am MR80X v2 gemessen: Durchsatz zum MT7986 auf 5 GHz 2- bis 5-fach, zu anderen Empfängern bis zu 10 % weniger; die stumme 5-GHz-Strecke MR80X v2 → mt76x2 bleibt (`devices/mercusys-mr80x-v2/README.md`) | Florian Maurer, ath-next (offen, eingereicht 22.11.2026), unverändert |
| `kernel/ath11k-rxdma-frag-cache.sh` | post-update | ath11k: eigener Fragment-Cache für die RXDMA-Ringe, gleiches Problem wie bei ath10k. Gemessen ohne den Patch (27.12.2026) am MR80X v2: rund 18 MB Zuwachs in den ersten Sekunden mit Mesh-Verkehr. Legt `patches/ath11k/982-*` ab, prüft backports 6.18.67. **Am MR80X v2 getestet (27.12.2026):** nicht zugeordneter Kernelspeicher in den ersten Minuten 61 statt 70 MB, nach 28 min 65 MB, kein Leck beim An- und Abschalten des WLANs | Mark Ruvald Pedersen, OpenWrt-PR [24254](https://github.com/openwrt/openwrt/pull/24254) (offen), Fassung von Sahil Bakshi aus [27477](https://github.com/openwrt/openwrt/pull/27477) (offen); nur Include-Kontext angepasst |
| `kernel/mac80211-mesh-peer-capa.sh` | post-update | mac80211, alle Targets: Tritt ein Mesh-Peer mit anderer Kanalbreite, HT-Einstellung oder NSS neu bei, während sein Stationseintrag bleibt, erfahren Treiber mit Hardware-Ratensteuerung (ath10k, ath11k, mt7915/MT7981/MT7986) davon nichts; die Firmware bleibt bei den Raten des ersten Kontakts, notfalls Legacy. Minstrel-Treiber (ath9k, mt7603, mt76x0/x2, mt7615) waren nicht betroffen. Legt `patches/subsys/981-*` ab, nach 980 (`kernel/mac80211-mesh-ba-teardown.sh`), prüft backports 6.18.67 | Florian Maurer, wireless-next (offen, patchwork 14930301, eingereicht 01.11.2026). **Angepasst** auf 6.18 (rx_nss nach rate_control_rate_init wie IBSS); ohne Fuzz nach 980, gebaut, am Gerät noch nicht getestet |
| `kernel/mac80211-mesh-hw-ba-remove-sta.sh` | post-update | mac80211, wirkt auf ath10k, ath10k-ct und ath11k: Station eines Mesh-Peers entfernen, sobald sein Link ESTAB verlässt. Bei diesen Treibern führt die Firmware die Sende-Aggregation selbst, 980 erreicht sie nicht. Gemessen ohne den Patch (27.12.2026) zwischen zwei MR80X v2 auf 5 GHz: Nach dem Neustart eines Radios sendet der andere nur noch mit 25 bis 34 statt 120 bis 151 Mbit/s (TCP), `station del` am Sender heilt sofort. Legt `patches/subsys/983-*` ab, nach 980, prüft backports 6.18.67. **Am Gerät getestet (28.12.2026), 5 GHz, TCP:** zwei MR80X v2 (ath11k) nach 8 Radio-Neustarts 139 bis 185 Mbit/s. FRITZ!Box 4040 (ath10k) an einem EX400 nach 6 Radio-Neustarts und 6 harten Neustarts des Nachbarn 70 bis 78 und 133 bis 184 Mbit/s, ohne den Patch 2 bis 10 in Senderichtung, 6 von 6 Runden. ath10k-ct am Gerät nicht getestet | eigener Patch |
| `kernel/ath11k-mesh-ampdu-len.sh` | post-update | ath11k: auf Mesh-Interfaces die volle A-MPDU-Länge ankündigen. Bisher meldet das Mesh-Interface am MR80X v2 den Exponenten 1 statt 3, die Nachbarn senden dann höchstens ein Viertel der möglichen Länge. Legt `patches/ath11k/983-*` ab, prüft backports 6.18.67. **Am Gerät getestet (28.12.2026)** zusammen mit `mac80211-mesh-hw-ba-remove-sta.sh`, zwei MR80X v2, 139 bis 185 Mbit/s (TCP), keine Auffälligkeit. Der Anteil dieses Patches ist nicht einzeln gemessen | Julius Bairaktaris, linux-wireless (23.12.2026, am 26.12.2026 zurückgezogen, soll gebündelt wiederkommen), unverändert |
| `kernel/mtk-eth-small-frag.sh` | post-update | **Test (13.10.2026):** mtk_eth_soc behandelt Fragmente unter 16 Byte (segmentieren bzw. linearisieren) auf allen Netsys-Versionen statt nur v1 (`hack-6.12/792-...`). Nach MediaTek mtk-openwrt-feeds `241d8642`; Kandidat gegen TX-Timeouts auf MT7981 (Cudy TR3000) | Mason Chang (MediaTek), auf 6.12 übertragen |
| `targets/ath10k-thermal.sh` | post-update | **Test (10.10.2026):** `try_config('ATH10K_THERMAL', true)` in `targets/generic`: ath10k-Temperatur über hwmon/thermal, zieht `kmod-hwmon-core` und `kmod-thermal` ins Image. Wird nach dem Test (Flash C25, RAM 64 MB) behalten oder zurückgerollt | |

Nicht angewendet:

| Pfad | Inhalt |
| --- | --- |
| `parked/squashfs-blocksize-per-device.sh` | squashfs-Blockgröße je Gerät (vorbereitet, nicht aktiv) |

## Abhängigkeiten

`apply.sh` hält die nötige Reihenfolge ein. Wer Skripte einzeln aufruft,
muss sie beachten; alle übrigen Skripte sind voneinander unabhängig.

* `devices/erx-ka-imagename.sh` nach `targets/additionaltargets.sh` (dessen
  Patch für ramips-mt7621 hat die alten ERX-Zeilen als Kontext).
* `devices/tplink-eap620-hd-v1/targets.sh` nach `targets/additionaltargets.sh`
  (Kontext: Eintrag netgear-wax218).
* `device-fixes/fix-manifest-names.sh` nach allen `targets`-Skripten.
* `targets/filogic-mt7986.sh` nach `devices/zyxel-nwa90ax/targets.sh`,
  danach `devices/tplink-eap683/targets.sh`, danach
  `devices/zyxel-wx5600-t0/targets.sh`: Jeder hängt seinen Block hinter den
  des vorigen ans Ende von `targets/mediatek-filogic`.
* `kernel/mac80211-mesh-peer-capa.sh` nach
  `kernel/mac80211-mesh-ba-teardown.sh`: 981 setzt beim Bau auf 980 auf, das
  Skript prüft, dass 980 im Baum liegt. Dasselbe gilt für
  `kernel/mac80211-mesh-hw-ba-remove-sta.sh` (983).
* `devices/mercusys-mr80x-v2/targets.sh` und
  `devices/glinet-gl-mg1300/targets.sh` brauchen das jeweils zugehörige
  `openwrt.sh` aus pre-update und `make update` davor; sie prüfen das selbst.

## Entfernt

Gegenüber `v2025.1.x` (25.12.2026), weil Gluon 2026.1 oder OpenWrt 25.12.7 es
selbst mitbringt:

| Skript | enthalten seit |
| --- | --- |
| `devices/aruba-ap-32x/` | OpenWrt 65f01eb357, Gluon-Eintrag `aruba-ap-32x` |
| `openwrt.sh` von `zyxel-nwa90ax` | OpenWrt 4193422377, e34e874a11, 2cc8d3e382 |
| `openwrt.sh` von `cudy-ap3000-wall-v1` | OpenWrt 45788a48c7 |
| `openwrt.sh` von `cudy-wr3000u-v1` | OpenWrt 95dec97d08 |
| `openwrt.sh` von `tplink-eap620-hd-v1` | OpenWrt 4b6e7da0f7 |
| `openwrt.sh` von `cudy-m3000-v2-yt8821` | OpenWrt 4d66f702c9, ca825537fb |
| `openwrt.sh` von `tplink-eap683` | OpenWrt 07a8ae37c2, dbb6f0b547 |
| `openwrt.sh` von `zyxel-wx5600-t0` | OpenWrt 413b237d13, 6c2304f3c6. Nicht in 25.12: 263751111e (`fw_printsys` liest das U-Boot-Environment des Herstellers bei WX5600-T0 und EX5601-T0). Bewusst weggelassen, weder Gluon noch das Update nutzen es |
| `openwrt.sh` von `glinet-axt1800` | OpenWrt c3f2bb7afc; das Target `qualcommax-ipq60xx` führt Gluon selbst |
| 29 der 44 Patches von `mercusys-mr80x-v2` | Subtarget ipq50xx in OpenWrt 25.12, Target `qualcommax-ipq50xx` in Gluon |
| `devices/remove-dlink-m30-recovery.sh`, `devices/remove-dlink-m60-recovery.sh` | Gluon 2026.1 baut für beide kein recovery-Image |
| `kernel/mt7530-phy-disable-eee.sh` | Kernel 6.12 (`mtk-ge.c`) |
| `kernel/mt7915-ps-aql/` | Gluon-Patches 0006 bis 0010 und mt76-Pin von OpenWrt |
| `kernel/mpc85xx-simpleimage-loader/` | OpenWrt 9933db673b legt alle simpleImage-Loader auf 0x3000000 |

Früher:

* `parked/cudy-rtl8221b-irq-parent.sh` (20.12.2026): OpenWrt hat seit 24.10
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
