#!/data/data/com.termux/files/usr/bin/sh
# PassadorFF V22: o gateway valida a licença e entrega o pacote privado.
unset BASH_ENV ENV
set -eu

GATEWAY_INSTALLER='https://passgate-fi4upqpd.manus.space/install.sh'

if ! command -v curl >/dev/null 2>&1; then
  echo 'Instale o curl no Termux e tente novamente.' >&2
  exit 1
fi

printf '%s\n' '== PassadorFF V22 — iniciando pelo gateway seguro =='
curl -fsSL --max-time 30 "$GATEWAY_INSTALLER" | sh
