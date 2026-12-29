#!/data/data/com.termux/files/usr/bin/sh
set -eu

if [ -z "${PREFIX:-}" ] || [ ! -x "$PREFIX/bin/pkg" ]; then
  echo 'Este instalador deve ser executado dentro do Termux.' >&2
  exit 1
fi

pkg install -y curl unzip android-tools jq
TMP="$(mktemp -d "${TMPDIR:-$PREFIX/tmp}/passador-v24.XXXXXX")"
trap 'rm -rf "$TMP"' EXIT HUP INT TERM
ZIP_URL='https://raw.githubusercontent.com/rosndojll-oss/passadorff/d07486c1890dcb440253e4644f4dbbf7f3122488/PassadorFF_Termux_V24.zip'
echo 'Baixando PassadorFF Termux V24...'
curl -fsSL --retry 2 --max-time 120 -o "$TMP/passador-v24.zip" "$ZIP_URL"
unzip -q "$TMP/passador-v24.zip" -d "$TMP"
if [ ! -f "$TMP/instalar_tudo.sh" ]; then
  echo 'Pacote inválido: instalador interno não encontrado.' >&2
  exit 1
fi
sh "$TMP/instalar_tudo.sh"
