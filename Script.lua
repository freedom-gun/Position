--------------------------- SERVICES ---------------------------
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer

--------------------------- SETTINGS ---------------------------
local currentSlot = 1
local currentPage = "TP"
local autoReturnEnabled = false
local autoReturnOnDeath = false
local autoReturnTime = 10
local isMinimized = false
local guiTransparency = 0
local nearOnly = false
local NEAR_DISTANCE = 80

local savedPositions = {}
local slotNames = {}
local worldMarkers = {}
local pathData = {}
local autoCycleIndex = 1
local lastReturn = 0

local isRecording = false
local isPlaying = false
local isLooping = false
local recordConnection = nil
local playThread = nil
local lastSample = 0
local SAMPLE_RATE = 0.12
local MIN_POINT_DIST = 2.2

for i = 1, 50 do
	slotNames[i] = "Slot " .. i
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
scroll.CanvasSize = UDim2.new(0, 0, 0, 480)
scroll.Parent = main

local pageTP = Instance.new("Frame")
pageTP.Size = UDim2.new(1, -8, 0, 480)
pageTP.BackgroundTransparency = 1
pageTP.Parent = scroll

local pageWalk = Instance.new("Frame")
pageWalk.Size = UDim2.new(1, -8, 0, 340)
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

local slotMinus = Instance.new("TextButton")
slotMinus.Size = UDim2.new(0, 100, 0, 28)
slotMinus.Position = UDim2.new(0, 6, 0, 28)
slotMinus.Text = "◀ Slot"
slotMinus.BackgroundColor3 = Color3.fromRGB(40, 40, 48)
slotMinus.TextColor3 = Color3.new(1, 1, 1)
slotMinus.Font = Enum.Font.Gotham
slotMinus.TextSize = 12
slotMinus.Parent = pageTP
Instance.new("UICorner", slotMinus).CornerRadius = UDim.new(0, 6)

local slotPlus = Instance.new("TextButton")
slotPlus.Size = UDim2.new(0, 100, 0, 28)
slotPlus.Position = UDim2.new(0, 114, 0, 28)
slotPlus.Text = "Slot ▶"
slotPlus.BackgroundColor3 = Color3.fromRGB(40, 40, 48)
slotPlus.TextColor3 = Color3.new(1, 1, 1)
slotPlus.Font = Enum.Font.Gotham
slotPlus.TextSize = 12
slotPlus.Parent = pageTP
Instance.new("UICorner", slotPlus).CornerRadius = UDim.new(0, 6)

local renameBox = Instance.new("TextBox")
renameBox.Size = UDim2.new(0, 110, 0, 28)
renameBox.Position = UDim2.new(0, 6, 0, 66)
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
renameBtn.Size = UDim2.new(0, 48, 0, 28)
renameBtn.Position = UDim2.new(0, 122, 0, 66)
renameBtn.Text = "Rename"
renameBtn.BackgroundColor3 = Color3.fromRGB(90, 70, 160)
renameBtn.TextColor3 = Color3.new(1, 1, 1)
renameBtn.Font = Enum.Font.GothamBold
renameBtn.TextSize = 11
renameBtn.Parent = pageTP
Instance.new("UICorner", renameBtn).CornerRadius = UDim.new(0, 6)

local clearOneBtn = Instance.new("TextButton")
clearOneBtn.Size = UDim2.new(0, 48, 0, 28)
clearOneBtn.Position = UDim2.new(0, 176, 0, 66)
clearOneBtn.Text = "Del"
clearOneBtn.BackgroundColor3 = Color3.fromRGB(120, 50, 50)
clearOneBtn.TextColor3 = Color3.new(1, 1, 1)
clearOneBtn.Font = Enum.Font.GothamBold
clearOneBtn.TextSize = 11
clearOneBtn.Parent = pageTP
Instance.new("UICorner", clearOneBtn).CornerRadius = UDim.new(0, 6)

