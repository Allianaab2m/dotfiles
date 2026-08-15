# dotfiles

Manage with [Nix](https://nixos.org), [home-manager](https://github.com/nix-community/home-manager), [nix-darwin](https://github.com/LnL7/nix-darwin).

![](./images/darwin-screenshot.png)

## Devices

| Device | Hostname | OS | System |
|  --    |   --     | -- |  --    |
| M3 MacBook Air 13" | marisa | macOS 15.2 (Sequoia) | aarch64-darwin |

## Setup

Install Nix via [DeterminateSystems/nix-installer](https://github.com/DeterminateSystems/nix-installer).

```sh
curl --proto '=https' --tlsv1.2 -sSf -L https://install.determinate.systems/nix | \
  sh -s -- install
```

then, run `sudo nix run nix-darwin -- switch --flake .#{hostname}`.
home-manager runs as a nix-darwin module, so this also applies the user configuration.

## Usage

See also: [Taskfile.yaml](https://github.com/Allianaab2m/dotfiles/blob/main/Taskfile.yaml)

### Upgrade

Runs `nix flake update` and `darwin-rebuild switch`

```sh
task up
```

### Update

```sh
task update
```

### Garbage collection

```sh
task gc
```

### Switch

Applies both nix-darwin and home-manager.

```sh
task sw
```

