-- VildUILib.lua (Raw URL will be used in main script)
local VildUI = {}
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

-- === НАСТРОЙКИ ТЕМЫ ===
VildUI.Theme = {
    Main = Color3.fromRGB(15, 15, 20),
    Secondary = Color3.fromRGB(25, 25, 35),
    Accent = Color3.fromRGB(138, 43, 226), -- Фиолетовый как в примере
    Text = Color3.fromRGB(255, 255, 255),
    SubText = Color3.fromRGB(160, 160, 170),
    Stroke = Color3.fromRGB(40, 40, 50),
    Danger = Color3.fromRGB(255, 60, 60)
}

-- === БАЗОВЫЕ ФУНКЦИИ СОЗДАНИЯ ===
function VildUI.CreateWindow(title, size, pos)
    local ScreenGui = Instance.new("ScreenGui")
    ScreenGui.Name = "VildUI_" .. title
    ScreenGui.ResetOnSpawn = false
    ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    ScreenGui.IgnoreGuiInset = true
    ScreenGui.Parent = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")

    local Window = Instance.new("Frame")
    Window.Size = size or UDim2.new(0, 600, 0, 400)
    Window.Position = pos or UDim2.new(0.5, -300, 0.5, -200)
    Window.BackgroundColor3 = VildUI.Theme.Main
    Window.BackgroundTransparency = 0.05
    Window.BorderSizePixel = 0
    Window.ClipsDescendants = true
    Window.Parent = ScreenGui
    
    local Corner = Instance.new("UICorner")
    Corner.CornerRadius = UDim.new(0, 12)
    Corner.Parent = Window

    local Stroke = Instance.new("UIStroke")
    Stroke.Color = VildUI.Theme.Stroke
    Stroke.Thickness = 1
    Stroke.Parent = Window

    -- Header для перетаскивания
    local Header = Instance.new("Frame")
    Header.Size = UDim2.new(1, 0, 0, 45)
    Header.BackgroundTransparency = 1
    Header.Parent = Window

    local TitleLabel = Instance.new("TextLabel")
    TitleLabel.Text = title
    TitleLabel.Size = UDim2.new(0, 200, 1, 0)
    TitleLabel.Position = UDim2.new(0, 20, 0, 0)
    TitleLabel.BackgroundTransparency = 1
    TitleLabel.TextColor3 = VildUI.Theme.Text
    TitleLabel.Font = Enum.Font.GothamBold
    TitleLabel.TextSize = 18
    TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
    TitleLabel.Parent = Header

    -- Кнопки управления окном
    local function CreateCtrl(txt, x, color, callback)
        local Btn = Instance.new("TextButton")
        Btn.Text = txt
        Btn.Size = UDim2.new(0, 30, 1, 0)
        Btn.Position = UDim2.new(1, -x, 0, 0)
        Btn.BackgroundTransparency = 1
        Btn.TextColor3 = color or VildUI.Theme.SubText
        Btn.Font = Enum.Font.GothamBold
        Btn.TextSize = 16
        Btn.Parent = Header
        Btn.MouseButton1Click:Connect(callback)
        
        Btn.MouseEnter:Connect(function() 
            TweenService:Create(Btn, TweenInfo.new(0.2), {TextColor3 = VildUI.Theme.Text}):Play() 
        end)
        Btn.MouseLeave:Connect(function() 
            TweenService:Create(Btn, TweenInfo.new(0.2), {TextColor3 = color or VildUI.Theme.SubText}):Play() 
        end)
        return Btn
    end

    CreateCtrl("_", 90, VildUI.Theme.SubText, function() Window.Visible = false end)
    CreateCtrl("□", 55, VildUI.Theme.SubText, function() 
        if Window.Size == UDim2.new(0, 600, 0, 400) then
            TweenService:Create(Window, TweenInfo.new(0.3, Enum.EasingStyle.Quart), {Size = UDim2.new(0.9, 0, 0.9, 0), Position = UDim2.new(0.05, 0, 0.05, 0)}):Play()
        else
            TweenService:Create(Window, TweenInfo.new(0.3, Enum.EasingStyle.Quart), {Size = UDim2.new(0, 600, 0, 400), Position = UDim2.new(0.5, -300, 0.5, -200)}):Play()
        end
    end)
    CreateCtrl("", 20, VildUI.Theme.Danger, function() ScreenGui:Destroy() end)

    -- Drag Logic
    local dragging, dragInput, mousePos, framePos
    Header.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            mousePos = input.Position
            framePos = Window.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    Header.InputChanged:Connect(function(input)
        if input == dragInput and dragging then
            local delta = input.Position - mousePos
            Window.Position = UDim2.new(framePos.X.Scale, framePos.X.Offset + delta.X, framePos.Y.Scale, framePos.Y.Offset + delta.Y)
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)

    return { Window = Window, Header = Header, ScreenGui = ScreenGui }
