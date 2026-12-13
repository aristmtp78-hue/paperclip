#!/usr/bin/env bash
# For a single-user Codespace. Bind the browser login only to a NEW local
# OpenAI attempt, never to an arbitrary existing provider home.
set -euo pipefail
umask 077
[[ ${CODESPACES:-} == true && ${GITHUB_REPOSITORY:-} == aristmtp78-hue/paperclip ]] || exit 1
state=/workspaces/.paperclip-local
cd "$state"
exec 8>connect.lock
flock -n 8 || { echo "Ya hay una conexión en curso."; exit 1; }
runtime="$state/runtime-2026.1207.0-0.177.1"
cli="$runtime/node_modules/.bin/codex"
[[ -x $cli ]] || { echo "Primero ejecuta bash pc."; exit 1; }
root="$state/data/instances/default/ai-local-logins"
declare -A existing=()
shopt -s nullglob
for dir in "$root"/*; do existing["$dir"]=1; done
echo "En tu panel personal pulsa una vez Start sign-in again. Vuelve aquí sin usar el código."
for i in {1..180}; do
  homes=()
  for dir in "$root"/*; do
    [[ -z ${existing["$dir"]:-} && ${dir##*/} =~ ^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$ ]] || continue
    [[ -d $dir && -f $dir/config.toml && ! -L $dir/config.toml ]] || continue
    [[ $(realpath "$dir") == "$dir" && $(stat -c %u:%a "$dir") == "$(id -u):700" ]] || continue
    [[ $(cat "$dir/config.toml") == 'cli_auth_credentials_store = "file"' ]] || continue
    homes+=("$dir")
  done
  if (( ${#homes[@]} > 1 )); then echo "Hay varios intentos. Cancélalos y vuelve a empezar."; exit 1; fi
  if (( ${#homes[@]} == 1 )); then
    dir=${homes[0]}
    [[ ! -e $dir/auth.json && ! -L $dir/auth.json ]] || exit 1
    echo "Abre solo el enlace de OpenAI de esta terminal en el PC con el túnel 1455. No lo compartas."
    cd "$dir"
    env -i HOME="$HOME" USER="$USER" PATH="$runtime/node_modules/.bin:$PATH" LANG=C.UTF-8 \
      CODEX_HOME="$dir" BROWSER=true "$cli" login
    echo "Vuelve al panel sin recargar. Paperclip comprobará la suscripción."
    exit 0
  fi
  sleep 1
done
echo "No se detectó un nuevo intento local de OpenAI en tres minutos."
exit 1
