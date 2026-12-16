local addon = LibStub("AceAddon-3.0"):GetAddon("RaidGroupManager")

local PixelPerfect = addon.PixelPerfect
local FONT = addon.FONT
local UI_SPACING = addon.UI_SPACING

local FORMAT_BUTTON_HEIGHT = 20
local IMPORT_BUTTON_HEIGHT = 24

local FORMAT_PAIRED = 1
local FORMAT_HORIZONTAL = 2
local FORMAT_VERTICAL = 3
local FORMAT_ENCODED = 4

local SEPARATOR = "    " -- 4 spaces
local EMPTY_PLACEHOLDER = "-"

-- Slot value for export: use "-" placeholder for empty slots so column
-- structure is preserved when re-importing
local function ExportName(name)
    if not name or name == "" then return EMPTY_PLACEHOLDER end

    return name
end

-- Export formatting functions

local function ExportPaired(slots)
    local lines = {}
    for pair = 0, 3 do
        local g1 = pair * 2 + 1
        local g2 = pair * 2 + 2
        for p = 1, 5 do
            local name1 = ExportName(slots[(g1 - 1) * 5 + p])
            local name2 = ExportName(slots[(g2 - 1) * 5 + p])
            table.insert(lines, name1 .. SEPARATOR .. name2)
        end
        if pair < 3 then table.insert(lines, "") end
    end

    return table.concat(lines, "\n")
end

local function ExportHorizontal(slots)
    local lines = {}
    for p = 1, 5 do
        local cols = {}
        for g = 1, 8 do
            table.insert(cols, ExportName(slots[(g - 1) * 5 + p]))
        end
        table.insert(lines, table.concat(cols, SEPARATOR))
    end

    return table.concat(lines, "\n")
end

local function ExportVertical(slots)
    local lines = {}
    for g = 1, 8 do
        for p = 1, 5 do
            table.insert(lines, ExportName(slots[(g - 1) * 5 + p]))
        end
        if g < 8 then table.insert(lines, "") end
    end

    return table.concat(lines, "\n")
end

local function ExportEncoded(slots)
    local serialized = addon:Serialize(slots)

    return "RGM1" .. serialized
end

-- Import parsing functions

local function SplitLines(text)
    local lines = {}
    for line in text:gmatch("[^\r\n]+") do
        table.insert(lines, line)
    end

    return lines
end

-- Split a line on whitespace. WoW character names never contain spaces
-- so any whitespace is a column boundary.
local function SplitColumns(line)
    local parts = {}
    for part in line:gmatch("%S+") do
        table.insert(parts, part)
    end

    return parts
end

-- Convert imported cell value: treat "-" placeholder as empty
local function ImportName(value)
    if not value or value == "" or value == EMPTY_PLACEHOLDER then return "" end

    return value
end

local function TryImportEncoded(text)
    if not text:find("^RGM1") then return nil end

    local data = text:sub(5)
    local success, slots = addon:Deserialize(data)
    if not success then return nil end

    if type(slots) ~= "table" then return nil end

    local result = {}
    for i = 1, 40 do
        result[i] = ImportName(slots[i])
    end

    return result
end