local saveBtn = Instance.new("TextButton")
saveBtn.Size = UDim2.new(0, 100, 0, 32)
saveBtn.Position = UDim2.new(0, 6, 0, 104)
saveBtn.Text = "Save"
saveBtn.BackgroundColor3 = Color3.fromRGB(35, 110, 190)
saveBtn.TextColor3 = Color3.new(1, 1, 1)
saveBtn.Font = Enum.Font.GothamBold
saveBtn.TextSize = 13
saveBtn.Parent = pageTP
Instance.new("UICorner", saveBtn).CornerRadius = UDim.new(0, 6)

local returnBtn = Instance.new("TextButton")
returnBtn.Size = UDim2.new(0, 100, 0, 32)
returnBtn.Position = UDim2.new(0, 114, 0, 104)
returnBtn.Text = "Return"
returnBtn.BackgroundColor3 = Color3.fromRGB(35, 140, 70)
returnBtn.TextColor3 = Color3.new(1, 1, 1)
returnBtn.Font = Enum.Font.GothamBold
returnBtn.TextSize = 13
returnBtn.Parent = pageTP
Instance.new("UICorner", returnBtn).CornerRadius = UDim.new(0, 6)

local autoToggle = Instance.new("TextButton")
autoToggle.Size = UDim2.new(0, 100, 0, 36)
autoToggle.Position = UDim2.new(0, 6, 0, 148)
autoToggle.Text = "Auto\nReturn\nOFF"
autoToggle.BackgroundColor3 = Color3.fromRGB(140, 40, 40)
autoToggle.TextColor3 = Color3.new(1, 1, 1)
autoToggle.Font = Enum.Font.GothamBold
autoToggle.TextSize = 11
autoToggle.Parent = pageTP
Instance.new("UICorner", autoToggle).CornerRadius = UDim.new(0, 6)

local deathToggle = Instance.new("TextButton")
deathToggle.Size = UDim2.new(0, 100, 0, 36)
deathToggle.Position = UDim2.new(0, 114, 0, 148)
deathToggle.Text = "Death\nReturn\nOFF"
deathToggle.BackgroundColor3 = Color3.fromRGB(140, 40, 40)
deathToggle.TextColor3 = Color3.new(1, 1, 1)
deathToggle.Font = Enum.Font.GothamBold
deathToggle.TextSize = 11
deathToggle.Parent = pageTP
Instance.new("UICorner", deathToggle).CornerRadius = UDim.new(0, 6)

local timerLabel = Instance.new("TextLabel")
timerLabel.Size = UDim2.new(1, 0, 0, 16)
timerLabel.Position = UDim2.new(0, 0, 0, 194)
timerLabel.BackgroundTransparency = 1
timerLabel.Text = "Timer : 10s"
timerLabel.TextColor3 = Color3.fromRGB(180, 180, 180)
timerLabel.TextSize = 11
timerLabel.Font = Enum.Font.Gotham
timerLabel.Parent = pageTP

local timerMinus = Instance.new("TextButton")
timerMinus.Size = UDim2.new(0, 100, 0, 28)
timerMinus.Position = UDim2.new(0, 6, 0, 212)
timerMinus.Text = "Time -"
timerMinus.BackgroundColor3 = Color3.fromRGB(40, 40, 48)
timerMinus.TextColor3 = Color3.new(1, 1, 1)
timerMinus.Font = Enum.Font.Gotham
timerMinus.TextSize = 12
timerMinus.Parent = pageTP
Instance.new("UICorner", timerMinus).CornerRadius = UDim.new(0, 6)

local timerPlus = Instance.new("TextButton")
timerPlus.Size = UDim2.new(0, 100, 0, 28)
timerPlus.Position = UDim2.new(0, 114, 0, 212)
timerPlus.Text = "Time +"
timerPlus.BackgroundColor3 = Color3.fromRGB(40, 40, 48)
timerPlus.TextColor3 = Color3.new(1, 1, 1)
timerPlus.Font = Enum.Font.Gotham
timerPlus.TextSize = 12
timerPlus.Parent = pageTP
Instance.new("UICorner", timerPlus).CornerRadius = UDim.new(0, 6)