end

function VildUI.CreateSidebar(windowObj, width)
    local Sidebar = Instance.new("Frame")
    Sidebar.Size = UDim2.new(0, width or 140, 1, -45)
    Sidebar.Position = UDim2.new(0, 0, 0, 45)
    Sidebar.BackgroundColor3 = VildUI.Theme.Secondary
    Sidebar.BackgroundTransparency = 0.3
    Sidebar.BorderSizePixel = 0
    Sidebar.Parent = windowObj.Window

    local Scroll = Instance.new("ScrollingFrame")
    Scroll.Size = UDim2.new(1, 0, 1, 0)
    Scroll.BackgroundTransparency = 1
    Scroll.ScrollBarThickness = 4
    Scroll.ScrollBarImageColor3 = VildUI.Theme.Accent
    Scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
    Scroll.Parent = Sidebar

    local Layout = Instance.new("UIListLayout")
    Layout.Padding = UDim.new(0, 8)
    Layout.SortOrder = Enum.SortOrder.LayoutOrder
    Layout.Parent = Scroll

    local Padding = Instance.new("UIPadding")
    Padding.PaddingTop = UDim.new(0, 10)
    Padding.PaddingLeft = UDim.new(0, 10)
    Padding.PaddingRight = UDim.new(0, 10)
    Padding.PaddingBottom = UDim.new(0, 10)
    Padding.Parent = Scroll

    return { Frame = Sidebar, Scroll = Scroll, Layout = Layout }
end

function VildUI.CreateTab(sidebarObj, name, icon, contentFrame)
    local TabBtn = Instance.new("TextButton")
    TabBtn.Size = UDim2.new(1, 0, 0, 38)
    TabBtn.BackgroundTransparency = 1
    TabBtn.Text = ""
    TabBtn.Parent = sidebarObj.Scroll

    local Icon = Instance.new("TextLabel")
    Icon.Text = icon or "•"
    Icon.Size = UDim2.new(0, 20, 1, 0)
    Icon.BackgroundTransparency = 1
    Icon.TextColor3 = VildUI.Theme.SubText
    Icon.Font = Enum.Font.GothamBold
    Icon.TextSize = 14
    Icon.Parent = TabBtn

    local Label = Instance.new("TextLabel")
    Label.Text = name
    Label.Size = UDim2.new(1, -25, 1, 0)
    Label.Position = UDim2.new(0, 25, 0, 0)
    Label.BackgroundTransparency = 1
    Label.TextColor3 = VildUI.Theme.SubText
    Label.Font = Enum.Font.GothamBold
    Label.TextSize = 13
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.Parent = TabBtn

    local ActiveIndicator = Instance.new("Frame")
    ActiveIndicator.Size = UDim2.new(0, 3, 0.6, 0)
    ActiveIndicator.Position = UDim2.new(0, 0, 0.5, 0)
    ActiveIndicator.AnchorPoint = Vector2.new(0, 0.5)
    ActiveIndicator.BackgroundColor3 = VildUI.Theme.Accent
    ActiveIndicator.BorderSizePixel = 0
    ActiveIndicator.Visible = false
    ActiveIndicator.Parent = TabBtn
    local IndCorner = Instance.new("UICorner") IndCorner.Parent = ActiveIndicator

    -- Content Page
    local Page = Instance.new("ScrollingFrame")
    Page.Size = UDim2.new(1, -150, 1, -55)
    Page.Position = UDim2.new(0, 150, 0, 50)
    Page.BackgroundTransparency = 1
    Page.ScrollBarThickness = 4
    Page.ScrollBarImageColor3 = VildUI.Theme.Accent
    Page.AutomaticCanvasSize = Enum.AutomaticSize.Y
    Page.Visible = false
    Page.Parent = contentFrame

    local PageLayout = Instance.new("UIListLayout")
    PageLayout.Padding = UDim.new(0, 10)
    PageLayout.SortOrder = Enum.SortOrder.LayoutOrder
    PageLayout.Parent = Page

    local PagePad = Instance.new("UIPadding")
    PagePad.PaddingTop = UDim.new(0, 5)
    PagePad.PaddingLeft = UDim.new(0, 5)
    PagePad.PaddingRight = UDim.new(0, 5)
    PagePad.PaddingBottom = UDim.new(0, 5)
    PagePad.Parent = Page

    -- Switch Logic
    local function Activate()
        for _, child in ipairs(contentFrame:GetChildren()) do
            if child:IsA("ScrollingFrame") and child ~= Page then child.Visible = false end
        end
        Page.Visible = true
        
        -- Update Sidebar Styles
        for _, btn in ipairs(sidebarObj.Scroll:GetChildren()) do
            if btn:IsA("TextButton") then
                local lbl = btn:FindFirstChildOfClass("TextLabel")
                local ind = btn:FindFirstChild("ActiveIndicator")
                if lbl and ind then
                    if btn == TabBtn then
                        TweenService:Create(lbl, TweenInfo.new(0.2), {TextColor3 = VildUI.Theme.Text}):Play()
                        TweenService:Create(btn:FindFirstChildOfClass("TextLabel"), TweenInfo.new(0.2), {TextColor3 = VildUI.Theme.Text}):Play()
                        ind.Visible = true
                        btn.BackgroundTransparency = 0.9
                    else
                        TweenService:Create(lbl, TweenInfo.new(0.2), {TextColor3 = VildUI.Theme.SubText}):Play()
                        TweenService:Create(btn:FindFirstChildOfClass("TextLabel"), TweenInfo.new(0.2), {TextColor3 = VildUI.Theme.SubText}):Play()
                        ind.Visible = false
                        btn.BackgroundTransparency = 1
                    end
                end
            end
        end
    end

    TabBtn.MouseButton1Click:Connect(Activate)
    
    -- Auto activate first tab
    if #sidebarObj.Scroll:GetChildren() == 1 then Activate() end

    return { Page = Page, Layout = PageLayout, Activate = Activate }