local function TryImportText(text)
    local lines = SplitLines(text)
    if #lines == 0 then return nil end

    local firstLineParts = SplitColumns(lines[1])

    -- Horizontal: 5 lines with 8 columns
    if #lines >= 5 and #firstLineParts >= 8 then
        local slots = {}
        for p = 1, 5 do
            local parts = SplitColumns(lines[p])
            for g = 1, 8 do
                slots[(g - 1) * 5 + p] = ImportName(parts[g])
            end
        end

        return slots
    end

    -- Paired: lines with 2 columns, groups of 5
    if #firstLineParts == 2 then
        local slots = {}
        local nameLines = {}
        for _, line in ipairs(lines) do
            local trimmed = strtrim(line)
            if trimmed ~= "" then table.insert(nameLines, trimmed) end
        end

        if #nameLines >= 20 then
            for pair = 0, 3 do
                local g1 = pair * 2 + 1
                local g2 = pair * 2 + 2
                for p = 1, 5 do
                    local lineIdx = pair * 5 + p
                    local parts = SplitColumns(nameLines[lineIdx])
                    slots[(g1 - 1) * 5 + p] = ImportName(parts[1])
                    slots[(g2 - 1) * 5 + p] = ImportName(parts[2])
                end
            end

            return slots
        end
    end

    -- Vertical: one name per line
    local allNames = {}
    for _, line in ipairs(lines) do
        local trimmed = strtrim(line)
        if trimmed ~= "" then table.insert(allNames, trimmed) end
    end

    if #allNames >= 1 then
        local slots = {}
        for i = 1, math.min(40, #allNames) do
            slots[i] = ImportName(allNames[i])
        end

        for i = #allNames + 1, 40 do
            slots[i] = ""
        end

        return slots
    end

    return nil
end

-- Modal window creation

local function CreateModalFrame(title, width, height)
    local frame, titleBar = addon.CreateWindowFrame(title, width, height)
    frame:SetMovable(true)
    titleBar:EnableMouse(true)

    titleBar:SetScript("OnMouseDown", function(_, button)
        if button == "LeftButton" then frame:StartMoving() end
    end)

    titleBar:SetScript("OnMouseUp", function()
        frame:StopMovingOrSizing()
        PixelPerfect.SnapCurrentPoint(frame)
    end)

    return frame
end

local function CreateMultiLineEditBox(
    parent,
    topOffset,
    bottomOffset,
    placeholderText
)
    -- Background behind the scroll area
    local bg = CreateFrame("Frame", nil, parent)

    local scrollFrame = addon.CreateScrollFrame(bg)

    local editBox = CreateFrame("EditBox", nil, scrollFrame)
    editBox:SetMultiLine(true)
    editBox:SetScript("OnEscapePressed", function(self)
        self:ClearFocus()
    end)
    editBox:SetScript("OnEditFocusGained", function(self)
        self:HighlightText()
    end)

    scrollFrame:SetScrollChild(editBox)
    addon.StyleEditBox(editBox, placeholderText, {
        multiline = true,
        surface = bg,
    })
    scrollFrame.bg = bg

    -- Catch clicks in the empty area below text and redirect to editBox
    scrollFrame:EnableMouse(true)
    scrollFrame:SetScript("OnMouseDown", function()
        editBox:SetFocus()
    end)

    PixelPerfect.RegisterLayout(bg, function()
        bg:ClearAllPoints()
        PixelPerfect.Point(
            bg,
            "TOPLEFT",
            parent,
            "TOPLEFT",
            UI_SPACING,
            -(addon.TITLE_HEIGHT + topOffset)
        )
        PixelPerfect.Point(
            bg,
            "BOTTOMRIGHT",
            parent,
            "BOTTOMRIGHT",
            -UI_SPACING,
            bottomOffset
        )

        scrollFrame:ClearAllPoints()
        PixelPerfect.Point(scrollFrame, "TOPLEFT", bg, "TOPLEFT", 4, -4)
        PixelPerfect.Point(
            scrollFrame,
            "BOTTOMRIGHT",
            bg,
            "BOTTOMRIGHT",
            -22,
            4
        )
        editBox:SetWidth(
            math.max(PixelPerfect.Scale(editBox, 1, 1), scrollFrame:GetWidth())
        )
    end)

    return scrollFrame, editBox
end

-- Export window

function addon:ShowExportWindow()
    if not self:CheckGridRealms() then return end

    if self.exportFrame then
        self.exportFrame:Show()
        self:UpdateExportText()

        return
    end

    local frame = CreateModalFrame("Export Layout", 500, 400)
    self.exportFrame = frame
    self.exportFormat = FORMAT_PAIRED

    -- Format buttons (styled buttons, not radio buttons)
    local formatButtons = {}
    local formats = {
        { id = FORMAT_PAIRED, label = "Paired" },
        { id = FORMAT_HORIZONTAL, label = "Horizontal" },
        { id = FORMAT_VERTICAL, label = "Vertical" },
        { id = FORMAT_ENCODED, label = "Encoded" },
    }

    for _, fmt in ipairs(formats) do
        local btn =
            addon.CreateStyledButton(frame, 80, FORMAT_BUTTON_HEIGHT, fmt.label)
        btn.label:SetFont(FONT, 10, "OUTLINE")

        btn.formatId = fmt.id
        formatButtons[fmt.id] = btn

        btn:SetScript("OnClick", function(self)
            addon.exportFormat = self.formatId
            addon:UpdateExportFormatButtons()
            addon:UpdateExportText()
        end)
    end

    self.exportFormatButtons = formatButtons

    -- Text area
    local exportEditTop = UI_SPACING + FORMAT_BUTTON_HEIGHT + UI_SPACING
    local _, editBox = CreateMultiLineEditBox(
        frame,
        exportEditTop,
        UI_SPACING,
        "Exported layout data"
    )
    self.exportEditBox = editBox

    PixelPerfect.RegisterLayout(frame, function()
        local previousButton

        for _, format in ipairs(formats) do
            local button = formatButtons[format.id]
            button:ClearAllPoints()

            if previousButton then
                PixelPerfect.Point(
                    button,
                    "LEFT",
                    previousButton,
                    "RIGHT",
                    UI_SPACING,
                    0
                )
            else
                PixelPerfect.Point(
                    button,
                    "TOPLEFT",
                    frame,
                    "TOPLEFT",
                    UI_SPACING,
                    -(addon.TITLE_HEIGHT + UI_SPACING)
                )
            end

            previousButton = button
        end
    end)

    self:UpdateExportFormatButtons()
    frame:Show()
    self:UpdateExportText()
end

function addon:UpdateExportFormatButtons()
    if not self.exportFormatButtons then return end

    for id, btn in pairs(self.exportFormatButtons) do
        if id == self.exportFormat then
            btn.bg:SetVertexColor(0.2, 0.2, 0.2, 0.9)
        else
            btn.bg:SetVertexColor(0.1, 0.1, 0.1, 0.9)
        end
    end
end

function addon:UpdateExportText()
    if not self.exportEditBox then return end
    if not self:CheckGridRealms() then
        self.exportEditBox:SetText("")

        return
    end

    local slots = self:GetGridState()
    local text

    if self.exportFormat == FORMAT_PAIRED then
        text = ExportPaired(slots)
    elseif self.exportFormat == FORMAT_HORIZONTAL then
        text = ExportHorizontal(slots)
    elseif self.exportFormat == FORMAT_VERTICAL then
        text = ExportVertical(slots)
    elseif self.exportFormat == FORMAT_ENCODED then
        text = ExportEncoded(slots)
    end

    self.exportEditBox:SetText(text or "")
    self.exportEditBox:SetCursorPosition(0)
    self.exportEditBox:HighlightText()
    self.exportEditBox:SetFocus()
end

-- Import window

function addon:ShowImportWindow()
    if self.importFrame then
        self.importFrame:Show()
        self.importEditBox:SetText("")
        self.importEditBox:SetFocus()

        return
    end

    local frame = CreateModalFrame("Import Layout", 500, 400)
    frame:SetFrameLevel(frame:GetFrameLevel() + 20)
    self.importFrame = frame

    local importFooterHeight = UI_SPACING + IMPORT_BUTTON_HEIGHT + UI_SPACING
    local _, editBox = CreateMultiLineEditBox(
        frame,
        UI_SPACING,
        importFooterHeight,
        "Paste layout data here"
    )
    self.importEditBox = editBox

    local importBtn =
        addon.CreateStyledButton(frame, 80, IMPORT_BUTTON_HEIGHT, "Import")
    importBtn:SetScript("OnClick", function()
        self:DoImport()
    end)

    PixelPerfect.RegisterLayout(frame, function()
        importBtn:ClearAllPoints()
        PixelPerfect.Point(
            importBtn,
            "BOTTOMRIGHT",
            frame,
            "BOTTOMRIGHT",
            -UI_SPACING,
            UI_SPACING
        )
    end)

    frame:Show()
    editBox:SetFocus()
end

-- Import prompt for naming
StaticPopupDialogs["RGM_IMPORT_LAYOUT"] = {
    text = "Enter a name for the imported layout.%s",
    button1 = "Save",
    button2 = "Cancel",
    hasEditBox = true,
    editBoxWidth = 200,
    OnAccept = function(self)
        local name = self.EditBox:GetText()
        if name and strtrim(name) ~= "" then
            addon:FinishImport(strtrim(name))
        end
    end,
    OnShow = function(self)
        addon.SetEditBoxPlaceholder(self.EditBox, "Imported layout name")
        self.EditBox:SetFocus()
    end,
    timeout = 0,
    whileDead = true,
    hideOnEscape = true,
    preferredIndex = 3,
}

function addon:DoImport()
    local text = self.importEditBox:GetText()
    if not text or strtrim(text) == "" then
        self:Print("Nothing to import.")

        return
    end

    local slots = TryImportEncoded(text)
    if not slots then slots = TryImportText(text) end

    if not slots then
        self:Print("Could not parse import data. Check the format.")

        return
    end

    local realmHint = ""
    for index = 1, 40 do
        local value = slots[index]
        if type(value) ~= "string" then
            self:Print("Invalid layout entry in slot " .. index .. ".")

            return
        end

        if value ~= "" and not self:DecodeTemplate(value) then
            if self:IsUnqualifiedName(value) and realmHint == "" then
                local realm = self:GetPlayerRealm()
                if not realm then
                    self:Print(
                        "Your realm is unavailable. Try the import again after login."
                    )

                    return
                end

                realmHint = "\nNames without a realm will use " .. realm .. "."
            end

            local name = self:NormalizeName(value)
            if not name then
                self:Print("Invalid player name in slot " .. index .. ".")

                return
            end

            slots[index] = name
        end
    end

    self.pendingImportSlots = slots
    StaticPopup_Show("RGM_IMPORT_LAYOUT", realmHint)
end

function addon:FinishImport(name)
    if not self.pendingImportSlots then return end

    local layout, reason =
        self:CreateLayoutRecord(name, self.pendingImportSlots)
    if not layout then
        self:ReportLayoutCreationError(name, reason)

        return
    end

    self:SetSelectedLayout(layout)
    self:LoadLayoutToGrid(layout)
    self:Print("Layout imported: " .. name)

    self.pendingImportSlots = nil

    if self.importFrame then self.importFrame:Hide() end
end
