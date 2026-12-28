--------------------------- SERVICES ---------------------------
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local LocalPlayer = Players.LocalPlayer

--------------------------- SETTINGS ---------------------------
local MAX_SLOTS = 50
local currentSlot = 1
local currentPage = "TP"
local autoReturnEnabled = false
local autoReturnOnDeath = false
local autoReturnTime = 10
local isMinimized = false
local guiTransparency = 0
local nearOnly = false
local NEAR_DISTANCE = 80
local NEAR_CHECK_INTERVAL = 0.15

local CACHE_DIR = "GhostPositionSaver_Cache"
local CACHE_FILE = string.format("%s/place_%d.json", CACHE_DIR, game.PlaceId)
local hasFileApi = (type(writefile) == "function")
	and (type(readfile) == "function")
	and (type(isfile) == "function")

local savedPositions = {}
local slotNames = {}
local worldMarkers = {}
local pathData = {}
local autoCycleIndex = 1
local lastReturn = os.clock()

local isRecording = false
local isPlaying = false
local isLooping = false
local recordConnection = nil
local playThread = nil
local lastSample = 0
local MIN_POINT_DIST = 1.5

for i = 1, MAX_SLOTS do
	slotNames[i] = "Slot " .. i
end

--------------------------- CACHE HELPERS ---------------------------
local function cframeToArray(cf)
	return { cf:GetComponents() }
end

local function arrayToCFrame(t)
	if type(t) == "table" and #t >= 12 then
		return CFrame.new(table.unpack(t, 1, 12))
	end
	return nil
end

local function saveCache()
	if not hasFileApi then return false end
	local ok = pcall(function()
		if type(makefolder) == "function" and (type(isfolder) ~= "function" or not isfolder(CACHE_DIR)) then
			makefolder(CACHE_DIR)
		end

		local posExport = {}
		local namesExport = {}
		for i = 1, MAX_SLOTS do
			if savedPositions[i] then
				posExport[tostring(i)] = cframeToArray(savedPositions[i])
			end
			if slotNames[i] and slotNames[i] ~= ("Slot " .. i) then
				namesExport[tostring(i)] = slotNames[i]
			end
		end

		local payload = HttpService:JSONEncode({
			placeId = game.PlaceId,
			positions = posExport,
			names = namesExport,
		})
		writefile(CACHE_FILE, payload)
	end)
	return ok
end

local function clearCacheFile()
	if not hasFileApi then return end
	pcall(function()
		if isfile(CACHE_FILE) then
			if type(delfile) == "function" then
				delfile(CACHE_FILE)
			else
				writefile(CACHE_FILE, HttpService:JSONEncode({
					placeId = game.PlaceId,
					positions = {},
					names = {},
				}))
			end
		end
	end)
end

local function loadCache()
	if not hasFileApi then return false end
	local ok, decoded = pcall(function()
		if not isfile(CACHE_FILE) then return nil end
		local raw = readfile(CACHE_FILE)
		return HttpService:JSONDecode(raw)
	end)
	if not ok or type(decoded) ~= "table" then return false end

	if type(decoded.names) == "table" then
		for k, v in pairs(decoded.names) do
			local idx = tonumber(k)
			if idx and idx >= 1 and idx <= MAX_SLOTS and type(v) == "string" and v ~= "" then
				slotNames[idx] = v
			end
		end
	end

	if type(decoded.positions) == "table" then
		for k, t in pairs(decoded.positions) do
			local idx = tonumber(k)
			local cf = arrayToCFrame(t)
			if idx and idx >= 1 and idx <= MAX_SLOTS and cf then
				savedPositions[idx] = cf
			end
		end
	end
	return true
end

--------------------------- GUI ---------------------------
local gui = Instance.new("ScreenGui")
gui.Name = "GhostPositionSaver"
gui.ResetOnSpawn = false
gui.Parent = game:GetService("CoreGui")

local main = Instance.new("Frame")
main.Size = UDim2.new(0, 230, 0, 360)
main.Position = UDim2.new(0, 20, 0, 70)
main.BackgroundColor3 = Color3.fromRGB(18, 18, 22)
main.BorderSizePixel = 0
main.Active = true
main.Draggable = true
main.Parent = gui
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 10)

local pageBtn = Instance.new("TextButton")
pageBtn.Size = UDim2.new(0, 48, 0, 24)
pageBtn.Position = UDim2.new(0, 6, 0, 5)
pageBtn.Text = "TP"
pageBtn.BackgroundColor3 = Color3.fromRGB(70, 60, 120)
pageBtn.TextColor3 = Color3.new(1, 1, 1)
pageBtn.Font = Enum.Font.GothamBold
pageBtn.TextSize = 12
pageBtn.Parent = main
Instance.new("UICorner", pageBtn).CornerRadius = UDim.new(0, 5)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -120, 0, 26)
title.Position = UDim2.new(0, 58, 0, 4)
title.BackgroundTransparency = 1
title.Text = "👻 Position Saver"
title.TextColor3 = Color3.fromRGB(230, 230, 230)
title.TextSize = 13
title.Font = Enum.Font.GothamBold
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = main

local minBtn = Instance.new("TextButton")
minBtn.Size = UDim2.new(0, 24, 0, 24)
minBtn.Position = UDim2.new(1, -54, 0, 4)
minBtn.Text = "👻"
minBtn.BackgroundColor3 = Color3.fromRGB(45, 45, 55)
minBtn.TextColor3 = Color3.new(1, 1, 1)
minBtn.Font = Enum.Font.GothamBold
minBtn.TextSize = 13
minBtn.Parent = main
Instance.new("UICorner", minBtn).CornerRadius = UDim.new(0, 5)

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 24, 0, 24)
closeBtn.Position = UDim2.new(1, -26, 0, 4)
closeBtn.Text = "X"
closeBtn.BackgroundColor3 = Color3.fromRGB(160, 40, 40)
closeBtn.TextColor3 = Color3.new(1, 1, 1)
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 12
closeBtn.Parent = main
Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 5)

local scroll = Instance.new("ScrollingFrame")
scroll.Size = UDim2.new(1, -8, 1, -38)
scroll.Position = UDim2.new(0, 4, 0, 34)
scroll.BackgroundTransparency = 1
scroll.BorderSizePixel = 0
scroll.ScrollBarThickness = 4
scroll.ScrollBarImageColor3 = Color3.fromRGB(100, 100, 120)
scroll.CanvasSize = UDim2.new(0, 0, 0, 495)
scroll.Parent = main

