--============================================================
--  farfar hub v10.0  |  Blox Fruits  |  Mobile Floating Button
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

local C = {
    bg = Color3.fromRGB(10,24,18), bar = Color3.fromRGB(14,34,26),
    card = Color3.fromRGB(18,42,32), cardHi = Color3.fromRGB(24,54,40),
    border = Color3.fromRGB(32,76,58), accent = Color3.fromRGB(36,214,140),
    text = Color3.fromRGB(235,246,240), sub = Color3.fromRGB(150,190,170),
    off = Color3.fromRGB(52,76,66), knob = Color3.fromRGB(246,252,249),
    darkInk = Color3.fromRGB(6,22,15), yellow = Color3.fromRGB(245,200,80),
}

local Config = {
    Toggles = {
        AutoAFK = true, NoFog = true, AutoAttackGun = true, attackmobs = true,
        attackplayers = true, RemoveAnimationFast = true, ShootGunTyrant = true,
        ShootGunVolcano = true, Water = true, AutoCleanMemory = true,
        ProtectBoat = true, DodgeTerror = true, DodgefSeabeast = true,
        HopWhenAdmin = true,
    },
    Controls = {
        FarmDistance = 1500, WalkSpeed = 50, JumpPower = 50,
        HealthMob = 25, ShootAmount = 1, FastAttackM1 = 0.05, AutoRollDelay = 2,
    },
}

local function T(k) return Config.Toggles[k] == true end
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

local function hopServer(tag)
    local placeId, jobId = game.PlaceId, nil
    local ok, pages = pcall(function()
        return HttpService:JSONDecode(game:HttpGet(
            ("https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Asc&limit=100"):format(placeId)
        ))
    end)
    if ok and pages and pages.data then
        for _, srv in ipairs(pages.data) do
            if srv.playing < srv.maxPlayers and srv.id ~= game.JobId then
                jobId = srv.id
                if tag == nil or tag == "" then break end
                local ok2, detail = pcall(function()
                    return HttpService:JSONDecode(game:HttpGet(
                        ("https://games.roblox.com/v1/games/%d/servers/%s"):format(placeId, srv.id)
                    ))
                end)
                if ok2 and detail then
                    local label = string.lower(tostring(detail.name or "") .. " " .. tostring(detail.host or ""))
                    if string.find(label, string.lower(tag), 1, true) then break end
                end
            end
        end
    end
    if jobId then
        pcall(function() TeleportService:TeleportToPlaceInstance(placeId, jobId, LP) end)
        return
    end
    pcall(function() TeleportService:Teleport(placeId, LP) end)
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

local function applyFog(on)
    pcall(function()
        Lighting.FogEnd = on and 1000000 or 100000
        Lighting.FogStart = on and 1000000 or 0
    end)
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

-- Exact green-box protection method that worked on your screen
local function protectGui(g)
    pcall(function()
        if syn and syn.protect_gui then syn.protect_gui(g) end
        if protect_gui then protect_gui(g) end
    end)
    local parent = (gethui and gethui()) or CoreGui
    g.Parent = parent
end

local hubGui = mk("ScreenGui", { Name = "farfar_hub_main", ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling })
protectGui(hubGui)

local floatBtn = mk("TextButton", {
    Size = UDim2.new(0, 64, 0, 64),
    Position = UDim2.new(0, 20, 0.5, -32),
    BackgroundColor3 = C.accent,
    Text = "FARFAR",
    TextColor3 = C.darkInk,
    TextScaled = true,
    Font = Enum.Font.GothamBold,
    BorderSizePixel = 0,
    ZIndex = 50,
    Parent = hubGui,
})
corner(floatBtn, 32)

local main = mk("Frame", {
    Size = UDim2.new(0, 640, 0, 440),
    Position = UDim2.new(0.5, -320, 0.5, -220),
    BackgroundColor3 = C.bg,
    BorderSizePixel = 0,
    Visible = true,
    ZIndex = 40,
    Parent = hubGui,
})
corner(main, 12)

local header = mk("Frame", {
    Size = UDim2.new(1, 0, 0, 44),
    BackgroundColor3 = C.bar,
    BorderSizePixel = 0,
    Parent = main,
})
mk("TextLabel", {
    Size = UDim2.new(0, 220, 1, 0), Position = UDim2.new(0, 14, 0, 0),
    BackgroundTransparency = 1, Text = "farfar hub v10.0", TextColor3 = C.text,
    Font = Enum.Font.GothamBold, TextSize = 15,
    TextXAlignment = Enum.TextXAlignment.Left, Parent = header,
})

local closeBtn = mk("TextButton", {
    Size = UDim2.new(0, 30, 0, 28), Position = UDim2.new(1, -36, 0.5, -14),
    BackgroundColor3 = C.card, BorderSizePixel = 0, Text = "X",
    TextColor3 = C.text, Font = Enum.Font.GothamBold, TextSize = 13,
    Parent = header,
})
corner(closeBtn, 6)
closeBtn.MouseButton1Click:Connect(function() main.Visible = false end)
floatBtn.MouseButton1Click:Connect(function() main.Visible = not main.Visible end)

