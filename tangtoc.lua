-- Tăng tốc: script nhỏ chạy riêng, chỉ chỉnh tốc độ đi bộ. Mỗi lần chạy đều bắt đầu ở trạng thái TẮT.
-- Bấm X để gỡ hẳn, nhân vật trở về tốc độ của game.
local MIN, MAX, STEP = 20, 90, 5
local FILE = "atlas_tangtoc.txt"

if _G.AtlasTangToc then pcall(_G.AtlasTangToc) end -- đang chạy bản cũ thì gỡ trước

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local player = Players.LocalPlayer

local speed, on, alive = 45, false, true
pcall(function()
	if isfile and isfile(FILE) then speed = math.clamp(math.floor(tonumber(readfile(FILE)) or speed), MIN, MAX) end
end)
local function save()
	pcall(function() if writefile then writefile(FILE, tostring(speed)) end end)
end

-- ===== phần tốc độ =====
local current, gameSpeed, lastSet = nil, nil, nil -- nhân vật đang chỉnh, tốc độ game đặt, tốc độ mình đặt
local function getHumanoid()
	local character = player.Character
	return character and character:FindFirstChildOfClass("Humanoid")
end
local function restore()
	if current and lastSet and gameSpeed then
		pcall(function() if current.WalkSpeed == lastSet then current.WalkSpeed = gameSpeed end end)
	end
	lastSet = nil
end
local function step()
	local humanoid = getHumanoid()
	if humanoid ~= current then current, gameSpeed, lastSet = humanoid, nil, nil end -- vừa hồi sinh
	if not humanoid or humanoid.Health <= 0 then return end
	local now = humanoid.WalkSpeed
	if now ~= lastSet then gameSpeed = now end -- game vừa đổi (buff, đồ mới...)
	if not on then return end
	if gameSpeed <= 0 then return end -- game đang bắt đứng yên thì để yên
	local want = math.max(speed, gameSpeed) -- buff của game nhanh hơn thì giữ của game
	if now ~= want then humanoid.WalkSpeed = want end
	lastSet = want > gameSpeed and want or nil
end

-- ===== bảng điều khiển =====
local INK, CARD, LINE = Color3.fromRGB(28, 21, 14), Color3.fromRGB(46, 35, 23), Color3.fromRGB(94, 71, 41)
local HONEY, TEXT, DIM = Color3.fromRGB(247, 178, 45), Color3.fromRGB(255, 243, 220), Color3.fromRGB(196, 172, 134)
local FULL, SMALL = 200, 44

local function make(class, props, parent)
	local object = Instance.new(class)
	for key, value in pairs(props) do object[key] = value end
	object.Parent = parent
	return object
end
local function round(object, radius)
	make("UICorner", { CornerRadius = UDim.new(0, radius) }, object)
	return object
end

local gui = make("ScreenGui", { Name = "AtlasTangToc", ResetOnSpawn = false, DisplayOrder = 50 }, nil)
local placed = pcall(function() gui.Parent = gethui and gethui() or game:GetService("CoreGui") end)
if not placed or not gui.Parent then gui.Parent = player:WaitForChild("PlayerGui") end

local panel = round(make("Frame", { Name = "Panel", BackgroundColor3 = INK, BorderSizePixel = 0, ClipsDescendants = true, Active = true,
	Position = UDim2.new(0, 16, 0.5, -FULL / 2), Size = UDim2.new(0, 236, 0, FULL) }, gui), 14)
local edge = make("UIStroke", { Color = LINE, Thickness = 1.5 }, panel)
local function label(text, size, color, x, y, w, h, align)
	return make("TextLabel", { BackgroundTransparency = 1, Font = Enum.Font.GothamBold, Text = text, TextSize = size, TextColor3 = color,
		TextXAlignment = align or Enum.TextXAlignment.Left, Position = UDim2.new(0, x, 0, y), Size = UDim2.new(0, w, 0, h) }, panel)
end
local function button(text, x, y, w, h, size)
	return round(make("TextButton", { BackgroundColor3 = CARD, BorderSizePixel = 0, AutoButtonColor = true, Font = Enum.Font.GothamBold, Text = text,
		TextSize = size, TextColor3 = TEXT, Position = UDim2.new(0, x, 0, y), Size = UDim2.new(0, w, 0, h) }, panel), 10)
end