local pageTP = Instance.new("Frame")
pageTP.Size = UDim2.new(1, -8, 0, 495)
pageTP.BackgroundTransparency = 1
pageTP.Parent = scroll

local pageWalk = Instance.new("Frame")
pageWalk.Size = UDim2.new(1, -8, 0, 355)
pageWalk.BackgroundTransparency = 1
pageWalk.Visible = false
pageWalk.Parent = scroll

--------------------------- TP PAGE ---------------------------
local slotLabel = Instance.new("TextLabel")
slotLabel.Size = UDim2.new(1, -12, 0, 20)
slotLabel.Position = UDim2.new(0, 6, 0, 4)
slotLabel.BackgroundTransparency = 1
slotLabel.Text = "Slot 1"
slotLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
slotLabel.TextSize = 13
slotLabel.Font = Enum.Font.GothamBold
slotLabel.TextXAlignment = Enum.TextXAlignment.Left
slotLabel.Parent = pageTP

local autoPoolLabel = Instance.new("TextLabel")
autoPoolLabel.Size = UDim2.new(1, -12, 0, 16)
autoPoolLabel.Position = UDim2.new(0, 6, 0, 22)
autoPoolLabel.BackgroundTransparency = 1
autoPoolLabel.Text = "Auto Pool : 0 saved renamed slots"
autoPoolLabel.TextColor3 = Color3.fromRGB(145, 145, 165)
autoPoolLabel.TextSize = 10
autoPoolLabel.Font = Enum.Font.Gotham
autoPoolLabel.TextXAlignment = Enum.TextXAlignment.Left
autoPoolLabel.Parent = pageTP

local slotMinus = Instance.new("TextButton")
slotMinus.Size = UDim2.new(0, 100, 0, 28)
slotMinus.Position = UDim2.new(0, 6, 0, 42)
slotMinus.Text = "◀ Slot"
slotMinus.BackgroundColor3 = Color3.fromRGB(40, 40, 48)
slotMinus.TextColor3 = Color3.new(1, 1, 1)
slotMinus.Font = Enum.Font.Gotham
slotMinus.TextSize = 12
slotMinus.Parent = pageTP
Instance.new("UICorner", slotMinus).CornerRadius = UDim.new(0, 6)

local slotPlus = Instance.new("TextButton")
slotPlus.Size = UDim2.new(0, 100, 0, 28)
slotPlus.Position = UDim2.new(0, 114, 0, 42)
slotPlus.Text = "Slot ▶"
slotPlus.BackgroundColor3 = Color3.fromRGB(40, 40, 48)
slotPlus.TextColor3 = Color3.new(1, 1, 1)
slotPlus.Font = Enum.Font.Gotham
slotPlus.TextSize = 12
slotPlus.Parent = pageTP
Instance.new("UICorner", slotPlus).CornerRadius = UDim.new(0, 6)

local renameBox = Instance.new("TextBox")
renameBox.Size = UDim2.new(0, 104, 0, 28)
renameBox.Position = UDim2.new(0, 6, 0, 80)
renameBox.PlaceholderText = "Name..."
renameBox.Text = ""
renameBox.BackgroundColor3 = Color3.fromRGB(35, 35, 42)
renameBox.TextColor3 = Color3.new(1, 1, 1)
renameBox.Font = Enum.Font.Gotham
renameBox.TextSize = 12
renameBox.ClearTextOnFocus = false
renameBox.Parent = pageTP
Instance.new("UICorner", renameBox).CornerRadius = UDim.new(0, 6)

local renameBtn = Instance.new("TextButton")
renameBtn.Size = UDim2.new(0, 52, 0, 28)
renameBtn.Position = UDim2.new(0, 114, 0, 80)
renameBtn.Text = "Rename"
renameBtn.BackgroundColor3 = Color3.fromRGB(90, 70, 160)
renameBtn.TextColor3 = Color3.new(1, 1, 1)
renameBtn.Font = Enum.Font.GothamBold
renameBtn.TextSize = 11
renameBtn.Parent = pageTP
Instance.new("UICorner", renameBtn).CornerRadius = UDim.new(0, 6)

local clearOneBtn = Instance.new("TextButton")
clearOneBtn.Size = UDim2.new(0, 44, 0, 28)
clearOneBtn.Position = UDim2.new(0, 170, 0, 80)
clearOneBtn.Text = "Del TP"
clearOneBtn.BackgroundColor3 = Color3.fromRGB(120, 50, 50)
clearOneBtn.TextColor3 = Color3.new(1, 1, 1)
clearOneBtn.Font = Enum.Font.GothamBold
clearOneBtn.TextSize = 10
clearOneBtn.Parent = pageTP
Instance.new("UICorner", clearOneBtn).CornerRadius = UDim.new(0, 6)

local saveBtn = Instance.new("TextButton")
saveBtn.Size = UDim2.new(0, 100, 0, 32)
saveBtn.Position = UDim2.new(0, 6, 0, 118)
saveBtn.Text = "Save"
saveBtn.BackgroundColor3 = Color3.fromRGB(35, 110, 190)
saveBtn.TextColor3 = Color3.new(1, 1, 1)
saveBtn.Font = Enum.Font.GothamBold
saveBtn.TextSize = 13
saveBtn.Parent = pageTP
Instance.new("UICorner", saveBtn).CornerRadius = UDim.new(0, 6)

local returnBtn = Instance.new("TextButton")
returnBtn.Size = UDim2.new(0, 100, 0, 32)
returnBtn.Position = UDim2.new(0, 114, 0, 118)
returnBtn.Text = "TP Now"
returnBtn.BackgroundColor3 = Color3.fromRGB(35, 140, 70)
returnBtn.TextColor3 = Color3.new(1, 1, 1)
returnBtn.Font = Enum.Font.GothamBold
returnBtn.TextSize = 13
returnBtn.Parent = pageTP
Instance.new("UICorner", returnBtn).CornerRadius = UDim.new(0, 6)

