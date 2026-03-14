# 🐱 CatOSHub 2.0 "Purr"

> Кастомна Live-система на базі Debian Bookworm.  
> Темна пурпурова тема · Українська мова · Інсталятор Calamares

---

## Що нового у 2.0

| Категорія | Що додано |
|-----------|-----------|
| 🎨 Інтерфейс | Нова тема "Purr" (темно-пурпурова), blur у picom, заокруглені кути |
| 🌍 Мова | Повна підтримка uk_UA.UTF-8, Alt+Shift для EN/UA |
| 💽 Інсталятор | Calamares (BIOS + UEFI, ext4/btrfs/xfs/ntfs) |
| 📦 Програми | LibreOffice, GIMP, Rhythmbox, Evince, GNOME Disks |
| 🔧 Система | Pipewire, firmware пакети, підтримка WiFi-карток |

---

## Структура проекту

```
CatOSHub2/
├── build.sh                          # Головний скрипт збірки
├── config/
│   ├── auto/config                   # Параметри live-build
│   ├── package-lists/
│   │   └── catoshub.list.chroot      # Всі пакети
│   ├── bootloaders/isolinux/
│   │   └── isolinux.cfg              # Меню завантаження (7 пунктів)
│   ├── hooks/normal/
│   │   ├── 0001-catoshub-setup.hook.chroot      # Locale, timezone, sudo
│   │   └── 0002-catoshub-permissions.hook.chroot # Права файлів
│   └── includes.chroot/
│       ├── etc/skel/                 # Домашній каталог live-юзера
│       │   ├── .bashrc               # Bash з UA локаллю та аліасами
│       │   ├── Desktop/              # Ярлики (інсталятор, catfetch)
│       │   └── .config/
│       │       ├── openbox/          # rc.xml, menu.xml, autostart
│       │       ├── tint2/            # Нижня панель "Purr"
│       │       ├── picom/            # Blur + тіні + заокруглені кути
│       │       ├── dunst/            # Сповіщення
│       │       ├── kitty/            # Термінал з темою Purr
│       │       ├── rofi/             # Лаунчер з UA відображенням
│       │       ├── neofetch/         # catfetch з котиком
│       │       └── gtk-3.0/          # Темна тема GTK
│       └── usr/local/bin/
│           └── catinstall            # Швидкий запуск інсталятора
└── output/                           # ISO після збірки
```

---

## Збірка

### Вимоги

```bash
# Debian / Ubuntu
sudo apt install live-build debootstrap xorriso rsync

# Arch Linux
yay -S live-build debootstrap xorriso rsync

# Fedora
sudo dnf install debootstrap xorriso rsync
# live-build встанови вручну з https://salsa.debian.org/live-team/live-build
```

> **Примітка:** live-build — інструмент Debian. На не-Debian системах
> збірка потребує додаткового налаштування. Найпростіше — збирати
> на Debian або Ubuntu.

### Запуск збірки

```bash
# Повна збірка (рекомендовано)
sudo bash build.sh all

# Тільки збірка (якщо вже clean)
sudo bash build.sh build

# Очистити
sudo bash build.sh clean
```

ISO з'явиться у `output/CatOSHub-2.0-live-amd64.iso`

---

## Запис на USB

```bash
sudo dd if=output/CatOSHub-2.0-live-amd64.iso \
        of=/dev/sdX \
        bs=4M status=progress oflag=sync
```

Або через **Balena Etcher** / **Ventoy**.

---

## Тестування у QEMU

```bash
qemu-system-x86_64 \
  -m 2048 \
  -enable-kvm \
  -cdrom output/CatOSHub-2.0-live-amd64.iso \
  -boot d \
  -vga virtio
```

---

## Live-сесія

| Параметр | Значення |
|----------|----------|
| Юзер | `cat` |
| Пароль | *(немає)* |
| sudo | без пароля |
| Мова | Українська (uk_UA.UTF-8) |
| Часовий пояс | Europe/Kyiv |
| Перемикання мови | Alt + Shift |

### Клавіші

| Клавіші | Дія |
|---------|-----|
| `Super + Space` | Лаунчер (Rofi) |
| `Super + Enter` | Термінал (Kitty) |
| `Super + F` | Файловий менеджер |
| `Super + B` | Браузер (Firefox) |
| `Super + E` | Текстовий редактор |
| `Super + ↑` | Розгорнути вікно |
| `Super + ← / →` | Snap ліво/право |
| `Super + 1-4` | Перемикання робочих столів |
| `Alt + Shift` | EN ↔ UA |
| `Print Screen` | Скріншот |
| `Right Click` | Меню робочого столу |
| `Super + F1` | Запустити інсталятор |

### Команди у терміналі

```bash
catfetch      # Інформація про систему
catinstall    # Запустити інсталятор на диск
catnews       # Що нового у версії 2.0
catinfo       # Версія системи
update        # Оновити пакети
install <pkg> # Встановити пакет
```

---

## Кольорова схема "Purr"

| Назва | Hex |
|-------|-----|
| Background | `#0e0b1a` |
| Surface | `#1a1530` |
| Border | `#2a1f45` |
| Accent (pink) | `#ff6b9d` |
| Text | `#e0d8f0` |
| Text muted | `#b0a8c8` |
| Cyan | `#22d3ee` |
| Purple | `#8b5cf6` |

---

## Ліцензія

CatOSHub базується на Debian — GPL та вільні ліцензії компонентів.
Кастомні конфіги та скрипти — MIT.
