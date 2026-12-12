#!/usr/bin/env bash
set -euo pipefail
umask 077
[[ ${CODESPACES:-} == true && ${GITHUB_REPOSITORY:-} == aristmtp78-hue/paperclip ]] ||
  { echo "Abre el Codespace de aristmtp78-hue/paperclip."; exit 1; }
host="$CODESPACE_NAME-3100.${GITHUB_CODESPACES_PORT_FORWARDING_DOMAIN:-app.github.dev}"
[[ $host =~ ^[a-zA-Z0-9-]+\.app\.github\.dev$ ]] || exit 1
url="https://$host"
state=/workspaces/.paperclip-local
mkdir -p "$state"
cd "$state"
exec 9>start.lock
flock -n 9 || { echo "Arranque en curso."; exit 0; }

if ! node -e 'const [a,b]=process.versions.node.split(".").map(Number);process.exit(a>24||a===24&&b>=11?0:1)' 2>/dev/null; then
  source "${NVM_DIR:-/usr/local/share/nvm}/nvm.sh"
  nvm install 24
fi
runtime="$state/runtime-2026.1207.0-0.177.1"
mkdir -p "$runtime"
export PATH="$runtime/node_modules/.bin:$PATH"
if [[ ! -f $runtime/installed ]]; then
  npm install --prefix "$runtime" --no-audit --no-fund paperclipai@2026.1207.0 @openai/codex@0.177.1
  codex --version
  touch "$runtime/installed"
fi

# The Codespaces tunnel can rewrite the browser Origin to its local endpoint.
# Match Paperclip's board mutation policy and keep Better Auth CSRF checks on.
origins="$url,http://localhost:3100,http://127.0.0.1:3100"
# Keep tokens, API keys and external database settings out of the server.
clean=(env -i HOME="$HOME" USER="$USER" PATH="$PATH" LANG=C.UTF-8
  PAPERCLIP_HOME="$state/data" PAPERCLIP_ALLOWED_HOSTNAMES="$host"
  PAPERCLIP_AUTH_BASE_URL_MODE=explicit BETTER_AUTH_TRUSTED_ORIGINS="$origins"
  PAPERCLIP_PUBLIC_URL="$url" HOST=127.0.0.1 PORT=3100
  HEARTBEAT_SCHEDULER_ENABLED=false PAPERCLIP_DEPLOYMENT_MODE=authenticated PAPERCLIP_AUTH_PUBLIC_BASE_URL="$url")
ready() {
  curl -fsS --max-time 3 -H "Host: $host" http://127.0.0.1:3100/api/health 2>/dev/null |
    node -e 'try {process.exit(JSON.parse(require("fs").readFileSync(0)).status==="ok"?0:1)} catch {process.exit(1)}'
}
# Trigger automatic forwarding with a harmless listener on existing Codespaces.
if ! ready; then
  node -e 'require("http").createServer((_,r)=>r.end("Starting")).listen(3100,"127.0.0.1")' 9>&- &
  probe=$!
  echo "Preparando el reenvío de http://localhost:3100 …"
  trap 'kill "$probe" 2>/dev/null || true' EXIT
  sleep 2
  kill -0 "$probe" || exit 1
fi
if ! gh codespace ports visibility 3100:private -c "$CODESPACE_NAME" 2>/dev/null; then
  # The built-in repository token may lack codespace scope.
  private=false
  for i in {1..15}; do
    redirect=$(curl -q -sS --max-time 5 -o /dev/null -w '%{redirect_url}' "$url/" || true)
    case "$redirect" in
      https://github.dev/pf-signin*|https://github.com/login*|https://github.com/codespaces/auth/*|https://*.github.dev/auth/*|https://*.github.dev/signin/*)
        private=true; break ;;
    esac
    sleep 2
  done
  $private || { echo "No se confirmó la privacidad. En Puertos, marca 3100 como privado y vuelve a ejecutar."; exit 1; }
