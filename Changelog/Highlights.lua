local _, namespace = ...

namespace.LayoutRealmNotice = {
    title = "Saved layouts now require Name-Realm for every player",
    body = "Names marked (?) are missing a realm. RGM needs it to tell"
        .. " characters with the same name apart."
        .. "\n\nIf the marked players are from different realms, drag"
        .. " each player onto their (?) slot and save each corrected layout."
        .. "\n\nIf they all share a realm, use the picker on the right"
        .. " to choose the realm of the character that created the layouts."
        .. ' Click "Repair All Layouts" to add that realm to every (?)'
        .. " slot in this profile's saved layouts and on the current board.",
}

namespace.ChangelogHighlights = {
    ["12.1.7-20"] = {
        {
            title = "Player storage is now fully realm-aware",
            body = "Save a layout on Stormrage and open it on Illidan."
                .. " RGM matches the same players even when characters share"
                .. " a name. Hover over a player on the grid to see their"
                .. " full Name-Realm."
                .. "\n\nIf your current profile contains player names"
                .. " without a realm, an IMPORTANT notice at the top of"
                .. " the changelog will walk you through the fix.",
            emphasis = "featured",
        },
    },
    ["12.1.7-19"] = {
        {
            title = "Invite from chat",
            body = "Use /rgm inv r to invite your imported roster or /rgm inv m to invite players from your grid, even before you open the RGM window.",
            emphasis = "featured",
        },
    },
}