end

-- === КОМПОНЕНТЫ ИНТЕРФЕЙСА ===
function VildUI.CreateSlider(parent, title, min, max, default, callback)
    local Container = Instance.new("Frame")
    Container.Size = UDim2.new(1, 0, 0, 50)
    Container.BackgroundTransparency = 1
    Container.LayoutOrder = #parent:GetChildren()
    Container.Parent = parent

    local TopBar = Instance.new("Frame")
    TopBar.Size = UDim2.new(1, 0, 0, 20)
    TopBar.BackgroundTransparency = 1
    TopBar.Parent = Container

    local Label = Instance.new("TextLabel")
    Label.Text = title
    Label.Size = UDim2.new(0.6, 0, 1, 0)
    Label.BackgroundTransparency = 1
    Label.TextColor3 = VildUI.Theme.Text
    Label.Font = Enum.Font.GothamBold
    Label.TextSize = 13
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.Parent = TopBar

    local ValueLabel = Instance.new("TextLabel")
    ValueLabel.Text = tostring(default)
    ValueLabel.Size = UDim2.new(0.4, 0, 1, 0)
    ValueLabel.Position = UDim2.new(0.6, 0, 0, 0)
    ValueLabel.BackgroundTransparency = 1
    ValueLabel.TextColor3 = VildUI.Theme.Accent
    ValueLabel.Font = Enum.Font.GothamBold
    ValueLabel.TextSize = 12
    ValueLabel.TextXAlignment = Enum.TextXAlignment.Right
    ValueLabel.Parent = TopBar

    local Track = Instance.new("Frame")
    Track.Size = UDim2.new(1, 0, 0, 6)
    Track.Position = UDim2.new(0, 0, 1, -10)
    Track.BackgroundColor3 = VildUI.Theme.Secondary
    Track.BorderSizePixel = 0
    Track.Parent = Container
    local TCorner = Instance.new("UICorner") TCorner.CornerRadius = UDim.new(1,0) TCorner.Parent = Track

    local Fill = Instance.new("Frame")
    Fill.Size = UDim2.new((default-min)/(max-min), 0, 1, 0)
    Fill.BackgroundColor3 = VildUI.Theme.Accent
    Fill.BorderSizePixel = 0
    Fill.Parent = Track
    local FCorner = Instance.new("UICorner") FCorner.CornerRadius = UDim.new(1,0) FCorner.Parent = Fill

    local Thumb = Instance.new("Frame")
    Thumb.Size = UDim2.new(0, 14, 0, 14)
    Thumb.Position = UDim2.new((default-min)/(max-min), -7, 0.5, -7)
    Thumb.BackgroundColor3 = VildUI.Theme.Text
    Thumb.BorderSizePixel = 0
    Thumb.Parent = Track
    local ThCorner = Instance.new("UICorner") ThCorner.CornerRadius = UDim.new(1,0) ThCorner.Parent = Thumb

    local dragging = false
    local function update(input)
        local scale = math.clamp((input.Position.X - Track.AbsolutePosition.X) / Track.AbsoluteSize.X, 0, 1)
        local val = math.floor(min + (max - min) * scale)
        Fill.Size = UDim2.new(scale, 0, 1, 0)
        Thumb.Position = UDim2.new(scale, -7, 0.5, -7)
        ValueLabel.Text = tostring(val)
        if callback then callback(val) end
    end

    Thumb.InputBegan:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 then dragging=true end end)
    Thumb.InputEnded:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 then dragging=false end end)
    Track.InputBegan:Connect(function(i) if i.UserInputType==Enum.UserInputType.MouseButton1 then dragging=true; update(i) end end)
    UserInputService.InputChanged:Connect(function(i) if dragging and (i.UserInputType==Enum.UserInputType.MouseMovement or i.UserInputType==Enum.UserInputType.Touch) then update(i) end end)
    
    return Container
