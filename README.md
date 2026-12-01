# Lymei's NixOS dotfiles

A single-host NixOS flake running a Hyprland desktop: Zen browser, waybar,
wofi, mako, kitty, hyprpaper, neovim (LazyVim). Everything — including the
color theme — comes from this repo; `~/.config` is generated or symlinked,
never hand-edited.

This file is written for humans first; the same rules apply to AI agents
working in the repo.

![desktop](assets/desktop.jpg)

## Quick start

```bash
nixs   # shell alias: sudo nixos-rebuild switch --flake ~/nixos-dotfiles#nixos
```

Reboot or reload the relevant app after certain changes — see the cheatsheet
at the bottom.

## The one rule: nix-first

Anything Home Manager or NixOS can express declaratively **must** be
declarative. No config file + symlink for something an HM module already
covers (`programs.*`, `services.*`, `gtk.*`, `xdg.*` …). External config
files under `config/` are reserved for extreme cases where nix cannot drive
the app — today exactly four:

| file                                      | why it can't be nix                          |
| ----------------------------------------- | -------------------------------------------- |
| `config/hypr/hyprland.lua`                | hyprland lua config, chosen deliberately     |
| `config/fastfetch/`                       | fastfetch has no HM module                   |
| `config/nvim/`                            | LazyVim owns its config tree                 |
| `config/hypr/{hyprpaper.conf,colors.lua}` | read by the hyprland.lua / hyprpaper runtime |

If you ever want to add a new file under `config/`, justify it in a comment
right there.

## Repo layout

| path                | role                                                                                                                                                                                                              |
| ------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `flake.nix`         | inputs pinned to `nixpkgs/26.05` + home-manager `release-26.05`; wires everything. `backupFileExtension = "backup"`.                                                                                              |
| `configuration.nix` | system: boot/NVIDIA, pipewire, `environment.systemPackages` = **session-critical software** (git, neovim, kitty, waybar, hyprpaper, wofi, mako, grim/slurp/wl-clipboard, …), fonts (`nerd-fonts.jetbrains-mono`). |
| `home.nix`          | per-user **behavior**: enable flags, HM module config, `home.packages` = **user-specific software only** (fastfetch, zed, discord, steam, dev tools …), the `config/` symlinks. Contains zero color literals.     |
| `theme.nix`         | per-user **colors**: the one palette, plus gtk css, kitty ANSI, waybar style, wofi style, mako colors, cursor.                                                                                                    |
| `config/`           | the four exceptions above, symlinked wholesale into `~/.config`.                                                                                                                                                  |

## Theming: one palette, gruvbox

`theme.nix` is the single source of truth: **gruvbox dark (hard)** with
orange as the primary accent (gruvbox defaults to yellow; orange matches the
warm fresco wallpapers). Every surface is expressed through roles:

| role                                                      | hex                       | used for                                     |
| --------------------------------------------------------- | ------------------------- | -------------------------------------------- |
| `bg`                                                      | `#1d2021`                 | waybar, wofi, kitty, notifications base      |
| `surface` / `surfaceAlt`                                  | `#282828` / `#3c3836`     | raised panels (gtk views, popovers)          |
| `border`                                                  | `#504945`                 | frames, inactive borders                     |
| `fg` / `fgBright`                                         | `#ebdbb2` / `#fbf1c7`     | text                                         |
| `muted`                                                   | `#a89984`                 | secondary text                               |
| `accent`                                                  | `#fe8019`                 | active things: ws indicator, borders, cursor |
| `accentDim`                                               | `#665c54`                 | selections/fills (gruvbox visual bg)         |
| `red`/`green`/`yellow`/`blue`/`purple`/`cyan` + `*Bright` | gruvbox dark/bright pairs | ANSI + semantic (urgent = `red`)             |

`theme.nix` derives everything else — `rgba(...)` alpha variants (`barBg`,
`wofiBg`, …) via a hex→rgb helper — so no other file may hardcode an rgb
triple. The palette is also exported as `options.theme.colors` so any other
module can read it instead of duplicating a hex.

**Split rule:** in every themed module, `home.nix` holds behavior/geometry
and `theme.nix` holds every color line. Follow it when adding apps.

## Where the palette reaches you

Automatically on `nixs`: gtk (adw-gtk3-dark + extra css), qt, kitty
(including the full ANSI 0–15 mapped onto gruvbox), waybar, wofi, mako,
cursor theme, hyprland cursor.

Hand-mirrored (nix can't write into the repo at build time — **update these
when you change the palette**):

