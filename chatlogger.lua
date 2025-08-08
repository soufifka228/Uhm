local Players = game:GetService("Players")
local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

-- Create GUI
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "ChatLogger"
ScreenGui.Parent = PlayerGui

local Frame = Instance.new("Frame")
Frame.Size = UDim2.new(0, 360, 0, 320)
Frame.Position = UDim2.new(0.7, 0, 0.1, 0)
Frame.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
Frame.BorderSizePixel = 0
Frame.Parent = ScreenGui
Frame.Active = true
Frame.Draggable = true

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 35)
Title.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
Title.BorderSizePixel = 0
Title.Text = "Chat Logger"
Title.TextColor3 = Color3.fromRGB(220, 220, 220)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 20
Title.Parent = Frame

local Separator = Instance.new("Frame")
Separator.Size = UDim2.new(1, 0, 0, 2)
Separator.Position = UDim2.new(0, 0, 0, 35)
Separator.BackgroundColor3 = Color3.fromRGB(70, 70, 70)
Separator.BorderSizePixel = 0
Separator.Parent = Frame

local ScrollingFrame = Instance.new("ScrollingFrame")
ScrollingFrame.Size = UDim2.new(1, -20, 1, -95)
ScrollingFrame.Position = UDim2.new(0, 10, 0, 45)
ScrollingFrame.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
ScrollingFrame.BorderSizePixel = 0
ScrollingFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
ScrollingFrame.ScrollBarThickness = 8
ScrollingFrame.Parent = Frame

local UIListLayout = Instance.new("UIListLayout")
UIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
UIListLayout.Padding = UDim.new(0, 4)
UIListLayout.Parent = ScrollingFrame

-- Buttons container
local ButtonsFrame = Instance.new("Frame")
ButtonsFrame.Size = UDim2.new(1, -20, 0, 40)
ButtonsFrame.Position = UDim2.new(0, 10, 1, -45)
ButtonsFrame.BackgroundTransparency = 1
ButtonsFrame.Parent = Frame

local function createButton(text, position)
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(0.3, 0, 1, 0)
    button.Position = UDim2.new(position, 0, 0, 0)
    button.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
    button.BorderSizePixel = 0
    button.TextColor3 = Color3.fromRGB(230, 230, 230)
    button.Font = Enum.Font.Gotham
    button.TextSize = 15
    button.Text = text
    button.AutoButtonColor = true
    button.Parent = ButtonsFrame

    button.MouseEnter:Connect(function()
        button.BackgroundColor3 = Color3.fromRGB(90, 90, 90)
    end)
    button.MouseLeave:Connect(function()
        button.BackgroundColor3 = Color3.fromRGB(60, 60, 60)
    end)
    
    return button
end

local toggleLogBtn = createButton("Toggle Log", 0)
local clearBtn = createButton("Clear", 0.35)
local saveBtn = createButton("Save to File", 0.7)

local logging = true

local function addLogMessage(message)
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, 0, 0, 22)
    label.BackgroundTransparency = 1
    label.TextColor3 = Color3.fromRGB(230, 230, 230)
    label.Font = Enum.Font.Gotham
    label.TextSize = 14
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Text = message
    label.Parent = ScrollingFrame

    wait()
    ScrollingFrame.CanvasSize = UDim2.new(0, 0, 0, UIListLayout.AbsoluteContentSize.Y)
    ScrollingFrame.CanvasPosition = Vector2.new(0, ScrollingFrame.CanvasSize.Y.Offset)
end

local function onPlayerChatted(player, message)
    if logging then
        local formatted = "[" .. player.Name .. "]: " .. message
        addLogMessage(formatted)
    end
end

for _, player in pairs(Players:GetPlayers()) do
    player.Chatted:Connect(function(msg)
        onPlayerChatted(player, msg)
    end)
end

Players.PlayerAdded:Connect(function(player)
    player.Chatted:Connect(function(msg)
        onPlayerChatted(player, msg)
    end)
end)

toggleLogBtn.MouseButton1Click:Connect(function()
    logging = not logging
    addLogMessage(logging and "Log enabled." or "Log disabled.")
end)

clearBtn.MouseButton1Click:Connect(function()
    for _, child in pairs(ScrollingFrame:GetChildren()) do
        if child:IsA("TextLabel") then
            child:Destroy()
        end
    end
end)

saveBtn.MouseButton1Click:Connect(function()
    -- Собираем весь текст из логов
    local allText = ""
    for _, label in pairs(ScrollingFrame:GetChildren()) do
        if label:IsA("TextLabel") then
            allText = allText .. label.Text .. "\n"
        end
    end

    -- Сохраняем в файл (требуется эксплойт с writefile)
    if writefile then
        writefile("chat_log.txt", allText)
        
        -- Добавляем нотификацию в UI
        local notif = Instance.new("TextLabel")
        notif.Size = UDim2.new(1, 0, 0, 25)
        notif.Position = UDim2.new(0, 0, 1, -25)
        notif.BackgroundColor3 = Color3.fromRGB(50, 120, 50)
        notif.TextColor3 = Color3.fromRGB(230, 230, 230)
        notif.Font = Enum.Font.GothamBold
        notif.TextSize = 16
        notif.Text = "Chat log saved to executor workspace as chat_log.txt"
        notif.Parent = Frame

        -- Через 3 секунды удаляем нотификацию
        delay(3, function()
            notif:Destroy()
        end)
    else
        addLogMessage("Saving not supported by your executor!")
    end
end)
