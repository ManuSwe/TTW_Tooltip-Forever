# Tooltip Wrangler (Forever)

A modernized continuation of Tooltip Wrangler for World of Warcraft Forever.

## Current version

**3.0.2**

This update retains the original project history and continues development on top of the existing `main` branch. It modernizes the configuration interface while preserving the addon's established `/ttw` command workflow.
- Added complete GUI configuration system
- Added Pattern Manager
- Added Profile Manager
- Added Command Center
- Added minimap button
- Added command feedback and history
- Refactored tooltip hooking system
- Improved WoW Forever compatibility

## Features

- Taint-conscious tooltip integration using secure post-hooks instead of replacing core `GameTooltip` methods.
- Four-page configuration interface: **General**, **Patterns**, **Profiles**, and **Commands**.
- Six tooltip styles: mouse, crosshairs, smart, self, original, hide, and named-frame targeting (frame targeting is a selectable target mode).
- Nine anchor positions and configurable X/Y offsets.
- Pattern management, including enabling/disabling rules and per-pattern style/anchor/offset settings.
- Named profiles with save, load, show, list, and delete operations.
- Minimap button with a saved position.
- Command feedback in the GUI, including the last command and local client time.
- Central version value in `TTW_Version.lua`, also reflected in the addon's TOC metadata and GUI.

## Installation

1. Download the latest release ZIP (or the source ZIP from this repository).
2. Back up your existing `Interface/AddOns/TTW_Tooltip` folder.
3. Copy the included `TTW_Tooltip` folder into your WoW Forever Interface/AddOns directory.
4. If you have existing `Media` or texture assets in your current addon folder, keep them. The update package contains the Lua, XML, TOC, and version files; it does not replace the original artwork.
5. Restart the game or run `/reload`.
6. Open the configuration window with `/ttwconfig` or right-click the minimap button.

## Slash commands

- `/ttw` and `/tooltipwrangler`
- `/ttwconfig`
- Global: `enable`, `disable`, `lock`, `unlock`, `showname`, `list`, `help`
- Profiles: `profile list`, `profile help`, `profile save <name>`, `profile load <name>`, `profile show <name>`, `profile remove <name>`, `profile delete <name>`
- Styles: `<pattern> mouse`, `crosshairs`, `smart`, `self`, `original`, `hide`, or `frame <global-frame-name>`
- Pattern management: `<pattern> add`, `remove`, `delete`, `enable`, `disable`, `reset`, `help`, `anchor <position>`, `offset <x> <y>`

The GUI routes profile and pattern actions through the addon's slash-command handler, keeping the command handler as the source of truth.

## Repository and history

The existing `main` branch is the historical baseline. Version 3.0.2 is intended as the next continuation of that codebase; do not delete or replace the existing commit history. Preserve the repository's existing license and original attribution when applying this update.

## Compatibility and testing

The TOC currently declares interface `16001`. The Lua files have been reviewed for the modernization changes, and this package has been tested inside the live WoW client.

## Credits

Original authors and attribution are retained in the addon's TOC: Fallen, Thomas Watts, and ManuSwe.
