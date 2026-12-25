#!/bin/bash
#
# Zyxel WX5600-T0: Gluon-Geraeteeintrag (Phase post-update).
#
# Prueft zuerst, dass OpenWrt das Profil mitbringt (ab 25.12), und haengt dann das Geraet ans Ende von
# targets/mediatek-filogic (nach targets/filogic-mt7986.sh).
#
# Aufruf aus dem Gluon-Verzeichnis, so wie apply.sh es tut.

. "$(dirname "${BASH_SOURCE[0]}")/../../lib-patch.sh"

echo "Zyxel WX5600-T0: Gluon-Target"

grep -q 'Device/zyxel_wx5600-t0-ubootmod' "openwrt/target/linux/mediatek/image/filogic.mk" 2>/dev/null \
  || patch_abort "'Device/zyxel_wx5600-t0-ubootmod' fehlt in openwrt/target/linux/mediatek/image/filogic.mk - OpenWrt aelter als 25.12?"

apply_patch "$PATCH_DIR/targets-mediatek-filogic-wx5600.patch" \
  "targets/mediatek-filogic" \
  'zyxel_wx5600-t0-ubootmod'
