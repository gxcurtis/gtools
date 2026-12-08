# Kitty Terminal - Default Keyboard Shortcuts

## Terminology

- **OS Window:** A separate desktop application window.
- **Tab:** A collection of terminal panes.
- **Window:** An individual terminal pane within a tab.
- **Layout:** The arrangement of panes within a tab.
- **kitty_mod:** The default keyboard modifier (`Ctrl+Shift`).

## Window and Pane Management

| Shortcut | Action |
|---|---|
| `Ctrl+Shift+Enter` | Create pane |
| `Ctrl+Shift+N` | Create OS window |
| `Ctrl+Shift+W` | Close pane |
| `Ctrl+Shift+]` | Focus next pane |
| `Ctrl+Shift+[` | Focus previous pane |
| `Ctrl+Shift+1-9` | Focus panes 1-9 |
| `Ctrl+Shift+0` | Focus tenth pane |
| `Ctrl+Shift+F` | Move pane forward |
| `Ctrl+Shift+B` | Move pane backward |
| `Ctrl+Shift+` | Move pane to top |
| `Ctrl+Shift+R` | Enter pane resize mode |
| `Ctrl+Shift+F7` | Visually select pane |
| `Ctrl+Shift+F8` | Visually swap panes |

## Tab Management

| Shortcut | Action |
|---|---|
| `Ctrl+Shift+T` | Create tab |
| `Ctrl+Shift+Q` | Close tab |
| `Ctrl+Shift+Right` | Focus next tab |
| `Ctrl+Shift+Left` | Focus previous tab |
| `Ctrl+Shift+.` | Move tab forward |
| `Ctrl+Shift+,` | Move tab backward |
| `Ctrl+Shift+Alt+T` | Rename tab |

## Layout Management

| Shortcut | Action |
|---|---|
| `Ctrl+Shift+L` | Cycle through enabled layouts |

### Available Layouts

- `tall`: Primary pane on the left, remaining panes stacked on the right.
- `fat`: Primary pane on top, remaining panes arranged below.
- `grid`: Panes arranged in a grid.
- `horizontal`: Panes arranged side by side.
- `vertical`: Panes stacked vertically.
- `splits`: Independently split panes.
- `stack`: Display only the active pane.

## Scrolling and Navigation

| Shortcut | Action |
|---|---|
| `Ctrl+Shift+Up` | Scroll up one line |
| `Ctrl+Shift+Down` | Scroll down one line |
| `Ctrl+Shift+PageUp` | Scroll up one page |
| `Ctrl+Shift+PageDown` | Scroll down one page |
| `Ctrl+Shift+Home` | Scroll to beginning |
| `Ctrl+Shift+End` | Scroll to bottom |
| `Ctrl+Shift+Z` | Jump to previous shell prompt |
| `Ctrl+Shift+X` | Jump to next shell prompt |
| `Ctrl+Shift+H` | View scrollback in pager |
| `Ctrl+Shift+G` | View last command output in pager |
| `Ctrl+Shift+/` | Search scrollback |

Shell prompt and command output navigation require shell integration.

## Clipboard

| Shortcut | Action |
|---|---|
| `Ctrl+Shift+C` | Copy to clipboard |
| `Ctrl+Shift+V` | Paste from clipboard |
| `Ctrl+Shift+S` | Paste primary selection |
| `Ctrl+Shift+O` | Pass selected text to a program |

## Font Management

| Shortcut | Action |
|---|---|
| `Ctrl+Shift+=` | Increase font size |
| `Ctrl+Shift+-` | Decrease font size |
| `Ctrl+Shift+Backspace` | Reset font size |

## Appearance

| Shortcut | Action |
|---|---|
| `Ctrl+Shift+F10` | Toggle maximized mode |
| `Ctrl+Shift+F11` | Toggle fullscreen mode |
| `Ctrl+Shift+A` then `M` | Increase background opacity |
| `Ctrl+Shift+A` then `L` | Decrease background opacity |
| `Ctrl+Shift+A` then `1` | Set background fully opaque |

## Configuration and Utilities

| Shortcut | Action |
|---|---|
| `Ctrl+Shift+F1` | Open Kitty documentation |
| `Ctrl+Shift+F2` | Edit configuration |
| `Ctrl+Shift+F3` | Open command palette |
| `Ctrl+Shift+F5` | Reload configuration |
| `Ctrl+Shift+F6` | Inspect configuration |
| `Ctrl+Shift+Delete` | Reset terminal |
| `Ctrl+Shift+Escape` | Open Kitty command shell |
| `Ctrl+Shift+U` | Enter Unicode character |
| `Ctrl+Shift+E` | Select and open URL |

## Configuration

Default configuration file:

`~/.config/kitty/kitty.conf`

Inspect effective configuration:

```bash
kitty --debug-config
```

Inspect keyboard and mouse events:

```bash
kitty --debug-input
```

Display installed version:

```bash
kitty --version
```

Launch without configuration:

```bash
kitty --config NONE
```

## Custom Keyboard Bindings

General syntax:

```ini
map <key-combination> <action> [arguments]
```

Example:

```ini
map kitty_mod+m toggle_layout stack
```

The `kitty_mod` modifier defaults to `Ctrl+Shift`.

## Notes

- GNOME global keyboard shortcuts take precedence over Kitty bindings.
- Some defaults vary between Kitty versions.
- Custom mappings may replace default mappings.
- Kitty panes do not provide persistent sessions like tmux.
- Directional pane navigation and explicit horizontal/vertical
  splitting can be configured through custom mappings.

## References

- [Kitty Overview](https://sw.kovidgoyal.net/kitty/overview/)
- [Kitty Configuration](https://sw.kovidgoyal.net/kitty/conf/)
- [Mappable Actions](https://sw.kovidgoyal.net/kitty/actions/)
- [Keyboard Mapping](https://sw.kovidgoyal.net/kitty/mapping/)
- [Layouts](https://sw.kovidgoyal.net/kitty/layouts/)