local autoToggle = Instance.new("TextButton")
autoToggle.Size = UDim2.new(0, 100, 0, 36)
autoToggle.Position = UDim2.new(0, 6, 0, 162)
autoToggle.Text = "Auto Cycle\nOFF"
autoToggle.BackgroundColor3 = Color3.fromRGB(140, 40, 40)
autoToggle.TextColor3 = Color3.new(1, 1, 1)
autoToggle.Font = Enum.Font.GothamBold
autoToggle.TextSize = 11
autoToggle.Parent = pageTP
Instance.new("UICorner", autoToggle).CornerRadius = UDim.new(0, 6)

local deathToggle = Instance.new("TextButton")
deathToggle.Size = UDim2.new(0, 100, 0, 36)
deathToggle.Position = UDim2.new(0, 114, 0, 162)
deathToggle.Text = "On Respawn\nOFF"
deathToggle.BackgroundColor3 = Color3.fromRGB(140, 40, 40)
deathToggle.TextColor3 = Color3.new(1, 1, 1)
deathToggle.Font = Enum.Font.GothamBold
deathToggle.TextSize = 11
deathToggle.Parent = pageTP
Instance.new("UICorner", deathToggle).CornerRadius = UDim.new(0, 6)

local timerLabel = Instance.new("TextLabel")
timerLabel.Size = UDim2.new(1, 0, 0, 16)
timerLabel.Position = UDim2.new(0, 0, 0, 208)
timerLabel.BackgroundTransparency = 1
timerLabel.Text = "Timer : 10s"
timerLabel.TextColor3 = Color3.fromRGB(180, 180, 180)
timerLabel.TextSize = 11
timerLabel.Font = Enum.Font.Gotham
timerLabel.Parent = pageTP

local timerMinus = Instance.new("TextButton")
timerMinus.Size = UDim2.new(0, 100, 0, 28)
timerMinus.Position = UDim2.new(0, 6, 0, 226)
timerMinus.Text = "Time -"
timerMinus.BackgroundColor3 = Color3.fromRGB(40, 40, 48)
timerMinus.TextColor3 = Color3.new(1, 1, 1)
timerMinus.Font = Enum.Font.Gotham
timerMinus.TextSize = 12
timerMinus.Parent = pageTP
Instance.new("UICorner", timerMinus).CornerRadius = UDim.new(0, 6)

local timerPlus = Instance.new("TextButton")
timerPlus.Size = UDim2.new(0, 100, 0, 28)
timerPlus.Position = UDim2.new(0, 114, 0, 226)
timerPlus.Text = "Time +"
timerPlus.BackgroundColor3 = Color3.fromRGB(40, 40, 48)
timerPlus.TextColor3 = Color3.new(1, 1, 1)
timerPlus.Font = Enum.Font.Gotham
timerPlus.TextSize = 12
timerPlus.Parent = pageTP
Instance.new("UICorner", timerPlus).CornerRadius = UDim.new(0, 6)

local nearToggle = Instance.new("TextButton")
nearToggle.Size = UDim2.new(0, 100, 0, 36)
nearToggle.Position = UDim2.new(0, 6, 0, 266)
nearToggle.Text = "Near Only\nOFF"
nearToggle.BackgroundColor3 = Color3.fromRGB(50, 50, 70)
nearToggle.TextColor3 = Color3.new(1, 1, 1)
nearToggle.Font = Enum.Font.GothamBold
nearToggle.TextSize = 11
nearToggle.Parent = pageTP
Instance.new("UICorner", nearToggle).CornerRadius = UDim.new(0, 6)

local clearAllBtn = Instance.new("TextButton")
clearAllBtn.Size = UDim2.new(0, 100, 0, 36)
clearAllBtn.Position = UDim2.new(0, 114, 0, 266)
clearAllBtn.Text = "Wipe All\n(TP+Path)"
clearAllBtn.BackgroundColor3 = Color3.fromRGB(100, 40, 40)
clearAllBtn.TextColor3 = Color3.new(1, 1, 1)
clearAllBtn.Font = Enum.Font.GothamBold
clearAllBtn.TextSize = 11
clearAllBtn.Parent = pageTP
Instance.new("UICorner", clearAllBtn).CornerRadius = UDim.new(0, 6)

local transTitle = Instance.new("TextLabel")
transTitle.Size = UDim2.new(1, -12, 0, 16)
transTitle.Position = UDim2.new(0, 6, 0, 314)
transTitle.BackgroundTransparency = 1
transTitle.Text = "Transparency : 0%"
transTitle.TextColor3 = Color3.fromRGB(180, 180, 180)
transTitle.TextSize = 11
transTitle.Font = Enum.Font.Gotham
transTitle.Parent = pageTP

local sliderTrack = Instance.new("Frame")
sliderTrack.Size = UDim2.new(0, 208, 0, 8)
sliderTrack.Position = UDim2.new(0, 6, 0, 336)
sliderTrack.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
sliderTrack.BorderSizePixel = 0
sliderTrack.Parent = pageTP
Instance.new("UICorner", sliderTrack).CornerRadius = UDim.new(1, 0)

local sliderFill = Instance.new("Frame")
sliderFill.Size = UDim2.new(0, 0, 1, 0)
sliderFill.BackgroundColor3 = Color3.fromRGB(130, 100, 255)
sliderFill.BorderSizePixel = 0
sliderFill.Parent = sliderTrack
Instance.new("UICorner", sliderFill).CornerRadius = UDim.new(1, 0)

local sliderKnob = Instance.new("Frame")
sliderKnob.Size = UDim2.new(0, 18, 0, 18)
sliderKnob.Position = UDim2.new(0, -9, 0.5, -9)
sliderKnob.BackgroundColor3 = Color3.fromRGB(240, 240, 255)
sliderKnob.BorderSizePixel = 0
sliderKnob.Parent = sliderTrack
Instance.new("UICorner", sliderKnob).CornerRadius = UDim.new(1, 0)

local info = Instance.new("TextLabel")
info.Size = UDim2.new(1, -12, 0, 118)
info.Position = UDim2.new(0, 6, 0, 362)
info.BackgroundTransparency = 1
info.Text = "Slots are shared between TP and Walk.\nCache is saved per PlaceId (TP & names).\nDel TP = remove saved TP + marker only.\nAuto Cycle = loop saved renamed slots.\nOn Respawn = TP to active slot once.\nWipe All = press twice to clear cache & paths."
info.TextColor3 = Color3.fromRGB(140, 140, 150)
info.TextSize = 11
info.Font = Enum.Font.Gotham
info.TextXAlignment = Enum.TextXAlignment.Left
info.TextYAlignment = Enum.TextYAlignment.Top
info.TextWrapped = true
info.Parent = pageTP

