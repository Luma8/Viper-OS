#!/usr/bin/env bash
# Viper OS: transforma um Arch recém-instalado.
# Uso:  ./instalar.sh            instala
#       ./instalar.sh --simular  só mostra o que seria feito
set -euo pipefail

DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SIMULAR=0
[[ "${1:-}" == "--simular" ]] && SIMULAR=1

rodar() {
  if ((SIMULAR)); then printf '  [simulação] %s\n' "$*"; else "$@"; fi
}
aviso() { printf '\n==> %s\n' "$*"; }
perguntar() {
  local r
  read -rp "$1 [s/N] " r
  [[ "$r" == [sS] ]]
}
lista() { grep -Ev '^[[:space:]]*(#|$)' "$DIR/pacotes/$1"; }

if ((EUID == 0)); then
  echo "Rode como seu usuário normal, sem sudo." >&2
  exit 1
fi
if ((!SIMULAR)) && [[ ! -f /etc/arch-release ]]; then
  echo "Este script é só para Arch Linux." >&2
  exit 1
fi

aviso "Ativando o repositório multilib (necessário para a Steam)"
if ! grep -q '^\[multilib\]' /etc/pacman.conf 2>/dev/null; then
  rodar sudo cp /etc/pacman.conf /etc/pacman.conf.antes-viperos
  rodar sudo sed -i '/^#\[multilib\]/,/^#Include/ s/^#//' /etc/pacman.conf
fi

aviso "Atualizando o sistema"
rodar sudo pacman -Syu --needed pciutils

aviso "Detectando a placa de vídeo"
GPUS="$(lspci 2>/dev/null | grep -Ei 'vga|3d|display' || true)"
echo "${GPUS:-nenhuma detectada}"
VIDEO=()
if grep -qi nvidia <<<"$GPUS"; then
  VIDEO+=(nvidia-open-dkms nvidia-utils lib32-nvidia-utils nvidia-prime)
fi
if grep -qi intel <<<"$GPUS"; then
  VIDEO+=(vulkan-intel lib32-vulkan-intel)
fi
if grep -Eqi 'amd|radeon' <<<"$GPUS"; then
  VIDEO+=(vulkan-radeon lib32-vulkan-radeon)
fi
# Máquina virtual ou placa desconhecida: Vulkan por software
if ((${#VIDEO[@]} == 0)); then
  VIDEO=(vulkan-swrast lib32-vulkan-swrast)
fi

aviso "Instalando interface, jogos e ferramentas de desenvolvimento"
mapfile -t PACOTES < <(lista base.txt; lista jogos.txt; lista dev.txt)
rodar sudo pacman -S --needed "${PACOTES[@]}" "${VIDEO[@]}"

aviso "Ativando serviços"
rodar sudo systemctl enable NetworkManager bluetooth sddm power-profiles-daemon
rodar sudo systemctl enable docker.socket
rodar git lfs install

aviso "Unity Hub e VS Code (AUR)"
echo "Pacotes do AUR são feitos pela comunidade. Leia o PKGBUILD quando o yay mostrar."
if ((SIMULAR)) || perguntar "Instalar yay, unityhub e visual-studio-code-bin?"; then
  if ! command -v yay >/dev/null; then
    if ((SIMULAR)); then
      echo "  [simulação] baixar, revisar e compilar o yay"
    else
      TMP="$(mktemp -d)"
      git clone https://aur.archlinux.org/yay.git "$TMP/yay"
      less "$TMP/yay/PKGBUILD"
      perguntar "Compilar o yay?" && (cd "$TMP/yay" && makepkg -si)
    fi
  fi
  if ((SIMULAR)) || command -v yay >/dev/null; then
    rodar yay -S --needed unityhub visual-studio-code-bin
    # O editor do Unity precisa desta pasta para salvar preferências
    rodar mkdir -p "$HOME/.local/share/unity3d"
  fi
fi

aviso "Controle da Acer (opcional, alternativa ao NitroSense)"
FABRICANTE="$(cat /sys/class/dmi/id/sys_vendor 2>/dev/null || true)"
if ((SIMULAR)); then
  echo "  [simulação] só em notebook Acer: yay -S --needed div-acer-manager-max"
elif [[ "$FABRICANTE" == *Acer* ]] && command -v yay >/dev/null; then
  echo "Driver não oficial: pode não suportar o seu modelo e mexe nas ventoinhas."
  echo "Modelo detectado: $(cat /sys/class/dmi/id/product_name 2>/dev/null || echo desconhecido)"
  if perguntar "Confira a lista de compatibilidade do DAMX. Instalar?"; then
    if yay -S --needed div-acer-manager-max; then
      echo "Serviços incluídos no pacote (ative com: sudo systemctl enable --now NOME):"
      pacman -Qlq div-acer-manager-max | grep '\.service$' || echo "nenhum"
    else
      echo "A instalação do DAMX falhou; o resto do Viper OS continua."
    fi
  fi
else
  echo "Ignorado (não é Acer ou o yay não foi instalado)."
fi

aviso "Snapshots"
if [[ "$(findmnt -no FSTYPE / 2>/dev/null)" == "btrfs" ]]; then
  rodar sudo pacman -S --needed snapper snap-pac
  if [[ ! -f /etc/snapper/configs/root ]]; then
    rodar sudo snapper -c root create-config / ||
      echo "Não consegui configurar o snapper (talvez /.snapshots já exista). Veja o LEIAME."
  fi
else
  echo "A raiz não é Btrfs: snapshots ignorados."
fi

aviso "Preparando o visual para o seu usuário"
rodar install -Dm755 "$DIR/usuario/aplicar-visual.sh" "$HOME/.local/bin/viperos-visual"

aviso "Pronto. Reinicie, entre no Plasma e rode: ~/.local/bin/viperos-visual"
