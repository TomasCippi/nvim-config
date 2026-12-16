#!/usr/bin/env bash
# Instalador de la configuracion de Neovim para Linux (Fedora, Ubuntu/Debian, Arch, openSUSE...)
#
# Uso, desde cualquier lado:
#   curl -fsSL https://raw.githubusercontent.com/TomasCippi/nvim-config/main/install.sh | bash
# o despues de clonar el repo:
#   ./install.sh
set -euo pipefail

REPO_URL="https://github.com/TomasCippi/nvim-config.git"
NVIM_MIN="0.10"
NODE_MIN="18"
NODE_LINE="24"   # rama LTS de Node que se instala si hace falta

CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/nvim"
DATA_DIR="${XDG_DATA_HOME:-$HOME/.local/share}/nvim"
COC_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/coc/extensions"
LOCAL_BIN="$HOME/.local/bin"
LOCAL_OPT="$HOME/.local/opt"

info() { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33m[!]\033[0m %s\n' "$*"; }
die()  { printf '\033[1;31m[x]\033[0m %s\n' "$*" >&2; exit 1; }
have() { command -v "$1" >/dev/null 2>&1; }

# Devuelve 0 si la version $1 es >= $2
version_ge() { [ "$(printf '%s\n%s\n' "$2" "$1" | sort -V | head -n1)" = "$2" ]; }

SUDO=""
if [ "$(id -u)" -ne 0 ]; then
  have sudo || die "Hace falta sudo para instalar paquetes del sistema."
  SUDO="sudo"
fi

mkdir -p "$LOCAL_BIN" "$LOCAL_OPT"
export PATH="$LOCAL_BIN:$PATH"

# ------------------------------------------------------------------
# 1. Paquetes del sistema
# ------------------------------------------------------------------
install_system_packages() {
  info "Instalando paquetes del sistema (git, curl, python, sqlite...)"
  if have dnf; then
    $SUDO dnf install -y git curl tar xz unzip python3 python3-neovim sqlite fontconfig
  elif have apt-get; then
    $SUDO apt-get update
    $SUDO env DEBIAN_FRONTEND=noninteractive apt-get install -y git curl tar xz-utils unzip python3 python3-pynvim sqlite3 fontconfig
  elif have pacman; then
    $SUDO pacman -Sy --needed --noconfirm git curl tar xz unzip python python-pynvim sqlite fontconfig
  elif have zypper; then
    $SUDO zypper --non-interactive install git curl tar xz unzip python3 python3-neovim sqlite3 fontconfig
  else
    warn "No reconozco el gestor de paquetes. Instala a mano: git curl tar xz unzip python3 pynvim sqlite3"
  fi
}

# ------------------------------------------------------------------
# 2. Neovim (si no esta o es viejo, se baja la version oficial)
# ------------------------------------------------------------------
nvim_version() { nvim --version 2>/dev/null | head -n1 | sed -E 's/^NVIM v([0-9.]+).*/\1/'; }

install_neovim() {
  if have nvim && version_ge "$(nvim_version)" "$NVIM_MIN"; then
    info "Neovim $(nvim_version) ya esta instalado"
    return
  fi
  local arch
  case "$(uname -m)" in
    x86_64)        arch="x86_64" ;;
    aarch64|arm64) arch="arm64" ;;
    *) die "Arquitectura $(uname -m) no soportada para descargar Neovim" ;;
  esac
  info "Descargando Neovim (ultima version estable) en $LOCAL_OPT/nvim"
  local tmp; tmp="$(mktemp -d)"
  curl -fsSL "https://github.com/neovim/neovim/releases/latest/download/nvim-linux-${arch}.tar.gz" -o "$tmp/nvim.tar.gz"
  rm -rf "$LOCAL_OPT/nvim"
  mkdir -p "$LOCAL_OPT/nvim"
  tar -xzf "$tmp/nvim.tar.gz" -C "$LOCAL_OPT/nvim" --strip-components=1
  ln -sf "$LOCAL_OPT/nvim/bin/nvim" "$LOCAL_BIN/nvim"
  rm -rf "$tmp"
  hash -r
  info "Neovim $(nvim_version) instalado"
}

# ------------------------------------------------------------------
# 3. Node.js (coc.nvim lo necesita)
# ------------------------------------------------------------------
install_node() {
  if have node && have npm && version_ge "$(node -v | tr -d v)" "$NODE_MIN"; then
    info "Node $(node -v) ya esta instalado"
    return
  fi
  local arch
  case "$(uname -m)" in
    x86_64)        arch="x64" ;;
    aarch64|arm64) arch="arm64" ;;
    *) die "Arquitectura $(uname -m) no soportada para descargar Node" ;;
  esac
  local base="https://nodejs.org/dist/latest-v${NODE_LINE}.x"
  local file
  file="$(curl -fsSL "$base/SHASUMS256.txt" | grep -o "node-v[0-9.]*-linux-${arch}\.tar\.xz" | head -n1)"
  [ -n "$file" ] || die "No pude encontrar la descarga de Node"
  info "Descargando $file en $LOCAL_OPT/node"
  local tmp; tmp="$(mktemp -d)"
  curl -fsSL "$base/$file" -o "$tmp/node.tar.xz"
  rm -rf "$LOCAL_OPT/node"
  mkdir -p "$LOCAL_OPT/node"
  tar -xJf "$tmp/node.tar.xz" -C "$LOCAL_OPT/node" --strip-components=1
  for b in node npm npx; do ln -sf "$LOCAL_OPT/node/bin/$b" "$LOCAL_BIN/$b"; done
  rm -rf "$tmp"
  hash -r
  info "Node $(node -v) instalado"
}

