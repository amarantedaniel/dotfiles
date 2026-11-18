#!/usr/bin/env bash

set -o errexit -o pipefail -o nounset

echo "installing..."

echo "installing oh-my-zsh..."
[ -d ~/.oh-my-zsh ] || git clone https://github.com/ohmyzsh/ohmyzsh.git ~/.oh-my-zsh
[ -d ~/.oh-my-zsh/custom/plugins/zsh-syntax-highlighting ] || git clone https://github.com/zsh-users/zsh-syntax-highlighting.git ~/.oh-my-zsh/custom/plugins/zsh-syntax-highlighting
[ -d ~/.oh-my-zsh/custom/plugins/zsh-autosuggestions ] || git clone https://github.com/zsh-users/zsh-autosuggestions.git ~/.oh-my-zsh/custom/plugins/zsh-autosuggestions
[ -d ~/.oh-my-zsh/custom/themes/powerlevel10k ] || git clone --depth=1 https://github.com/romkatv/powerlevel10k.git ~/.oh-my-zsh/custom/themes/powerlevel10k
echo "oh-my-zsh installed"

echo "installing homebrew..."
if ! command -v brew >/dev/null 2>&1; then
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
fi

if [ -d /opt/homebrew ]; then
  BREW_PREFIX=/opt/homebrew
else
  BREW_PREFIX=/usr/local
fi
eval "$("$BREW_PREFIX"/bin/brew shellenv)"
grep -qF 'brew shellenv' ~/.zprofile 2>/dev/null || echo "eval \"\$($BREW_PREFIX/bin/brew shellenv)\"" >> ~/.zprofile
echo "homebrew installed"

echo "installing packages from Brewfile..."
if ! brew bundle --file="$(pwd)/Brewfile"; then
  echo "warning: some Brewfile dependencies failed to install."
  echo "  If it's a cask like slack/google-chrome failing with 'chgrp: Operation not permitted',"
  echo "  that app is likely already installed outside Homebrew - grant Full Disk Access to"
  echo "  your terminal app in System Settings > Privacy & Security and re-run, or remove the"
  echo "  existing /Applications copy first. Continuing..."
fi

echo "symlinking dotfiles..."
ln -sf "$(pwd)"/vim/.vimrc ~/.vimrc
ln -sf "$(pwd)"/git/.gitconfig ~/.gitconfig
ln -sf "$(pwd)"/git/.gitignore_global ~/.gitignore_global
ln -sf "$(pwd)"/zsh/.zshrc ~/.zshrc
ln -sf "$(pwd)"/zsh/.zshenv ~/.zshenv

mkdir -p ~/Library/Application\ Support/Code/User
ln -sf "$(pwd)"/vscode/settings.json ~/Library/Application\ Support/Code/User/settings.json

mkdir -p ~/.config/ghostty
ln -sf "$(pwd)"/ghostty/config ~/.config/ghostty/config

mkdir -p ~/.config/gh
ln -sf "$(pwd)"/gh/config.yml ~/.config/gh/config.yml

mkdir -p ~/.config/mise
ln -sf "$(pwd)"/mise/config.toml ~/.config/mise/config.toml

mkdir -p ~/.claude
ln -sf "$(pwd)"/agents/AGENTS.md ~/.claude/CLAUDE.md

mkdir -p ~/.codex
ln -sf "$(pwd)"/agents/AGENTS.md ~/.codex/AGENTS.md
mkdir -p ~/.config/herdr/plugins/config/persiyanov.reviewr
ln -sf "$(pwd)"/herdr/config.toml ~/.config/herdr/config.toml
ln -sf "$(pwd)"/herdr/config-gpui.local.toml ~/.config/herdr/config-gpui.local.toml
ln -sf "$(pwd)"/herdr/plugins/config/persiyanov.reviewr/config.toml ~/.config/herdr/plugins/config/persiyanov.reviewr/config.toml
echo "files symlinked"

echo "importing iTerm color scheme..."
open "$(pwd)"/iterm/Everforest.itermcolors

[ "$SHELL" != "$(command -v zsh)" ] && chsh -s "$(command -v zsh)"
