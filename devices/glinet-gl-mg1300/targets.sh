#!/bin/bash
#
# GL.iNet GL-MG1300 (Mango 2): Gluon-Geraeteeintrag (Phase post-update).
#
# Prueft zuerst, dass das Profil aus openwrt.sh (pre-update) im Baum steht, und
# traegt dann das Geraet in targets/ramips-mt7621 ein.
#
# Aufruf aus dem Gluon-Verzeichnis, so wie apply.sh es tut.

. "$(dirname "${BASH_SOURCE[0]}")/../../lib-patch.sh"

echo "GL.iNet GL-MG1300 (Mango 2): Gluon-Target"

grep -q 'Device/glinet_gl-mg1300' "openwrt/target/linux/ramips/image/mt7621.mk" 2>/dev/null \
  || patch_abort "'Device/glinet_gl-mg1300' fehlt in openwrt/target/linux/ramips/image/mt7621.mk - lief openwrt.sh vor 'make update'?"

apply_patch "$PATCH_DIR/$(cd "$PATCH_DIR" && ls targets-*.patch)" \
  "targets/ramips-mt7621" \
  'glinet_gl-mg1300'
