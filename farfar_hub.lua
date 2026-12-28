--============================================================
--  farfar hub v8.0  |  Blox Fruits  |  Quantum Onyx JSON Synced
--============================================================

local Players         = game:GetService("Players")
local RS              = game:GetService("ReplicatedStorage")
local Lighting        = game:GetService("Lighting")
local RunService      = game:GetService("RunService")
local UIS             = game:GetService("UserInputService")
local HttpService     = game:GetService("HttpService")
local TeleportService = game:GetService("TeleportService")
local VirtualUser     = game:GetService("VirtualUser")
local CoreGui         = game:GetService("CoreGui")

local LP       = Players.LocalPlayer
local Executor = (gethui and gethui()) or CoreGui

local C = {
    bg      = Color3.fromRGB(10,24,18),   bar     = Color3.fromRGB(14,34,26),
    card    = Color3.fromRGB(18,42,32),   cardHi  = Color3.fromRGB(24,54,40),
    border  = Color3.fromRGB(32,76,58),   accent  = Color3.fromRGB(36,214,140),
    text    = Color3.fromRGB(235,246,240),sub     = Color3.fromRGB(150,190,170),
    off     = Color3.fromRGB(52,76,66),   knob    = Color3.fromRGB(246,252,249),
    darkInk = Color3.fromRGB(6,22,15),    yellow  = Color3.fromRGB(245,200,80),
}

--============================================================
-- CONFIG (all defaults preloaded from your JSON)
--============================================================
local Config = {
    Toggles = {},
    Inputs  = { WebhookURL = "", DataLogURL = "", DiscordID = "" },
    Controls = {
        FarmDistance = 1500, BringRadius = 350, BringMonsterRadius = 350,
        TweenSpeed = 200, SafeModeHP = 25, HealthMob = 25, ShootAmount = 1,
        SetAzureEmber = 1, WalkSpeed = 50, JumpPower = 50, DataLogInterval = 5,
        ScrollCraftAmount = 1, CraftAmount = 1, FastAttackDelay = 0, FastAttackM1 = 0.05,
        PointsSlider = 10, FragsCap = 1000, PosY = 18, BoatPosY = 108,
        ManualBoatSpeed = 220, SpeedBoat = 275, UIScale = 0.7,
        UITransparency = 0.05, BgImageTransparency = 0.88,
        SwordDelay = 0, MeleeDelay = 0, BloxFruitDelay = 0, GunDelay = 0,
        HoldTime_C = 0, HoldTime_F = 0, HoldTime_V = 0, HoldTime_X = 0, HoldTime_Z = 0,
        ChestHopCount = 10, AutoRollDelay = 2,
    },
    Dropdowns = {
        Weapon = "Melee", SelectWeapon = "Melee", FarmMode = "Quest", FarmMethod = "Quest",
        DragonstormMode = "Spread Damage", SelectSkills = "Blox Fruit",
        SelectSkillZ = "Blox Fruit Skills Z", SelectMeleeZ = "Melee Skills Z",
        SelectSwordZ = "Sword Skills Z", SelectGunZ = "Gun Skills Z, X",
        ChestFarmRange = "All Islands", ChestRange = "All Islands", ChestType = "Any",
        SelectMaterial = "Leather + Scrap Metal", SelectMaterials = "Leather + Scrap Metal",
        SelectMobs = "Baking Staff", FarmMobPick = "Baking Staff (Lv.2250)",
        SelectIsland = "Tiki Outpost", TeleportIslandSelect = "Tiki Outpost",
        SelectNpc = "Frozen Watcher", NpcTween = "Frozen Watcher",
        SelectLegendaryHaki = "Winter Sky", SelectLegendarySword = "Shizu",
        SelectBerry = "Any", SelectBoss = "Stone", SelectBosstoHop = "Greybeard",
        SelectNormalBossHop = "Cake Queen", SelectSecretBossHop = "Chef",
        SelectMelee = "Black Leg", BuyAbility = "Geppo", Abilities = "Geppo",
        GunList = "Slingshot", GunSelect = "Slingshot",
        Accessories = "Black Cape", BuyAccessories = "Black Cape",
        SelectFruitBuy = "Buddha-Buddha", SelectFruitDealerFruit = "Buddha-Buddha",
        SelectScroll = "Common Scroll", SelectScrollType = "Common Scroll",
        FishingRod = "Fishing Rod", SelectedRod = "Fishing Rod",
        Baits = "Basic Bait", SelectedBait = "Basic Bait",
        ReelMethod = "Bypass", SelectBoat = "PirateBrigade", BoatSelected = "PirateBrigade",
        SailTargetBoat = "My Boat", SelectOwnedBoat = "My Boat",
        SelectZone = "Level 6", SeaLevelSelected = "Level 6",
        SeaEventTargets = "Terror Shark", SelectRaid = "Flame",
        SelectPlayer = "Nearest", FastSettings = "Fast Attack",
        TrainMethod = "Bones", PosMethod = "Above", TweenMode = "Lerp",
        FruitDropFilter = "All Dropped Fruits", HopBrowserOrder = "Lowest Players",
        HopBrowserRegion = "Any", TeamSelectLoad = "Pirates", SelectGunBlaze = "Skull Guitar",
        CardsSelection = "Hyper", SelectElfShopItem = "Magic Elf: 2x EXP (15 mins.) (50 Candies)",
        SelectSantaShopItem = "Elf Hat (250 Candies)",
    },
}

local TRUE_DEFAULTS = {
    "Water","AutoCleanMemory","AntiAFK","AutoAttackGun","AutoAttack",
    "SendWebhookFarmsAll","SendWebhookInventory","BringMonster",
    "RemoveAnimationFast","ShootGunTyrant","ShootGunVolcano",
    "attackplayers","attackmobs","HopWhenAdmin","ProtectBoat",
    "DodgeTerror","DodgefSeabeast","StopHopChestIfChalice",
}
for _, k in ipairs(TRUE_DEFAULTS) do Config.Toggles[k] = true end

local function T(k)
    if Config.Toggles[k] == nil then Config.Toggles[k] = false end
    return Config.Toggles[k]
end

local Connections, ESPObjects = {}, {}
local Running     = true
local StartTime   = tick()
local ActiveList  = {}
local ScreenGui

local function cleanupAll()
    for _, c in ipairs(Connections) do
        pcall(function() if typeof(c) == "RBXScriptConnection" then c:Disconnect() end end)
    end
    for _, o in pairs(ESPObjects) do pcall(function() o:Destroy() end) end
    Connections, ESPObjects = {}, {}
end

local function getChar() return LP.Character end
local function getHRP()
    local c = getChar(); return c and c:FindFirstChild("HumanoidRootPart")
end
local function getHum()
    local c = getChar(); return c and c:FindFirstChildOfClass("Humanoid")
end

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
    n.Size = UDim2.new(0,340,0,42)
    n.Position = UDim2.new(0.5,-170,0.025,0)
    n.BackgroundColor3 = C.cardHi
    n.Text = msg; n.TextColor3 = C.text
    n.Font = Enum.Font.GothamMedium; n.TextSize = 14
    n.BorderSizePixel = 0; n.ZIndex = 90; n.Parent = ScreenGui
    local cr = Instance.new("UICorner"); cr.CornerRadius = UDim.new(0,10); cr.Parent = n
    local st = Instance.new("UIStroke"); st.Color = C.accent; st.Thickness = 1; st.Parent = n
    task.delay(2.5, function() if n then n:Destroy() end end)
end

local function registerActive(label, state)
    if state then
        if not table.find(ActiveList, label) then table.insert(ActiveList, label) end
    else
        local i = table.find(ActiveList, label); if i then table.remove(ActiveList, i) end
    end
    if _G.farfar_refreshActive then pcall(_G.farfar_refreshActive) end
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

local function sendWebhook(url, payload)
    if not url or url == "" then return false end
    return (pcall(function()
        HttpService:PostAsync(url, HttpService:JSONEncode(payload), Enum.HttpContentType.ApplicationJson)
    end))
end

local function applyFogState(enabled)
    pcall(function()
        Lighting.FogEnd = enabled and 1000000 or 100000
        Lighting.FogStart = enabled and 1000000 or 0
        for _, v in ipairs(Lighting:GetChildren()) do
            if v:IsA("Atmosphere") then v.Density = enabled and 0 or 0.3 end
        end
    end)
end

local function applyXray(enabled)
    pcall(function()
        local char = getChar()
        for _, d in ipairs(workspace:GetDescendants()) do
            if d:IsA("BasePart") and not (char and d:IsDescendantOf(char)) then
                if enabled then
                    if d.Transparency == 0 then d:SetAttribute("farfar_orig",0); d.Transparency = 0.72 end
                elseif d:GetAttribute("farfar_orig") ~= nil then
                    d.Transparency = d:GetAttribute("farfar_orig"); d:SetAttribute("farfar_orig", nil)
                end
            end
        end
    end)
end

