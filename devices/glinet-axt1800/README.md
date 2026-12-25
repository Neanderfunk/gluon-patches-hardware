# GL.iNet GL-AX1800 / GL-AXT1800 (qualcommax-ipq60xx)

Das Subtarget samt beiden Geräten bringt OpenWrt 25.12 selbst mit, das Target
`qualcommax-ipq60xx` führt Gluon 2026.1. Hier liegt nur der Gluon-Eintrag
(`targets.sh`, post-update). Der Backport auf OpenWrt 24.10 liegt im Zweig
`v2025.1.x`; die Messungen unten stammen von dort.

**Stand 18.10.2026.** Am GL-AXT1800 erprobt (siehe unten), der GL-AX1800 ist
ungetestet.

## Gerät

- IPQ6000, 512 MiB RAM, 128 MiB NAND, QCA8075, WLAN 2x2 2.4 GHz und
  2x2 5 GHz (802.11ax, ath11k IPQ6018), USB 3.0.
- GL-AXT1800 (Slate AX): Reiserouter mit Lüfter (`kmod-hwmon-pwmfan`),
  SD-Slot, 2x LAN und WAN. GL-AX1800 (Flint): 4x LAN und WAN.
- Installation laut OpenWrt-Commit: `factory.bin` über die Upgrade-Seite der
  GL.iNet-Firmware, Einstellungen nicht behalten. Oder U-Boot-Web-Failsafe:
  Reset 5 Sekunden halten, http://192.168.1.1, dort `factory.ubi`.

Der Lüfter-Fix 5feee05dbb aus OpenWrt main ist hier nicht nötig: Der
pwm-ipq-Treiber aus `patches-6.12/0141` sucht pre_div/pwm_div selbst, der
Fehler steckt erst in der späteren Treiberfassung (geprüft 25.12.2026).

## Am Gerät (18.10.2026, GL-AXT1800)

Lokaler Probebau (Stand 9d88641), per `sysupgrade -n -F` aus OpenWrt 25.12.1
geflasht. Auf dem Gerät lief vorher versehentlich das Image
des GL-AX1800; das erzwungene sysupgrade ging trotzdem glatt (gleiche
NAND-Aufteilung bis auf rootfs).

- Board `glinet,gl-axt1800`, Mesh auf mesh0 und mesh1 mit Nachbarn.
- MACs: primär = wan = Aufkleber `…:84`, lan `…:85`, phy1 (2.4 GHz) `…:86`,
  phy0 (5 GHz) `…:87`; die Caldata-Rechnung über `get_mac_label` greift.
- Lüfter: `pwm-fan` gebunden, pwm1 36, rund 800 U/min bei 46 °C, Kühlstufe
  0 von 3 (Trips 50/75/100 °C).
- Lüfter per `hwmon/pwm1` steuerbar (am Gerät beobachtet): 255 wird auf
  192 begrenzt (höchste Kühlstufe), rund 4500 U/min; 0 schaltet ab. Die
  Thermal-Regelung setzt den Wert nach gut 10 Sekunden auf ihre Stufe zurück.
- SDHCI-Controller erkannt (`mmc0`), Karte nicht getestet.
- RAM: 410 MiB gesamt, rund 150 MiB verfügbar 5 Minuten nach dem Start.

Noch offen: Durchsatz, Lüfter unter Last.
