#!/data/data/com.termux/files/usr/bin/bash
# Shared branding for Termux bootstrap scripts

CONFIG_FILE="$HOME/.branding.conf"

# Load saved config if available
if [ -f "$CONFIG_FILE" ]; then
  source "$CONFIG_FILE"
fi

# Defaults
BRAND_URL="${BRAND_URL:-https://yourwebsite.com}"

# Prompt if BRAND_NAME is missing
if [ -z "$BRAND_NAME" ]; then
  read -rp "👤 Enter your brand name: " BRAND_NAME
  BRAND_NAME=${BRAND_NAME:-Kevin Juma}   # fallback

  # Save choice for future sessions
  {
    echo "BRAND_NAME=\"$BRAND_NAME\""
    echo "BRAND_URL=\"$BRAND_URL\""
  } > "$CONFIG_FILE"
fi

show_branding_intro() {
  clear
  echo "========================================"
  echo " 🚀 Termux Zsh Environment Bootstrapper"
  echo "========================================"

  # Ensure figlet is installed
  if ! command -v figlet >/dev/null 2>&1; then
    pkg install -y figlet > /dev/null 2>&1
  fi

  # Render dynamic banner
  if command -v lolcat >/dev/null 2>&1; then
    figlet -c "$BRAND_NAME" | lolcat
  else
    figlet -c "$BRAND_NAME"
  fi

  echo "🎨 Branded for: $BRAND_NAME"
  echo ""

  # QR code section
  if command -v qrencode >/dev/null 2>&1; then
    echo "📌 Scan to visit: $BRAND_URL"
    qrencode -t ANSIUTF8 "$BRAND_URL"
  else
    pkg install -y qrencode > /dev/null 2>&1
    echo "📌 Scan to visit: $BRAND_URL"
    qrencode -t ANSIUTF8 "$BRAND_URL"
  fi

  echo ""
  sleep 2
}

show_branding_outro() {
  clear
  echo "========================================"
  echo " ✅ Zsh Environment Configured Successfully"
  echo "========================================"
  echo ""
  echo "🎉 Powered by $BRAND_NAME"
  echo "🔗 Visit: $BRAND_URL"
  echo ""
}

# Compatibility wrappers
prompt_branding_info() { show_branding_intro; }
show_completion_message() { show_branding_outro; }
