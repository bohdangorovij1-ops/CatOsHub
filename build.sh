#!/bin/bash
# ╔══════════════════════════════════════════════════════╗
# ║   CatOSHub 2.0 "Purr" — ISO Builder                ║
# ║   Підтримує: Debian, Ubuntu, Arch (з AUR), Fedora  ║
# ║   Потребує:  live-build, debootstrap, xorriso       ║
# ╚══════════════════════════════════════════════════════╝

set -euo pipefail

# ── Кольори ───────────────────────────────────────────
RED='\033[0;31m'
GREEN='\033[0;32m'
CYAN='\033[0;36m'
YELLOW='\033[1;33m'
PINK='\033[1;35m'
WHITE='\033[1;37m'
GRAY='\033[0;37m'
RESET='\033[0m'

# ── Налаштування ──────────────────────────────────────
VERSION="2.0"
CODENAME="purr"
ISO_NAME="CatOSHub-${VERSION}-live-amd64.iso"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BUILD_DIR="${SCRIPT_DIR}/build"
OUTPUT_DIR="${SCRIPT_DIR}/output"
LOG_FILE="${OUTPUT_DIR}/build-$(date +%Y%m%d_%H%M%S).log"

# ── Функції ───────────────────────────────────────────
info()    { echo -e "${CYAN}[INFO]${RESET}    $*"; }
success() { echo -e "${GREEN}[✓ OK]${RESET}   $*"; }
warn()    { echo -e "${YELLOW}[WARN]${RESET}   $*"; }
error()   { echo -e "${RED}[✗ ERR]${RESET}  $*"; exit 1; }
step()    { echo -e "\n${PINK}══ $* ${RESET}"; }

banner() {
    echo -e "${PINK}"
    cat << 'EOF'
  /\_/\   ╔═══════════════════════════════════════╗
 ( ^.^ )  ║   CatOSHub 2.0 "Purr" — ISO Builder  ║
  > ~ <   ╚═══════════════════════════════════════╝
EOF
    echo -e "${GRAY}  Версія: ${WHITE}${VERSION}${GRAY} | Кодова назва: ${WHITE}${CODENAME}${RESET}"
    echo ""
}

# ── Перевірка root ────────────────────────────────────
check_root() {
    if [[ $EUID -ne 0 ]]; then
        error "Запускай від root: sudo bash build.sh"
    fi
}

