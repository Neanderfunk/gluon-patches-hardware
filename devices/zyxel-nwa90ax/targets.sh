#!/bin/bash
#
# Zyxel NWA90AX / NWA90AX Pro: Gluon-Geraeteeintrag (Phase post-update).
#
# Prueft zuerst, dass OpenWrt das Profil mitbringt (ab 25.12), und traegt dann die Geraete als
# Aliase ein: NWA90AX in targets/ramips-mt7621 (zyxel-nwa50ax), NWA90AX Pro
# in targets/mediatek-filogic (zyxel-nwa50ax-pro).
#
# Aufruf aus dem Gluon-Verzeichnis, so wie apply.sh es tut.

. "$(dirname "${BASH_SOURCE[0]}")/../../lib-patch.sh"

echo "Zyxel NWA90AX / NWA90AX Pro: Gluon-Target"

grep -q '77 e1' "openwrt/target/linux/ramips/image/mt7621.mk" 2>/dev/null \
  || patch_abort "'77 e1' fehlt in openwrt/target/linux/ramips/image/mt7621.mk - OpenWrt aelter als 25.12?"

grep -q '81 e1' "openwrt/target/linux/mediatek/image/filogic.mk" 2>/dev/null \
  || patch_abort "'81 e1' fehlt in openwrt/target/linux/mediatek/image/filogic.mk - OpenWrt aelter als 25.12?"

apply_patch "$PATCH_DIR/$(cd "$PATCH_DIR" && ls targets-*.patch)" \
  "targets/ramips-mt7621" \
  'zyxel-nwa90ax'
