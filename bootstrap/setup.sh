#!/usr/bin/env bash
set -e

# Define absolute path
SETUP_DIR="$HOME/termux-setup"
ZSHRC="$HOME/.zshrc"
BASHRC="$HOME/.bashrc"

# Load modules
source "$SETUP_DIR/../modules/branding.sh"
source "$SETUP_DIR/../modules/utils.sh"

# Prompt branding info
prompt_branding_info

# Install required packages
if command -v pkg &>/dev/null; then
  pkg update -y && pkg upgrade -y
  pkg install -y git curl zsh ruby figlet
else
  sudo apt update && sudo apt upgrade -y
  sudo apt install -y git curl zsh ruby figlet
fi

# Install lolcat
gem install lolcat --no-document || echo "⚠️ lolcat installation failed."

# Show setup banner
banner "⚙️ Initializing terminal environment..."

# Install Oh My Zsh
install_oh_my_zsh

# 🔒 Safe plugin handling
safe_plugins() {
    local input="$1"
    local valid_plugins=("git" "z" "extract" "sudo" "colored-man-pages")
    local chosen=()

    for p in $input; do
        if [[ " ${valid_plugins[*]} " == *" $p "* ]]; then
            chosen+=("$p")
        else
            echo "⚠️  Skipping invalid plugin: $p"
        fi
    done

    if [ ${#chosen[@]} -eq 0 ]; then
        chosen=("git" "z")
    fi

    echo "${chosen[@]}"
}

# Prompt user for plugin selection
echo "👉 Enter plugins to enable (space-separated), e.g.: git z extract sudo"
read -r user_plugins
plugins=$(safe_plugins "$user_plugins")

# Configure Zsh safely
configure_zsh "$plugins"
prompt_git_identity

# Inject branding loader into .zshrc (idempotent)
BRAND_SNIPPET='[[ -f "$HOME/termux-setup/branding.sh" ]] && source "$HOME/termux-setup/branding.sh" && banner "Welcome back, $USER 👋"'
if ! grep -q 'branding.sh' "$ZSHRC"; then
  echo -e "\n# Load branding on terminal startup" >> "$ZSHRC"
  echo "$BRAND_SNIPPET" >> "$ZSHRC"
  echo "✅ Branding injected into .zshrc"
fi

# Force zsh as default shell (if possible)
if command -v chsh &>/dev/null; then
  chsh -s "$(command -v zsh)" || echo "⚠️ Could not change default shell."
fi

# Termux fallback: ensure .bashrc auto-executes zsh
if command -v termux-info &>/dev/null && ! grep -q 'exec zsh' "$BASHRC"; then
  cat << 'EOF' >> "$BASHRC"

# Auto-start zsh
if [ -x "$(command -v zsh)" ]; then
  exec zsh
fi
EOF
  echo "🔁 Added fallback to .bashrc for Termux."
fi

# --- Ensure Zsh autostarts in Termux ---
echo "[*] Configuring auto-start for Zsh..."

# Function to add exec zsh safely
ensure_exec_zsh() {
    local file="$1"
    if [ -f "$file" ]; then
        if ! grep -q "exec zsh" "$file"; then
            echo "exec zsh" >> "$file"
            echo "    -> Added 'exec zsh' to $file"
        else
            echo "    -> 'exec zsh' already present in $file"
        fi
    else
        echo "exec zsh" > "$file"
        echo "    -> Created $file with 'exec zsh'"
    fi
}

# Patch both .bashrc and .profile
ensure_exec_zsh "$HOME/.bashrc"
ensure_exec_zsh "$HOME/.profile"

# Final confirmation
show_completion_message
