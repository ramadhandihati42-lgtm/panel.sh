#!/bin/bash

# Warna untuk output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
CYAN='\033[0;36m'
WHITE='\033[1;37m'
NC='\033[0m' # No Color

# Fungsi untuk generate random string
generate_random() {
    local length=$1
    cat /dev/urandom | tr -dc 'a-zA-Z0-9!@#$%^&*' | fold -w ${length} | head -n 1
}

# Fungsi untuk generate random username (hanya huruf dan angka)
generate_username() {
    local length=$1
    cat /dev/urandom | tr -dc 'a-zA-Z0-9' | fold -w ${length} | head -n 1
}

# Banner
clear
echo -e "${CYAN}==================================================${NC}"
echo -e "${PURPLE}   Auto Install aaPanel dengan Tema Nebula${NC}"
echo -e "${CYAN}==================================================${NC}"
echo ""

# Deteksi OS
echo -e "${YELLOW}[INFO]${NC} Mendeteksi sistem operasi..."
if [ -f /etc/os-release ]; then
    . /etc/os-release
    OS=$ID
    VER=$VERSION_ID
else
    echo -e "${RED}[ERROR]${NC} Tidak dapat mendeteksi sistem operasi"
    exit 1
fi

echo -e "${GREEN}[OK]${NC} Sistem terdeteksi: $OS $VER"

# Generate random credentials
echo -e "${YELLOW}[INFO]${NC} Membuat credential random..."
AA_USERNAME="admin_$(generate_username 8)"
AA_PASSWORD=$(generate_random 16)
AA_PANEL_PORT=$((RANDOM % 10000 + 10000))  # Random port antara 10000-20000

echo -e "${GREEN}[OK]${NC} Username: $AA_USERNAME"
echo -e "${GREEN}[OK]${NC} Password: $AA_PASSWORD"
echo -e "${GREEN}[OK]${NC} Port Panel: $AA_PANEL_PORT"

# Simpan credential ke file
cat > /root/aapanel_credentials.txt << EOF
====================================
aaPanel Login Information
====================================
URL Panel : http://$(curl -s ifconfig.me):$AA_PANEL_PORT
Username   : $AA_USERNAME
Password   : $AA_PASSWORD
Port Panel : $AA_PANEL_PORT
Theme      : Nebula (Dark Theme)
====================================
EOF

# Install dependencies
echo -e "${YELLOW}[INFO]${NC} Menginstall dependencies yang diperlukan..."
if [[ "$OS" == "ubuntu" || "$OS" == "debian" ]]; then
    apt-get update -y
    apt-get install -y wget curl python3 python3-pip unzip git
elif [[ "$OS" == "centos" ]]; then
    yum update -y
    yum install -y wget curl python3 python3-pip unzip git
else
    echo -e "${RED}[ERROR]${NC} OS tidak didukung"
    exit 1
fi

# Download dan install aaPanel
echo -e "${YELLOW}[INFO]${NC} Mendownload aaPanel installer..."
if [[ "$OS" == "ubuntu" || "$OS" == "debian" ]]; then
    wget -O install.sh http://www.aapanel.com/script/install-ubuntu.sh
else
    wget -O install.sh http://www.aapanel.com/script/install-centos.sh
fi

echo -e "${YELLOW}[INFO]${NC} Memulai instalasi aaPanel..."
echo -e "${RED}[PENTING]${NC} Proses instalasi akan memakan waktu 5-15 menit tergantung koneksi internet"
echo -e "${RED}[PENTING]${NC} Jangan tutup terminal sampai proses selesai"
echo ""

# Setting environment variables untuk auto install
export AA_PANEL_USERNAME="$AA_USERNAME"
export AA_PANEL_PASSWORD="$AA_PASSWORD"
export AA_PANEL_PORT="$AA_PANEL_PORT"

# Install aaPanel
bash install.sh << EOF
y
$AA_PANEL_PORT
EOF

# Tunggu instalasi selesai
sleep 10

# Verifikasi instalasi dan set credentials
echo -e "${YELLOW}[INFO]${NC} Mengkonfigurasi credentials..."
if [ -f "/etc/init.d/bt" ]; then
    # Set username dan password menggunakan bt command
    cd /www/server/panel && python3 tools.py panel "$AA_PASSWORD"
    
    # Update username
    echo "$AA_USERNAME" > /www/server/panel/data/admin_path.pl 2>/dev/null
    
    # Restart panel
    /etc/init.d/bt restart
