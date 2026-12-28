# Ripxonix
Ripxorip's NixOS &amp; Home Manager Configurations

``````make
#################################################################################
#
#               88                                               88
#               ""                                               ""
#
#    8b,dPPYba, 88 8b,dPPYba, 8b,     ,d8 ,adPPYba,  8b,dPPYba,  88 8b,     ,d8
#    88P'   "Y8 88 88P'    "8a `Y8, ,8P' a8"     "8a 88P'   `"8a 88  `Y8, ,8P'
#    88         88 88       d8   )888(   8b       d8 88       88 88    )888(
#    88         88 88b,   ,a8" ,d8" "8b, "8a,   ,a8" 88       88 88  ,d8" "8b,
#    88         88 88`YbbdP"' 8P'     `Y8 `"YbbdP"'  88       88 88 8P'     `Y8
#                  88
#                  88
#
#################################################################################
``````

## Usage ⚒️
### Build the ISO 💿
`make iso`

### Rebuild the OS
`make os`, or `sudo nixos-rebuild switch --flake .#krkindwork`

### Build home manager
`make home`, or `home-manager switch --flake .#kristian@krkindwork`

### Both
`make all`

More in [NIXOS.md](NIXOS.md).

## Layers 🧱
Config is stacked in three layers, from shared to specific. Each adds to
the one before it. Separate files build the system (`nixos/`) and the user
(`home-manager/`):

| Layer | Applies to | in `nixos/` | in `home-manager/` |
|---|---|---|---|
| 1&nbsp;shared | every host, or every host that opts in | `default.nix`<br>`_mixins/` (not `users/`) | `default.nix`<br>`_mixins/console/`<br>`_mixins/desktop/` |
| 2&nbsp;user | one user, on every host | `_mixins/users/<username>/` | `_mixins/users/<username>/default.nix` |
| 3&nbsp;host | one host | `<hostname>/` | `_mixins/users/<username>/hosts/<hostname>.nix`, if it exists |

## Structure 🗂️
Each entry shows its layer from the table above in brackets.

```
flake.nix                    # hosts, users and their desktop
Makefile                     # make os / home / all / iso / vm
nixos/
  default.nix                # [layer 1] base for every host; imports the rest
  <hostname>/                # [layer 3] one per host: hardware, host packages
  _mixins/
    desktop/                 # [layer 1] gnome / plasma / xfce, if desktop is set
    services/                # [layer 1] openssh, avahi, tailscale, syncthing, …
    users/<username>/        # [layer 2] system user account and its groups
    virt/                    # [layer 1] opt-in, imported by hosts that want it
    streaming/               # [layer 1] opt-in, imported by hosts that want it
home-manager/
  default.nix                # [layer 1] base for every user; imports the rest
  _mixins/
    console/                 # [layer 1] shell and CLI tools, on every host
      default.nix            # CLI packages
      zsh.nix
      tmux.nix
      git.nix
      nvim/
    desktop/                 # [layer 1] only on hosts with a desktop
      default.nix            # desktop apps (Element, Obsidian), kitty
      gnome.nix              # settings per desktop
      plasma.nix
      xfce.nix
    users/<username>/
      default.nix            # [layer 2] this user on every host
      hosts/<hostname>.nix   # [layer 3] this user on one host
pkgs/                        # own packages, exported through overlays
overlays/                    # additions, modifications, unstable.*
secrets/                     # agenix-encrypted secrets
scripts/                     # bootstrap helpers
```

## Where does a new program go? 📦
- Hardware, drivers or services on one host (layer 3): `nixos/<hostname>/default.nix`.
- A personal app on one host (layer 3): `home-manager/_mixins/users/<username>/hosts/<hostname>.nix`.
- A CLI tool for every host (layer 1): `home-manager/_mixins/console/default.nix`.
- A desktop app for every desktop host (layer 1): `home-manager/_mixins/desktop/default.nix`.

## Inspirations 🖋️
- Wimpy https://github.com/wimpysworld/nix-config
- Misterio77 https://github.com/Misterio77/nix-starter-configs
