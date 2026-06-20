#!/bin/bash

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# Configuration
FISH_CONFIG_DIR="$HOME/.config/fish"
BACKUP_DIR="$HOME/.config/fish_backup_$(date +%Y%m%d_%H%M%S)"
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Функции для вывода
info() { echo -e "${BLUE}[INFO]${NC} $1"; }
success() { echo -e "${GREEN}[SUCCESS]${NC} $1"; }
warning() { echo -e "${YELLOW}[WARNING]${NC} $1"; }
error() { echo -e "${RED}[ERROR]${NC} $1"; }
question() { echo -e "${CYAN}[QUESTION]${NC} $1"; }

# Проверка Arch Linux
check_arch() {
    if ! command -v pacman &> /dev/null; then
        error "This script is designed for Arch Linux"
        exit 1
    fi
    success "Arch Linux detected"
}

# Проверка и установка yay
check_yay() {
    if ! command -v yay &> /dev/null; then
        question "yay is not installed. Install it?"
        read -p "(y/N): " -n 1 -r
        echo
        if [[ $REPLY =~ ^[Yy]$ ]]; then
            info "Installing yay..."
            sudo pacman -S --needed --noconfirm git base-devel
            git clone https://aur.archlinux.org/yay.git /tmp/yay-install
            cd /tmp/yay-install
            makepkg -si --noconfirm
            cd - > /dev/null
            rm -rf /tmp/yay-install
            success "yay installed"
        else
            warning "Some AUR packages may not be installed without yay"
        fi
    fi
}

# Обновление системы
update_system() {
    question "Update system packages?"
    read -p "(y/N): " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        info "Updating system..."
        sudo pacman -Syu --noconfirm
        success "System updated"
    fi
}

# Установка Fish и зависимостей
install_fish() {
    info "Installing Fish and dependencies..."
    
    # Базовые пакеты для Fish
    sudo pacman -S --needed --noconfirm \
        fish \
        git \
        curl \
        wget
    
    # Утилиты для улучшения опыта Fish
    sudo pacman -S --needed --noconfirm \
        man-db \
        man-pages \
        tealdeer \
        exa \
        bat \
        ripgrep \
        fd
    
    # Проверяем, установился ли Fish
    if ! command -v fish &> /dev/null; then
        error "Fish installation failed"
        exit 1
    fi
    
    success "Fish and dependencies installed"
}

# Создание бэкапа существующей конфигурации
backup_existing_config() {
    if [ -d "$FISH_CONFIG_DIR" ]; then
        question "Backup existing Fish config?"
        read -p "(Y/n): " -n 1 -r
        echo
        if [[ ! $REPLY =~ ^[Nn]$ ]]; then
            info "Creating backup in $BACKUP_DIR..."
            mkdir -p "$BACKUP_DIR"
            cp -r "$FISH_CONFIG_DIR" "$BACKUP_DIR/"
            success "Fish config backed up"
        else
            info "Skipping backup"
        fi
    else
        info "No existing Fish config found"
    fi
}

# Установка Fisher
install_fisher() {
    info "Installing Fisher plugin manager..."
    
    # Создаем директории если их нет
    mkdir -p "$FISH_CONFIG_DIR"
    mkdir -p "$FISH_CONFIG_DIR/functions"
    
    # Устанавливаем Fisher
    if curl -sL https://raw.githubusercontent.com/jorgebucaran/fisher/main/functions/fisher.fish -o "$FISH_CONFIG_DIR/functions/fisher.fish"; then
        success "Fisher downloaded"
    else
        error "Failed to download Fisher"
        exit 1
    fi
    
    # Проверяем установку Fisher
    if fish -c "fisher --version" &> /dev/null; then
        success "Fisher installed successfully"
    else
        # Если не сработало через fish -c, пробуем альтернативный метод
        info "Alternative Fisher installation method..."
        if fish -c "source $FISH_CONFIG_DIR/functions/fisher.fish && fisher install jorgebucaran/fisher"; then
            success "Fisher installed via alternative method"
        else
            error "Fisher installation failed"
            warning "You may need to install Fisher manually after setup"
        fi
    fi
}

