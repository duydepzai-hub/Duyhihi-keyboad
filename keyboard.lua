-- KeyBoard — Wins Farm Script
local ProxyLib = loadstring(game:HttpGet("https://raw.githubusercontent.com/ProxyHubDev/Proxy.Lib/refs/heads/main/Libary/main.lua"))()
local lib = ProxyLib.new()

local Players           = game:GetService("Players")
local RunService        = game:GetService("RunService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService  = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer
local char = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
local root = char:WaitForChild("HumanoidRootPart")
local hum  = char:WaitForChild("Humanoid")

LocalPlayer.CharacterAdded:Connect(function(newChar)
    char = newChar
    root = char:WaitForChild("HumanoidRootPart")
    hum  = char:WaitForChild("Humanoid")
end)

local Remotes              = ReplicatedStorage:WaitForChild("Remotes")
local UpdateSpeedRemote    = Remotes:WaitForChild("UpdateSpeed")
local EquipStepAwardRemote = Remotes:WaitForChild("EquipStepAward")

local AWARDS = {
    { id = "Award8", minWins = 50000 },
    { id = "Award7", minWins = 15000 },
    { id = "Award6", minWins = 2500  },
    { id = "Award5", minWins = 500   },
    { id = "Award4", minWins = 100   },
    { id = "Award3", minWins = 15    },
    { id = "Award2", minWins = 3     },
}

local WIN_LOCATIONS = {
    { label = "1 Win",      pos = Vector3.new(-16.488636, 6.8571434, 284.741302) },
    { label = "3 Wins",     pos = Vector3.new(-16.488636, 6.8571434, 506.733978) },
    { label = "10 Wins",    pos = Vector3.new(-16.488636, 75.1460419, 774.375122) },
    { label = "20 Wins",    pos = Vector3.new(-16.488636, 75.1460419, 1108.35461) },
    { label = "50 Wins",    pos = Vector3.new(-16.488636, 75.1460419, 1411.3446) },
    { label = "100 Wins",   pos = Vector3.new(-538.371643, 52.5018692, 1447.88953) },
    { label = "150 Wins",   pos = Vector3.new(-1007.7088, 52.5018692, 1447.88953) },
    { label = "300 Wins",   pos = Vector3.new(-1123.46582, 294.501862, 1447.88953) },
    { label = "500 Wins",   pos = Vector3.new(-2970.3374, 294.501709, 1447.88977) },
    { label = "1000 Wins",  pos = Vector3.new(-3938.4209, 294.501709, 1447.88977) },
    { label = "2500 Wins",  pos = Vector3.new(-4368.3374, 469.010712, 1512.42175) },
    { label = "10000 Wins", pos = Vector3.new(-5342.9375, 468.610718, 1457.1217) },
    { label = "25000 Wins", pos = Vector3.new(-6809.9375, 519.610718, 1469.1217) },
    { label = "50000 Wins", pos = Vector3.new(-8353.04883, 482.494202, 1468.88794) }
}

local Options = {
    speedEnabled   = false,
    awardEnabled   = false,
    flyEnabled     = false,
    noclipEnabled  = false,

    rainbowEnabled = false,
    infJumpEnabled = false,
    wsEnabled      = false,
    jpEnabled      = false,
    wsValue        = 16,
    jpValue        = 50,
}

local speedCon, awardCon, flyCon, noclipCon, rainbowCon, infJumpCon, moveCon
local lastAwardEquipped, lastAwardFire = nil, 0
local AWARD_INTERVAL = 5

local function getWins()
    local ls = LocalPlayer:FindFirstChild("leaderstats")
    if not ls then return 0 end
    local v = ls:FindFirstChild("Wins")
    return v and tonumber(v.Value) or 0
end

local function getBestAward()
    local wins = getWins()
    for _, e in ipairs(AWARDS) do
        if wins >= e.minWins then return e.id end
    end
    return nil
end

-- Speed
local function startSpeed()
    if speedCon then return end
    UpdateSpeedRemote:FireServer("Walking")
    speedCon = RunService.Heartbeat:Connect(function()
        if not Options.speedEnabled then speedCon:Disconnect(); speedCon = nil; return end
        UpdateSpeedRemote:FireServer("Walking")
    end)
end

local function stopSpeed()
    Options.speedEnabled = false
    if speedCon then speedCon:Disconnect(); speedCon = nil end
end

-- Award
local function startAward()
    if awardCon then return end
    awardCon = RunService.Heartbeat:Connect(function()
        if not Options.awardEnabled then awardCon:Disconnect(); awardCon = nil; return end
        local now = tick()
        if now - lastAwardFire < AWARD_INTERVAL then return end
        lastAwardFire = now
        local best = getBestAward()
        if best and best ~= lastAwardEquipped then
            EquipStepAwardRemote:FireServer(best)
            lastAwardEquipped = best
        end
    end)
end

local function stopAward()
    Options.awardEnabled = false
    if awardCon then awardCon:Disconnect(); awardCon = nil end
end

-- Teleport
local TweenService = game:GetService("TweenService")
local Debris = game:GetService("Debris")
local tpActive = false

local function drawTrajectory(p1, p2, duration)
    local dist = (p1 - p2).Magnitude
    if dist < 0.1 then return end
    
    local line = Instance.new("Part")
    line.Name = "TeleportTrajectory"
    line.Anchored = true
    line.CanCollide = false
    line.Size = Vector3.new(0.4, 0.4, dist)
    line.CFrame = CFrame.lookAt(p1, p2) * CFrame.new(0, 0, -dist/2)
    line.Material = Enum.Material.Neon
    line.Color = Color3.fromRGB(170, 0, 255) -- Purple to match theme
    line.Transparency = 0.2
    line.Parent = workspace
    
    local fade = TweenService:Create(line, TweenInfo.new(duration, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {Transparency = 1, Size = Vector3.new(0, 0, dist)})
    fade:Play()
    Debris:AddItem(line, duration)
end

local function tpTo(pos)
    if not root or tpActive then return end
    tpActive = true
    
    local speed = 323
    
    local safeY = math.max(root.Position.Y + 86.25, pos.Y + 86.25)
    local p0 = root.Position
    local p1 = Vector3.new(p0.X, safeY, p0.Z)
    local p2 = Vector3.new(pos.X, safeY, pos.Z)
    local p3 = pos + Vector3.new(0, 3, 0)
    
    local t1 = math.max((p0 - p1).Magnitude / speed, 0.05)
    local t2 = math.max((p1 - p2).Magnitude / speed, 0.05)
    local t3 = math.max((p2 - p3).Magnitude / speed, 0.05)
    local totalTime = t1 + t2 + t3
    
    -- Draw the trajectory lines
    drawTrajectory(p0, p1, totalTime + 0.5)
    drawTrajectory(p1, p2, totalTime + 0.5)
    drawTrajectory(p2, p3, totalTime + 0.5)
    
    -- Creamos un BodyVelocity para que la gravedad no nos afecte mientras hacemos el Tween
    local bv = Instance.new("BodyVelocity")
    bv.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
    bv.Velocity = Vector3.zero
    bv.Parent = root
    
    local function tweenTo(targetPos, tTime)
        local tween = TweenService:Create(root, TweenInfo.new(tTime, Enum.EasingStyle.Linear), {CFrame = CFrame.new(targetPos)})
        tween:Play()
        tween.Completed:Wait()
    end
    
    -- 1. Subir a una altura segura
    tweenTo(p1, t1)
    
    -- 2. Moverse en linea recta sobre el destino
    tweenTo(p2, t2)
    
    -- 3. Bajar a la posicion final poco a poco
    tweenTo(p3, t3)
    
    -- Limpiar BodyVelocity
    if bv and bv.Parent then bv:Destroy() end
    tpActive = false
end

-- Fly
local flyBV, flyBG
local function startFly()
    if flyCon then return end
    local cam = workspace.CurrentCamera
    flyBV = Instance.new("BodyVelocity")
    flyBV.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
    flyBV.Velocity = Vector3.zero
    flyBV.Parent   = root
    flyBG = Instance.new("BodyGyro")
    flyBG.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
    flyBG.P = 1e4
    flyBG.Parent = root
    flyCon = RunService.RenderStepped:Connect(function()
        if not Options.flyEnabled then
            if flyBV and flyBV.Parent then flyBV:Destroy() end
            if flyBG and flyBG.Parent then flyBG:Destroy() end
            flyCon:Disconnect(); flyCon = nil; return
        end
        local dir = Vector3.zero
        if UserInputService:IsKeyDown(Enum.KeyCode.W)          then dir = dir + cam.CFrame.LookVector  end
        if UserInputService:IsKeyDown(Enum.KeyCode.S)          then dir = dir - cam.CFrame.LookVector  end
        if UserInputService:IsKeyDown(Enum.KeyCode.A)          then dir = dir - cam.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.D)          then dir = dir + cam.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space)      then dir = dir + Vector3.new(0,1,0)     end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift)  then dir = dir - Vector3.new(0,1,0)     end
        flyBV.Velocity = dir.Magnitude > 0 and dir.Unit * 60 or Vector3.zero
        flyBG.CFrame   = cam.CFrame
    end)
