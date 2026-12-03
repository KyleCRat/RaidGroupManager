# Changelog

## [Unreleased]

### Added
- Added in-game update highlights and full release notes through Settings > Raid Group Manager, `/rgm changelog`, and the shared `/changelog` window; read status and automatic-notice preferences are shared across all characters
- Added middle-click automatic assistant choices to Guild rows, with the same crown indicators and live updates as the Roster tab
- Debug mode now reports each character's role and the numbered detection source, including spec changes resolved without inspection; unchanged decisions do not repeat on spec-change events or refreshes

### Changed
- Updated for WoW Retail 12.1.7
- Both Split buttons now use the selected raid difficulty outside an instance, keeping groups 5-8 benched on Mythic and groups 7-8 on Normal or Heroic
- Reduced inspections by resolving certain roles directly from class and assigned role, with slow cached-spec refreshes after reloads and faster checks for new members, spec changes, or longer logouts
- Reduced repeated roster and role lookups when refreshing group slots and resolving layouts
- Apply advances on confirmed moves with at least 50 ms between requests, replacing the fixed delay after each roster update
- Apply debug output now reports each move once as Succeeded or Failed, with action details and failure reasons, instead of separate request and confirmation messages

### Fixed
- Fixed group slots retaining placeholder colors when a joining member's name/class data arrives late or roster changes occur during Apply
- Fixed player role detection when WoW's deprecated API fallbacks are disabled
- Prevented role display and group splitting errors when character stats are restricted
- Improved role fallbacks to use imported roster information before assumptions, including role and class balancing before characters join your group
- Fixed Apply leaving generic role templates unfilled despite available players when the slots are unevenly distributed between two groups
- Apply now warns when player ordering must be skipped because no free group is available, instead of reporting that the layout already matches or was fully applied
- Fixed overlapping inspect requests and bypassed retry limits; offline and unavailable members no longer consume failed attempts, and Raid row icons update when inspected roles change
- Fixed group-slot errors for story-mode followers with no class information and prevented NPCs from entering the player spec inspection queue
- Fixed Apply advancing on unrelated roster updates or overlapping timers, continuing after unconfirmed moves, and reporting success without checking the final layout; impossible move plans are rejected before any group changes

## [12.1.5-17] - 2026-10-21

### Fixed
- Fixed saved assistants not being promoted when a raid forms, leadership is passed to you, or marked members join outside RGM's invite flow
- Fixed assistant controls relying on WoW's deprecated API fallbacks

## [12.1.5-16] - 2026-10-06

- Updated for WoW 12.1.5.

### Added
- Added a right-aligned disconnect icon and offline tooltip status for raid and party members placed in group slots

### Fixed
- Fixed Apply ignoring players and templates placed in bench groups outside the instance's active group limit

## [12.1.0-15] - 2026-09-03

### Added
- Added `/rgm disband` and `/rgm d` commands for the confirmed raid-disband workflow

### Fixed
- Prevented action button labels from being truncated when the window is first opened after login
