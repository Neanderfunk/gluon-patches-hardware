#!/bin/bash
#
# GL.iNet GL-AX1800/GL-AXT1800: Gluon-Target qualcommax-ipq60xx
# (Phase post-update).
#
# Prueft zuerst, dass OpenWrt das Profil mitbringt (ab 25.12), und ergaenzt
# dann targets/qualcommax-ipq60xx, das Gluon 2026.1 selbst mitbringt.
#
# Aufruf aus dem Gluon-Verzeichnis, so wie apply.sh es tut.

. "$(dirname "${BASH_SOURCE[0]}")/../../lib-patch.sh"

echo "GL.iNet GL-AX1800/AXT1800 (ipq60xx): Gluon-Target"

grep -q 'Device/glinet_gl-axt1800' "openwrt/target/linux/qualcommax/image/ipq60xx.mk" 2>/dev/null \
  || patch_abort "'Device/glinet_gl-axt1800' fehlt in openwrt/target/linux/qualcommax/image/ipq60xx.mk - OpenWrt aelter als 25.12?"

apply_patch "$PATCH_DIR/targets-qualcommax-ipq60xx.patch" \
  "targets/qualcommax-ipq60xx" \
  'glinet_gl-axt1800'
