# TTW Tooltip Forever

Tooltip Wrangler with compatibility fixes for WoW Forever.

## Credits

Original Author:
- Fallen

Maintainer:
- Thomas Watts

WoW Forever Compatibility Fixes:
- ManuSwe

## Changes

- Updated Interface version to 16001
- Replaced GetCVar("realmName") with GetRealmName()
- Removed deprecated XML Backdrop block
- Removed unsupported GetBackdropColor() calls
- Removed unsupported GetBackdropBorderColor() calls
- Tested mouse-follow tooltip mode
- Tested multiple anchor positions

## Installation

Copy the TTW_Tooltip folder to:

Interface/AddOns/

Reload the UI with:

/reload

## Commands

### Basic Commands

- `/ttw enable` - Enables Tooltip Wrangler.
- `/ttw disable` - Disables Tooltip Wrangler.
- `/ttw help` - Shows the help menu.
- `/ttw list` - Lists available tooltip patterns.
- `/ttw lock` - Hides the crosshairs.
- `/ttw unlock` - Shows the crosshairs.
- `/ttw showname` - Toggles frame-name output in chat.

### Tooltip Styles

- `/ttw mouse` - Attach tooltip to the mouse cursor.
- `/ttw crosshairs` - Attach tooltip to the crosshairs.
- `/ttw smart` - Move tooltip toward the center of the screen.
- `/ttw self` - Attach tooltip to the owner if possible.
- `/ttw original` - Use Blizzard's default tooltip position.
- `/ttw hide` - Hide tooltip on mouseover.

### Profile Commands

- `/ttw profile list`
- `/ttw profile load <profile>`
- `/ttw profile save <profile>`
- `/ttw profile show <profile>`
- `/ttw profile remove <profile>`
  
## Status

Tested and working on WoW Forever.

## Known Issues

- Some aura tooltips may generate a Lua taint warning on WoW Forever.
- No major functionality issues have been observed.
- Original TTW tooltip hooks generate taint warnings on current WoW Forever client. Inherited from original addon.

## TODO

- [ ] Fix aura tooltip taint warnings.
- [ ] Test all profile commands.
- [ ] Test comparison tooltips.
- [ ] Add screenshots.
- [ ] Release v1.0.1 if needed.
- [ ] Add a GUI for the old TTW.