local nearToggle = Instance.new("TextButton")
nearToggle.Size = UDim2.new(0, 100, 0, 36)
nearToggle.Position = UDim2.new(0, 6, 0, 252)
nearToggle.Text = "Near\nOnly\nOFF"
nearToggle.BackgroundColor3 = Color3.fromRGB(50, 50, 70)
nearToggle.TextColor3 = Color3.new(1, 1, 1)
nearToggle.Font = Enum.Font.GothamBold
nearToggle.TextSize = 11
nearToggle.Parent = pageTP
Instance.new("UICorner", nearToggle).CornerRadius = UDim.new(0, 6)

local clearAllBtn = Instance.new("TextButton")
clearAllBtn.Size = UDim2.new(0, 100, 0, 36)
clearAllBtn.Position = UDim2.new(0, 114, 0, 252)
clearAllBtn.Text = "Clear\nAll"
clearAllBtn.BackgroundColor3 = Color3.fromRGB(100, 40, 40)
clearAllBtn.TextColor3 = Color3.new(1, 1, 1)
clearAllBtn.Font = Enum.Font.GothamBold
clearAllBtn.TextSize = 11
clearAllBtn.Parent = pageTP
Instance.new("UICorner", clearAllBtn).CornerRadius = UDim.new(0, 6)

local transTitle = Instance.new("TextLabel")
transTitle.Size = UDim2.new(1, -12, 0, 16)
transTitle.Position = UDim2.new(0, 6, 0, 300)
transTitle.BackgroundTransparency = 1
transTitle.Text = "Transparency : 0%"
transTitle.TextColor3 = Color3.fromRGB(180, 180, 180)
transTitle.TextSize = 11
transTitle.Font = Enum.Font.Gotham
transTitle.Parent = pageTP

local sliderTrack = Instance.new("Frame")
sliderTrack.Size = UDim2.new(0, 208, 0, 8)
sliderTrack.Position = UDim2.new(0, 6, 0, 322)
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
info.Size = UDim2.new(1, -12, 0, 90)
info.Position = UDim2.new(0, 6, 0, 350)
info.BackgroundTransparency = 1
info.Text = "Del = Delete 1 slot\nAuto Return = cycle renamed slots\n(Auto Return only works on renamed slots)\nDeath Return = return on respawn\nNear Only = show markers when close\nClear All = press twice to wipe all"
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
pathSlotLabel.Text = "Path Slot : 1"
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

-- Rename di halaman Walk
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

-- Tombol Record/Stop digabung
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
pathInfo.Size = UDim2.new(1, -12, 0, 60)
pathInfo.Position = UDim2.new(0, 6, 0, 266)
pathInfo.BackgroundTransparency = 1
pathInfo.Text = "Record = ketuk untuk mulai / stop rekam\nPlay = ketuk lagi untuk berhenti\nLoop = ulangi terus\nClear Path = stop + hapus path slot ini"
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
	if not char then return nil end
	return char:FindFirstChild("HumanoidRootPart")
end

local function getHumanoid()
	local char = LocalPlayer.Character
	if not char then return nil end
	return char:FindFirstChildOfClass("Humanoid")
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
	pathSlotLabel.Text = "Path Slot : " .. currentSlot .. " (" .. name .. ")"
	local pts = pathData[currentSlot] and #pathData[currentSlot] or 0
	local st = isRecording and "Recording" or (isPlaying and "Walking" or "Idle")
	pathStatus.Text = "Status : " .. st .. " | Points : " .. pts
end

local function updateTimerLabel()
	timerLabel.Text = "Timer : " .. autoReturnTime .. "s"
end

local function isCustomName(slot)
	return slotNames[slot] ~= ("Slot " .. slot)
end

local function getRenamedSlots()
	local list = {}
	for i = 1, 50 do
		if isCustomName(i) then table.insert(list, i) end
	end
	return list
end

local function createOrUpdateMarker(slot, cframe)
	if worldMarkers[slot] then
		worldMarkers[slot]:Destroy()
		worldMarkers[slot] = nil
	end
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

