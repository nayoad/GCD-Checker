-- GCD-Checker: Logs and displays each detected GCD duration in seconds.
-- Entries are shown newest-first in a draggable on-screen frame.

-- Maximum number of GCD entries to keep in the list.
local MAX_ENTRIES = 30

-- Table that holds recent GCD durations (newest at index 1).
local gcdLog = {}

-- ---------------------------------------------------------------------------
-- UI Frame
-- ---------------------------------------------------------------------------

local frame = CreateFrame("Frame", "GCDCheckerFrame", UIParent, "BackdropTemplate")
frame:SetSize(220, 420)
frame:SetPoint("CENTER")
frame:SetMovable(true)
frame:EnableMouse(true)
frame:RegisterForDrag("LeftButton")
frame:SetScript("OnDragStart", frame.StartMoving)
frame:SetScript("OnDragStop", frame.StopMovingOrSizing)
frame:SetClampedToScreen(true)

frame:SetBackdrop({
    bgFile   = "Interface/Tooltips/UI-Tooltip-Background",
    edgeFile = "Interface/Tooltips/UI-Tooltip-Border",
    tile = true, tileSize = 16, edgeSize = 16,
    insets = { left = 4, right = 4, top = 4, bottom = 4 },
})
frame:SetBackdropColor(0, 0, 0, 0.85)
frame:SetBackdropBorderColor(0.6, 0.6, 0.6, 1)

-- Title bar label
local titleLabel = frame:CreateFontString(nil, "OVERLAY", "GameFontNormal")
titleLabel:SetPoint("TOP", frame, "TOP", 0, -8)
titleLabel:SetText("GCD Checker")

-- Scrolling list text
local listText = frame:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
listText:SetPoint("TOPLEFT",     frame, "TOPLEFT",     10, -28)
listText:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -10,  8)
listText:SetJustifyH("LEFT")
listText:SetJustifyV("TOP")
listText:SetText("No GCDs logged yet.")

-- ---------------------------------------------------------------------------
-- Display update
-- ---------------------------------------------------------------------------

local function UpdateDisplay()
    if #gcdLog == 0 then
        listText:SetText("No GCDs logged yet.")
        return
    end
    local lines = {}
    for i = 1, #gcdLog do
        lines[i] = string.format("%.4f s", gcdLog[i])
    end
    listText:SetText(table.concat(lines, "\n"))
end

-- ---------------------------------------------------------------------------
-- GCD detection
-- ---------------------------------------------------------------------------

-- Spell ID 61304 is the hidden "GCD" spell used as a reliable reference for
-- the global cooldown duration across all specialisations.
local GCD_SPELL_ID = 61304

-- Maximum duration (seconds) we accept as a genuine GCD; anything longer is
-- a real spell cooldown being returned for an unrelated reason and is ignored.
local GCD_MAX_DURATION = 1.6

local function CheckGCD()
    -- GetSpellCooldown returns: startTime, duration, enabled, modRate
    local _, duration = GetSpellCooldown(GCD_SPELL_ID)
    if duration and duration > 0 and duration <= GCD_MAX_DURATION then
        table.insert(gcdLog, 1, duration)
        if #gcdLog > MAX_ENTRIES then
            table.remove(gcdLog)
        end
        UpdateDisplay()
    end
end

-- ---------------------------------------------------------------------------
-- Event listener
-- ---------------------------------------------------------------------------

local eventFrame = CreateFrame("Frame")
eventFrame:RegisterEvent("UNIT_SPELLCAST_SUCCEEDED")
eventFrame:SetScript("OnEvent", function(_, _, unit)
    -- Only react to the player's own successful casts.
    if unit == "player" then
        -- Defer by one tick so the game has time to update cooldown data.
        C_Timer.After(0, CheckGCD)
    end
end)
