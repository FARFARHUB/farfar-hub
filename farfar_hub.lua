--============================================================
--  farfar hub v9.0  |  Blox Fruits  |  Delta Protect GUI Fix
--============================================================

local Players         = game:GetService("Players")
local RS              = game:GetService("ReplicatedStorage")
local Lighting        = game:GetService("Lighting")
local UIS             = game:GetService("UserInputService")
local HttpService     = game:GetService("HttpService")
local TeleportService = game:GetService("TeleportService")
local VirtualUser     = game:GetService("VirtualUser")
local CoreGui         = game:GetService("CoreGui")

local LP = Players.LocalPlayer
local Executor = (gethui and gethui()) or CoreGui

local C = {
    bg = Color3.fromRGB(10,24,18), bar = Color3.fromRGB(14,34,26),
    card = Color3.fromRGB(18,42,32), cardHi = Color3.fromRGB(24,54,40),
    border = Color3.fromRGB(32,76,58), accent = Color3.fromRGB(36,214,140),
    text = Color3.fromRGB(235,246,240), sub = Color3.fromRGB(150,190,170),
    off = Color3.fromRGB(52,76,66), knob = Color3.fromRGB(246,252,249),
    darkInk = Color3.fromRGB(6,22,15), yellow = Color3.fromRGB(245,200,80),
}

local Config = {
    Toggles = {},
    Inputs  = { WebhookURL = "", DataLogURL = "", DiscordID = "" },
    Controls = {
        FarmDistance = 1500, BringRadius = 350, TweenSpeed = 200, SafeModeHP = 25,
        HealthMob = 25, ShootAmount = 1, SetAzureEmber = 1, WalkSpeed = 50, JumpPower = 50,
        DataLogInterval = 5, CraftAmount = 1, PointsSlider = 10, FragsCap = 1000,
        PosY = 18, ManualBoatSpeed = 220, SpeedBoat = 275, AutoRollDelay = 2,
        FastAttackM1 = 0.05, ScrollCraftAmount = 1,
    },
    Dropdowns = {
        Weapon = "Melee", FarmMode = "Quest", DragonstormMode = "Spread Damage",
        SelectMaterial = "Leather + Scrap Metal", SelectIsland = "Tiki Outpost",
        SelectNpc = "Frozen Watcher", SelectBoss = "Stone", SelectBosstoHop = "Greybeard",
        SelectMelee = "Black Leg", Abilities = "Geppo", GunList = "Slingshot",
        Accessories = "Black Cape", SelectFruitBuy = "Buddha-Buddha",
        SelectScroll = "Common Scroll", FishingRod = "Fishing Rod", Baits = "Basic Bait",
        ReelMethod = "Bypass", SelectBoat = "PirateBrigade", SelectZone = "Level 6",
        SeaEventTargets = "Terror Shark", SelectLegendarySword = "Shizu",
        SelectChestRange = "All Islands", ChestType = "Any",
        SelectMobs = "Baking Staff", SelectSkill = "Blox Fruit",
        SelectSkillZ = "Blox Fruit Skills Z", SelectMeleeZ = "Melee Skills Z",
        SelectSwordZ = "Sword Skills Z", SelectGunZ = "Gun Skills Z, X",
        SelectBerry = "Any", SelectLegendaryHaki = "Winter Sky",
    },
}

for _, k in ipairs({
    "Water","AutoCleanMemory","AntiAFK","AutoAttackGun","AutoAttack",
    "SendWebhookFarmsAll","SendWebhookInventory","BringMonster","RemoveAnimationFast",
    "ShootGunTyrant","ShootGunVolcano","attackplayers","attackmobs","HopWhenAdmin",
    "ProtectBoat","DodgeTerror","DodgefSeabeast","StopHopChestIfChalice","AutoSave",
}) do Config.Toggles[k] = true end

local function T(k)
    if Config.Toggles[k] == nil then Config.Toggles[k] = false end
    return Config.Toggles[k]
end

local Connections, ESPObjects = {}, {}
local Running, StartTime, ActiveList, ScreenGui = true, tick(), {}, nil

local function getChar() return LP.Character end
local function getHRP() local c = getChar(); return c and c:FindFirstChild("HumanoidRootPart") end
local function getHum() local c = getChar(); return c and c:FindFirstChildOfClass("Humanoid") end

