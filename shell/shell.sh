# Sourced from ~/.bashrc / ~/.zshrc by install.sh
export PATH="$HOME/.local/bin:$HOME/go/bin:$PATH"
[ -f ~/.config/dotfiles/local.env ] && . ~/.config/dotfiles/local.env

# ------------------------------------------------------------------ pentest
# current target (set with `target <ip>`), e.g.  nmap -sCV $T
T=$(cat "${XDG_CACHE_HOME:-$HOME/.cache}/pentest-target" 2>/dev/null); export T
alias t='T=$(target); echo $T'

alias tun0="ip -4 -o addr show tun0 2>/dev/null | awk '{print \$4}' | cut -d/ -f1"
alias ports='ss -tulpn'
www()    { ls ~/tools; python3 -m http.server "${1:-8000}" --directory ~/tools; }   # serve ~/tools to targets
serve()  { python3 -m http.server "${1:-8000}"; }
listen() { rlwrap -cAr nc -lvnp "${1:-4444}"; }

# ------------------------------------------------------------------ nicer tools
if command -v eza >/dev/null; then
  alias ls='eza --group-directories-first --icons=auto'
  alias ll='eza -l --group-directories-first --icons=auto --git --time-style=relative'
  alias la='eza -la --group-directories-first --icons=auto --git --time-style=relative'
  alias tree='eza --tree --icons=auto'
else
  alias ll='ls -lh --group-directories-first'
  alias la='ls -lAh --group-directories-first'
fi
command -v batcat >/dev/null && ! command -v bat >/dev/null && alias bat='batcat'
command -v bat >/dev/null || command -v batcat >/dev/null && export BAT_THEME=ansi
alias ..='cd ..'
alias ...='cd ../..'
alias grep='grep --color=auto'
alias ip='ip -color=auto'

# ------------------------------------------------------------------ bash only
[ -n "$BASH_VERSION" ] || return 0

HISTSIZE=100000
HISTFILESIZE=200000
HISTCONTROL=ignoreboth:erasedups
shopt -s histappend checkwinsize autocd cdspell 2>/dev/null
bind 'set completion-ignore-case on' 2>/dev/null
bind 'set show-all-if-ambiguous on' 2>/dev/null
bind 'set colored-stats on' 2>/dev/null

# fzf: Ctrl+R history search, Ctrl+T file picker, Alt+C cd
if command -v fzf >/dev/null; then
  export FZF_DEFAULT_OPTS="--height 40% --layout=reverse --border=rounded --info=inline
    --color=bg+:#151a21,fg:#c5ccd6,fg+:#e6eaf0,hl:#e0823d,hl+:#e0823d,prompt:#e0823d,pointer:#e0823d,marker:#8fb58a,border:#2a313b,info:#5b6573,spinner:#8aa4c8,header:#8aa4c8"
  eval "$(fzf --bash 2>/dev/null)" || {
    [ -f /usr/share/doc/fzf/examples/key-bindings.bash ] && . /usr/share/doc/fzf/examples/key-bindings.bash
  }
fi

# ------------------------------------------------------------------ prompt
#   hallllow ~/pentest/box   main*    10.10.14.7   10.10.11.5
#   ❯
# your username first (@host added over SSH, red as root); the ❯ turns red (with the code) after an error.
__prompt() {
  local code=$? c0='\[\e[0m\]' dim='\[\e[38;2;91;101;115m\]' fg='\[\e[38;2;197;204;214m\]'
  local acc='\[\e[38;2;224;130;61m\]' blue='\[\e[38;2;138;164;200m\]' red='\[\e[38;2;208;96;94m\]'
  local bold='\[\e[1m\]' line='' b tgt vpn

  history -a
  if [ "$EUID" -eq 0 ]; then line+="${red}${bold}\u${c0}${dim}@\h${c0} "      # root: red
  elif [ -n "$SSH_CONNECTION" ]; then line+="${acc}${bold}\u${c0}${dim}@\h${c0} "  # ssh: show host
  else line+="${acc}${bold}\u${c0} "; fi

  line+="${bold}${blue}\w${c0}"

  if b=$(git symbolic-ref --short HEAD 2>/dev/null || git rev-parse --short HEAD 2>/dev/null); then
    [ -n "$(git status --porcelain --ignore-submodules 2>/dev/null | head -1)" ] && b+='*'
    line+="  ${dim} ${b}${c0}"
  fi

  vpn=$(ip -4 -o addr show tun0 2>/dev/null | awk '{print $4}' | cut -d/ -f1)
  [ -n "$vpn" ] && line+="  ${blue}󰖂 ${vpn}${c0}"
  tgt=$(cat "${XDG_CACHE_HOME:-$HOME/.cache}/pentest-target" 2>/dev/null)
  [ -n "$tgt" ] && line+="  ${acc} ${tgt}${c0}"
  [ -n "$VIRTUAL_ENV" ] && line+="  ${dim} $(basename "$VIRTUAL_ENV")${c0}"

  if [ $code -eq 0 ]; then
    PS1="\n${line}\n${acc}❯${c0} "
  else
    PS1="\n${line}\n${red}${code} ❯${c0} "
  fi
}
PROMPT_COMMAND=__prompt
