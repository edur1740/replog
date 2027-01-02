#!/bin/bash
# Turns a Raspberry Pi (Raspberry Pi OS with desktop, labwc) into the RepLog screen.
# Run on the Pi:  curl -fsSL https://edur1740.github.io/replog/screen-setup.sh | bash
# Undo:           mv ~/.config/labwc/autostart.before-replog ~/.config/labwc/autostart  (or delete autostart), then reboot
set -euo pipefail
URL="https://edur1740.github.io/replog/screen.html"
[ "$(id -u)" -ne 0 ] || { echo "Run this without sudo."; exit 1; }
command -v raspi-config >/dev/null || { echo "This only works on Raspberry Pi OS."; exit 1; }
command -v labwc >/dev/null || { echo "This needs Raspberry Pi OS with the desktop (a 2024 or newer version)."; exit 1; }

echo "1/4 Installing the browser"
sudo apt-get update -qq && sudo apt-get install -y -qq chromium wtype

echo "2/4 Logging in by itself and never going dark"
sudo raspi-config nonint do_boot_behaviour B4
sudo raspi-config nonint do_blanking 1

echo "3/4 No translate or password pop-ups"
sudo mkdir -p /etc/chromium/policies/managed
echo '{"TranslateEnabled":false,"PasswordManagerEnabled":false}' | sudo tee /etc/chromium/policies/managed/replog.json >/dev/null

echo "4/4 Opening RepLog when it turns on"
D="$HOME/.config/labwc"; mkdir -p "$D"
if [ -f "$D/autostart" ] && ! grep -q replog "$D/autostart"; then cp "$D/autostart" "$D/autostart.before-replog"; fi
cat > "$D/autostart" <<A
chromium "$URL" --kiosk --noerrdialogs --no-first-run --password-store=basic --autoplay-policy=no-user-gesture-required &
sleep 15 && wtype -M logo -k F12 -m logo &
A
[ -f "$D/rc.xml" ] || cat > "$D/rc.xml" <<'X'
<?xml version="1.0"?>
<labwc_config><keyboard><keybind key="W-F12">
<action name="WarpCursor" to="output" x="-1" y="-1"/><action name="HideCursor"/>
</keybind></keyboard></labwc_config>
X
echo "Done. Restart with:  sudo reboot"
