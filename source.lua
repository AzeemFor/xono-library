local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Players = game:GetService("Players")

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
    Background = Color3.fromRGB(24, 24, 24),
    Sidebar = Color3.fromRGB(18, 18, 18),
    Header = Color3.fromRGB(30, 30, 30),
    Accent = Color3.fromRGB(255, 170, 255),
    DarkAccent = Color3.fromRGB(80, 80, 80),
    Text = Color3.fromRGB(200, 200, 200),
    TextMuted = Color3.fromRGB(120, 120, 120)
}

local TweenInfoFast = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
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

function Library:CreateWindow(titleText, authorText, toggleKey)
    local Window = {}
    toggleKey = toggleKey or Enum.KeyCode.K
    
    local ScreenGui = Instance.new("ScreenGui")
    ScreenGui.Name = "Opiumware_UI_" .. math.random(1000, 9999)
    ScreenGui.ResetOnSpawn = false
    
    pcall(function()
        ScreenGui.Parent = GetGuiParent()
    end)
    
    local MainFrame = Instance.new("Frame")
    MainFrame.Size = UDim2.new(0, 550, 0, 500)
    MainFrame.Position = UDim2.new(0.5, -275, 0.5, -250)
    MainFrame.BackgroundColor3 = Theme.Background
    MainFrame.BorderSizePixel = 0
    MainFrame.ClipsDescendants = true
    MainFrame.Parent = ScreenGui
    
    local Header = Instance.new("Frame")
    Header.Size = UDim2.new(1, 0, 0, 60)
    Header.BackgroundColor3 = Theme.Header
    Header.BorderSizePixel = 0
    Header.Parent = MainFrame
    
    MakeDraggable(Header, MainFrame)
    
    local Title = Instance.new("TextLabel")
    Title.Text = titleText
    Title.Size = UDim2.new(0, 200, 1, 0)
    Title.Position = UDim2.new(0, 20, 0, 0)
    Title.TextColor3 = Theme.Text
    Title.TextSize = 24
    Title.Font = Enum.Font.SourceSans
    Title.TextXAlignment = Enum.TextXAlignment.Left
    Title.BackgroundTransparency = 1
    Title.Parent = Header
    
    local Author = Instance.new("TextLabel")
    Author.Text = "by " .. authorText
    Author.Size = UDim2.new(0, 100, 1, 0)
    Author.Position = UDim2.new(0, 150, 0, 5)
    Author.TextColor3 = Theme.TextMuted
    Author.TextSize = 18
    Author.Font = Enum.Font.SourceSans
    Author.TextXAlignment = Enum.TextXAlignment.Left
    Author.BackgroundTransparency = 1
    Author.Parent = Header

    local Sidebar = Instance.new("Frame")
    Sidebar.Size = UDim2.new(0, 130, 1, -60)
    Sidebar.Position = UDim2.new(1, -130, 0, 60)
    Sidebar.BackgroundColor3 = Theme.Sidebar
    Sidebar.BorderSizePixel = 0
    Sidebar.Parent = MainFrame
    
    local SidebarLayout = Instance.new("UIListLayout")
    SidebarLayout.Padding = UDim.new(0, 15)
    SidebarLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
    SidebarLayout.SortOrder = Enum.SortOrder.LayoutOrder
    SidebarLayout.Parent = Sidebar
    
    local SidebarPadding = Instance.new("UIPadding")
    SidebarPadding.PaddingTop = UDim.new(0, 15)
    SidebarPadding.Parent = Sidebar

    local Container = Instance.new("Frame")
    Container.Size = UDim2.new(1, -130, 1, -60)
    Container.Position = UDim2.new(0, 0, 0, 60)
    Container.BackgroundTransparency = 1
    Container.Parent = MainFrame

    local isVisible = true
    UserInputService.InputBegan:Connect(function(input, gameProcessed)
        if not gameProcessed and input.KeyCode == toggleKey then
            isVisible = not isVisible
            local targetTransparency = isVisible and 0 or 1
            local targetPosition = isVisible and UDim2.new(0.5, -275, 0.5, -250) or UDim2.new(0.5, -275, 0.5, -220)
            
            TweenService:Create(MainFrame, TweenInfoSmooth, {Position = targetPosition, BackgroundTransparency = targetTransparency}):Play()
            TweenService:Create(Header, TweenInfoSmooth, {BackgroundTransparency = targetTransparency}):Play()
            TweenService:Create(Sidebar, TweenInfoSmooth, {BackgroundTransparency = targetTransparency}):Play()
            TweenService:Create(Title, TweenInfoSmooth, {TextTransparency = targetTransparency}):Play()
            TweenService:Create(Author, TweenInfoSmooth, {TextTransparency = targetTransparency}):Play()
        end
    end)

    Window.Container = Container
    Window.Sidebar = Sidebar
    Window.Tabs = {}
    
    return Window
