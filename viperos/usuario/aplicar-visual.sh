#!/usr/bin/env bash
# Barra no topo (estilo Mac) + dock com menu iniciar embaixo (Windows + Mac).
# Rode já dentro do Plasma. Substitui os painéis atuais.
set -euo pipefail

CFG="$HOME/.config/plasma-org.kde.plasma.desktop-appletsrc"
[[ -f "$CFG" ]] && cp "$CFG" "$CFG.antes-viperos.$(date +%s)"

read -r -d '' LAYOUT <<'JS' || true
panels().forEach(function (p) { p.remove(); });

var topo = new Panel;
topo.location = "top";
topo.height = 30;
topo.addWidget("org.kde.plasma.appmenu");
topo.addWidget("org.kde.plasma.panelspacer");
topo.addWidget("org.kde.plasma.systemtray");
topo.addWidget("org.kde.plasma.digitalclock");

var dock = new Panel;
dock.location = "bottom";
dock.height = 52;
dock.alignment = "center";
dock.lengthMode = "fit";
dock.floating = true;
dock.addWidget("org.kde.plasma.kickoff");
dock.addWidget("org.kde.plasma.icontasks");
JS

qdbus6 org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript "$LAYOUT"
echo "Visual aplicado. Busca rápida: Alt+Espaço."
