-- made by: _zxmisaxz_
-- Rivals loader | Panda key only (no VSS) | auto-rejoin

local SERVICE_ID = "zxscriptsrivals"
local GETKEY_URL = "https://ads.pandauth.com/getkey/zxscriptsrivals"
local DISCORD_URL = "https://discord.gg/RGW7N2txgN"
local SCRIPT_URL = "https://raw.githubusercontent.com/damnxz-max/rivals-script/refs/heads/main/Rivals.lua"
local LOADER_URL = "https://raw.githubusercontent.com/damnxz-max/rivals-script/refs/heads/main/loader.lua"
local KEY_FILE = "RivalsKey.txt"

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")
local LP = Players.LocalPlayer
if not LP then
	pcall(function() LP = Players.PlayerAdded:Wait() end)
end

local function notify(t)
	pcall(function()
		game:GetService("StarterGui"):SetCore("SendNotification", {
			Title = "Rivals",
			Text = tostring(t),
			Duration = 4,
		})
	end)
end

local function readKey()
	if isfile and isfile(KEY_FILE) then
		local ok, data = pcall(readfile, KEY_FILE)
		if ok and type(data) == "string" then
			data = data:gsub("%s+", "")
			if #data > 0 then return data end
		end
	end
	return nil
end

local function saveKey(k)
	if writefile and type(k) == "string" and #k > 0 then
		pcall(writefile, KEY_FILE, k)
	end
end

local function clearKey()
	if isfile and isfile(KEY_FILE) and delfile then
		pcall(delfile, KEY_FILE)
	end
end

local Pelinda
local okLib, errLib = pcall(function()
	Pelinda = loadstring(game:HttpGet("https://api.pandauth.com/lib/external/v3.lua"))()
end)
if not okLib or not Pelinda then
	warn("[Rivals] Panda lib failed: " .. tostring(errLib))
	notify("Auth lib failed")
	return
end

local function validate(key)
	if not key or key == "" then return false, "empty" end
	local result
	local ok, err = pcall(function()
		result = Pelinda.Init({
			Service = SERVICE_ID,
			Key = key,
			SilentMode = true,
		})
	end)
	if not ok then return false, tostring(err) end
	if result == "validated!!" then return true, result end
	return false, tostring(result or "invalid")
end

local function queueLoader()
	local q = queue_on_teleport or (syn and syn.queue_on_teleport) or (fluxus and fluxus.queue_on_teleport)
	if not q then return end
	pcall(q, 'loadstring(game:HttpGet("' .. LOADER_URL .. '"))()')
end

local function runScript()
	queueLoader()
	local src
	local ok, err = pcall(function()
		src = game:HttpGet(SCRIPT_URL)
	end)
	if not ok or not src or #src < 50 then
		notify("Script download failed")
		warn("[Rivals] HttpGet script: " .. tostring(err))
		return
	end
	local ok2, err2 = pcall(function()
		loadstring(src)()
	end)
	if not ok2 then
		notify("Script error")
		warn("[Rivals] loadstring: " .. tostring(err2))
	end
end

local saved = readKey()
if saved then
	local ok = select(1, validate(saved))
	if ok then
		notify("Key OK")
		runScript()
		return
	else
		clearKey()
	end
end

local function parentGui(sg)
	local ok, h = pcall(function() return gethui and gethui() end)
	if ok and typeof(h) == "Instance" then sg.Parent = h return end
	pcall(function() sg.Parent = CoreGui end)
	if not sg.Parent and LP then
		sg.Parent = LP:FindFirstChildOfClass("PlayerGui") or LP:WaitForChild("PlayerGui", 5)
	end
end

local gui = Instance.new("ScreenGui")
gui.Name = "RivalsKeyUI"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.DisplayOrder = 999
parentGui(gui)

local frame = Instance.new("Frame")
frame.Size = UDim2.fromOffset(340, 250)
frame.Position = UDim2.new(0.5, -170, 0.5, -125)
frame.BackgroundColor3 = Color3.fromRGB(18, 18, 24)
frame.BorderSizePixel = 0
frame.Parent = gui
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 12)
local stroke = Instance.new("UIStroke", frame)
stroke.Color = Color3.fromRGB(145, 100, 255)
stroke.Thickness = 1
stroke.Transparency = 0.4

local title = Instance.new("TextLabel")
title.BackgroundTransparency = 1
title.Size = UDim2.new(1, -20, 0, 28)
title.Position = UDim2.fromOffset(12, 10)
title.Font = Enum.Font.GothamBold
title.TextSize = 16
title.TextColor3 = Color3.fromRGB(245, 245, 250)
title.TextXAlignment = Enum.TextXAlignment.Left
title.Text = "Rivals  ·  Key"
title.Parent = frame