local title = label("Tăng tốc", 16, TEXT, 14, 0, 110, SMALL)
local foldButton = button("–", 156, 6, 32, 32, 18)
local closeButton = button("X", 194, 6, 32, 32, 14)
local minus = button("–", 14, 50, 44, 44, 24)
local plus = button("+", 178, 50, 44, 44, 24)
local number = label("", 34, HONEY, 62, 50, 112, 44, Enum.TextXAlignment.Center)
local touch = make("TextButton", { BackgroundTransparency = 1, Text = "", AutoButtonColor = false, Position = UDim2.new(0, 14, 0, 98), Size = UDim2.new(0, 208, 0, 24) }, panel)
local track = round(make("Frame", { BackgroundColor3 = CARD, BorderSizePixel = 0, Active = false, Position = UDim2.new(0, 0, 0.5, -3), Size = UDim2.new(1, 0, 0, 6) }, touch), 3)
local fill = round(make("Frame", { BackgroundColor3 = HONEY, BorderSizePixel = 0, Active = false, Size = UDim2.new(0, 0, 1, 0) }, track), 3)
local info = label("", 13, DIM, 14, 122, 208, 24, Enum.TextXAlignment.Center)
local toggle = button("", 14, 150, 208, 38, 15)

local function paint()
	number.Text = tostring(speed)
	fill.Size = UDim2.new((speed - MIN) / (MAX - MIN), 0, 1, 0)
	toggle.Text = on and "Đang bật, bấm để tắt" or "Bật tăng tốc"
	toggle.BackgroundColor3 = on and HONEY or CARD
	toggle.TextColor3 = on and INK or TEXT
	title.Text = on and "Tăng tốc: " .. speed or "Tăng tốc"
	title.TextColor3 = on and HONEY or TEXT
	edge.Color = on and HONEY or LINE
end
local function setSpeed(value, keep)
	speed = math.clamp(math.floor(value + 0.5), MIN, MAX)
	paint()
	if not keep then save() end
end

local links = {}
local function link(signal, callback) table.insert(links, signal:Connect(callback)) end
local function isPress(input) return input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch end
local function isMove(input) return input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch end

link(minus.MouseButton1Click, function() setSpeed(speed - STEP) end)
link(plus.MouseButton1Click, function() setSpeed(speed + STEP) end)
link(toggle.MouseButton1Click, function()
	on = not on
	if not on then
		restore()
	elseif gameSpeed and speed <= gameSpeed then
		setSpeed(gameSpeed + 15, true) -- acc đã nhanh bằng số đang chọn thì tự nâng lên, nếu không bật cũng như không
	end
	paint()
end)
local folded = false
link(foldButton.MouseButton1Click, function()
	folded = not folded
	foldButton.Text = folded and "+" or "–"
	panel.Size = UDim2.new(0, 236, 0, folded and SMALL or FULL)
end)

local sliding, dragFrom, panelFrom = false, nil, nil
local function slideTo(x)
	setSpeed(MIN + (MAX - MIN) * math.clamp((x - track.AbsolutePosition.X) / math.max(1, track.AbsoluteSize.X), 0, 1), true)
end
link(touch.InputBegan, function(input)
	if isPress(input) then sliding = true slideTo(input.Position.X) end
end)
link(panel.InputBegan, function(input)
	if isPress(input) and not sliding then dragFrom, panelFrom = input.Position, panel.Position end
end)
link(UserInputService.InputChanged, function(input)
	if not isMove(input) then return end
	if sliding then
		slideTo(input.Position.X)
	elseif dragFrom then
		panel.Position = UDim2.new(panelFrom.X.Scale, panelFrom.X.Offset + input.Position.X - dragFrom.X, panelFrom.Y.Scale, panelFrom.Y.Offset + input.Position.Y - dragFrom.Y)
	end
end)
link(UserInputService.InputEnded, function(input)
	if not isPress(input) then return end
	if sliding then save() end
	sliding, dragFrom = false, nil
end)

local function remove()
	if not alive then return end
	alive, on = false, false
	restore()
	for _, connection in ipairs(links) do pcall(function() connection:Disconnect() end) end
	gui:Destroy()
	if _G.AtlasTangToc == remove then _G.AtlasTangToc = nil end
end
link(closeButton.MouseButton1Click, remove)
_G.AtlasTangToc = remove

-- Game có thể đặt lại tốc độ liên tục, nên đặt ở mọi khung hình, ngay trước lúc game tính di chuyển
local problem = nil
local function guarded()
	local ok, err = pcall(step)
	problem = not ok and tostring(err) or nil
end
link(RunService.PreSimulation, guarded)
link(RunService.Heartbeat, guarded)

local function status()
	if problem then return "Lỗi: " .. problem end
	if not current or not gameSpeed then return "Đang chờ nhân vật" end
	local root = current.Parent and current.Parent:FindFirstChild("HumanoidRootPart")
	local v = root and root.AssemblyLinearVelocity
	local real = v and math.floor(math.sqrt(v.X * v.X + v.Z * v.Z) + 0.5) or 0
	return "Đang chạy: " .. real .. "   Game cho: " .. math.floor(gameSpeed + 0.5)
end

paint()
task.spawn(function()
	while alive do
		local ok, text = pcall(status)
		info.Text = ok and text or "Lỗi: " .. tostring(text)
		task.wait(0.25)
	end
end)