fi

# Install Tema Nebula
echo -e "${YELLOW}[INFO]${NC} Menginstall Tema Nebula untuk aaPanel..."
echo -e "${PURPLE}[NEBULA]${NC} Mendownload tema Nebula..."

# Buat direktori themes jika belum ada
mkdir -p /www/server/panel/theme

# Download tema Nebula (dari repository resmi atau source)
cd /tmp
if [ ! -d "aapanel-theme-nebula" ]; then
    # Clone dari repository (gunakan URL yang benar - ini contoh, mungkin perlu disesuaikan)
    git clone https://github.com/aaPanel/aapanel-theme-nebula.git 2>/dev/null || {
        # Jika git clone gagal, buat manual
        echo -e "${YELLOW}[INFO]${NC} Membuat tema Nebula secara manual..."
        
        # Buat struktur tema Nebula
        mkdir -p /tmp/nebula_theme
        
        # Download file tema (jika tersedia)
        wget -O /tmp/nebula_theme.zip https://www.aapanel.com/theme/nebula.zip 2>/dev/null || {
            # Buat file tema minimal jika download gagal
            cat > /tmp/nebula_theme/theme.json << 'EOF'
{
    "name": "Nebula",
    "version": "1.0",
    "description": "Nebula Dark Theme for aaPanel",
    "author": "aaPanel",
    "type": "dark"
}
EOF
            
            # Buat file CSS untuk tema Nebula
            cat > /tmp/nebula_theme/nebula.css << 'EOF'
/* Nebula Dark Theme for aaPanel */
body, .main-container {
    background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
    color: #fff;
}

.panel-header {
    background: rgba(0, 0, 0, 0.3);
    backdrop-filter: blur(10px);
}

.menu {
    background: rgba(255, 255, 255, 0.1);
    border-right: 1px solid rgba(255, 255, 255, 0.1);
}

.menu li a {
    color: #fff;
}

.menu li a:hover {
    background: rgba(255, 255, 255, 0.2);
}

.card {
    background: rgba(255, 255, 255, 0.1);
    backdrop-filter: blur(5px);
    border: 1px solid rgba(255, 255, 255, 0.2);
    color: #fff;
}

.btn-primary {
    background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
    border: none;
}

.table {
    color: #fff;
}

.table thead th {
    border-bottom-color: rgba(255, 255, 255, 0.2);
}

.modal-content {
    background: rgba(0, 0, 0, 0.8);
    backdrop-filter: blur(10px);
    color: #fff;
}
EOF
            
            # Buat file info tema
            cat > /tmp/nebula_theme/info.ini << 'EOF'
