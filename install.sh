#!/usr/bin/env sh
set -eu

DIR=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
cd "$DIR"

if ! command -v nvim >/dev/null 2>&1; then
  echo "error: nvim not found in PATH" >&2
  exit 1
fi

if ! nvim --headless -u NONE '+if !has("nvim-0.4.3") | cquit | endif' +qall >/dev/null 2>&1; then
  echo "warning: this config targets Neovim 0.4.3+. Detected:" >&2
  nvim --version | head -1 >&2 || true
fi

mkdir -p "$DIR/autoload" "$DIR/plugged" "$DIR/.data/swap" "$DIR/.data/undo" "$DIR/.data/backup"

PLUG_URL='https://raw.githubusercontent.com/junegunn/vim-plug/master/plug.vim'
if [ ! -f "$DIR/autoload/plug.vim" ]; then
  echo "Installing vim-plug..."
  if command -v curl >/dev/null 2>&1; then
    curl -fLo "$DIR/autoload/plug.vim" --create-dirs "$PLUG_URL"
  elif command -v wget >/dev/null 2>&1; then
    wget -O "$DIR/autoload/plug.vim" "$PLUG_URL"
  else
    echo "error: need curl or wget to download vim-plug" >&2
    exit 1
  fi
fi

echo "Installing plugins into $DIR/plugged ..."
nvim --headless --cmd "let g:min_nvim_quiet_theme_warning=1" -u "$DIR/init.vim" '+PlugInstall --sync' +qall

if [ -x "$DIR/plugged/fzf/install" ]; then
  "$DIR/plugged/fzf/install" --bin >/dev/null || true
fi

echo "Done. Start with: $DIR/nvim.sh"
