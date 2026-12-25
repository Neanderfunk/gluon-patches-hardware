#!/bin/bash
#
# MT7986-Geraete aus OpenWrt, die Gluon 2026.1 nicht fuehrt (Phase
# post-update). Nur Gluon-Eintraege: die Profile hat OpenWrt schon.
# Bei uns ungetestet.
#
# Der Patch haengt einen Block ans Ende von targets/mediatek-filogic und hat
# als Kontext den Eintrag zyxel-nwa50ax-pro samt Alias aus
# devices/zyxel-nwa90ax/targets.sh; muss also danach laufen.
#
# Aufruf aus dem Gluon-Verzeichnis, so wie apply.sh es tut.

. "$(dirname "${BASH_SOURCE[0]}")/../lib-patch.sh"

echo "MT7986-Geraete aus OpenWrt (filogic)"

apply_patch "$PATCH_DIR/targets-mediatek-filogic-mt7986.patch" \
  "targets/mediatek-filogic" \
  'xiaomi_redmi-router-ax6000-ubootmod'
