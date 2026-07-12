-- ============================================
-- 秋雨脚本 - VR风格3D面板 + 绕圈 手机版
-- 面板不倾斜 正面朝向 第一版UI风格
-- ============================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local LocalPlayer = Players.LocalPlayer
local char, root, hum

local function SetupChar()
    char = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
    root = char:WaitForChild("HumanoidRootPart")
    hum = char:WaitForChild("Humanoid")
end
SetupChar()
LocalPlayer.CharacterAdded:Connect(SetupChar)

-- ==================== 状态 ====================
local Circling = false
local CircleTarget = nil
local CircleAngle = 0
local CircleSpeed = 2
local CircleConnection = nil
local SelectedTarget = nil

-- ==================== 绕圈功能 ====================
local function StartCircling(target)
    if Circling then StopCircling() end
    if not target or not target.Character or not target.Character:FindFirstChild("HumanoidRootPart") or not root then return end
    
    Circling = true
    CircleTarget = target
    CircleAngle = math.random() * math.pi * 2
    
    local radius = 8
    local heightOffset = 3
    local smoothness = 0.5
    
    CircleConnection = RunService.Heartbeat:Connect(function()
        if not Circling or not CircleTarget then StopCircling(); return end
        local tc = CircleTarget.Character
        if not tc then StopCircling(); return end
        local tr = tc:FindFirstChild("HumanoidRootPart")
        if not tr or not root or not root.Parent then StopCircling(); return end
        
        CircleAngle = CircleAngle + (CircleSpeed * 0.05)
        
        local targetPos = tr.Position
        local targetX = targetPos.X + radius * math.cos(CircleAngle)
        local targetZ = targetPos.Z + radius * math.sin(CircleAngle)
        local targetY = targetPos.Y + heightOffset
        
        root.CFrame = CFrame.new(root.Position:Lerp(Vector3.new(targetX, targetY, targetZ), smoothness))
    end)
end

local function StopCircling()
    Circling = false
    CircleTarget = nil
    if CircleConnection then
        CircleConnection:Disconnect()
        CircleConnection = nil
    end
end

-- ==================== 3D VR风格面板(正面朝向 不倾斜) ====================
local function AddBtn(parent, text, callback, isTarget)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -10, 0, 36)
    btn.Position = UDim2.new(0, 5, 0, 0)
    btn.BackgroundColor3 = isTarget and Color3.fromRGB(40, 160, 60) or Color3.fromRGB(30, 40, 60)
    btn.BackgroundTransparency = 0.4
    btn.Text = text
    btn.TextColor3 = Color3.fromRGB(200, 220, 255)
    btn.TextSize = 13
    btn.Font = Enum.Font.GothamMedium
    btn.BorderSizePixel = 0
    btn.Parent = parent
    Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 8)
    local st = Instance.new("UIStroke")
    st.Color = Color3.fromRGB(60, 120, 255)
    st.Thickness = 1
    st.Transparency = 0.5
    st.Parent = btn
    
    btn.MouseButton1Click:Connect(function()
        callback()
        btn.BackgroundColor3 = Color3.fromRGB(30, 200, 80)
        task.wait(0.2)
        btn.BackgroundColor3 = isTarget and Color3.fromRGB(40, 160, 60) or Color3.fromRGB(30, 40, 60)
    end)
    return btn
end