fi
health() {
  curl -fsS --max-time 5 -H "Host: $host" http://127.0.0.1:3100/api/health |
    node -pe 'JSON.parse(require("fs").readFileSync(0))[process.argv[1]]' "$1"
}
# Only restart the previous launcher in this private state directory.
restart=false
claim_status() {
  claim=$(grep -Eo '/board-claim/[a-f0-9]{48}\?code=[a-f0-9]{24}' server.log | head -1 || true)
  status=none
  if [[ -n $claim ]]; then
    status=$(printf 'url = "http://127.0.0.1:3100/api%s"\n' "$claim" |
      curl -q -fs --max-time 5 --config - |
      node -pe 'JSON.parse(require("fs").readFileSync(0)).status' 2>/dev/null) || status=unknown
  fi
}
status=none
if [[ -z ${probe:-} ]]; then claim_status; fi
if [[ -z ${probe:-} && ( $(health deploymentMode) == local_trusted ||
      $status == expired || $(cat auth-origins 2>/dev/null || true) != "$origins" ) ]]; then
  for proc in /proc/[0-9]*; do
    [[ $(readlink "$proc/cwd" || true) == "$state" ]] || continue
    mapfile -d '' -t args < "$proc/cmdline" || continue
    [[ ${args[1]:-} == "$runtime/node_modules/.bin/paperclipai" &&
       ${args[2]:-} == onboard && ${args[3]:-} == --yes ]] || continue
    kill -TERM "${proc##*/}"
    for i in {1..60}; do
      [[ -d $proc && $(ps -p "${proc##*/}" -o stat=) != Z* ]] || break
      sleep 1
    done
    [[ ! -d $proc || $(ps -p "${proc##*/}" -o stat=) == Z* ]] || { echo "Paperclip sigue cerrándose."; exit 1; }
    restart=true
    break
  done
  $restart || { echo "Reinicia este Codespace y ejecuta de nuevo el comando."; exit 1; }
fi
if [[ -n ${probe:-} ]]; then
  kill "$probe"
  wait "$probe" || true
  trap - EXIT
  restart=true
fi
if $restart; then
  nohup "${clean[@]}" paperclipai onboard --yes >server.log 2>&1 </dev/null 9>&- &
  pid=$!
  for i in {1..180}; do
    ready && break
    kill -0 "$pid" 2>/dev/null || break
    sleep 1
  done
  ready || { echo "Revisa $state/server.log en privado."; exit 1; }
fi
[[ $(health deploymentMode) == authenticated ]] || exit 1
if $restart; then
  printf '%s\n' "$origins" >auth-origins
fi
config="$state/data/instances/default/config.json"
node - "$config" "$url" <<'JS'
const fs = require("node:fs");
const [file,url] = process.argv.slice(2);
const cfg = JSON.parse(fs.readFileSync(file));
if (cfg.server.deploymentMode !== "authenticated") {
  cfg.server.deploymentMode = "authenticated";
  Object.assign(cfg.auth, {baseUrlMode:"explicit", publicBaseUrl:url});
  fs.writeFileSync(file+".new", JSON.stringify(cfg,null,2)+"\n", {mode:0o600});
  fs.renameSync(file+".new", file);
}
JS
if [[ ${1:-} != --background && -t 1 ]]; then
  if [[ $(health bootstrapStatus) == bootstrap_pending ]]; then
    "${clean[@]}" paperclipai auth bootstrap-ceo --base-url "$url"
  else
    # Never put the claim code in lifecycle output or command arguments.
    claim_status
    if [[ $status == available ]]; then
      echo "Enlace privado de un solo uso. No lo compartas ni envíes capturas."
      echo "$url$claim"
      echo "Sign in / Create account → Claim ownership"
    else
      echo "Panel privado: $url"
    fi
  fi
else
  echo "Panel privado: $url"
fi
exec 9>&-
chatgpt() { "${clean[@]}" codex login status 2>&1 | grep -qi 'logged in using chatgpt'; }
if ! chatgpt && [[ -t 0 ]]; then
  case ${1:-} in
    --pc)
      echo "Abre el enlace de Codex en el PC que reenvía localhost:1455. No compartas la URL."
      "${clean[@]}" codex login || echo "Inicio de sesión incompleto. El panel sigue disponible."
      ;;
    --codex)
      echo "Autoriza Codex con ChatGPT. No compartas el código."
      "${clean[@]}" codex login --device-auth || true
      ;;
  esac
fi
if chatgpt; then
  echo "Codex conectado con ChatGPT. Selecciona Codex local en Paperclip."
else
  echo "Codex pendiente (opcional). El panel funciona sin Codex."
fi
