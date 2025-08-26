#!/usr/bin/env bash

install_oh_my_zsh() {
  if [ ! -d "$HOME/.oh-my-zsh" ]; then
    echo "→ Installing Oh My Zsh..."
    sh -c "$(curl -fsSL https://raw.githubusercontent.com/ohmyzsh/ohmyzsh/master/tools/install.sh)" "" --unattended
  fi
}

configure_zsh() {
  cp zshrc.template ~/.zshrc
  chsh -s "$(command -v zsh)" || echo "⚠️ Could not change default shell. You may need to run 'zsh' manually."
}

prompt_git_identity() {
  echo -e "\n🔧 Git Identity Setup:"
  read -p "Git Username: " username
  read -p "Git Email: " email
  git config --global user.name "$username"
  git config --global user.email "$email"
}
