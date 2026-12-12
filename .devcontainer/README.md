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
