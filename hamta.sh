#!/bin/bash
# Hämtar senaste versionen från miljön och packar upp den till läsbara filer i src/.
# Kör efter ändringar i Copilot Studio / Power Automate / Power Apps, och committa sedan.
set -euo pipefail
PAC=~/.dotnet/tools/pac
mkdir -p out
$PAC solution export --name ITassistenten --path out/ITassistenten.zip --overwrite
$PAC solution unpack --zipfile out/ITassistenten.zip --folder src --packagetype Unmanaged --allowDelete
$PAC canvas unpack --msapp src/CanvasApps/crfab_itrenden_a1f0f_DocumentUri.msapp --sources canvas-src
git status --short
