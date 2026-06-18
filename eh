local Players = game:GetService("Players")
local RS = game:GetService("ReplicatedStorage")
local UIS = game:GetService("UserInputService")
local lp = Players.LocalPlayer

-- ==== EDIT YOUR TARGETS HERE ====
local TARGETS = {Superior=true, Cloner=true, Monarch=true}
-- ================================

local rerollRemote = RS:WaitForChild("Remotes"):WaitForChild("TraitReroll")

-- GUI in PlayerGui (mobile-safe)
local gui = Instance.new("ScreenGui")
gui.Name = "TraitKeeperMobile"
gui.ResetOnSpawn = false
gui.Parent = lp:WaitForChild("PlayerGui")

local frame = Instance.new("Frame", gui)
frame.Size = UDim2.new(0, 300, 0, 240)
frame.Position = UDim2.new(0.5, -150, 1, -270)
frame.BackgroundColor3 = Color3.fromRGB(20,20,20)
frame.BackgroundTransparency = 0.1
frame.Active = true
frame.Draggable = true
Instance.new("UICorner", frame).CornerRadius = UDim.new(0,16)

local title = Instance.new("TextLabel", frame)
title.Size = UDim2.new(1,0,0,40)
title.BackgroundTransparency = 1
title.Text = "Trait Keeper [MOBILE]"
title.Font = Enum.Font.GothamBold
title.TextSize = 18
title.TextColor3 = Color3.new(1,1,1)

local traitLabel = Instance.new("TextLabel", frame)
traitLabel.Position = UDim2.new(0,15,0,45)
traitLabel.Size = UDim2.new(1,-30,0,25)
traitLabel.BackgroundTransparency = 1
traitLabel.Text = "Current: -"
traitLabel.Font = Enum.Font.Gotham
title.TextSize = 18
traitLabel.TextSize = 16
traitLabel.TextColor3 = Color3.fromRGB(0,255,127)
traitLabel.TextXAlignment = Enum.TextXAlignment.Left

local shardLabel = Instance.new("TextLabel", frame)
shardLabel.Position = UDim2.new(0,15,0,70)
shardLabel.Size = UDim2.new(1,-30,0,25)
shardLabel.BackgroundTransparency = 1
shardLabel.Text = "Shards: -"
shardLabel.Font = Enum.Font.Gotham
shardLabel.TextSize = 16
shardLabel.TextColor3 = Color3.new(1,1,1)
shardLabel.TextXAlignment = Enum.TextXAlignment.Left

local status = Instance.new("TextLabel", frame)
status.Position = UDim2.new(0,15,0,95)
status.Size = UDim2.new(1,-30,0,25)
status.BackgroundTransparency = 1
status.Text = "Idle"
status.Font = Enum.Font.Gotham
status.TextSize = 14
status.TextColor3 = Color3.fromRGB(200,200,200)
status.TextXAlignment = Enum.TextXAlignment.Left

-- BIG touch button
local toggle = Instance.new("TextButton", frame)
toggle.Position = UDim2.new(0,15,0,130)
toggle.Size = UDim2.new(1,-30,0,70)
toggle.Text = "TAP TO START"
toggle.Font = Enum.Font.GothamBlack
toggle.TextSize = 22
toggle.TextColor3 = Color3.new(1,1,1)
toggle.BackgroundColor3 = Color3.fromRGB(0,170,255)
Instance.new("UICorner", toggle).CornerRadius = UDim.new(0,14)

local mini = Instance.new("TextButton", frame)
mini.Size = UDim2.new(0,30,0,30)
mini.Position = UDim2.new(1,-35,0,5)
mini.Text = "-"
mini.Font = Enum.Font.GothamBold
mini.TextSize = 20
mini.BackgroundColor3 = Color3.fromRGB(50,50,50)
mini.TextColor3 = Color3.new(1,1,1)
Instance.new("UICorner", mini).CornerRadius = UDim.new(1,0)

-- helpers
local function getTrait()
    local d = lp:FindFirstChild("Data")
    return d and d.CurrentTrait and d.CurrentTrait.Value or "?"
end
local function getShards()
    local d = lp:FindFirstChild("Data")
    return d and d.TraitShards and d.TraitShards.Value or 0
end

local rolling = false
local function update()
    traitLabel.Text = "Current: "..getTrait()
    shardLabel.Text = "Shards: "..getShards()
end

game:GetService("RunService").Heartbeat:Connect(update)

local function autoRoll()
    rolling = true
    toggle.Text = "STOP"
    toggle.BackgroundColor3 = Color3.fromRGB(255,70,70)
    status.Text = "Rolling..."
    while rolling do
        if getShards() <= 0 then status.Text="Out of shards" break end
        rerollRemote:FireServer()
        task.wait(1.3) -- mobile needs slightly longer
        if TARGETS[getTrait()] then
            status.Text = "HIT "..getTrait()
            rolling = false
            break
        end
    end
    toggle.Text = "TAP TO START"
    toggle.BackgroundColor3 = Color3.fromRGB(0,170,255)
end

toggle.MouseButton1Click:Connect(function()
    rolling = not rolling
    if rolling then task.spawn(autoRoll) else status.Text="Stopped" end
end)

mini.MouseButton1Click:Connect(function()
    frame.Visible = not frame.Visible
end)

-- drag for touch
local dragging, startPos, dragStart
frame.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
   
