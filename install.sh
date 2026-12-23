#!/data/data/com.termux/files/usr/bin/bash
# Ek command me install / One-command install
#   curl -fsSL https://raw.githubusercontent.com/yousuf1111/tournament-panel-check/main/install.sh | bash
set -e

RAW="https://raw.githubusercontent.com/yousuf1111/tournament-panel-check/main"
DIR="$HOME/panel-check"
mkdir -p "$DIR"

echo "Panel Check install ho raha hai / Installing Panel Check..."

# Storage permission (Download folder ke liye)
if [ ! -d "$HOME/storage/downloads" ] && command -v termux-setup-storage >/dev/null 2>&1; then
  echo "Storage permission Allow karo / Please allow storage permission"
  termux-setup-storage || true
  sleep 2
fi

# Script download karo, ya paas me ho to wahi use karo
HERE="$(cd "$(dirname "$0")" 2>/dev/null && pwd)"
if [ -f "$HERE/panel_check.sh" ]; then
  cp "$HERE/panel_check.sh" "$DIR/panel_check.sh"
  cp "$HERE/panelcheck" "$DIR/panelcheck" 2>/dev/null || true
else
  curl -fsSL "$RAW/panel_check.sh" -o "$DIR/panel_check.sh"
  curl -fsSL "$RAW/panelcheck" -o "$DIR/panelcheck"
fi
chmod +x "$DIR/panel_check.sh" "$DIR/panelcheck"

# panelcheck command system me lagao
BIN="${PREFIX:-$HOME}/bin"
mkdir -p "$BIN"
cp "$DIR/panelcheck" "$BIN/panelcheck"
chmod +x "$BIN/panelcheck"

echo ""
echo "Ho gaya! / Done!"
echo "Script yaha save hai / Script saved at: $DIR/panel_check.sh"
echo ""
echo "Ab sirf ek command chalao / Now just run one command:"
echo "  panelcheck <organizer-ka-code>"
echo "Example: panelcheck 483920"
echo ""
echo "Report padhne ke liye / To read the report:"
echo "  panelcheck report"