local sub = Instance.new("TextLabel")
sub.BackgroundTransparency = 1
sub.Size = UDim2.new(1, -20, 0, 16)
sub.Position = UDim2.fromOffset(12, 34)
sub.Font = Enum.Font.Gotham
sub.TextSize = 11
sub.TextColor3 = Color3.fromRGB(140, 140, 155)
sub.TextXAlignment = Enum.TextXAlignment.Left
sub.Text = "made by: _zxmisaxz_"
sub.Parent = frame

local box = Instance.new("TextBox")
box.Size = UDim2.new(1, -24, 0, 36)
box.Position = UDim2.fromOffset(12, 60)
box.BackgroundColor3 = Color3.fromRGB(28, 28, 36)
box.BorderSizePixel = 0
box.Font = Enum.Font.Gotham
box.TextSize = 13
box.TextColor3 = Color3.fromRGB(245, 245, 250)
box.PlaceholderText = "PANDA-XXXX-XXXX-XXXX"
box.PlaceholderColor3 = Color3.fromRGB(100, 100, 115)
box.Text = ""
box.ClearTextOnFocus = false
box.Parent = frame
Instance.new("UICorner", box).CornerRadius = UDim.new(0, 8)

local status = Instance.new("TextLabel")
status.BackgroundTransparency = 1
status.Size = UDim2.new(1, -24, 0, 18)
status.Position = UDim2.fromOffset(12, 102)
status.Font = Enum.Font.Gotham
status.TextSize = 11
status.TextColor3 = Color3.fromRGB(160, 160, 175)
status.TextXAlignment = Enum.TextXAlignment.Left
status.Text = ""
status.Parent = frame

local function mkBtn(text, x, color)
	local b = Instance.new("TextButton")
	b.Size = UDim2.fromOffset(150, 34)
	b.Position = UDim2.fromOffset(x, 130)
	b.BackgroundColor3 = color
	b.BorderSizePixel = 0
	b.Font = Enum.Font.GothamMedium
	b.TextSize = 13
	b.TextColor3 = Color3.new(1, 1, 1)
	b.Text = text
	b.AutoButtonColor = false
	b.Parent = frame
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 8)
	return b
end

local submit = mkBtn("Submit", 12, Color3.fromRGB(145, 100, 255))
local getKey = mkBtn("Get Key", 178, Color3.fromRGB(40, 40, 52))

local discord = Instance.new("TextButton")
discord.Size = UDim2.new(1, -24, 0, 32)
discord.Position = UDim2.fromOffset(12, 172)
discord.BackgroundColor3 = Color3.fromRGB(88, 101, 242)
discord.BorderSizePixel = 0
discord.Font = Enum.Font.GothamMedium
discord.TextSize = 13
discord.TextColor3 = Color3.new(1, 1, 1)
discord.Text = "Join Discord"
discord.AutoButtonColor = false
discord.Parent = frame
Instance.new("UICorner", discord).CornerRadius = UDim.new(0, 8)

discord.MouseButton1Click:Connect(function()
	if setclipboard then
		pcall(setclipboard, DISCORD_URL)
		status.Text = "Discord link copied"
		status.TextColor3 = Color3.fromRGB(120, 180, 255)
	else
		status.Text = DISCORD_URL
		status.TextColor3 = Color3.fromRGB(120, 180, 255)
	end
end)

local busy = false
submit.MouseButton1Click:Connect(function()
	if busy then return end
	busy = true
	status.Text = "Validating..."
	status.TextColor3 = Color3.fromRGB(160, 160, 175)
	local key = (box.Text or ""):gsub("%s+", "")
	task.spawn(function()
		local ok, reason = validate(key)
		if ok then
			saveKey(key)
			status.Text = "OK — loading..."
			status.TextColor3 = Color3.fromRGB(80, 220, 120)
			task.wait(0.25)
			gui:Destroy()
			runScript()
		else
			status.Text = "Invalid / expired key"
			status.TextColor3 = Color3.fromRGB(255, 90, 90)
			busy = false
		end
	end)
end)

getKey.MouseButton1Click:Connect(function()
	local link = GETKEY_URL
	pcall(function()
		if Pelinda.GetKeyLink then
			local l = Pelinda.GetKeyLink({ Service = SERVICE_ID })
			if type(l) == "string" and #l > 5 then link = l end
		end
	end)
	if setclipboard then
		pcall(setclipboard, link)
		status.Text = "GetKey copied to clipboard"
	else
		status.Text = link
	end
	status.TextColor3 = Color3.fromRGB(120, 180, 255)
	pcall(function()
		if request then
			request({ Url = link, Method = "GET" })
		end
	end)
end)

do
	local dragging, start, pos0, inp
	frame.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			start = input.Position
			pos0 = frame.Position
			inp = input
		end
	end)
	frame.InputEnded:Connect(function(input)
		if input == inp then dragging = false end
	end)
	UIS.InputChanged:Connect(function(input)
		if dragging and input == inp then
			local d = input.Position - start
			frame.Position = UDim2.new(pos0.X.Scale, pos0.X.Offset + d.X, pos0.Y.Scale, pos0.Y.Offset + d.Y)
		end
	end)
end
