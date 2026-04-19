--[[
    GOD PARRY - FIXED & SAFE VERSION
    - No character glitching
    - Works in lobby + arena (auto-detects)
    - Smooth GUI with toggle
    - Lightweight loops
]]

-- ===================== SERVICES =====================
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local VirtualInputManager = game:GetService("VirtualInputManager")
local LocalPlayer = Players.LocalPlayer

-- ===================== SETTINGS =====================
local Settings = {
    AutoParryEnabled = true,
    ParryDistance = 120,
    ParryCooldown = 0.08,
    ParryKey = Enum.KeyCode.F,

    SafeMode = true,          -- Always use VirtualInputManager
    DebugMode = true,
    ShowGUI = true
}

-- ===================== SIMPLE STEALTH (NO PHYSICS TAMPERING) =====================
local function SetupBasicBypass()
    pcall(function()
        local oldFireServer
        oldFireServer = hookfunction(Instance.new("RemoteEvent").FireServer, function(self, ...)
            local name = self.Name:lower()
            if name:find("anticheat") or name:find("report") or name:find("iac") then
                return
            end
            return oldFireServer(self, ...)
        end)
    end)
    if Settings.DebugMode then print("[Safe] Basic bypass enabled") end
end
SetupBasicBypass()

local function PressKey(key)
    if Settings.SafeMode then
        VirtualInputManager:SendKeyEvent(true, key, false, nil)
        task.wait(0.02)
        VirtualInputManager:SendKeyEvent(false, key, false, nil)
    else
        pcall(function() keypress(key) end)
        task.wait(0.02)
        pcall(function() keyrelease(key) end)
    end
end

