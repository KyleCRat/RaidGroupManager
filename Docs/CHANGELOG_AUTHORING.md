# Authoring Update Notes

Keep the Unreleased section of `CHANGELOG.md` current during development.
`Changelog/ReleaseNotes.lua` is a generated release artifact, not a live copy of
development notes. Do not edit it by hand or regenerate it after routine changes.
The initial integration includes an Unreleased preview, available manually
without automatic notices or release acknowledgement.

## Release Preparation

Finalize the version and its notes in `CHANGELOG.md`, then curate a few useful
highlights in `Changelog/Highlights.lua`, keyed by that exact version. Keep it
aligned with the addon's TOC version and release tag. Do not list every fix twice.

From the addon root, using Lua 5.1 and the finalized version in place of `VERSION`:

```powershell
lua Libs/LibChangelog-1.0/tools/generate.lua CHANGELOG.md Changelog/ReleaseNotes.lua VERSION
lua Libs/LibChangelog-1.0/tools/generate.lua CHANGELOG.md Changelog/ReleaseNotes.lua VERSION --check
```

Run the generator and its check during release preparation, not routine edits.
The generated file uses WoW's addon namespace; `Changelog.lua` registers its
contents when AceAddon enables RGM at login. The realm picker needs character
data that can be unavailable at `ADDON_LOADED`. Tagged releases are eligible
for automatic notices. Unreleased previews never set a read tag.

Use the shared `/changelog` command for chat access. It lists all registered
addons, including previously read releases and manual previews. Players can
also open RGM's page directly in Settings.

## Storage And Dependencies

LibChangelog's `acknowledgedVersion` and `autoShow` are stored through AceDB at
`RaidGroupManagerDB.global.changelog`, under the account-wide `SavedVariables`
declaration. Neither belongs in `db.char` or `db.profile`. Reading/dismissing a
release or changing notice preferences on one character applies to every
character on the same account, including characters using different profiles.
Opening a page alone is not acknowledgement; LibChangelog owns that behavior.

Register the repair action in LibChangelog's `importantNotices` list.
RGM supplies the message, controls and an `isActive` check for missing realms.
LibChangelog manages visibility and ordering across releases. Keep this action
out of the version-specific highlights. Realm selection lasts for the session.

`Changelog/Realms.lua` supplies a snapshot of Retail realm display names by
region. Keep spaces and punctuation in these labels. The picker normalizes
the values and supplements the list with autocomplete and realms from all
RGM characters and profiles. Only the active profile is eligible for repair.

### Library ownership

Do not update embedded libraries we do not own.

Our own Git submodules can be updated directly in RGM's `Libs/` directory
during development. These include LibChangelog, LibModernSettings, and
LibPopupSlider. When a change needs library support, implement and test it in
the relevant submodule. Follow its repository instructions and run its checks
from the submodule root. A separate checkout has its own working tree.

Local development does not require a published release. Before packaging RGM,
match each submodule to its reviewed release tag in `.pkgmeta`. Realm repair
uses `importantNotices`, available in LibChangelog 1.1.0 and later
(LibStub MINOR 3 or later). Committing, tagging, and pushing still require
an explicit request.

Load LibStub, LibModernSettings, then LibChangelog. Preserve the complete
LibModernSettings Media directory so RGM works without a separate installation.

## In-Game Checks

- On Illidan with older layouts, open the changelog before opening RGM.
  Verify Illidan is first and selected, other saved character realms are next,
  and Stormrage is available even with no Stormrage character. Check for one
  entry each for Area 52 and Azjol-Nerub, including when a roster uses Area52.
- Check a realm found only in another profile or a character's saved roster.
  Select it and close the window without clicking **Repair All Layouts**.
  No names should change. Repairing the active profile must leave the other
  profiles and character rosters untouched.
- With the board edited separately from its saved layout, pick another realm
  and repair. Verify that only missing realms change in saved layouts and on
  the board, including slots after empty gaps. Check templates, names that
  already had realms, board edits, and selection after reload. The notice
  should disappear in both views after repair without a reload.
- Start WoW with an imported roster and older layouts. Before any reload,
  check that `/rgm help` works and `/changelog` lists Raid Group Manager.
  Open its Settings page and verify the realm picker and roster. Repeat after
  a reload and check for duplicate entries or Lua errors.
- Verify a released tag is marked read after selection, scrolling, expanding its
  notes, or dismissing the popup. Switch characters and confirm it stays read.
- Disable automatic notices, reload or switch characters, and confirm the
  preference persists while manual browsing remains available.
- Verify a genuinely newer release notifies once when enabled, but a same-version
  reload does not. Unreleased previews should never open automatically.
- With RCC and AirAuras enabled, confirm all three entries share the changelog
  window and retain independent account-wide read status/preferences.
- Confirm combat, loading, cinematics, and ready checks defer notices without
  marking interrupted updates as read.