--------------------------- WALK PAGE ---------------------------
local pathSlotLabel = Instance.new("TextLabel")
pathSlotLabel.Size = UDim2.new(1, -12, 0, 20)
pathSlotLabel.Position = UDim2.new(0, 6, 0, 4)
pathSlotLabel.BackgroundTransparency = 1
pathSlotLabel.Text = "Shared Slot : 1"
pathSlotLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
pathSlotLabel.TextSize = 13
pathSlotLabel.Font = Enum.Font.GothamBold
pathSlotLabel.TextXAlignment = Enum.TextXAlignment.Left
pathSlotLabel.Parent = pageWalk

local pathStatus = Instance.new("TextLabel")
pathStatus.Size = UDim2.new(1, -12, 0, 18)
pathStatus.Position = UDim2.new(0, 6, 0, 26)
pathStatus.BackgroundTransparency = 1
pathStatus.Text = "Status : Idle | Points : 0"
pathStatus.TextColor3 = Color3.fromRGB(160, 160, 170)
pathStatus.TextSize = 11
pathStatus.Font = Enum.Font.Gotham
pathStatus.TextXAlignment = Enum.TextXAlignment.Left
pathStatus.Parent = pageWalk

local pathSlotMinus = Instance.new("TextButton")
pathSlotMinus.Size = UDim2.new(0, 100, 0, 28)
pathSlotMinus.Position = UDim2.new(0, 6, 0, 52)
pathSlotMinus.Text = "◀ Slot"
pathSlotMinus.BackgroundColor3 = Color3.fromRGB(40, 40, 48)
pathSlotMinus.TextColor3 = Color3.new(1, 1, 1)
pathSlotMinus.Font = Enum.Font.Gotham
pathSlotMinus.TextSize = 12
pathSlotMinus.Parent = pageWalk
Instance.new("UICorner", pathSlotMinus).CornerRadius = UDim.new(0, 6)

local pathSlotPlus = Instance.new("TextButton")
pathSlotPlus.Size = UDim2.new(0, 100, 0, 28)
pathSlotPlus.Position = UDim2.new(0, 114, 0, 52)
pathSlotPlus.Text = "Slot ▶"
pathSlotPlus.BackgroundColor3 = Color3.fromRGB(40, 40, 48)
pathSlotPlus.TextColor3 = Color3.new(1, 1, 1)
pathSlotPlus.Font = Enum.Font.Gotham
pathSlotPlus.TextSize = 12
pathSlotPlus.Parent = pageWalk
Instance.new("UICorner", pathSlotPlus).CornerRadius = UDim.new(0, 6)

local pathRenameBox = Instance.new("TextBox")
pathRenameBox.Size = UDim2.new(0, 110, 0, 28)
pathRenameBox.Position = UDim2.new(0, 6, 0, 90)
pathRenameBox.PlaceholderText = "Name..."
pathRenameBox.Text = ""
pathRenameBox.BackgroundColor3 = Color3.fromRGB(35, 35, 42)
pathRenameBox.TextColor3 = Color3.new(1, 1, 1)
pathRenameBox.Font = Enum.Font.Gotham
pathRenameBox.TextSize = 12
pathRenameBox.ClearTextOnFocus = false
pathRenameBox.Parent = pageWalk
Instance.new("UICorner", pathRenameBox).CornerRadius = UDim.new(0, 6)

local pathRenameBtn = Instance.new("TextButton")
pathRenameBtn.Size = UDim2.new(0, 90, 0, 28)
pathRenameBtn.Position = UDim2.new(0, 124, 0, 90)
pathRenameBtn.Text = "Rename"
pathRenameBtn.BackgroundColor3 = Color3.fromRGB(90, 70, 160)
pathRenameBtn.TextColor3 = Color3.new(1, 1, 1)
pathRenameBtn.Font = Enum.Font.GothamBold
pathRenameBtn.TextSize = 11
pathRenameBtn.Parent = pageWalk
Instance.new("UICorner", pathRenameBtn).CornerRadius = UDim.new(0, 6)

local recordBtn = Instance.new("TextButton")
recordBtn.Size = UDim2.new(0, 208, 0, 36)
recordBtn.Position = UDim2.new(0, 6, 0, 130)
recordBtn.Text = "Record"
recordBtn.BackgroundColor3 = Color3.fromRGB(160, 50, 50)
recordBtn.TextColor3 = Color3.new(1, 1, 1)
recordBtn.Font = Enum.Font.GothamBold
recordBtn.TextSize = 13
recordBtn.Parent = pageWalk
Instance.new("UICorner", recordBtn).CornerRadius = UDim.new(0, 6)

local playBtn = Instance.new("TextButton")
playBtn.Size = UDim2.new(0, 100, 0, 36)
playBtn.Position = UDim2.new(0, 6, 0, 176)
playBtn.Text = "Play"
playBtn.BackgroundColor3 = Color3.fromRGB(35, 130, 70)
playBtn.TextColor3 = Color3.new(1, 1, 1)
playBtn.Font = Enum.Font.GothamBold
playBtn.TextSize = 13
playBtn.Parent = pageWalk
Instance.new("UICorner", playBtn).CornerRadius = UDim.new(0, 6)

local loopBtn = Instance.new("TextButton")
loopBtn.Size = UDim2.new(0, 100, 0, 36)
loopBtn.Position = UDim2.new(0, 114, 0, 176)
loopBtn.Text = "Loop : OFF"
loopBtn.BackgroundColor3 = Color3.fromRGB(50, 50, 70)
loopBtn.TextColor3 = Color3.new(1, 1, 1)
loopBtn.Font = Enum.Font.GothamBold
loopBtn.TextSize = 12
loopBtn.Parent = pageWalk
Instance.new("UICorner", loopBtn).CornerRadius = UDim.new(0, 6)

