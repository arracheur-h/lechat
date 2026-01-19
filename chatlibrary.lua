-- 3xt4syMenu Library
-- Inspiré de Rayfield, mais personnalisé et optimisé

local 3xt4syMenu = {}
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")

-- Variables globales
local open = false
local currentWindow
local currentTab

-- Fonction pour créer une fenêtre
function 3xt4syMenu:CreateWindow(config)
    local config = config or {}
    local name = config.Name or "3xt4sy Menu"
    local theme = config.Theme or {
        Background = Color3.fromRGB(30, 30, 30),
        Accent = Color3.fromRGB(0, 170, 255),
        Text = Color3.fromRGB(255, 255, 255),
        Element = Color3.fromRGB(40, 40, 40),
    }

    -- ScreenGui
    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "3xt4syMenu"
    screenGui.Parent = game.Players.LocalPlayer:WaitForChild("PlayerGui")

    -- Frame principale
    local mainFrame = Instance.new("Frame")
    mainFrame.Name = "MainFrame"
    mainFrame.Size = UDim2.new(0, 500, 0, 300)
    mainFrame.Position = UDim2.new(0.5, -250, 0.5, -150)
    mainFrame.AnchorPoint = Vector2.new(0.5, 0.5)
    mainFrame.BackgroundColor3 = theme.Background
    mainFrame.BorderSizePixel = 0
    mainFrame.Parent = screenGui

    -- Titre
    local title = Instance.new("TextLabel")
    title.Name = "Title"
    title.Size = UDim2.new(1, 0, 0, 30)
    title.Position = UDim2.new(0, 0, 0, 0)
    title.BackgroundColor3 = theme.Accent
    title.TextColor3 = theme.Text
    title.Text = name
    title.TextStrokeTransparency = 0
    title.Font = Enum.Font.GothamBold
    title.TextSize = 16
    title.Parent = mainFrame

    -- Bouton de fermeture
    local closeButton = Instance.new("TextButton")
    closeButton.Name = "CloseButton"
    closeButton.Size = UDim2.new(0, 30, 0, 30)
    closeButton.Position = UDim2.new(1, -30, 0, 0)
    closeButton.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
    closeButton.TextColor3 = theme.Text
    closeButton.Text = "X"
    closeButton.Font = Enum.Font.GothamBold
    closeButton.TextSize = 16
    closeButton.Parent = title

    -- Conteneur des onglets
    local tabContainer = Instance.new("Frame")
    tabContainer.Name = "TabContainer"
    tabContainer.Size = UDim2.new(1, -10, 1, -40)
    tabContainer.Position = UDim2.new(0, 5, 0, 35)
    tabContainer.BackgroundTransparency = 1
    tabContainer.Parent = mainFrame

    -- Liste des onglets
    local tabList = Instance.new("Frame")
    tabList.Name = "TabList"
    tabList.Size = UDim2.new(0, 120, 1, -35)
    tabList.Position = UDim2.new(0, 0, 0, 35)
    tabList.BackgroundColor3 = theme.Element
    tabList.BorderSizePixel = 0
    tabList.Parent = mainFrame

    -- UIListLayout pour les onglets
    local tabListLayout = Instance.new("UIListLayout")
    tabListLayout.Parent = tabList
    tabListLayout.Padding = UDim.new(0, 0)

    -- Fonction pour créer un onglet
    function 3xt4syMenu:CreateTab(tabName)
        local tabButton = Instance.new("TextButton")
        tabButton.Name = tabName
        tabButton.Size = UDim2.new(1, 0, 0, 30)
        tabButton.BackgroundColor3 = theme.Element
        tabButton.TextColor3 = theme.Text
        tabButton.Text = tabName
        tabButton.Font = Enum.Font.Gotham
        tabButton.TextSize = 14
        tabButton.Parent = tabList

        local tabFrame = Instance.new("Frame")
        tabFrame.Name = tabName
        tabFrame.Size = UDim2.new(1, 0, 1, 0)
        tabFrame.BackgroundTransparency = 1
        tabFrame.Visible = false
        tabFrame.Parent = tabContainer

        local tabContent = Instance.new("Frame")
        tabContent.Name = "Content"
        tabContent.Size = UDim2.new(1, -10, 1, -10)
        tabContent.Position = UDim2.new(0, 5, 0, 5)
        tabContent.BackgroundTransparency = 1
        tabContent.Parent = tabFrame

        local contentLayout = Instance.new("UIListLayout")
        contentLayout.Parent = tabContent
        contentLayout.Padding = UDim.new(0, 5)

        -- Gestion du clic sur l'onglet
        tabButton.MouseButton1Click:Connect(function()
            for _, frame in ipairs(tabContainer:GetChildren()) do
                frame.Visible = false
            end
            tabFrame.Visible = true
            currentTab = tabFrame
        end)

        -- Retourne le conteneur de contenu
        return {
            AddButton = function(config, callback)
                local button = Instance.new("TextButton")
                button.Name = config.Name or "Button"
                button.Size = UDim2.new(1, 0, 0, 30)
                button.BackgroundColor3 = theme.Element
                button.TextColor3 = theme.Text
                button.Text = config.Name or "Button"
                button.Font = Enum.Font.Gotham
                button.TextSize = 14
                button.Parent = tabContent

                button.MouseButton1Click:Connect(function()
                    callback()
                end)
            end,
            AddToggle = function(config, callback)
                local toggle = Instance.new("Frame")
                toggle.Name = config.Name or "Toggle"
                toggle.Size = UDim2.new(1, 0, 0, 30)
                toggle.BackgroundTransparency = 1
                toggle.Parent = tabContent

                local toggleButton = Instance.new("TextButton")
                toggleButton.Name = "ToggleButton"
                toggleButton.Size = UDim2.new(0, 30, 0, 30)
                toggleButton.Position = UDim2.new(0, 0, 0, 0)
                toggleButton.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
                toggleButton.Text = ""
                toggleButton.Parent = toggle

                local toggleLabel = Instance.new("TextLabel")
                toggleLabel.Name = "ToggleLabel"
                toggleLabel.Size = UDim2.new(1, -35, 1, 0)
                toggleLabel.Position = UDim2.new(0, 35, 0, 0)
                toggleLabel.BackgroundTransparency = 1
                toggleLabel.TextColor3 = theme.Text
                toggleLabel.Text = config.Name or "Toggle"
                toggleLabel.Font = Enum.Font.Gotham
                toggleLabel.TextSize = 14
                toggleLabel.TextXAlignment = Enum.TextXAlignment.Left
                toggleLabel.Parent = toggle

                local enabled = false
                toggleButton.MouseButton1Click:Connect(function()
                    enabled = not enabled
                    toggleButton.BackgroundColor3 = enabled and Color3.fromRGB(0, 255, 0) or Color3.fromRGB(255, 0, 0)
                    callback(enabled)
                end)
            end,
            AddSlider = function(config, callback)
                local slider = Instance.new("Frame")
                slider.Name = config.Name or "Slider"
                slider.Size = UDim2.new(1, 0, 0, 50)
                slider.BackgroundTransparency = 1
                slider.Parent = tabContent

                local sliderLabel = Instance.new("TextLabel")
                sliderLabel.Name = "SliderLabel"
                sliderLabel.Size = UDim2.new(1, 0, 0, 20)
                sliderLabel.BackgroundTransparency = 1
                sliderLabel.TextColor3 = theme.Text
                sliderLabel.Text = (config.Name or "Slider") .. ": " .. (config.Default or 50)
                sliderLabel.Font = Enum.Font.Gotham
                sliderLabel.TextSize = 14
                sliderLabel.TextXAlignment = Enum.TextXAlignment.Left
                sliderLabel.Parent = slider

                local sliderFrame = Instance.new("Frame")
                sliderFrame.Name = "SliderFrame"
                sliderFrame.Size = UDim2.new(1, 0, 0, 10)
                sliderFrame.Position = UDim2.new(0, 0, 0, 20)
                sliderFrame.BackgroundColor3 = theme.Element
                sliderFrame.BorderSizePixel = 0
                sliderFrame.Parent = slider

                local sliderButton = Instance.new("Frame")
                sliderButton.Name = "SliderButton"
                sliderButton.Size = UDim2.new(0, 10, 1, 0)
                sliderButton.Position = UDim2.new((config.Default or 50)/100, 0, 0, 0)
                sliderButton.BackgroundColor3 = theme.Accent
                sliderButton.BorderSizePixel = 0
                sliderButton.Parent = sliderFrame

                local dragging = false
                sliderButton.InputBegan:Connect(function(input)
                    if input.UserInputType == Enum.UserInputType.MouseButton1 then
                        dragging = true
                    end
                end)

                sliderButton.InputEnded:Connect(function(input)
                    if input.UserInputType == Enum.UserInputType.MouseButton1 then
                        dragging = false
                    end
                end)

                game:GetService("UserInputService").InputChanged:Connect(function(input)
                    if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
                        local mousePos = UserInputService:GetMouseLocation()
                        local sliderPos = sliderFrame.AbsolutePosition
                        local newX = math.clamp(mousePos.X - sliderPos.X, 0, sliderFrame.AbsoluteSize.X)
                        sliderButton.Position = UDim2.new(0, newX, 0, 0)
                        local percent = newX / sliderFrame.AbsoluteSize.X
                        sliderLabel.Text = (config.Name or "Slider") .. ": " .. math.floor(percent * 100)
                        callback(percent)
                    end
                end)
            end,
        }
    end

    -- Ouvre le premier onglet par défaut
    if #tabList:GetChildren() > 0 then
        tabList:GetChildren()[1].MouseButton1Click:Connect(function()
            for _, frame in ipairs(tabContainer:GetChildren()) do
                frame.Visible = false
            end
            tabContainer:FindFirstChild(tabList:GetChildren()[1].Name).Visible = true
            currentTab = tabContainer:FindFirstChild(tabList:GetChildren()[1].Name)
        end)
    end

    -- Bouton de fermeture
    closeButton.MouseButton1Click:Connect(function()
        screenGui:Destroy()
    end)

    -- Retourne la fenêtre
    return {
        Toggle = function()
            mainFrame.Visible = not mainFrame.Visible
        end,
    }
end

return 3xt4syMenu
