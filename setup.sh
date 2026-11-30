#!/bin/bash
# Cai ung dung Quay so tu chay khi bat Raspberry Pi.
# Chay mot lan:  bash setup.sh   (trong thu muc quay-so-feed)
set -e
DIR="$(cd "$(dirname "$0")" && pwd)"
USER_NAME="$(id -un)"
cd "$DIR"

# 1. Ung dung phai co file index.html
if [ ! -f index.html ]; then
  if [ -f quay-so.html ]; then cp quay-so.html index.html
  else echo "LOI: khong thay index.html trong $DIR. Hay tai file len GitHub roi git pull."; exit 1; fi
fi

# 2. Dich vu may chu web chay ngay khi bat nguon
sudo tee /etc/systemd/system/quayso.service >/dev/null <<EOF
[Unit]
Description=Quay so
After=network-online.target
Wants=network-online.target

[Service]
User=$USER_NAME
WorkingDirectory=$DIR
ExecStartPre=-/usr/bin/git pull
ExecStart=/usr/bin/python3 -m http.server 8080
Restart=always

[Install]
WantedBy=multi-user.target
EOF
sudo systemctl daemon-reload
sudo systemctl enable --now quayso

# 3. Tu mo toan man hinh khi vao desktop
BROWSER="$(command -v chromium-browser || command -v chromium || true)"
if [ -z "$BROWSER" ]; then echo "Canh bao: chua co Chromium, bo qua buoc tu mo toan man hinh."; else
  mkdir -p "$HOME/.config/autostart"
  cat > "$HOME/.config/autostart/quayso.desktop" <<EOF
[Desktop Entry]
Type=Application
Name=Quay so
Exec=sh -c "sleep 8; $BROWSER --kiosk --noerrdialogs --disable-infobars http://localhost:8080"
EOF
fi

# 4. Tu vao desktop, khong tat man hinh (neu lenh co san)
sudo raspi-config nonint do_boot_behaviour B4 2>/dev/null || echo "Bo qua: tu dong dang nhap desktop, hay bat bang raspi-config."
sudo raspi-config nonint do_blanking 1 2>/dev/null || true

echo
echo "XONG. Dia chi tren Pi: http://localhost:8080"
echo "Tu dien thoai cung WiFi:  http://$(hostname -I | awk '{print $1}'):8080"
echo "Khoi dong lai de thu:  sudo reboot"