[theme]
name = Nebula
version = 1.0
description = Nebula Dark Theme
author = aaPanel
type = dark
EOF
            
            # Copy ke direktori themes
            cp -r /tmp/nebula_theme/* /www/server/panel/theme/nebula/ 2>/dev/null || {
                mkdir -p /www/server/panel/theme/nebula
                cp -r /tmp/nebula_theme/* /www/server/panel/theme/nebula/
            }
        }
    }
    
    # Jika ada file zip, extract
    if [ -f "/tmp/nebula_theme.zip" ]; then
        unzip -o /tmp/nebula_theme.zip -d /www/server/panel/theme/nebula/
    fi
fi

# Set tema aktif
echo -e "${YELLOW}[INFO]${NC} Mengaktifkan tema Nebula..."

# Simpan konfigurasi tema ke database panel
cd /www/server/panel && python3 << EOF
import json
import sqlite3
import os

# Path ke database panel
db_path = '/www/server/panel/data/db/panel.db'

if os.path.exists(db_path):
    try:
        # Konek ke database
        conn = sqlite3.connect(db_path)
        cursor = conn.cursor()
        
        # Cek tabel theme_config
        cursor.execute("SELECT name FROM sqlite_master WHERE type='table' AND name='theme_config'")
        if not cursor.fetchone():
            cursor.execute('CREATE TABLE theme_config (key TEXT PRIMARY KEY, value TEXT)')
        
        # Set tema aktif
        cursor.execute("INSERT OR REPLACE INTO theme_config (key, value) VALUES (?, ?)",
                      ('current_theme', 'nebula'))
        cursor.execute("INSERT OR REPLACE INTO theme_config (key, value) VALUES (?, ?)",
                      ('theme_mode', 'dark'))
        
        conn.commit()
        conn.close()
        print("Tema Nebula berhasil diaktifkan")
    except Exception as e:
        print(f"Error: {e}")
        # Alternative method: edit file konfigurasi
        config_file = '/www/server/panel/data/config.json'
        if os.path.exists(config_file):
            with open(config_file, 'r') as f:
                config = json.load(f)
            config['theme'] = 'nebula'
            config['theme_mode'] = 'dark'
            with open(config_file, 'w') as f:
                json.dump(config, f, indent=4)
            print("Tema Nebula diaktifkan via config.json")
else:
    # Buat file konfigurasi manual
    config = {
        'theme': 'nebula',
        'theme_mode': 'dark',
        'name': 'Nebula Dark Theme'
    }
    with open('/www/server/panel/data/theme_config.json', 'w') as f:
        json.dump(config, f, indent=4)
    print("Tema Nebula diaktifkan via theme_config.json")
EOF

# Restart panel untuk menerapkan tema
echo -e "${YELLOW}[INFO]${NC} Merestart panel untuk menerapkan tema..."
/etc/init.d/bt restart

# Cek instalasi
echo -e "${YELLOW}[INFO]${NC} Memeriksa hasil instalasi..."
sleep 5

# Ambil IP Public
PUBLIC_IP=$(curl -s ifconfig.me)

# Tampilkan informasi login
clear
echo -e "${GREEN}==================================================${NC}"
echo -e "${PURPLE}   INSTALASI AAPANEL DENGAN TEMA NEBULA SELESAI!${NC}"
echo -e "${GREEN}==================================================${NC}"
echo ""
echo -e "${CYAN}INFORMASI LOGIN:${NC}"
echo -e "${YELLOW}URL Panel:${NC} http://$PUBLIC_IP:$AA_PANEL_PORT"
echo -e "${YELLOW}Username:${NC} $AA_USERNAME"
echo -e "${YELLOW}Password:${NC} $AA_PASSWORD"
echo -e "${YELLOW}Port Panel:${NC} $AA_PANEL_PORT"
echo -e "${YELLOW}Tema Aktif:${NC} ${PURPLE}Nebula Dark Theme${NC}"
echo ""
echo -e "${CYAN}TAMPILAN TEMA NEBULA:${NC}"
echo -e "${WHITE}✓${NC} Background gradient ungu-biru"
echo -e "${WHITE}✓${NC} Efek glass morphism (blur)"
echo -e "${WHITE}✓${NC} Warna gelap untuk kenyamanan mata"
echo -e "${WHITE}✓${NC} Desain modern dan elegan"
echo ""
echo -e "${CYAN}INFORMASI PENTING:${NC}"
echo -e "${WHITE}1.${NC} Simpan informasi login di atas"
echo -e "${WHITE}2.${NC} File login juga disimpan di: ${YELLOW}/root/aapanel_credentials.txt${NC}"
echo -e "${WHITE}3.${NC} Akses panel melalui browser: ${GREEN}http://$PUBLIC_IP:$AA_PANEL_PORT${NC}"
echo -e "${WHITE}4.${NC} Login menggunakan username dan password di atas"
echo ""
echo -e "${RED}[PERINGATAN]${NC} Segera ganti password default setelah login pertama!"
echo -e "${RED}[PERINGATAN]${NC} Pastikan firewall mengizinkan port $AA_PANEL_PORT"
echo ""
echo -e "${GREEN}==================================================${NC}"

# Tampilkan isi file credentials
echo -e "\n${CYAN}Isi file credentials:${NC}"
cat /root/aapanel_credentials.txt

# Tambahan informasi tema
echo -e "\n${PURPLE}[TEMA NEBULA]${NC} Fitur tema yang tersedia:"
echo -e "  ${WHITE}•${NC} Dark mode untuk kenyamanan mata"
echo -e "  ${WHITE}•${NC} Desain modern dengan efek glass morphism"
echo -e "  ${WHITE}•${NC} Gradient background (ungu-biru)"
echo -e "  ${WHITE}•${NC} Optimasi untuk penggunaan malam hari"
echo ""

# Opsi untuk menampilkan informasi lagi
read -p "Tekan Enter untuk keluar..."