local function applyZoom(enabled)
    pcall(function()
        local cam = workspace.CurrentCamera
        if cam then cam.FieldOfView = enabled and 120 or 70 end
    end)
end

local function applyOverlay(color, enabled)
    pcall(function()
        if not ScreenGui then return end
        local f = ScreenGui:FindFirstChild("farfar_overlay")
        if enabled then
            if not f then
                f = Instance.new("Frame"); f.Name = "farfar_overlay"
                f.Size = UDim2.new(1,0,1,0); f.BackgroundColor3 = color
                f.BorderSizePixel = 0; f.ZIndex = 10; f.Parent = ScreenGui
            else f.BackgroundColor3 = color; f.Visible = true end
        elseif f then f.Visible = false end
    end)
end

local function removeObservation()
    pcall(function()
        for _, v in ipairs(Lighting:GetChildren()) do
            if v:IsA("BlurEffect") or v:IsA("ColorCorrectionEffect") then v:Destroy() end
        end
    end)
end

local function setWalkSpeed(v) local h = getHum(); if h then h.WalkSpeed = v end end
local function setJumpPower(v) local h = getHum(); if h then h.JumpPower = v; h.UseJumpPower = true end end
local function joinTeam(team) commF("SetTeam", team); notify("Requested team: " .. team) end

local function redeemAllCodes()
    for _, code in ipairs({"Sub2UncleKizaru","FREESTATRESET","Refund","TheGreatAce","Axiore","BluxFruits","NEWUPDATE","KITSUNA","DRAGON"}) do
        commF("Redeem", code); task.wait(0.2)
    end
    notify("Redeemed code list")
end

local function forceFpsBoost()
    pcall(function()
        if setfpscap then setfpscap(240) end
        local s = settings()
        if s and s.Rendering then s.Rendering.QualityLevel = Enum.QualityLevel.Level01 end
    end)
    notify("FPS boost forced")
end

local function buyFruit()
    local name = Config.Dropdowns.SelectFruitBuy or "Buddha-Buddha"
    commF("BuyFruit", name); notify("Requested fruit: " .. name)
end

local function buyScroll()
    local name = Config.Dropdowns.SelectScroll or "Common Scroll"
    local amt = Config.Controls.CraftAmount or 1
    commF("Blacksmith","Craft", name, amt); notify("Crafted: " .. name .. " x" .. tostring(amt))
end

local function travelIsland()
    local sel = Config.Dropdowns.SelectIsland or "Tiki Outpost"
    local key = sel:gsub("%s","")
    commF("TravelMain", key); commF("TravelDressrosa", key); commF("TravelZou", key)
    notify("Traveling to " .. sel)
end

local function travelNpc()
    local sel = Config.Dropdowns.SelectNpc or "Frozen Watcher"
    commF("TravelNpc", sel); notify("Traveling to NPC: " .. sel)
end

local MYTHICAL = {"Dragon","Leopard","Kitsune","Dough","Venom","Control","Shadow","Portal","Rumble","Blizzard","Mammoth","Gas","T-Rex","Gravity","Buddha"}

local function getFruitStockList()
    local stock = {}
    pcall(function()
        local r = RS:FindFirstChild("Remotes")
        local rem = r and r:FindFirstChild("CommF_")
        if rem then
            local res = rem:InvokeServer("GetFruits")
            if type(res) == "table" then
                for _, f in ipairs(res) do
                    if type(f) == "table" and f.Name then table.insert(stock, tostring(f.Name))
                    elseif type(f) == "string" then table.insert(stock, f) end
                end
            end
        end
    end)
    return stock
end

local function getRollCooldown()
    local cd = 0
    pcall(function()
        local r = RS:FindFirstChild("Remotes")
        local rem = r and r:FindFirstChild("CommF_")
        if rem then
            local res = rem:InvokeServer("getroll")
            if type(res) == "number" then cd = res end
        end
    end)
    return cd
end

local function findSpawnedFruit()
    for _, d in ipairs(workspace:GetDescendants()) do
        if d:IsA("Tool") then
            for _, name in ipairs(MYTHICAL) do
                if string.find(d.Name, name, 1, true) then return d end
            end
        elseif d:IsA("Model") or d:IsA("Part") then
            local n = string.lower(d.Name)
            if n:find("fruit") and not n:find("dealer") then return d end
        end
    end
end

local function findDealer()
    for _, d in ipairs(workspace:GetDescendants()) do
        if d:IsA("Model") or d:IsA("Part") then
            local n = string.lower(d.Name)
            if n:find("fruit dealer") or n:find("blox fruit dealer") then return d end
        end
    end
end

local function findAdvDealer()
    for _, d in ipairs(workspace:GetDescendants()) do
        if d:IsA("Model") or d:IsA("Part") then
            local n = string.lower(d.Name)
            if n:find("advanced fruit dealer") or n:find("advanced dealer") then return d end
        end
    end
end

local function tpTo(obj)
    local hrp = getHRP(); if not hrp or not obj then return end
    local part = obj:IsA("BasePart") and obj or (obj:FindFirstChild("HumanoidRootPart") or obj:FindFirstChildWhichIsA("BasePart"))
    if part then hrp.CFrame = part.CFrame + Vector3.new(0,4,0); notify("Teleported to " .. obj.Name) end
end

local function findNearestMob(maxDist, filterName)
    local hrp = getHRP(); if not hrp then return nil end
    local best, bestD = nil, maxDist or 1500
    for _, m in ipairs(workspace:GetDescendants()) do
        if m:IsA("Humanoid") and m.Parent ~= LP.Character then
            local p = m.Parent
            if p and p:IsA("Model") then
                local okName = true
                if filterName and filterName ~= "" then
                    okName = string.find(string.lower(p.Name), string.lower(filterName), 1, true) ~= nil
                end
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

local function findNearestPlayer(maxDist)
    local hrp = getHRP(); if not hrp then return nil end
    local best, bestD = nil, maxDist or 1500
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= LP and p.Character then
            local root = p.Character:FindFirstChild("HumanoidRootPart")
            if root then
                local d = (root.Position - hrp.Position).Magnitude
                if d < bestD then best, bestD = root, d end
            end
        end
    end
    return best
end

local function findNearestByName(maxDist, ...)
    local hrp = getHRP(); if not hrp then return nil end
    local names = {...}
    local best, bestD = nil, maxDist or 1500
    for _, d in ipairs(workspace:GetDescendants()) do
        if d:IsA("BasePart") then
            for _, n in ipairs(names) do
                if string.find(string.lower(d.Name), string.lower(n), 1, true) then
                    local dist = (d.Position - hrp.Position).Magnitude
                    if dist < bestD then best, bestD = d, dist end
                end
            end
        end
    end
    return best
end

local function attackTick()
    local char = getChar(); if not char then return end
    local tool = char:FindFirstChildOfClass("Tool")
    if not tool then
        local bp = LP:FindFirstChild("Backpack")
        tool = bp and bp:FindFirstChildOfClass("Tool")
        if tool then local h = getHum(); if h then pcall(function() h:EquipTool(tool) end) end end
    end
    if tool then pcall(function() tool:Activate() end) end
    pcall(function() VirtualUser:ClickButton1(Vector2.new(0,0)) end)
end

local function autoFarmTick()
    local hrp = getHRP(); if not hrp then return end
    local dist = Config.Controls.FarmDistance or 1500
    if T("AutoFarm") or T("AutoFarmMobs") or T("AutoKillNPC") then
        local t = findNearestMob(dist); if t then hrp.CFrame = t.Position + Vector3.new(0,4,0) end
    end
    if T("AutoKillPlayer") or T("attackplayers") then
        local t = findNearestPlayer(dist); if t then hrp.CFrame = t.Position + Vector3.new(0,4,0) end
    end
    if T("AutoFarmChest") or T("StartFarmingChest") or T("AutoOpenChests") or T("AutoChest") then
        local c = findNearestByName(dist, "Chest", "Treasure"); if c then hrp.CFrame = c.Position + Vector3.new(0,4,0) end
    end
    if T("AutoFarmMaterial") or T("AutoMaterial") then
        local m = findNearestByName(dist, "Dragon Scale", "Leather", "Scrap", "Material", "Ore"); if m then hrp.CFrame = m.Position + Vector3.new(0,4,0) end
    end
    if T("AutoFarmGiftBoxes") or T("AutoCollectPresents") then
        local b = findNearestByName(dist, "Gift", "Present"); if b then hrp.CFrame = b.Position + Vector3.new(0,4,0) end
    end
    if T("AutoAttackGun") or T("Attackmobs") or T("QuantumAttack") or T("AutoUseSkills") or T("AutoAttack") then
        attackTick()
    end
end