# ------------------------------------------------------------------
# 4. Nerd Font (para los iconos)
# ------------------------------------------------------------------
install_font() {
  local fonts="$HOME/.local/share/fonts/JetBrainsMonoNerdFont"
  if fc-list 2>/dev/null | grep -qi "Nerd Font"; then
    info "Ya tenes una Nerd Font instalada"
    return
  fi
  info "Instalando JetBrainsMono Nerd Font"
  local tmp; tmp="$(mktemp -d)"
  if curl -fsSL "https://github.com/ryanoasis/nerd-fonts/releases/latest/download/JetBrainsMono.tar.xz" -o "$tmp/font.tar.xz"; then
    mkdir -p "$fonts"
    tar -xJf "$tmp/font.tar.xz" -C "$fonts"
    have fc-cache && fc-cache -f "$fonts" >/dev/null
    FONT_INSTALLED=1
  else
    warn "No se pudo descargar la fuente (los iconos pueden verse como cuadrados)"
  fi
  rm -rf "$tmp"
}

# ------------------------------------------------------------------
# 5. Poner la configuracion en ~/.config/nvim
# ------------------------------------------------------------------
setup_config() {
  local script_dir=""
  if [ -n "${BASH_SOURCE[0]:-}" ] && [ -f "${BASH_SOURCE[0]}" ]; then
    script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
  fi

  # Ya estamos corriendo desde ~/.config/nvim
  if [ -n "$script_dir" ] && [ "$script_dir" = "$(cd "$CONFIG_DIR" 2>/dev/null && pwd -P)" ]; then
    info "La configuracion ya esta en $CONFIG_DIR"
    return
  fi

  # Ya hay un clon de este repo en ~/.config/nvim: actualizarlo
  if [ -z "$script_dir" ] && [ -d "$CONFIG_DIR/.git" ] && \
     git -C "$CONFIG_DIR" remote get-url origin 2>/dev/null | grep -q "nvim-config"; then
    info "Actualizando la configuracion existente"
    git -C "$CONFIG_DIR" pull --ff-only || warn "No pude actualizar (tenes cambios locales?)"
    return
  fi

  # Si hay otra configuracion, se guarda una copia
  if [ -e "$CONFIG_DIR" ] || [ -L "$CONFIG_DIR" ]; then
    local backup="$CONFIG_DIR.bak.$(date +%Y%m%d-%H%M%S)"
    warn "Ya existia $CONFIG_DIR: la muevo a $backup"
    mv "$CONFIG_DIR" "$backup"
  fi
  mkdir -p "$(dirname "$CONFIG_DIR")"

  if [ -n "$script_dir" ] && [ -f "$script_dir/init.vim" ]; then
    info "Enlazando $script_dir -> $CONFIG_DIR"
    ln -s "$script_dir" "$CONFIG_DIR"
  else
    info "Clonando $REPO_URL en $CONFIG_DIR"
    git clone --depth 1 "$REPO_URL" "$CONFIG_DIR"
  fi
}

# ------------------------------------------------------------------
# 6. Plugins y extensiones de coc
# ------------------------------------------------------------------
install_plugins() {
  info "Instalando vim-plug y los plugins"
  curl -fsLo "$DATA_DIR/site/autoload/plug.vim" --create-dirs \
    https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim
  nvim --headless "+PlugInstall --sync" +qa

  info "Instalando extensiones de coc (autocompletado)"
  mkdir -p "$COC_DIR"
  [ -f "$COC_DIR/package.json" ] || echo '{"dependencies":{}}' > "$COC_DIR/package.json"
  local exts
  exts="$(grep -vE '^\s*(#|$)' "$CONFIG_DIR/coc-extensions.txt" | tr '\n' ' ')"
  # shellcheck disable=SC2086
  (cd "$COC_DIR" && npm install $exts --global-style --ignore-scripts --no-bin-links --no-package-lock --omit=dev --no-audit --no-fund)

  if have rustup; then
    info "Agregando rust-analyzer a Rust"
    rustup component add rust-analyzer || warn "No pude instalar rust-analyzer"
  fi
}

# ------------------------------------------------------------------
# 7. Asegurar que ~/.local/bin este en el PATH
# ------------------------------------------------------------------
ensure_path() {
  local line='export PATH="$HOME/.local/bin:$PATH"'
  for rc in "$HOME/.bashrc" "$HOME/.zshrc"; do
    [ -f "$rc" ] || continue
    grep -qF '.local/bin' "$rc" || { printf '\n%s\n' "$line" >> "$rc"; PATH_CHANGED=1; }
  done
}

FONT_INSTALLED=0
PATH_CHANGED=0
install_system_packages
install_neovim
install_node
install_font
setup_config
install_plugins
ensure_path

echo
info "Listo! Abri Neovim con: nvim"
[ "$PATH_CHANGED" = 1 ] && warn "Abri una terminal nueva (o corre: source ~/.bashrc) para que se actualice el PATH."
[ "$FONT_INSTALLED" = 1 ] && warn "Elegi 'JetBrainsMono Nerd Font' como fuente de tu terminal para ver los iconos."
have rustup || warn "Rust no esta instalado: si lo instalas despues, corre 'rustup component add rust-analyzer'."
exit 0
