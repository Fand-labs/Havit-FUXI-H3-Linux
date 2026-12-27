#!/bin/bash
#
# fix-fuxi-h3.sh - Corrige controles PCM do headset Havit Fuxi-H3 (040b:0897)
#
# Trava os controles de hardware PCM em 100% para evitar que o firmware
# defeituoso do dongle silencie um canal quando os registros são escritos.
# O ajuste de volume é feito exclusivamente por software pelo PipeWire.
#
# Uso: /usr/local/bin/fix-fuxi-h3.sh
#

set -euo pipefail

# Aguarda o dispositivo ALSA estar disponível (tenta por até 10 segundos)
CARD=""
for i in $(seq 1 20); do
    CARD=$(grep -iE 'FuxiH3|Fuxi-H3' /proc/asound/cards 2>/dev/null | head -1 | awk '{print $1}')
    if [ -n "$CARD" ]; then
        break
    fi
    sleep 0.5
done

if [ -z "$CARD" ]; then
    exit 0
fi

# Trava PCM estéreo (canal 0) em 100% L/R
/usr/bin/amixer -c "$CARD" sset 'PCM',0 100%,100% > /dev/null 2>&1 || true

# Trava PCM mono/secundário (canal 1) em 100% - este é o controle que silencia um canal quando zerado
/usr/bin/amixer -c "$CARD" sset 'PCM',1 100% > /dev/null 2>&1 || true

# Persiste o estado ALSA
/usr/bin/alsactl store "$CARD" > /dev/null 2>&1 || true

exit 0