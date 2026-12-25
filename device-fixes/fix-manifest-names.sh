#!/bin/bash
#
# GL-MT2500 (MaxLinear-PHY), MikroTik wAPR-2nD, Xiaomi RA75, Cudy M3000 v1,
# Linksys WHW01 und Arcadyan VGV7510KW22: Name aus dem DTS-Modell zusaetzlich
# ins Autoupdater-Manifest. Einzelheiten im Patchkopf.
#
# Laeuft nach allen Skripten, die targets/ath79-mikrotik oder
# targets/mediatek-filogic ergaenzen: deren Patches haben die hier
# geaenderten Zeilen als Kontext.
#
# Wird aus dem Gluon-Verzeichnis heraus aufgerufen, so wie apply.sh es tut.

. "$(dirname "${BASH_SOURCE[0]}")/../lib-patch.sh"

echo "Autoupdater-Namen: GL-MT2500, wAPR-2nD, RA75, M3000 v1, WHW01, VGV7510KW22"

apply_patch "$PATCH_DIR/fix-manifest-names.patch" \
  "targets/mediatek-filogic" \
  'gl.inet-gl-mt2500-maxlinear-phy'
