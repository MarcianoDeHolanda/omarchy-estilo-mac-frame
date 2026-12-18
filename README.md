# Estilo Mac Frame

Rounded screen corners connected to the top bar in Estilo Mac.

## Install

Requires Omarchy 4.6.1 or newer. Tested against Omarchy 4.6.1.

```sh
omarchy plugin add https://github.com/MarcianoDeHolanda/omarchy-estilo-mac-frame.git --enable
```

## Usage

Install and activate [Estilo Mac](https://github.com/MarcianoDeHolanda/omarchy-estilo-mac-theme), then set the bar to **Top** and its background to **Opaque** or **Glassy**. The frame follows the bar's tint and hides when switching away from Estilo Mac.

For blur behind the Glassy frame, add this rule to your user Hyprland Lua configuration, then reload Hyprland. Remove the rule to undo the blur setting.

```lua
hl.layer_rule({
  match = { namespace = "^estilo-mac-marco$" },
  no_anim = true,
  blur = true,
  xray = true,
  ignore_alpha = 0.3,
})
```

## Disable or remove

```sh
omarchy plugin disable notta.estilo-mac-esquinas
# Or uninstall it
omarchy plugin remove notta.estilo-mac-esquinas
```

[Estilo Mac theme](https://github.com/MarcianoDeHolanda/omarchy-estilo-mac-theme) · [MIT License](LICENSE)