local function AddToggle(parent, text, default, callback)
    local container = Instance.new("Frame")
    container.Size = UDim2.new(1, -10, 0, 36)
    container.Position = UDim2.new(0, 5, 0, 0)
    container.BackgroundColor3 = Color3.fromRGB(30, 40, 60)
    container.BackgroundTransparency = 0.4
    container.BorderSizePixel = 0
    container.Parent = parent
    Instance.new("UICorner", container).CornerRadius = UDim.new(0, 8)
    local st = Instance.new("UIStroke")
    st.Color = Color3.fromRGB(60, 120, 255)
    st.Thickness = 1
    st.Transparency = 0.5
    st.Parent = container

    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, -55, 1, 0)
    label.Position = UDim2.new(0, 8, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = Color3.fromRGB(200, 220, 255)
    label.TextSize = 13
    label.Font = Enum.Font.GothamMedium
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = container

    local tb = Instance.new("Frame")
    tb.Size = UDim2.new(0, 44, 0, 24)
    tb.Position = UDim2.new(1, -52, 0.5, 0)
    tb.AnchorPoint = Vector2.new(0, 0.5)
    tb.BackgroundColor3 = default and Color3.fromRGB(50, 200, 80) or Color3.fromRGB(100, 100, 120)
    tb.BorderSizePixel = 0
    tb.Parent = container
    Instance.new("UICorner", tb).CornerRadius = UDim.new(1, 0)

    local circle = Instance.new("Frame")
    circle.Size = UDim2.new(0, 18, 0, 18)
    circle.Position = default and UDim2.new(1, -20, 0.5, 0) or UDim2.new(0, 3, 0.5, 0)
    circle.AnchorPoint = Vector2.new(0, 0.5)
    circle.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    circle.BorderSizePixel = 0
    circle.Parent = tb
    Instance.new("UICorner", circle).CornerRadius = UDim.new(1, 0)

    local state = default
    local click = Instance.new("TextButton")
    click.Size = UDim2.new(1, 0, 1, 0)
    click.BackgroundTransparency = 1
    click.Text = ""
    click.Parent = container
    click.MouseButton1Click:Connect(function()
        state = not state
        TweenService:Create(tb, TweenInfo.new(0.2), {BackgroundColor3 = state and Color3.fromRGB(50, 200, 80) or Color3.fromRGB(100, 100, 120)}):Play()
        TweenService:Create(circle, TweenInfo.new(0.2), {Position = state and UDim2.new(1, -20, 0.5, 0) or UDim2.new(0, 3, 0.5, 0)}):Play()
        callback(state)
    end)
end

local function CreatePanel(side)
    local p = Instance.new("Part")
    p.Anchored = true
    p.CanCollide = false
    p.CastShadow = false
    p.Size = Vector3.new(5, 6.5, 0.06)
    p.Transparency = 1
    p.Parent = workspace

    -- 正面
    local guiFront = Instance.new("SurfaceGui")
    guiFront.Face = Enum.NormalId.Front
    guiFront.AlwaysOnTop = true
    guiFront.LightInfluence = 0
    guiFront.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
    guiFront.PixelsPerStud = 100
    guiFront.CanvasSize = Vector2.new(500, 650)
    guiFront.Parent = p

    local frameFront = Instance.new("Frame")
    frameFront.Size = UDim2.fromScale(1, 1)
    frameFront.BackgroundColor3 = Color3.fromRGB(15, 15, 25)
    frameFront.BackgroundTransparency = 0.25
    frameFront.BorderSizePixel = 0
    frameFront.Parent = guiFront
    Instance.new("UICorner", frameFront).CornerRadius = UDim.new(0, 12)
    local ms1 = Instance.new("UIStroke")
    ms1.Color = Color3.fromRGB(50, 100, 255)
    ms1.Thickness = 1.5
    ms1.Transparency = 0.3
    ms1.Parent = frameFront

    -- 背面
    local guiBack = Instance.new("SurfaceGui")
    guiBack.Face = Enum.NormalId.Back
    guiBack.AlwaysOnTop = true
    guiBack.LightInfluence = 0
    guiBack.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
    guiBack.PixelsPerStud = 100
    guiBack.CanvasSize = Vector2.new(500, 650)
    guiBack.Parent = p

    local frameBack = Instance.new("Frame")
    frameBack.Size = UDim2.fromScale(1, 1)
    frameBack.BackgroundColor3 = Color3.fromRGB(15, 15, 25)
    frameBack.BackgroundTransparency = 0.25
    frameBack.BorderSizePixel = 0
    frameBack.Parent = guiBack
    Instance.new("UICorner", frameBack).CornerRadius = UDim.new(0, 12)
    local ms2 = Instance.new("UIStroke")
    ms2.Color = Color3.fromRGB(50, 100, 255)
    ms2.Thickness = 1.5
    ms2.Transparency = 0.3
    ms2.Parent = frameBack

    -- 填充内容到两面
    for _, frame in ipairs({frameFront, frameBack}) do
        -- 标题栏
        local topBar = Instance.new("Frame")
        topBar.Size = UDim2.new(1, 0, 0, 32)
        topBar.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        topBar.BackgroundTransparency = 0.9
        topBar.BorderSizePixel = 0
        topBar.Parent = frame

        local title = Instance.new("TextLabel")
        title.Size = UDim2.new(1, -16, 1, 0)
        title.Position = UDim2.new(0, 8, 0, 0)
        title.BackgroundTransparency = 1
        title.Text = (side == "left") and " 玩家列表" or " 绕圈控制"
        title.TextColor3 = Color3.fromRGB(80, 150, 255)
        title.TextSize = 14
        title.Font = Enum.Font.GothamBold
        title.TextXAlignment = Enum.TextXAlignment.Left
        title.Parent = topBar

        -- 分隔线
        local divider = Instance.new("Frame")
        divider.Size = UDim2.new(1, -16, 0, 1)
        divider.Position = UDim2.new(0, 8, 0, 32)
        divider.BackgroundColor3 = Color3.fromRGB(60, 120, 255)
        divider.BackgroundTransparency = 0.5
        divider.BorderSizePixel = 0
        divider.Parent = frame

        -- 内容区
        local content = Instance.new("ScrollingFrame")
        content.Size = UDim2.new(1, -12, 1, -40)
        content.Position = UDim2.new(0, 6, 0, 36)
        content.BackgroundTransparency = 1
        content.BorderSizePixel = 0
        content.ScrollBarThickness = 3
        content.ScrollBarImageColor3 = Color3.fromRGB(50, 100, 255)
        content.ScrollBarImageTransparency = 0.4
        content.CanvasSize = UDim2.new(0, 0, 0, 600)
        content.ScrollingDirection = Enum.ScrollingDirection.Y
        content.Parent = frame

        local list = Instance.new("UIListLayout")
        list.SortOrder = Enum.SortOrder.LayoutOrder
        list.Padding = UDim.new(0, 5)
        list.Parent = content
        list:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
            content.CanvasSize = UDim2.new(0, 0, 0, list.AbsoluteContentSize.Y + 10)
        end)

        -- 填充内容
        if side == "left" then
            local function refresh()
                for _, c in ipairs(content:GetChildren()) do
                    if c:IsA("TextButton") or c:IsA("Frame") then c:Destroy() end
                end
                for _, pl in ipairs(Players:GetPlayers()) do
                    if pl ~= LocalPlayer then
                        local isTarget = (SelectedTarget == pl)
                        local btnText = (isTarget and " " or " ") .. pl.Name
                        AddBtn(content, btnText, function()
                            SelectedTarget = pl
                            refresh()
                        end, isTarget)
                    end
                end
            end
            refresh()
            Players.PlayerAdded:Connect(refresh)
            Players.PlayerRemoving:Connect(refresh)
        elseif side == "right" then
            -- 状态标签
            local statusLabel = Instance.new("TextLabel")
            statusLabel.Size = UDim2.new(1, 0, 0, 18)
            statusLabel.BackgroundTransparency = 1
            statusLabel.Text = " 状态: 空闲"
            statusLabel.TextColor3 = Color3.fromRGB(150, 180, 220)
            statusLabel.TextSize = 12
            statusLabel.Font = Enum.Font.GothamMedium
            statusLabel.TextXAlignment = Enum.TextXAlignment.Left
            statusLabel.Parent = content
            statusLabel.Name = "StatusLabel"

            -- 目标标签
            local targetLabel = Instance.new("TextLabel")
            targetLabel.Size = UDim2.new(1, 0, 0, 18)
            targetLabel.BackgroundTransparency = 1
            targetLabel.Text = " 目标: " .. (SelectedTarget and SelectedTarget.Name or "未选择")
            targetLabel.TextColor3 = Color3.fromRGB(150, 180, 220)
            targetLabel.TextSize = 12
            targetLabel.Font = Enum.Font.GothamMedium
            targetLabel.TextXAlignment = Enum.TextXAlignment.Left
            targetLabel.Parent = content
            targetLabel.Name = "TargetLabel"

            -- 绕圈开关
            AddToggle(content, " 绕圈开关", false, function(v)
                if v then
                    if SelectedTarget then
                        StartCircling(SelectedTarget)
                    end
                else
                    StopCircling()
                end
            end)

            -- 速度
            local speedLabel = Instance.new("TextLabel")
            speedLabel.Size = UDim2.new(1, 0, 0, 18)
            speedLabel.BackgroundTransparency = 1
            speedLabel.Text = " 速度: " .. CircleSpeed .. "x"
            speedLabel.TextColor3 = Color3.fromRGB(150, 180, 220)
            speedLabel.TextSize = 12
            speedLabel.Font = Enum.Font.GothamMedium
            speedLabel.TextXAlignment = Enum.TextXAlignment.Left
            speedLabel.Parent = content
            speedLabel.Name = "SpeedLabel"

            -- 速度调节按钮
            AddBtn(content, " 加速", function()
                CircleSpeed = math.min(CircleSpeed + 1, 10)
                for _, c in ipairs(content:GetChildren()) do
                    if c.Name == "SpeedLabel" then
                        c.Text = " 速度: " .. CircleSpeed .. "x"
                    end
                end
            end)

            AddBtn(content, " 减速", function()
                CircleSpeed = math.max(CircleSpeed - 1, 1)
                for _, c in ipairs(content:GetChildren()) do
                    if c.Name == "SpeedLabel" then
                        c.Text = " 速度: " .. CircleSpeed .. "x"
                    end
                end
            end)

            -- 刷新按钮
            AddBtn(content, "刷新列表", function() end)

            -- 定时更新状态
            task.spawn(function()
                while true do
                    task.wait(0.3)
                    pcall(function()
                        for _, c in ipairs(content:GetChildren()) do
                            if c.Name == "StatusLabel" then
                                c.Text = " 状态: " .. (Circling and "绕圈中 " or "空闲")
                            end
                            if c.Name == "TargetLabel" then
                                c.Text = " 目标: " .. (SelectedTarget and SelectedTarget.Name or "未选择")
                            end
                        end
                    end)
                end
            end)
        end
    end

    return p