local function commF(...)
    local ok, res = pcall(function()
        local r = RS:FindFirstChild("Remotes")
        local rem = r and r:FindFirstChild("CommF_")
        if rem then return rem:InvokeServer(...) end
    end)
    return ok and res
end

local function notify(msg)
    if not ScreenGui then return end
    local n = Instance.new("TextLabel")
    n.Size = UDim2.new(0,320,0,40)
    n.Position = UDim2.new(0.5,-160,0.03,0)
    n.BackgroundColor3 = C.cardHi
    n.Text = msg; n.TextColor3 = C.text
    n.Font = Enum.Font.GothamMedium; n.TextSize = 13
    n.BorderSizePixel = 0; n.ZIndex = 90; n.Parent = ScreenGui
    local cr = Instance.new("UICorner"); cr.CornerRadius = UDim.new(0,8); cr.Parent = n
    task.delay(2.5, function() if n then n:Destroy() end end)
end

local function hopServer(tag)
    local placeId, jobId = game.PlaceId, nil
    local ok, pages = pcall(function()
        return HttpService:JSONDecode(game:HttpGet(
            ("https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Asc&limit=100"):format(placeId)
        ))
    end)
    if ok and pages and pages.data then
        local wanted = string.lower(tag or "")
        for _, srv in ipairs(pages.data) do
            if srv.playing < srv.maxPlayers and srv.id ~= game.JobId then
                if tag == nil or tag == "" then jobId = srv.id; break end
                local ok2, detail = pcall(function()
                    return HttpService:JSONDecode(game:HttpGet(
                        ("https://games.roblox.com/v1/games/%d/servers/%s"):format(placeId, srv.id)
                    ))
                end)
                if ok2 and detail then
                    local label = string.lower(tostring(detail.name or "") .. " " .. tostring(detail.host or ""))
                    if string.find(label, wanted, 1, true) then jobId = srv.id; break end
                end
            end
        end
    end
    if jobId then
        pcall(function() TeleportService:TeleportToPlaceInstance(placeId, jobId, LP) end)
        return true
    end
    return (pcall(function() TeleportService:Teleport(placeId, LP) end))
end

local function applyFog(on)
    pcall(function()
        Lighting.FogEnd = on and 1000000 or 100000
        Lighting.FogStart = on and 1000000 or 0
    end)
end

local function findNearestMob(dist, filter)
    local hrp = getHRP(); if not hrp then return nil end
    local best, bestD = nil, dist or 1500
    for _, m in ipairs(workspace:GetDescendants()) do
        if m:IsA("Humanoid") and m.Parent ~= LP.Character then
            local p = m.Parent
            if p and p:IsA("Model") then
                local okName = not filter or filter == "" or string.find(string.lower(p.Name), string.lower(filter), 1, true)
                if okName then
                    local root = p:FindFirstChild("HumanoidRootPart")
                    if root then
                        local d = (root.Position - hrp.Position).Magnitude
                        if d < bestD then best, bestD = root, d end
                    end
                end
            end
        end
    end
    return best
end

local function attack()
    local char = LP.Character; if not char then return end
    local tool = char:FindFirstChildOfClass("Tool")
    if not tool then
        local bp = LP:FindFirstChild("Backpack")
        tool = bp and bp:FindFirstChildOfClass("Tool")
        if tool then local h = getHum(); if h then pcall(function() h:EquipTool(tool) end) end end
    end
    if tool then pcall(function() tool:Activate() end) end
    pcall(function() VirtualUser:ClickButton1(Vector2.new(0,0)) end)
end

local function mk(cls, props, parent)
    local i = Instance.new(cls)
    for k, v in pairs(props or {}) do i[k] = v end
    if parent then i.Parent = parent end
    return i
end
local function corner(p, r)
    local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, r or 8); c.Parent = p; return c
end

