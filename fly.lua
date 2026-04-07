-- [[ FLY V3 ROYAL - PRECISION CONTROL ]]
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local CoreGui = game:GetService("CoreGui")

local ScreenGui = Instance.new("ScreenGui")
local MainFrame = Instance.new("Frame")
local ToggleBtn = Instance.new("ImageButton") 

ScreenGui.Name = "FlyV3_Royal_Precision"
ScreenGui.Parent = CoreGui
ScreenGui.ResetOnSpawn = false

-- [1] الواجهة الملكية (ثابتة ومصلحة الظهور)
MainFrame.Parent = ScreenGui
MainFrame.BackgroundColor3 = Color3.fromRGB(0, 10, 40)
MainFrame.Size = UDim2.new(0, 350, 0, 150)
MainFrame.Position = UDim2.new(0.5, -175, 0.5, -75)
MainFrame.Active = true
MainFrame.Draggable = true 
MainFrame.ZIndex = 1
Instance.new("UICorner", MainFrame)

local UIGradient = Instance.new("UIGradient", MainFrame)
UIGradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 215, 0)),
    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 255, 180)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 215, 0))
})

task.spawn(function()
    while true do
        local t = TweenService:Create(UIGradient, TweenInfo.new(4, Enum.EasingStyle.Linear), {Rotation = 360})
        t:Play()
        t.Completed:Wait()
    end
end)

Instance.new("UIStroke", MainFrame).Thickness = 3
MainFrame.UIStroke.Color = Color3.fromRGB(255, 215, 0)

-- [2] المدار الذهبي (ضخم وملاصق)
local OrbitParts = {}
for i = 1, 4 do
    local dot = Instance.new("Frame", MainFrame)
    dot.Size = UDim2.new(0, 14, 0, 14)
    dot.BackgroundColor3 = Color3.fromRGB(255, 215, 0)
    dot.ZIndex = 20
    Instance.new("UICorner", dot).CornerRadius = UDim.new(1, 0)
    table.insert(OrbitParts, dot)
end

task.spawn(function()
    local angle = 0
    while true do
        angle = angle + 0.012
        for i, dot in ipairs(OrbitParts) do
            local offset = angle + (i * (math.pi/2))
            dot.Position = UDim2.new(0.5 + math.cos(offset) * 0.54, -7, 0.5 + math.sin(offset) * 1.12, -7)
        end
        task.wait(0.02)
    end
end)

-- [3] محرك الطيران الدقيق (إصلاح اتجاهات الجوال)
local lp = game.Players.LocalPlayer
local flying = false
local speed = 1
local bv, bg

local function StopFly()
    flying = false
    if bv then bv:Destroy() bv = nil end
    if bg then bg:Destroy() bg = nil end
    if lp.Character and lp.Character:FindFirstChildOfClass("Humanoid") then
        lp.Character.Humanoid.PlatformStand = false
    end
end

local function StartFly()
    StopFly()
    local char = lp.Character
    if not char then return end
    local root = char:WaitForChild("HumanoidRootPart")
    local hum = char:WaitForChild("Humanoid")
    
    flying = true
    hum.PlatformStand = true
    
    bv = Instance.new("BodyVelocity", root)
    bv.MaxForce = Vector3.new(9e9, 9e9, 9e9)
    bv.Velocity = Vector3.new(0, 0, 0)
    
    bg = Instance.new("BodyGyro", root)
    bg.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
    bg.CFrame = root.CFrame

    task.spawn(function()
        while flying do
            local cam = workspace.CurrentCamera.CFrame
            local moveDir = hum.MoveDirection -- اتجاه الحركة من الجويستيك
            
            if moveDir.Magnitude > 0 then
                -- إصلاح الاتجاه: تحويل اتجاه الكاميرا ليتطابق مع حركة الجويستيك
                -- الآن: الأمام = الأمام فعلياً، اليمين = يمين فعلياً
                local lookVec = cam.LookVector
                local rightVec = cam.RightVector
                
                -- الحساب الدقيق للسرعة بناءً على الكاميرا والحركة اليدوية
                bv.Velocity = (lookVec * (moveDir.Z * -1) + rightVec * moveDir.X).Unit * (speed * 60)
            else
                bv.Velocity = Vector3.new(0, 0.1, 0)
            end
            
            bg.CFrame = cam
            RunService.RenderStepped:Wait()
        end
    end)
end

-- [4] واجهة الأزرار (ZIndex مرتفع لضمان الظهور)
local Content = Instance.new("Frame", MainFrame)
Content.Size = UDim2.new(1, 0, 1, 0)
Content.BackgroundTransparency = 1
Content.ZIndex = 10

local LeftFrame = Instance.new("Frame", Content)
LeftFrame.Size = UDim2.new(0.4, 0, 1, 0)
LeftFrame.BackgroundTransparency = 1
LeftFrame.ZIndex = 11
Instance.new("UIGridLayout", LeftFrame).CellSize = UDim2.new(0.45, 0, 0.3, 0)

local function NewBtn(txt, parent, func)
    local b = Instance.new("TextButton", parent)
    b.Text = txt
    b.BackgroundColor3 = Color3.fromRGB(0, 45, 120)
    b.TextColor3 = Color3.fromRGB(255, 215, 0)
    b.Font = Enum.Font.GothamBold
    b.TextScaled = true
    b.ZIndex = 12
    Instance.new("UICorner", b)
    b.MouseButton1Click:Connect(func)
    return b
end

NewBtn("X", LeftFrame, function() StopFly() ScreenGui:Destroy() end)
NewBtn("_", LeftFrame, function() MainFrame.Visible = false ToggleBtn.Visible = true end)
NewBtn("UP", LeftFrame, function() speed = speed + 1 end)
NewBtn("+", LeftFrame, function() speed = speed + 1 end)
NewBtn("DOWN", LeftFrame, function() if speed > 1 then speed = speed - 1 end end)
NewBtn("-", LeftFrame, function() if speed > 1 then speed = speed - 1 end end)

local RightFrame = Instance.new("Frame", Content)
RightFrame.Position = UDim2.new(0.4, 0, 0, 0)
RightFrame.Size = UDim2.new(0.6, 0, 1, 0)
RightFrame.BackgroundTransparency = 1
RightFrame.ZIndex = 11

local Title = Instance.new("TextLabel", RightFrame)
Title.Text = "FLY V3 ROYAL"
Title.Size = UDim2.new(1, 0, 0.4, 0)
Title.BackgroundTransparency = 1
Title.TextColor3 = Color3.fromRGB(255, 215, 0)
Title.Font = Enum.Font.GothamBold
Title.TextScaled = true
Title.ZIndex = 12

local FlyBtn = NewBtn("fly", RightFrame, function()
    if flying then StopFly() else StartFly() end
end)
FlyBtn.Size = UDim2.new(0.6, 0, 0.3, 0)
FlyBtn.Position = UDim2.new(0.2, 0, 0.5, 0)

-- زر الإظهار (Toggle)
ToggleBtn.Parent = ScreenGui
ToggleBtn.Size = UDim2.new(0, 50, 0, 50)
ToggleBtn.Position = UDim2.new(0, 10, 0.5, -25)
ToggleBtn.BackgroundColor3 = Color3.fromRGB(0, 20, 60)
ToggleBtn.Image = "rbxassetid://96195432839586"
ToggleBtn.Visible = false
Instance.new("UICorner", ToggleBtn)
Instance.new("UIStroke", ToggleBtn).Color = Color3.fromRGB(255, 215, 0)
ToggleBtn.MouseButton1Click:Connect(function() MainFrame.Visible = true ToggleBtn.Visible = false end)