end

function VildUI.CreateToggle(parent, title, default, callback)
    local Container = Instance.new("Frame")
    Container.Size = UDim2.new(1, 0, 0, 36)
    Container.BackgroundTransparency = 1
    Container.LayoutOrder = #parent:GetChildren()
    Container.Parent = parent

    local Label = Instance.new("TextLabel")
    Label.Text = title
    Label.Size = UDim2.new(1, -50, 1, 0)
    Label.BackgroundTransparency = 1
    Label.TextColor3 = VildUI.Theme.Text
    Label.Font = Enum.Font.GothamBold
    Label.TextSize = 13
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.Parent = Container

    local ToggleBtn = Instance.new("TextButton")
    ToggleBtn.Size = UDim2.new(0, 44, 0, 24)
    ToggleBtn.Position = UDim2.new(1, -44, 0.5, -12)
    ToggleBtn.BackgroundColor3 = default and VildUI.Theme.Accent or VildUI.Theme.Secondary
    ToggleBtn.Text = ""
    ToggleBtn.Parent = Container
    local TBCorner = Instance.new("UICorner") TBCorner.CornerRadius = UDim.new(1,0) TBCorner.Parent = ToggleBtn

    local Circle = Instance.new("Frame")
    Circle.Size = UDim2.new(0, 18, 0, 18)
    Circle.Position = default and UDim2.new(1, -21, 0, 3) or UDim2.new(0, 3, 0, 3)
    Circle.BackgroundColor3 = VildUI.Theme.Text
    Circle.Parent = ToggleBtn
    local CCorn = Instance.new("UICorner") CCorn.CornerRadius = UDim.new(1,0) CCorn.Parent = Circle

    local state = default
    ToggleBtn.MouseButton1Click:Connect(function()
        state = not state
        TweenService:Create(ToggleBtn, TweenInfo.new(0.2), {BackgroundColor3 = state and VildUI.Theme.Accent or VildUI.Theme.Secondary}):Play()
        TweenService:Create(Circle, TweenInfo.new(0.2, Enum.EasingStyle.Back), {Position = state and UDim2.new(1, -21, 0, 3) or UDim2.new(0, 3, 0, 3)}):Play()
        if callback then callback(state) end
    end)
    return Container
end

function VildUI.CreateButton(parent, title, callback)
    local Btn = Instance.new("TextButton")
    Btn.Size = UDim2.new(1, 0, 0, 36)
    Btn.BackgroundColor3 = VildUI.Theme.Secondary
    Btn.BackgroundTransparency = 0.5
    Btn.Text = title
    Btn.TextColor3 = VildUI.Theme.Text
    Btn.Font = Enum.Font.GothamBold
    Btn.TextSize = 13
    Btn.LayoutOrder = #parent:GetChildren()
    Btn.Parent = parent
    local BCorn = Instance.new("UICorner") BCorn.CornerRadius = UDim.new(0,6) BCorn.Parent = Btn

    Btn.MouseButton1Click:Connect(function()
        TweenService:Create(Btn, TweenInfo.new(0.1), {BackgroundTransparency = 0.2, Size = UDim2.new(1, -4, 0, 34)}):Play()
        task.wait(0.1)
        TweenService:Create(Btn, TweenInfo.new(0.1), {BackgroundTransparency = 0.5, Size = UDim2.new(1, 0, 0, 36)}):Play()
        if callback then callback() end
    end)
    return Btn
end

return VildUI
