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
DEVICE_ID_FILE="$HOME/.passadorff-device-id"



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

  bind_device "$key_to_check"
  return $?
  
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
}

get_device_id() {
  device_seed=""
  if command -v settings >/dev/null 2>&1; then
    device_seed=$(settings get secure android_id 2>/dev/null | tr -d '\r\n')
  fi
  if [ -z "$device_seed" ] && [ -x /system/bin/settings ]; then
    device_seed=$(/system/bin/settings get secure android_id 2>/dev/null | tr -d '\r\n')
  fi
  printf '%s' "$device_seed" | grep -Eq '^[a-fA-F0-9]{16,64}$' || device_seed=""

  case "$device_seed" in
    ''|null|unknown)
      if [ ! -s "$DEVICE_ID_FILE" ]; then
        device_seed=$(od -An -N16 -tx1 /dev/urandom 2>/dev/null | tr -d ' \n')
        printf '%s' "$device_seed" | grep -Eq '^[a-fA-F0-9]{32}$' || return 2
        (umask 077; printf '%s\n' "$device_seed" > "$DEVICE_ID_FILE") || return 2
      fi
      device_seed=$(cat "$DEVICE_ID_FILE" 2>/dev/null | tr -d '\r\n')
      printf '%s' "$device_seed" | grep -Eq '^[a-fA-F0-9]{32}$' || return 2
      device_seed="termux-install:$device_seed"
      ;;
  esac

  device_id=$(printf '%s' "$device_seed" | sha256sum 2>/dev/null | awk '{print $1}')
  printf '%s' "$device_id" | grep -Eq '^[a-fA-F0-9]{64}$' || return 2
  return 0
}

bind_device() {
  key_to_bind="$1"
  get_device_id || return 2
  node_url="$DB_URL/$key_to_bind.json"
  uid_url="$DB_URL/$key_to_bind/UID.json"

  attempt=1
  while [ "$attempt" -le 3 ]; do
    headers_file=$(mktemp) || return 2
    body_file=$(mktemp) || { rm -f "$headers_file"; return 2; }
    http_code=$(curl -sS --max-time 15 -D "$headers_file" -o "$body_file" -w '%{http_code}' "$node_url" 2>/dev/null) || {
      rm -f "$headers_file" "$body_file"
      return 2
    }
    if [ "$http_code" != "200" ]; then
      rm -f "$headers_file" "$body_file"
      return 2
    fi

    current_record=$(cat "$body_file")
    [ "$current_record" != "null" ] || { rm -f "$headers_file" "$body_file"; return 1; }
    printf '%s' "$current_record" | grep -Eq '"Usuario"[[:space:]]*:[[:space:]]*"'"$key_to_bind"'"' || { rm -f "$headers_file" "$body_file"; return 1; }
    printf '%s' "$current_record" | grep -Eq '"Key"[[:space:]]*:[[:space:]]*"'"$key_to_bind"'"' || { rm -f "$headers_file" "$body_file"; return 1; }
    printf '%s' "$current_record" | grep -Eq '"Status"[[:space:]]*:[[:space:]]*"Ativo"' || { rm -f "$headers_file" "$body_file"; return 1; }
    current_timer=$(printf '%s' "$current_record" | sed -nE 's/.*"Timer"[[:space:]]*:[[:space:]]*"?([0-9]+)"?.*/\1/p')
    case "$current_timer" in ''|*[!0-9]*) rm -f "$headers_file" "$body_file"; return 1 ;; esac
    now_ms=$(($(date +%s) * 1000))
    [ "$current_timer" -gt "$now_ms" ] || { rm -f "$headers_file" "$body_file"; return 1; }
    rm -f "$headers_file" "$body_file"

    headers_file=$(mktemp) || return 2
    body_file=$(mktemp) || { rm -f "$headers_file"; return 2; }
    http_code=$(curl -sS --max-time 15 -H 'X-Firebase-ETag: true' -D "$headers_file" -o "$body_file" -w '%{http_code}' "$uid_url" 2>/dev/null) || {
      rm -f "$headers_file" "$body_file"
      return 2
    }
    if [ "$http_code" != "200" ]; then
      rm -f "$headers_file" "$body_file"
      return 2
    fi
    stored_device=$(cat "$body_file" | tr -d '"\r\n')
    etag=$(sed -n 's/^[Ee][Tt][Aa][Gg]:[[:space:]]*//p' "$headers_file" | tr -d '\r' | tail -n 1)
    rm -f "$headers_file" "$body_file"

    case "$stored_device" in
      "$device_id") return 0 ;;
      ''|null|'[]') ;;
      *) return 3 ;;
    esac
    [ -n "$etag" ] || return 2

    http_code=$(curl -sS --max-time 15 -X PUT -H "If-Match: $etag" -H 'Content-Type: application/json' --data "\"$device_id\"" -o /dev/null -w '%{http_code}' "$uid_url" 2>/dev/null) || return 2
    case "$http_code" in
      200|204) return 0 ;;
      412) attempt=$((attempt + 1)) ;;
      *) return 2 ;;
    esac
  done
  return 2
}

key_notice=""
key=""

if [ -s "$LICENSE_FILE" ] && [ "${1:-}" != "--trocar-key" ]; then

  key=$(cat "$LICENSE_FILE" 2>/dev/null | tr -d '\r\n' | tr '[:lower:]' '[:upper:]')
  
  validate_key "$key"
  
  rc=$?
  
  if [ "$rc" -eq 0 ]; then exit 0; fi
  
  if [ "$rc" -eq 2 ]; then
  
    echo "Não foi possível consultar ou vincular esta licença no Firebase. Confira a internet e se o banco permite gravar o campo UID."
    
    exit 1
    
  fi
  
  rm -f "$LICENSE_FILE"
  
  if [ "$rc" -eq 3 ]; then
    key_notice="Esta key já está vinculada a outro dispositivo."
  else
    key_notice="A key salva expirou ou foi desativada. Digite outra key válida."
  fi
  
fi



while :; do

  show_license_screen
  if [ -n "$key_notice" ]; then printf '  %s\n\n' "$key_notice"; key_notice=""; fi
  printf '  Digite sua key DVR: '
  printf '\033[?25h'
  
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
    
    2) echo "Não foi possível consultar ou vincular a key no Firebase. Verifique a internet e as permissões de gravação."; exit 1 ;;
    3) key_notice="Esta key já está vinculada a outro dispositivo. Tente outra key." ;;
    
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































