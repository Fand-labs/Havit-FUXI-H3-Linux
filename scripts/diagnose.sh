#!/bin/bash
#
# diagnose.sh - Diagnóstico do Havit Fuxi-H3 (040b:0897)
#
# Coleta informações técnicas sem alterar nenhuma configuração.
#
# Uso: sudo ./diagnose.sh
#

set -uo pipefail

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

log()   { echo -e "${BLUE}[INFO]${NC} $*"; }
ok()    { echo -e "${GREEN}[OK]${NC} $*"; }
warn()  { echo -e "${YELLOW}[AVISO]${NC} $*"; }
err()   { echo -e "${RED}[ERRO]${NC} $*"; }

VID="040b"
PID="0897"

echo ""
echo "================================================"
echo "  Diagnóstico Havit Fuxi-H3 (040b:0897)"
echo "================================================"
echo ""

# ============================================================
# 1. Distribuição e kernel
# ============================================================
echo "--- 1. Sistema ---"
if [ -f /etc/os-release ]; then
    # shellcheck disable=SC1091
    . /etc/os-release
    log "Distribuição: $NAME $VERSION_ID ($ID)"
fi
log "Kernel: $(uname -r)"
log "Arquitetura: $(uname -m)"
echo ""

# ============================================================
# 2. Servidores de áudio
# ============================================================
echo "--- 2. Servidores de áudio ---"
if command -v pipewire &>/dev/null; then
    log "PipeWire: $(pipewire --version 2>/dev/null || echo 'versão não disponível')"
else
    warn "PipeWire não encontrado"
fi

if command -v wireplumber &>/dev/null; then
    log "WirePlumber: $(wireplumber --version 2>/dev/null | head -1)"
else
    warn "WirePlumber não encontrado"
fi

if command -v amixer &>/dev/null; then
    log "ALSA utils: presente (amixer)"
else
    warn "ALSA utils não encontrado"
fi

for svc in pipewire wireplumber pipewire-pulse; do
    if systemctl --user is-active "$svc" &>/dev/null; then
        ok "Serviço usuário $svc: ativo"
    elif systemctl is-active "$svc" &>/dev/null; then
        ok "Serviço sistema $svc: ativo"
    else
        warn "Serviço $svc: não está em execução"
    fi
done
echo ""

# ============================================================
# 3. Identificação USB
# ============================================================
echo "--- 3. Dispositivo USB ---"
if command -v lsusb &>/dev/null; then
    if lsusb 2>/dev/null | grep -q "${VID}:${PID}"; then
        ok "Havit Fuxi-H3 detectado: $(lsusb | grep "${VID}:${PID}")"
    else
        warn "Havit Fuxi-H3 (${VID}:${PID}) NÃO detectado no USB"
    fi
else
    warn "lsusb não disponível"
fi
echo ""

# ============================================================
# 4. Dispositivos ALSA
# ============================================================
echo "--- 4. Dispositivos ALSA ---"
if [ -f /proc/asound/cards ]; then
    log "Placas de som:"
    cat /proc/asound/cards
else
    warn "/proc/asound/cards não disponível"
fi

CARD=$(grep -iE 'FuxiH3|Fuxi-H3' /proc/asound/cards 2>/dev/null | head -1 | awk '{print $1}' || true)
if [ -n "${CARD:-}" ]; then
    ok "Fuxi-H3 é a placa ALSA card ${CARD}"
else
    warn "Placa ALSA Fuxi-H3 não encontrada"
fi
echo ""

# ============================================================
# 5. Controles PCM
# ============================================================
echo "--- 5. Controles PCM (ALSA) ---"
if [ -n "${CARD:-}" ]; then
    /usr/bin/amixer -c "$CARD" contents 2>/dev/null || warn "Não foi possível ler controles ALSA"
else
    warn "Placa ALSA não identificada, pulando leitura de PCM"
fi
echo ""

# ============================================================
# 6. PipeWire nodes
# ============================================================
echo "--- 6. Nós PipeWire ---"
if command -v wpctl &>/dev/null; then
    wpctl status 2>/dev/null | grep -i -A2 "Fuxi" || warn "Não foi possível listar nós PipeWire"
else
    warn "wpctl não disponível"
fi
echo ""

# ============================================================
# 7. Propriedades do nó de saída
# ============================================================
echo "--- 7. Propriedades PipeWire (saída Fuxi-H3) ---"
if command -v wpctl &>/dev/null; then
    SINK_ID=$(wpctl status 2>/dev/null | grep -i "Fuxi-H3  Estéreo" | head -1 | grep -oE '[0-9]+' | head -1 || true)
    if [ -n "${SINK_ID:-}" ]; then
        log "Nó de saída ID: $SINK_ID"
        wpctl inspect "$SINK_ID" 2>/dev/null | grep -iE "alsa|soft-mixer|hw-volume|ignore-dB|headroom" || warn "Não foi ler propriedades"
    else
        warn "Nó de saída Fuxi-H3 não encontrado"
    fi
else
    warn "wpctl não disponível"
fi
echo ""

# ============================================================
# 8. Configurações instaladas
# ============================================================
echo "--- 8. Configurações do projeto ---"
for f in \
    /etc/wireplumber/wireplumber.conf.d/51-fuxi-h3-soft-mixer.conf \
    /etc/udev/rules.d/99-fuxi-h3.rules \
    /usr/local/bin/fix-fuxi-h3.sh \
    /etc/systemd/system/fuxi-h3-volume-fix.service; do
    if [ -f "$f" ]; then
        ok "Instalado: $f"
    else
        log "Não instalado: $f"
    fi
done
echo ""

# ============================================================
# 9. Serviço systemd
# ============================================================
echo "--- 9. Serviço systemd ---"
if systemctl is-enabled fuxi-h3-volume-fix.service &>/dev/null; then
    ok "Serviço fuxi-h3-volume-fix.service: habilitado"
else
    warn "Serviço fuxi-h3-volume-fix.service: não habilitado ou não encontrado"
fi
if systemctl is-active fuxi-h3-volume-fix.service &>/dev/null; then
    ok "Serviço fuxi-h3-volume-fix.service: ativo"
else
    warn "Serviço fuxi-h3-volume-fix.service: inativo"
fi
echo ""

# ============================================================
# 10. Logs recentes
# ============================================================
echo "--- 10. Logs do serviço (últimas 20 linhas) ---"
journalctl -u fuxi-h3-volume-fix.service --no-pager -n 20 2>/dev/null || warn "Não foi possível ler logs do serviço"
echo ""

echo "================================================"
echo "  Diagnóstico concluído"
echo "================================================"
echo ""