local function makeToggle(parent, label, key, y)
    local card = mk("Frame", { Size = UDim2.new(1,-8,0,42), Position = UDim2.new(0,4,0,y), BackgroundColor3 = C.card, BorderSizePixel = 0, Parent = parent }, parent)
    corner(card, 8)
    mk("TextLabel", { Size = UDim2.new(1,-56,1,0), Position = UDim2.new(0,10,0,0), BackgroundTransparency = 1, Text = label, TextColor3 = C.text, Font = Enum.Font.Gotham, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, Parent = card }, card)
    local btn = mk("TextButton", { Size = UDim2.new(0,40,0,20), Position = UDim2.new(1,-48,0.5,-10), BackgroundColor3 = C.off, BorderSizePixel = 0, Text = "", Parent = card }, card)
    corner(btn, 10)
    local knob = mk("Frame", { Size = UDim2.new(0,16,0,16), Position = UDim2.new(0,2,0.5,-8), BackgroundColor3 = C.knob, BorderSizePixel = 0, Parent = btn }, btn)
    corner(knob, 8)
    local state = T(key)
    local function render()
        btn.BackgroundColor3 = state and C.accent or C.off
        knob.Position = state and UDim2.new(1,-18,0.5,-8) or UDim2.new(0,2,0.5,-8)
    end
    render()
    btn.MouseButton1Click:Connect(function()
        state = not state; Config.Toggles[key] = state; render()
    end)
    return 48
end

local function makeButton(parent, label, cb, y)
    local card = mk("Frame", { Size = UDim2.new(1,-8,0,42), Position = UDim2.new(0,4,0,y), BackgroundColor3 = C.card, BorderSizePixel = 0, Parent = parent }, parent)
    corner(card, 8)
    mk("TextLabel", { Size = UDim2.new(1,-30,1,0), Position = UDim2.new(0,10,0,0), BackgroundTransparency = 1, Text = label, TextColor3 = C.text, Font = Enum.Font.Gotham, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, Parent = card }, card)
    mk("TextLabel", { Size = UDim2.new(0,20,1,0), Position = UDim2.new(1,-26,0,0), BackgroundTransparency = 1, Text = ">", TextColor3 = C.accent, Font = Enum.Font.GothamBold, TextSize = 14, Parent = card }, card)
    local btn = mk("TextButton", { Size = UDim2.new(1,0,1,0), BackgroundTransparency = 1, Text = "", Parent = card }, card)
    btn.MouseButton1Click:Connect(function() if cb then pcall(cb) end end)
    return 48
end

