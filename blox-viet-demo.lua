-- Blox Việt Demo | Mã gốc, không tải thư viện bên ngoài.
-- Chạy trong Roblox Studio hoặc sân thử Ngnhuunhan.
-- Thử trong Studio: LocalScript trong StarterPlayer > StarterPlayerScripts.
-- Auto Farm cần máy chủ của map Ngnhuunhan; không có bộ farm Blox Fruits.

local Players = game:GetService("Players")
local Input = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
if not game:GetService("RunService"):IsStudio() then
    local arena = workspace:WaitForChild("Ngnhuunhan", 8)
    if not arena or not ReplicatedStorage:WaitForChild("NgnhuunhanFarm", 8) then
        return nil
    end
end
local player = Players.LocalPlayer
assert(player, "Hãy chạy bản demo ở phía client.")
local playerGui = player:WaitForChild("PlayerGui")
local GUI_NAME = "BloxVietDemo"

-- Đóng menu cũ rồi ghi nhận thông số ban đầu.
local previous = playerGui:FindFirstChild(GUI_NAME)
if previous then
    local closer = previous:FindFirstChild("DongDemo")
    if closer and closer:IsA("BindableFunction") then
        closer:Invoke()
    else
        previous:Destroy()
    end
end

local alive, fast, high, folded = true, false, false, false
local connections, humanoid, saved = {}, nil, nil
local characterVersion = 0
local farmToggle, farmWanted, farmEnabled = nil, false, false
local PANEL_HEIGHT = 392
local SPEED, JUMP_POWER, JUMP_HEIGHT = 32, 75, 14
local colors = {
    background = Color3.fromRGB(20, 24, 35),
    surface = Color3.fromRGB(33, 40, 57),
    accent = Color3.fromRGB(32, 139, 111),
    text = Color3.fromRGB(239, 244, 255),
    muted = Color3.fromRGB(166, 180, 203),
}

local function connect(signal, callback)
    local connection = signal:Connect(callback)
    table.insert(connections, connection)
    return connection
end

local function make(className, properties, parent)
    local object = Instance.new(className)
    for key, value in pairs(properties) do
        object[key] = value
    end
    object.Parent = parent
    return object
end

local function round(object)
    make("UICorner", {CornerRadius = UDim.new(0, 10)}, object)
end