1. `config/hypr/colors.lua` — the 3 window-border colors
   (`hyprland.lua` loads it via `pcall(dofile, …)`, with a fallback table
   baked into `hyprland.lua` — update both).
2. `config/fastfetch/config.jsonc` — colors appear as ANSI truecolor
   sequences: hex `RRGGBB` → `38;2;RR;GG;BB`.
3. `config/fastfetch/bunny.txt` — the logo art carries `38;2;…` codes;
   remap the codes with find/replace, never touch the glyphs.
4. nvim uses `gruvbox.nvim` with `contrast = "hard"` (`config/nvim/lua/
plugins/colorscheme.lua`) — gruvbox's own accents, intentionally close
   to the desktop.

## Rules learned the hard way

- **Whole-directory symlinks only.** Switching a `home.file` dir-link to
  per-file links (or generating a path _inside_ a linked dir) made HM create
  the new links through the stale dir-symlink chain — which resolved into
  the repo: repo files became self-referencing store links and originals got
  moved to `*.backup`. Delete the old symlink before the first rebuild that
  changes a link layout.
- `backupFileExtension = "backup"`: if you see `config/**/*.backup` or
  typechanged files in `git status`, that incident happened again — restore
  from git, don't commit backups.
- **HM 26.05 renamed modules** — e.g. `programs.mako` → `services.mako`
  (removed, not deprecated). When an option "does not exist", grep the
  pinned module source: `nix flake metadata home-manager` → its store path.
- mako option names are exact: `background-color` (not `background`);
  mako 1.11's `makoctl` has no `quit`/`stop` — stop it with
  `kill $(pgrep mako)`.
- **Package ownership split:** anything the session needs to come up and be
  usable is declared once in `environment.systemPackages` (configuration.nix);
  user-specific apps/tools go in `home.packages` (home.nix); never list the
  same package in both lists. Note that enabling an HM program module
  (`programs.kitty/waybar/wofi`, `services.mako`) installs that module's
  `package` option by default — per the manual, `nullable = true` only permits
  `package = null`, the default is still `pkgs.<name>` — so those programs
  appear in the user profile too; configuration.nix is the authoritative
  declaration. (mako's HM module has no service unit; the daemon is started by
  the user unit shipped with the system package, HM writes `mako/config` and
  runs `makoctl reload` on change.)
- hyprpaper is autostarted from `hyprland.lua` and reads
  `config/hypr/hyprpaper.conf` (DP-1/DP-2 wallpaper paths live there).
- `utatte` (the bar's media/scripts helper) comes from a github input; set
  `srcDir` in `home.nix` to dev against a local checkout.

## How to…

- **Change a color:** edit its role in `c` (theme.nix) → `nixs` → sync the
  four hand-mirrored files above.
- **Add a color role:** add it to `c` with a comment; never inline hexes in
  surface sections.
- **Theme a new app:** find its HM module; enable/behavior in `home.nix`,
  colors in `theme.nix` using `c`.
- **Inspect what nix generates:**
  `nix eval --raw ".#nixosConfigurations.nixos.config.home-manager.users.lymei.xdg.configFile.\"mako/config\".text"`
  (same for `programs.waybar.style`, `gtk.gtk3.extraCss`, …).
- **Format nix:** `alejandra theme.nix home.nix configuration.nix`.

## Live-reload cheatsheet

| change                                         | takes effect                                                    |
| ---------------------------------------------- | --------------------------------------------------------------- |
| `home.nix` / `theme.nix` / `configuration.nix` | `nixs`                                                          |
| `hyprland.lua`, `colors.lua`                   | `hyprctl reload` (live via symlink)                             |
| waybar                                         | restart waybar (`waybar &`)                                     |
| mako colors                                    | `nixs` then `kill $(pgrep mako) && systemctl --user start mako` |
| nvim plugins/colors                            | `:Lazy sync`                                                    |
| wallpapers                                     | edit `config/hypr/hyprpaper.conf`, restart hyprpaper            |

## Notes for AI agents

- Respect nix-first above; a PR adding a raw config file for something an HM
  module covers is wrong by construction.
- All colors flow from `theme.nix`'s `c`; if you change it, also update the
  four hand-mirrored files (they are not regenerated by nix).
- Do not run `git restore`/checkout inside `config/` without checking for
  uncommitted user edits; do not add symlinks or generated paths to git.
- Verify changes with `nix eval` against the system config; do not run
  `nixos-rebuild` unprompted.