end

function Library:CreateTab(window, tabName)
    local Tab = {}
    local isFirstTab = (#window.Tabs == 0)
    
    local TabButton = Instance.new("TextButton")
    TabButton.Size = UDim2.new(0, 100, 0, 35)
    TabButton.BackgroundColor3 = isFirstTab and Theme.Accent or Theme.Header
    TabButton.Text = tabName
    TabButton.TextColor3 = isFirstTab and Color3.fromRGB(0, 0, 0) or Theme.Text
    TabButton.TextSize = 14
    TabButton.Font = Enum.Font.SourceSans
    TabButton.Parent = window.Sidebar
    
    local UICorner = Instance.new("UICorner")
    UICorner.CornerRadius = UDim.new(0, 18)
    UICorner.Parent = TabButton
    
    local TabPage = Instance.new("ScrollingFrame")
    TabPage.Size = UDim2.new(1, 0, 1, 0)
    TabPage.Position = isFirstTab and UDim2.new(0, 0, 0, 0) or UDim2.new(0, -20, 0, 0)
    TabPage.BackgroundTransparency = 1
    TabPage.BorderSizePixel = 0
    TabPage.Visible = isFirstTab
    TabPage.CanvasSize = UDim2.new(0, 0, 0, 0)
    TabPage.AutomaticCanvasSize = Enum.AutomaticSize.Y
    TabPage.ScrollBarThickness = 0
    TabPage.Parent = window.Container
    
    local TabLayout = Instance.new("UIListLayout")
    TabLayout.Padding = UDim.new(0, 20)
    TabLayout.SortOrder = Enum.SortOrder.LayoutOrder
    TabLayout.Parent = TabPage
    
    local TabPadding = Instance.new("UIPadding")
    TabPadding.PaddingLeft = UDim.new(0, 20)
    TabPadding.PaddingTop = UDim.new(0, 20)
    TabPadding.Parent = TabPage

    Tab.Button = TabButton
    Tab.Page = TabPage
    table.insert(window.Tabs, Tab)

    TabButton.MouseButton1Click:Connect(function()
        for _, t in pairs(window.Tabs) do
            if t == Tab then
                t.Page.Visible = true
                TweenService:Create(t.Button, TweenInfoFast, {BackgroundColor3 = Theme.Accent, TextColor3 = Color3.fromRGB(0, 0, 0)}):Play()
                TweenService:Create(t.Page, TweenInfoSmooth, {Position = UDim2.new(0, 0, 0, 0)}):Play()
            else
                task.spawn(function()
                    local closurePage = t.Page
                    TweenService:Create(t.Button, TweenInfoFast, {BackgroundColor3 = Theme.Header, TextColor3 = Theme.Text}):Play()
                    local tw = TweenService:Create(closurePage, TweenInfoSmooth, {Position = UDim2.new(0, -20, 0, 0)})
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
        ToggleFrame.Size = UDim2.new(1, -20, 0, 55)
        ToggleFrame.BackgroundTransparency = 1
        ToggleFrame.Parent = TabPage
        
        local Label = Instance.new("TextLabel")
        Label.Text = title
        Label.Size = UDim2.new(1, 0, 0, 20)
        Label.TextColor3 = Theme.TextMuted
        Label.TextSize = 18
        Label.Font = Enum.Font.SourceSans
        Label.TextXAlignment = Enum.TextXAlignment.Left
        Label.BackgroundTransparency = 1
        Label.Parent = ToggleFrame
        
        local ToggleBG = Instance.new("TextButton")
        ToggleBG.Size = UDim2.new(0, 55, 0, 25)
        ToggleBG.Position = UDim2.new(0, 0, 0, 25)
        ToggleBG.BackgroundColor3 = Theme.DarkAccent
        ToggleBG.Text = ""
        ToggleBG.AutoButtonColor = false
        ToggleBG.Parent = ToggleFrame
        
        local BGCorner = Instance.new("UICorner")
        BGCorner.CornerRadius = UDim.new(0, 12)
        BGCorner.Parent = ToggleBG
        
        local Ball = Instance.new("Frame")
        Ball.Size = UDim2.new(0, 21, 0, 21)
        Ball.Position = UDim2.new(0, 2, 0, 2)
        Ball.BackgroundColor3 = Theme.Accent
        Ball.Parent = ToggleBG
        
        local BallCorner = Instance.new("UICorner")
        BallCorner.CornerRadius = UDim.new(1, 0)
        BallCorner.Parent = Ball
        
        ToggleBG.MouseButton1Click:Connect(function()
            toggled = not toggled
            local targetX = toggled and UDim2.new(0, 32, 0, 2) or UDim2.new(0, 2, 0, 2)
            
            TweenService:Create(Ball, TweenInfoFast, {Position = targetX}):Play()
            task.spawn(callback, toggled)
        end)
    end
    
    function Tab:CreateButton(title, callback)
        callback = callback or function() end
        
        local ButtonFrame = Instance.new("Frame")
        ButtonFrame.Size = UDim2.new(1, -20, 0, 60)
        ButtonFrame.BackgroundTransparency = 1
        ButtonFrame.Parent = TabPage
        
        local Label = Instance.new("TextLabel")
        Label.Text = title
        Label.Size = UDim2.new(1, 0, 0, 20)
        Label.TextColor3 = Theme.TextMuted
        Label.TextSize = 18
        Label.Font = Enum.Font.SourceSans
        Label.TextXAlignment = Enum.TextXAlignment.Left
        Label.BackgroundTransparency = 1
        Label.Parent = ButtonFrame
        
        local Button = Instance.new("TextButton")
        Button.Size = UDim2.new(0, 75, 0, 30)
        Button.Position = UDim2.new(0, 0, 0, 25)
        Button.BackgroundColor3 = Theme.Accent
        Button.Text = "Button"
        Button.TextColor3 = Color3.fromRGB(0, 0, 0)
        Button.TextSize = 14
        Button.Font = Enum.Font.SourceSans
        Button.Parent = ButtonFrame
        
        local ButtonCorner = Instance.new("UICorner")
        ButtonCorner.CornerRadius = UDim.new(0, 15)
        ButtonCorner.Parent = Button
        
        Button.MouseButton1Click:Connect(function()
            task.spawn(callback)
        end)
    end
    
    function Tab:CreateSlider(title, min, max, callback)
        callback = callback or function() end
        
        local SliderFrame = Instance.new("Frame")
        SliderFrame.Size = UDim2.new(1, -20, 0, 75)
        SliderFrame.BackgroundTransparency = 1
        SliderFrame.Parent = TabPage
        
        local Label = Instance.new("TextLabel")
        Label.Text = title
        Label.Size = UDim2.new(1, 0, 0, 20)
        Label.TextColor3 = Theme.TextMuted
        Label.TextSize = 18
        Label.Font = Enum.Font.SourceSans
        Label.TextXAlignment = Enum.TextXAlignment.Left
        Label.BackgroundTransparency = 1
        Label.Parent = SliderFrame
        
        local SliderTrack = Instance.new("TextButton")
        SliderTrack.Size = UDim2.new(0, 280, 0, 30)
        SliderTrack.Position = UDim2.new(0, 0, 0, 25)
        SliderTrack.BackgroundColor3 = Theme.DarkAccent
        SliderTrack.Text = ""
        SliderTrack.AutoButtonColor = false
        SliderTrack.Parent = SliderFrame
        
        local TrackCorner = Instance.new("UICorner")
        TrackCorner.CornerRadius = UDim.new(0, 15)
        TrackCorner.Parent = SliderTrack
        
        local SliderBall = Instance.new("Frame")
        SliderBall.Size = UDim2.new(0, 24, 0, 24)
        SliderBall.Position = UDim2.new(0, 3, 0, 3)
        SliderBall.BackgroundColor3 = Theme.Accent
        SliderBall.Parent = SliderTrack
        
        local BallCorner = Instance.new("UICorner")
        BallCorner.CornerRadius = UDim.new(1, 0)
        BallCorner.Parent = SliderBall
        
        local MinLabel = Instance.new("TextLabel")
        MinLabel.Text = tostring(min)
        MinLabel.Size = UDim2.new(0, 20, 0, 15)
        MinLabel.Position = UDim2.new(0, 10, 0, 60)
        MinLabel.TextColor3 = Theme.TextMuted
        MinLabel.TextSize = 14
        MinLabel.Font = Enum.Font.SourceSans
        MinLabel.BackgroundTransparency = 1
        MinLabel.Parent = SliderFrame
        
        local MaxLabel = Instance.new("TextLabel")
        MaxLabel.Text = tostring(max)
        MaxLabel.Size = UDim2.new(0, 20, 0, 15)
        MaxLabel.Position = UDim2.new(0, 260, 0, 60)
        MaxLabel.TextColor3 = Theme.TextMuted
        MaxLabel.TextSize = 14
        MaxLabel.Font = Enum.Font.SourceSans
        MaxLabel.BackgroundTransparency = 1
        MaxLabel.Parent = SliderFrame

        local dragging = false
        
        local function updateSlider(input)
            local deltaX = math.clamp((input.Position.X - SliderTrack.AbsolutePosition.X) / SliderTrack.AbsoluteSize.X, 0, 1)
            local ballX = math.clamp(deltaX * (SliderTrack.AbsoluteSize.X - 27), 3, SliderTrack.AbsoluteSize.X - 27)
            
            TweenService:Create(SliderBall, TweenInfoFast, {Position = UDim2.new(0, ballX, 0, 3)}):Play()
            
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

    return Tab
end

return Library
