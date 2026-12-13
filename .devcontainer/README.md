# Paperclip en Codespaces

Usa el Codespace personal existente de este repositorio. Antes de reanudarlo, comprueba que GitHub bloquee el gasto adicional de Codespaces. El cómputo y el almacenamiento consumen cuota, incluso el almacenamiento de un Codespace detenido. El script no modifica la facturación.

Desde la raíz de master, ejecuta una vez en la terminal integrada

```bash
git pull --ff-only && bash pc
```

El primer arranque instala la distribución oficial de npm y Codex CLI. Puede tardar varios minutos y requiere varios GB libres. Abre el enlace HTTPS que imprime el script en Chrome con tu cuenta de GitHub. Guarda ese enlace en favoritos. El panel puede usarse sin Codex. Para conectar ChatGPT cuando tengas habilitado el acceso por dispositivo, ejecuta `bash pc --codex` y autoriza el dispositivo desde el enlace de Codex. Nunca compartas el código. En el panel elige Codex local (codex_local), sin claves API. No actives compras de créditos. El inicio de sesión no garantiza cuota disponible.

Para volver a arrancar usa `bash pc`. Los contenedores creados con esta configuración también arrancan al conectarse. No hace falta reconstruir el actual. Detén el Codespace al terminar.

El modo authenticated exige una sesión de Paperclip además del acceso privado de GitHub. El túnel puede impedir que Paperclip identifique al administrador local. El script reinicia la instancia anterior con la misma base de datos y muestra en la terminal interactiva un enlace privado de un solo uso. Abre ese enlace, elige **Sign in / Create account**, crea tu cuenta local y pulsa **Claim ownership**. Para una base nueva se usa la invitación inicial de administrador. Si el enlace caduca, ejecuta `bash pc` para renovar el acceso. Nunca compartas el enlace, el registro ni capturas que los incluyan.

No compartas el Codespace ni cambies la visibilidad del puerto. Si falla la comprobación, revisa en Puertos que 3100 esté reenviado como privado. No reenvíes PostgreSQL. Los datos, secretos locales y registros quedan en /workspaces/.paperclip-local fuera del repositorio. Se pierden al eliminar el Codespace. El inicio desactiva el programador de heartbeats y excluye las claves API del entorno del servidor.

[Paperclip](../README.md) · [Adaptador Codex](../docs/adapters/codex-local.md) · [Acceso con ChatGPT](https://developers.openai.com/codex/auth/) · [Puertos de GitHub](https://docs.github.com/en/codespaces/developing-in-a-codespace/forwarding-ports-in-your-codespace)

## Acceso desde un PC sin código de dispositivo

El navegador del PC debe poder devolver la autorización al puerto local 1455 del Codespace. Con GitHub CLI autenticada en el PC, el Codespace existente activo y SSH disponible, ejecuta este comando en una terminal **del PC**. Selecciona el Codespace de Paperclip si GitHub lo solicita. Comprueba antes que el uso esté dentro de la cuota gratuita.

```sh
gh codespace ssh -R aristmtp78-hue/paperclip -- -t -o ExitOnForwardFailure=yes -L 1455:127.0.0.1:1455 "cd /workspaces/paperclip && git pull --ff-only && bash pc --pc"
```

Si prefieres la terminal web del Codespace, deja `gh codespace ports forward 1455:1455 -R aristmtp78-hue/paperclip` abierto en el PC y ejecuta `git pull --ff-only && bash pc --pc` en la terminal web. Con VS Code de escritorio conectado al Codespace también puedes reenviar 1455 a localhost:1455 desde Puertos. Mantén el puerto privado y cierra el reenvío al terminar.

Abre la URL de OpenAI en el navegador del mismo PC y elige tu cuenta de ChatGPT. La terminal verifica el método de inicio de sesión sin enviar tareas a modelos. Nunca compartas las URL de autenticación o de retorno. El panel sigue en el puerto privado 3100. Usa el enlace de activación de Paperclip si se muestra.

### Vincular la suscripción al asistente de Paperclip

El acceso general de Codex CLI y el acceso de la organización son independientes. En un Codespace personal sin otros usuarios conectados, mantén abierto el túnel local 1455. Con el asistente en OpenAI Subscription, ejecuta `bash pc --conectar` en la terminal del Codespace. Pulsa una vez **Start sign-in again** en Paperclip durante los siguientes tres minutos. Abre el enlace de la terminal en tu PC. Ignora el código del panel y vuelve a Paperclip tras autorizar. Paperclip verifica y guarda la suscripción con los permisos de la conexión seleccionada. No compartas códigos, capturas ni enlaces de autorización.