local clearPathBtn = Instance.new("TextButton")
clearPathBtn.Size = UDim2.new(0, 208, 0, 34)
clearPathBtn.Position = UDim2.new(0, 6, 0, 222)
clearPathBtn.Text = "Clear Path (this slot)"
clearPathBtn.BackgroundColor3 = Color3.fromRGB(100, 45, 45)
clearPathBtn.TextColor3 = Color3.new(1, 1, 1)
clearPathBtn.Font = Enum.Font.GothamBold
clearPathBtn.TextSize = 12
clearPathBtn.Parent = pageWalk
Instance.new("UICorner", clearPathBtn).CornerRadius = UDim.new(0, 6)

local pathInfo = Instance.new("TextLabel")
pathInfo.Size = UDim2.new(1, -12, 0, 74)
pathInfo.Position = UDim2.new(0, 6, 0, 266)
pathInfo.BackgroundTransparency = 1
pathInfo.Text = "Record = toggle start / stop recording\nPlay = toggle play / pause (keeps progress)\nLoop = repeat path continuously\nClear Path = stop + delete path only"
pathInfo.TextColor3 = Color3.fromRGB(140, 140, 150)
pathInfo.TextSize = 11
pathInfo.Font = Enum.Font.Gotham
pathInfo.TextXAlignment = Enum.TextXAlignment.Left
pathInfo.TextYAlignment = Enum.TextYAlignment.Top
pathInfo.TextWrapped = true
pathInfo.Parent = pageWalk

--------------------------- FADE ---------------------------
local fadeElements = {
	pageBtn,
	slotMinus, slotPlus, renameBox, renameBtn, clearOneBtn,
	saveBtn, returnBtn, autoToggle, deathToggle,
	timerMinus, timerPlus, nearToggle, clearAllBtn,
	pathSlotMinus, pathSlotPlus, recordBtn, playBtn, loopBtn, clearPathBtn,
	pathRenameBox, pathRenameBtn
}

--------------------------- HELPERS ---------------------------
local function getRoot()
	local char = LocalPlayer.Character
	return char and char:FindFirstChild("HumanoidRootPart")
end

local function getHumanoid()
	local char = LocalPlayer.Character
	return char and char:FindFirstChildOfClass("Humanoid")
end

local function isCustomName(slot)
	return slotNames[slot] ~= ("Slot " .. slot)
end

local function getRenamedSavedSlots()
	local list = {}
	for i = 1, MAX_SLOTS do
		if isCustomName(i) and savedPositions[i] then
			table.insert(list, i)
		end
	end
	return list
end

local function applyTransparency()
	local t = math.clamp(guiTransparency / 100, 0, 0.85)
	main.BackgroundTransparency = t
	for _, el in ipairs(fadeElements) do
		if el and el.Parent then
			el.BackgroundTransparency = t
			if el:IsA("TextButton") or el:IsA("TextBox") then
				el.TextTransparency = t * 0.55
			end
		end
	end
	transTitle.Text = "Transparency : " .. guiTransparency .. "%"
	local pct = guiTransparency / 100
	sliderFill.Size = UDim2.new(pct, 0, 1, 0)
	sliderKnob.Position = UDim2.new(pct, -9, 0.5, -9)
end

local function updateSlotLabel()
	local name = slotNames[currentSlot] or ("Slot " .. currentSlot)
	if savedPositions[currentSlot] then
		slotLabel.Text = name .. "  ✓"
		slotLabel.TextColor3 = Color3.fromRGB(80, 220, 120)
	else
		slotLabel.Text = name
		slotLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
	end

	local poolCount = #getRenamedSavedSlots()
	autoPoolLabel.Text = "Auto Pool : " .. poolCount .. " saved renamed slots"

	pathSlotLabel.Text = "Shared Slot : " .. currentSlot .. " (" .. name .. ")"
	local pts = pathData[currentSlot] and #pathData[currentSlot] or 0
	local st = isRecording and "Recording" or (isPlaying and "Walking" or "Idle")
	pathStatus.Text = "Status : " .. st .. " | Points : " .. pts
end

local function updateTimerLabel()
	timerLabel.Text = "Timer : " .. autoReturnTime .. "s"
end

local function removeMarker(slot)
	if worldMarkers[slot] then
		worldMarkers[slot]:Destroy()
		worldMarkers[slot] = nil
	end
end

local function clearAllMarkers()
	for slot, marker in pairs(worldMarkers) do
		if marker then
			marker:Destroy()
		end
		worldMarkers[slot] = nil
	end
end

local function createOrUpdateMarker(slot, cframe)
	removeMarker(slot)

	local part = Instance.new("Part")
	part.Size = Vector3.new(1.1, 1.1, 1.1)
	part.Anchored = true
	part.CanCollide = false
	part.Material = Enum.Material.Neon
	part.Color = Color3.fromRGB(120, 80, 255)
	part.Transparency = 0.35
	part.CFrame = cframe * CFrame.new(0, 3, 0)
	part.Name = "GhostMarker_" .. slot
	part.Parent = workspace

	local billboard = Instance.new("BillboardGui")
	billboard.Size = UDim2.new(0, 130, 0, 28)
	billboard.StudsOffset = Vector3.new(0, 2.1, 0)
	billboard.AlwaysOnTop = true
	billboard.Parent = part

	local label = Instance.new("TextLabel")
	label.Size = UDim2.new(1, 0, 1, 0)
	label.BackgroundTransparency = 1
	label.Text = "👻 " .. (slotNames[slot] or ("Slot " .. slot))
	label.TextColor3 = Color3.fromRGB(220, 200, 255)
	label.TextStrokeTransparency = 0.4
	label.Font = Enum.Font.GothamBold
	label.TextSize = 13
	label.Parent = billboard

	worldMarkers[slot] = part
end

local function teleportToSlot(slot)
	local root = getRoot()
	local pos = savedPositions[slot]
	if not root or not pos then return false end
	root.CFrame = pos
	currentSlot = slot
	updateSlotLabel()
	return true
end

local function switchPage(page)
	currentPage = page
	pageTP.Visible = (page == "TP")
	pageWalk.Visible = (page == "Walk")
	pageBtn.Text = page
	pageBtn.BackgroundColor3 = (page == "TP") and Color3.fromRGB(70, 60, 120) or Color3.fromRGB(30, 110, 90)
	scroll.CanvasSize = UDim2.new(0, 0, 0, page == "TP" and 495 or 355)
	scroll.CanvasPosition = Vector2.new(0, 0)
end