local tabHolder = mk("ScrollingFrame", {
    Size = UDim2.new(1, -12, 0, 34),
    Position = UDim2.new(0, 6, 0, 46),
    BackgroundColor3 = C.bar,
    BorderSizePixel = 0,
    ScrollBarThickness = 0,
    CanvasSize = UDim2.new(0, 0, 0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.X,
    ScrollingDirection = Enum.ScrollingDirection.X,
    Parent = main,
})
corner(tabHolder, 8)

local content = mk("ScrollingFrame", {
    Size = UDim2.new(1, -12, 1, -86),
    Position = UDim2.new(0, 6, 0, 84),
    BackgroundColor3 = C.bg,
    BorderSizePixel = 0,
    ScrollBarThickness = 2,
    CanvasSize = UDim2.new(0, 0, 0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
    Parent = main,
})

local pages = {}
local function clearContent()
    for _, ch in ipairs(content:GetChildren()) do ch:Destroy() end
    content.CanvasSize = UDim2.new(0, 0, 0, 0)
end

local function addToggle(label, key)
    local y = #content:GetChildren() * 46
    local card = mk("Frame", {
        Size = UDim2.new(1, -8, 0, 40), Position = UDim2.new(0, 4, 0, y),
        BackgroundColor3 = C.card, BorderSizePixel = 0, Parent = content,
    })
    corner(card, 8)
    mk("TextLabel", {
        Size = UDim2.new(1, -56, 1, 0), Position = UDim2.new(0, 10, 0, 0),
        BackgroundTransparency = 1, Text = label, TextColor3 = C.text,
        Font = Enum.Font.Gotham, TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left, Parent = card,
    })
    local btn = mk("TextButton", {
        Size = UDim2.new(0, 40, 0, 20), Position = UDim2.new(1, -48, 0.5, -10),
        BackgroundColor3 = T(key) and C.accent or C.off,
        BorderSizePixel = 0, Text = "", Parent = card,
    })
    corner(btn, 10)
    btn.MouseButton1Click:Connect(function()
        Config.Toggles[key] = not Config.Toggles[key]
        btn.BackgroundColor3 = Config.Toggles[key] and C.accent or C.off
    end)
end

local function addButton(label, cb)
    local y = #content:GetChildren() * 46
    local btn = mk("TextButton", {
        Size = UDim2.new(1, -8, 0, 38), Position = UDim2.new(0, 4, 0, y),
        BackgroundColor3 = C.card, BorderSizePixel = 0, Text = label,
        TextColor3 = C.text, Font = Enum.Font.Gotham, TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left, Parent = content,
    })
    corner(btn, 8)
    btn.MouseButton1Click:Connect(function() pcall(cb) end)
end

local tabList = {
    {
        name = "Home",
        items = {
            {"Anti AFK", "toggle", "AutoAFK"},
            {"Remove Fog", "toggle", "NoFog"},
            {"Auto Attack Gun", "toggle", "AutoAttackGun"},
            {"Attack Mobs", "toggle", "attackmobs"},
            {"Attack Players", "toggle", "attackplayers"},
            {"Remove Fast Attack Animation", "toggle", "RemoveAnimationFast"},
            {"Auto Clean Memory", "toggle", "AutoCleanMemory"},
        },
    },
    {
        name = "Farm",
        items = {
            {"Auto Farm", "toggle", "AutoFarm"},
            {"Auto Farm Mobs", "toggle", "AutoFarmMobs"},
            {"Auto Farm Chest", "toggle", "AutoFarmChest"},
            {"Auto Farm Material", "toggle", "AutoFarmMaterial"},
            {"Auto Collect Presents", "toggle", "AutoCollectPresents"},
            {"Auto Farm Gift Boxes", "toggle", "AutoFarmGiftBoxes"},
            {"Auto Dough King", "toggle", "AutoDoughKing"},
            {"Auto Krampus", "toggle", "AutoKrampus"},
            {"Walk in Water", "toggle", "Water"},
            {"Shoot Gun Tyrant", "toggle", "ShootGunTyrant"},
            {"Shoot Gun Volcano", "toggle", "ShootGunVolcano"},
        },
    },
    {
        name = "Sub Farm",
        items = {
            {"Auto Kill Dough King", "toggle", "AutoKillDoughKing"},
            {"Auto Kill Rip Indra", "toggle", "AutoKillRipIndra"},
            {"Auto Pirate Raid", "toggle", "AutoPirateRaid"},
            {"Auto Factory Raid", "toggle", "AutoFactoryRaid"},
            {"Auto Get Tushita", "toggle", "AutoGetTushita"},
            {"Auto Get CDK", "toggle", "AutoGetCDK"},
            {"Auto Get TTK", "toggle", "AutoGetTTK"},
        },
    },
    {
        name = "Sea Events",
        items = {
            {"Auto Kill Sea Beasts", "toggle", "AutoKillSeaBeast"},
            {"Auto Kill Leviathan", "toggle", "AutoKillLeviathan"},
            {"Auto Find Kitsune Island", "toggle", "AutoFindKitsuneIsland"},
            {"Auto Collect Shrines", "toggle", "AutoCollectShrines"},
            {"Auto Kill Lava Golem", "toggle", "AutoKillLavaGolem"},
            {"Auto Patch Volcano", "toggle", "AutoPatchVolcano"},
            {"Auto Dodge Terror Shark", "toggle", "DodgeTerror"},
            {"Auto Dodge Seabeast", "toggle", "DodgefSeabeast"},
        },
    },
    {
        name = "Player",
        items = {
            {"Auto Hop When Admin Joined", "toggle", "HopWhenAdmin"},
            {"Auto Rejoin When Kicked", "toggle", "AutoRejoinWhenKicked"},
            {"Auto Hop 30 Min", "toggle", "AutoHop30Min"},
            {"Infinite Zoom", "toggle", "InfiniteZoom"},
            {"X-ray Vision", "toggle", "XrayVision"},
            {"Black Screen", "toggle", "BlackScreen"},
            {"Join Pirates Team", "button", function() commF("SetTeam", "Pirates") end},
            {"Join Marines Team", "button", function() commF("SetTeam", "Marines") end},
            {"Redeem All Codes", "button", function() for _, c in ipairs({"Sub2UncleKizaru","FREESTATRESET","Refund","TheGreatAce"}) do commF("Redeem", c) end end},
        },
    },
    {
        name = "Travel",
        items = {
            {"Join Near Factory Server", "button", function() hopServer("factory") end},
            {"Join Mirage Server", "button", function() hopServer("mirage") end},
            {"Join Kitsune Island Server", "button", function() hopServer("kitsune") end},
            {"Join Prehistoric Island Server", "button", function() hopServer("prehistoric") end},
            {"Join Near Full Moon Server", "button", function() hopServer("full moon") end},
            {"Join Full Moon Server", "button", function() hopServer("moon") end},
            {"Join Greybeard Boss Server", "button", function() hopServer("greybeard") end},
            {"Join Mythical Fruit Server", "button", function() hopServer("mythical") end},
            {"Join Legendary Haki Server", "button", function() hopServer("haki") end},
            {"Join Berry Server", "button", function() hopServer("berry") end},
            {"Join Fruit Server", "button", function() hopServer("fruit") end},
            {"Join Raid Boss Server", "button", function() hopServer("boss") end},
            {"Join Random Server", "button", function() hopServer(nil) end},
        },
    },
}

local tx = 0
for _, tab in ipairs(tabList) do
    local btn = mk("TextButton", {
        Size = UDim2.new(0, 0, 0, 28), Position = UDim2.new(0, tx, 0, 3),
        AutomaticSize = Enum.AutomaticSize.X,
        BackgroundColor3 = C.card, BorderSizePixel = 0,
        Text = " " .. tab.name .. " ", TextColor3 = C.text,
        Font = Enum.Font.GothamMedium, TextSize = 11, Parent = tabHolder,
    })
    corner(btn, 6)
    tx = tx + (#tab.name * 7 + 24)

    btn.MouseButton1Click:Connect(function()
        for _, b in ipairs(tabHolder:GetChildren()) do
            if b:IsA("TextButton") then
                b.BackgroundColor3 = C.card
                b.TextColor3 = C.text
            end
        end
        btn.BackgroundColor3 = C.accent
        btn.TextColor3 = C.darkInk
        clearContent()
        for _, item in ipairs(tab.items) do
            if item[2] == "toggle" then
                addToggle(item[1], item[3])
            elseif item[2] == "button" then
                addButton(item[1], item[3])
            end
        end
    end)
    table.insert(pages, btn)
end

if pages[1] then pages[1]:FireClick() end

local conn1
conn1 = task.spawn(function()
    while hubGui.Parent do
        task.wait(0.25)
        if T("AutoFarm") or T("AutoFarmMobs") then
            local hrp = getHRP()
            if hrp then
                local t = findNearestMob(Config.Controls.FarmDistance)
                if t then hrp.CFrame = t.Position + Vector3.new(0,4,0); attack() end
            end
        elseif T("AutoAttackGun") or T("attackmobs") then
            attack()
        end
        if T("NoFog") then applyFog(true) end
        local h = getHum()
        if h then h.WalkSpeed = Config.Controls.WalkSpeed or 50; h.JumpPower = Config.Controls.JumpPower or 50 end
    end
end)

print("[farfar hub] loaded v10.0 — tap FARFAR button if menu closed")
