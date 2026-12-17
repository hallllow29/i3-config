# i3 dotfiles — hacker / pentest setup (Parrot, Kali, Debian)

i3 + polybar (minimal dark, ember accent) + picom + rofi + dunst + kitty + tmux,
plus a ready-to-go pentest setup: Burp Suite, Caido, a proxied Firefox profile,
target tracking in the bar, `~/tools` for file transfers and an Obsidian vault.

## Install

```bash
git clone https://github.com/hallllow29/i3-config.git
cd i3-config
nano dotfiles.conf        # optional: keyboard, notes folder, monitors
./install.sh              # everything (asks for sudo once)
```

Then log out and choose the **i3** session on the login screen.

Run single steps with `./install.sh <step> [step...]`, and see them all with `./install.sh --help`:

| step       | what it does                                                                                   | sudo |
|------------|------------------------------------------------------------------------------------------------|------|
| `packages` | i3, polybar, picom, rofi, dunst, kitty and friends (`packages/base.txt`)                        | yes  |
| `fonts`    | JetBrainsMono Nerd Font in `~/.local/share/fonts`                                               | no   |
| `dotfiles` | configs to `~/.config` (old ones are backed up as `*.bak.<date>`), commands to `~/.local/bin`, shell aliases | no   |
| `pentest`  | pentest packages (`packages/pentest.txt`), `~/pentest`, Firefox `pentest` profile               | yes  |
| `tools`    | `~/tools`: linpeas, winPEAS, pspy, ligolo-ng, chisel (Linux + Windows) + Go tools katana and gau | no   |
| `obsidian` | Obsidian, with the vault at `NOTES_DIR` (default: `Notes/` next to this repo)                   | yes  |
| `login`    | login screen (LightDM) background: `assets/login.jpg`                                          | yes  |
| `boot`     | boot splash (Plymouth theme `dotfiles`) and GRUB background: `assets/login.jpg`                | yes  |

Packages that don't exist in your apt repos are skipped with a warning, so it runs on
plain Debian too (you just get fewer pentest tools there).

To use your own picture for the login and boot screens, replace `assets/login.jpg` and
run `./install.sh login boot`.

## Keys

| keys                        | action                                         |
|-----------------------------|------------------------------------------------|
| `Super+Enter`               | terminal (kitty)                               |
| `Super+d` / `Super+Tab`     | app launcher / window switcher (rofi)          |
| `Super+b`                   | Burp Suite                                     |
| `Super+c`                   | Caido                                          |
| `Super+Shift+b`             | Firefox **pentest** profile (proxied)          |
| `Super+Shift+n`             | Obsidian                                       |
| `Super+n`                   | file manager                                   |
| `Super+l`                   | power menu                                     |
| `Super+Shift+x`             | lock (wallpaper: `.config/i3/lockscreen.jpg`)  |
| `Alt+Shift`                 | switch keyboard layout (e.g. pt ⇄ us)          |
| `Print` / `Super+Shift+s`   | screenshot (flameshot)                         |
| `Super+Shift+r`             | restart i3 (reloads the bar too)               |

**tmux** (`~/.config/tmux/tmux.conf`, prefix `Ctrl+b`):

| keys                        | action                                          |
|-----------------------------|-------------------------------------------------|
| `Shift+←` / `Shift+→`       | previous / next window (0, 1, 2… in the status bar) |
| `Alt+arrows`                | move between split panes                        |
| `Ctrl+b "` / `Ctrl+b %`     | split horizontally / vertically (keeps the current folder) |
| `Ctrl+b r`                  | reload the tmux config                          |

## Pentest workflow

```bash
newbox Planning 10.10.11.68   # ~/pentest/Planning/{scans,loot,exploits,www}
                              # + Notes/HTB-CTFs/Planning.md, + sets the target
target                        # print the target (it is also shown in polybar)
nmap -sCV -oA scans/full $T   # $T = current target in new shells
www                           # serve ~/tools on :8000 for the target to download
listen 4444                   # rlwrap nc listener
pentest-ca                    # with Burp or Caido running: trust its CA in the pentest Firefox
```

- The **pentest** Firefox profile always goes through `127.0.0.1:8080`, where both Burp and Caido
  listen by default (run only one of them at a time, or change a port). Use your normal profile
  for everything else.
- In the bar, click the target to copy it and right-click to clear it. Click the VPN IP (`tun0`) to copy it.

## Polybar

Modules are picked from the hardware it finds: Wi-Fi and/or Ethernet, battery, screen
brightness, docker containers. Two extra modules, `filesystem` and `uptime`, are defined but off;
add them to the list in `.config/polybar/launch.sh`.

## Per-machine settings

`dotfiles.conf` is saved to `~/.config/dotfiles/local.env` when you run the installer:

- `KB_LAYOUT` / `KB_VARIANT`: empty = the system layout + `us` as the second one
- `NOTES_DIR` / `NOTES_REPO`: Obsidian vault folder, and an optional git repo to clone into it
- `MONITOR_LEFT` / `MONITOR_RIGHT`: dual-monitor layout. `monitors.sh` does nothing unless both are connected.

## Undo

- Configs: the `~/.config/<name>.bak.<date>` folders
- Login screen: `/etc/lightdm/*.conf.dotfiles.bak`
- Boot splash: `sudo plymouth-set-default-theme -R parrot6` (or another name from `plymouth-set-default-theme -l`)
- GRUB: `sudo rm /etc/default/grub.d/99-dotfiles.cfg && sudo update-grub`
