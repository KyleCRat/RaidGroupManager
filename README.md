# Raid Group Manager

A World of Warcraft addon for organizing and applying raid group layouts. Design your raid composition with drag-and-drop, save layouts for reuse, and apply them to your raid with a single click.

## Features

### Grid-Based Layout Editor
- 8-group grid (40 slots) with drag-and-drop support
- Apply uses all 8 groups, including bench groups outside the instance's active raid size
- Swap players between slots, drag from unassigned panels, or type names manually
- Enter `Name-Realm` for players on other realms. A name entered without a realm uses your current realm. Hover over a player to see their full name.
- Right-click any slot to clear it
- Raid leader and raid assistant icons display directly on placed raid members
- Offline raid and party members show a disconnect icon while keeping their class colors
- Imported roster members outside your current group keep their role and assistant context with muted row styling
- Grid state persists across reloads — pick up where you left off

### Role/Class Templates
- Place template slots like "Tank - Warrior" or generic "Healer" instead of specific player names
- Templates auto-resolve to matching raid members when you click Apply
- Two-pass resolution: class+role specific templates match first, then generic role-only templates
- Generic templates use class-paired distribution across groups (e.g. 2 DKs split one per side)
- Unmatched templates remain in place for manual assignment

### Layout Management
- Select a named layout as the current save target, or click it again to keep the board without a selected layout
- Save changes back to the selected layout, create a copy with Save As, or start with a new blank layout
- Clear the board without deleting the selected layout
- Selected layouts persist across reloads, with an optional Auto-save mode for grid changes
- Import/export layouts in multiple formats: paired columns, horizontal, vertical, or encoded strings
- Layouts and exports keep each player's realm across characters. When importing a layout, RGM shows which realm it will use for any names missing one.
- Resolve older slots marked `(?)` before saving, exporting, applying, or inviting from the grid. You can drag the correct player onto each slot or [repair missing realms](#repair-missing-realms) together.
- Preset layouts included for common mythic and heroic compositions

### Repair Missing Realms

Names marked `(?)` are missing a realm. **Repair All Layouts** adds one realm to every marked name in the current profile's saved layouts and on the current board. Players who already have a realm keep it.

If the marked players are from **different realms**, open each affected layout, drag the correct players onto their `(?)` slots, and save the layout.

If the marked players share **one realm**, you can repair them together.

1. Open `/changelog` and select **Raid Group Manager**, or go to **Settings > AddOns > Raid Group Manager**.
2. Choose the realm of the character you used to create the layouts. If you created them on Stormrage and now play on Illidan, choose **Stormrage**. Type part of the realm name and click a match or use the arrow keys and Enter.
3. Check the selected realm, then click **Repair All Layouts**. Selecting a realm alone leaves your layouts unchanged.

Your current realm is first and selected by default. Realms where you've used RGM on other characters come next. The rest are alphabetical, combining a bundled list for your region with WoW's suggestions and realms found in RGM's saved data.

### Smart Group Splitting
- **Split Odd/Even**: Distribute players across odd and even active raid groups
- **Split Halves**: Pack players into two contiguous active group blocks
- Players in bench groups stay benched when splitting
- Outside an instance, both splits follow the selected Raid Difficulty: groups 1-4 for Mythic or 1-6 for Normal and Heroic. Entering a Mythic Flexible raid activates group 5.
- Role-balanced: each side gets equal tanks, healers, melee, and ranged
- Class-paired: duplicate classes land at matching positions on each side
- Deterministic: same roster always produces the same split
- Raid-size aware: uses 1 group for party difficulties, 6 groups for Normal, Heroic, Looking For Raid, and Timewalking raids, 4 for fixed Mythic, 5 for Mythic Flexible, and 8 for unknown raid types
- Raid leader aware: split and apply actions keep the raid leader in slot 1 of their group

### Unassigned Panel
Four browsing modes via tab bar:
- **Raid**: Shows current raid members not yet placed in the grid
- **Guild**: Shows guild members at your level or above, grouped by guild rank
- **Role**: Shows all role/class template combinations for drag-and-drop
- **Roster**: Import your external roster from wowutils JSON exports

### Assistant Management
- Middle-click group slots or Raid tab rows to promote or demote raid assistants when you are raid leader
- Middle-click Guild or Roster tab members to save who should be assistant in your ideal raid roster
- Saved assistant choices are checked when you form or take over a raid, and when marked members join
- Changing a saved choice while you are raid leader also immediately promotes or demotes that member
- Live assistant changes stay separate from saved choices; routine roster updates do not undo live demotions
- Title-bar crown help icon summarizes the assistant controls in-game

### Roster Import
- Import your guild roster from [wowutils](https://wowutils.com) JSON exports
- Extracts each member's main and alt characters with class and role information
- Optionally groups characters under compact member-name headings in the order defined by the export
- Each character keeps its own imported roster and saved assistant choices
- If you still have an old shared roster, reimport it on the character that uses it. RGM cannot tell which character originally imported it.
- Drag roster members directly into grid slots
- Mark imported roster members who should receive assistant when you invite or lead the raid
- Built-in import popup includes the Wowutils roster export steps and a copyable URL

### Group Management
- Invite assigned group members or imported roster characters from the button bar or with `/rgm invite`
- Skips known-offline characters using group, guild, and friend status data
- Automatically converts parties to raids when needed, including starter invites when you are solo
- Promotes saved assistant choices during invite flows when you are raid leader
- Prints invite summaries for invited, offline, not invited, and did-not-accept characters
- Raid leaders can disband the current raid from the button bar or a slash command after confirmation

### Spec Detection
- Role priority: assigned Tank/Healer roles, certain class/DPS rules, cached/current specs, live stat checks, imported roster information, and finally class defaults
- Members whose role is already determined by their class and assigned role are not inspected
- New members and observed spec changes use the normal inspect queue only when needed, with requests spaced at least 1.5 seconds apart
- Cached specs remain usable across reloads and short relogs while uncertain roles refresh in the background, at most one request every 10 seconds
- Returning after at least five minutes logged out refreshes uncertain cached specs through the normal queue; ordinary roster and zone changes do not repeatedly invalidate them
- Only one inspect is active at a time, with up to three actual attempts per member; offline or unavailable members are deferred without consuming attempts
- Inspections pause in combat and while the Blizzard inspect window is open; reconnecting does not invalidate a known spec
- Spec changes discard the affected member's old spec, while UI and splitting continue using fallbacks until inspection succeeds
- Cache resets on raid join/leave, and members who leave are removed from the cache
- Unavailable, restricted, or inconclusive stats do not override imported roles; Hunters only default to Ranged when no better information is available
- Splitting uses imported roles and classes for characters outside your current group, so layouts can be balanced before invites

### Quality of Life
- Minimap button to toggle the window
- Keybinding support — bind "Toggle Window" in the Key Bindings UI
- Frame position and scale remember where you left them
- Auto-hides during boss encounters, reopens when you're alive after
- Apply confirms each group move and checks the final player order; it reports when ordering must be skipped because no staging group is available
- Apply stops on unconfirmed moves, combat, membership or leadership changes, lost permissions, or unexpected group changes; completed moves are not rolled back and failed requests are not automatically retried
- Group slots track party members' online status and recognize your own character outside raids without applying party reshapes
- Toast notifications for layout apply results and other feedback
- Clearer button borders and tab hover states for easier interaction
- Custom role icons distinguishing melee DPS from ranged DPS
- Scale-aware pixel snapping for consistent grid spacing and interface borders

### Update Notes
- Use `/changelog` and select **Raid Group Manager** to read its notes alongside other addons, even after dismissing an update
- The same notes and layout repair controls are available in **Settings > AddOns > Raid Group Manager**
- Read status and the **Show changelog for Raid Group Manager on login** preference are shared across all characters, independently of layouts and profiles
- Turn off automatic notices in the changelog window or Settings; manual browsing remains available

## Slash Commands

| Command | Description |
|---------|-------------|
| `/rgm` | Toggle the main window |
| `/rgm apply <name>` | Apply a saved layout by name |
| `/rgm presets` | Re-add preset layouts to your list |
| `/rgm invite`, `/rgm inv` | Open the Invite popup |
| `/rgm invite roster`, `/rgm inv r` | Invite characters from your imported roster |
| `/rgm invite members`, `/rgm inv m` | Invite players assigned to the grid |
| `/rgm disband`, `/rgm d` | Confirm and disband the current raid |
| `/changelog` | Browse notes from all participating addons |
| `/rgm debug` | Toggle debug messages |
| `/rgm help` | Show command help |

## Dependencies

All libraries are bundled in the `Libs/` folder. LibPopupSlider, LibModernSettings, and LibChangelog are pinned Git submodules:
- Ace3 (AceAddon, AceDB, AceConsole, AceEvent, AceSerializer)
- LibDataBroker-1.1
- LibDBIcon-1.0
- LibPopupSlider-1.0
- LibModernSettings-1.0
- LibChangelog-1.0

Development clones should initialize embedded submodules with `git submodule update --init --recursive`.

For release-note maintenance, see [Authoring Update Notes](Docs/CHANGELOG_AUTHORING.md).
