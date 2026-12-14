-- GlassSkin against a pretend game (no game needed): lua tests/smoke.lua
-- Every frame, texture and font string is a stand-in that accepts any call; the windows are made up from the names the skins look for.
local passed, failed = 0, 0
local function test(name, fn)
    local ok, err = pcall(fn)
    if ok then passed = passed + 1 else failed = failed + 1; print("FAIL " .. name .. ": " .. tostring(err)) end
end

local made = {}
local function Obj(kind, name)
    local o = { kind = kind, name = name, regions = {}, scripts = {}, hooks = {}, alpha = 1, shown = true, points = 0, enabled = true }
    made[#made + 1] = o
    -- like a real frame: methods answer, unknown fields are nil
    return setmetatable(o, { __index = function(t, k)
        if type(k) == "string" and (k:match("^Set") or k:match("^Get") or k:match("^Is") or k:match("^Clear") or k:match("^Register")
            or k:match("^Enable") or k:match("^Disable") or k:match("^Show") or k:match("^Hide") or k:match("^Create") or k:match("^Hook")) then
            return function() return nil end
        end
        return nil
    end })
end
local function Region(parent, kind)
    local r = Obj(kind)
    r.GetObjectType = function() return kind end
    r.SetAlpha = function(self, a) self.alpha = a end
    r.SetVertexColor = function(self, ...) self.colour = { ... } end
    r.SetTextColor = function(self, ...) self.colour = { ... } end
    r.SetShown = function(self, on) self.shown = on end
    r.Show = function(self) self.shown = true end
    r.Hide = function(self) self.shown = false end
    r.SetPoint = function(self) self.points = self.points + 1 end
    r.GetTexture = function() return 1 end
    if parent then parent.regions[#parent.regions + 1] = r end
    return r
end
local function Frame(kind, name, parent)
    local f = Obj(kind or "Frame", name)
    f.GetName = function() return name end
    f.GetObjectType = function() return kind or "Frame" end
    f.GetRegions = function(self) return (table.unpack or unpack)(self.regions) end
    f.CreateTexture = function(self) return Region(self, "Texture") end
    f.CreateFontString = function(self) return Region(self, "FontString") end
    f.SetScript = function(self, n, fn) self.scripts[n] = fn end
    f.HookScript = function(self, n, fn) self.hooks[n] = self.hooks[n] or {}; table.insert(self.hooks[n], fn) end
    f.IsShown = function(self) return self.shown end
    f.SetAlpha = function(self, a) self.alpha = a end
    f.IsEnabled = function(self) return self.enabled end
    f.GetID = function() return 1 end
    f.GetLeft = function() return 100 end
    f.GetRight = function() return 300 end
    f.GetTop = function() return 500 end
    f.GetBottom = function() return 200 end
    f.GetNormalTexture = function(self) self.normal = self.normal or Region(nil, "Texture"); return self.normal end
    f.GetFontString = function(self) self.fs = self.fs or Region(nil, "FontString"); return self.fs end
    if name then _G[name] = f end
    return f
end
local function Fire(f, n, ...) for _, fn in ipairs(f.hooks[n] or {}) do fn(f, ...) end end

-- the game around it
local hooked = {}
CreateFrame = function(kind, name) return Frame(kind, name) end
UIParent = Frame("Frame", "UIParent")
hooksecurefunc = function(a, b, c)
    if type(a) == "string" then hooked[a] = b else hooked[b] = c end
end
DEFAULT_CHAT_FRAME = { AddMessage = function(_, m) end }
SlashCmdList = {}
C_Timer = { After = function(_, fn) fn() end }
CreateColor = function(r, g, b, a) return { r = r, g = g, b = b, a = a } end
ITEM_QUALITY_COLORS = { [0] = { r = 0.6, g = 0.6, b = 0.6 }, [1] = { r = 1, g = 1, b = 1 }, [2] = { r = 0.1, g = 1, b = 0 }, [3] = { r = 0, g = 0.4, b = 0.9 }, [4] = { r = 0.6, g = 0.2, b = 0.9 } }
RAID_CLASS_COLORS = { PALADIN = { r = 0.96, g = 0.55, b = 0.73 } }
UnitClass = function() return "Paladin", "PALADIN" end
GetInventoryItemID = function(_, id) return 100 + id end
GetInventoryItemQuality = function() return 3 end
C_Container = { GetContainerItemInfo = function() return { quality = 4 } end }
GetItemInfo = function() return "Sword", "link", 4 end
PaperDollItemSlotButton_Update = function() end
ContainerFrame_Update = function() end
PanelTemplates_SelectTab = function() end
QuestLog_UpdateQuestDetails = function() end
SpellButton_UpdateButton = function() end
GameTooltip_SetBackdropStyle = function() end

-- made-up windows with the names the skins look for
local function Art(f, n) for _ = 1, n or 3 do Region(f, "Texture") end return f end
Art(Frame("Frame", "CharacterFrame"), 4)
Art(Frame("Frame", "PaperDollFrame"), 4)
Frame("Button", "CharacterFrameCloseButton")
for i = 1, 5 do Art(Frame("Button", "CharacterFrameTab" .. i), 6) end
for _, s in ipairs({ "Head", "Chest", "MainHand" }) do Frame("Button", "Character" .. s .. "Slot") end
Region(nil, "FontString"); CharacterNameText = Region(nil, "FontString")
Art(Frame("Frame", "ContainerFrame1"), 5)
Frame("Button", "ContainerFrame1CloseButton")
ContainerFrame1Name = Region(nil, "FontString")
for j = 1, 4 do Frame("Button", "ContainerFrame1Item" .. j) end
local tip = Frame("GameTooltip", "GameTooltip")
tip.NineSlice = Frame("Frame")
tip.GetItem = function() return "Sword", "link" end
Art(Frame("Frame", "QuestLogFrame"), 4)
Frame("Button", "QuestLogFrameCloseButton"); Frame("Button", "QuestLogFrameAbandonButton"); Frame("Button", "QuestFrameExitButton")
QuestLogQuestDescription = Region(nil, "FontString"); QuestLogQuestTitle = Region(nil, "FontString")
Art(Frame("Frame", "SpellBookFrame"), 4)
Frame("Button", "SpellBookCloseButton")
Dominos = {}; Frame("Frame", "MerchantFrame"); Frame("Frame", "SocialUIFrame"); do local a = Frame("Frame", "AuctionHouseFrame"); LeatherPanel = Region(a, "Texture"); LeatherPanel.GetSize = function() return 138, 433 end end; Frame("Frame", "StaticPopup1"); Frame("Frame", "GameMenuFrame"); do local b = Frame("Button", "MenuButton"); b.Left, b.Center, b.Right = Region(nil, "Texture"), Region(nil, "Texture"), Region(nil, "Texture"); GameMenuFrame.GetChildren = function() return b end end; Frame("Frame", "QuestFrame"); Frame("Frame", "GossipFrame"); Frame("Button", "CharacterMicroButton"); Frame("Frame", "DominosCharacterMicroButtonContainer"); Frame("Frame", "DominosFrameexp"); Frame("CheckButton", "DominosActionButton1"); DominosActionButton1.NormalTexture = Region(nil, "Texture")
Frame("Frame", "ChatFrame1"); ChatFrame1Background = Region(nil, "Texture"); Art(Frame("Button", "ChatFrame1Tab"), 3)
Art(Frame("Button", "SpellBookFrameTabButton1"), 3)
Frame("Button", "SpellButton1"); SpellButton1SubSpellName = Region(nil, "FontString")
Art(Frame("CheckButton", "SpellBookSkillLineTab1"), 2)
Art(Frame("Frame", "WorldMapFrame"), 2); WorldMapFrameBg = Region(nil, "Texture")

local ns = {}
for _, file in ipairs({ "GlassSkin/Core.lua", "GlassSkin/Deep.lua", "GlassSkin/Skins.lua", "GlassSkin/Options.lua" }) do
    assert(loadfile(file))("GlassSkin", ns)
end
local G = ns.G
-- the event frame is the first frame Core made
local events
for _, o in ipairs(made) do if o.scripts and o.scripts.OnEvent and not events then events = o end end

test("loads, and every window is skinned at login with nothing going wrong", function()
    events.scripts.OnEvent(events, "ADDON_LOADED", "GlassSkin")
    events.scripts.OnEvent(events, "PLAYER_LOGIN")
    for _, w in ipairs(G.WINDOWS) do
        assert(G.done[w.key], w.key .. " not done: " .. tostring(G.problems[w.key]))
    end
end)
test("black quest names in the NPC window are made light", function()
    local line = Region(nil, "FontString")
    local text = "|cff000000The Sunken Temple|r"
    line.GetText = function() return text end
    line.SetText = function(_, v) text = v end
    line.GetTextColor = function() return 0, 0, 0 end
    GossipFrame.GetChildren = function() local c = Frame("Button"); c.GetRegions = function() return line end; return c end
    for _, o in ipairs(made) do
        if o.scripts and o.scripts.OnUpdate then o.scripts.OnUpdate(o, 1.5) end
    end
    GossipFrame.GetChildren = nil
    assert(text == "|cffedf2ffThe Sunken Temple|r", text)
    assert(line.colour and line.colour[1] > 0.9, "dark colour lifted")
end)
test("the other windows are dressed once they are shown", function()
    for _, o in ipairs(made) do
        if o.scripts and o.scripts.OnUpdate then o.scripts.OnUpdate(o, 1.5) end
    end
    assert(MerchantFrame.glass, "vendor in glass: " .. tostring(G.problems.npc))
    assert(LeatherPanel.alpha == 0, "leather panel gone")
    assert(SocialUIFrame.glass, "friends window in glass: " .. tostring(G.problems.social))
    assert(StaticPopup1.glass, "popup in glass: " .. tostring(G.problems.menus))
    assert(GameMenuFrame.glass, "game menu in glass")
    assert(MenuButton.glassPill, "menu button is a glass pill")
end)
test("the game's art is hidden and the glass is in its place", function()
    for _, r in ipairs(CharacterFrame.regions) do
        if not r.glassOwn then assert(r.alpha == 0, "art left showing") end
    end
    assert(DominosActionButton1.glassSlot and DominosActionButton1.NormalTexture.alpha == 0, "Dominos button in glass")
    assert(CharacterMicroButton.glassSlot and DominosFrameexp.glassSlot, "menu button and XP strip in glass")
    assert(QuestFrame.glass and GossipFrame.glass, "NPC quest windows in glass")
    assert(ChatFrame1.glass and ChatFrame1Background.alpha == 0, "chat in glass")
    assert(CharacterFrame.glass and SpellBookFrame.glass and QuestLogFrame.glass and ContainerFrame1.glass and GameTooltip.glass)
    assert(GameTooltip.NineSlice.alpha == 0, "tooltip border hidden")
end)
test("gear and bag items glow in their quality colour", function()
    local s = CharacterHeadSlot.glassSlot
    assert(s and s.glow.shown and s.glow.colour[3] == 0.9, "rare gear glows blue")
    Fire(ContainerFrame1, "OnShow")
    assert(ContainerFrame1Item1.glassSlot.glow.colour[1] == 0.6, "epic bag item glows purple")
    G.SlotQuality(ContainerFrame1Item2, nil)
    assert(not ContainerFrame1Item2.glassSlot.glow.shown, "empty slot has no glow")
end)
test("an item tooltip takes the item's quality colour on its edge", function()
    if hooked.OnTooltipSetItem then hooked.OnTooltipSetItem(GameTooltip) end
    Fire(GameTooltip, "OnTooltipSetItem")
    local c = GameTooltip.glass.edge.top[1].colour
    assert(c[1] == 0.6 and c[3] == 0.9, "epic edge")
    Fire(GameTooltip, "OnTooltipCleared")
    assert(GameTooltip.glass.edge.top[1].colour[1] == 1, "back to plain")
end)
test("the chosen tab is drawn in the accent colour, and a new colour reaches it", function()
    CharacterFrameTab1.enabled = false
    G.RefreshTabs()
    local c = CharacterFrameTab1.glassEdge.parts[1].colour
    assert(math.abs(c[1] - 0.498) < 0.01, "teal")
    G.db.accent = 6; G.Repaint()
    c = CharacterFrameTab1.glassEdge.parts[1].colour
    assert(math.abs(c[1] - 0.941) < 0.01, "red")
    G.db.classColour = true; G.Repaint()
    c = CharacterFrameTab1.glassEdge.parts[1].colour
    assert(math.abs(c[1] - 0.96) < 0.01, "class colour")
end)
test("quest text is lightened for the dark glass", function()
    Fire(QuestLogFrame, "OnShow")
    assert(QuestLogQuestDescription.colour[1] > 0.7, "light text")
end)
test("a window switched off is left alone", function()
    G.db.windows.spells = false; G.done.spells = nil
    SpellBookFrame.glass = nil
    G.ApplyAll()
    assert(not SpellBookFrame.glass)
end)
test("/glass fit moves a panel and remembers it; status and help say something", function()
    local said = {}
    DEFAULT_CHAT_FRAME = { AddMessage = function(_, m) said[#said + 1] = m end }
    SlashCmdList.GLASSSKIN("fit character 10 14 30 70")
    assert(G.db.insets.character[2] == 14)
    SlashCmdList.GLASSSKIN("fit character reset")
    assert(G.db.insets.character == nil)
    SlashCmdList.GLASSSKIN("status"); SlashCmdList.GLASSSKIN("what")
    assert(#said >= 6)
end)

test("a window of the newer kind: its border and inset art are hidden and the glass fills the frame", function()
    local f = Art(Frame("Frame", "NewStyleWindow"), 2)
    f.NineSlice = Art(Frame("Frame"), 4)
    f.Inset = Art(Frame("Frame"), 2); f.Inset.NineSlice = Frame("Frame")
    f.Bg = Region(nil, "Texture")
    G.Strip(f)
    assert(f.NineSlice.alpha == 0 and f.Bg.alpha == 0 and f.Inset.NineSlice.alpha == 0, "art hidden")
    for _, r in ipairs(f.Inset.regions) do assert(r.alpha == 0) end
    assert(G.Modern(f))
    G.Diag("test", f)
    assert(G.db.report.test.modern and G.db.report.test.art:find("NineSlice"))
end)

test("a window's pieces are written down, and windows that load later are watched", function()
    G.Dump("CharacterFrame", CharacterFrame)
    local lines = G.db.dumps.CharacterFrame
    assert(#lines > 3 and lines[1]:find("CharacterFrame"), "dump made")
    G.Watch()
    assert(CharacterFrame.hooks.OnShow, "watched")
end)

test("a newer window is dressed by the names of its art: frames hidden, tabs as pills, the chosen side tab in the accent colour, icons left alone", function()
    local function Atlas(parent, name) local r = Region(parent, "Texture"); r.GetAtlas = function() return name end; return r end
    local w = Frame("Frame", "PlayerSpellsFrame"); w.NineSlice = Frame("Frame")
    local edge = Atlas(w.NineSlice, "UI-Frame-Metal-EdgeTop")
    local page = Atlas(w, "spellbook-Page-Left-C60")
    local tree = Frame("Frame"); local icon = Atlas(tree, "talents-node-circle-gray")
    local tab = Frame("Button"); w.Tab1 = tab
    local left = Atlas(tab, "uiframe-tab-left"); local act = Atlas(tab, "uiframe-activetab-left")
    local side = Frame("Frame"); local sel = Atlas(side, "common-sidetab-selected")
    w.GetChildren = function() return w.NineSlice, tab, side, tree end
    G.done.spells = nil; G.db.windows.spells = true
    G.ApplyAll()
    assert(G.done.spells, "spells window dressed")
    assert(edge.alpha == 0 and page.alpha == 0 and left.alpha == 0 and act.alpha == 0, "frame, page and tab art hidden")
    assert(icon.alpha == 1 and not icon.colour, "talent nodes untouched")
    assert(tab.glassFill and tab.glassEdge, "tab is a glass pill")
    local r = G.Accent()
    assert(sel.colour and math.abs(sel.colour[1] - r) < 0.01, "chosen side tab in the accent colour")
    assert(G.Rule("Options_List_Active") == "accent" and G.Rule("minimal-scrollbar-track-top") == "glass" and G.Rule("Coin-Gold") == nil)
end)

test("dark parchment ink in a window is lightened; coloured text keeps its colour", function()
    local f = Frame("Frame")
    local ink = Region(f, "FontString"); ink.GetTextColor = function() return 0.25, 0.1, 0 end
    local gold = Region(f, "FontString"); gold.GetTextColor = function() return 1, 0.82, 0 end
    G.Deep(f)
    assert(ink.colour and ink.colour[1] > 0.7, "ink lightened")
    assert(not gold.colour, "gold left alone")
end)

test("another addon's copy of the game's parchment (a file of the same name) is hidden too", function()
    local f = Frame("Frame")
    local page = Region(f, "Texture"); page.GetTexture = function() return "Interface\\AddOns\\Spoken_Places\\Textures\\Art\\QuestDetailsBackgrounds" end
    local pic = Region(f, "Texture"); pic.GetTexture = function() return "Interface\\AddOns\\Spoken_Places\\Textures\\Places\\Stormwind" end
    G.Deep(f)
    assert(page.alpha == 0, "parchment hidden")
    assert(pic.alpha == 1, "picture kept")
end)

test("words the game hides from addons do not leave the rest of a window dark", function()
    local function Line(text, r, g, b)
        local line = Region(nil, "FontString")
        line.GetText = function() return text end
        line.SetText = function(_, v) text = v end
        line.GetTextColor = function() return r, g, b end
        return line, function() return text end
    end
    local hidden = Line("SECRET", 0, 0, 0)
    local after, say = Line("|cff000000Turn in|r |cff3f2a14brown|r |cffffd100gold|r", 0, 0, 0)
    local realFind, realGsub = string.find, string.gsub
    string.gsub = function(s, ...) if s == "SECRET" then error("secret string value") end return realGsub(s, ...) end
    QuestFrame.GetRegions = function() return hidden, after end
    for _, o in ipairs(made) do if o.scripts and o.scripts.OnUpdate then o.scripts.OnUpdate(o, 1.5) end end
    string.gsub, QuestFrame.GetRegions = realGsub, nil
    assert(after.colour and after.colour[1] > 0.9, "the next line is lifted")
    assert(hidden.colour and hidden.colour[1] > 0.7, "a hidden line still gets a light colour")
    assert(say() == "|cffedf2ffTurn in|r |cffedf2ffbrown|r |cffffd100gold|r", say())
end)

test("a quest ready to hand in is green in the quest log, gray or not", function()
    local function Line(quest, text)
        local b = Frame("Button"); b.questID = quest
        b.Text = Region(nil, "FontString"); b.Text.colour = { 0.5, 0.5, 0.5 }
        b.Text.GetText = function() return text end
        b.Text.SetText = function(_, v) text = v end
        return b, function() return text end
    end
    local done, say = Line(7, "|cff808080[12] Done one|r")
    local open = Line(8, "Open one")
    local map = Frame("Frame", "QuestMapFrame")
    map.GetChildren = function() return done, open end
    C_QuestLog = { IsComplete = function(q) return q == 7 end }
    for _, o in ipairs(made) do if o.scripts and o.scripts.OnUpdate then o.scripts.OnUpdate(o, 1.5) end end
    assert(done.Text.colour[2] == 1 and done.Text.colour[1] < 0.5, "green")
    assert(say() == "[12] Done one", say())
    assert(open.Text.colour[1] == 0.5, "not ready: left alone")
    _G.QuestMapFrame = nil
end)
print(passed .. " passed, " .. failed .. " failed")
if failed > 0 then os.exit(1) end
