#!/bin/bash
#
# uninstall.sh - Desinstalador da correção Havit Fuxi-H3 (040b:0897)
#
# Remove somente os arquivos instalados pelo projeto, restaura backups
# quando disponíveis e recarrega udev/systemd.
#
# Uso: sudo ./uninstall.sh
#

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"
BACKUP_DIR="${PROJECT_DIR}/backups"

INSTALL_FIX_SCRIPT="/usr/local/bin/fix-fuxi-h3.sh"
INSTALL_WP_CONF="/etc/wireplumber/wireplumber.conf.d/51-fuxi-h3-soft-mixer.conf"
INSTALL_UDEV_RULE="/etc/udev/rules.d/99-fuxi-h3.rules"
INSTALL_SYSTEMD_SERVICE="/etc/systemd/system/fuxi-h3-volume-fix.service"

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

log()   { echo -e "${BLUE}[INFO]${NC} $*"; }
ok()    { echo -e "${GREEN}[OK]${NC} $*"; }
warn()  { echo -e "${YELLOW}[AVISO]${NC} $*"; }
err()   { echo -e "${RED}[ERRO]${NC} $*"; }

check_root() {
    if [ "$(id -u)" -ne 0 ]; then
        err "Este desinstalador precisa ser executado como root (sudo)."
        echo "Execute: sudo $0"
        exit 1
    fi
}

find_latest_backup() {
    local basename="$1"
    local latest=""
    if [ -d "$BACKUP_DIR" ]; then
        latest=$(ls -t "${BACKUP_DIR}/${basename}."*.bak 2>/dev/null | head -1 || true)
    fi
    echo "$latest"
}

remove_file() {
    local f="$1"
    if [ -f "$f" ]; then
        rm -f "$f"
        ok "Removido: $f"
    else
        log "Não encontrado (ignorando): $f"
    fi
}

restore_backup() {
    local dest="$1"
    local bkname
    bkname=$(basename "$dest")
    local latest
    latest=$(find_latest_backup "$bkname")
    if [ -n "$latest" ] && [ -f "$latest" ]; then
        cp -a "$latest" "$dest"
        ok "Restaurado backup: $dest (de $latest)"
    else
        log "Nenhum backup disponível para: $dest"
    fi
}

main() {
    echo ""
    echo "================================================"
    echo "  Desinstalador Havit Fuxi-H3 (040b:0897)"
    echo "================================================"
    echo ""

    check_root

    # Parar e desabilitar serviço systemd
    log "Parando serviço systemd..."
    systemctl disable fuxi-h3-volume-fix.service 2>/dev/null || true
    systemctl stop fuxi-h3-volume-fix.service 2>/dev/null || true

    # Remover arquivos instalados
    remove_file "$INSTALL_SYSTEMD_SERVICE"
    remove_file "$INSTALL_UDEV_RULE"
    remove_file "$INSTALL_WP_CONF"
    remove_file "$INSTALL_FIX_SCRIPT"

    # Recarregar udev e systemd
    udevadm control --reload-rules 2>/dev/null || true
    udevadm trigger 2>/dev/null || true
    systemctl daemon-reload 2>/dev/null || true

    # Reiniciar serviços de áudio para aplicar mudanças
    log "Reiniciando serviços de áudio..."
    systemctl restart wireplumber pipewire pipewire-pulse 2>/dev/null || true

    echo ""
    ok "Desinstalação concluída."
    echo "O sistema voltou ao comportamento original do PipeWire/WirePlumber."
    echo ""
}

main "$@"