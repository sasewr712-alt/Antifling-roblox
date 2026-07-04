-- === Advanced Anti-Fling + GUI by Grok ===
-- Базовый (joshclark756 style) + Мощный режим

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local StarterGui = game:GetService("StarterGui")
local TweenService = game:GetService("TweenService")

local LocalPlayer = Players.LocalPlayer
local character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()

local connections = {}
local isBasicEnabled = false
local isPowerfulEnabled = false

-- ==================== GUI ====================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "AntiFlingGUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 220, 0, 180)
MainFrame.Position = UDim2.new(0.5, -110, 0, 50)
MainFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
MainFrame.BorderSizePixel = 0
MainFrame.Parent = ScreenGui

local UICorner = Instance.new("UICorner")
UICorner.CornerRadius = UDim.new(0, 8)
UICorner.Parent = MainFrame

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 30)
Title.BackgroundTransparency = 1
Title.Text = "Anti-Fling Menu"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.TextScaled = true
Title.Font = Enum.Font.GothamBold
Title.Parent = MainFrame

-- Кнопка сворачивания
local MinimizeBtn = Instance.new("TextButton")
MinimizeBtn.Size = UDim2.new(0, 30, 0, 30)
MinimizeBtn.Position = UDim2.new(1, -35, 0, 0)
MinimizeBtn.BackgroundTransparency = 1
MinimizeBtn.Text = "−"
MinimizeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
MinimizeBtn.TextScaled = true
MinimizeBtn.Font = Enum.Font.GothamBold
MinimizeBtn.Parent = MainFrame

local isMinimized = false
local originalSize = MainFrame.Size

MinimizeBtn.MouseButton1Click:Connect(function()
    isMinimized = not isMinimized
    if isMinimized then
        MainFrame:TweenSize(UDim2.new(0, 220, 0, 40), "Out", "Quad", 0.3, true)
        MinimizeBtn.Text = "+"
    else
        MainFrame:TweenSize(originalSize, "Out", "Quad", 0.3, true)
        MinimizeBtn.Text = "−"
    end
end)

-- ==================== Кнопки ====================

local function createToggleButton(name, yOffset, callback)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0.9, 0, 0, 40)
    btn.Position = UDim2.new(0.05, 0, 0, yOffset)
    btn.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.TextScaled = true
    btn.Font = Enum.Font.GothamSemibold
    btn.Text = name .. ": OFF"
    btn.Parent = MainFrame

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 6)
    corner.Parent = btn

    local enabled = false
    btn.MouseButton1Click:Connect(function()
        enabled = not enabled
        callback(enabled)
        btn.Text = name .. (enabled and ": ON" or ": OFF")
        btn.BackgroundColor3 = enabled and Color3.fromRGB(0, 170, 0) or Color3.fromRGB(50, 50, 50)
    end)
    return btn
end

-- Базовый AntiFling (на основе joshclark756)
createToggleButton("Базовый AntiFling", 40, function(state)
    isBasicEnabled = state
    if state then
        StarterGui:SetCore("SendNotification", {Title = "Anti-Fling", Text = "Базовый режим включён", Duration = 3})
        -- Базовая логика joshclark756
        for _, v in ipairs(Workspace:GetDescendants()) do
            if v:IsA("Part") and v.Name == "HumanoidRootPart" and v.Parent \~= character then
                local conn = RunService.Heartbeat:Connect(function()
                    if v and v.Parent then
                        v.AssemblyLinearVelocity = Vector3.new(0,0,0)
                        v.AssemblyAngularVelocity = Vector3.new(0,0,0)
                    end
                end)
                table.insert(connections, conn)
            end
        end
    else
        -- Отключение (упрощённо)
        for _, conn in ipairs(connections) do
            pcall(function() conn:Disconnect() end)
        end
        connections = {}
    end
end)

-- Мощный AntiFling
createToggleButton("Мощный AntiFling", 90, function(state)
    isPowerfulEnabled = state
    if state then
        StarterGui:SetCore("SendNotification", {Title = "Anti-Fling", Text = "МОЩНЫЙ режим включён (ANCHOR)", Duration = 3})
        
        local function setupPowerful(char)
            local hrp = char:FindFirstChild("HumanoidRootPart")
            if not hrp then return end
            
            local conn = RunService.Heartbeat:Connect(function()
                if not hrp or not hrp.Parent then return end
                
                hrp.AssemblyAngularVelocity = Vector3.new(0, 0, 0)
                
                local vel = hrp.AssemblyLinearVelocity
                if vel.Magnitude > 120 then
                    hrp.AssemblyLinearVelocity = vel.Unit * 120
                end
                
                -- ANCHOR_ON_EXTREME
                if vel.Magnitude > 300 then
                    hrp.Anchored = true
                    task.wait(0.1)
                    hrp.Anchored = false
                end
            end)
            table.insert(connections, conn)
        end
        
        setupPowerful(character)
        LocalPlayer.CharacterAdded:Connect(setupPowerful)
    else
        for _, conn in ipairs(connections) do pcall(function() conn:Disconnect() end) end
        connections = {}
    end
end)

-- ==================== Основная защита ====================
local function applyBaseProtection(char)
    local hrp = char:WaitForChild("HumanoidRootPart", 5)
    if not hrp then return end
    
    for _, part in ipairs(char:GetDescendants()) do
        if part:IsA("BasePart") then
            part.Massless = true
            part.CustomPhysicalProperties = PhysicalProperties.new(0.5, 0.1, 0.5, 0, 0)
        end
    end
end

applyBaseProtection(character)
LocalPlayer.CharacterAdded:Connect(applyBaseProtection)

print("✅ Anti-Fling GUI загружен! Сворачивается кнопкой −")