local function applySlotRename(box)
	local newName = box.Text
	if newName and newName ~= "" then
		slotNames[currentSlot] = newName
		updateSlotLabel()
		local marker = worldMarkers[currentSlot]
		if marker then
			local bill = marker:FindFirstChildOfClass("BillboardGui")
			local lbl = bill and bill:FindFirstChildOfClass("TextLabel")
			if lbl then
				lbl.Text = "👻 " .. newName
			end
		end
		box.Text = ""
		saveCache()
	end
end

--------------------------- WALK LOGIC ---------------------------
local currentPathIndex = 1
local currentPath = nil

local function releaseCharacterMovement()
	local hum = getHumanoid()
	local root = getRoot()

	if root then
		root.Anchored = false
	end

	if hum then
		hum.PlatformStand = false
		local animator = hum:FindFirstChildOfClass("Animator")
		if animator then
			for _, track in ipairs(animator:GetPlayingAnimationTracks()) do
				track:Stop(0.15)
			end
		end
		if root then
			hum:MoveTo(root.Position)
		end
	end
end

local function stopRecording()
	isRecording = false
	if recordConnection then
		recordConnection:Disconnect()
		recordConnection = nil
	end
	recordBtn.Text = "Record"
	recordBtn.BackgroundColor3 = Color3.fromRGB(160, 50, 50)
	updateSlotLabel()
end

local function stopPlaying(keepProgress)
	isPlaying = false
	if playThread then
		task.cancel(playThread)
		playThread = nil
	end

	releaseCharacterMovement()

	playBtn.Text = "Play"
	playBtn.BackgroundColor3 = Color3.fromRGB(35, 130, 70)

	if not keepProgress then
		currentPathIndex = 1
		currentPath = nil
	end

	updateSlotLabel()
end

local function startRecording()
	if isPlaying then stopPlaying(false) end
	stopRecording()

	pathData[currentSlot] = {}
	isRecording = true
	lastSample = 0
	recordBtn.Text = "Stop Recording"
	recordBtn.BackgroundColor3 = Color3.fromRGB(200, 80, 40)

	recordConnection = RunService.Heartbeat:Connect(function()
		if not isRecording then return end

		local root = getRoot()
		local hum = getHumanoid()
		if not root or not hum then return end

		local now = os.clock()
		local state = hum:GetState()
		local velY = root.AssemblyLinearVelocity.Y

		local isVertical = state == Enum.HumanoidStateType.Jumping
			or state == Enum.HumanoidStateType.Freefall
			or state == Enum.HumanoidStateType.Climbing
			or math.abs(velY) > 9

		local rate = isVertical and 0.055 or 0.11
		if now - lastSample < rate then return end
		lastSample = now

		table.insert(pathData[currentSlot], {
			cf = root.CFrame,
			state = state,
			velY = velY,
			time = now
		})
		updateSlotLabel()
	end)
end