end

local function stopFly()
    Options.flyEnabled = false
    if flyCon then flyCon:Disconnect(); flyCon = nil end
    if flyBV and flyBV.Parent then flyBV:Destroy() end
    if flyBG and flyBG.Parent then flyBG:Destroy() end
end

-- Noclip
local function startNoclip()
    if noclipCon then return end
    noclipCon = RunService.Stepped:Connect(function()
        if not Options.noclipEnabled then noclipCon:Disconnect(); noclipCon = nil; return end
        if char then for _, p in ipairs(char:GetDescendants()) do
            if p:IsA("BasePart") then p.CanCollide = false end
        end end
    end)
end

local function stopNoclip()
    Options.noclipEnabled = false
    if noclipCon then noclipCon:Disconnect(); noclipCon = nil end
    if char then for _, p in ipairs(char:GetDescendants()) do
        if p:IsA("BasePart") then p.CanCollide = true end
    end end
end



-- Rainbow
local rainbowHue = 0
local function startRainbow()
    if rainbowCon then return end
    rainbowCon = RunService.RenderStepped:Connect(function(dt)
        if not Options.rainbowEnabled then
            rainbowCon:Disconnect(); rainbowCon = nil
            if char then for _, p in ipairs(char:GetDescendants()) do
                if p:IsA("BasePart") then p.BrickColor = BrickColor.new("Medium stone grey") end
            end end
            return
        end
        rainbowHue = (rainbowHue + dt * 0.3) % 1
        local col = Color3.fromHSV(rainbowHue, 1, 1)
        if char then for _, p in ipairs(char:GetDescendants()) do
            if p:IsA("BasePart") then p.Color = col end
        end end
    end)
