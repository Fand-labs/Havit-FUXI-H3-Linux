#!/bin/bash
#
# install.sh - Instalador definitivo da correção Havit Fuxi-H3 (040b:0897)
#
# Instala globalmente (para todos os usuários):
#   - Configuração WirePlumber: soft-mixer, enable-hw-volume=false, ignore-dB
#   - Regra udev: executa fix ao conectar o dongle USB
#   - Script de correção PCM: trava hardware em 100%
#   - Serviço systemd de sistema: executa na inicialização
#
# Uso: sudo ./install.sh
#

set -euo pipefail

# ============================================================
# Configurações
# ============================================================
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"

INSTALL_FIX_SCRIPT="/usr/local/bin/fix-fuxi-h3.sh"
INSTALL_WP_CONF="/etc/wireplumber/wireplumber.conf.d/51-fuxi-h3-soft-mixer.conf"
INSTALL_UDEV_RULE="/etc/udev/rules.d/99-fuxi-h3.rules"
INSTALL_SYSTEMD_SERVICE="/etc/systemd/system/fuxi-h3-volume-fix.service"
BACKUP_DIR="${PROJECT_DIR}/backups"

VID="040b"
PID="0897"

# Cores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

log()   { echo -e "${BLUE}[INFO]${NC} $*"; }
ok()    { echo -e "${GREEN}[OK]${NC} $*"; }
warn()  { echo -e "${YELLOW}[AVISO]${NC} $*"; }
err()   { echo -e "${RED}[ERRO]${NC} $*"; }

# ============================================================
# Verificações iniciais
# ============================================================

check_root() {
    if [ "$(id -u)" -ne 0 ]; then
        err "Este instalador precisa ser executado como root (sudo)."
        echo "Execute: sudo $0"
        exit 1
    fi
}

check_distro() {
    if [ ! -f /etc/os-release ]; then
        err "Não foi possível identificar a distribuição Linux."
        exit 1
    fi
    # shellcheck disable=SC1091
    . /etc/os-release
    log "Distribuição: $NAME $VERSION_ID"
}

