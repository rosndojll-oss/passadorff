#!/data/data/com.termux/files/usr/bin/sh
# Instalador PassadorFF via curl (GitHub) - rode no Termux:
#   curl -fsSL "https://raw.githubusercontent.com/rosndojll-oss/passadorff/main/instalar.sh?v=17" | sh
set -e
echo "== PassadorFF V17 (ADB sem Shizuku) - instalador curl =="
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT INT TERM
ZIP_URL="https://raw.githubusercontent.com/rosndojll-oss/passadorff/main/PassadorFF_SEM_SHIZUKU_V17.zip?v=17"
echo "[1/3] baixando PassadorFF V17 da branch main..."
curl -fsSL -o "$TMP/pkg.zip" "$ZIP_URL"
echo "[2/3] extraindo..."
unzip -oq "$TMP/pkg.zip" -d "$TMP"
if [ -d "$TMP/passador-completo" ]; then SRC="$TMP/passador-completo"; else SRC="$TMP"; fi
echo "[3/3] instalando em ~/passador-completo ..."
rm -rf "$HOME/passador-completo"
mkdir -p "$HOME/passador-completo"
cp -R "$SRC"/. "$HOME/passador-completo/"
cd "$HOME/passador-completo" && sh instalar_tudo.sh
echo ""
echo "Pronto! Rode: passadoradb"
