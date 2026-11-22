# Dotfiles powered by nix


Fork of [kickstart.nix](https://github.com/ALT-F4-LLC/kickstart.nix) and heavily inspired by
[ALT-F4's dotfiles](https://github.com/ALT-F4-LLC/dotfiles-nixos)

## Licensing

No blanket license is granted for original additions to this repository.
The Apache 2.0 license is retained in
[`LICENSES/kickstart-apache-2.0.txt`](LICENSES/kickstart-apache-2.0.txt) for code
inherited from kickstart.nix. Third-party code remains subject to its authors'
licenses or permissions; attribution alone does not grant permission to reuse it.
Previously published Apache-licensed versions remain available under that license.

Right now only have macos working on current computer, have to figure out more for work, etc

## First steps
- re-map `caps lock` to `control`
    - system settings -> keyboard -> keyboard shortcuts -> modifier keys
- Put sound and bluetooth in top bar
    - `control center`, set both to `Always Show in Menu Bar`
- Turn dock on hiding mode
- Base developer tools:
```zsh
xcode-select --install
```
- Install homebrew:
```zsh
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
```

## Install with nix

**NOTE**: probably have to restart shell between a lot of the steps

### Macos
- Follow steps in [original wiki for macos here](/docs/OG_README.md)

1. Install `nixpkgs` with official script:

```bash
sh <(curl -L https://nixos.org/nix/install)
```

2. Install `nix-darwin` with official steps:

```bash
nix-build https://github.com/LnL7/nix-darwin/archive/master.tar.gz -A installer
./result/bin/darwin-installer
```

3. Answer the following with `y` to edit your default `configuration.nix` file:

```bash
Would you like to edit the default configuration.nix before starting? [y/n] y
```

4. Add the following to `configuration.nix` to enable `nix-command` and `flakes` features:

```nix
nix.settings.experimental-features = [ "nix-command" "flakes" ];
```
** NOTE** CTRL-O to save in pico

5. Answer the following with `y` to setup `<darwin>` in `nix-channel` (though it won't be used):

```bash
Would you like to manage <darwin> with nix-channel? [y/n] y
```

## Setup Terminal
- Open `Applications` folder and open `Alacritty`
    - Have to do this because of mac security  warnings
- start fish shell
```fish
/run/current-system/sw/bin/fish
```
- Link multiple programs home directory configs with:
```zsh
just stow
```

## Post nix & friends install:
- Install neovim via script below. Will require downloading latest bundle under 
`~/Downloads` from [nvim github releases](https://github.com/neovim/neovim/tags)
```zsh
./scripts/install_neovim.sh
```
- [1password ssh agent setup](https://developer.1password.com/docs/ssh/get-started/#step-3-turn-on-the-1password-ssh-agent)
- Brave
    - Add `1password`, `Dark Reader`, `vimium` extensions
    - Import bookmarks (If backup?)
    - Set defaut search to duckduckgo
    - in brave with vimium installed, add this custom keymapping:
    ```
    map gp togglePinTab
    ```
    - Sign in Github
- github cli login:
```zsh
gh auth login
```
This should work post login:
```zsh
gh auth status
```
- remove and redownload dotfiles with ssh instead of https
- `pyenv`, `tfenv`, `pkenv` version installs
- Brave
    - Add `1password`, `Dark Reader`, `vimium` extensions
    - Import bookmarks (If backup?)
    - Set defaut search to duckduckgo
    - in brave with vimium installed, add this custom keymapping:
    ```
    map gp togglePinTab
    ```
- install rust tools:
```zsh
rustup install stable
rustup component add rust-analyzer
```
- final touches with ansible for directories and running some updates on repos...
```zsh
just ansible-final-touches
```
- [Docker-desktop install](https://docs.docker.com/desktop/install/mac-install/)

## Hunk

Home Manager installs the upstream standalone Hunk release, without compiling it.
The version and SHA-256 checksums for Apple Silicon and Intel Macs are pinned in
`module/packages/hunk.nix`; Nix rejects downloads that do not match.

Apply with `just personal-laptop` (or your machine's rebuild recipe), then run
`just personal-stow` to restore the config, or `stow -R hunk` for Hunk alone.
The Fish abbreviation `hd` expands to `hunk diff`. The restored config uses jj
and the old midnight palette's current name, `github-dark-dimmed`.

To upgrade, check [the latest release](https://github.com/modem-dev/hunk/releases/latest),
then update `version` and both hashes in `module/packages/hunk.nix` from that
release's `SHA256SUMS` and rebuild. Use Nix, not `hunk update`, to upgrade.
Runtime state is not tracked.

## Zig
With installing zig via nix, I got a bunch of weird issues. Instead installing from source:
- [Download zig](http://ziglang.org/download/)
```fish
tar -xf zig-macos-aarch64-0.15.2.tar.xz
sudo mv zig-macos-aarch64-0.15.2 /usr/local/zig
sudo ln -s /usr/local/zig/zig /usr/local/bin/zig
```
- [Download zls](https://zigtools.org/zls/install/)
```fish
sudo mv ./zls /usr/local/bin/
sudo chmod +x /usr/local/bin/zls
which zls
```


