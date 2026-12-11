# Changelog

## [3.0.2] - 2026-12-11

- Centralized the addon version in `TTW_Version.lua`.
- Updated TOC version metadata and displayed version text to use the central version value.
- Added last-command feedback to the Commands page, including a local-time timestamp and success/error color indication.
- Retained the modern four-page configuration interface and taint-conscious tooltip integration.

## [3.0.1]

- Versioned modernization build preceding 3.0.2.

## [3.0.0 / GUI modernization]

- Introduced the redesigned configuration interface with General, Patterns, Profiles, and Commands pages.
- Added GUI controls for tooltip styles, anchors, offsets, patterns, and profiles.

## Earlier modernization work

- Reworked tooltip integration to use secure post-hooks rather than directly overriding core `GameTooltip` methods, addressing taint issues associated with protected/secret aura access.
- Restored Blizzard's default handling for Character equipment-slot tooltips unless Crosshairs is explicitly selected, preventing tooltip flicker.
- Refined GUI button labels, spacing, active-tab highlighting, and minimap-button position persistence.

Earlier incremental test builds (including v13–v18) are documented here as development milestones; they are not separate release packages in this repository update.
