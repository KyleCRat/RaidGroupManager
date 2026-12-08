local _, namespace = ...

namespace.ChangelogHighlights = {
    ["12.1.7-19"] = {
        {
            title = "Invite from chat",
            body = "Use /rgm inv r to invite your imported roster or /rgm inv m to invite players from your grid, even before you open the RGM window.",
            emphasis = "featured",
        },
    },
    ["12.1.7-18"] = {
        {
            title = "Faster, confirmed group moves",
            body = "Apply advances when WoW confirms each move. It stops if a move fails and checks the final order before reporting success.",
            emphasis = "featured",
        },
        {
            title = "Split before entering the raid",
            body = "Set your raid difficulty before you split: Mythic uses the first four groups; Normal and Heroic use six."
                .. " Inside Mythic Flexible, both Split buttons use five groups.",
        },
        {
            title = "Fewer inspections",
            body = "RGM skips inspections when class and assigned role are enough. Reloading keeps known specs, so new members and spec changes get checked first.",
        },
        {
            title = "Choose assistants from the Guild tab",
            body = "Middle-click a guild member to mark or unmark them for automatic promotion. If you lead the raid, their assistant status updates immediately.",
        },
    },
}