# Копирование конфигов из текущей директории
install_config() {
    info "Installing Fish config from $SCRIPT_DIR..."
    
    # Создаем необходимые директории
    mkdir -p "$FISH_CONFIG_DIR/completions"
    mkdir -p "$FISH_CONFIG_DIR/conf.d"
    mkdir -p "$FISH_CONFIG_DIR/functions"
    mkdir -p "$FISH_CONFIG_DIR/themes"
    
    # Копируем основные файлы конфигурации
    local script_name=$(basename "$0")
    for item in "$SCRIPT_DIR"/*; do
        local item_name=$(basename "$item")
        # Пропускаем скрипт установки и .git директорию
        if [ "$item_name" != "$script_name" ] && [ "$item_name" != ".git" ] && [[ "$item_name" != *.md ]]; then
            if [ -f "$item" ]; then
                cp "$item" "$FISH_CONFIG_DIR/"
                info "Copied $item_name"
            fi
        fi
    done
    
    # Копируем поддиректории
    if [ -d "$SCRIPT_DIR/completions" ]; then
        cp -r "$SCRIPT_DIR/completions"/* "$FISH_CONFIG_DIR/completions/" 2>/dev/null
        info "Copied completions"
    fi
    
    if [ -d "$SCRIPT_DIR/conf.d" ]; then
        cp -r "$SCRIPT_DIR/conf.d"/* "$FISH_CONFIG_DIR/conf.d/" 2>/dev/null
        info "Copied conf.d"
    fi
    
    if [ -d "$SCRIPT_DIR/functions" ]; then
        cp -r "$SCRIPT_DIR/functions"/* "$FISH_CONFIG_DIR/functions/" 2>/dev/null
        info "Copied functions"
    fi
    
    if [ -d "$SCRIPT_DIR/themes" ]; then
        cp -r "$SCRIPT_DIR/themes"/* "$FISH_CONFIG_DIR/themes/" 2>/dev/null
        info "Copied themes"
    fi
    
    success "Fish config installed to $FISH_CONFIG_DIR"
}

# Установка плагинов из fish_plugins
install_plugins_from_file() {
    if [ -f "$FISH_CONFIG_DIR/fish_plugins" ]; then
        info "Installing plugins from fish_plugins..."
        
        if fish -c "fisher update"; then
            success "Plugins installed from fish_plugins"
        else
            warning "Some plugins might not have installed correctly"
            info "You can manually install plugins with: fisher update"
        fi
    else
        info "No fish_plugins file found, skipping plugin installation"
    fi
}

# Добавление Fish в разрешенные оболочки
add_fish_to_shells() {
    info "Adding Fish to allowed shells..."
    
    local fish_path=$(which fish)
    
    if ! grep -q "$fish_path" /etc/shells; then
        echo "$fish_path" | sudo tee -a /etc/shells > /dev/null
        success "Fish added to /etc/shells"
    else
        info "Fish already in /etc/shells"
    fi
}

# Смена оболочки по умолчанию
change_default_shell() {
    info "Changing default shell to Fish..."
    
    local fish_path=$(which fish)
    
    if [ "$SHELL" = "$fish_path" ]; then
        info "Fish is already the default shell"
        return 0
    fi
    
    question "Change default shell to Fish for user $USER?"
    read -p "(Y/n): " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Nn]$ ]]; then
        if chsh -s "$fish_path"; then
            success "Default shell changed to Fish"
            info "The change will take effect after you logout and login again"
        else
            error "Failed to change default shell"
            warning "You can manually change it with: chsh -s $(which fish)"
        fi
    else
        info "Skipping shell change"
        warning "You can manually add 'exec fish' to your ~/.bashrc to start Fish automatically"
    fi
}

# Проверка установки
verify_installation() {
    info "Verifying installation..."
    
    if command -v fish &> /dev/null; then
        success "✓ Fish installed"
    else
        error "✗ Fish not found"
    fi
    
    if [ -f "$FISH_CONFIG_DIR/functions/fisher.fish" ]; then
        success "✓ Fisher installed"
    else
        error "✗ Fisher not found"
    fi
    
    if fish -c "fisher --version" &> /dev/null; then
        success "✓ Fisher working correctly"
    else
        warning "⚠ Fisher might need manual setup"
    fi
    
    local fish_path=$(which fish)
    if grep -q "$fish_path" /etc/shells; then
        success "✓ Fish in allowed shells"
    else
        error "✗ Fish not in /etc/shells"
    fi
    
    # Проверяем основные конфиги
    if [ -f "$FISH_CONFIG_DIR/config.fish" ]; then
        success "✓ Main config installed"
    else
        warning "⚠ Main config file not found"
    fi
    
    info "Installation verification completed"
}

# Основная функция
main() {
    echo -e "${BLUE}=== Fish Shell Installation Script ===${NC}"
    echo -e "${CYAN}OS: Arch Linux${NC}"
    echo -e "${CYAN}Plugin Manager: Fisher${NC}"
    echo
    
    # Проверки
    check_arch
    check_yay
    
    # Обновление системы
    update_system
    
    # Установка Fish
    install_fish
    
    # Бэкап
    backup_existing_config
    
    # Установка Fisher
    install_fisher
    
    # Копирование конфигов
    install_config
    
    # Установка плагинов
    install_plugins_from_file
    
    # Добавление в разрешенные оболочки
    add_fish_to_shells
    
    # Смена оболочки по умолчанию
    change_default_shell
    
    # Проверка
    verify_installation
    
    # Финальное сообщение
    echo
    success "Fish installation completed successfully!"
    echo
    info "Important notes:"
    echo "  - Log out and log back in for shell change to take effect"
    if [ -d "$BACKUP_DIR" ]; then
        echo "  - Your existing config was backed up to: $BACKUP_DIR"
    fi
    echo "  - Your Fish config is located at: $FISH_CONFIG_DIR"
    echo
    info "Quick commands:"
    echo "  fish                          # Start Fish shell"
    echo "  fisher update                 # Update all plugins"
    echo "  fisher list                   # List installed plugins"
    echo
    warning "If you encounter issues:"
    echo "  1. Check that Fish is in /etc/shells"
    echo "  2. Verify Fisher installation: fisher --version"
    echo "  3. Check your config files in ~/.config/fish/"
}

# Обработка прерывания
trap 'error "Installation interrupted"; exit 1' INT TERM

# Запуск
main "$@"
