# Sourced from ~/.bashrc / ~/.zshrc by install.sh
export PATH="$HOME/.local/bin:$HOME/go/bin:$PATH"
[ -f ~/.config/dotfiles/local.env ] && . ~/.config/dotfiles/local.env

# current target (set with `target <ip>`), e.g.  nmap -sCV $T
T=$(cat "${XDG_CACHE_HOME:-$HOME/.cache}/pentest-target" 2>/dev/null); export T
alias t='T=$(target); echo $T'

alias tun0="ip -4 -o addr show tun0 2>/dev/null | awk '{print \$4}' | cut -d/ -f1"
alias ports='ss -tulpn'
www()    { ls ~/tools; python3 -m http.server "${1:-8000}" --directory ~/tools; }   # serve ~/tools to targets
serve()  { python3 -m http.server "${1:-8000}"; }
listen() { rlwrap -cAr nc -lvnp "${1:-4444}"; }