local gui = make("ScreenGui", {
    Name = GUI_NAME, ResetOnSpawn = false, DisplayOrder = 20,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, nil)
local frame = make("Frame", {
    Size = UDim2.fromOffset(324, PANEL_HEIGHT),
    Position = UDim2.new(0.5, -162, 0.5, -PANEL_HEIGHT / 2),
    BackgroundColor3 = colors.background, BorderSizePixel = 0,
}, gui)
round(frame)

local function placeFrame(x, y)
    local screen = gui.AbsoluteSize
    local width = frame.Size.X.Scale * screen.X + frame.Size.X.Offset
    local height = frame.Size.Y.Scale * screen.Y + frame.Size.Y.Offset
    frame.Position = UDim2.fromOffset(
        math.clamp(x, 0, math.max(0, screen.X - width)),
        math.clamp(y, 0, math.max(0, screen.Y - height))
    )
end

local function clampFrame()
    local screen, position = gui.AbsoluteSize, frame.Position
    placeFrame(position.X.Scale * screen.X + position.X.Offset,
        position.Y.Scale * screen.Y + position.Y.Offset)
end

local title = make("TextLabel", {
    Size = UDim2.new(1, -100, 0, 48), Position = UDim2.fromOffset(14, 0),
    BackgroundTransparency = 1, Active = true,
    Text = "BLOX VIỆT • DEMO", TextColor3 = colors.text,
    Font = Enum.Font.GothamBold, TextSize = 16,
    TextXAlignment = Enum.TextXAlignment.Left,
}, frame)

local function button(text, x, y, width, parent)
    local object = make("TextButton", {
        Text = text, Position = UDim2.fromOffset(x, y),
        Size = UDim2.fromOffset(width, 38), BorderSizePixel = 0,
        BackgroundColor3 = colors.surface, TextColor3 = colors.text,
        Font = Enum.Font.GothamMedium, TextSize = 14,
        AutoButtonColor = true,
    }, parent)
    round(object)
    return object
end

local foldButton = button("−", 242, 5, 32, frame)
local closeButton = button("×", 280, 5, 32, frame)
local content = make("Frame", {
    Position = UDim2.fromOffset(14, 55), Size = UDim2.fromOffset(296, 332),
    BackgroundTransparency = 1,
}, frame)
local speedButton = button("", 0, 0, 296, content)
local jumpButton = button("", 0, 46, 296, content)
local farmButton = button("Auto Farm • ĐANG KẾT NỐI", 0, 92, 296, content)
farmButton.AutoButtonColor = false
local resetButton = button("Khôi phục & dừng farm", 0, 138, 296, content)
local status = make("TextLabel", {
    Position = UDim2.fromOffset(0, 184), Size = UDim2.fromOffset(296, 32),
    BackgroundTransparency = 1, Text = "Đang chờ nhân vật…",
    TextColor3 = colors.muted, Font = Enum.Font.Gotham, TextSize = 12,
    TextWrapped = true,
}, content)
local farmStatus = make("TextLabel", {
    Position = UDim2.fromOffset(0, 219), Size = UDim2.fromOffset(296, 32),
    BackgroundTransparency = 1, Text = "Đang tìm máy chủ farm của map Ngnhuunhan…",
    TextColor3 = colors.muted, Font = Enum.Font.Gotham, TextSize = 11, TextWrapped = true,
}, content)
local rewards = make("TextLabel", {
    Position = UDim2.fromOffset(0, 255), Size = UDim2.fromOffset(296, 22),
    BackgroundTransparency = 1, Text = "XP: 0  •  Vàng: 0  •  Hạ: 0",
    TextColor3 = colors.text, Font = Enum.Font.GothamMedium, TextSize = 12,
}, content)
make("TextLabel", {
    Position = UDim2.fromOffset(0, 283), Size = UDim2.fromOffset(296, 42),
    BackgroundTransparency = 1, TextColor3 = colors.muted,
    Text = "Kéo tiêu đề • Nhấn − để thu gọn\nAuto Farm chỉ chạy trong map Ngnhuunhan",
    Font = Enum.Font.Gotham, TextSize = 11, TextWrapped = true,
}, content)

local function drawFarm()
    if not farmToggle then return end
    farmButton.Text = "Auto Farm • " .. (farmWanted and (farmEnabled and "BẬT" or "ĐANG BẬT…") or "TẮT")
    farmButton.BackgroundColor3 = farmWanted and colors.accent or colors.surface
end

local function requestFarm(enabled)
    farmWanted = enabled
    if not enabled then farmEnabled = false end
    if farmToggle then
        local ok = pcall(function() farmToggle:FireServer(enabled) end)
        if not ok then
            farmWanted, farmEnabled = false, false
            farmStatus.Text = "Mất kết nối máy chủ farm. Hãy mở lại menu."
        end
    else
        farmWanted = false
        farmStatus.Text = "Auto Farm cần map Ngnhuunhan đi kèm."
    end
    drawFarm()
end

local function isCounter(value)
    return type(value) == "number" and value == value
        and value >= 0 and value <= 1000000000 and value % 1 == 0
end

task.spawn(function()
    local folder = ReplicatedStorage:WaitForChild("NgnhuunhanFarm", 8)
    if not alive then return end
    local toggle = folder and folder:WaitForChild("Toggle", 3)
    if not alive then return end
    local remoteStatus = folder and folder:WaitForChild("Status", 3)
    if not alive then return end
    if not toggle or not toggle:IsA("RemoteEvent")
        or not remoteStatus or not remoteStatus:IsA("RemoteEvent") then
        farmButton.Text = "Auto Farm • CHỈ MAP DEMO"
        farmStatus.Text = "Mở map Ngnhuunhan để farm NPC và nhận XP/vàng."
        return
    end
    farmToggle = toggle
    farmButton.AutoButtonColor = true
    farmStatus.Text = "Sẵn sàng • Tự tìm NPC, đánh và nhận XP/vàng."
    drawFarm()
    connect(remoteStatus.OnClientEvent, function(data)
        if not alive or type(data) ~= "table" or type(data.enabled) ~= "boolean"
            or not isCounter(data.xp) or not isCounter(data.gold) or not isCounter(data.kills) then return end
        -- Bỏ qua phản hồi bật cũ sau khi người chơi đã bấm dừng.
        if data.enabled and not farmWanted then return end
        farmWanted, farmEnabled = data.enabled, data.enabled
        rewards.Text = string.format("XP: %d  •  Vàng: %d  •  Hạ: %d", data.xp, data.gold, data.kills)
        if type(data.message) == "string" then
            farmStatus.Text = string.sub(data.message, 1, 180)
        elseif data.enabled and type(data.target) == "string" then
            farmStatus.Text = "Đang farm: " .. string.sub(data.target, 1, 90)
        else
            farmStatus.Text = data.enabled and "Đang tìm NPC…" or "Đã dừng Auto Farm."
        end
        drawFarm()
    end)
    -- Đồng bộ số thưởng của phiên hiện tại và bảo đảm trạng thái ban đầu đã dừng.
    requestFarm(false)
end)

-- Chỉ trả lại những giá trị bản demo vẫn đang giữ.
local function restore()
    if not humanoid or not humanoid.Parent or not saved then return end
    if saved.speedApplied and humanoid.WalkSpeed == SPEED then
        humanoid.WalkSpeed = saved.WalkSpeed
    end
    if saved.jumpApplied then
        if humanoid.JumpPower == JUMP_POWER then
            humanoid.JumpPower = saved.JumpPower
        end
        if humanoid.JumpHeight == JUMP_HEIGHT then
            humanoid.JumpHeight = saved.JumpHeight
        end
    end
    saved.speedApplied, saved.jumpApplied = false, false
end

local function apply()
    speedButton.Text = "Chạy nhanh (32) • " .. (fast and "BẬT" or "TẮT")
    jumpButton.Text = "Nhảy cao • " .. (high and "BẬT" or "TẮT")
    speedButton.BackgroundColor3 = fast and colors.accent or colors.surface
    jumpButton.BackgroundColor3 = high and colors.accent or colors.surface
    if not humanoid or not humanoid.Parent or not saved then return end
    if fast then
        if not saved.speedApplied or humanoid.WalkSpeed ~= SPEED then
            saved.WalkSpeed = humanoid.WalkSpeed
        end
        humanoid.WalkSpeed = SPEED
    elseif saved.speedApplied and humanoid.WalkSpeed == SPEED then
        humanoid.WalkSpeed = saved.WalkSpeed
    end
    if high then
        if not saved.jumpApplied or humanoid.JumpPower ~= JUMP_POWER then
            saved.JumpPower = humanoid.JumpPower
        end
        if not saved.jumpApplied or humanoid.JumpHeight ~= JUMP_HEIGHT then
            saved.JumpHeight = humanoid.JumpHeight
        end
        humanoid.JumpPower, humanoid.JumpHeight = JUMP_POWER, JUMP_HEIGHT
    elseif saved.jumpApplied then
        if humanoid.JumpPower == JUMP_POWER then humanoid.JumpPower = saved.JumpPower end
        if humanoid.JumpHeight == JUMP_HEIGHT then humanoid.JumpHeight = saved.JumpHeight end
    end
    saved.speedApplied, saved.jumpApplied = fast, high
end

local function bindCharacter(character)
    characterVersion = characterVersion + 1
    local version = characterVersion
    if farmWanted or farmEnabled then requestFarm(false) end
    restore()
    humanoid, saved = nil, nil
    status.Text = "Đang chờ nhân vật…"
    task.spawn(function()
        local target = character:WaitForChild("Humanoid", 10)
        if not alive or version ~= characterVersion or player.Character ~= character then return end
        if not target or not target:IsA("Humanoid") then
            status.Text = "Chưa tìm thấy Humanoid. Hãy hồi sinh rồi thử lại."
            return
        end
        humanoid = target
        saved = {
            WalkSpeed = target.WalkSpeed, JumpPower = target.JumpPower,
            JumpHeight = target.JumpHeight, speedApplied = false, jumpApplied = false,
        }
        status.Text = "Sẵn sàng • Chọn tính năng để bắt đầu."
        apply()
    end)
end

local function cleanup()
    if not alive then return end
    if farmWanted or farmEnabled then requestFarm(false) end
    alive = false
    characterVersion = characterVersion + 1
    restore()
    for _, connection in ipairs(connections) do connection:Disconnect() end
    gui:Destroy()
end

local closer = make("BindableFunction", {Name = "DongDemo"}, gui)
closer.OnInvoke = cleanup
connect(gui.Destroying, cleanup)
connect(closeButton.Activated, cleanup)
connect(speedButton.Activated, function() fast = not fast; apply() end)
connect(jumpButton.Activated, function() high = not high; apply() end)
connect(farmButton.Activated, function()
    if not farmToggle then
        farmStatus.Text = "Auto Farm chỉ có trong map Ngnhuunhan đi kèm."
        return
    end
    if not farmWanted and (not humanoid or not humanoid.Parent or humanoid.Health <= 0) then
        farmStatus.Text = "Chờ nhân vật hồi sinh rồi bật Auto Farm."
        return
    end
    requestFarm(not farmWanted)
end)
connect(resetButton.Activated, function()
    if farmWanted or farmEnabled then requestFarm(false) end
    fast, high = false, false
    restore()
    apply()
end)
connect(foldButton.Activated, function()
    folded = not folded
    content.Visible = not folded
    frame.Size = UDim2.fromOffset(324, folded and 48 or PANEL_HEIGHT)
    foldButton.Text = folded and "+" or "−"
    clampFrame()
end)

local dragging, dragInput, dragStart, frameStart
connect(title.InputBegan, function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        dragging, dragInput = true, input
        dragStart, frameStart = input.Position, frame.Position
    end
end)
connect(Input.InputChanged, function(input)
    if not dragging then return end
    if input ~= dragInput and not (dragInput.UserInputType == Enum.UserInputType.MouseButton1
        and input.UserInputType == Enum.UserInputType.MouseMovement) then return end
    local delta = input.Position - dragStart
    local screen = gui.AbsoluteSize
    local x = frameStart.X.Scale * screen.X + frameStart.X.Offset + delta.X
    local y = frameStart.Y.Scale * screen.Y + frameStart.Y.Offset + delta.Y
    placeFrame(x, y)
end)
connect(Input.InputEnded, function(input)
    if input == dragInput then dragging, dragInput = false, nil end
end)
connect(player.CharacterAdded, bindCharacter)
gui.Parent = playerGui
clampFrame()
apply()
if player.Character then bindCharacter(player.Character) end

return {Close = cleanup}
