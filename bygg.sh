#!/bin/bash
# Bygger lösningen från källkoden i src/ och kan importera den till en miljö.
#   ./bygg.sh              -> packar till out/ITassistenten.zip
#   ./bygg.sh importera    -> packar och importerar till aktiv miljö (pac env select)
set -euo pipefail
PAC=~/.dotnet/tools/pac
mkdir -p out
$PAC solution pack --zipfile out/ITassistenten.zip --folder src --packagetype Unmanaged
if [ "${1:-}" = "importera" ]; then
  $PAC solution import --path out/ITassistenten.zip --publish-changes
fi
