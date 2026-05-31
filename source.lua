local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")

local function GetGuiParent()
    local success, hui = pcall(function() return gethui() end)
    if success and hui then return hui end
    
    local success2, core = pcall(function() return game:GetService("CoreGui") end)
    if success2 and core then return core end
    
    local localPlayer = Players.LocalPlayer
    if not localPlayer then
        Players:GetPropertyChangedSignal("LocalPlayer"):Wait()
        localPlayer = Players.LocalPlayer
    end
    return localPlayer:WaitForChild("PlayerGui")
end

local Theme = {
    Background = Color3.fromRGB(10, 10, 10),
    Header = Color3.fromRGB(15, 15, 15),
    TabActive = Color3.fromRGB(25, 25, 25),
    ElementBG = Color3.fromRGB(30, 30, 30),
    Text = Color3.fromRGB(255, 255, 255),
    TextMuted = Color3.fromRGB(160, 160, 160)
}

local TweenInfoFast = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local TweenInfoSmooth = TweenInfo.new(0.25, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)

local Library = {}

local function MakeDraggable(dragFrame, objectToMove)
    local dragging, dragInput, dragStart, startPos

    dragFrame.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = objectToMove.Position

            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)

    dragFrame.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if input == dragInput and dragging then
            local delta = input.Position - dragStart
            local targetPos = UDim2.new(
                startPos.X.Scale, 
                startPos.X.Offset + delta.X, 
                startPos.Y.Scale, 
                startPos.Y.Offset + delta.Y
            )
            TweenService:Create(objectToMove, TweenInfoFast, {Position = targetPos}):Play()
        end
    end)
end

function Library:CreateWindow(titleText, toggleKey)
    local Window = {}
    toggleKey = toggleKey or Enum.KeyCode.K
    
    local ScreenGui = Instance.new("ScreenGui")
    ScreenGui.Name = "Xono_V2_" .. math.random(1000, 9999)
    ScreenGui.ResetOnSpawn = false
    
    pcall(function()
        ScreenGui.Parent = GetGuiParent()
    end)
    
    local MainFrame = Instance.new("Frame")
    MainFrame.Size = UDim2.new(0, 550, 0, 550)
    MainFrame.Position = UDim2.new(0.5, -275, 0.5, -275)
    MainFrame.BackgroundColor3 = Theme.Background
    MainFrame.BorderSizePixel = 0
    MainFrame.ClipsDescendants = true
    MainFrame.Parent = ScreenGui
    
    local Header = Instance.new("Frame")
    Header.Size = UDim2.new(1, 0, 0, 45)
    Header.BackgroundColor3 = Theme.Header
    Header.BorderSizePixel = 0
    Header.Parent = MainFrame
    
    MakeDraggable(Header, MainFrame)
    
    local Title = Instance.new("TextLabel")
    Title.Text = titleText
    Title.Size = UDim2.new(1, 0, 1, 0)
    Title.Position = UDim2.new(0, 0, 0, 0)
    Title.TextColor3 = Theme.Text
    Title.TextSize = 15
    Title.Font = Enum.Font.Code
    Title.TextXAlignment = Enum.TextXAlignment.Center
    Title.BackgroundTransparency = 1
    Title.Parent = Header
    
    local TabBar = Instance.new("Frame")
    TabBar.Size = UDim2.new(1, 0, 0, 35)
    TabBar.Position = UDim2.new(0, 0, 0, 45)
    TabBar.BackgroundColor3 = Theme.Header
    TabBar.BorderSizePixel = 0
    TabBar.Parent = MainFrame
    
    local TabLayout = Instance.new("UIListLayout")
    TabLayout.FillDirection = Enum.FillDirection.Horizontal
    TabLayout.SortOrder = Enum.SortOrder.LayoutOrder
    TabLayout.Parent = TabBar

    local Container = Instance.new("Frame")
    Container.Size = UDim2.new(1, 0, 1, -80)
    Container.Position = UDim2.new(0, 0, 0, 80)
    Container.BackgroundTransparency = 1
    Container.Parent = MainFrame

    local Blur = Instance.new("BlurEffect")
    Blur.Size = 15
    Blur.Enabled = true
    Blur.Parent = Lighting

    local AtmosphereFrame = Instance.new("Frame")
    AtmosphereFrame.Size = UDim2.new(1, 0, 1, 0)
    AtmosphereFrame.BackgroundTransparency = 1
    AtmosphereFrame.ClipsDescendants = true
    AtmosphereFrame.Parent = ScreenGui

    local function CreateParticle(isSnow)
        local particle = Instance.new("Frame")
        particle.BackgroundTransparency = 0.5
        particle.BorderSizePixel = 0
        particle.Parent = AtmosphereFrame

        if isSnow then
            particle.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
            local size = math.random(2, 4)
            particle.Size = UDim2.new(0, size, 0, size)
            local corner = Instance.new("UICorner")
            corner.CornerRadius = UDim.new(1, 0)
            corner.Parent = particle
        else
            particle.BackgroundColor3 = Color3.fromRGB(174, 219, 255)
            particle.Size = UDim2.new(0, 1, 0, math.random(12, 24))
        end

        particle.Position = UDim2.new(math.random(), 0, -0.05, 0)

        local speed = isSnow and (math.random(15, 30) / 100) or (math.random(40, 70) / 100)
        local drift = isSnow and (math.random(-10, 10) / 100) or -0.02

        task.spawn(function()
            while particle.Parent and ScreenGui.Enabled do
                local currentPos = particle.Position
                if currentPos.Y.Scale > 1.05 then
                    particle:Destroy()
                    break
                end
                particle.Position = UDim2.new(currentPos.X.Scale + drift, 0, currentPos.Y.Scale + speed, 0)
                RunService.RenderStepped:Wait()
            end
        end)
    end

    local atmosLoop = task.spawn(function()
        while true do
            task.wait(0.03)
            if ScreenGui.Enabled then
                CreateParticle(true)  
                CreateParticle(false) 
                CreateParticle(false) 
            end
        end
    end)

    local isVisible = true
    UserInputService.InputBegan:Connect(function(input, gameProcessed)
        if not gameProcessed and input.KeyCode == toggleKey then
            isVisible = not isVisible
            ScreenGui.Enabled = isVisible
            Blur.Enabled = isVisible
            AtmosphereFrame.Visible = isVisible
        end
    end)

    Window.Container = Container
    Window.TabBar = TabBar
    Window.Tabs = {}
    
    return Window
