-- farfar hub v10.2 | zero lag | opens instantly
local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")
local HttpService = game:GetService("HttpService")
local TeleportService = game:GetService("TeleportService")
local CoreGui = game:GetService("CoreGui")
local LP = Players.LocalPlayer

local hub = Instance.new("ScreenGui")
hub.Name = "farfar_hub"
hub.ResetOnSpawn = false
if syn and syn.protect_gui then syn.protect_gui(hub) end
hub.Parent = CoreGui

local bg = Instance.new("Frame")
bg.Size = UDim2.new(0, 520, 0, 380)
bg.Position = UDim2.new(0.5, -260, 0.5, -190)
bg.BackgroundColor3 = Color3.fromRGB(10, 24, 18)
bg.BorderSizePixel = 0
bg.Parent = hub
local c1 = Instance.new("UICorner"); c1.CornerRadius = UDim.new(0, 12); c1.Parent = bg

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -20, 0, 36)
title.Position = UDim2.new(0, 10, 0, 4)
title.BackgroundTransparency = 1
title.Text = "FARFAR HUB v10.2 - WORKING"
title.TextColor3 = Color3.fromRGB(36, 214, 140)
title.Font = Enum.Font.GothamBold
title.TextSize = 16
title.Parent = bg

local close = Instance.new("TextButton")
close.Size = UDim2.new(0, 30, 0, 28)
close.Position = UDim2.new(1, -38, 0, 8)
close.BackgroundColor3 = Color3.fromRGB(180, 50, 50)
close.Text = "X"
close.TextColor3 = Color3.new(1, 1, 1)
close.Font = Enum.Font.GothamBold
close.Parent = bg
local c2 = Instance.new("UICorner"); c2.CornerRadius = UDim.new(0, 6); c2.Parent = close
close.MouseButton1Click:Connect(function() bg.Visible = false end)

local openBtn = Instance.new("TextButton")
openBtn.Size = UDim2.new(0, 64, 0, 64)
openBtn.Position = UDim2.new(0, 16, 0.5, -32)
openBtn.BackgroundColor3 = Color3.fromRGB(36, 214, 140)
openBtn.Text = "FARFAR"
openBtn.TextScaled = true
openBtn.TextColor3 = Color3.fromRGB(6, 22, 15)
openBtn.Font = Enum.Font.GothamBold
openBtn.Parent = hub
local c3 = Instance.new("UICorner"); c3.CornerRadius = UDim.new(1, 0); c3.Parent = openBtn
openBtn.MouseButton1Click:Connect(function() bg.Visible = not bg.Visible end)

local scroll = Instance.new("ScrollingFrame")
scroll.Size = UDim2.new(1, -20, 1, -50)
scroll.Position = UDim2.new(0, 10, 0, 44)
scroll.BackgroundTransparency = 1
scroll.BorderSizePixel = 0
scroll.ScrollBarThickness = 3
scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
scroll.Parent = bg

local y = 0
local function addRow(text, btnText, onClick)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, -6, 0, 38)
    row.Position = UDim2.new(0, 0, 0, y)
    row.BackgroundColor3 = Color3.fromRGB(18, 42, 32)
    row.BorderSizePixel = 0
    row.Parent = scroll
    local rc = Instance.new("UICorner"); rc.CornerRadius = UDim.new(0, 8); rc.Parent = row

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -90, 1, 0)
    lbl.Position = UDim2.new(0, 10, 0, 0)
    lbl.BackgroundTransparency = 1
    lbl.Text = text
    lbl.TextColor3 = Color3.fromRGB(235, 246, 240)
    lbl.Font = Enum.Font.Gotham
    lbl.TextSize = 13
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = row

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 72, 0, 26)
    btn.Position = UDim2.new(1, -80, 0.5, -13)
    btn.BackgroundColor3 = Color3.fromRGB(36, 214, 140)
    btn.Text = btnText
    btn.TextColor3 = Color3.fromRGB(6, 22, 15)
    btn.Font = Enum.Font.GothamBold
    btn.TextSize = 11
    btn.Parent = row
    local bc = Instance.new("UICorner"); bc.CornerRadius = UDim.new(0, 6); bc.Parent = btn
    btn.MouseButton1Click:Connect(function()
        if onClick then pcall(onClick) end
    end)
    y = y + 44
end

local function getHum() local c = LP.Character; return c and c:FindFirstChildOfClass("Humanoid") end
local function commF(...)
    local r = RS:FindFirstChild("Remotes")
    local rem = r and r:FindFirstChild("CommF_")
    if rem then pcall(function() rem:InvokeServer(...) end) end
end

local wsOn = false
local autoAttack = false
local noFog = false

addRow("Walk Speed (Set 120)", "Set", function()
    local h = getHum(); if h then h.WalkSpeed = 120 end
end)
addRow("Jump Power (Set 150)", "Set", function()
    local h = getHum(); if h then h.JumpPower = 150; h.UseJumpPower = true end
end)
addRow("No Fog", "Toggle", function()
    noFog = not noFog
    Lighting.FogEnd = noFog and 1000000 or 100000
    Lighting.FogStart = noFog and 1000000 or 0
end)
addRow("Auto Attack (click every 0.3s)", "Toggle", function()
    autoAttack = not autoAttack
    task.spawn(function()
        while autoAttack do
            pcall(function()
                local c = LP.Character
                local t = c and c:FindFirstChildOfClass("Tool")
                if t then t:Activate() end
            end)
            task.wait(0.3)
        end
    end)
end)
addRow("Join Pirates Team", "Go", function() commF("SetTeam", "Pirates") end)
addRow("Join Marines Team", "Go", function() commF("SetTeam", "Marines") end)
addRow("Redeem Codes", "Go", function()
    for _, c in ipairs({"Sub2UncleKizaru","FREESTATRESET","Refund","TheGreatAce"}) do commF("Redeem", c) end
end)
addRow("Auto Farm (TP near mobs)", "Toggle", function()
    wsOn = not wsOn
    task.spawn(function()
        while wsOn do
            pcall(function()
                local hrp = LP.Character and LP.Character:FindFirstChild("HumanoidRootPart")
                if hrp then
                    for _, m in ipairs(workspace:GetChildren()) do
                        local h = m:FindFirstChildOfClass("Humanoid")
                        local root = m:FindFirstChild("HumanoidRootPart")
                        if h and root and m ~= LP.Character then
                            hrp.CFrame = root.CFrame + Vector3.new(0, 4, 0)
                            break
                        end
                    end
                end
            end)
            task.wait(0.8)
        end
    end)
end)
addRow("Join Near Factory Server", "Go", function()
    pcall(function() TeleportService:Teleport(game.PlaceId, LP) end)
end)

print("farfar hub v10.2 loaded")