-- ===================== GUI (Works even if CoreGui is blocked) =====================
local function CreateGUI()
    local success, gui = pcall(function()
        local sg = Instance.new("ScreenGui")
        sg.Name = "GodParryGUI_Fixed"
        sg.ResetOnSpawn = false
        -- Try CoreGui first, fallback to PlayerGui
        pcall(function() sg.Parent = game:GetService("CoreGui") end)
        if not sg.Parent then sg.Parent = LocalPlayer:WaitForChild("PlayerGui") end
        return sg
    end)
    if not success then return nil end

    local ScreenGui = gui

    -- Toggle Button (Green Circle)
    local ToggleBtn = Instance.new("ImageButton")
    ToggleBtn.Size = UDim2.new(0, 45, 0, 45)
    ToggleBtn.Position = UDim2.new(0, 20, 0.5, -22)
    ToggleBtn.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
    ToggleBtn.BorderSizePixel = 0
    ToggleBtn.Image = "rbxassetid://3926305904"
    ToggleBtn.ImageColor3 = Color3.fromRGB(0, 255, 100)
    ToggleBtn.Parent = ScreenGui
    Instance.new("UICorner", ToggleBtn).CornerRadius = UDim.new(1, 0)

    -- Main Frame
    local Main = Instance.new("Frame")
    Main.Size = UDim2.new(0, 300, 0, 380)
    Main.Position = UDim2.new(0, 80, 0.5, -190)
    Main.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
    Main.BorderSizePixel = 0
    Main.Visible = false
    Main.Parent = ScreenGui
    Instance.new("UICorner", Main).CornerRadius = UDim.new(0, 8)

    -- Title Bar (Draggable)
    local TitleBar = Instance.new("Frame")
    TitleBar.Size = UDim2.new(1, 0, 0, 30)
    TitleBar.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    TitleBar.BorderSizePixel = 0
    TitleBar.Parent = Main
    Instance.new("UICorner", TitleBar).CornerRadius = UDim.new(0, 8)

    local Title = Instance.new("TextLabel")
    Title.Size = UDim2.new(1, -60, 1, 0)
    Title.Position = UDim2.new(0, 12, 0, 0)
    Title.BackgroundTransparency = 1
    Title.Text = "⚡ GOD PARRY (FIXED)"
    Title.TextColor3 = Color3.fromRGB(255, 255, 255)
    Title.Font = Enum.Font.GothamBold
    Title.TextSize = 14
    Title.TextXAlignment = Enum.TextXAlignment.Left
    Title.Parent = TitleBar

    local Close = Instance.new("TextButton")
    Close.Size = UDim2.new(0, 26, 0, 26)
    Close.Position = UDim2.new(1, -30, 0, 2)
    Close.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
    Close.BorderSizePixel = 0
    Close.Text = "✕"
    Close.TextColor3 = Color3.fromRGB(255, 255, 255)
    Close.Font = Enum.Font.GothamBold
    Close.TextSize = 16
    Close.Parent = TitleBar
    Instance.new("UICorner", Close).CornerRadius = UDim.new(0, 6)

    -- Dragging
    local drag, startPos, startInput = false, nil, nil
    TitleBar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            drag = true
            startPos = Main.Position
            startInput = input.Position
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if drag and input.UserInputType == Enum.UserInputType.MouseMovement then
            local delta = input.Position - startInput
            Main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then drag = false end
    end)

    -- Content Area
    local Content = Instance.new("ScrollingFrame")
    Content.Size = UDim2.new(1, -16, 1, -45)
    Content.Position = UDim2.new(0, 8, 0, 35)
    Content.BackgroundTransparency = 1
    Content.BorderSizePixel = 0
    Content.ScrollBarThickness = 3
    Content.CanvasSize = UDim2.new(0, 0, 0, 0)
    Content.Parent = Main

    -- Toggle Creation Helper
    local function AddToggle(y, text, default, callback)
        local frame = Instance.new("Frame")
        frame.Size = UDim2.new(1, 0, 0, 32)
        frame.Position = UDim2.new(0, 0, 0, y)
        frame.BackgroundTransparency = 1
        frame.Parent = Content

        local label = Instance.new("TextLabel")
        label.Size = UDim2.new(0.65, 0, 1, 0)
        label.BackgroundTransparency = 1
        label.Text = text
        label.TextColor3 = Color3.fromRGB(220, 220, 220)
        label.Font = Enum.Font.Gotham
        label.TextSize = 13
        label.TextXAlignment = Enum.TextXAlignment.Left
        label.Parent = frame

        local toggle = Instance.new("TextButton")
        toggle.Size = UDim2.new(0, 40, 0, 18)
        toggle.Position = UDim2.new(0.7, 0, 0.5, -9)
        toggle.BackgroundColor3 = default and Color3.fromRGB(0, 180, 100) or Color3.fromRGB(100, 100, 100)
        toggle.BorderSizePixel = 0
        toggle.Text = ""
        toggle.AutoButtonColor = false
        toggle.Parent = frame
        Instance.new("UICorner", toggle).CornerRadius = UDim.new(1, 0)

        local knob = Instance.new("Frame")
        knob.Size = UDim2.new(0, 16, 0, 16)
        knob.Position = default and UDim2.new(1, -17, 0.5, -8) or UDim2.new(0, 1, 0.5, -8)
        knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        knob.BorderSizePixel = 0
        knob.Parent = toggle
        Instance.new("UICorner", knob).CornerRadius = UDim.new(1, 0)

        local state = default
        toggle.MouseButton1Click:Connect(function()
            state = not state
            toggle.BackgroundColor3 = state and Color3.fromRGB(0, 180, 100) or Color3.fromRGB(100, 100, 100)
            TweenService:Create(knob, TweenInfo.new(0.15), {
                Position = state and UDim2.new(1, -17, 0.5, -8) or UDim2.new(0, 1, 0.5, -8)
            }):Play()
            callback(state)
        end)
        return state
    end

    local function AddSlider(y, text, min, max, default, callback)
        local frame = Instance.new("Frame")
        frame.Size = UDim2.new(1, 0, 0, 45)
        frame.Position = UDim2.new(0, 0, 0, y)
        frame.BackgroundTransparency = 1
        frame.Parent = Content

        local label = Instance.new("TextLabel")
        label.Size = UDim2.new(1, 0, 0, 18)
        label.BackgroundTransparency = 1
        label.Text = text .. ": " .. tostring(default)
        label.TextColor3 = Color3.fromRGB(220, 220, 220)
        label.Font = Enum.Font.Gotham
        label.TextSize = 13
        label.TextXAlignment = Enum.TextXAlignment.Left
        label.Parent = frame

        local bg = Instance.new("Frame")
        bg.Size = UDim2.new(1, 0, 0, 4)
        bg.Position = UDim2.new(0, 0, 0, 24)
        bg.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
        bg.BorderSizePixel = 0
        bg.Parent = frame
        Instance.new("UICorner", bg).CornerRadius = UDim.new(0, 2)

        local fill = Instance.new("Frame")
        fill.Size = UDim2.new((default - min) / (max - min), 0, 1, 0)
        fill.BackgroundColor3 = Color3.fromRGB(0, 140, 255)
        fill.BorderSizePixel = 0
        fill.Parent = bg
        Instance.new("UICorner", fill).CornerRadius = UDim.new(0, 2)

        local knobBtn = Instance.new("TextButton")
        knobBtn.Size = UDim2.new(0, 14, 0, 14)
        knobBtn.Position = UDim2.new((default - min) / (max - min), -7, 0.5, -7)
        knobBtn.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        knobBtn.BorderSizePixel = 0
        knobBtn.Text = ""
        knobBtn.AutoButtonColor = false
        knobBtn.Parent = bg
        Instance.new("UICorner", knobBtn).CornerRadius = UDim.new(1, 0)

        local value = default
        local draggingSlider = false

        local function update(input)
            local rel = math.clamp((input.Position.X - bg.AbsolutePosition.X) / bg.AbsoluteSize.X, 0, 1)
            value = math.floor(min + rel * (max - min))
            label.Text = text .. ": " .. tostring(value)
            fill.Size = UDim2.new(rel, 0, 1, 0)
            knobBtn.Position = UDim2.new(rel, -7, 0.5, -7)
            callback(value)
        end

        knobBtn.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 then draggingSlider = true end end)
        bg.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 then update(i); draggingSlider = true end end)
        UserInputService.InputChanged:Connect(function(i) if draggingSlider and i.UserInputType == Enum.UserInputType.MouseMovement then update(i) end end)
        UserInputService.InputEnded:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 then draggingSlider = false end end)
    end

    -- Build UI
    local yPos = 10
    AddToggle(yPos, "Auto Parry Enabled", Settings.AutoParryEnabled, function(v) Settings.AutoParryEnabled = v end)
    yPos = yPos + 38
    AddSlider(yPos, "Parry Distance", 50, 250, Settings.ParryDistance, function(v) Settings.ParryDistance = v end)
    yPos = yPos + 50
    AddSlider(yPos, "Parry Cooldown (ms)", 0, 200, Settings.ParryCooldown * 1000, function(v) Settings.ParryCooldown = v / 1000 end)
    yPos = yPos + 50
    AddToggle(yPos, "Debug Mode", Settings.DebugMode, function(v) Settings.DebugMode = v end)

    Content.CanvasSize = UDim2.new(0, 0, 0, yPos + 30)

    -- Toggle Main Window
    ToggleBtn.MouseButton1Click:Connect(function()
        Main.Visible = not Main.Visible
    end)
    Close.MouseButton1Click:Connect(function()
        Main.Visible = false
    end)

    return {Gui = ScreenGui, Toggle = ToggleBtn}
