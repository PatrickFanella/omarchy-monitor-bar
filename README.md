# Omarchy Multi-Monitor Bar

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/brand/lockup.svg">
  <img src="docs/brand/mark-mono-light.svg" alt="Omarchy Multi-Monitor Bar logo. Two monitor rectangles side by side, each with a bar strip along its top edge: full width on the left, minimal on the right." height="80">
</picture>

[SUBCULT](https://subcult.tv) · [Support on Patreon](https://patreon.com/subcult)

A replacement top bar for [Omarchy](https://github.com/basecamp/omarchy) that gives each connected monitor its own layout. The primary monitor keeps the stock Omarchy bar; the others can show a small bar with a glyph and their own workspaces, or no bar at all. It is for Omarchy users with more than one screen.

The bar is generated from the stock bar files of one exact Omarchy package. Release 1.0.0 supported Omarchy `4.0.1-1`. The current `main` branch is pinned to `4.6.1-1` and adds built-in widget groups; those changes are not in a tagged release yet. Other Omarchy versions are unsupported.

![Omarchy Multi-Monitor Bar settings with a Full primary display and two Minimal secondary displays](preview.png)

The preview above is an edited desktop capture of the settings panel: DP-1
is the Full primary display, while DP-3 and HDMI-A-1 use Minimal bars. The
large empty area was shortened and the title and background were added for
presentation.

The following captures show the installed Minimal bars on the two secondary
outputs. Each has its own glyph and workspace labels.

**DP-3, portrait output**

![Minimal bar on DP-3 with its monitor glyph and workspace labels](docs/media/minimal-bar.png)

**HDMI-A-1, landscape output**

![Minimal bar on HDMI-A-1 with a different glyph and workspace labels](docs/media/secondary-bar.png)

These are unretouched captures of the 30-pixel bars. The active Omarchy theme
supplies their colours and transparent background. Glyphs, labels and monitor
names reflect this setup; configure your own in settings.

## Features

- Full, Minimal, or Hidden mode per monitor.
- One primary monitor locked to Full mode.
- A configurable glyph and workspace list for each Minimal bar.
- Monitor-scoped workspace buttons and labels.
- Stock bar position, transparency, widgets, panels, and trusted local commands on Full bars.
- Built-in Shelfish groups with a localized editor, ordered members, and status reveal.
- A settings panel with validation, conflict handling, and stock-source checks.
- Localized settings and accessibility text in 10 languages.

The plugin follows the language set under Setup > Region > Language. It supports English, German, Spanish, French, Italian, Brazilian Portuguese, Dutch, Polish, Croatian and Simplified Chinese; other locales use English. A change takes effect without restarting the shell.

## Quick start

### Requirements

- Omarchy package `4.6.1-1`
- Quickshell, Hyprland, `hyprctl`, and the Omarchy shell commands included with that package
- `Noto Sans Symbols 2`, included with Omarchy, for monitor glyphs
- The stock bar sources under `/usr/share/omarchy/shell/plugins/bar`
- Bash for trusted command entries inherited from the stock bar
- Python 3 for the settings panel's stock-source **Check** and **Sync** actions

The gear and configuration UI otherwise run without Node.js. Node.js is required only for development checks.

The generated `Bar.qml` and `BarModel.js` are pinned to the exact stock files from Omarchy `4.6.1-1`. Other Omarchy versions are unsupported until their stock sources are reviewed and the pinned hashes are updated.

### Install

```sh
omarchy plugin add https://github.com/subculture-collective/omarchy-monitor-bar.git --enable --yes
```

No `shell.settings` patch is required.

### Open settings

Select the gear button on the primary bar, or run:

```sh
omarchy-shell shell summon patrickfanella.monitor-bar '{}'
```

### Configure monitor bars

1. Select a monitor.
2. Choose **Full**, **Minimal**, or **Hidden**.
3. To move the Full bar, select **Make primary**. The primary monitor is always Full.
4. For a Minimal bar, enter a glyph and add workspace IDs and labels. Workspace IDs must be unique positive integers.
   Omarchy 4.6 gives each monitor ten workspaces of its own: 1-10 on the first, 11-20 on the second, and so on. Use the IDs of that monitor's block; IDs from a setup made on an older Omarchy can point to another monitor.
5. Select **Save**.

Full uses the configured stock bar layout. Minimal shows only the monitor glyph and configured workspaces. Hidden removes the visible bar and its reserved screen space from that monitor.

### Update or remove

Update the installed Git checkout:

```sh
omarchy plugin update patrickfanella.monitor-bar --yes
```

Remove the plugin:

```sh
omarchy plugin remove patrickfanella.monitor-bar --yes
```

## Widget groups

Shelfish is built into Full bars. Select the sliders button beside the monitor
settings gear to create groups, set their names, icons and expansion direction,
and order their members. Select a group icon to open or close it. Right-click
opens the group editor; middle-click closes all groups. Minimal bars retain their
glyph and workspace layout.

No separate Shelfish installation is required. Existing standalone Shelfish
settings are not imported. Restore its managed widgets and remove the standalone
plugin before assigning those widgets to the built-in groups.

Group settings live under `bar["patrickfanella.monitor-bar.groups"]` in
`shell.json`. The monitor bar saves them through Omarchy's native configuration
API. It builds the expanded layout in memory and leaves the original `bar.layout`
entries intact, including duplicate widget instances and their options. Only the
open group's members are mounted. Switching back to the stock bar therefore
shows the original widgets again. Groups are shared by all Full monitors.

The group editor supports a settings shortcut inside a group. The native tray
stays outside groups. The settings gear, group buttons, and an open group's
members cannot be dragged; other widgets move on the primary bar, and pulling one
off the bar removes it, as on the stock bar.

Advanced configuration accepts `watchedPaths` rules such as
`plugin.id=state|nested.value;other.id=count`, JSON `policies` keyed by widget ID
with `autoReveal` and `revealSeconds`, and a default `revealSeconds` from 1 to 300.
It also reads explicit `shelfishStatus` and legacy `omatenderStatus` properties.
Status watching applies to mounted widgets; closed-group widgets do not run and
cannot emit status changes. A revealed member's open popup delays automatic
closure. Status values and paths retain Shelfish's size and depth limits.

The built-in IPC target supports `manage`, `show`, `hide`, `toggle`, `showGroup`,
`toggleGroup`, `status`, and `restoreAll`. For example:

```sh
omarchy-shell patrickfanella.monitor-bar.groups manage
omarchy-shell patrickfanella.monitor-bar.groups restoreAll
```

Restore clears group membership while retaining the group definitions. Member
widgets reappear at their original layout positions.

## Keyboard and accessibility

The settings window supports Tab and Shift+Tab across Close, Save, position, transparency, monitor selection, Make primary, mode, glyph and workspace fields, Add and Remove, Check, Sync, Restart shell, Reload, and Rebase draft. Enter or Space activates buttons, toggles, and grouped choices. Dropdowns use Enter or Space to open, arrow keys to move, Enter to select, and Escape to close. Focused fields in the settings scroller are brought into view.

The unsaved-changes dialog traps focus across Cancel, Discard, and Save. The restart dialog owns focus and uses Left, Right, Tab, or Shift+Tab to choose an action. Enter or Space activates it. Escape cancels either dialog. Closing a dialog returns focus to the control that opened it when that control still exists. Adding a workspace focuses its new ID field. Removing one focuses the next Remove button, the previous row when needed, or Add when no rows remain.

The bar's layer-shell windows explicitly use `WlrKeyboardFocus.None`. Giving a persistent bar keyboard focus would steal keys from the active application, so the gear and workspace buttons cannot be reached by Tab while they remain in the bar. Their roles, names, descriptions, and selected state are exposed for accessibility APIs, and the controls retain pointer operation. Open settings with the summon command above. Use the configured Hyprland workspace shortcuts as the keyboard path for switching workspaces.

## Configuration and recovery

The plugin stores its monitor configuration under the `bar["patrickfanella.monitor-bar"]` key in `~/.config/omarchy/shell.json`. Legacy top-level monitor settings remain readable; selecting Save writes the bar-scoped configuration. It also sets `bar.id`, `bar.position`, and `bar.background` through the Omarchy shell API, and drops the older `bar.transparent`. The Transparent toggle switches between no background and the last opaque or glassy one; double-click the primary bar to step through all three. It does not edit `shell.settings`.

The settings panel changes `shell.json` only after you select **Save**. Full-bar position, background, reordering and removal actions inherited from the stock bar also update their related `bar` fields after you perform those actions. **Sync** updates the generated bar files inside the plugin checkout after you select it and only when the installed stock-source hashes match. All plugin processes run as the logged-in desktop user. The plugin does not request elevated privileges, use a network service, or collect telemetry.

If the monitor configuration is absent, the first connected monitor becomes the primary Full monitor. Unknown monitors default to Hidden. The settings panel keeps disconnected configured monitors so you can edit their saved settings while they are offline.

If settings changed outside the open panel, choose **Reload** to discard the draft or **Rebase draft** to keep it against the new file state. If the generated stock copy is stale, open settings and use **Check** or **Sync**. Sync refuses an unrecognized stock hash instead of rewriting files from an unsupported Omarchy version.

The bar inherits trusted local command behavior from the stock Omarchy bar. Enabled stock widgets can run the same local commands they run in the built-in bar. The monitor workspace widget switches workspaces through Hyprland and cycles the layout of the one on show with Omarchy's layout command, and the confirmed restart action runs `omarchy-restart-shell`. Install only from a source you trust.

## Compatibility and stock sync policy

The installed compatibility update supports Omarchy package `4.6.1-1`. `tools/sync_stock_bar.py` verifies the pinned SHA-256 hashes before generating `Bar.qml` and `BarModel.js`. The immutable source snapshots in `vendor/omarchy-4.6.1-1/bar` make this check reproducible in CI; the settings panel and the default CLI invocation check the installed sources. A maintainer must review upstream changes, update the snapshots, transforms, tests, and both hashes before claiming support for another package version.

Do not edit generated files. Change `tools/sync_stock_bar.py`, then run:

```sh
python3 tools/sync_stock_bar.py
```

To check generated files against the pinned snapshot instead of installed sources, run:

```sh
python3 tools/sync_stock_bar.py --upstream-dir vendor/omarchy-4.6.1-1/bar --check
```

## Project layout

| Path | Contents |
| --- | --- |
| `manifest.json` | Plugin ID and the `bar` and `panel` entry points. |
| `Bar.qml`, `BarModel.js` | Generated from the pinned stock Omarchy bar. Do not edit by hand. |
| `MonitorBarModel.js`, `MonitorGlyph.qml`, `Workspaces.qml`, `MonitorPluginBarApi.qml` | Per-monitor modes, glyphs and workspace buttons. |
| `SettingsPanel.qml`, `SettingsButton.qml`, `I18n.js` | Settings panel, gear button and translations. |
| `groups/` | Built-in Shelfish widget groups. |
| `tools/sync_stock_bar.py` | Generates `Bar.qml` and `BarModel.js` and checks the pinned hashes. |
| `tools/validate.sh` | Full release check. |
| `vendor/` | Pinned stock bar snapshots from Omarchy packages. |
| `tests/` | Node, Python and QML tests. |

## Develop and validate

Run the complete release check on an Omarchy system:

```sh
tools/validate.sh
```

The script runs the Node.js tests, Python tests and compile checks, generated-file check, `qmllint`, manifest validation, JSON parsing, and `git diff --check`. With `sway` installed, the Python tests also run the whole bar on three headless outputs.

## Manual release test matrix

Run these checks before each release:

| Case | Check |
| --- | --- |
| Fresh install | Add with `--enable --yes`; confirm the first connected monitor gets a Full bar. |
| Settings entry | Open from the gear and the summon command; confirm both target the same panel. |
| Full mode | Confirm stock widgets, panel routing, position, transparency, and drag behavior on the primary monitor. |
| Minimal mode | Set a glyph and workspace labels; confirm only configured workspaces appear on the selected monitor. |
| Hidden mode | Confirm no bar or reserved bar space remains on that monitor. |
| Primary change | Make another connected monitor primary; confirm it becomes Full and receives the gear button. |
| Monitor lifecycle | Disconnect and reconnect a configured monitor; confirm its saved mode and workspace list return. |
| Config conflict | Edit `shell.json` while the panel has an unsaved draft; confirm Reload and Rebase draft block accidental overwrite. |
| Stock sync | Run Check on `4.6.1-1`; confirm it reports Current. Test a changed stock file and confirm the hash guard rejects Sync. |
| Update and remove | Update by plugin ID, then remove with `--yes`; confirm Omarchy reports each operation without manual config patches. |

## Contributing

Report bugs and request features in [GitHub issues](https://github.com/subculture-collective/omarchy-monitor-bar/issues). Send code as pull requests on GitHub against `main`. CI runs the Python and Node model tests, compile and manifest checks, the generated-file check against the pinned snapshot and `git diff --check` on every pull request. The QML tests, `qmllint` and plugin validation need an Omarchy system, so run `tools/validate.sh` locally before you open a pull request.

## License and attribution

Omarchy Multi-Monitor Bar is licensed under the MIT License. See [LICENSE](LICENSE).

Generated `Bar.qml` and `BarModel.js`, `Workspaces.qml`, and the pinned source snapshots derive from [Omarchy](https://github.com/basecamp/omarchy), Copyright David Heinemeier Hansson, under the MIT License. See [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).

Made by Patrick Fanella as part of [SUBCULT](https://subcult.tv).
