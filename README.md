# dotfiles

Manage with [Nix](https://nixos.org), [home-manager](https://github.com/nix-community/home-manager), [nix-darwin](https://github.com/LnL7/nix-darwin).

![](./images/darwin-screenshot.png)

## Devices

| Device | Hostname | OS | System |
|  --    |   --     | -- |  --    |
| M3 MacBook Air 13" | marisa | macOS 15.2 (Sequoia) | aarch64-darwin |

## Keyboards

- [Cornix](./keyboards/cornix/)

## Setup

Install Nix via [DeterminateSystems/nix-installer](https://github.com/DeterminateSystems/nix-installer).

```sh
curl --proto '=https' --tlsv1.2 -sSf -L https://install.determinate.systems/nix | \
  sh -s -- install
```

then, run `sudo nix run nix-darwin -- switch --flake .#{hostname}`.
home-manager runs as a nix-darwin module, so this also applies the user configuration.

## Usage

Day-to-day operations go through [nh](https://github.com/nix-community/nh).
`programs.nh.flake` points `NH_FLAKE` at this repository, so these work from any directory.
nh shows a diff of what changes before it activates, and asks for sudo only for activation.

### Switch

Applies both nix-darwin and home-manager (zsh abbreviation: `sw`).

```sh
nh darwin switch -H marisa --ask --diff always
```

### Upgrade

Updates all flake inputs, then switches (zsh abbreviation: `up`).

```sh
nh darwin switch -H marisa -u --ask --diff always
```

### Neovim × Claude Code

How Claude Code in a herdr pane follows edits into Neovim, leaves review comments there, and how `ctrl+h/j/k/l` crosses Neovim windows and herdr panes: [docs/agent-editor-integration.md](./docs/agent-editor-integration.md).

### Nixvim (trial)

A Nixvim port of the Neovim config, runnable next to the regular `nvim`: `nix run .#nixvim`. See [nixvim/README.md](./nixvim/README.md).

### Garbage collection

`programs.nh.clean` runs `nh clean all` periodically. To run it by hand:

```sh
nh clean all --keep-since 14d --keep 3
```