end

local function stopRainbow()
    Options.rainbowEnabled = false
    if rainbowCon then rainbowCon:Disconnect(); rainbowCon = nil end
end

-- Invisible
local function setInvisible(state)
    if not char then return end
    for _, p in ipairs(char:GetDescendants()) do
        if p:IsA("BasePart") and p.Name ~= "HumanoidRootPart" then
            p.Transparency = state and 1 or 0
        end
    end
end

-- Infinite Jump
local function startInfJump()
    if infJumpCon then return end
    infJumpCon = UserInputService.JumpRequest:Connect(function()
        if Options.infJumpEnabled and hum then
            hum:ChangeState(Enum.HumanoidStateType.Jumping)
        end
    end)
end

local function stopInfJump()
    Options.infJumpEnabled = false
    if infJumpCon then infJumpCon:Disconnect(); infJumpCon = nil end
end

-- WalkSpeed / JumpPower loop
local function updateMoveStats()
    if moveCon then moveCon:Disconnect(); moveCon = nil end
    if not (Options.wsEnabled or Options.jpEnabled) then return end
    moveCon = RunService.RenderStepped:Connect(function()
        if not hum then return end
        if Options.wsEnabled then hum.WalkSpeed = Options.wsValue end
        if Options.jpEnabled then hum.JumpPower  = Options.jpValue  end
    end)