check_dependencies() {
    local deps=("amixer" "alsactl" "udevadm" "systemctl" "wireplumber" "pipewire")
    local missing=()

    for dep in "${deps[@]}"; do
        if ! command -v "$dep" &>/dev/null; then
            missing+=("$dep")
        fi
    done

    if [ ${#missing[@]} -gt 0 ]; then
        err "Dependências não encontradas: ${missing[*]}"
        err "Instale-as e execute o instalador novamente."
        exit 1
    fi
    ok "Todas as dependências estão presentes."
}

check_headset() {
    if ! lsusb 2>/dev/null | grep -q "${VID}:${PID}"; then
        warn "Headset Havit Fuxi-H3 (${VID}:${PID}) não detectado no momento."
        warn "O instalador continuará, mas o fix só terá efeito quando o dongle for conectado."
    else
        ok "Headset Havit Fuxi-H3 (${VID}:${PID}) detectado."
    fi
}

# ============================================================
# Backup
# ============================================================

create_backups() {
    mkdir -p "$BACKUP_DIR"
    local timestamp
    timestamp=$(date +%Y%m%d_%H%M%S)

    local files_to_backup=(
        "$INSTALL_WP_CONF"
        "$INSTALL_UDEV_RULE"
        "$INSTALL_FIX_SCRIPT"
        "$INSTALL_SYSTEMD_SERVICE"
        "/var/lib/alsa/asound.state"
    )

    for f in "${files_to_backup[@]}"; do
        if [ -f "$f" ]; then
            local bk="${BACKUP_DIR}/$(basename "$f").${timestamp}.bak"
            cp -a "$f" "$bk"
            log "Backup criado: $bk"
        fi
    done
}

# ============================================================
# Instalação
# ============================================================

install_wireplumber_config() {
    log "Instalando configuração WirePlumber..."
    mkdir -p "$(dirname "$INSTALL_WP_CONF")"
    cp -f "${PROJECT_DIR}/config/51-fuxi-h3-soft-mixer.conf" "$INSTALL_WP_CONF"
    chmod 644 "$INSTALL_WP_CONF"
    ok "WirePlumber configurado em $INSTALL_WP_CONF"
}

install_udev_rule() {
    log "Instalando regra udev..."
    cp -f "${PROJECT_DIR}/config/99-fuxi-h3.rules" "$INSTALL_UDEV_RULE"
    chmod 644 "$INSTALL_UDEV_RULE"
    udevadm control --reload-rules
    udevadm trigger
    ok "Regra udev instalada em $INSTALL_UDEV_RULE"
}

install_fix_script() {
    log "Instalando script de correção PCM..."
    cp -f "${PROJECT_DIR}/scripts/fix-fuxi-h3.sh" "$INSTALL_FIX_SCRIPT"
    chmod 755 "$INSTALL_FIX_SCRIPT"
    ok "Script instalado em $INSTALL_FIX_SCRIPT"
}

install_systemd_service() {
    log "Instalando serviço systemd..."
    cp -f "${PROJECT_DIR}/systemd/fuxi-h3-volume-fix.service" "$INSTALL_SYSTEMD_SERVICE"
    chmod 644 "$INSTALL_SYSTEMD_SERVICE"
    systemctl daemon-reload
    systemctl enable fuxi-h3-volume-fix.service
    ok "Serviço systemd habilitado: fuxi-h3-volume-fix.service"
}

# ============================================================
# Verificação pós-instalação
# ============================================================

verify_installation() {
    log "Verificando instalação..."

    local all_ok=true

    # Verifica WirePlumber config
    if [ -f "$INSTALL_WP_CONF" ] && grep -q 'api.alsa.soft-mixer.*true' "$INSTALL_WP_CONF"; then
        ok "WirePlumber: soft-mixer configurado"
    else
        err "WirePlumber: configuração não encontrada ou incompleta"
        all_ok=false
    fi

    # Verifica udev rule
    if [ -f "$INSTALL_UDEV_RULE" ] && grep -q "${VID}" "$INSTALL_UDEV_RULE"; then
        ok "udev: regra instalada"
    else
        err "udev: regra não encontrada"
        all_ok=false
    fi

    # Verifica fix script
    if [ -x "$INSTALL_FIX_SCRIPT" ]; then
        ok "Script de correção: instalado e executável"
    else
        err "Script de correção: não encontrado"
        all_ok=false
    fi

    # Verifica systemd service
    if systemctl is-enabled fuxi-h3-volume-fix.service &>/dev/null; then
        ok "systemd: serviço habilitado"
    else
        err "systemd: serviço não habilitado"
        all_ok=false
    fi

    # Verifica propriedades PipeWire (se o dispositivo estiver conectado)
    if lsusb 2>/dev/null | grep -q "${VID}:${PID}"; then
        log "Verificando propriedades PipeWire no dispositivo conectado..."
        local sink_id
        sink_id=$(wpctl status 2>/dev/null | grep -i "Fuxi-H3  Estéreo" | head -1 | grep -oE '[0-9]+' | head -1 || true)
        if [ -n "${sink_id:-}" ]; then
            local props
            props=$(wpctl inspect "$sink_id" 2>/dev/null | grep -E "soft-mixer|enable-hw-volume|ignore-dB" || true)
            if echo "$props" | grep -q 'soft-mixer = "true"'; then
                ok "PipeWire: soft-mixer ativo"
            else
                warn "PipeWire: soft-mixer não confirmado (reinicie o áudio)"
            fi
            if echo "$props" | grep -q 'enable-hw-volume = "false"'; then
                ok "PipeWire: enable-hw-volume desativado"
            else
                warn "PipeWire: enable-hw-volume não confirmado (reinicie o áudio)"
            fi
        fi

        # Verifica PCM
        local card
        card=$(grep -iE 'FuxiH3|Fuxi-H3' /proc/asound/cards 2>/dev/null | head -1 | awk '{print $1}' || true)
        if [ -n "${card:-}" ]; then
            local pcm0 pcm1
            pcm0=$(/usr/bin/amixer -c "$card" cget numid=9 2>/dev/null | grep -oP ': values=\K[^ ]+' || echo "?")
            pcm1=$(/usr/bin/amixer -c "$card" cget numid=10 2>/dev/null | grep -oP ': values=\K[^ ]+' || echo "?")
            log "PCM numid=9: $pcm0 | numid=10: $pcm1"
        fi
    fi

    if $all_ok; then
        ok "Instalação concluída com sucesso."
    else
        err "Instalação concluída com avisos. Verifique os erros acima."
    fi
}

# ============================================================
# Execução principal
# ============================================================

main() {
    echo ""
    echo "================================================"
    echo "  Instalador Havit Fuxi-H3 (040b:0897)"
    echo "================================================"
    echo ""

    check_root
    check_distro
    check_dependencies
    check_headset

    echo ""
    log "Criando backups..."
    create_backups

    echo ""
    log "Instalando componentes..."
    install_wireplumber_config
    install_udev_rule
    install_fix_script
    install_systemd_service

    echo ""
    log "Aplicando correção imediata (se o dongle estiver conectado)..."
    "$INSTALL_FIX_SCRIPT" || true

    echo ""
    verify_installation

    echo ""
    echo "================================================"
    ok "Instalação finalizada."
    echo "Recomendado: reiniciar o computador para validar persistência."
    echo "================================================"
    echo ""
}

main "$@"