local function startPlaying()
	local raw = pathData[currentSlot]
	if not raw or #raw < 2 then
		pathStatus.Text = "Status : No path | Points : 0"
		return
	end
	if isRecording then stopRecording() end
	if isPlaying then stopPlaying(true) end

	local cleaned = {}
	for _, point in ipairs(raw) do
		if typeof(point) == "CFrame" then
			table.insert(cleaned, {
				cf = point,
				state = Enum.HumanoidStateType.Running,
				velY = 0,
				time = os.clock()
			})
		elseif typeof(point) == "table" and point.cf then
			table.insert(cleaned, point)
		end
	end

	if #cleaned >= 2 then
		local final = { cleaned[1] }
		for i = 2, #cleaned do
			local prevPos = final[#final].cf.Position
			local curPos = cleaned[i].cf.Position
			if (curPos - prevPos).Magnitude >= MIN_POINT_DIST then
				table.insert(final, cleaned[i])
			end
		end
		cleaned = final
	end

	if #cleaned < 2 then
		pathStatus.Text = "Status : Path too short"
		return
	end

	local root = getRoot()
	local hum = getHumanoid()
	if not root or not hum then return end

	currentPath = cleaned
	currentPathIndex = math.clamp(currentPathIndex, 1, #currentPath)

	isPlaying = true
	playBtn.Text = "Pause"
	playBtn.BackgroundColor3 = Color3.fromRGB(180, 60, 50)
	updateSlotLabel()

	root.Anchored = true
	hum.PlatformStand = true
	root.CFrame = currentPath[currentPathIndex].cf
	currentPathIndex = math.min(currentPathIndex + 1, #currentPath)

	local animator = hum:FindFirstChildOfClass("Animator")
	local walkTrack, climbTrack, jumpTrack, fallTrack = nil, nil, nil, nil

	if animator then
		local function loadAnim(id, priority, looped)
			local anim = Instance.new("Animation")
			anim.AnimationId = id
			local track = animator:LoadAnimation(anim)
			track.Priority = priority
			track.Looped = looped
			return track
		end

		walkTrack  = loadAnim("rbxassetid://507777826", Enum.AnimationPriority.Movement, true)
		climbTrack = loadAnim("rbxassetid://507765644", Enum.AnimationPriority.Movement, true)
		jumpTrack  = loadAnim("rbxassetid://507765000", Enum.AnimationPriority.Action, false)
		fallTrack  = loadAnim("rbxassetid://507767968", Enum.AnimationPriority.Movement, true)
	end

	local lastState = nil

	playThread = task.spawn(function()
		local function stopAll()
			if walkTrack and walkTrack.IsPlaying then walkTrack:Stop(0.08) end
			if climbTrack and climbTrack.IsPlaying then climbTrack:Stop(0.08) end
			if jumpTrack and jumpTrack.IsPlaying then jumpTrack:Stop(0.08) end
			if fallTrack and fallTrack.IsPlaying then fallTrack:Stop(0.08) end
		end

		local function setAnim(state)
			if state == lastState then return end
			lastState = state

			stopAll()
			if state == Enum.HumanoidStateType.Climbing then
				if climbTrack then climbTrack:Play(0.1) end
			elseif state == Enum.HumanoidStateType.Jumping then
				if jumpTrack then jumpTrack:Play(0.05) end
			elseif state == Enum.HumanoidStateType.Freefall then
				if fallTrack then fallTrack:Play(0.1) end
			else
				if walkTrack then walkTrack:Play(0.12) end
			end
		end

		local ok, err = pcall(function()
			repeat
				for i = currentPathIndex, #currentPath do
					if not isPlaying then
						currentPathIndex = i
						break
					end

					root = getRoot()
					hum = getHumanoid()
					if not root or not hum then
						return
					end

					local point = currentPath[i]
					local prevPoint = currentPath[math.max(i - 1, 1)]
					local targetCF = point.cf
					local startCF = root.CFrame

					setAnim(point.state)

					local realDuration = (point.time or 0) - (prevPoint.time or 0)
					if realDuration <= 0 or realDuration > 1.0 then
						local dist = (targetCF.Position - startCF.Position).Magnitude
						realDuration = math.clamp(dist / 16, 0.05, 0.4)
					end
					realDuration = math.clamp(realDuration, 0.035, 0.7)

					local t0 = os.clock()
					while isPlaying do
						local currentRoot = getRoot()
						if not currentRoot then return end
						local alpha = math.clamp((os.clock() - t0) / realDuration, 0, 1)
						currentRoot.CFrame = startCF:Lerp(targetCF, alpha)
						if alpha >= 1 then break end
						task.wait()
					end

					if isPlaying then
						currentPathIndex = i + 1
					end
				end

				if isPlaying and currentPathIndex > #currentPath then
					if isLooping then
						local loopRoot = getRoot()
						if not loopRoot then return end
						currentPathIndex = 1
						loopRoot.CFrame = currentPath[1].cf
						currentPathIndex = math.min(2, #currentPath)
						lastState = nil
					else
						break
					end
				end
			until not isLooping or not isPlaying
		end)

		stopAll()
		releaseCharacterMovement()

		if not ok then
			warn("[GhostPositionSaver] Playback error:", err)
		end

		if isPlaying then
			isPlaying = false
			currentPathIndex = 1
			currentPath = nil
			playBtn.Text = "Play"
			playBtn.BackgroundColor3 = Color3.fromRGB(35, 130, 70)
			updateSlotLabel()
		end
	end)
end

--------------------------- SLIDER ---------------------------
local dragging = false
local function updateSlider(inputPos)
	local trackAbs = sliderTrack.AbsolutePosition.X
	local trackSize = math.max(sliderTrack.AbsoluteSize.X, 1)
	local rel = math.clamp((inputPos - trackAbs) / trackSize, 0, 1)
	guiTransparency = math.floor(rel * 100 + 0.5)
	applyTransparency()
end

sliderTrack.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragging = true
		updateSlider(input.Position.X)
	end
end)
sliderKnob.InputBegan:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragging = true
	end
end)
UserInputService.InputChanged:Connect(function(input)
	if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
		updateSlider(input.Position.X)
	end
end)
UserInputService.InputEnded:Connect(function(input)
	if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
		dragging = false
	end
end)

--------------------------- CLEAR ALL ---------------------------
local clearAllConfirm = false
local clearAllSeq = 0
local saveSeq = 0

clearAllBtn.MouseButton1Click:Connect(function()
	if not clearAllConfirm then
		clearAllConfirm = true
		clearAllSeq += 1
		local seq = clearAllSeq
		clearAllBtn.Text = "Confirm?\n3s"
		clearAllBtn.BackgroundColor3 = Color3.fromRGB(180, 80, 40)
		task.delay(3, function()
			if clearAllConfirm and clearAllSeq == seq then
				clearAllConfirm = false
				clearAllBtn.Text = "Wipe All\n(TP+Path)"
				clearAllBtn.BackgroundColor3 = Color3.fromRGB(100, 40, 40)
			end
		end)
	else
		clearAllConfirm = false
		clearAllSeq += 1
		clearAllMarkers()
		savedPositions = {}
		pathData = {}
		currentPath = nil
		currentPathIndex = 1
		clearCacheFile()
		updateSlotLabel()
		clearAllBtn.Text = "Cleared!"
		clearAllBtn.BackgroundColor3 = Color3.fromRGB(40, 120, 60)
		task.delay(0.8, function()
			if not clearAllConfirm then
				clearAllBtn.Text = "Wipe All\n(TP+Path)"
				clearAllBtn.BackgroundColor3 = Color3.fromRGB(100, 40, 40)
			end
		end)
	end
end)

--------------------------- BUTTONS ---------------------------
closeBtn.MouseButton1Click:Connect(function()
	autoReturnEnabled = false
	stopRecording()
	stopPlaying(false)
	clearAllMarkers()
	gui:Destroy()
end)

gui.Destroying:Connect(function()
	autoReturnEnabled = false
	if recordConnection then
		recordConnection:Disconnect()
		recordConnection = nil
	end
	if playThread then
		task.cancel(playThread)
		playThread = nil
	end
	releaseCharacterMovement()
	clearAllMarkers()
end)

minBtn.MouseButton1Click:Connect(function()
	isMinimized = not isMinimized
	if isMinimized then
		scroll.Visible = false
		pageBtn.Visible = false
		main.Size = UDim2.new(0, 60, 0, 32)
		title.Visible = false
		minBtn.Position = UDim2.new(0, 4, 0, 4)
		closeBtn.Visible = false
	else
		scroll.Visible = true
		pageBtn.Visible = true
		main.Size = UDim2.new(0, 230, 0, 360)
		title.Visible = true
		minBtn.Position = UDim2.new(1, -54, 0, 4)
		closeBtn.Visible = true
	end
end)

pageBtn.MouseButton1Click:Connect(function()
	switchPage(currentPage == "TP" and "Walk" or "TP")
end)

local function changeSlot(d)
	currentSlot = math.clamp(currentSlot + d, 1, MAX_SLOTS)
	updateSlotLabel()
end
slotPlus.MouseButton1Click:Connect(function() changeSlot(1) end)
slotMinus.MouseButton1Click:Connect(function() changeSlot(-1) end)
pathSlotPlus.MouseButton1Click:Connect(function() changeSlot(1) end)
pathSlotMinus.MouseButton1Click:Connect(function() changeSlot(-1) end)

renameBtn.MouseButton1Click:Connect(function() applySlotRename(renameBox) end)
pathRenameBtn.MouseButton1Click:Connect(function() applySlotRename(pathRenameBox) end)

clearOneBtn.MouseButton1Click:Connect(function()
	removeMarker(currentSlot)
	savedPositions[currentSlot] = nil
	saveCache()
	updateSlotLabel()
end)

timerPlus.MouseButton1Click:Connect(function()
	autoReturnTime = math.clamp(autoReturnTime + 1, 1, 500)
	updateTimerLabel()
end)
timerMinus.MouseButton1Click:Connect(function()
	autoReturnTime = math.clamp(autoReturnTime - 1, 1, 500)
	updateTimerLabel()
end)

saveBtn.MouseButton1Click:Connect(function()
	local root = getRoot()
	if not root then return end
	savedPositions[currentSlot] = root.CFrame
	createOrUpdateMarker(currentSlot, root.CFrame)
	saveCache()
	updateSlotLabel()

	saveSeq += 1
	local seq = saveSeq
	saveBtn.Text = "Saved!"
	task.delay(0.6, function()
		if saveSeq == seq then
			saveBtn.Text = "Save"
		end
	end)
end)

returnBtn.MouseButton1Click:Connect(function()
	teleportToSlot(currentSlot)
end)

autoToggle.MouseButton1Click:Connect(function()
	autoReturnEnabled = not autoReturnEnabled
	if autoReturnEnabled then
		autoToggle.Text = "Auto Cycle\nON"
		autoToggle.BackgroundColor3 = Color3.fromRGB(30, 140, 60)
		autoCycleIndex = 1
		lastReturn = os.clock()
	else
		autoToggle.Text = "Auto Cycle\nOFF"
		autoToggle.BackgroundColor3 = Color3.fromRGB(140, 40, 40)
	end
end)

deathToggle.MouseButton1Click:Connect(function()
	autoReturnOnDeath = not autoReturnOnDeath
	deathToggle.Text = autoReturnOnDeath and "On Respawn\nON" or "On Respawn\nOFF"
	deathToggle.BackgroundColor3 = autoReturnOnDeath and Color3.fromRGB(30, 140, 60) or Color3.fromRGB(140, 40, 40)
end)

nearToggle.MouseButton1Click:Connect(function()
	nearOnly = not nearOnly
	if nearOnly then
		nearToggle.Text = "Near Only\nON"
		nearToggle.BackgroundColor3 = Color3.fromRGB(30, 100, 140)
	else
		nearToggle.Text = "Near Only\nOFF"
		nearToggle.BackgroundColor3 = Color3.fromRGB(50, 50, 70)
		for _, m in pairs(worldMarkers) do
			if m then
				m.Transparency = 0.35
				local bill = m:FindFirstChildOfClass("BillboardGui")
				if bill then bill.Enabled = true end
			end
		end
	end
end)

recordBtn.MouseButton1Click:Connect(function()
	if isRecording then
		stopRecording()
	else
		startRecording()
	end
end)

playBtn.MouseButton1Click:Connect(function()
	if isPlaying then
		stopPlaying(true)
	else
		startPlaying()
	end
end)

loopBtn.MouseButton1Click:Connect(function()
	isLooping = not isLooping
	loopBtn.Text = isLooping and "Loop : ON" or "Loop : OFF"
	loopBtn.BackgroundColor3 = isLooping and Color3.fromRGB(30, 120, 100) or Color3.fromRGB(50, 50, 70)
end)

clearPathBtn.MouseButton1Click:Connect(function()
	stopRecording()
	stopPlaying(false)
	pathData[currentSlot] = nil
	currentPath = nil
	currentPathIndex = 1
	updateSlotLabel()
end)

--------------------------- LOOPS ---------------------------
local nearAccum = 0
RunService.Heartbeat:Connect(function(dt)
	local now = os.clock()
	if autoReturnEnabled and (now - lastReturn) >= autoReturnTime then
		local list = getRenamedSavedSlots()
		if #list > 0 then
			if autoCycleIndex > #list then
				autoCycleIndex = 1
			end
			if teleportToSlot(list[autoCycleIndex]) then
				autoCycleIndex += 1
				lastReturn = now
			end
		end
	end

	if nearOnly then
		nearAccum += dt
		if nearAccum >= NEAR_CHECK_INTERVAL then
			nearAccum = 0
			local root = getRoot()
			if root then
				for _, m in pairs(worldMarkers) do
					if m and m.Parent then
						local visible = (m.Position - root.Position).Magnitude <= NEAR_DISTANCE
						m.Transparency = visible and 0.35 or 1
						local bill = m:FindFirstChildOfClass("BillboardGui")
						if bill then
							bill.Enabled = visible
						end
					end
				end
			end
		end
	end
end)

LocalPlayer.CharacterAdded:Connect(function(char)
	stopRecording()
	stopPlaying(false)
	if autoReturnOnDeath then
		task.spawn(function()
			local root = char:WaitForChild("HumanoidRootPart", 5)
			if root and savedPositions[currentSlot] then
				task.wait(0.2)
				teleportToSlot(currentSlot)
			end
		end)
	end
end)

--------------------------- BUTTON PRESS EFFECT ---------------------------
local function addPressEffect(btn)
	local originalSize = btn.Size
	btn.MouseButton1Down:Connect(function()
		if isMinimized then return end
		btn:TweenSize(UDim2.new(originalSize.X.Scale, originalSize.X.Offset - 4, originalSize.Y.Scale, originalSize.Y.Offset - 3), Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0.08, true)
	end)
	btn.MouseButton1Up:Connect(function()
		btn:TweenSize(originalSize, Enum.EasingStyle.Back, Enum.EasingDirection.Out, 0.15, true)
	end)
	btn.MouseLeave:Connect(function()
		btn:TweenSize(originalSize, Enum.EasingStyle.Quad, Enum.EasingDirection.Out, 0.1, true)
	end)
end

for _, btn in ipairs({
	saveBtn, returnBtn, autoToggle, deathToggle, nearToggle, clearAllBtn,
	recordBtn, playBtn, loopBtn, clearPathBtn,
	slotMinus, slotPlus, pathSlotMinus, pathSlotPlus,
	renameBtn, clearOneBtn, timerMinus, timerPlus, pageBtn, minBtn, closeBtn,
	pathRenameBtn
}) do
	if btn then addPressEffect(btn) end
end

--------------------------- INIT ---------------------------
loadCache()
for slot, cf in pairs(savedPositions) do
	if cf then
		createOrUpdateMarker(slot, cf)
	end
end
switchPage("TP")
updateSlotLabel()
updateTimerLabel()
applyTransparency()