end

local leftPanel = CreatePanel("left")
local rightPanel = CreatePanel("right")

-- ==================== VR风格位置(正面朝向 不倾斜) ====================
local function UpdatePanelPositions()
    if not root or not root.Parent then return end
    
    -- 固定世界方向 - 面板始终正面朝向
    local fw = Vector3.new(0, 0, -1)
    local rv = Vector3.new(1, 0, 0)
    
    local leftPos = root.Position + fw * 6 - rv * 3.5 + Vector3.new(0, 0, 0)
    local rightPos = root.Position + fw * 6 + rv * 3.5 + Vector3.new(0, 0, 0)
    
    -- 面板始终面向固定方向(正面朝向玩家视角)
    leftPanel.CFrame = CFrame.new(leftPos) * CFrame.Angles(0, math.rad(20), 0)
    rightPanel.CFrame = CFrame.new(rightPos) * CFrame.Angles(0, math.rad(-20), 0)
end

-- ==================== 滑动条 ====================
local rotateAngle = 0
local sliderPart = Instance.new("Part")
sliderPart.Anchored = true; sliderPart.CanCollide = false; sliderPart.CastShadow = false
sliderPart.Transparency = 1; sliderPart.Size = Vector3.new(3.5, 0.35, 0.08)
sliderPart.Parent = workspace

