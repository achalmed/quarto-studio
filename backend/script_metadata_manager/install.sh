#!/bin/bash

################################################################################
#  backend/script_metadata_manager/install.sh — Script de Instalación - Sistema de Gestión de Metadatos Quarto
################################################################################

set -e  # Salir si hay errores

# Colores
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
CYAN='\033[0;36m'
NC='\033[0m'

# Funciones
print_header() {
    echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${CYAN}$1${NC}"
    echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
}

print_success() {
    echo -e "${GREEN}✅ $1${NC}"
}

print_error() {
    echo -e "${RED}❌ $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}⚠️  $1${NC}"
}

print_info() {
    echo -e "${PURPLE}ℹ️  $1${NC}"
}

print_step() {
    echo -e "${CYAN}▶ $1${NC}"
}

# Banner
clear
print_header "🚀 INSTALADOR - SISTEMA DE GESTIÓN DE METADATOS QUARTO v1.2"
echo ""
echo -e "${CYAN}Autor:${NC} Edison Achalma"
echo -e "${CYAN}Email:${NC} achalmed.18@gmail.com"
echo -e "${CYAN}Ubicación:${NC} Ayacucho, Perú"
echo ""
print_header "📋 VERIFICACIÓN DE REQUISITOS"

################################################################################
# VERIFICAR PYTHON
################################################################################

print_step "Verificando Python..."

if command -v python3 &> /dev/null; then
    PYTHON_VERSION=$(python3 --version | cut -d' ' -f2)
    print_success "Python encontrado: $PYTHON_VERSION"
    
    PYTHON_MAJOR=$(echo $PYTHON_VERSION | cut -d'.' -f1)
    PYTHON_MINOR=$(echo $PYTHON_VERSION | cut -d'.' -f2)
    
    if [ "$PYTHON_MAJOR" -ge 3 ] && [ "$PYTHON_MINOR" -ge 8 ]; then
        print_success "Versión compatible (>= 3.8)"
    else
        print_error "Python 3.8+ requerido. Tienes: $PYTHON_VERSION"
        exit 1
    fi
else
    print_error "Python 3 no encontrado"
    print_info "Instala Python 3.8+:"
    echo "  Ubuntu/Debian: sudo apt install python3 python3-pip"
    echo "  Fedora: sudo dnf install python3 python3-pip"
    echo "  macOS: brew install python3"
    exit 1
fi

################################################################################
# ENTORNO DEL REPOSITORIO
################################################################################
#  El entorno es el `.venv` del repositorio sobre /usr/bin/python3 (normativa 5.6).
#  Antes este instalador ofrecía conda (entorno `metadata_manager`, Python 3.9) o pip
#  global con --break-system-packages: lo primero murió con la distribución Anaconda
#  (2026-12-07) y lo segundo nunca debió estar.
################################################################################

print_step "Buscando la raíz del repositorio..."

RAIZ_REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")" && git rev-parse --show-toplevel 2>/dev/null)"
if [ -z "$RAIZ_REPO" ] || [ ! -f "$RAIZ_REPO/requirements.txt" ]; then
    print_error "No se encontró la raíz del repositorio ni su requirements.txt"
    exit 1
fi
print_success "Repositorio: $RAIZ_REPO"

VENV="$RAIZ_REPO/.venv"

if [ ! -x "$VENV/bin/python" ]; then
    print_step "Creando $VENV sobre /usr/bin/python3..."
    /usr/bin/python3 -m venv "$VENV" || { print_error "No se pudo crear el entorno"; exit 1; }
    print_success "Entorno creado"
else
    print_success "Entorno existente: $("$VENV/bin/python" -V)"
fi

print_step "Instalando dependencias desde requirements.txt..."
"$VENV/bin/pip" install --quiet --upgrade pip
"$VENV/bin/pip" install --quiet -r "$RAIZ_REPO/requirements.txt" \
    || { print_error "Falló la instalación de dependencias"; exit 1; }
print_success "Dependencias instaladas"

"$VENV/bin/python" -c "import pandas, openpyxl, yaml" \
    && print_success "Verificación exitosa: pandas, openpyxl y yaml importan" \
    || { print_error "La verificación falló"; exit 1; }

INSTALL_SUCCESS=true

################################################################################
# CONFIGURAR
################################################################################

print_header "🔐 PERMISOS"

print_step "Configurando permisos..."

[ -f "main.py" ] && chmod +x main.py && print_success "Script principal"
[ -f "quick_start.sh" ] && chmod +x quick_start.sh && print_success "Quick start"

print_header "📁 DIRECTORIOS"

mkdir -p excel_databases
print_success "Directorio 'excel_databases' creado"

print_header "⚙️  CONFIGURACIÓN"

if [ ! -f "metadata_config.yml" ]; then
    print_warning "No existe metadata_config.yml"
    read -p "¿Crear archivo de configuración? (S/n): " CREATE_CONFIG
    
    if [ "$CREATE_CONFIG" != "n" ] && [ "$CREATE_CONFIG" != "N" ]; then
        read -p "Ruta de publicaciones (ej: ~/Documents/publicaciones): " BASE_PATH
        
        if [ -n "$BASE_PATH" ]; then
            print_step "Creando configuración..."
            
            "$VENV/bin/python" main.py create-config "$BASE_PATH"
            print_success "metadata_config.yml creado"
        fi
    fi
else
    print_success "metadata_config.yml encontrado"
fi

################################################################################
# RESUMEN
################################################################################

print_header "🎉 INSTALACIÓN COMPLETADA"
echo ""
print_success "Sistema listo para usar"
echo ""

print_info "EL ENTORNO DEL REPOSITORIO ES EL INTÉRPRETE:"
echo ""
echo -e "  ${GREEN}$VENV/bin/python main.py --help${NC}"
echo ""

print_header "📚 PRÓXIMOS PASOS"
echo ""
echo "1️⃣  Editar configuración:"
echo "   nano metadata_config.yml"
echo ""
echo "2️⃣  Crear base de datos:"
echo "   $VENV/bin/python main.py create-template <ruta de publicaciones> \\"
echo "       --config metadata_config.yml"
echo ""
echo "3️⃣  Usar interfaz rápida:"
echo "   ./quick_start.sh"
echo ""

print_header "📖 AYUDA"
echo ""
echo "README:   cat README.md"
echo "Soporte:  achalmaedison@gmail.com"
echo ""
print_success "¡Instalación exitosa!"
echo ""