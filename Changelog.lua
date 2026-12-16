local addonName, namespace = ...
local addon = LibStub("AceAddon-3.0"):GetAddon("RaidGroupManager")
local controller

local function AddSavedRealms(addRealm)
    -- Inactive characters and profiles can still have older data shapes.
    local empty = {}
    local function Records(value)
        return type(value) == "table" and value or empty
    end

    -- AceDB uses "Name - Realm" and RGM uses "Name-Realm". Ignore templates
    -- like "~HEALER-PRIEST" and split only once so Azjol-Nerub stays intact.
    local function AddName(name, ownCharacter)
        if type(name) ~= "string" or name:sub(1, 1) == "~" then return end

        local realm = name:match("^[^-]+%-(.+)$")
        if realm then addRealm(strtrim(realm), ownCharacter) end
    end

    local function AddRoster(roster)
        for _, entry in pairs(Records(roster)) do
            AddName(Records(entry).normalizedName)
        end
    end

    local function AddSlots(slots)
        for _, name in pairs(Records(slots)) do
            AddName(name)
        end
    end

    -- AceDB can prune empty char records. Keep their profile keys too.
    local saved = addon.db.sv
    for key in pairs(Records(saved.profileKeys)) do
        AddName(key, true)
    end

    for key, data in pairs(Records(saved.char)) do
        local character = Records(data)
        AddName(key, true)
        AddRoster(character.importedRoster)

        for name in pairs(Records(character.rosterLeaders)) do
            AddName(name)
        end
    end

    for _, data in pairs(Records(saved.profiles)) do
        local profile = Records(data)
        AddRoster(profile.importedRoster)
        AddSlots(profile.gridState)

        for _, layout in pairs(Records(profile.layouts)) do
            AddSlots(Records(layout).slots)
        end

        for name in pairs(Records(profile.specCache)) do
            AddName(name)
        end
    end
end

local function GetRealmChoices()
    local current = addon:GetPlayerRealm()
    local choices, seen = {}, {}
    local function AddRealm(label, ownCharacter)
        local realm = addon:NormalizeRealm(label)
        if not realm then return end

        local key = C_Intl.ToLower(realm) or realm:lower()
        local choice = seen[key]
        if not choice then
            choice = { value = realm, label = label }
            choices[#choices + 1] = choice
            seen[key] = choice
        end

        if ownCharacter then choice.ownCharacter = true end
    end

    -- Prefer display names such as "Area 52" while storing "Area52".
    for realm in namespace.RepairRealmNames:gmatch("[^,\r\n]+") do
        AddRealm(realm)
    end

    AddRealm(current, true)
    for _, realm in ipairs(C_AutoComplete.GetAutoCompleteRealms()) do
        AddRealm(realm)
    end

    AddSavedRealms(AddRealm)

    table.sort(choices, function(left, right)
        if left.value == current then return right.value ~= current end
        if right.value == current then return false end
        if left.ownCharacter ~= right.ownCharacter then
            return left.ownCharacter == true
        end

        return left.label < right.label
    end)

    return choices
end

local function CreateLayoutRealmNotice()
    -- Share the choice between Settings and the popup for this session only.
    local selectedRealm
    local function GetSelectedRealm()
        return selectedRealm or addon:GetPlayerRealm()
    end

    local notice = CopyTable(namespace.LayoutRealmNotice)
    notice.isActive = function()
        return addon:HasMissingLayoutRealms()
    end

    notice.controls = {
        {
            type = "dropdown",
            getValue = GetSelectedRealm,
            options = {
                label = "Realm for (?) slots",
                placeholder = "Choose a realm",
                filterable = true,
                getChoices = GetRealmChoices,
                onChanged = function(realm)
                    selectedRealm = realm
                end,
            },
        },
        {
            type = "button",
            enabled = function()
                if not GetSelectedRealm() then
                    return false, "Choose a realm first."
                end

                return true
            end,
            successMessage = "Missing realms filled in.",
            options = {
                text = "Repair All Layouts",
                onClick = function()
                    return addon:RepairLayoutRealms(GetSelectedRealm())
                end,
            },
        },
    }

    return notice
end

function addon:InitializeChangelog()
    if controller then return end

    local release = CopyTable(namespace.ReleaseNotes)
    release.highlights = namespace.ChangelogHighlights[release.version] or {}

    controller = LibStub("LibChangelog-1.0"):Register(addonName, {
        displayName = "Raid Group Manager",
        release = release,
        importantNotices = { CreateLayoutRealmNotice() },
        context = function()
            return self.db:GetCurrentProfile()
        end,
        -- Read status and notice preferences are shared across characters/profiles.
        storage = {
            get = function(key)
                return self.db.global.changelog[key]
            end,
            set = function(key, value)
                self.db.global.changelog[key] = value
            end,
        },
    })

    local page = controller:CreateSettingsPage({
        measurementFrame = SettingsPanel:GetSettingsCanvas(),
    })
    local category =
        Settings.RegisterCanvasLayoutCategory(page, "Raid Group Manager")
    Settings.RegisterAddOnCategory(category)
end