local sliderGui = Instance.new("SurfaceGui")
sliderGui.Face = Enum.NormalId.Front; sliderGui.AlwaysOnTop = true; sliderGui.LightInfluence = 0
sliderGui.CanvasSize = Vector2.new(400, 60); sliderGui.Parent = sliderPart

local bar = Instance.new("Frame")
bar.Size = UDim2.fromScale(1, 1)
bar.BackgroundColor3 = Color3.fromRGB(20, 20, 30)
bar.BackgroundTransparency = 0.15
bar.BorderSizePixel = 0
bar.Parent = sliderGui
Instance.new("UICorner", bar).CornerRadius = UDim.new(0, 30)

local barStroke = Instance.new("UIStroke")
barStroke.Color = Color3.fromRGB(60, 120, 255); barStroke.Thickness = 1.5; barStroke.Transparency = 0.4; barStroke.Parent = bar

local angleLabel = Instance.new("TextLabel")
angleLabel.Size = UDim2.new(1, 0, 1, 0); angleLabel.BackgroundTransparency = 1
angleLabel.Text = "↔ 拖动旋转 | 0°"; angleLabel.TextColor3 = Color3.fromRGB(180, 200, 255)
angleLabel.TextSize = 12; angleLabel.Font = Enum.Font.GothamBold; angleLabel.Parent = bar

local knob = Instance.new("TextButton")
knob.Size = UDim2.new(0, 70, 1, 0); knob.Position = UDim2.new(0.5, -35, 0, 0)
knob.BackgroundColor3 = Color3.fromRGB(0, 140, 255); knob.Text = "↔"; knob.TextScaled = true
knob.TextColor3 = Color3.new(1, 1, 1); knob.Active = true; knob.Parent = bar
Instance.new("UICorner", knob).CornerRadius = UDim.new(0, 30)

local dragging = false; local smx, sa = 0, 0
knob.MouseButton1Down:Connect(function()
    dragging = true; smx = UserInputService:GetMouseLocation().X; sa = rotateAngle
end)
UserInputService.InputChanged:Connect(function(i)
    if dragging and i.UserInputType == Enum.UserInputType.MouseMovement then
        local dx = UserInputService:GetMouseLocation().X - smx
        rotateAngle = math.clamp(sa + (dx / 400) * 360, -180, 180)
        local pos = (rotateAngle + 180) / 360
        knob.Position = UDim2.new(pos, -35, 0, 0)
        angleLabel.Text = "↔ 拖动旋转 | " .. math.floor(rotateAngle) .. "°"
    end
end)
UserInputService.InputEnded:Connect(function(i)
    if i.UserInputType == Enum.UserInputType.MouseButton1 then dragging = false end
end)

-- ==================== 每帧更新 ====================
RunService.RenderStepped:Connect(function()
    if not root or not root.Parent then return end
    
    UpdatePanelPositions()
    
    -- 滑条位置
    sliderPart.CFrame = CFrame.new(root.Position + Vector3.new(0, 0, -6) + Vector3.new(0, 2.5, 0)) * CFrame.Angles(0, math.rad(180), 0)
end)

-- 角色重生
LocalPlayer.CharacterAdded:Connect(function(newChar)
    char = newChar
    root = char:WaitForChild("HumanoidRootPart")
    hum = char:WaitForChild("Humanoid")
end)

print("✅ VR风格3D面板 + 绕圈 加载完成!")
