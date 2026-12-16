# Changelog

## [Unreleased]

### Fixed

- RGM now keeps each player's realm in layouts, roster imports, exports, invites, assistant choices, and spec lookups. Older layout names missing a realm show `(?)`. Drag the correct players onto those slots before saving, exporting, applying, or inviting from the grid.
- WowUtils imports preserve escaped characters in names and realms. If you still have a shared roster from before per-character imports, reimport it on the intended character.

## [12.1.7-19] - 2026-12-07

### Added

- Open the Invite popup with `/rgm invite` or `/rgm inv`. Use `/rgm inv r` to invite your imported roster or `/rgm inv m` to invite players assigned to the grid.

## [12.1.7-18] - 2026-12-02

### Added
- Middle-click a member in the Guild tab to save or remove their automatic assistant assignment, just like in the Roster tab. If you lead the raid, the change also takes effect for that raid member immediately.
- Read update highlights and full release notes in Settings > AddOns > Raid Group Manager, `/rgm changelog`, or the shared `/changelog` window. Read status and login notice preferences are shared across characters.

### Changed
- Updated for WoW Retail 12.1.7.
- Outside an instance, Split Odd/Even and Split Halves follow the selected raid difficulty: groups 1-4 on Mythic and 1-6 on Normal or Heroic. Inside Mythic Flexible, both use groups 1-5. Players in later groups stay benched.
- Apply moves players faster by advancing when WoW confirms each move. It rejects impossible move plans before starting, stops on unconfirmed moves, and checks the final layout before reporting success.
- RGM skips inspections when class and assigned role already identify a player's role. Cached specs survive reloads and short relogs; new members, spec changes, and longer logouts get priority over background refreshes.
- Debug mode shows how each player's role was determined without repeating unchanged decisions. Each move is logged once with its outcome and, if it failed, the reason.

### Fixed
- Apply fills available generic role slots even when they are unevenly spread between two groups. It warns when no free group is available to reorder players within their groups.
- Role detection works with deprecated WoW APIs disabled. When live information is restricted or inconclusive, splitting uses imported roster roles and classes before guessing, including before invites.
- Group slots pick up class colors when a member's details arrive late or they join during Apply. Raid tab role icons update when an inspection identifies a different role.
- Inspections no longer overlap or bypass retry limits. Offline and unavailable players do not use up retries, and story-mode followers without class information can appear in group slots without errors or inspection attempts.
