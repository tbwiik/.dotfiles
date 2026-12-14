#!/usr/bin/env bash

# Startup script for setting up macOS with your .dotfiles

# Exit on error
set -e

# Variables
dotfiles_dir="$HOME/.dotfiles"
brewfile="$dotfiles_dir/Brewfile"
ohmyzsh_dir="$HOME/.oh-my-zsh"

# Function to print messages
info() {
    printf "\033[1;34m[INFO]\033[0m %s\n" "$1"
}

# Ask for sudo password upfront
if sudo -v; then
    info "Sudo credentials cached."
else
    echo "Sudo authentication failed."
    exit 1
fi

# Keep sudo alive while script runs
while true; do
    sudo -n true
    sleep 60
    kill -0 "$$" || exit
done 2>/dev/null &

# 1. Install Xcode Command Line Tools if not installed
if ! xcode-select -p &>/dev/null; then
    info "Installing Xcode Command Line Tools..."
    xcode-select --install
    # Wait until installation finishes
    read -p "Press [Enter] once Xcode CLI Tools are installed..."
else
    info "Xcode Command Line Tools already installed."
fi

# 2. Install Homebrew if not installed
if ! command -v brew &>/dev/null; then
    info "Installing Homebrew..."
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
else
    info "Homebrew already installed."
fi

# Ensure Homebrew is on PATH now and in future login shells
brew_bin="/opt/homebrew/bin/brew"
if [ -x "$brew_bin" ]; then
    eval "$("$brew_bin" shellenv)"
    if ! grep -qs "brew shellenv" "$HOME/.zprofile"; then
        info "Adding Homebrew to PATH in ~/.zprofile..."
        echo 'eval "$(/opt/homebrew/bin/brew shellenv)"' >> "$HOME/.zprofile"
    fi
fi

# 3. Install Brewfile packages
if [ -f "$brewfile" ]; then
    info "Installing Homebrew packages from Brewfile..."
    brew bundle --file="$brewfile"
else
    info "Brewfile not found. Skipping package installation."
fi

# 4. Install Oh My Zsh
if [ ! -d "$ohmyzsh_dir" ]; then
    info "Installing Oh My Zsh..."
    RUNZSH=no CHSH=no sh -c \
        "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)"
else
    info "Oh My Zsh already installed."
fi

# 5. Install Oh My Zsh plugins and themes
ZSH_CUSTOM="${ZSH_CUSTOM:-$HOME/.oh-my-zsh/custom}"

install_plugin() {
    local name="$1"
    local repo="$2"
    local target="$ZSH_CUSTOM/plugins/$name"

    if [ ! -d "$target" ]; then
        info "Installing zsh plugin: $name"
        git clone --depth=1 "$repo" "$target"
    else
        info "zsh plugin '$name' already installed."
    fi
}

install_theme() {
    local name="$1"
    local repo="$2"
    local target="$ZSH_CUSTOM/themes/$name"

    if [ ! -d "$target" ]; then
        info "Installing zsh theme: $name"
        git clone --depth=1 "$repo" "$target"
    else
        info "zsh theme '$name' already installed."
    fi
}

# Plugins
install_plugin "zsh-autosuggestions" \
    "https://github.com/zsh-users/zsh-autosuggestions.git"

install_plugin "zsh-syntax-highlighting" \
    "https://github.com/zsh-users/zsh-syntax-highlighting.git"

install_plugin "zsh-completions" \
    "https://github.com/zsh-users/zsh-completions.git"

# Theme
install_theme "powerlevel10k" \
    "https://github.com/romkatv/powerlevel10k.git"

# 6. Symlink dotfiles (files AND directories)
symlink_path() {
    local src="$1"
    local dest="$2"

    if [ ! -e "$src" ]; then
        info "Source $src does not exist. Skipping."
        return
    fi

    mkdir -p "$(dirname "$dest")"

    if [ -L "$dest" ]; then
        if [ "$(readlink "$dest")" = "$src" ]; then
            info "$dest already symlinked correctly."
            return
        else
            info "$dest is a symlink pointing elsewhere. Removing and re-linking."
            rm "$dest"
        fi
    elif [ -e "$dest" ]; then
        info "$dest already exists. Backing up to $dest.backup"
        mv "$dest" "$dest.backup"
    fi

    ln -s "$src" "$dest"
    info "Symlinked $src -> $dest"
}

