# Discord Phoenix (Nix)

Flake para ejecutar [Discord Phoenix](https://github.com/RoxasYTB/project-phoenix) en Linux x86_64 con el binario oficial del release, usando un **perfil efímero** por defecto.

> Proyecto no oficial. No está afiliado ni respaldado por Discord Inc. Usar clientes de terceros puede violar los Términos de Servicio de Discord; usalo bajo tu responsabilidad.

## Requisitos

- Nix con flakes habilitados.
- Linux x86_64 con Wayland o X11.
- Drivers gráficos funcionando (Vulkan o OpenGL; en NixOS, `hardware.graphics.enable = true`).

## Uso

Directo desde GitHub:

```bash
nix run github:sircam-html/discord-phoenix
```

O clonando el repo:

```bash
git clone https://github.com/sircam-html/discord-phoenix
cd discord-phoenix
nix run .
```

## Modo efímero

Por defecto, cada ejecución:

- crea un perfil temporal nuevo,
- guarda ahí configuración y caché,
- lo borra al cerrar la app,
- no escribe el token en el keyring del sistema (la sesión dura solo mientras la app está abierta).

Variables opcionales:

```bash
# Perfil y keyring persistentes, como una instalación normal
PHOENIX_EPHEMERAL=0 nix run .

# Usar un directorio aislado propio (no se borra automáticamente)
PHOENIX_DATA_DIR=/tmp/mi-phoenix nix run .
```

## Instalar el lanzador

```bash
nix profile install github:sircam-html/discord-phoenix
```

Esto agrega el comando `discord-phoenix` y la entrada de escritorio al perfil de Nix. Las ejecuciones siguen siendo efímeras salvo que uses `PHOENIX_EPHEMERAL=0`.

## Actualizar Discord Phoenix

La versión está fijada en `flake.nix` (`version` y `srcHash`). Para actualizarla, cambiá ambos valores con el hash del nuevo tarball.

Para actualizar solo nixpkgs:

```bash
nix flake update
```

## Estado

Probado en NixOS con Wayland y una NVIDIA RTX 3070 (Vulkan). El paquete es solo para `x86_64-linux` porque usa el binario precompilado del release.
