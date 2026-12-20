# xmonad

My [XMonad](https://xmonad.org) configuration, with `xmonadctl`, a small
tool that sends commands to a running XMonad.

## Building

On Arch Linux, with `ghc`, `xmonad` and `xmonad-contrib` installed:

```sh
./build
```

It compiles `xmonad.hs` (with the modules in `lib/`) and installs
`xmonadctl` into `~/.local/bin`; its exit status says whether both
compiled, and `notify-send` reports it on the desktop. `xmonad --recompile`
runs it too, giving it the path for XMonad's binary.

## Layout of the code

| File | What it holds |
| ---- | ------------- |
| `xmonad.hs` | The configuration itself: events, startup, window rules, the status bar |
| `xmonadctl.hs` | The client that sends commands to a running XMonad |
| `lib/User/Bindings.hs` | Every key: one tree, `allBindings` |
| `lib/User/Keys.hs` | What that tree becomes: XMonad's keys, their hints, the menu |
| `lib/User/Tree.hs` | The menu's look and its own keys |
| `lib/User/Layouts.hs` | The layouts, and their icons |
| `lib/User/Workspaces.hs` | The workspaces, full screen |
| `lib/User/Scratchpads.hs` | The scratch pads: windows a key shows and hides |
| `lib/User/Windows.hs` | Focusing, moving and sizing windows |
| `lib/User/Theme.hs` | Colours and fonts |
| `lib/User/Terminal.hs` | Starting programs in a terminal |
| `lib/User/Spawn.hs` | Starting a program, with a notice if it's missing |
| The rest of `lib/User/` | What the keys do, by subject: `Apps`, `Hardware`, `Search`, ... |

## Keys

Super is the modifier. Three keys show all the others:

- `Super+;` opens them as a menu
- `Super+Shift+;` searches them, and runs the one chosen
- `Super+Ctrl+;` shows them as a PDF

The first key says what to do (`Super+O` open, `Super+N` new, `Super+S`
search), or what it's about (`Super+W` workspace, `Super+Shift+W` window,
`Super+Q` session, `Super+A` hardware, `Super+X` system). Under Open, an entry
is named for the thing it shows; a program's name is for where there are
several to choose from. Any other program opens by name with `Super+P`.

To add a key, add its action to the module for its subject, and to that
module's export list:

```haskell
openInkscape :: X ()
openInkscape = spawnChecked "inkscape"
```

Then add a line to `allBindings`, in the group it belongs to:

```haskell
, Action 0 xK_i "Inkscape" openInkscape
```

The menu, the search and the PDF follow from that line. `Super+Q R` rebuilds
and restarts; if the build fails, the running XMonad stays as it is. A key
used twice at one level is reported when XMonad starts.

## What the keys need

This is a personal configuration: many keys run programs, or scripts of my
own that aren't in this repository. Without one, its key does nothing, or
says the command wasn't found; the rest still works.

- The desktop: `st`, `dmenu`, `xmobar`, `picom`, `dunst`, `xdotool`
- Showing the keys: `pandoc`, `typst` and `zathura` for the PDF, and my
  `pick` (a `dmenu` wrapper) for the search
- My scripts: `backup-status`, `bookmark-add`, `bookmark-open`, `brightness`,
  `browser-open`, `calculator-open`, `dotfile-edit`, `dotfile-stage`,
  `emoji-pick`, `key-wait`, `man-open`, `package-install`, `pass-pick`,
  `presenting`, `process-kill`, `provision`, `reminder-set`, `repo-shell`,
  `repo-tig`, `scratch-open`, `script-edit`, `script-new`, `session-open`,
  `site-search`, `slip`, `task-add`, `task-find`, `tldr-open`, `touchpad`,
  `volume`, `vpn`, `wiki-open`, `word-define`, `word-synonyms`
- Suspend, restart and power off: `systemctl`

## Colours and fonts

The colours come from `~/.Xresources` when XMonad starts (`lib/User/Theme.hs`),
with fallbacks for when it's missing, so this repository holds no theme of
its own. On my machines, `~/.Xresources` and the status bar's (xmobar's)
configuration, `~/.config/xmobar/xmobarrc`, are written by my host
provisioning, from one palette.

## Layout icons

`assets/` holds the status bar's layout icons, as X bitmaps (`.xbm`),
each named after its layout in lower case (`lib/User/Layouts.hs`). xmobar
finds them through its `iconRoot` setting.

## Licence

MIT: see `LICENSE`. `xmonadctl.hs` is from [xmonad-contrib], under its BSD
licence: see `LICENSE.xmonad-contrib`.

[xmonad-contrib]: https://github.com/xmonad/xmonad-contrib
