#!/usr/bin/env bash
# wrapper do i3status: junta layout do teclado, velocidade de rede,
# bateria do rato e contentores docker aos blocos do i3status
IFACE=enp4s0
GOOD="#3fdc7a"; WARN="#e5c07b"; BAD="#e5534b"; DIM="#5a6e62"

human() {  # bytes/s -> texto curto
    local b=$1
    if   (( b >= 1048576 )); then printf '%d.%dM' $((b/1048576)) $((b%1048576*10/1048576))
    elif (( b >= 1024 ));    then printf '%dK' $((b/1024))
    else printf '%dB' "$b"; fi
}
block() { printf '{"name":"%s","full_text":"%s","color":"%s"},' "$1" "$2" "$3"; }

rx_prev=$(<"/sys/class/net/$IFACE/statistics/rx_bytes")
tx_prev=$(<"/sys/class/net/$IFACE/statistics/tx_bytes")
t_prev=$(date +%s%N)
dock_txt=""; dock_n=0

i3status -c ~/.config/i3status/config | {
    read -r line; echo "$line"   # header {"version":1}
    read -r line; echo "$line"   # abre o array infinito "["
    while read -r line; do
        prefix=""
        [[ $line == ,* ]] && { prefix=","; line=${line#,}; }

        # teclado
        if setxkbmap -query | grep -q '^layout:.*pt'; then kb=$(block kbd "⌨ PT" "$WARN")
        else kb=$(block kbd "⌨ EN" "$GOOD"); fi

        # rede ↓↑
        rx=$(<"/sys/class/net/$IFACE/statistics/rx_bytes")
        tx=$(<"/sys/class/net/$IFACE/statistics/tx_bytes")
        t=$(date +%s%N); dt=$(( (t - t_prev) / 1000000 )); (( dt < 1 )) && dt=1
        down=$(( (rx - rx_prev) * 1000 / dt )); up=$(( (tx - tx_prev) * 1000 / dt ))
        rx_prev=$rx; tx_prev=$tx; t_prev=$t
        color=$DIM; (( down > 1048576 || up > 1048576 )) && color=$GOOD
        net=$(block netspeed "↓$(human $down) ↑$(human $up)" "$color")

        # docker (só de 10 em 10s, é mais pesado)
        if (( SECONDS - dock_n >= 10 )) || [[ -z $dock_txt ]]; then
            dock_n=$SECONDS
            n=$(docker ps -q 2>/dev/null | wc -l)
            dock_txt=$(block docker "docker $n" "$( (( n > 0 )) && echo $GOOD || echo $DIM )")
        fi

        # bateria do rato (logitech hidpp)
        mouse=""
        for ps in /sys/class/power_supply/hidpp_battery_*; do
            [[ -r $ps/capacity_level ]] || continue
            lvl=$(<"$ps/capacity_level"); c=$GOOD
            case $lvl in Low) c=$WARN;; Critical) c=$BAD;; esac
            [[ $(<"$ps/status") == Charging ]] && lvl="$lvl ⚡"
            mouse=$(block mouse "🖱 $lvl" "$c")
        done

        # junta: teclado + rede + resto do i3status, com rato/docker antes da hora
        body=${line#[}; body=${body%]}
        clock=${body##*,\{}; rest=${body%,\{*}
        echo "${prefix}[${kb}${net}${rest},${dock_txt}${mouse}{${clock}]"
    done
}