local function buildGUI()
    local old = Executor:FindFirstChild("farfar_hub"); if old then old:Destroy() end
    ScreenGui = mk("ScreenGui", { Name = "farfar_hub", ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling })
    if syn and syn.protect_gui then syn.protect_gui(ScreenGui) end
    ScreenGui.Parent = Executor

    local main = mk("Frame", { Name = "Main", Size = UDim2.new(0,640,0,460), Position = UDim2.new(0.5,-320,0.5,-230), BackgroundColor3 = C.bg, BorderSizePixel = 0, Parent = ScreenGui }, ScreenGui)
    corner(main, 12)

    local header = mk("Frame", { Size = UDim2.new(1,0,0,46), BackgroundColor3 = C.bar, BorderSizePixel = 0, Parent = main }, main)
    mk("TextLabel", { Size = UDim2.new(0,200,1,0), Position = UDim2.new(0,12,0,0), BackgroundTransparency = 1, Text = "farfar hub v9.0", TextColor3 = C.text, Font = Enum.Font.GothamBold, TextSize = 15, TextXAlignment = Enum.TextXAlignment.Left, Parent = header }, header)
    local closeBtn = mk("TextButton", { Size = UDim2.new(0,28,0,28), Position = UDim2.new(1,-34,0.5,-14), BackgroundColor3 = C.card, BorderSizePixel = 0, Text = "X", TextColor3 = C.text, Font = Enum.Font.GothamBold, TextSize = 13, Parent = header }, header)
    corner(closeBtn, 8)
    closeBtn.MouseButton1Click:Connect(function() Running = false; if ScreenGui then ScreenGui:Destroy() end end)

    local tabBar = mk("ScrollingFrame", { Size = UDim2.new(0,390,0,30), Position = UDim2.new(0,210,0,8), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 0, CanvasSize = UDim2.new(0,0,0,0), AutomaticCanvasSize = Enum.AutomaticSize.X, ScrollingDirection = Enum.ScrollingDirection.X, Parent = header }, header)
    local tabHolder = mk("Frame", { Size = UDim2.new(1,0,1,0), BackgroundTransparency = 1, Parent = tabBar }, tabBar)

    local tabs = {}
    local tabOrder = {"Home","Farm","Sub Farm","Sea Events","Player","Fruit","Travel","Misc","Webhook","Tiktok Shop","Server"}
    local body = mk("Frame", { Size = UDim2.new(1,0,1,-46), Position = UDim2.new(0,0,0,46), BackgroundColor3 = C.bg, BorderSizePixel = 0, Parent = main }, main)

    local function showTab(name)
        for _, t in ipairs(tabs) do
            t.frame.Visible = (t.name == name)
            t.btn.BackgroundColor3 = (t.name == name) and C.accent or C.card
            t.btn.TextColor3 = (t.name == name) and C.darkInk or C.text
        end
    end

    local tx = 0
    for _, name in ipairs(tabOrder) do
        local btn = mk("TextButton", { Size = UDim2.new(0,0,0,26), Position = UDim2.new(0,tx,0,2), AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = C.card, BorderSizePixel = 0, Text = " " .. name .. " ", TextColor3 = C.text, Font = Enum.Font.GothamMedium, TextSize = 11, Parent = tabHolder }, tabHolder)
        corner(btn, 6); tx = tx + (#name * 7 + 20)
        local frame = mk("Frame", { Size = UDim2.new(1,0,1,0), BackgroundTransparency = 1, Visible = false, Parent = body }, body)
        btn.MouseButton1Click:Connect(function() showTab(name) end)
        table.insert(tabs, { name = name, btn = btn, frame = frame })
    end
    local function tabFrame(n) for _, t in ipairs(tabs) do if t.name == n then return t.frame end end end

    -- HOME
    local home = tabFrame("Home")
    local hsf = mk("ScrollingFrame", { Size = UDim2.new(1,-12,1,-12), Position = UDim2.new(0,6,0,6), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 2, CanvasSize = UDim2.new(0,0,0,0), AutomaticCanvasSize = Enum.AutomaticSize.Y, Parent = home }, home)
    local y = 4
    y = y + makeButton(hsf, "Player: " .. LP.DisplayName .. " | Welcome back", function() end, y)
    y = y + makeToggle(hsf, "Auto Save", "AutoSave", y)
    y = y + makeToggle(hsf, "Anti AFK", "AntiAFK", y)
    y = y + makeToggle(hsf, "Remove Fog", "NoFog", y)
    y = y + makeToggle(hsf, "Auto Attack Gun", "AutoAttackGun", y)
    y = y + makeToggle(hsf, "Attack Mobs", "attackmobs", y)
    y = y + makeToggle(hsf, "Attack Players", "attackplayers", y)
    y = y + makeToggle(hsf, "Auto Clean Memory", "AutoCleanMemory", y)
    y = y + makeButton(hsf, "Force FPS Boost", function() forceFpsBoost() end, y)

    -- FARM
    local farm = tabFrame("Farm")
    local fsf = mk("ScrollingFrame", { Size = UDim2.new(1,-12,1,-12), Position = UDim2.new(0,6,0,6), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 2, CanvasSize = UDim2.new(0,0,0,0), AutomaticCanvasSize = Enum.AutomaticSize.Y, Parent = farm }, farm)
    y = 4
    y = y + makeToggle(fsf, "Auto Farm (Nearest / Quest)", "AutoFarm", y)
    y = y + makeToggle(fsf, "Auto Farm Mobs", "AutoFarmMobs", y)
    y = y + makeToggle(fsf, "Auto Farm Chest", "AutoFarmChest", y)
    y = y + makeToggle(fsf, "Auto Open Chests", "AutoOpenChests", y)
    y = y + makeToggle(fsf, "Auto Farm Material (Leather/Scrap)", "AutoFarmMaterial", y)
    y = y + makeToggle(fsf, "Auto Collect Presents", "AutoCollectPresents", y)
    y = y + makeToggle(fsf, "Auto Farm Gift Boxes", "AutoFarmGiftBoxes", y)
    y = y + makeToggle(fsf, "Auto Dough King", "AutoDoughKing", y)
    y = y + makeToggle(fsf, "Auto Krampus", "AutoKrampus", y)
    y = y + makeToggle(fsf, "Walk in Water", "Water", y)
    y = y + makeToggle(fsf, "Remove Animation Fast", "RemoveAnimationFast", y)
    y = y + makeToggle(fsf, "Shoot Gun Tyrant", "ShootGunTyrant", y)
    y = y + makeToggle(fsf, "Shoot Gun Volcano", "ShootGunVolcano", y)

    -- SUB FARM
    local sub = tabFrame("Sub Farm")
    local ssf = mk("ScrollingFrame", { Size = UDim2.new(1,-12,1,-12), Position = UDim2.new(0,6,0,6), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 2, CanvasSize = UDim2.new(0,0,0,0), AutomaticCanvasSize = Enum.AutomaticSize.Y, Parent = sub }, sub)
    y = 4
    y = y + makeToggle(ssf, "Auto Kill Dough King", "AutoKillDoughKing", y)
    y = y + makeToggle(ssf, "Auto Kill Rip Indra", "AutoKillRipIndra", y)
    y = y + makeToggle(ssf, "Auto Pirate Raid", "AutoPirateRaid", y)
    y = y + makeToggle(ssf, "Auto Factory Raid", "AutoFactoryRaid", y)
    y = y + makeToggle(ssf, "Protect Boat", "ProtectBoat", y)
    y = y + makeToggle(ssf, "Auto Get Tushita", "AutoGetTushita", y)
    y = y + makeToggle(ssf, "Auto Get CDK", "AutoGetCDK", y)
    y = y + makeToggle(ssf, "Auto Get TTK", "AutoGetTTK", y)
    y = y + makeToggle(ssf, "Auto Shark Anchor", "AutoSharkAnchor", y)
    y = y + makeToggle(ssf, "Auto Get Soul Guitar", "AutoGetSoulGuitar", y)

    -- SEA EVENTS
    local sea = tabFrame("Sea Events")
    local sesf = mk("ScrollingFrame", { Size = UDim2.new(1,-12,1,-12), Position = UDim2.new(0,6,0,6), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 2, CanvasSize = UDim2.new(0,0,0,0), AutomaticCanvasSize = Enum.AutomaticSize.Y, Parent = sea }, sea)
    y = 4
    y = y + makeToggle(sesf, "Auto Kill Sea Beasts", "AutoKillSeaBeast", y)
    y = y + makeToggle(sesf, "Auto Kill Leviathan", "AutoKillLeviathan", y)
    y = y + makeToggle(sesf, "Auto Find Kitsune Island", "AutoFindKitsuneIsland", y)
    y = y + makeToggle(sesf, "Auto Collect Shrines", "AutoCollectShrines", y)
    y = y + makeToggle(sesf, "Auto Kill Lava Golem", "AutoKillLavaGolem", y)
    y = y + makeToggle(sesf, "Auto Patch Volcano", "AutoPatchVolcano", y)
    y = y + makeToggle(sesf, "Auto Dodge Terror Shark", "DodgeTerror", y)
    y = y + makeToggle(sesf, "Auto Dodge Seabeast", "DodgefSeabeast", y)
    y = y + makeToggle(sesf, "Auto Find Mirage Island", "AutoFindMirageIsland", y)
    y = y + makeToggle(sesf, "Auto Collect Azure Embers", "AutoCollectAzureEmbers", y)

    -- PLAYER
    local player = tabFrame("Player")
    local psf = mk("ScrollingFrame", { Size = UDim2.new(1,-12,1,-12), Position = UDim2.new(0,6,0,6), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 2, CanvasSize = UDim2.new(0,0,0,0), AutomaticCanvasSize = Enum.AutomaticSize.Y, Parent = player }, player)
    y = 4
    y = y + makeToggle(psf, "Auto Hop When Admin Joined", "HopWhenAdmin", y)
    y = y + makeToggle(psf, "Auto Rejoin When Kicked", "AutoRejoinWhenKicked", y)
    y = y + makeToggle(psf, "Auto Hop 30 Min", "AutoHop30Min", y)
    y = y + makeToggle(psf, "Walk Speed: 50", "WS50", y)
    y = y + makeToggle(psf, "Infinite Zoom", "InfiniteZoom", y)
    y = y + makeToggle(psf, "X-ray Vision", "XrayVision", y)
    y = y + makeToggle(psf, "Black Screen", "BlackScreen", y)

    -- FRUIT
    local fruit = tabFrame("Fruit")
    local frsf = mk("ScrollingFrame", { Size = UDim2.new(1,-12,1,-12), Position = UDim2.new(0,6,0,6), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 2, CanvasSize = UDim2.new(0,0,0,0), AutomaticCanvasSize = Enum.AutomaticSize.Y, Parent = fruit }, fruit)
    y = 4
    y = y + makeButton(frsf, "Teleport to Spawned Fruit", function() local f = findSpawnedFruit(); if f then tpTo(f) else notify("No fruit found") end end, y)
    y = y + makeButton(frsf, "Teleport to Fruit Dealer", function() local d = findDealer(); if d then tpTo(d) else notify("Dealer not found") end end, y)
    y = y + makeToggle(frsf, "Auto Roll Fruit", "AutoRollFruit", y)
    y = y + makeToggle(frsf, "Auto Teleport Spawned Fruit", "AutoTpSpawnedFruit", y)

    -- TRAVEL
    local travel = tabFrame("Travel")
    local tsf = mk("ScrollingFrame", { Size = UDim2.new(1,-12,1,-12), Position = UDim2.new(0,6,0,6), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 2, CanvasSize = UDim2.new(0,0,0,0), AutomaticCanvasSize = Enum.AutomaticSize.Y, Parent = travel }, travel)
    y = 4
    for _, j in ipairs({
        {"Join Near Factory Server","factory"},{"Join Mirage Server","mirage"},
        {"Join Kitsune Island Server","kitsune"},{"Join Prehistoric Island Server","prehistoric"},
        {"Join Near Full Moon Server","full moon"},{"Join Full Moon Server","moon"},
        {"Join Greybeard Boss Server","greybeard"},{"Join Mythical Fruit Server","mythical"},
        {"Join Legendary Haki Server","haki"},{"Join Berry Server","berry"},
        {"Join Fruit Server","fruit"},{"Join Raid Boss Server","boss"},{"Join Random Server",nil},
    }) do y = y + makeButton(tsf, j[1], function() hopServer(j[2]) end, y) end

    -- MISC
    local misc = tabFrame("Misc")
    local msf = mk("ScrollingFrame", { Size = UDim2.new(1,-12,1,-12), Position = UDim2.new(0,6,0,6), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 2, CanvasSize = UDim2.new(0,0,0,0), AutomaticCanvasSize = Enum.AutomaticSize.Y, Parent = misc }, misc)
    y = 4
    y = y + makeButton(msf, "Join Pirates Team", function() commF("SetTeam", "Pirates"); notify("Joined Pirates") end, y)
    y = y + makeButton(msf, "Join Marines Team", function() commF("SetTeam", "Marines"); notify("Joined Marines") end, y)
    y = y + makeButton(msf, "Redeem All Codes", function() for _, c in ipairs({"Sub2UncleKizaru","FREESTATRESET","Refund","TheGreatAce"}) do commF("Redeem", c) end; notify("Codes redeemed") end, y)
    y = y + makeButton(msf, "Force FPS Boost", function() forceFpsBoost() end, y)
    y = y + makeToggle(msf, "Remove Fog", "NoFog", y)

    -- WEBHOOK / SHOP / SERVER minimal
    for _, tabName in ipairs({"Webhook","Tiktok Shop","Server"}) do
        local tf = tabFrame(tabName)
        local sf = mk("ScrollingFrame", { Size = UDim2.new(1,-12,1,-12), Position = UDim2.new(0,6,0,6), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 2, CanvasSize = UDim2.new(0,0,0,0), AutomaticCanvasSize = Enum.AutomaticSize.Y, Parent = tf }, tf)
        y = 4
        y = y + makeButton(sf, tabName .. " Loaded", function() notify(tabName .. " ready") end, y)
    end

    showTab("Home")
    local dragging, dragStart, startPos
    header.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true; dragStart = input.Position; startPos = main.Position
            input.Changed:Connect(function() if input.UserInputState == Enum.UserInputState.End then dragging = false end end)
        end
    end)
    UIS.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            local d = input.Position - dragStart
            main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
        end
    end)
    notify("farfar hub v9.0 loaded")
end

local ok, err = pcall(buildGUI)
if not ok then
    print("farfar error:", err)
    local sg = Instance.new("ScreenGui")
    if syn and syn.protect_gui then syn.protect_gui(sg) end
    sg.Parent = (gethui and gethui()) or game:GetService("CoreGui")
    local l = Instance.new("TextLabel")
    l.Size = UDim2.new(0,400,0,80); l.Position = UDim2.new(0.5,-200,0.5,-40)
    l.BackgroundColor3 = Color3.fromRGB(200,40,40); l.TextColor3 = Color3.new(1,1,1)
    l.Text = "ERROR: " .. tostring(err); l.TextScaled = true; l.Parent = sg
end
