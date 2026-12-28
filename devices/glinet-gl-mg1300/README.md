# GL.iNet GL-MG1300 (Mango 2, ramips-mt7621)

Portierung auf Gluon 2026.1 (OpenWrt 25.12, Kernel 6.12). **Stand 28.12.2026: am Gerät
noch nicht getestet.**

Nicht verwechseln mit dem GL-MT300N-V2 ("Mango", MT7628, nur 2.4 GHz). Den führt Gluon
selbst unter `ramips-mt76x8`.

## Quelle

OpenWrt PR 24886 von GL.iNet, Stand e507084c386f (31.08.2026), offen am 28.12.2026.

| Datei | Inhalt | gegenüber dem PR |
|---|---|---|
| `0001-generic-…EN25QE16A.patch` | Kennung des NOR-Flash EN25QE16A (2 MB) | Kernel-Patch unter `pending-6.12` statt `pending-6.18`, Inhalt gleich |
| `0002-ramips-…GL-MG1300.patch` | DTS, Image-Profil, `02_network`, `platform.sh` | unverändert |
| `targets-ramips-mt7621.patch` | Gluon-Eintrag `gl.inet-gl-mg1300`, `factory = false` | eigener |

Wird der PR in OpenWrt übernommen, vor dem Entfernen vergleichen, ob sich bis dahin etwas
geändert hat (MAC-Adressen, Partitionen).

## Gerät

- MT7621A, 128 MB RAM, 2 MB SPI-NOR (Bootloader, Kalibrierung), 128 MB SPI-NAND (UBI,
  Kernel im UBI)
- WLAN MT7615D, ein Chip für 2.4 und 5 GHz (DBDC), je 2x2. Aufbau im DTS wie beim
  GL-MT1300, den Gluon führt
- Ports `lan` und `wan`, je Gigabit; 1x USB 3.0, Strom schaltbar über GPIO 12 (`usb_power`)
- Tasten: Reset und ein Schiebeschalter (`BTN_0`), den weder OpenWrt noch Gluon auswerten
- MAC: WAN = Etikett, LAN +1, 2.4 GHz +2, 5 GHz +3. Gluon nimmt über `label-mac-device` die
  vom Etikett als primäre MAC

## Flashen

Angaben aus dem PR und seiner Diskussion, von uns nicht geprüft:

- Aus der Stock-Firmware: das `sysupgrade.bin` über die Upgrade-Seite, **ohne** Übernahme der
  Einstellungen. Per Shell `sysupgrade -n`.
- Notweg: Weboberfläche des U-Boot unter 192.168.1.1.
- **Vorher sichern:** die NOR-Partition `factory` (`/dev/mtd…`, 64 KB). Sie enthält die
  WLAN-Kalibrierung und die MAC-Adressen und ist nicht wiederherstellbar.

## Geprüft

- Beide OpenWrt-Commits passen ohne Änderung am Kontext auf v25.12.7, der Kernel-Patch auf
  6.12.122 ohne Fuzz nach 476 und 477.
- DTS mit den Headern von 6.12.122 übersetzt, keine Warnung. `eon.c` übersetzt.
- mt76 in 25.12 liest die MAC-Adressen je Band aus `band@0` und `band@1`, auch für den
  zweiten Funkteil des MT7615D (im Quelltext gelesen).

## Am Gerät zu prüfen

- Start nach dem Flashen aus der Stock-Firmware, danach ein sysupgrade von Gluon zu Gluon
- primäre MAC gleich Etikett, vier verschiedene MAC-Adressen
- LAN und WAN nicht vertauscht, Tunnel über WAN
- 802.11s auf 2.4 und 5 GHz gleichzeitig, dazu AP auf beiden Bändern
- freier RAM im Betrieb
- Reset-Taste (Setup-Mode), LED, USB