end

local GUI = Settings.ShowGUI and CreateGUI() or nil
if GUI and Settings.DebugMode then print("[GUI] Created successfully") end

-- ===================== BALL DETECTION (LIGHTWEIGHT) =====================
local function IsBall(obj)
    if not obj:IsA("BasePart") then return false end
    -- Customize these checks for your specific game
    if obj:GetAttribute("realBall") then return true end
    if obj:FindFirstChild("Owner") then return true end
    if obj.Name:lower():find("ball") then return true end
    if obj:FindFirstChild("BallScript") then return true end
    return false
end

-- Only run detection when in arena (ball exists)
local function IsInArena()
    for _, v in ipairs(workspace:GetDescendants()) do
        if v:IsA("BasePart") and IsBall(v) then
            return true
        end
    end
    return false
end

-- ===================== MAIN LOOP (THROTTLED) =====================
local lastParry = 0
local lastCheck = 0

RunService.Heartbeat:Connect(function()
    local now = tick()
    if now - lastCheck < 0.1 then return end -- Check 10 times per second max
    lastCheck = now

    if not Settings.AutoParryEnabled then return end
    if not IsInArena() then return end -- Don't run in lobby

    if now - lastParry < Settings.ParryCooldown then return end

    local char = LocalPlayer.Character
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end

    local nearest, nearestDist = nil, math.huge
    for _, obj in ipairs(workspace:GetDescendants()) do
        if IsBall(obj) then
            local dist = (obj.Position - hrp.Position).Magnitude
            if dist < nearestDist then
                nearestDist = dist
                nearest = obj
            end
        end
    end

    if nearest and nearestDist < Settings.ParryDistance then
        -- Simple prediction: is ball moving toward us?
        local vel = nearest.AssemblyLinearVelocity
        if vel.Magnitude > 5 then
            local toPlayer = (hrp.Position - nearest.Position).Unit
            local dot = toPlayer:Dot(vel.Unit)
            if dot > 0.5 then -- Ball is coming at least somewhat toward player
                if Settings.DebugMode then print("[Parry] Ball inbound! Distance: " .. math.floor(nearestDist)) end
                PressKey(Settings.ParryKey)
                lastParry = now
            end
        else
            -- Ball is slow/stationary but close? Parry anyway.
            PressKey(Settings.ParryKey)
            lastParry = now
        end
    end
end)

-- ===================== OPTIONAL CLASH SPAM (SIMPLE) =====================
-- (You can enable this if you want, but it's not in GUI to keep things clean)
local ClashEnabled = false -- Set to true if you want auto-clash spam
if ClashEnabled then
    spawn(function()
        while task.wait(0.2) do
            if not Settings.AutoParryEnabled then continue end
            local char = LocalPlayer.Character
            if not char then continue end
            for _, ball in ipairs(workspace:GetDescendants()) do
                if IsBall(ball) and (ball.Position - char:GetPivot().Position).Magnitude < 20 then
                    -- Check if another player is close to the ball (clash)
                    local otherNear = false
                    for _, p in ipairs(Players:GetPlayers()) do
                        if p ~= LocalPlayer and p.Character then
                            if (p.Character:GetPivot().Position - ball.Position).Magnitude < 20 then
                                otherNear = true
                                break
                            end
                        end
                    end
                    if otherNear then
                        for _ = 1, 10 do
                            PressKey(Enum.KeyCode.Q) -- Change to your clash key
                            task.wait(0.05)
                        end
                    end
                end
            end
        end
    end)
end

print("✅ FIXED GOD PARRY LOADED! No more spinning, works only in arena.")
print("Green circle on left → Click to open settings.")