#!/bin/bash
#
# verify.sh - Verificação objetiva da correção Havit Fuxi-H3 (040b:0897)
#
# Verifica se todos os requisitos da correção estão ativos.
# Não altera nenhuma configuração.
#
# Uso: sudo ./verify.sh
#

set -uo pipefail

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

PASS=0
FAIL=0
WARN=0

VID="040b"
PID="0897"

pass()  { echo -e "${GREEN}[PASS]${NC} $*"; PASS=$((PASS + 1)); }
fail()  { echo -e "${RED}[FAIL]${NC} $*"; FAIL=$((FAIL + 1)); }
warn()  { echo -e "${YELLOW}[WARN]${NC} $*"; WARN=$((WARN + 1)); }
info()  { echo -e "${BLUE}[INFO]${NC} $*"; }

echo ""
echo "================================================"
echo "  Verificação Havit Fuxi-H3 (040b:0897)"
echo "================================================"
echo ""

# ============================================================
# 1. Dispositivo detectado
# ============================================================
echo "--- Detecção do dispositivo ---"
if lsusb 2>/dev/null | grep -q "${VID}:${PID}"; then
    pass "Dispositivo USB detectado: ${VID}:${PID}"
else
    fail "Dispositivo USB NÃO detectado: ${VID}:${PID}"
fi
echo ""

# ============================================================
# 2. Placa ALSA
# ============================================================
echo "--- Placa ALSA ---"
CARD=$(grep -iE 'FuxiH3|Fuxi-H3' /proc/asound/cards 2>/dev/null | head -1 | awk '{print $1}' || true)
if [ -n "${CARD:-}" ]; then
    pass "Placa ALSA encontrada: card ${CARD}"
else
    fail "Placa ALSA Fuxi-H3 não encontrada"
fi
echo ""

# ============================================================
# 3. Configuração WirePlumber
# ============================================================
echo "--- Configuração WirePlumber ---"
WP_CONF="/etc/wireplumber/wireplumber.conf.d/51-fuxi-h3-soft-mixer.conf"
if [ -f "$WP_CONF" ]; then
    pass "Arquivo WirePlumber existe: $WP_CONF"
    if grep -q 'api.alsa.soft-mixer.*true' "$WP_CONF"; then
        pass "soft-mixer = true configurado"
    else
        fail "soft-mixer = true não configurado"
    fi
    if grep -q 'api.alsa.enable-hw-volume.*false' "$WP_CONF"; then
        pass "enable-hw-volume = false configurado"
    else
        fail "enable-hw-volume = false não configurado"
    fi
    if grep -q 'api.alsa.ignore-dB.*true' "$WP_CONF"; then
        pass "ignore-dB = true configurado"
    else
        fail "ignore-dB = true não configurado"
    fi
    if grep -q 'api.alsa.headroom.*0' "$WP_CONF"; then
        pass "headroom = 0 configurado"
    else
        fail "headroom = 0 não configurado"
    fi
else
    fail "Arquivo WirePlumber não encontrado: $WP_CONF"
fi
echo ""

# ============================================================
# 4. Propriedades PipeWire ativas (se dispositivo conectado)
# ============================================================
echo "--- Propriedades PipeWire (dispositivo conectado) ---"
if command -v wpctl &>/dev/null; then
    SINK_ID=$(wpctl status 2>/dev/null | grep -i "Fuxi-H3  Estéreo" | head -1 | grep -oE '[0-9]+' | head -1 || true)
    if [ -n "${SINK_ID:-}" ]; then
        info "Nó de saída: $SINK_ID"
        PROPS=$(wpctl inspect "$SINK_ID" 2>/dev/null || true)
        if echo "$PROPS" | grep -q 'api.alsa.soft-mixer = "true"'; then
            pass "PipeWire: soft-mixer ativo"
        else
            fail "PipeWire: soft-mixer não ativo"
        fi
        if echo "$PROPS" | grep -q 'api.alsa.enable-hw-volume = "false"'; then
            pass "PipeWire: enable-hw-volume desativado"
        else
            fail "PipeWire: enable-hw-volume não desativado"
        fi
        if echo "$PROPS" | grep -q 'api.alsa.ignore-dB = "true"'; then
            pass "PipeWire: ignore-dB ativo"
        else
            fail "PipeWire: ignore-dB não ativo"
        fi
    else
        warn "Nó de saída PipeWire não encontrado (dispositivo desconectado?)"
    fi
else
    warn "wpctl não disponível"
fi
echo ""

# ============================================================
# 5. Controles PCM em 100%
# ============================================================
echo "--- Controles PCM de hardware ---"
if [ -n "${CARD:-}" ]; then
    PCM0=$(/usr/bin/amixer -c "$CARD" cget numid=9 2>/dev/null | grep -oP ': values=\K[^ ]+' || echo "?")
    PCM1=$(/usr/bin/amixer -c "$CARD" cget numid=10 2>/dev/null | grep -oP ': values=\K[^ ]+' || echo "?")
    info "numid=9 (PCM estéreo): $PCM0"
    info "numid=10 (PCM mono/secundário): $PCM1"
    if [ "$PCM0" = "100,100" ] || [ "$PCM0" = "100" ]; then
        pass "numid=9 em 100%"
    else
        fail "numid=9 não está em 100% (valor: $PCM0)"
    fi
    if [ "$PCM1" = "100" ]; then
        pass "numid=10 em 100%"
    else
        fail "numid=10 não está em 100% (valor: $PCM1)"
    fi
else
    warn "Placa ALSA não identificada, pulando verificação PCM"
fi
echo ""

# ============================================================
# 6. Regra udev
# ============================================================
echo "--- Regra udev ---"
UDEV_RULE="/etc/udev/rules.d/99-fuxi-h3.rules"
if [ -f "$UDEV_RULE" ]; then
    pass "Regra udev existe: $UDEV_RULE"
    if grep -q "${VID}" "$UDEV_RULE" && grep -q "${PID}" "$UDEV_RULE"; then
        pass "Regra udev contém VID/PID corretos"
    else
        fail "Regra udev não contém VID/PID corretos"
    fi
else
    fail "Regra udev não encontrada: $UDEV_RULE"
fi
echo ""

# ============================================================
# 7. Script de correção
# ============================================================
echo "--- Script de correção ---"
FIX_SCRIPT="/usr/local/bin/fix-fuxi-h3.sh"
if [ -x "$FIX_SCRIPT" ]; then
    pass "Script de correção executável: $FIX_SCRIPT"
else
    fail "Script de correção não encontrado ou não executável: $FIX_SCRIPT"
fi
echo ""

# ============================================================
# 8. Serviço systemd
# ============================================================
echo "--- Serviço systemd ---"
if systemctl is-enabled fuxi-h3-volume-fix.service &>/dev/null; then
    pass "Serviço systemd habilitado: fuxi-h3-volume-fix.service"
else
    fail "Serviço systemd não habilitado"
fi
echo ""

# ============================================================
# Resumo
# ============================================================
echo "================================================"
echo "  Resumo: $PASS passou, $FAIL falhou, $WARN aviso(s)"
echo "================================================"
echo ""

if [ "$FAIL" -gt 0 ]; then
    echo "VERIFICAÇÃO NÃO APROVADA: existem falhas corrigíveis."
    exit 1
else
    echo "VERIFICAÇÃO APROVADA: todos os requisitos estão ativos."
    exit 0
fi