end

-- ============ WINDOW ============
local window = lib:CreateWindow({
    Title    = "KeyBoard - Wins Farm",
    Subtitle = "By DryNyx",
    Theme    = "Purple",
    Size     = Vector2.new(650, 450),
    MinSize  = Vector2.new(420, 300),
    AutoSave = true,
    AutoLoad = true,
    DefaultLanguage = "English",
    ConfigPanel = {
        Enabled    = true,
        Acrylic    = true,
        Theme      = true,
        Fps        = true,
        Ping       = true,
        Profile    = true,
    },
})

local Tabs = {
    Speed  = window:CreateTab({ Title = "Speed" }),
    Award  = window:CreateTab({ Title = "Award" }),
    Travel = window:CreateTab({ Title = "Travel" }),
    Extras = window:CreateTab({ Title = "Extras" }),
}

-- ===== SPEED =====
Tabs.Speed:CreateSection({ Text = "Auto Farm Speed" })

Tabs.Speed:CreateToggle({
    Title = "Auto Farm Speed",
    Description  = "Automatically keeps the speed boost active",
    Default = false,
    SaveId = "speedEnabled",
    Callback = function(state)
        Options.speedEnabled = state
        if state then startSpeed(); window:Notify({ Title = "Speed", Text = "Enabled!", Duration = 2 })
        else stopSpeed(); window:Notify({ Title = "Speed", Text = "Disabled.", Duration = 2 }) end
    end
})

Tabs.Speed:CreateButton({
    Title = "Fire Once",
    Description  = "Apply speed boost one time",
    Callback = function()
        UpdateSpeedRemote:FireServer("Walking")
        window:Notify({ Title = "Speed", Text = "Done!", Duration = 2 })
    end
})

-- ===== AWARD =====
Tabs.Award:CreateSection({ Text = "Auto Equip Best Step Award" })

Tabs.Award:CreateToggle({
    Title = "Auto Equip Best Award",
    Description  = "Automatically equips the highest award based on your wins",
    Default = false,
    SaveId = "awardEnabled",
    Callback = function(state)
        Options.awardEnabled = state
        if state then
            lastAwardEquipped = nil; lastAwardFire = 0
            startAward()
            window:Notify({ Title = "Award", Text = "Auto Equip enabled!", Duration = 3 })
        else
            stopAward()
            window:Notify({ Title = "Award", Text = "Disabled.", Duration = 2 })
        end
    end
})

Tabs.Award:CreateButton({
    Title = "Equip Best Now",
    Description  = "Instantly equip the best award available for your wins",
    Callback = function()
        local best = getBestAward()
        if best then
            EquipStepAwardRemote:FireServer(best)
            lastAwardEquipped = best
            window:Notify({ Title = "Award", Text = "Equipped! (Wins: " .. getWins() .. ")", Duration = 4 })
        else
            window:Notify({ Title = "Award", Text = "You need at least 3 wins to unlock an award", Duration = 4 })
        end
    end
})

Tabs.Award:CreateButton({
    Title = "Check My Wins",
    Description  = "Show your current win count",
    Callback = function()
        local w = getWins()
        local best = getBestAward()
        window:Notify({
            Title    = "Wins",
            Text  = "Wins: " .. w .. "  |  Best Award: " .. (best or "None - need 3 wins"),
            Duration = 5
        })
    end
})

-- ===== TRAVEL =====
Tabs.Travel:CreateSection({ Text = "Teleport to Win Zones" })

for _, loc in ipairs(WIN_LOCATIONS) do
    local capturedPos   = loc.pos
    local capturedLabel = loc.label
    Tabs.Travel:CreateButton({
        Title    = capturedLabel,
        Description     = "Teleport to the " .. capturedLabel .. " zone",
        Callback = function()
            tpTo(capturedPos)
            window:Notify({ Title = "Travel", Text = "Teleported to " .. capturedLabel, Duration = 2 })
        end
    })