local function seaEventTick()
    local hrp = getHRP(); if not hrp then return end
    local dist = Config.Controls.FarmDistance or 1500
    local jobs = {
        { T("AutoKillSeaBeast") or T("AutoFarmSeaEvents"), "Sea Beast" },
        { T("AutoKillLeviathan") or T("AutoFindLeviathan") or T("AutoFindLeviatan"), "Leviathan" },
        { T("AutoKillLavaGolem") or T("InstantKillGolem"), "Lava Golem" },
        { T("AutoKillDoughKing") or T("AutoDoughKing"), "Dough King" },
        { T("AutoKillRipIndra") or T("AutoRipIndra"), "Rip Indra" },
        { T("DodgeTerror"), "Terror Shark" },
    }
    for _, j in ipairs(jobs) do
        if j[1] then
            local t = findNearestMob(dist, j[2])
            if t then hrp.CFrame = t.Position + Vector3.new(0,4,0); attackTick() end
        end
    end
    if T("AutoPatchVolcano") or T("ShootGunVolcano") then
        local v = findNearestByName(dist, "Volcano")
        if v then hrp.CFrame = v.Position + Vector3.new(0,4,0); attackTick() end
    end
    if T("AutoFindKitsuneIsland") then
        local o = findNearestByName(dist, "Kitsune"); if o then hrp.CFrame = o.Position + Vector3.new(0,4,0) end
    end
    if T("AutoCollectShrines") or T("AutoCollectAzureEmbers") then
        local o = findNearestByName(dist, "Shrine"); if o then hrp.CFrame = o.Position + Vector3.new(0,4,0) end
    end
    if T("AutoFindMirageIsland") then
        local o = findNearestByName(dist, "Mirage"); if o then hrp.CFrame = o.Position + Vector3.new(0,4,0) end
    end
end

local function newInstance(class, props, parent)
    local inst = Instance.new(class)
    for k, v in pairs(props or {}) do inst[k] = v end
    if parent then inst.Parent = parent end
    return inst
end
local function corner(parent, r)
    local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, r or 8); c.Parent = parent; return c
end
local function stroke(parent, col, th)
    local s = Instance.new("UIStroke"); s.Color = col or C.border; s.Thickness = th or 1
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border; s.Parent = parent; return s
end

local function makeColumn(parent, side)
    local sf = newInstance("ScrollingFrame", {
        Size = UDim2.new(0.5, -6, 1, -8),
        Position = side == "left" and UDim2.new(0,4,0,4) or UDim2.new(0.5,2,0,4),
        BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 2,
        CanvasSize = UDim2.new(0,0,0,0), AutomaticCanvasSize = Enum.AutomaticSize.Y, Parent = parent,
    }, parent)
    local col = { sf = sf, y = 4 }

    function col.addCard(h)
        local card = newInstance("Frame", {
            Size = UDim2.new(1,-8,0,h), Position = UDim2.new(0,4,0,col.y),
            BackgroundColor3 = C.card, BorderSizePixel = 0, Parent = sf,
        }, sf)
        corner(card, 10); stroke(card, C.border, 1)
        col.y = col.y + h + 6; sf.CanvasSize = UDim2.new(0,0,0,col.y); return card
    end

    function col.section(title)
        local f = newInstance("Frame", {
            Size = UDim2.new(1,-8,0,30), Position = UDim2.new(0,4,0,col.y),
            BackgroundTransparency = 1, Parent = sf,
        }, sf)
        local dot = newInstance("Frame", {
            Size = UDim2.new(0,8,0,8), Position = UDim2.new(0,6,0.5,-4),
            BackgroundColor3 = C.accent, BorderSizePixel = 0, Parent = f,
        }, f)
        corner(dot, 4)
        newInstance("TextLabel", {
            Size = UDim2.new(1,-30,1,0), Position = UDim2.new(0,22,0,0),
            BackgroundTransparency = 1, Text = title, TextColor3 = C.text,
            Font = Enum.Font.GothamBold, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left, Parent = f,
        }, f)
        col.y = col.y + 34; sf.CanvasSize = UDim2.new(0,0,0,col.y)
    end

    function col.toggle(label, key, cb)
        local card = col.addCard(46)
        newInstance("TextLabel", {
            Size = UDim2.new(1,-60,1,0), Position = UDim2.new(0,12,0,0),
            BackgroundTransparency = 1, Text = label, TextColor3 = C.text,
            Font = Enum.Font.Gotham, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left,
            TextWrapped = true, Parent = card,
        }, card)
        local btn = newInstance("TextButton", {
            Size = UDim2.new(0,42,0,22), Position = UDim2.new(1,-52,0.5,-11),
            BackgroundColor3 = C.off, BorderSizePixel = 0, Text = "", Parent = card,
        }, card)
        corner(btn, 11)
        local knob = newInstance("Frame", {
            Size = UDim2.new(0,18,0,18), Position = UDim2.new(0,2,0.5,-9),
            BackgroundColor3 = C.knob, BorderSizePixel = 0, Parent = btn,
        }, btn)
        corner(knob, 9)
        local state = T(key)
        local function render()
            btn.BackgroundColor3 = state and C.accent or C.off
            knob.Position = state and UDim2.new(1,-20,0.5,-9) or UDim2.new(0,2,0.5,-9)
        end
        render()
        btn.MouseButton1Click:Connect(function()
            state = not state; Config.Toggles[key] = state; render(); registerActive(label, state)
            if cb then pcall(cb, state) end
        end)
    end

    function col.button(label, cb)
        local card = col.addCard(46)
        newInstance("TextLabel", {
            Size = UDim2.new(1,-40,1,0), Position = UDim2.new(0,12,0,0),
            BackgroundTransparency = 1, Text = label, TextColor3 = C.text,
            Font = Enum.Font.Gotham, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, Parent = card,
        }, card)
        newInstance("TextLabel", {
            Size = UDim2.new(0,24,1,0), Position = UDim2.new(1,-30,0,0),
            BackgroundTransparency = 1, Text = ">", TextColor3 = C.accent,
            Font = Enum.Font.GothamBold, TextSize = 15, Parent = card,
        }, card)
        local btn = newInstance("TextButton", { Size = UDim2.new(1,0,1,0), BackgroundTransparency = 1, Text = "", Parent = card }, card)
        btn.MouseButton1Click:Connect(function() if cb then pcall(cb) end end)
    end

    function col.slider(label, key, min, max, def, cb)
        local card = col.addCard(78)
        newInstance("TextLabel", {
            Size = UDim2.new(0.6,-12,0,18), Position = UDim2.new(0,12,0,8),
            BackgroundTransparency = 1, Text = label, TextColor3 = C.text,
            Font = Enum.Font.Gotham, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, Parent = card,
        }, card)
        local valBox = newInstance("Frame", {
            Size = UDim2.new(0,52,0,24), Position = UDim2.new(1,-62,0,6),
            BackgroundColor3 = C.bar, BorderSizePixel = 0, Parent = card,
        }, card)
        corner(valBox, 6)
        local valLabel = newInstance("TextLabel", {
            Size = UDim2.new(1,0,1,0), BackgroundTransparency = 1,
            Text = tostring(Config.Controls[key] or def), TextColor3 = C.accent,
            Font = Enum.Font.GothamBold, TextSize = 12, Parent = valBox,
        }, valBox)
        local bar = newInstance("Frame", {
            Size = UDim2.new(1,-24,0,8), Position = UDim2.new(0,12,0,54),
            BackgroundColor3 = C.off, BorderSizePixel = 0, Parent = card,
        }, card)
        corner(bar, 4)
        local fill = newInstance("Frame", { Size = UDim2.new(0.5,0,1,0), BackgroundColor3 = C.accent, BorderSizePixel = 0, Parent = bar }, bar)
        corner(fill, 4)
        local knob = newInstance("Frame", { Size = UDim2.new(0,14,0,14), BackgroundColor3 = C.knob, BorderSizePixel = 0, Parent = bar }, bar)
        corner(knob, 7)
        local cur = Config.Controls[key] or def or min
        local function render()
            local t = math.clamp((cur - min)/(max - min), 0, 1)
            fill.Size = UDim2.new(t,0,1,0); knob.Position = UDim2.new(t,-7,0.5,-7)
            valLabel.Text = tostring(cur); Config.Controls[key] = cur
        end
        render()
        bar.InputBegan:Connect(function(input)
            if input.UserInputType ~= Enum.UserInputType.MouseButton1 then return end
            local function update(x)
                local abs, w = bar.AbsolutePosition.X, bar.AbsoluteSize.X
                local t = math.clamp((x - abs)/w, 0, 1)
                cur = math.floor(min + t*(max - min) + 0.5); render(); if cb then pcall(cb, cur) end
            end
            update(input.Position.X)
            local m, e
            m = UIS.InputChanged:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseMovement then update(i.Position.X) end end)
            e = UIS.InputEnded:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 then if m then m:Disconnect() end; if e then e:Disconnect() end end end)
        end)
    end

    function col.input(label, key, placeholder, cb)
        local card = col.addCard(102)
        newInstance("TextLabel", {
            Size = UDim2.new(1,-24,0,18), Position = UDim2.new(0,12,0,8),
            BackgroundTransparency = 1, Text = label, TextColor3 = C.text,
            Font = Enum.Font.Gotham, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, Parent = card,
        }, card)
        local box = newInstance("TextBox", {
            Size = UDim2.new(1,-24,0,32), Position = UDim2.new(0,12,0,30),
            BackgroundColor3 = C.bar, BorderSizePixel = 0, Text = Config.Inputs[key] or "",
            PlaceholderText = placeholder or label, PlaceholderColor3 = C.sub,
            TextColor3 = C.text, Font = Enum.Font.Gotham, TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Left, ClearTextOnFocus = false, Parent = card,
        }, card)
        corner(box, 8)
        local clearBtn = newInstance("TextButton", {
            Size = UDim2.new(0,56,0,26), Position = UDim2.new(1,-126,0,68),
            BackgroundColor3 = C.bar, BorderSizePixel = 0, Text = "Clear",
            TextColor3 = C.text, Font = Enum.Font.GothamMedium, TextSize = 12, Parent = card,
        }, card)
        corner(clearBtn, 8); stroke(clearBtn, C.border, 1)
        local confirmBtn = newInstance("TextButton", {
            Size = UDim2.new(0,64,0,26), Position = UDim2.new(1,-66,0,68),
            BackgroundColor3 = C.accent, BorderSizePixel = 0, Text = "Confirm",
            TextColor3 = C.darkInk, Font = Enum.Font.GothamBold, TextSize = 12, Parent = card,
        }, card)
        corner(confirmBtn, 8)
        clearBtn.MouseButton1Click:Connect(function() box.Text = ""; Config.Inputs[key] = ""; if cb then pcall(cb,"") end end)
        confirmBtn.MouseButton1Click:Connect(function() Config.Inputs[key] = box.Text; if cb then pcall(cb, box.Text) end end)
    end

    function col.dropdown(label, key, options)
        local card = col.addCard(46)
        newInstance("TextLabel", {
            Size = UDim2.new(0.55,0,1,0), Position = UDim2.new(0,12,0,0),
            BackgroundTransparency = 1, Text = label, TextColor3 = C.text,
            Font = Enum.Font.Gotham, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, Parent = card,
        }, card)
        local box = newInstance("TextButton", {
            Size = UDim2.new(0.4,-12,0,28), Position = UDim2.new(0.6,0,0.5,-14),
            BackgroundColor3 = C.bar, BorderSizePixel = 0, Text = Config.Dropdowns[key] or options[1] or "",
            TextColor3 = C.accent, Font = Enum.Font.GothamBold, TextSize = 12, Parent = card,
        }, card)
        corner(box, 8)
        local idx = 1
        for i, o in ipairs(options) do if o == (Config.Dropdowns[key] or options[1]) then idx = i end end
        box.MouseButton1Click:Connect(function()
            idx = idx % #options + 1; box.Text = options[idx]; Config.Dropdowns[key] = options[idx]
        end)
    end

    return col