# ── Перевірка залежностей ─────────────────────────────
check_deps() {
    step "Перевірка залежностей"
    local missing=()

    for cmd in lb debootstrap xorriso rsync; do
        if command -v "$cmd" &>/dev/null; then
            success "$cmd — знайдено"
        else
            warn "$cmd — відсутній"
            missing+=("$cmd")
        fi
    done

    if [ ${#missing[@]} -gt 0 ]; then
        echo ""
        warn "Відсутні пакети: ${missing[*]}"
        echo -e "${CYAN}Встанови їх:${RESET}"
        echo "  Debian/Ubuntu:  sudo apt install live-build debootstrap xorriso rsync"
        echo "  Fedora:         sudo dnf install debootstrap xorriso rsync"
        echo "                  (live-build з AUR або вручну)"
        echo "  Arch:           yay -S live-build debootstrap xorriso"
        echo ""
        read -p "Спробувати встановити автоматично? [y/N] " ans
        if [[ "$ans" =~ ^[Yy]$ ]]; then
            if command -v apt &>/dev/null; then
                apt update && apt install -y live-build debootstrap xorriso rsync
            elif command -v dnf &>/dev/null; then
                dnf install -y debootstrap xorriso rsync
                warn "live-build потрібно встановити вручну на Fedora"
            elif command -v pacman &>/dev/null; then
                pacman -Sy --noconfirm debootstrap xorriso rsync
                warn "live-build: yay -S live-build"
            else
                error "Менеджер пакетів не розпізнано. Встанови залежності вручну."
            fi
        else
            error "Встанови залежності і запусти знову."
        fi
    fi

    success "Всі залежності присутні."
}

# ── Очищення ──────────────────────────────────────────
clean() {
    step "Очищення попередньої збірки"
    if [ -d "$BUILD_DIR" ]; then
        cd "$BUILD_DIR"
        lb clean --all --purge 2>/dev/null || true
        cd "$SCRIPT_DIR"
    fi
    rm -rf "$BUILD_DIR"
    success "Очищення завершено."
}

# ── Підготовка ────────────────────────────────────────
setup() {
    step "Підготовка директорій збірки"
    mkdir -p "$BUILD_DIR" "$OUTPUT_DIR"

    # Копіюємо config
    rsync -a --delete "${SCRIPT_DIR}/config/" "${BUILD_DIR}/config/"

    # Права на хуки
    find "${BUILD_DIR}/config/hooks" -name "*.hook.chroot" \
        -exec chmod +x {} \; 2>/dev/null || true
    chmod +x "${BUILD_DIR}/config/auto/config" 2>/dev/null || true

    success "Директорії підготовлено."
}

# ── Збірка ────────────────────────────────────────────
build() {
    step "Запуск live-build"
    mkdir -p "$OUTPUT_DIR"

    cd "$BUILD_DIR"

    info "lb config..."
    lb config 2>&1 | tee -a "$LOG_FILE"

    info "lb build (це займе 15-40 хвилин)..."
    info "Лог: $LOG_FILE"
    echo ""

    lb build 2>&1 | tee -a "$LOG_FILE"

    # Знаходимо ISO
    local iso_found
    iso_found=$(find "$BUILD_DIR" -maxdepth 1 -name "*.iso" 2>/dev/null | head -1)

    if [ -n "$iso_found" ]; then
        mv "$iso_found" "${OUTPUT_DIR}/${ISO_NAME}"
        success "ISO створено: ${OUTPUT_DIR}/${ISO_NAME}"
        local size
        size=$(du -sh "${OUTPUT_DIR}/${ISO_NAME}" | cut -f1)
        info "Розмір ISO: ${WHITE}${size}${RESET}"
    else
        error "ISO не знайдено. Перевір лог: $LOG_FILE"
    fi
}

# ── Контрольні суми ───────────────────────────────────
checksums() {
    step "Генерація контрольних сум"
    local iso="${OUTPUT_DIR}/${ISO_NAME}"
    if [ -f "$iso" ]; then
        md5sum    "$iso" > "${iso}.md5"
        sha256sum "$iso" > "${iso}.sha256"
        success "MD5:    ${iso}.md5"
        success "SHA256: ${iso}.sha256"
    fi
}

# ── Фінальна інформація ───────────────────────────────
final_info() {
    echo ""
    echo -e "${PINK}╔══════════════════════════════════════════════════╗${RESET}"
    echo -e "${PINK}║${WHITE}   CatOSHub 2.0 — Збірка завершена успішно!    ${PINK}║${RESET}"
    echo -e "${PINK}╚══════════════════════════════════════════════════╝${RESET}"
    echo ""
    echo -e "  ISO:     ${WHITE}${OUTPUT_DIR}/${ISO_NAME}${RESET}"
    echo -e "  Лог:     ${GRAY}${LOG_FILE}${RESET}"
    echo ""
    echo -e "  ${CYAN}Записати на USB:${RESET}"
    echo -e "  ${GRAY}sudo dd if=${OUTPUT_DIR}/${ISO_NAME} of=/dev/sdX bs=4M status=progress oflag=sync${RESET}"
    echo ""
    echo -e "  ${CYAN}Запустити у QEMU:${RESET}"
    echo -e "  ${GRAY}qemu-system-x86_64 -m 2G -cdrom ${OUTPUT_DIR}/${ISO_NAME} -boot d${RESET}"
    echo ""
}

# ── Використання ──────────────────────────────────────
usage() {
    echo -e "Використання: ${WHITE}sudo bash build.sh [команда]${RESET}"
    echo ""
    echo -e "  ${CYAN}all${RESET}       — clean + setup + build (за замовчуванням)"
    echo -e "  ${CYAN}clean${RESET}     — очистити попередню збірку"
    echo -e "  ${CYAN}build${RESET}     — зібрати ISO (без clean)"
    echo -e "  ${CYAN}checksums${RESET} — тільки контрольні суми"
    echo -e "  ${CYAN}help${RESET}      — ця довідка"
    echo ""
}

# ── Точка входу ───────────────────────────────────────
banner

case "${1:-all}" in
    all)
        check_root
        check_deps
        clean
        setup
        build
        checksums
        final_info
        ;;
    clean)
        check_root
        clean
        ;;
    build)
        check_root
        check_deps
        setup
        build
        checksums
        final_info
        ;;
    checksums)
        check_root
        checksums
        ;;
    help|--help|-h)
        usage
        ;;
    *)
        warn "Невідома команда: $1"
        usage
        exit 1
        ;;
esac