local function removeMarker(slot)
	if worldMarkers[slot] then
		worldMarkers[slot]:Destroy()
		worldMarkers[slot] = nil
	end
end

local function teleportToSlot(slot)
	local root = getRoot()
	if not root then return end
	local pos = savedPositions[slot]
	if pos then
		root.CFrame = pos
		currentSlot = slot
		updateSlotLabel()
	end
end

local function switchPage(page)
	currentPage = page
	pageTP.Visible = (page == "TP")
	pageWalk.Visible = (page == "Walk")
	pageBtn.Text = page
	pageBtn.BackgroundColor3 = (page == "TP") and Color3.fromRGB(70, 60, 120) or Color3.fromRGB(30, 110, 90)
	scroll.CanvasSize = UDim2.new(0, 0, 0, page == "TP" and 480 or 340)
	scroll.CanvasPosition = Vector2.new(0, 0)
end

local function cleanPath(points)
	if not points or #points < 2 then return points end
	local cleaned = { points[1] }
	for i = 2, #points do
		local prev = cleaned[#cleaned].Position
		local cur = points[i].Position
		if (cur - prev).Magnitude >= MIN_POINT_DIST then
			table.insert(cleaned, points[i])
		end
	end
	if #cleaned >= 1 and points[#points] then
		local last = cleaned[#cleaned].Position
		local realLast = points[#points].Position
		if (realLast - last).Magnitude > 1 then
			table.insert(cleaned, points[#points])
		end
	end
	return cleaned
end

--------------------------- WALK LOGIC ---------------------------
local currentPathIndex = 1
local currentPath = nil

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

	local hum = getHumanoid()
	local root = getRoot()

	if root then
		root.Anchored = false
	end

	if hum then
		hum.PlatformStand = false
		local animator = hum:FindFirstChildOfClass("Animator")
		if animator then
			for _, track in pairs(animator:GetPlayingAnimationTracks()) do
				track:Stop(0.15)
			end
		end
		if root then
			hum:MoveTo(root.Position)
		end
	end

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

		local now = tick()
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

	-- Support format lama & baru
	local cleaned = {}
	for _, point in ipairs(raw) do
		if typeof(point) == "CFrame" then
			table.insert(cleaned, {
				cf = point,
				state = Enum.HumanoidStateType.Running,
				velY = 0,
				time = tick()
			})
		elseif typeof(point) == "table" and point.cf then
			table.insert(cleaned, point)
		end
	end

	-- Clean jarak terlalu dekat
	if #cleaned >= 2 then
		local final = {cleaned[1]}
		for i = 2, #cleaned do
			local prevPos = final[#final].cf.Position
			local curPos = cleaned[i].cf.Position
			if (curPos - prevPos).Magnitude >= 1.5 then
				table.insert(final, cleaned[i])
			end
		end
		cleaned = final
	end

	if #cleaned < 2 then
		pathStatus.Text = "Status : Path terlalu pendek"
		return
	end

	currentPath = cleaned
	currentPathIndex = 1

	isPlaying = true
	playBtn.Text = "Stop"
	playBtn.BackgroundColor3 = Color3.fromRGB(180, 60, 50)
	updateSlotLabel()

	local root = getRoot()
	local hum = getHumanoid()
	if not root or not hum then return end

	-- Anti glitch
	root.Anchored = true
	hum.PlatformStand = true

	root.CFrame = currentPath[1].cf
	currentPathIndex = 2

	-- Load animasi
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

		repeat
			for i = currentPathIndex, #currentPath do
				if not isPlaying then
					currentPathIndex = i
					break
				end

				root = getRoot()
				hum = getHumanoid()
				if not root or not hum then
					stopPlaying(true)
					return
				end

				local point = currentPath[i]
				local prevPoint = currentPath[math.max(i - 1, 1)]
				local targetCF = point.cf
				local startCF = root.CFrame

				setAnim(point.state)

				-- Ikuti kecepatan asli (termasuk speed boost)
				local realDuration = point.time - prevPoint.time
				if realDuration <= 0 or realDuration > 1.0 then
					local dist = (targetCF.Position - startCF.Position).Magnitude
					realDuration = math.clamp(dist / 16, 0.05, 0.4)
				end
				realDuration = math.clamp(realDuration, 0.035, 0.7)

				local t0 = tick()
				while isPlaying do
					local alpha = math.clamp((tick() - t0) / realDuration, 0, 1)
					root.CFrame = startCF:Lerp(targetCF, alpha)
					if alpha >= 1 then break end
					task.wait()
				end

				if isPlaying then
					currentPathIndex = i + 1
				end
			end

			if isPlaying and currentPathIndex > #currentPath then
				if isLooping then
					currentPathIndex = 1
					root.CFrame = currentPath[1].cf
					currentPathIndex = 2
					lastState = nil
				else
					break
				end
			end
		until not isLooping or not isPlaying

		-- Lepaskan anchor
		if root then root.Anchored = false end
		if hum then hum.PlatformStand = false end

		stopAll()

		if isPlaying then
			stopPlaying(false)
		else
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
	local trackSize = sliderTrack.AbsoluteSize.X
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
local clearAllExpire = 0
clearAllBtn.MouseButton1Click:Connect(function()
	if not clearAllConfirm then
		clearAllConfirm = true
		clearAllExpire = tick() + 3
		clearAllBtn.Text = "Confirm?\n3s"
		clearAllBtn.BackgroundColor3 = Color3.fromRGB(180, 80, 40)
		task.delay(3, function()
			if clearAllConfirm and tick() >= clearAllExpire - 0.1 then
				clearAllConfirm = false
				clearAllBtn.Text = "Clear\nAll"
				clearAllBtn.BackgroundColor3 = Color3.fromRGB(100, 40, 40)
			end
		end)
	else
		for _, m in pairs(worldMarkers) do if m then m:Destroy() end end
		worldMarkers = {}
		savedPositions = {}
		pathData = {}
		updateSlotLabel()
		clearAllConfirm = false
		clearAllBtn.Text = "Cleared!"
		clearAllBtn.BackgroundColor3 = Color3.fromRGB(40, 120, 60)
		task.wait(0.8)
		clearAllBtn.Text = "Clear\nAll"
		clearAllBtn.BackgroundColor3 = Color3.fromRGB(100, 40, 40)
	end
end)

--------------------------- BUTTONS ---------------------------
closeBtn.MouseButton1Click:Connect(function()
	autoReturnEnabled = false
	stopRecording()
	stopPlaying()
	for _, m in pairs(worldMarkers) do if m then m:Destroy() end end
	gui:Destroy()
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
	if currentPage == "TP" then
		switchPage("Walk")
	else
		switchPage("TP")
	end
end)

local function changeSlot(d)
	currentSlot = math.clamp(currentSlot + d, 1, 50)
	updateSlotLabel()
end
slotPlus.MouseButton1Click:Connect(function() changeSlot(1) end)
slotMinus.MouseButton1Click:Connect(function() changeSlot(-1) end)
pathSlotPlus.MouseButton1Click:Connect(function() changeSlot(1) end)
pathSlotMinus.MouseButton1Click:Connect(function() changeSlot(-1) end)

renameBtn.MouseButton1Click:Connect(function()
	local newName = renameBox.Text
	if newName and newName ~= "" then
		slotNames[currentSlot] = newName
		updateSlotLabel()
		if worldMarkers[currentSlot] then
			local bill = worldMarkers[currentSlot]:FindFirstChildOfClass("BillboardGui")
			if bill then
				local lbl = bill:FindFirstChildOfClass("TextLabel")
				if lbl then lbl.Text = "👻 " .. newName end
			end
		end
		renameBox.Text = ""
	end
end)

-- Rename di halaman Walk
pathRenameBtn.MouseButton1Click:Connect(function()
	local newName = pathRenameBox.Text
	if newName and newName ~= "" then
		slotNames[currentSlot] = newName
		updateSlotLabel()
		if worldMarkers[currentSlot] then
			local bill = worldMarkers[currentSlot]:FindFirstChildOfClass("BillboardGui")
			if bill then
				local lbl = bill:FindFirstChildOfClass("TextLabel")
				if lbl then lbl.Text = "👻 " .. newName end
			end
		end
		pathRenameBox.Text = ""
	end
end)

clearOneBtn.MouseButton1Click:Connect(function()
	removeMarker(currentSlot)
	savedPositions[currentSlot] = nil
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
	updateSlotLabel()
	saveBtn.Text = "Saved!"
	task.wait(0.6)
	saveBtn.Text = "Save"
end)

returnBtn.MouseButton1Click:Connect(function()
	teleportToSlot(currentSlot)
end)

autoToggle.MouseButton1Click:Connect(function()
	autoReturnEnabled = not autoReturnEnabled
	if autoReturnEnabled then
		autoToggle.Text = "Auto\nReturn\nON"
		autoToggle.BackgroundColor3 = Color3.fromRGB(30, 140, 60)
		autoCycleIndex = 1
		lastReturn = tick()
	else
		autoToggle.Text = "Auto\nReturn\nOFF"
		autoToggle.BackgroundColor3 = Color3.fromRGB(140, 40, 40)
	end
end)

deathToggle.MouseButton1Click:Connect(function()
	autoReturnOnDeath = not autoReturnOnDeath
	deathToggle.Text = autoReturnOnDeath and "Death\nReturn\nON" or "Death\nReturn\nOFF"
	deathToggle.BackgroundColor3 = autoReturnOnDeath and Color3.fromRGB(30, 140, 60) or Color3.fromRGB(140, 40, 40)
end)

nearToggle.MouseButton1Click:Connect(function()
	nearOnly = not nearOnly
	if nearOnly then
		nearToggle.Text = "Near\nOnly\nON"
		nearToggle.BackgroundColor3 = Color3.fromRGB(30, 100, 140)
	else
		nearToggle.Text = "Near\nOnly\nOFF"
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

-- Record/Stop digabung (toggle)
recordBtn.MouseButton1Click:Connect(function()
	if isRecording then
		stopRecording()
	else
		startRecording()
	end
end)

-- Play / Stop toggle + lanjut dari posisi terakhir
playBtn.MouseButton1Click:Connect(function()
	if isPlaying then
		stopPlaying(true)   -- true = simpan progress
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
	stopPlaying(false)   -- false = reset progress
	pathData[currentSlot] = nil
	currentPath = nil
	currentPathIndex = 1
	updateSlotLabel()
end)

--------------------------- LOOPS ---------------------------
RunService.Heartbeat:Connect(function()
	if autoReturnEnabled and tick() - lastReturn >= autoReturnTime then
		local list = getRenamedSlots()
		if #list > 0 then
			if autoCycleIndex > #list then autoCycleIndex = 1 end
			teleportToSlot(list[autoCycleIndex])
			autoCycleIndex += 1
			lastReturn = tick()
		end
	end

	if nearOnly then
		local root = getRoot()
		if root then
			for _, m in pairs(worldMarkers) do
				if m and m.Parent then
					local visible = (m.Position - root.Position).Magnitude <= NEAR_DISTANCE
					m.Transparency = visible and 0.35 or 1
					local bill = m:FindFirstChildOfClass("BillboardGui")
					if bill then bill.Enabled = visible end
				end
			end
		end
	end
end)

LocalPlayer.CharacterAdded:Connect(function()
	if autoReturnOnDeath then
		task.wait(0.7)
		teleportToSlot(currentSlot)
	end
	stopRecording()
	stopPlaying()
end)

--------------------------- BUTTON PRESS EFFECT ---------------------------
local function addPressEffect(btn)
	local originalSize = btn.Size
	btn.MouseButton1Down:Connect(function()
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
switchPage("TP")
updateSlotLabel()
updateTimerLabel()
applyTransparency()