end

function Library:CreateTab(window, tabName)
    local Tab = {}
    local isFirstTab = (#window.Tabs == 0)
    
    local TabButton = Instance.new("TextButton")
    TabButton.Size = UDim2.new(0, 100, 1, 0)
    TabButton.BackgroundColor3 = isFirstTab and Theme.TabActive or Theme.Header
    TabButton.BackgroundTransparency = isFirstTab and 0 or 1
    TabButton.Text = tabName
    TabButton.TextColor3 = Theme.Text
    TabButton.TextSize = 14
    TabButton.Font = Enum.Font.Code
    TabButton.Parent = window.TabBar
    
    local TabPage = Instance.new("ScrollingFrame")
    TabPage.Size = UDim2.new(1, 0, 1, 0)
    TabPage.Position = isFirstTab and UDim2.new(0, 0, 0, 0) or UDim2.new(0, 0, 0, 15)
    TabPage.BackgroundTransparency = 1
    TabPage.BorderSizePixel = 0
    TabPage.Visible = isFirstTab
    TabPage.CanvasSize = UDim2.new(0, 0, 0, 0)
    TabPage.AutomaticCanvasSize = Enum.AutomaticSize.Y
    TabPage.ScrollBarThickness = 0
    TabPage.Parent = window.Container
    
    local TabLayout = Instance.new("UIListLayout")
    TabLayout.Padding = UDim.new(0, 18)
    TabLayout.SortOrder = Enum.SortOrder.LayoutOrder
    TabLayout.Parent = TabPage
    
    local TabPadding = Instance.new("UIPadding")
    TabPadding.PaddingLeft = UDim.new(0, 20)
    TabPadding.PaddingRight = UDim.new(0, 20)
    TabPadding.PaddingTop = UDim.new(0, 25)
    TabPadding.Parent = TabPage

    Tab.Button = TabButton
    Tab.Page = TabPage
    table.insert(window.Tabs, Tab)

    TabButton.MouseButton1Click:Connect(function()
        for _, t in pairs(window.Tabs) do
            if t == Tab then
                t.Page.Visible = true
                TweenService:Create(t.Button, TweenInfoFast, {BackgroundTransparency = 0, BackgroundColor3 = Theme.TabActive}):Play()
                TweenService:Create(t.Page, TweenInfoSmooth, {Position = UDim2.new(0, 0, 0, 0)}):Play()
            else
                task.spawn(function()
                    local closurePage = t.Page
                    TweenService:Create(t.Button, TweenInfoFast, {BackgroundTransparency = 1}):Play()
                    local tw = TweenService:Create(closurePage, TweenInfoSmooth, {Position = UDim2.new(0, 0, 0, 15)})
                    tw:Play()
                    tw.Completed:Wait()
                    if closurePage.Position ~= UDim2.new(0, 0, 0, 0) then
                        closurePage.Visible = false
                    end
                end)
            end
        end
    end)
    
    function Tab:CreateToggle(title, callback)
        callback = callback or function() end
        local toggled = false
        
        local ToggleFrame = Instance.new("Frame")
        ToggleFrame.Size = UDim2.new(1, 0, 0, 55)
        ToggleFrame.BackgroundTransparency = 1
        ToggleFrame.Parent = TabPage
        
        local Label = Instance.new("TextLabel")
        Label.Text = title
        Label.Size = UDim2.new(1, 0, 0, 20)
        Label.TextColor3 = Theme.Text
        Label.TextSize = 14
        Label.Font = Enum.Font.Code
        Label.TextXAlignment = Enum.TextXAlignment.Left
        Label.BackgroundTransparency = 1
        Label.Parent = ToggleFrame
        
        local ToggleBG = Instance.new("TextButton")
        ToggleBG.Size = UDim2.new(0, 45, 0, 22)
        ToggleBG.Position = UDim2.new(0, 0, 0, 25)
        ToggleBG.BackgroundColor3 = Color3.fromRGB(45, 45, 45)
        ToggleBG.Text = ""
        ToggleBG.AutoButtonColor = false
        ToggleBG.Parent = ToggleFrame
        
        local BGCorner = Instance.new("UICorner")
        BGCorner.CornerRadius = UDim.new(0, 11)
        BGCorner.Parent = ToggleBG
        
        local Ball = Instance.new("Frame")
        Ball.Size = UDim2.new(0, 18, 0, 18)
        Ball.Position = UDim2.new(0, 2, 0, 2)
        Ball.BackgroundColor3 = Theme.TextMuted
        Ball.Parent = ToggleBG
        
        local BallCorner = Instance.new("UICorner")
        BallCorner.CornerRadius = UDim.new(1, 0)
        BallCorner.Parent = Ball
        
        ToggleBG.MouseButton1Click:Connect(function()
            toggled = not toggled
            local targetX = toggled and UDim2.new(0, 25, 0, 2) or UDim2.new(0, 2, 0, 2)
            local targetColor = toggled and Theme.Text or Theme.TextMuted
            
            TweenService:Create(Ball, TweenInfoFast, {Position = targetX, BackgroundColor3 = targetColor}):Play()
            task.spawn(callback, toggled)
        end)
    end
    
    function Tab:CreateButton(title, callback)
        callback = callback or function() end
        
        local ButtonFrame = Instance.new("Frame")
        ButtonFrame.Size = UDim2.new(1, 0, 0, 60)
        ButtonFrame.BackgroundTransparency = 1
        ButtonFrame.Parent = TabPage
        
        local Label = Instance.new("TextLabel")
        Label.Text = title
        Label.Size = UDim2.new(1, 0, 0, 20)
        Label.TextColor3 = Theme.Text
        Label.TextSize = 14
        Label.Font = Enum.Font.Code
        Label.TextXAlignment = Enum.TextXAlignment.Left
        Label.BackgroundTransparency = 1
        Label.Parent = ButtonFrame
        
        local Button = Instance.new("TextButton")
        Button.Size = UDim2.new(0, 80, 0, 28)
        Button.Position = UDim2.new(0, 0, 0, 25)
        Button.BackgroundColor3 = Theme.ElementBG
        Button.Text = "idk"
        Button.TextColor3 = Theme.Text
        Button.TextSize = 14
        Button.Font = Enum.Font.Code
        Button.Parent = ButtonFrame
        
        local ButtonCorner = Instance.new("UICorner")
        ButtonCorner.CornerRadius = UDim.new(0, 6)
        ButtonCorner.Parent = Button
        
        Button.MouseButton1Click:Connect(function()
            task.spawn(callback)
        end)
    end
    
    function Tab:CreateSlider(title, min, max, callback)
        callback = callback or function() end
        
        local SliderFrame = Instance.new("Frame")
        SliderFrame.Size = UDim2.new(1, 0, 0, 55)
        SliderFrame.BackgroundTransparency = 1
        SliderFrame.Parent = TabPage
        
        local Label = Instance.new("TextLabel")
        Label.Text = title
        Label.Size = UDim2.new(1, 0, 0, 20)
        Label.TextColor3 = Theme.Text
        Label.TextSize = 14
        Label.Font = Enum.Font.Code
        Label.TextXAlignment = Enum.TextXAlignment.Left
        Label.BackgroundTransparency = 1
        Label.Parent = SliderFrame
        
        local SliderTrack = Instance.new("TextButton")
        SliderTrack.Size = UDim2.new(0, 240, 0, 18)
        SliderTrack.Position = UDim2.new(0, 0, 0, 25)
        SliderTrack.BackgroundColor3 = Theme.ElementBG
        SliderTrack.Text = ""
        SliderTrack.AutoButtonColor = false
        SliderTrack.Parent = SliderFrame
        
        local TrackCorner = Instance.new("UICorner")
        TrackCorner.CornerRadius = UDim.new(0, 9)
        TrackCorner.Parent = SliderTrack
        
        local SliderBall = Instance.new("Frame")
        SliderBall.Size = UDim2.new(0, 14, 0, 14)
        SliderBall.Position = UDim2.new(0, 2, 0, 2)
        SliderBall.BackgroundColor3 = Theme.Text
        SliderBall.Parent = SliderTrack
        
        local BallCorner = Instance.new("UICorner")
        BallCorner.CornerRadius = UDim.new(1, 0)
        BallCorner.Parent = SliderBall

        local dragging = false
        
        local function updateSlider(input)
            local deltaX = math.clamp((input.Position.X - SliderTrack.AbsolutePosition.X) / SliderTrack.AbsoluteSize.X, 0, 1)
            local ballX = math.clamp(deltaX * (SliderTrack.AbsoluteSize.X - 16), 2, SliderTrack.AbsoluteSize.X - 16)
            
            TweenService:Create(SliderBall, TweenInfoFast, {Position = UDim2.new(0, ballX, 0, 2)}):Play()
            
            local value = math.floor(min + (deltaX * (max - min)))
            task.spawn(callback, value)
        end
        
        SliderTrack.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                dragging = true
                updateSlider(input)
            end
        end)
        
        UserInputService.InputChanged:Connect(function(input)
            if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                updateSlider(input)
            end
        end)
        
        UserInputService.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                dragging = false
            end
        end)
    end

    function Tab:CreateParagraph(title, descText)
        local ParagraphFrame = Instance.new("Frame")
        ParagraphFrame.Size = UDim2.new(1, 0, 0, 65)
        ParagraphFrame.BackgroundTransparency = 1
        ParagraphFrame.Parent = TabPage
        
        local PTitle = Instance.new("TextLabel")
        PTitle.Text = title
        PTitle.Size = UDim2.new(1, 0, 0, 22)
        PTitle.TextColor3 = Theme.Text
        PTitle.TextSize = 14
        PTitle.Font = Enum.Font.Code
        PTitle.TextXAlignment = Enum.TextXAlignment.Left
        PTitle.BackgroundTransparency = 1
        PTitle.Parent = ParagraphFrame
        
        local PDesc = Instance.new("TextLabel")
        PDesc.Text = descText
        PDesc.Size = UDim2.new(1, 0, 0, 35)
        PDesc.Position = UDim2.new(0, 0, 0, 22)
        PDesc.TextColor3 = Theme.TextMuted
        PDesc.TextSize = 14
        PDesc.Font = Enum.Font.Code
        PDesc.TextXAlignment = Enum.TextXAlignment.Left
        PDesc.TextYAlignment = Enum.TextYAlignment.Top
        PDesc.TextWrapped = true
        PDesc.BackgroundTransparency = 1
        PDesc.Parent = ParagraphFrame
    end

    return Tab
end

return Library
