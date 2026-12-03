-- Generated from CHANGELOG.md; do not edit by hand.
local _, addon = ...

addon.ReleaseNotes = {
    version = "12.1.7-18",
    date = "2026-12-02",
    notes = {
        { kind = "heading", text = "Added" },
        { kind = "bullet", text = "Middle-click a member in the Guild tab to save or remove their automatic assistant assignment, just like in the Roster tab. If you lead the raid, the change also takes effect for that raid member immediately." },
        { kind = "bullet", text = "Read update highlights and full release notes in Settings > AddOns > Raid Group Manager, /rgm changelog, or the shared /changelog window. Read status and login notice preferences are shared across characters." },
        { kind = "heading", text = "Changed" },
        { kind = "bullet", text = "Updated for WoW Retail 12.1.7." },
        { kind = "bullet", text = "Outside an instance, Split Odd/Even and Split Halves follow the selected raid difficulty: groups 1-4 on Mythic and 1-6 on Normal or Heroic. Inside Mythic Flexible, both use groups 1-5. Players in later groups stay benched." },
        { kind = "bullet", text = "Apply moves players faster by advancing when WoW confirms each move. It rejects impossible move plans before starting, stops on unconfirmed moves, and checks the final layout before reporting success." },
        { kind = "bullet", text = "RGM skips inspections when class and assigned role already identify a player's role. Cached specs survive reloads and short relogs; new members, spec changes, and longer logouts get priority over background refreshes." },
        { kind = "bullet", text = "Debug mode shows how each player's role was determined without repeating unchanged decisions. Each move is logged once with its outcome and, if it failed, the reason." },
        { kind = "heading", text = "Fixed" },
        { kind = "bullet", text = "Apply fills available generic role slots even when they are unevenly spread between two groups. It warns when no free group is available to reorder players within their groups." },
        { kind = "bullet", text = "Role detection works with deprecated WoW APIs disabled. When live information is restricted or inconclusive, splitting uses imported roster roles and classes before guessing, including before invites." },
        { kind = "bullet", text = "Group slots pick up class colors when a member's details arrive late or they join during Apply. Raid tab role icons update when an inspection identifies a different role." },
        { kind = "bullet", text = "Inspections no longer overlap or bypass retry limits. Offline and unavailable players do not use up retries, and story-mode followers without class information can appear in group slots without errors or inspection attempts." },
    },
}