info "Linking dotfiles..."
symlink_path "$dotfiles_dir/.zshrc" "$HOME/.zshrc"
symlink_path "$dotfiles_dir/.zshenv" "$HOME/.zshenv"
symlink_path "$dotfiles_dir/.p10k.zsh" "$HOME/.p10k.zsh"
symlink_path "$dotfiles_dir/.aliases" "$HOME/.aliases"
symlink_path "$dotfiles_dir/.gitconfig" "$HOME/.gitconfig"
# Git's default global ignore path, so tools that append to it write into the repo
symlink_path "$dotfiles_dir/git/ignore" "$HOME/.config/git/ignore"
symlink_path "$dotfiles_dir/nvim" "$HOME/.config/nvim"
# Link only the file so TPM plugins in ~/.config/tmux/plugins stay out of the repo
symlink_path "$dotfiles_dir/tmux/tmux.conf" "$HOME/.config/tmux/tmux.conf"
symlink_path "$dotfiles_dir/gh/config.yml" "$HOME/.config/gh/config.yml"
symlink_path "$dotfiles_dir/vscode/settings.json" \
    "$HOME/Library/Application Support/Code/User/settings.json"
symlink_path "$dotfiles_dir/copilot/copilot-instructions.md" \
    "$HOME/.copilot/copilot-instructions.md"
symlink_path "$dotfiles_dir/copilot/lsp-config.json" "$HOME/.copilot/lsp-config.json"
symlink_path "$dotfiles_dir/copilot/settings.json" "$HOME/.copilot/settings.json"
# iTerm2 dynamic profile with a Nerd Font (needed for nvim icons)
symlink_path "$dotfiles_dir/iterm2/dotfiles-profile.json" \
    "$HOME/Library/Application Support/iTerm2/DynamicProfiles/dotfiles-profile.json"

# iTerm2 rewrites its prefs on quit, so only set the default profile while it's closed
if pgrep -x iTerm2 &>/dev/null; then
    info "iTerm2 is running. Set the 'Dotfiles' profile as default manually (Settings > Profiles > Other Actions)."
else
    defaults write com.googlecode.iterm2 "Default Bookmark Guid" -string "6f1d1b7e-0c1a-4c43-9a55-d07f11e50001"
    info "Set 'Dotfiles' as the default iTerm2 profile."
fi

# 7. Sync Neovim (NvChad) plugins headlessly so it's ready without manual launch
if command -v nvim &>/dev/null; then
    info "Syncing Neovim plugins (headless)..."
    nvim --headless "+Lazy! sync" +qa || info "Neovim plugin sync exited with a non-zero status."
else
    info "nvim not found, skipping plugin sync."
fi

# 8. Install tmux plugin manager (TPM) and tmux plugins
tpm_dir="$HOME/.config/tmux/plugins/tpm"
if [ ! -d "$tpm_dir" ]; then
    info "Installing tmux plugin manager (TPM)..."
    git clone --depth=1 https://github.com/tmux-plugins/tpm "$tpm_dir"
else
    info "TPM already installed."
fi
if command -v tmux &>/dev/null; then
    info "Installing tmux plugins..."
    "$tpm_dir/bin/install_plugins" || info "tmux plugin install exited with a non-zero status."
fi

# 9. Apply macOS defaults if provided by the dotfiles
macos_script="$dotfiles_dir/.macos.sh"

if [ -f "$macos_script" ]; then
    info "Applying macOS defaults from $macos_script..."
    chmod +x "$macos_script"
    sh "$macos_script" || info "macOS defaults script exited with a non-zero status."
else
    info ".macos.sh not found. Skipping macOS defaults."
fi

info "Setup complete! Restart your terminal or source your .zshrc: source ~/.zshrc"