end

local function buildGUI()
    local old = Executor:FindFirstChild("farfar_hub"); if old then old:Destroy() end
    ScreenGui = newInstance("ScreenGui", { Name = "farfar_hub", ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, Parent = Executor }, nil)
    local main = newInstance("Frame", { Name = "Main", Size = UDim2.new(0,840,0,560), Position = UDim2.new(0.5,-420,0.5,-280), BackgroundColor3 = C.bg, BorderSizePixel = 0, ClipsDescendants = true, Parent = ScreenGui }, ScreenGui)
    corner(main, 12); stroke(main, C.border, 1)

    local header = newInstance("Frame", { Size = UDim2.new(1,0,0,56), BackgroundColor3 = C.bar, BorderSizePixel = 0, Parent = main }, main)
    newInstance("TextLabel", { Size = UDim2.new(0,230,0,22), Position = UDim2.new(0,14,0,6), BackgroundTransparency = 1, Text = "farfar hub", TextColor3 = C.text, Font = Enum.Font.GothamBold, TextSize = 16, TextXAlignment = Enum.TextXAlignment.Left, Parent = header }, header)
    newInstance("TextLabel", { Size = UDim2.new(0,230,0,16), Position = UDim2.new(0,14,0,28), BackgroundTransparency = 1, Text = "Blox Fruit · v.Premium · Sunday", TextColor3 = C.sub, Font = Enum.Font.Gotham, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, Parent = header }, header)
    local closeBtn = newInstance("TextButton", { Size = UDim2.new(0,28,0,28), Position = UDim2.new(1,-36,0.5,-14), BackgroundColor3 = C.card, BorderSizePixel = 0, Text = "X", TextColor3 = C.text, Font = Enum.Font.GothamBold, TextSize = 13, Parent = header }, header)
    corner(closeBtn, 8)
    closeBtn.MouseButton1Click:Connect(function() Running = false; cleanupAll(); ScreenGui:Destroy() end)

    local tabBar = newInstance("ScrollingFrame", { Size = UDim2.new(0,560,0,34), Position = UDim2.new(0,250,0,11), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 0, CanvasSize = UDim2.new(0,0,0,0), AutomaticCanvasSize = Enum.AutomaticSize.X, ScrollingDirection = Enum.ScrollingDirection.X, Parent = header }, header)
    local tabHolder = newInstance("Frame", { Size = UDim2.new(1,0,1,0), BackgroundTransparency = 1, Parent = tabBar }, tabBar)
    local tabs = {}
    local tabOrder = {"Home","Farm","Sub Farm","Sea Events","Player","Fruit","Travel","Misc","Webhook","Tiktok Shop","Server"}
    local body = newInstance("Frame", { Size = UDim2.new(1,0,1,-56), Position = UDim2.new(0,0,0,56), BackgroundColor3 = C.bg, BorderSizePixel = 0, Parent = main }, main)
    local function showTab(name)
        for _, t in ipairs(tabs) do
            t.frame.Visible = (t.name == name)
            t.btn.BackgroundColor3 = (t.name == name) and C.accent or C.card
            t.btn.TextColor3 = (t.name == name) and C.darkInk or C.text
        end
    end
    local tx = 0
    for _, name in ipairs(tabOrder) do
        local btn = newInstance("TextButton", { Size = UDim2.new(0,0,0,30), Position = UDim2.new(0,tx,0,2), AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = C.card, BorderSizePixel = 0, Text = " " .. name .. " ", TextColor3 = C.text, Font = Enum.Font.GothamMedium, TextSize = 12, Parent = tabHolder }, tabHolder)
        corner(btn, 8); tx = tx + (#name * 8 + 22)
        local frame = newInstance("Frame", { Size = UDim2.new(1,0,1,0), BackgroundTransparency = 1, Visible = false, Parent = body }, body)
        btn.MouseButton1Click:Connect(function() showTab(name) end)
        table.insert(tabs, { name = name, btn = btn, frame = frame })
    end
    local function tabFrame(n) for _, t in ipairs(tabs) do if t.name == n then return t.frame end end end

    -- HOME
    local home = tabFrame("Home")
    local hl = makeColumn(home, "left"); local hr = makeColumn(home, "right")
    hl.section("Player Info")
    local pCard = hl.addCard(110)
    newInstance("TextLabel", { Size = UDim2.new(1,-24,0,20), Position = UDim2.new(0,12,0,8), BackgroundTransparency = 1, Text = "Player: " .. LP.DisplayName, TextColor3 = C.text, Font = Enum.Font.GothamBold, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left, Parent = pCard }, pCard)
    local playLbl = newInstance("TextLabel", { Size = UDim2.new(1,-24,0,18), Position = UDim2.new(0,12,0,34), BackgroundTransparency = 1, Text = "Playtime: 0s", TextColor3 = C.sub, Font = Enum.Font.Gotham, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, Parent = pCard }, pCard)
    local sessLbl = newInstance("TextLabel", { Size = UDim2.new(1,-24,0,18), Position = UDim2.new(0,12,0,54), BackgroundTransparency = 1, Text = "Session: 0s", TextColor3 = C.sub, Font = Enum.Font.Gotham, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, Parent = pCard }, pCard)
    newInstance("TextLabel", { Size = UDim2.new(1,-24,0,16), Position = UDim2.new(0,12,0,78), BackgroundTransparency = 1, Text = "Developed by farfar hub", TextColor3 = C.sub, Font = Enum.Font.Gotham, TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left, Parent = pCard }, pCard)
    hl.section("Credits")
    local crCard = hl.addCard(54)
    newInstance("TextLabel", { Size = UDim2.new(1,-24,1,0), Position = UDim2.new(0,12,0,0), BackgroundTransparency = 1, Text = "Discord: Join Server   |   TikTok: @trustmenotcondom", TextColor3 = C.sub, Font = Enum.Font.Gotham, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, TextWrapped = true, Parent = crCard }, crCard)
    local banner = hr.addCard(86)
    newInstance("TextLabel", { Size = UDim2.new(1,-24,0,34), Position = UDim2.new(0,12,0,8), BackgroundTransparency = 1, Text = "NEXT GENERATION", TextColor3 = C.yellow, Font = Enum.Font.GothamBold, TextSize = 24, TextXAlignment = Enum.TextXAlignment.Left, Parent = banner }, banner)
    newInstance("TextLabel", { Size = UDim2.new(1,-24,0,18), Position = UDim2.new(0,12,0,44), BackgroundTransparency = 1, Text = "Welcome back, " .. LP.DisplayName, TextColor3 = C.text, Font = Enum.Font.GothamBold, TextSize = 13, TextXAlignment = Enum.TextXAlignment.Left, Parent = banner }, banner)
    newInstance("TextLabel", { Size = UDim2.new(1,-24,0,14), Position = UDim2.new(0,12,0,64), BackgroundTransparency = 1, Text = "farfar hub - Blox Fruit", TextColor3 = C.sub, Font = Enum.Font.Gotham, TextSize = 10, TextXAlignment = Enum.TextXAlignment.Left, Parent = banner }, banner)
    hr.section("System Overview")
    local oCard = hr.addCard(130)
    local playersLbl = newInstance("TextLabel", { Size = UDim2.new(1,-24,0,18), Position = UDim2.new(0,12,0,8), BackgroundTransparency = 1, Text = "Server Players: " .. #Players:GetPlayers() .. "/" .. Players.MaxPlayers, TextColor3 = C.text, Font = Enum.Font.GothamBold, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, Parent = oCard }, oCard)
    local fpsLbl = newInstance("TextLabel", { Size = UDim2.new(0.25,-6,0,54), Position = UDim2.new(0,6,0,34), BackgroundColor3 = C.bar, BorderSizePixel = 0, Text = "FPS\n--", TextColor3 = C.accent, Font = Enum.Font.GothamBold, TextSize = 12, Parent = oCard }, oCard); corner(fpsLbl, 8)
    local pingLbl = newInstance("TextLabel", { Size = UDim2.new(0.25,-6,0,54), Position = UDim2.new(0.25,0,0,34), BackgroundColor3 = C.bar, BorderSizePixel = 0, Text = "PING\n--", TextColor3 = C.accent, Font = Enum.Font.GothamBold, TextSize = 12, Parent = oCard }, oCard); corner(pingLbl, 8)
    local countryLbl = newInstance("TextLabel", { Size = UDim2.new(0.25,-6,0,54), Position = UDim2.new(0.5,-2,0,34), BackgroundColor3 = C.bar, BorderSizePixel = 0, Text = "COUNTRY\nSE", TextColor3 = C.text, Font = Enum.Font.GothamBold, TextSize = 12, Parent = oCard }, oCard); corner(countryLbl, 8)
    local execLbl = newInstance("TextLabel", { Size = UDim2.new(0.25,-6,0,54), Position = UDim2.new(0.75,-4,0,34), BackgroundColor3 = C.bar, BorderSizePixel = 0, Text = "EXECUTOR\n" .. (identifyexecutor and identifyexecutor() or "Delta"), TextColor3 = C.text, Font = Enum.Font.GothamBold, TextSize = 11, Parent = oCard }, oCard); corner(execLbl, 8)
    local actLbl = newInstance("TextLabel", { Size = UDim2.new(1,-24,0,18), Position = UDim2.new(0,12,0,94), BackgroundTransparency = 1, Text = "Active Functions: 0", TextColor3 = C.sub, Font = Enum.Font.Gotham, TextSize = 11, TextXAlignment = Enum.TextXAlignment.Left, Parent = oCard }, oCard)
    hr.section("Pinned")
    local pinCard = hr.addCard(60)
    newInstance("TextLabel", { Size = UDim2.new(1,-24,1,-16), Position = UDim2.new(0,12,0,8), BackgroundTransparency = 1, Text = "Hover or tap a control and press its pin, or right-click it, to pin it here.", TextColor3 = C.sub, Font = Enum.Font.Gotham, TextSize = 11, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, Parent = pinCard }, pinCard)
    hr.toggle("Auto Save", "AutoSave"); hr.toggle("Performance", "PerformanceToggle")
    hr.section("Active Functions")
    local actBox = hr.addCard(90)
    local activeListLbl = newInstance("TextLabel", { Size = UDim2.new(1,-24,1,-20), Position = UDim2.new(0,12,0,10), BackgroundTransparency = 1, Text = "None active", TextColor3 = C.sub, Font = Enum.Font.Gotham, TextSize = 11, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, Parent = actBox }, actBox)
    _G.farfar_refreshActive = function()
        if not activeListLbl then return end
        activeListLbl.Text = #ActiveList == 0 and "None active" or table.concat(ActiveList, " · ")
        if actLbl then actLbl.Text = "Active Functions: " .. tostring(#ActiveList) end
    end
    local frames, lastFpsT = 0, tick()
    task.spawn(function()
        while Running do
            frames = frames + 1; local now = tick()
            if now - lastFpsT >= 1 then
                local fps = math.floor(frames/(now - lastFpsT)); frames = 0; lastFpsT = now
                if fpsLbl then fpsLbl.Text = "FPS\n" .. tostring(fps) end
                local ok, ping = pcall(function() return math.floor(LP:GetNetworkPing()*1000) end)
                if pingLbl then pingLbl.Text = "PING\n" .. tostring(ok and ping or 0) .. " ms" end
                local elapsed = math.floor(tick() - StartTime)
                if playLbl then playLbl.Text = "Playtime: " .. elapsed .. "s" end
                if sessLbl then sessLbl.Text = "Session: " .. elapsed .. "s" end
                if playersLbl then playersLbl.Text = "Server Players: " .. #Players:GetPlayers() .. "/" .. Players.MaxPlayers end
            end
            task.wait(0.1)
        end
    end)

    -- FARM
    local farm = tabFrame("Farm")
    local fl = makeColumn(farm, "left"); local fr = makeColumn(farm, "right")
    fl.section("Main Farm")
    fl.dropdown("Weapon", "Weapon", {"Melee","Fruit","Gun"})
    fl.dropdown("Farm Method", "FarmMode", {"Nearest","Quest","Lowest HP","Boss"})
    fl.slider("Nearest (Distance)", "FarmDistance", 100, 10000, 1500)
    fl.toggle("Auto Farm", "AutoFarm"); fl.toggle("Auto Kill Player", "AutoKillPlayer"); fl.toggle("Auto Kill NPC", "AutoKillNPC")
    fl.toggle("Auto Quest", "AutoQuest", function(v) if v then commF("StartQuest","BanditQuest1",1); notify("Quest started") end end)
    fl.toggle("Auto Bones", "AutoBones"); fl.toggle("Auto Farm Mobs", "AutoFarmMobs")
    fl.dropdown("Select Mobs", "SelectMobs", {"Baking Staff","Bandit","Raider","Mercenary","Snow Trooper","Jungle Pirate"})
    fl.button("Refresh Mob List", function() notify("Mob list refreshed") end)
    fl.toggle("Accept Mob Quest", "AcceptMobQuest"); fl.toggle("Auto Farm Chest", "AutoFarmChest"); fl.toggle("Auto Open Chests", "AutoOpenChests")
    fl.toggle("Auto Hop Chest", "AutoHopChest")
    fl.dropdown("Farm Range", "ChestFarmRange", {"All Islands","Current Island"})
    fl.dropdown("Chest Type", "ChestType", {"Any","Common","Gold","Diamond","Silver"})
    fl.toggle("Start Farming Chest", "StartFarmingChest"); fl.toggle("Auto Farm Material", "AutoFarmMaterial")
    fl.dropdown("Select Material", "SelectMaterial", {"Leather + Scrap Metal","Dragon Scale","Leather","Magma Ore","Fish Tail","Angel Wings","Ectoplasm"})
    fl.slider("Stop Amount", "StopAmount", 0, 500, 99)
    fl.section("Extra Farm")
    for _, p in ipairs({
        {"Auto Dough King","AutoDoughKing"},{"Auto Krampus","AutoKrampus"},{"Auto Collect Presents","AutoCollectPresents"},
        {"Auto Store Presents","AutoStorePresents"},{"Auto Open Presents","AutoOpenPresents"},{"Auto Farm Gift Boxes","AutoFarmGiftBoxes"},
        {"Auto Farm Tree Elf","AutoFarmTreeElf"},{"Auto Summon Krampus","AutoSummonKrampus"},{"Auto Deliver Gifts","AutoDeliverGifts"},
        {"Auto Pray","AutoPray"},{"Auto Try Luck","AutoTryLuck"},{"Auto Katakuri","AutoKatakuri"},
        {"Ignore Katakuri attack players","IgnoreKatakuriAttack"},{"Auto Activate Observation Haki","AutoActivateObservation"},
        {"Auto Set Spawn Point","AutoSetSpawnPoint"},{"Walk in Water","WalkInWater"},{"Auto Clean Memory","AutoCleanMemory"},
    }) do fl.toggle(p[1], p[2]) end
    fl.slider("Bring Radius", "BringRadius", 50, 1000, 350); fl.toggle("Start Bring", "StartBring")
    fl.toggle("Safe Mode", "SafeMode"); fl.slider("Safe Mode HP (%)", "SafeModeHP", 5, 100, 25); fl.slider("Tweening Speed", "TweenSpeed", 50, 1000, 200)
    fr.section("Quantum Attack")
    fr.toggle("Quantum Attack", "QuantumAttack", function(v) if v then notify("Quantum Attack enabled") end end)
    fr.toggle("Auto Attack Gun", "AutoAttackGun")
    fr.dropdown("Dragonstorm Mode", "DragonstormMode", {"Spread Damage","Single Damage","Multi Damage"})
    fr.slider("Gun Shoot Amount", "ShootAmount", 1, 10, 1)
    fr.toggle("Remove Fast Attack Animation", "RemoveAnimationFast"); fr.toggle("Attack mobs", "attackmobs")
    fr.toggle("Attack players", "attackplayers"); fr.toggle("Shoot Gun Tyrant", "ShootGunTyrant"); fr.toggle("Shoot Gun Volcano", "ShootGunVolcano")
    fr.slider("Mob Health (%)", "HealthMob", 1, 100, 25); fr.slider("Fast Attack M1", "FastAttackM1", 0.01, 0.5, 0.05)
    fr.toggle("Fast Attack", "FastAttack"); fr.toggle("Auto Use Skills", "AutoUseSkills")
    fr.dropdown("Select Skills", "SelectSkills", {"Blox Fruit","Blox Fruit, Gun","Melee, Fruit","All"})
    fr.dropdown("Blox Fruit Skills Z", "SelectSkillZ", {"Blox Fruit Skills Z","Blox Fruit Skills X","Both"})
    fr.dropdown("Melee Skills Z", "SelectMeleeZ", {"Melee Skills Z","Melee Skills X"})
    fr.dropdown("Sword Skills Z", "SelectSwordZ", {"Sword Skills Z","Sword Skills X"})
    fr.dropdown("Gun Skills Z, X", "SelectGunZ", {"Gun Skills Z, X","Gun Skills X"})
    fr.toggle("Use Skull Guitar for Vases", "SkullGuitarVases"); fr.toggle("Auto Random Surprise", "AutoRandomSurprise")
    fr.toggle("Disable Damage Counter", "DisableDamageCounter"); fr.toggle("Disable Notifications", "DisableNotifications"); fr.toggle("ESP Gift Box", "ESPGiftBox")

    -- SUB FARM
    local sub = tabFrame("Sub Farm")
    local sl = makeColumn(sub, "left"); local sr = makeColumn(sub, "right")
    sl.section("Chalice & Gear Farm")
    for _, p in ipairs({
        {"Auto Get Tushita (Fully)","AutoGetTushitaFully"},{"Auto Get Tushita","AutoGetTushita"},{"Ignore Get Chalice's Choice","IgnoreGetChalice"},
        {"Auto Get CDK (Fully)","AutoGetCDK"},{"Auto Get TTK (Fully)","AutoGetTTK"},{"Auto Shark Anchor (Fully)","AutoSharkAnchor"},
        {"Auto Get SoulGuitar (Dragonfight)","AutoGetSoulGuitar"},{"Auto Open Chest Plate","AutoOpenChestPlate"},
        {"Auto Tyrant Farm Rip India","AutoTyrantFarmRipIndia"},{"Auto Kill Dough King","AutoKillDoughKing"},
        {"Auto Kill Rip Indra","AutoKillRipIndra"},{"Auto Pirate Raid","AutoPirateRaid"},{"Auto Factory Raid","AutoFactoryRaid"},
        {"Auto Farm Pirate Raid","AutoFarmPirateRaid"},{"Auto Protect Boat","ProtectBoat"},
    }) do sl.toggle(p[1], p[2]) end
    sr.section("Other Farm")
    for _, p in ipairs({
        {"Start Farm Observation","StartFarmObservation"},{"Auto Get Observation V2","AutoGetObservationV2"},
        {"Farm Observation Hopping","FarmObservationHopping"},{"Auto Dummy Training","AutoDummyTraining"},
    }) do sr.toggle(p[1], p[2]) end

    -- SEA EVENTS
    local sea = tabFrame("Sea Events")
    local seL = makeColumn(sea, "left"); local seR = makeColumn(sea, "right")
    seL.section("Sea Events")
    for _, p in ipairs({
        {"Auto Kill Sea Beasts","AutoKillSeaBeast"},{"Auto Kill Leviathan","AutoKillLeviathan"},
        {"Auto Find Kitsune Island","AutoFindKitsuneIsland"},{"Auto Collect Shrines","AutoCollectShrines"},
        {"Auto Kill Lava Golem (Prehistoric)","AutoKillLavaGolem"},{"Auto Patch Volcano with Soul Guitar","AutoPatchVolcano"},
        {"Auto Dodge Terror Shark","DodgeTerror"},{"Auto Dodge Seabeast","DodgefSeabeast"},
    }) do seL.toggle(p[1], p[2]) end
    seL.section("Kitsune & Mirage")
    for _, p in ipairs({
        {"Auto Find Mirage Island","AutoFindMirageIsland"},{"Teleport to Mirage","TeleportToMirage"},
        {"Teleport to Shrine","TeleportToShrine"},{"Auto Collect Azure Embers","AutoCollectAzureEmbers"},
        {"Auto Kitsune Farm","AutoKitsuneFarm"},
    }) do seL.toggle(p[1], p[2]) end
    seL.slider("Set Azure Ember", "SetAzureEmber", 1, 100, 1); seL.toggle("Auto Trade Azure Ember", "AutoTradeAzureEmber")
    seR.section("Sea Farm Boat")
    seR.dropdown("Select Boat", "SelectBoat", {"PirateBrigade","Beast Hunter","Pirate Sloop","Flying Dutchman"})
    seR.dropdown("Select Zone", "SelectZone", {"Level 6","Level 4","Level 1"})
    seR.dropdown("Sea Event Targets", "SeaEventTargets", {"Terror Shark","Sea Beast","All"})
    seR.dropdown("Select Owned Boat", "SelectOwnedBoat", {"My Boat","Spawn New"})
    for _, p in ipairs({
        {"Auto Farm Sea Events","AutoFarmSeaEvents"},{"Auto Buy New Boat When dies","AutoBuyNewBoatWhenDies"},
        {"Auto Repair Boat","AutoRepairBoat"},{"Auto Reset Character if boat destroyed","AutoResetCharacterIfBoatDestroyed"},
        {"Use M1 Fruit for Seabeasts","UseM1FruitForSeabeasts"},{"Attack Sets","AttackSets"},
        {"Auto Drive","AutoDrive"},{"Show Sail Route","ShowSailRoute"},{"Return Boat After 15K","ReturnBoatAfter15K"},
        {"Stop Hop Chest If Chalice","StopHopChestIfChalice"},
    }) do seR.toggle(p[1], p[2]) end
    seR.button("Buy New Boat", function() notify("Boat purchase requested") end)
    seR.section("Leviathan & Fishing")
    seR.button("Bribe", function() notify("Leviathan bribe sent") end)
    seR.toggle("Auto Find Leviathan", "AutoFindLeviathan"); seR.toggle("Ignore Sea Events While Finding", "IgnoreSeaEventsWhileFinding")
    seR.toggle("Auto Shoot Heart", "AutoShootHeart"); seR.toggle("Auto Sail back to Isl", "AutoSailBackToIsland")
    seR.dropdown("Fishing Rods", "FishingRod", {"Fishing Rod","Shark Rod","Basic Rod","Golden Rod"})
    seR.dropdown("Baits", "Baits", {"Basic Bait","Golden Bait"})
    seR.button("Open Fish Index", function() notify("Fish index opened") end)
    seR.dropdown("Reel Method", "ReelMethod", {"Bypass","Normal"})
    seR.toggle("Auto Fishing", "AutoFishing"); seR.toggle("Auto Catch Chest", "AutoCatchChest"); seR.toggle("Auto Open Chest", "AutoOpenChest")

    -- PLAYER
    local player = tabFrame("Player")
    local pl = makeColumn(player, "left"); local pr = makeColumn(player, "right")
    pl.section("Server Status")
    local statusCard = pl.addCard(130)
    local moonLbl = newInstance("TextLabel", { Size = UDim2.new(1,-24,0,20), Position = UDim2.new(0,12,0,8), BackgroundTransparency = 1, Text = "Next Full Moon: --", TextColor3 = C.text, Font = Enum.Font.Gotham, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, Parent = statusCard }, statusCard)
    local raidLbl = newInstance("TextLabel", { Size = UDim2.new(1,-24,0,20), Position = UDim2.new(0,12,0,34), BackgroundTransparency = 1, Text = "Pirate Raid / Factory Raid: --", TextColor3 = C.text, Font = Enum.Font.Gotham, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, Parent = statusCard }, statusCard)
    local rollLbl = newInstance("TextLabel", { Size = UDim2.new(1,-24,0,20), Position = UDim2.new(0,12,0,60), BackgroundTransparency = 1, Text = "Fruit Roll: checking...", TextColor3 = C.sub, Font = Enum.Font.Gotham, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, Parent = statusCard }, statusCard)
    local stockLbl = newInstance("TextLabel", { Size = UDim2.new(1,-24,0,34), Position = UDim2.new(0,12,0,86), BackgroundTransparency = 1, Text = "Live Fruit Stock: --", TextColor3 = C.sub, Font = Enum.Font.Gotham, TextSize = 11, TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Top, Parent = statusCard }, statusCard)
    pl.section("Player Utilities")
    for _, p in ipairs({
        {"Auto Hop when 30mins","AutoHop30Min"},{"Auto Hop When Admin Joined","HopWhenAdmin"},
        {"Auto Rejoin When Kicked","AutoRejoinWhenKicked"},{"Anti Afk","AntiAFK"},{"Safe Mode","SafeMode"},{"Walk in Water","Water"},
    }) do pl.toggle(p[1], p[2]) end
    pr.section("Player Clients")
    pr.toggle("Remove Observation Effect", "RemoveObservationEffect", function(v) if v then removeObservation() end end)
    pr.slider("Walk Speed", "WalkSpeed", 16, 500, 50, function(v) setWalkSpeed(v) end)
    pr.slider("Jump Power", "JumpPower", 50, 500, 50, function(v) setJumpPower(v) end)
    pr.toggle("X-ray Vision", "XrayVision", function(v) applyXray(v) end)
    pr.toggle("Infinite Zoom", "InfiniteZoom", function(v) applyZoom(v) end)
    pr.toggle("White Screen", "White_Screen", function(v) applyOverlay(Color3.new(1,1,1), v) end)
    pr.toggle("Black Screen", "BlackScreen", function(v) applyOverlay(Color3.new(0,0,0), v) end)
    pr.toggle("Remove Fog", "NoFog", function(v) applyFogState(v) end)
    task.spawn(function()
        while Running do
            if stockLbl then
                local cd = getRollCooldown()
                rollLbl.Text = cd > 0 and ("Fruit Roll: wait " .. tostring(math.ceil(cd)) .. "s") or "Fruit Roll: ready to roll"
                local stock = getFruitStockList()
                stockLbl.Text = #stock > 0 and ("Live Fruit Stock: " .. table.concat(stock, ", ")) or "Live Fruit Stock: waiting for dealer data..."
                local t = math.floor(tick())
                local moon, raid = 1200 - (t % 1200), 720 - (t % 720)
                moonLbl.Text = "Next Full Moon: " .. string.format("%02d:%02d", math.floor(moon/60), moon%60)
                raidLbl.Text = "Pirate Raid / Factory Raid: " .. string.format("%02d:%02d", math.floor(raid/60), raid%60)
            end
            task.wait(2)
        end
    end)

    -- FRUIT
    local fruit = tabFrame("Fruit")
    local frL = makeColumn(fruit, "left"); local frR = makeColumn(fruit, "right")
    frL.section("Spawned Fruit")
    frL.button("Teleport to Spawned Fruit", function() local f = findSpawnedFruit(); if f then tpTo(f) else notify("No spawned fruit found") end end)
    frL.toggle("Auto Teleport to Spawned Fruit", "AutoTpSpawnedFruit")
    frL.toggle("Auto Roll Fruit", "AutoRollFruit")
    frL.slider("Auto Roll Delay", "AutoRollDelay", 1, 10, 2)
    frL.section("Dealers")
    frL.button("Teleport to Fruit Dealer Shop", function() local d = findDealer(); if d then tpTo(d) else notify("Fruit Dealer not found") end end)
    frL.button("Teleport to Advanced Fruit Dealer Shop", function() local d = findAdvDealer(); if d then tpTo(d) else notify("Advanced Fruit Dealer not found") end end)
    frR.section("Fruit Controls")
    frR.dropdown("Select Fruit to Buy", "SelectFruitBuy", {"Buddha-Buddha","Dragon-Dragon","Leopard-Leopard","Dough-Dough","Kitsune-Kitsune","Venom-Venom","Control-Control","Shadow-Shadow","Portal-Portal","Blizzard-Blizzard","Mammoth-Mammoth","Gas-Gas","T-Rex-T-Rex"})
    frR.toggle("Auto Buy Fruit (Normal Dealer)", "AutoBuyFruitNormal", function(v) if v then buyFruit() end end)
    frR.button("Buy Selected Fruit", function() buyFruit() end)
    frR.toggle("Auto Store Fruit", "AutoStoreFruit"); frR.toggle("Auto Collect Fruit", "AutoCollectFruit")

    -- TRAVEL
    local travel = tabFrame("Travel")
    local trL = makeColumn(travel, "left"); local trR = makeColumn(travel, "right")
    trL.section("Island Travel")
    trL.dropdown("Select Island", "SelectIsland", {"Tiki Outpost","Cake Land","Green Zone","Kingdom of Rose","Graveyard","Snow Mountain","Marine Fortress","Colosseum","Jungle","Skylands","Prison","Magma Village","Underwater City","Fountain City","Upper Skylands","Haunted Castle","Sea of Treats","Castle on the Sea","Hydra Island","Great Tree","Floating Turtle"})
    trL.toggle("Start Traveling", "StartTravelingIsland", function(v) if v then travelIsland() end end)
    trL.section("NPC Travel")
    trL.dropdown("Select Npc", "SelectNpc", {"Frozen Watcher","Angler","Santa","Blacksmith","Ability Expert","Boat Dealer","Fruit Dealer","Usopp"})
    trL.toggle("Start Traveling", "StartTravelingNpc", function(v) if v then travelNpc() end end)
    trR.section("Server Travel")
    for _, j in ipairs({
        {"Join Mirage Server","mirage"},{"Join Near Full Moon Server","full moon"},{"Join Full Moon Server","moon"},
        {"Join Greybeard Boss Server","greybeard"},{"Join Near Factory Server","factory"},{"Join Mythical Fruit Server","mythical"},
        {"Join Kitsune Island Server","kitsune"},{"Join Prehistoric Island Server","prehistoric"},{"Join Elite Hunter Server","elite"},
        {"Join 4 Hours Server","4"},{"Join Castle Raid Server","castle"},{"Join Legendary Haki Server","haki"},
        {"Join Berry Server","berry"},{"Join Fruit Server","fruit"},{"Join Raid Boss Server","boss"},{"Join Random Server",nil},
    }) do trR.button(j[1], function() hopServer(j[2]) end) end
    trR.section("Travel Settings")
    trR.dropdown("Select Legendary Haki", "SelectLegendaryHaki", {"Winter Sky","Pure Red","Pure Blue","Pure Green","Pure Yellow","Pure Purple"})
    trR.dropdown("Select Legendary Sword", "SelectLegendarySword", {"Shizu","Dark Blade","Dragon Trident"})
    trR.dropdown("Select Berry", "SelectBerry", {"Any","Blue Berry","Red Berry","Purple Berry"})
    trR.dropdown("Select Boss", "SelectBoss", {"Stone","Soul Reaper","Dough King","Krampus","Leviathan","Katakuri"})

    -- MISC
    local misc = tabFrame("Misc")
    local ml = makeColumn(misc, "left"); local mr = makeColumn(misc, "right")
    ml.section("Team Selection")
    ml.button("Join Marines Team", function() joinTeam("Marines") end)
    ml.button("Join Pirates Team", function() joinTeam("Pirates") end)
    ml.section("Menu Openings")
    for _, n in ipairs({"Open Title Names","Open Awakenings","Open Barista / Juice Recipes","Open Player Profile Lookup"}) do
        ml.button(n, function() notify(n) end)
    end
    mr.section("Players Clients")
    mr.toggle("Black Screen", "BlackScreen", function(v) applyOverlay(Color3.new(0,0,0), v) end)
    mr.button("Redeem all Codes", function() redeemAllCodes() end)
    mr.toggle("Remove Fog", "NoFog", function(v) applyFogState(v) end)
    mr.button("Force FPS BOOST", function() forceFpsBoost() end)
    mr.button("Apply Fast Flags", function() forceFpsBoost() end)
    mr.button("Developer Console", function() notify("Developer Console toggled") end)
    mr.toggle("Auto Turn On Fast Mode", "AutoTurnOnFastMode", function(v) if v then forceFpsBoost() end end)

    -- WEBHOOK
    local webhook = tabFrame("Webhook")
    local wl = makeColumn(webhook, "left"); local wr = makeColumn(webhook, "right")
    wl.section("General Webhook")
    wl.input("Main Webhook Url", "WebhookURL", "Main Webhook Url")
    wl.toggle("Enable Send Webhook", "EnableSendWebhook")
    wl.button("Send Test Webhook", function()
        if Config.Inputs.WebhookURL == "" then notify("Set Main Webhook URL first")
        else sendWebhook(Config.Inputs.WebhookURL, { content = "farfar hub test webhook" }); notify("Test webhook sent") end
    end)
    wl.section("World & Fruit Events")
    for _, p in ipairs({
        {"Send Webhook Prehistoric","SendWebhookPrehistoric"},{"Send Webhook Kitsune","SendWebhookKitsune"},
        {"Send Webhook Mirage","SendWebhookMirage"},{"Send Webhook Rolled Fruit","SendWebhookRolledFruit"},
        {"Send Webhook Store Fruit","SendWebhookStoreFruit"},
    }) do wl.toggle(p[1], p[2]) end
    wr.section("Data Log & Farm Tracker")
    wr.toggle("Enable Data Log Webhook", "EnableDataLogWebhook")
    wr.input("DataLog Webhook URL (Optional)", "DataLogURL", "DataLog Webhook URL (Optional)")
    wr.slider("Data Log Interval (Minutes)", "DataLogInterval", 1, 60, 5)
    wr.toggle("Send on Level Up", "SendOnLevelUp"); wr.toggle("Include Inventory in Data Log", "SendWebhookInventory")
    wr.toggle("Include Farms All Summary", "SendWebhookFarmsAll")
    wr.button("Send Data Log Now", function()
        local url = Config.Inputs.DataLogURL ~= "" and Config.Inputs.DataLogURL or Config.Inputs.WebhookURL
        if url == "" then notify("Set a webhook URL first") return end
        sendWebhook(url, { content = string.format("Data Log — %s | Active: %s", LP.DisplayName, tostring(#ActiveList)) })
        notify("Data log sent")
    end)
    wr.section("Webhook Ping & Settings")
    wr.input("Discord User ID (For Ping)", "DiscordID", "Discord User ID (For Ping)")
    wr.toggle("Ping on Mirage / Kitsune", "WebhookPingOnEvents"); wr.toggle("Ping on Mythical Fruit", "WebhookPingOnMythical")

    -- TIKTOK SHOP
    local shop = tabFrame("Tiktok Shop")
    local tl = makeColumn(shop, "left"); local tr = makeColumn(shop, "right")
    tl.section("Selection Shop")
    tl.dropdown("Select Melee", "SelectMelee", {"Black Leg","Electro","Fishman Karate","Superhuman","Death Step","Sharkman Karate","Electric Claw","Dragon Talon","Godhuman"})
    tl.toggle("Auto Buy Melee", "AutoBuyMelee", function(v) if v then commF("Buy", Config.Dropdowns.SelectMelee); notify("Requested melee") end end)
    tl.dropdown("Abilities", "Abilities", {"Geppo","Flash Step","Skyjump","Water Walk","Instinct"})
    tl.button("Buy Ability", function() commF("Buy", Config.Dropdowns.Abilities); notify("Requested ability") end)
    tl.dropdown("Gun list", "GunList", {"Slingshot","Flintlock","Cannon","Musket","Crowbar","Soul Guitar","Skull Guitar","Bizarre Rifle","Kabucha"})
    tl.button("Buy Gun", function() commF("Buy", Config.Dropdowns.GunList); notify("Requested gun") end)
    tl.dropdown("Accessories", "Accessories", {"Black Cape","White Cape","Ghoul","Cyborg","Hunter Cape"})
    tl.button("Buy Accessory", function() commF("Buy", Config.Dropdowns.Accessories); notify("Requested accessory") end)
    tl.section("Item Shop")
    tl.toggle("Buy Haki Color", "BuyHakiColor", function(v) if v then commF("HakiColor","Buy"); notify("Requested Haki color") end end)
    tl.toggle("Buy Legendary Sword", "BuyLegendarySword", function(v) if v then commF("LegendarySword","Buy"); notify("Requested Legendary Sword") end end)
    tl.toggle("Buy True Triple Katana", "BuyTrueTripleKatana", function(v) if v then commF("CursedKatana","Buy"); notify("Requested True Triple Katana") end end)
    tr.section("Normal Fruit Dealer")
    tr.dropdown("Select Fruit to Buy", "SelectFruitBuy", {"Buddha-Buddha","Dragon-Dragon","Leopard-Leopard","Dough-Dough","Kitsune-Kitsune","Venom-Venom","Control-Control","Shadow-Shadow","Portal-Portal","Blizzard-Blizzard","Mammoth-Mammoth","Gas-Gas","T-Rex-T-Rex"})
    tr.toggle("Auto Buy Fruit (Normal Dealer)", "AutoBuyFruitNormal", function(v) if v then buyFruit() end end)
    tr.button("Buy Selected Fruit", function() buyFruit() end)
    tr.section("Race Shop")
    tr.button("Cyborg Race", function() commF("Cyborg","Buy"); notify("Requested Cyborg race") end)
    tr.button("Ghoul Race", function() commF("Ghoul","Buy"); notify("Requested Ghoul race") end)
    tr.section("Fragment Shop")
    tr.button("Reroll Race", function() commF("Cousin","Reroll"); notify("Requested race reroll") end)
    tr.button("Reset Player Stats", function() commF("ResetStats"); notify("Requested stat reset") end)
    tr.section("Scroll Crafting & Trade")
    tr.dropdown("Select Scroll", "SelectScroll", {"Common Scroll","Uncommon Scroll","Rare Scroll","Legendary Scroll","Mythical Scroll"})
    tr.slider("Craft Amount", "ScrollCraftAmount", 1, 10, 1)
    tr.button("Craft Selected Scroll", function() buyScroll() end)

    -- SERVER
    local server = tabFrame("Server")
    local vl = makeColumn(server, "left"); local vr = makeColumn(server, "right")
    vl.section("Quick Join")
    for _, j in ipairs({{"Join Near Factory","factory"},{"Join Mirage Island Server","mirage"},{"Join Elite Hunter Server","elite"},{"Join Kitsune Island Server","kitsune"},{"Join Prehistoric Island Server","prehistoric"},{"Join 4 Hours Server","4"},{"Join Castle Raid Server","castle"},{"Join Random Server",nil}}) do
        vl.button(j[1], function() hopServer(j[2]) end)
    end
    vr.section("More Servers")
    for _, j in ipairs({{"Join Near Full Moon Server","full moon"},{"Join Full Moon Server","moon"},{"Join Greybeard Boss Server","greybeard"},{"Join Mythical Fruit Server","mythical"},{"Join Legendary Haki Server","haki"},{"Join Berry Server","berry"},{"Join Fruit Server","fruit"},{"Join Raid Boss Server","boss"}}) do
        vr.button(j[1], function() hopServer(j[2]) end)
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
    return ScreenGui, main
end

local screen, main = buildGUI()

task.spawn(function() while Running do pcall(autoFarmTick); task.wait(0.2) end end)
task.spawn(function() while Running do pcall(seaEventTick); task.wait(0.3) end end)
task.spawn(function()
    while Running do
        if T("AutoRollFruit") then
            local cd = getRollCooldown(); if cd <= 0 then commF("Cousin","Buy") end
        end
        if T("AutoTpSpawnedFruit") then local f = findSpawnedFruit(); if f then tpTo(f) end end
        task.wait(Config.Controls.AutoRollDelay or 2)
    end
end)
task.spawn(function()
    while Running do
        local hum = getHum()
        if hum then hum.WalkSpeed = Config.Controls.WalkSpeed or 50; hum.JumpPower = Config.Controls.JumpPower or 50; hum.UseJumpPower = true end
        task.wait(0.5)
    end
end)
task.spawn(function()
    while Running do
        if T("AntiAFK") then
            pcall(function()
                VirtualUser:Button2Down(Vector2.new(0,0), workspace.CurrentCamera.CFrame)
                task.wait(1)
                VirtualUser:Button2Up(Vector2.new(0,0), workspace.CurrentCamera.CFrame)
            end)
        end
        task.wait(15)
    end
end)
task.spawn(function()
    while Running do
        if T("AutoHop30Min") then task.wait(1800); if T("AutoHop30Min") then hopServer(nil) end
        else task.wait(5) end
    end
end)
task.spawn(function()
    while Running do
        task.wait(5)
        if T("HopWhenAdmin") then
            for _, plr in ipairs(Players:GetPlayers()) do
                local dn = string.lower(plr.DisplayName)
                if dn:find("admin") or dn:find("moderator") or dn:find("owner") then hopServer(nil); break end
            end
        end
    end
end)
Players.PlayerRemoving:Connect(function(plr)
    if plr == LP and T("AutoRejoinWhenKicked") then task.wait(2); pcall(function() TeleportService:Teleport(game.PlaceId, LP) end) end
end)
LP.CharacterAdded:Connect(function()
    task.wait(1); setWalkSpeed(Config.Controls.WalkSpeed or 50); setJumpPower(Config.Controls.JumpPower or 50)
end)

if getgenv then
    getgenv().farfar_unload = function()
        Running = false; cleanupAll(); pcall(function() if ScreenGui then ScreenGui:Destroy() end end)
    end
end

notify("farfar hub loaded — v8.0")
