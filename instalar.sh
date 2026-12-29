#!/data/data/com.termux/files/usr/bin/sh

# Instalador PassadorFF via curl (GitHub) - rode no Termux:

#   curl -fsSL "https://raw.githubusercontent.com/rosndojll-oss/passadorff/main/instalar.sh?v=22" | sh

set -e

echo "== PassadorFF V22 (ADB sem Shizuku) - instalador curl =="

TMP="$(mktemp -d)"

trap 'rm -rf "$TMP"' EXIT INT TERM

ZIP_URL="https://raw.githubusercontent.com/rosndojll-oss/passadorff/main/PassadorFF_SEM_SHIZUKU_V22.zip?v=22"

echo "[1/3] baixando PassadorFF V22 da branch main..."

curl -fsSL -o "$TMP/pkg.zip" "$ZIP_URL"

echo "[2/3] extraindo..."

unzip -oq "$TMP/pkg.zip" -d "$TMP"

if [ -d "$TMP/passador-completo" ]; then SRC="$TMP/passador-completo"; else SRC="$TMP"; fi

echo "[3/3] instalando em ~/passador-completo ..."

rm -rf "$HOME/passador-completo"

mkdir -p "$HOME/passador-completo"

cp -R "$SRC"/. "$HOME/passador-completo/"

cd "$HOME/passador-completo" && sh instalar_tudo.sh



cat > "$HOME/passador-adb/license_check.sh" <<'LIC'

#!/data/data/com.termux/files/usr/bin/sh

set -u

LICENSE_FILE="$HOME/.passadorff-license"

DB_URL="https://holograma-62ef7-default-rtdb.firebaseio.com/YT_Music"



if [ "${1:-}" = "--trocar-key" ]; then

  rm -f "$LICENSE_FILE"
  
fi



validate_key() {

  key_to_check="$1"
  
  printf '%s' "$key_to_check" | grep -Eq '^DVR-[A-Z0-9]{4}(-[A-Z0-9]{4}){2}$' || return 1
  
  record=$(curl -fsS --max-time 15 "$DB_URL/$key_to_check.json" 2>/dev/null) || return 2
  
  [ "$record" != "null" ] || return 1
  
  printf '%s' "$record" | grep -Eq '"Usuario"[[:space:]]*:[[:space:]]*"'"$key_to_check"'"' || return 1
  
  printf '%s' "$record" | grep -Eq '"Key"[[:space:]]*:[[:space:]]*"'"$key_to_check"'"' || return 1
  
  printf '%s' "$record" | grep -Eq '"Status"[[:space:]]*:[[:space:]]*"Ativo"' || return 1
  
  timer=$(printf '%s' "$record" | sed -nE 's/.*"Timer"[[:space:]]*:[[:space:]]*"?([0-9]+)"?.*/\1/p')
  
  case "$timer" in ''|*[!0-9]*) return 1 ;; esac
  
  now_ms=$(($(date +%s) * 1000))
  
  [ "$timer" -gt "$now_ms" ] || return 1
  
  return 0
  
}



show_license_screen() {
  printf '\033[2J\033[H\033[1;91m'
  echo "  ███ █ █ ███ ███ ██"
  echo "  █   █ █ █ █ █   █ █"
  echo "  ███ █ █ ███ ██  ██"
  echo "    █ █ █ █   █   █ █"
  echo "  ███ ███ █   ███ █ █"
  echo ""
  echo "  ███  █  ███ ███  █  ██   █  ██"
  echo "  █ █ █ █ █   █   █ █ █ █ █ █ █ █"
  echo "  ███ ███ ███ ███ ███ █ █ █ █ ██"
  echo "  █   █ █   █   █ █ █ █ █ █ █ █ █"
  echo "  █   █ █ ███ ███ █ █ ██   █  █ █"
  echo ""
  echo "  ██  ███  ██  ███ ███ █    █  █ █"
  echo "  █ █ █    █ █ █   █ █ █   █ █ █ █"
  echo "  █ █ ██   ██  ██  ███ █   ███  █"
  echo "  █ █ █    █ █ █   █   █   █ █  █"
  echo "  ██  ███  █ █ ███ █   ███ █ █  █"
  printf '\033[1;31m'
  echo "  [ SUPER PASSADOR DE REPLAY ]"
  printf '\033[0m'
  echo ""
  printf "  Digite sua key DVR:\n\n  > \033[?25h"
}

key_notice=""
key=""

if [ -s "$LICENSE_FILE" ] && [ "${1:-}" != "--trocar-key" ]; then

  key=$(cat "$LICENSE_FILE" 2>/dev/null | tr -d '\r\n' | tr '[:lower:]' '[:upper:]')
  
  validate_key "$key"
  
  rc=$?
  
  if [ "$rc" -eq 0 ]; then exit 0; fi
  
  if [ "$rc" -eq 2 ]; then
  
    echo "Sem conexão com o Firebase. Conecte à internet e tente novamente."
    
    exit 1
    
  fi
  
  rm -f "$LICENSE_FILE"
  
  key_notice="A key salva expirou ou foi desativada. Digite outra key válida."
  
fi



while :; do

  show_license_screen
  if [ -n "$key_notice" ]; then printf '  %s\n\n' "$key_notice"; key_notice=""; fi
  
  IFS= read -r key </dev/tty || exit 1
  
  key=$(printf '%s' "$key" | tr -d '\r\n' | tr '[:lower:]' '[:upper:]')
  
  validate_key "$key"
  
  rc=$?
  
  case "$rc" in
  
    0)
    
      (umask 077; printf '%s\n' "$key" > "$LICENSE_FILE")
      
      echo "Licença válida. Abrindo o PassadorFF..."
      
      exit 0
      
      ;;
      
    1) key_notice="Key inválida, expirada ou desativada. Tente novamente." ;;
    
    2) echo "Não foi possível consultar o Firebase. Verifique a internet e tente novamente."; exit 1 ;;
    
  esac
  
done

LIC



cat > "$PREFIX/bin/passadoradb" <<'WRAPPER'

#!/data/data/com.termux/files/usr/bin/sh

sh "$HOME/passador-adb/license_check.sh" "$@" || exit $?

exec sh "$HOME/passador-adb/menu.sh"

WRAPPER

chmod +x "$HOME/passador-adb/license_check.sh" "$PREFIX/bin/passadoradb"



echo ""

echo "Instalado. Validando a licença e abrindo o menu..."

exec passadoradb </dev/tty





