end

-- ===== EXTRAS =====
Tabs.Extras:CreateSection({ Text = "Movement" })

Tabs.Extras:CreateToggle({
    Title = "WalkSpeed",
    Description  = "Override your character walk speed",
    Default = false,
    SaveId = "wsEnabled",
    Callback = function(state)
        Options.wsEnabled = state
        updateMoveStats()
        window:Notify({ Title = "WalkSpeed", Text = state and "Enabled!" or "Disabled.", Duration = 2 })
    end
})

Tabs.Extras:CreateSlider({
    Title = "Walk Speed Value",
    Min = 1,
    Max = 150,
    Default = 16,
    SaveId = "wsValue",
    Callback = function(v)
        Options.wsValue = v
        if Options.wsEnabled and hum then hum.WalkSpeed = v end
    end
})

Tabs.Extras:CreateToggle({
    Title = "Jump Power",
    Description  = "Override your character jump power",
    Default = false,
    SaveId = "jpEnabled",
    Callback = function(state)
        Options.jpEnabled = state
        updateMoveStats()
        window:Notify({ Title = "Jump Power", Text = state and "Enabled!" or "Disabled.", Duration = 2 })
    end
})

Tabs.Extras:CreateSlider({
    Title = "Jump Power Value",
    Min = 1,
    Max = 200,
    Default = 50,
    SaveId = "jpValue",
    Callback = function(v)
        Options.jpValue = v
        if Options.jpEnabled and hum then hum.JumpPower = v end
    end
})

Tabs.Extras:CreateToggle({
    Title = "Infinite Jump",
    Description  = "Jump as many times as you want mid-air",
    Default = false,
    SaveId = "infJumpEnabled",
    Callback = function(state)
        Options.infJumpEnabled = state
        if state then startInfJump() else stopInfJump() end
        window:Notify({ Title = "Infinite Jump", Text = state and "Enabled!" or "Disabled.", Duration = 2 })
    end
})

Tabs.Extras:CreateToggle({
    Title = "Fly",
    Description  = "Fly freely with WASD + Space / Shift",
    Default = false,
    SaveId = "flyEnabled",
    Callback = function(state)
        Options.flyEnabled = state
        if state then startFly() else stopFly() end
        window:Notify({ Title = "Fly", Text = state and "Fly ON" or "Fly OFF", Duration = 2 })
    end
})

Tabs.Extras:CreateToggle({
    Title = "Noclip",
    Description  = "Walk through walls and objects",
    Default = false,
    SaveId = "noclipEnabled",
    Callback = function(state)
        Options.noclipEnabled = state
        if state then startNoclip() else stopNoclip() end
        window:Notify({ Title = "Noclip", Text = state and "Noclip ON" or "Noclip OFF", Duration = 2 })
    end
})

Tabs.Extras:CreateSection({ Text = "Character" })

Tabs.Extras:CreateToggle({
    Title = "Rainbow Character",
    Description  = "Your character cycles through rainbow colors",
    Default = false,
    SaveId = "rainbowEnabled",
    Callback = function(state)
        Options.rainbowEnabled = state
        if state then startRainbow() else stopRainbow() end
        window:Notify({ Title = "Rainbow", Text = state and "Rainbow ON" or "Rainbow OFF", Duration = 2 })
    end
})

Tabs.Extras:CreateToggle({
    Title = "Invisible",
    Description  = "Make your character invisible (local only)",
    Default = false,
    SaveId = "invisEnabled",
    Callback = function(state)
        setInvisible(state)
        window:Notify({ Title = "Invisible", Text = state and "Invisible ON" or "Visible", Duration = 2 })
    end
})

Tabs.Extras:CreateSection({ Text = "Players" })

Tabs.Extras:CreateButton({
    Title = "Reset Character",
    Description  = "Quickly respawn your character",
    Callback = function()
        if hum then hum.Health = 0 end
    end
})
