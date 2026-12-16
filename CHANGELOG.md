# Changelog

## [12.1.7-20] - 2026-12-16

### Breaking change for saved layouts

- RGM now saves each player as `Name-Realm` so characters with the same name on different realms stay distinct. A slot marked `(?)` needs a realm before you can save, export, apply, or invite from that board.
- Open `/changelog` and select **Raid Group Manager**, or go to **Settings > AddOns > Raid Group Manager**. The **IMPORTANT** notice stays available until every missing realm in your current profile is filled in.
- If the marked players are from different realms, drag the correct player onto each `(?)` slot and save each corrected layout.
- If they all share a realm, choose the realm of the character you used to create the layouts. Click **Repair All Layouts** to fill every missing realm in this profile's saved layouts and on the current board. Players who already have a realm keep it.

### Changed

- The realm picker defaults to your current realm, followed by your other characters' realms. Type part of a realm name to search the list, which includes realms from your region and saved data.
- When you import a layout with names missing a realm, RGM shows which realm it will add before you confirm.
- The shared `/changelog` command replaces `/rgm changelog`. Select **Raid Group Manager** to read its notes alongside your other addons.

### Fixed

- RGM now matches players by name and realm across roster imports, layout exports, invites, saved assistant choices, and spec lookups.
- WowUtils imports preserve escaped characters in names and realms. If you used an older shared roster, reimport it on the character that uses it.
- Fixed a first-login error that could keep RGM out of `/changelog` and prevent `/rgm` and role detection from working until a reload.

## [12.1.7-19] - 2026-12-07

### Added

- Open the Invite popup with `/rgm invite` or `/rgm inv`. Use `/rgm inv r` to invite your imported roster or `/rgm inv m` to invite players assigned to the grid.
