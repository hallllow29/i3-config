# dotfiles — i3 Tokyo Night (Parrot)

i3 + polybar + picom + rofi + dunst + kitty.

## Instalar
```bash
sudo apt install i3 polybar picom rofi dunst kitty feh i3lock xss-lock \
  network-manager-gnome brightnessctl flameshot caja pulseaudio-utils papirus-icon-theme
# + JetBrainsMono Nerd Font: https://www.nerdfonts.com/font-downloads
git clone https://github.com/hallllow29/dotfiles.git && ./dotfiles/install.sh
```

## Notas por máquina
- `.config/i3/scripts/monitors.sh` — nomes dos ecrãs (HDMI-1/HDMI-2) são do PC; ver `xrandr`.
- `.config/polybar/config.ini` — interface de rede `enp4s0` é do PC; ver `ip link`.
