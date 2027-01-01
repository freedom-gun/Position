--------------------------- SERVICES ---------------------------
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local TweenService = game:GetService("TweenService")
local LocalPlayer = Players.LocalPlayer

--------------------------- SETTINGS ---------------------------
local MAX_SLOTS = 50
local QUICK_SLOT_COUNT = 10
local currentSlot = 1
local currentPage = "TP"
local autoReturnEnabled = false
local autoReturnOnDeath = false
local autoReturnTime = 10
local isMinimized = false
local isMinAnimating = false
local isClosing = false
local guiTransparency = 0
local nearOnly = false
local showPathPreview = false
local NEAR_DISTANCE = 80
local NEAR_MIN = 10
local NEAR_MAX = 500
local NEAR_STEP = 10
local NEAR_CHECK_INTERVAL = 0.15
local MAX_PREVIEW_DOTS = 140

local PAUSE_LEVELS = { 0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10 }
local pauseLevelIndex = 1
local loopAcrossSlots = true

-- "lightable" (terang mirip Light Able UI Kit) | "cyber" (gelap neon)
local DEFAULT_THEME = "lightable"
local currentTheme = DEFAULT_THEME

local LANG_ORDER = { "en", "id", "es", "tl", "ru", "zh" }
local LANG_SHORT = { en = "EN", id = "ID", es = "ES", tl = "TL", ru = "RU", zh = "ZH" }
local currentLangIndex = 1
local currentLang = LANG_ORDER[currentLangIndex]

local LOCALES = {
	en = {
		title = "HamimSfy", autoPool = "Auto TP Pool : %d saved", delTp = "Del TP", resetShort = "Clr",
		save = "Save", tpNow = "TP Now", autoTpOff = "Auto TP\nOFF", autoTpOn = "Auto TP\nON",
		deathOff = "Respawn\nOFF", deathOn = "Respawn\nON", timer = "Timer : %ds", timerCount = "Timer : %ds (%ds)",
		timeMinus = "Time -", timePlus = "Time +", nearInfo = "Near Only : %dm (hide > %d)",
		nearOff = "Near Only\nOFF", nearOn = "Near Only\nON", wipeAllSlot = "Wipe all slot", wipeWalkAll = "Wipe All Slot",
		confirm3s = "Sure? %ds", cleared = "Done!", trans = "Transparency : %d%%",
		tpInfo = "Save : store current spot\nTP Now : jump to slot\nAuto TP : loop all saved slots\nRespawn : TP back after death\nNear Only : hide far markers\nWipe all slot : clear all TP (3s)",
		sharedSlot = "Walk Slot : %d (%s)", bankRange = "Bank : %d - %d", status = "Status : %s | Pts : %d",
		stats = "Dist : %d studs | Time : %.1fs | Pauses : %d", idle = "Idle", recording = "Rec",
		walking = "Walk", reversing = "PingPong", noPath = "Status : No path | Pts : 0",
		shortPath = "Status : Path too short", record = "Record", stopRec = "Stop Rec", play = "Play",
		pause = "Pause", reverse = "Reverse", loopOff = "Loop : OFF", loopOn = "Loop : ON",
		pauseStep = "Pause : %ds", previewOff = "Preview : OFF", previewOn = "Preview : ON",
		clearThisPath = "Clear this path",
		walkInfo = "Record : capture walk path\nPlay : run slot chain\nReverse : 1->N then N->1\nLoop : repeat 1->N->1\nPause : wait 0-10s at end\nPreview : show path dots",
		translate = "Lang : %s", themeBtn = "Theme : %s", themeLight = "Light Able", themeCyber = "Cyber",
		namePh = "Type name...", saved = "Saved!",
	},
	id = {
		title = "HamimSfy", autoPool = "Pool Auto TP : %d slot", delTp = "Hapus", resetShort = "Clr",
		save = "Simpan", tpNow = "TP Now", autoTpOff = "Auto TP\nOFF", autoTpOn = "Auto TP\nON",
		deathOff = "Respawn\nOFF", deathOn = "Respawn\nON", timer = "Timer : %ds", timerCount = "Timer : %ds (%ds)",
		timeMinus = "Waktu -", timePlus = "Waktu +", nearInfo = "Near Only : %dm (ilang > %d)",
		nearOff = "Near Only\nOFF", nearOn = "Near Only\nON", wipeAllSlot = "Wipe all slot", wipeWalkAll = "Wipe All Slot",
		confirm3s = "Yakin? %ds", cleared = "Beress!", trans = "Transparan : %d%%",
		tpInfo = "Simpan : rekam posisi sekarang\nTP Now : pindah ke slot aktif\nAuto TP : muter semua slot TP\nRespawn : balik TP habis mati\nNear Only : sembunyiin marker jauh\nWipe all slot : hapus semua TP (3d)",
		sharedSlot = "Slot Jalan : %d (%s)", bankRange = "Bank : %d - %d", status = "Status : %s | Titik : %d",
		stats = "Jarak : %dm | Durasi : %.1fd | Jeda : %d", idle = "Santai", recording = "Rekam",
		walking = "Jalan", reversing = "PP 1-N-1", noPath = "Status : Kosong | Titik : 0",
		shortPath = "Status : Kurang titik", record = "Rekam", stopRec = "Stop", play = "Jalan",
		pause = "Jeda", reverse = "Balik", loopOff = "Ulang : OFF", loopOn = "Ulang : ON",
		pauseStep = "Jeda : %dd", previewOff = "Intip : OFF", previewOn = "Intip : ON",
		clearThisPath = "Clear this path",
		walkInfo = "Rekam : rekam rute jalan\nJalan : putar rute berantai\nBalik : 1->N lalu N->1\nUlang : loop 1->N->1\nJeda : tunggu 0-10d di akhir\nIntip : tampilkan titik rute",
		translate = "Bahasa : %s", themeBtn = "Tema : %s", themeLight = "Light Able", themeCyber = "Cyber",
		namePh = "Ketik nama...", saved = "Aman!",
	},
}

local THEMES = {
	lightable = {
		mainBg = Color3.fromRGB(244, 248, 253),
		grad0 = Color3.fromRGB(248, 251, 255),
		gradMid = Color3.fromRGB(239, 246, 253),
		grad1 = Color3.fromRGB(228, 240, 252),
		headerBg = Color3.fromRGB(255, 255, 255),
		shimmer = Color3.fromRGB(24, 144, 255),
		border0 = Color3.fromRGB(24, 144, 255),
		borderMid = Color3.fromRGB(115, 198, 255),
		border1 = Color3.fromRGB(0, 196, 212),
		textMain = Color3.fromRGB(28, 42, 62),
		textMuted = Color3.fromRGB(106, 124, 148),
		textAccent = Color3.fromRGB(14, 126, 232),
		boxBg = Color3.fromRGB(255, 255, 255),
		btnNeutral = Color3.fromRGB(234, 242, 250),
		btnPrimary = Color3.fromRGB(24, 144, 255),
		btnDanger = Color3.fromRGB(226, 78, 96),
		btnOk = Color3.fromRGB(24, 176, 148),
		btnText = Color3.fromRGB(28, 42, 62),
		btnAccentText = Color3.fromRGB(255, 255, 255),
		strokeBtn = Color3.fromRGB(186, 214, 238),
		resizeBg = Color3.fromRGB(24, 144, 255),
		markerColor = Color3.fromRGB(24, 144, 255),
	},
	cyber = {
		mainBg = Color3.fromRGB(10, 16, 28),
		grad0 = Color3.fromRGB(14, 34, 58),
		gradMid = Color3.fromRGB(10, 18, 32),
		grad1 = Color3.fromRGB(24, 16, 46),
		headerBg = Color3.fromRGB(12, 22, 38),
		shimmer = Color3.fromRGB(0, 229, 255),
		border0 = Color3.fromRGB(0, 210, 255),
		borderMid = Color3.fromRGB(130, 72, 255),
		border1 = Color3.fromRGB(0, 255, 215),
		textMain = Color3.fromRGB(228, 248, 255),
		textMuted = Color3.fromRGB(140, 178, 208),
		textAccent = Color3.fromRGB(0, 229, 255),
		boxBg = Color3.fromRGB(8, 14, 24),
		btnNeutral = Color3.fromRGB(24, 38, 62),
		btnPrimary = Color3.fromRGB(0, 132, 188),
		btnDanger = Color3.fromRGB(168, 44, 82),
		btnOk = Color3.fromRGB(16, 136, 122),
		btnText = Color3.fromRGB(255, 255, 255),
		btnAccentText = Color3.fromRGB(255, 255, 255),
		strokeBtn = Color3.fromRGB(36, 206, 255),
		resizeBg = Color3.fromRGB(0, 175, 225),
		markerColor = Color3.fromRGB(0, 229, 255),
	},
}

local function tr(key)
	local dict = LOCALES[currentLang] or LOCALES.en
	return dict[key] or LOCALES.en[key] or key
end

local CACHE_DIR = "HamimSfyPositionSaver_Cache"
local CACHE_FILE = string.format("%s/place_%d_lightable.json", CACHE_DIR, game.PlaceId)
local hasFileApi = (type(writefile) == "function") and (type(readfile) == "function") and (type(isfile) == "function")

local savedPositions, tpNames, walkNames, worldMarkers = {}, {}, {}, {}
local pathPreviewParts, previewBySlot, previewCompletedSlots, pathData = {}, {}, {}, {}
local autoCycleIndex, lastReturn = 1, os.clock()

local isRecording, isPlaying, isReverseMode, isLooping = false, false, false, false
local recordConnection, playThread, lastSample = nil, nil, 0
local MIN_POINT_DIST = 1.5

for i = 1, MAX_SLOTS do
	tpNames[i] = "Slot " .. i
	walkNames[i] = "Slot " .. i
end

--------------------------- CACHE ---------------------------
local function cframeToArray(cf) return { cf:GetComponents() } end
local function arrayToCFrame(t)
	if type(t) == "table" and #t >= 12 then return CFrame.new(table.unpack(t, 1, 12)) end
	return nil
end

local function saveCache()
	if not hasFileApi then return false end
	return pcall(function()
		if type(makefolder) == "function" and (type(isfolder) ~= "function" or not isfolder(CACHE_DIR)) then
			makefolder(CACHE_DIR)
		end
		local posExport, tpExport, walkExport = {}, {}, {}
		for i = 1, MAX_SLOTS do
			if savedPositions[i] then posExport[tostring(i)] = cframeToArray(savedPositions[i]) end
			if tpNames[i] and tpNames[i] ~= ("Slot " .. i) then tpExport[tostring(i)] = tpNames[i] end
			if walkNames[i] and walkNames[i] ~= ("Slot " .. i) then walkExport[tostring(i)] = walkNames[i] end
		end
		writefile(CACHE_FILE, HttpService:JSONEncode({
			placeId = game.PlaceId, positions = posExport, tpNames = tpExport,
			walkNames = walkExport, nearDistance = NEAR_DISTANCE, lang = currentLang, theme = currentTheme,
		}))
	end)
end

local function loadCache()
	if not hasFileApi then return false end
	local ok, decoded = pcall(function()
		if not isfile(CACHE_FILE) then return nil end
		return HttpService:JSONDecode(readfile(CACHE_FILE))
	end)
	if not ok or type(decoded) ~= "table" then return false end
	if type(decoded.tpNames) == "table" then
		for k, v in pairs(decoded.tpNames) do
			local idx = tonumber(k)
			if idx and idx >= 1 and idx <= MAX_SLOTS and type(v) == "string" and v ~= "" then tpNames[idx] = v end
		end
	end
	if type(decoded.walkNames) == "table" then
		for k, v in pairs(decoded.walkNames) do
			local idx = tonumber(k)
			if idx and idx >= 1 and idx <= MAX_SLOTS and type(v) == "string" and v ~= "" then walkNames[idx] = v end
		end
	end
	if type(decoded.positions) == "table" then
		for k, t in pairs(decoded.positions) do
			local idx = tonumber(k)
			local cf = arrayToCFrame(t)
			if idx and idx >= 1 and idx <= MAX_SLOTS and cf then savedPositions[idx] = cf end
		end
	end
	if type(decoded.nearDistance) == "number" then
		NEAR_DISTANCE = math.clamp(math.floor(decoded.nearDistance), NEAR_MIN, NEAR_MAX)
	end
	if type(decoded.lang) == "string" and LOCALES[decoded.lang] then
		currentLang = decoded.lang
		for idx, code in ipairs(LANG_ORDER) do
			if code == currentLang then currentLangIndex = idx break end
		end
	end
	if type(decoded.theme) == "string" and THEMES[decoded.theme] then
		currentTheme = decoded.theme
	end
	return true
end

--------------------------- GUI ---------------------------
local guiParent = (function()
	local ok, res = pcall(function() return game:GetService("CoreGui") end)
	if ok and res then
		local testOk = pcall(function()
			local f = Instance.new("Folder"); f.Parent = res; f:Destroy()
		end)
		if testOk then return res end
	end
	return LocalPlayer:WaitForChild("PlayerGui")
end)()

local oldGui = guiParent:FindFirstChild("HamimSfyPositionSaver")
if oldGui then oldGui:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "HamimSfyPositionSaver"
gui.ResetOnSpawn = false
gui.DisplayOrder = 50
gui.Parent = guiParent

local FULL_SIZE = UDim2.new(0, 260, 0, 412)
local MINI_SIZE = UDim2.new(0, 134, 0, 34)
local MIN_W, MAX_W = 228, 460
local MIN_H, MAX_H = 260, 640

local main = Instance.new("Frame")
main.Size = FULL_SIZE
main.Position = UDim2.new(0, 20, 0, 70)
main.BackgroundColor3 = THEMES.lightable.mainBg
main.BackgroundTransparency = 0
main.BorderSizePixel = 0
main.Active = true
main.Draggable = true
main.ClipsDescendants = true
main.ZIndex = 2
main.Parent = gui
Instance.new("UICorner", main).CornerRadius = UDim.new(0, 12)

local mainGrad = Instance.new("UIGradient")
mainGrad.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, THEMES.lightable.grad0),
	ColorSequenceKeypoint.new(0.5, THEMES.lightable.gradMid),
	ColorSequenceKeypoint.new(1, THEMES.lightable.grad1),
})
mainGrad.Rotation = 135
mainGrad.Parent = main

local mainStroke = Instance.new("UIStroke")
mainStroke.Thickness = 1.6
mainStroke.Transparency = 0.15
mainStroke.Parent = main

local borderGrad = Instance.new("UIGradient")
borderGrad.Color = ColorSequence.new({
	ColorSequenceKeypoint.new(0, THEMES.lightable.border0),
	ColorSequenceKeypoint.new(0.5, THEMES.lightable.borderMid),
	ColorSequenceKeypoint.new(1, THEMES.lightable.border1),
})
borderGrad.Parent = mainStroke

local blackoutOverlay = Instance.new("Frame")
blackoutOverlay.Size = UDim2.new(1, 0, 1, 0)
blackoutOverlay.BackgroundColor3 = Color3.fromRGB(24, 144, 255)
blackoutOverlay.BackgroundTransparency = 1
blackoutOverlay.ZIndex = 60
blackoutOverlay.Visible = false
blackoutOverlay.Parent = main

local headerBar = Instance.new("Frame")
headerBar.Size = UDim2.new(1, 0, 0, 34)
headerBar.BackgroundColor3 = THEMES.lightable.headerBg
headerBar.BorderSizePixel = 0
headerBar.ClipsDescendants = true
headerBar.ZIndex = 8
headerBar.Parent = main

local headerDivider = Instance.new("Frame")
headerDivider.Size = UDim2.new(1, 0, 0, 1)
headerDivider.Position = UDim2.new(0, 0, 1, -1)
headerDivider.BackgroundColor3 = THEMES.lightable.strokeBtn
headerDivider.BackgroundTransparency = 0.35
headerDivider.BorderSizePixel = 0
headerDivider.ZIndex = 9
headerDivider.Parent = headerBar

local pageBtn = Instance.new("TextButton")
pageBtn.Size = UDim2.new(0, 46, 0, 24)
pageBtn.Position = UDim2.new(0, 6, 0, 5)
pageBtn.Text = "TP"
pageBtn.TextColor3 = Color3.new(1, 1, 1)
pageBtn.Font = Enum.Font.GothamBold
pageBtn.TextSize = 12
pageBtn.ZIndex = 12
pageBtn.Parent = headerBar
Instance.new("UICorner", pageBtn).CornerRadius = UDim.new(0, 6)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -116, 0, 26)
title.Position = UDim2.new(0, 56, 0, 4)
title.BackgroundTransparency = 1
title.Text = "HamimSfy"
title.TextColor3 = THEMES.lightable.textMain
title.TextSize = 13
title.Font = Enum.Font.GothamBlack
title.TextXAlignment = Enum.TextXAlignment.Center
title.ZIndex = 11
title.Parent = headerBar

local minBtn = Instance.new("TextButton")
minBtn.Size = UDim2.new(0, 28, 0, 24)
minBtn.Position = UDim2.new(1, -58, 0, 5)
minBtn.Text = "—"
minBtn.TextColor3 = Color3.new(1, 1, 1)
minBtn.Font = Enum.Font.GothamBold
minBtn.TextSize = 14
minBtn.ZIndex = 12
minBtn.Parent = headerBar
Instance.new("UICorner", minBtn).CornerRadius = UDim.new(0, 6)

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 24, 0, 24)
closeBtn.Position = UDim2.new(1, -28, 0, 5)
closeBtn.Text = "X"
closeBtn.TextColor3 = Color3.new(1, 1, 1)
closeBtn.Font = Enum.Font.GothamBold
closeBtn.TextSize = 12
closeBtn.ZIndex = 12
closeBtn.Parent = headerBar
Instance.new("UICorner", closeBtn).CornerRadius = UDim.new(0, 6)

local scroll = Instance.new("ScrollingFrame")
scroll.Size = UDim2.new(1, -8, 1, -46)
scroll.Position = UDim2.new(0, 4, 0, 38)
scroll.BackgroundTransparency = 1
scroll.BorderSizePixel = 0
scroll.ScrollBarThickness = 4
scroll.ZIndex = 6
scroll.CanvasSize = UDim2.new(0, 0, 0, 560)
scroll.Parent = main

local pageTP = Instance.new("Frame")
pageTP.Size = UDim2.new(1, -4, 0, 560)
pageTP.BackgroundTransparency = 1
pageTP.Parent = scroll

local pageWalk = Instance.new("Frame")
pageWalk.Size = UDim2.new(1, -4, 0, 558)
pageWalk.BackgroundTransparency = 1
pageWalk.Visible = false
pageWalk.Parent = scroll

local resizeHandle = Instance.new("TextButton")
resizeHandle.Size = UDim2.new(0, 20, 0, 20)
resizeHandle.Position = UDim2.new(1, -20, 1, -20)
resizeHandle.BackgroundColor3 = THEMES.lightable.resizeBg
resizeHandle.Text = "◢"
resizeHandle.TextColor3 = Color3.new(1, 1, 1)
resizeHandle.Font = Enum.Font.GothamBold
resizeHandle.TextSize = 12
resizeHandle.ZIndex = 30
resizeHandle.Parent = main
Instance.new("UICorner", resizeHandle).CornerRadius = UDim.new(0, 4)

local styledButtons = {}
local function styleBtn(btn, role, strokeColor)
	btn.ZIndex = 7
	local st = Instance.new("UIStroke")
	st.Color = strokeColor or THEMES.lightable.strokeBtn
	st.Thickness = 1
	st.Transparency = 0.2
	st.Parent = btn
	styledButtons[btn] = { role = role or "neutral", stroke = st, overrideRole = nil }
end
local function setBtnRole(btn, role)
	if styledButtons[btn] then styledButtons[btn].overrideRole = role end
end
local function clearBtnOverride(btn)
	if styledButtons[btn] then styledButtons[btn].overrideRole = nil end
end

--------------------------- TP PAGE ---------------------------
local slotLabel = Instance.new("TextLabel"); slotLabel.Size = UDim2.new(1, -12, 0, 20); slotLabel.Position = UDim2.new(0, 6, 0, 4); slotLabel.BackgroundTransparency = 1; slotLabel.Text = "Slot 1"; slotLabel.TextSize = 13; slotLabel.Font = Enum.Font.GothamBold; slotLabel.TextXAlignment = Enum.TextXAlignment.Left; slotLabel.ZIndex = 7; slotLabel.Parent = pageTP
local autoPoolLabel = Instance.new("TextLabel"); autoPoolLabel.Size = UDim2.new(1, -12, 0, 16); autoPoolLabel.Position = UDim2.new(0, 6, 0, 22); autoPoolLabel.BackgroundTransparency = 1; autoPoolLabel.Text = "Auto TP Pool : 0 saved"; autoPoolLabel.TextSize = 10; autoPoolLabel.Font = Enum.Font.Gotham; autoPoolLabel.TextXAlignment = Enum.TextXAlignment.Left; autoPoolLabel.ZIndex = 7; autoPoolLabel.Parent = pageTP

local slotMinus = Instance.new("TextButton"); slotMinus.Size = UDim2.new(0.48, -4, 0, 28); slotMinus.Position = UDim2.new(0, 6, 0, 42); slotMinus.Text = "◀ Slot"; slotMinus.Font = Enum.Font.GothamBold; slotMinus.TextSize = 12; slotMinus.Parent = pageTP; Instance.new("UICorner", slotMinus).CornerRadius = UDim.new(0, 7); styleBtn(slotMinus, "neutral")
local slotPlus = Instance.new("TextButton"); slotPlus.Size = UDim2.new(0.48, -4, 0, 28); slotPlus.Position = UDim2.new(0.5, 2, 0, 42); slotPlus.Text = "Slot ▶"; slotPlus.Font = Enum.Font.GothamBold; slotPlus.TextSize = 12; slotPlus.Parent = pageTP; Instance.new("UICorner", slotPlus).CornerRadius = UDim.new(0, 7); styleBtn(slotPlus, "neutral")

local renameBox = Instance.new("TextBox"); renameBox.Size = UDim2.new(0.56, -8, 0, 28); renameBox.Position = UDim2.new(0, 6, 0, 80); renameBox.PlaceholderText = "Type name..."; renameBox.Text = ""; renameBox.Font = Enum.Font.Gotham; renameBox.TextSize = 12; renameBox.ClearTextOnFocus = false; renameBox.ZIndex = 7; renameBox.Parent = pageTP; Instance.new("UICorner", renameBox).CornerRadius = UDim.new(0, 7); local renameStroke = Instance.new("UIStroke", renameBox)
local resetTpNameBtn = Instance.new("TextButton"); resetTpNameBtn.Size = UDim2.new(0.18, -2, 0, 28); resetTpNameBtn.Position = UDim2.new(0.56, 2, 0, 80); resetTpNameBtn.Text = "Clr"; resetTpNameBtn.Font = Enum.Font.GothamBold; resetTpNameBtn.TextSize = 10; resetTpNameBtn.Parent = pageTP; Instance.new("UICorner", resetTpNameBtn).CornerRadius = UDim.new(0, 7); styleBtn(resetTpNameBtn, "neutral")
local clearOneBtn = Instance.new("TextButton"); clearOneBtn.Size = UDim2.new(0.22, -2, 0, 28); clearOneBtn.Position = UDim2.new(0.75, 2, 0, 80); clearOneBtn.Text = "Del TP"; clearOneBtn.Font = Enum.Font.GothamBold; clearOneBtn.TextSize = 10; clearOneBtn.Parent = pageTP; Instance.new("UICorner", clearOneBtn).CornerRadius = UDim.new(0, 7); styleBtn(clearOneBtn, "danger")

local saveBtn = Instance.new("TextButton"); saveBtn.Size = UDim2.new(0.48, -4, 0, 32); saveBtn.Position = UDim2.new(0, 6, 0, 118); saveBtn.Text = "Save"; saveBtn.Font = Enum.Font.GothamBold; saveBtn.TextSize = 13; saveBtn.Parent = pageTP; Instance.new("UICorner", saveBtn).CornerRadius = UDim.new(0, 7); styleBtn(saveBtn, "primary")
local returnBtn = Instance.new("TextButton"); returnBtn.Size = UDim2.new(0.48, -4, 0, 32); returnBtn.Position = UDim2.new(0.5, 2, 0, 118); returnBtn.Text = "TP Now"; returnBtn.Font = Enum.Font.GothamBold; returnBtn.TextSize = 13; returnBtn.Parent = pageTP; Instance.new("UICorner", returnBtn).CornerRadius = UDim.new(0, 7); styleBtn(returnBtn, "ok")

local autoToggle = Instance.new("TextButton"); autoToggle.Size = UDim2.new(0.48, -4, 0, 36); autoToggle.Position = UDim2.new(0, 6, 0, 160); autoToggle.Text = "Auto TP\nOFF"; autoToggle.Font = Enum.Font.GothamBold; autoToggle.TextSize = 11; autoToggle.Parent = pageTP; Instance.new("UICorner", autoToggle).CornerRadius = UDim.new(0, 7); styleBtn(autoToggle, "danger")
local deathToggle = Instance.new("TextButton"); deathToggle.Size = UDim2.new(0.48, -4, 0, 36); deathToggle.Position = UDim2.new(0.5, 2, 0, 160); deathToggle.Text = "Respawn\nOFF"; deathToggle.Font = Enum.Font.GothamBold; deathToggle.TextSize = 11; deathToggle.Parent = pageTP; Instance.new("UICorner", deathToggle).CornerRadius = UDim.new(0, 7); styleBtn(deathToggle, "danger")

local timerLabel = Instance.new("TextLabel"); timerLabel.Size = UDim2.new(1, 0, 0, 16); timerLabel.Position = UDim2.new(0, 0, 0, 204); timerLabel.BackgroundTransparency = 1; timerLabel.Text = "Timer : 10s"; timerLabel.TextSize = 11; timerLabel.Font = Enum.Font.GothamBold; timerLabel.ZIndex = 7; timerLabel.Parent = pageTP
local timerMinus = Instance.new("TextButton"); timerMinus.Size = UDim2.new(0.48, -4, 0, 28); timerMinus.Position = UDim2.new(0, 6, 0, 222); timerMinus.Text = "Time -"; timerMinus.Font = Enum.Font.GothamBold; timerMinus.TextSize = 12; timerMinus.Parent = pageTP; Instance.new("UICorner", timerMinus).CornerRadius = UDim.new(0, 7); styleBtn(timerMinus, "neutral")
local timerPlus = Instance.new("TextButton"); timerPlus.Size = UDim2.new(0.48, -4, 0, 28); timerPlus.Position = UDim2.new(0.5, 2, 0, 222); timerPlus.Text = "Time +"; timerPlus.Font = Enum.Font.GothamBold; timerPlus.TextSize = 12; timerPlus.Parent = pageTP; Instance.new("UICorner", timerPlus).CornerRadius = UDim.new(0, 7); styleBtn(timerPlus, "neutral")

local nearInfoLabel = Instance.new("TextLabel"); nearInfoLabel.Size = UDim2.new(1, -12, 0, 16); nearInfoLabel.Position = UDim2.new(0, 6, 0, 258); nearInfoLabel.BackgroundTransparency = 1; nearInfoLabel.Text = "Near Only : 80m (hide > 80)"; nearInfoLabel.TextSize = 10; nearInfoLabel.Font = Enum.Font.GothamBold; nearInfoLabel.TextXAlignment = Enum.TextXAlignment.Left; nearInfoLabel.ZIndex = 7; nearInfoLabel.Parent = pageTP
local nearToggle = Instance.new("TextButton"); nearToggle.Size = UDim2.new(0.56, -8, 0, 34); nearToggle.Position = UDim2.new(0, 6, 0, 276); nearToggle.Text = "Near Only\nOFF"; nearToggle.Font = Enum.Font.GothamBold; nearToggle.TextSize = 10; nearToggle.Parent = pageTP; Instance.new("UICorner", nearToggle).CornerRadius = UDim.new(0, 7); styleBtn(nearToggle, "primary")
local nearMinus = Instance.new("TextButton"); nearMinus.Size = UDim2.new(0.18, -2, 0, 34); nearMinus.Position = UDim2.new(0.56, 2, 0, 276); nearMinus.Text = "-10"; nearMinus.Font = Enum.Font.GothamBold; nearMinus.TextSize = 10; nearMinus.Parent = pageTP; Instance.new("UICorner", nearMinus).CornerRadius = UDim.new(0, 7); styleBtn(nearMinus, "neutral")
local nearPlus = Instance.new("TextButton"); nearPlus.Size = UDim2.new(0.22, -2, 0, 34); nearPlus.Position = UDim2.new(0.75, 2, 0, 276); nearPlus.Text = "+10"; nearPlus.Font = Enum.Font.GothamBold; nearPlus.TextSize = 10; nearPlus.Parent = pageTP; Instance.new("UICorner", nearPlus).CornerRadius = UDim.new(0, 7); styleBtn(nearPlus, "neutral")

local clearAllBtn = Instance.new("TextButton"); clearAllBtn.Size = UDim2.new(1, -12, 0, 32); clearAllBtn.Position = UDim2.new(0, 6, 0, 316); clearAllBtn.Text = "Wipe all slot"; clearAllBtn.Font = Enum.Font.GothamBold; clearAllBtn.TextSize = 12; clearAllBtn.Parent = pageTP; Instance.new("UICorner", clearAllBtn).CornerRadius = UDim.new(0, 7); styleBtn(clearAllBtn, "danger")

local transTitle = Instance.new("TextLabel"); transTitle.Size = UDim2.new(1, -12, 0, 16); transTitle.Position = UDim2.new(0, 6, 0, 354); transTitle.BackgroundTransparency = 1; transTitle.Text = "Transparency : 0%"; transTitle.TextSize = 11; transTitle.Font = Enum.Font.Gotham; transTitle.ZIndex = 7; transTitle.Parent = pageTP
local sliderTrack = Instance.new("Frame"); sliderTrack.Size = UDim2.new(1, -12, 0, 8); sliderTrack.Position = UDim2.new(0, 6, 0, 374); sliderTrack.BorderSizePixel = 0; sliderTrack.ZIndex = 7; sliderTrack.Parent = pageTP; Instance.new("UICorner", sliderTrack).CornerRadius = UDim.new(1, 0)
local sliderFill = Instance.new("Frame"); sliderFill.Size = UDim2.new(0, 0, 1, 0); sliderFill.BorderSizePixel = 0; sliderFill.ZIndex = 8; sliderFill.Parent = sliderTrack; Instance.new("UICorner", sliderFill).CornerRadius = UDim.new(1, 0)
local sliderKnob = Instance.new("Frame"); sliderKnob.Size = UDim2.new(0, 18, 0, 18); sliderKnob.Position = UDim2.new(0, -9, 0.5, -9); sliderKnob.BorderSizePixel = 0; sliderKnob.ZIndex = 9; sliderKnob.Parent = sliderTrack; Instance.new("UICorner", sliderKnob).CornerRadius = UDim.new(1, 0); local knobStroke = Instance.new("UIStroke", sliderKnob)

local tpTranslateBtn = Instance.new("TextButton"); tpTranslateBtn.Size = UDim2.new(0.48, -4, 0, 30); tpTranslateBtn.Position = UDim2.new(0, 6, 0, 392); tpTranslateBtn.Text = "Lang : EN"; tpTranslateBtn.Font = Enum.Font.GothamBold; tpTranslateBtn.TextSize = 11; tpTranslateBtn.Parent = pageTP; Instance.new("UICorner", tpTranslateBtn).CornerRadius = UDim.new(0, 7); styleBtn(tpTranslateBtn, "primary")
local themeBtn = Instance.new("TextButton"); themeBtn.Size = UDim2.new(0.48, -4, 0, 30); themeBtn.Position = UDim2.new(0.5, 2, 0, 392); themeBtn.Text = "Theme : Light Able"; themeBtn.Font = Enum.Font.GothamBold; themeBtn.TextSize = 11; themeBtn.Parent = pageTP; Instance.new("UICorner", themeBtn).CornerRadius = UDim.new(0, 7); styleBtn(themeBtn, "neutral")

local info = Instance.new("TextLabel"); info.Size = UDim2.new(1, -12, 0, 118); info.Position = UDim2.new(0, 6, 0, 430); info.BackgroundTransparency = 1; info.Text = ""; info.TextSize = 10; info.Font = Enum.Font.Gotham; info.TextXAlignment = Enum.TextXAlignment.Left; info.TextYAlignment = Enum.TextYAlignment.Top; info.TextWrapped = true; info.ZIndex = 7; info.Parent = pageTP

--------------------------- WALK PAGE ---------------------------
local pathSlotLabel = Instance.new("TextLabel"); pathSlotLabel.Size = UDim2.new(0.62, -6, 0, 20); pathSlotLabel.Position = UDim2.new(0, 6, 0, 4); pathSlotLabel.BackgroundTransparency = 1; pathSlotLabel.Text = "Walk Slot : 1 (Slot 1)"; pathSlotLabel.TextSize = 13; pathSlotLabel.Font = Enum.Font.GothamBold; pathSlotLabel.TextXAlignment = Enum.TextXAlignment.Left; pathSlotLabel.ZIndex = 7; pathSlotLabel.Parent = pageWalk
local pathBankLabel = Instance.new("TextLabel"); pathBankLabel.Size = UDim2.new(0.36, -6, 0, 16); pathBankLabel.Position = UDim2.new(0.63, 0, 0, 6); pathBankLabel.BackgroundTransparency = 1; pathBankLabel.Text = "Bank : 1 - 10"; pathBankLabel.TextSize = 10; pathBankLabel.Font = Enum.Font.GothamBold; pathBankLabel.TextXAlignment = Enum.TextXAlignment.Right; pathBankLabel.ZIndex = 7; pathBankLabel.Parent = pageWalk
local pathStatus = Instance.new("TextLabel"); pathStatus.Size = UDim2.new(1, -12, 0, 16); pathStatus.Position = UDim2.new(0, 6, 0, 24); pathStatus.BackgroundTransparency = 1; pathStatus.Text = "Status : Idle | Pts : 0"; pathStatus.TextSize = 11; pathStatus.Font = Enum.Font.Gotham; pathStatus.TextXAlignment = Enum.TextXAlignment.Left; pathStatus.ZIndex = 7; pathStatus.Parent = pageWalk
local pathStatsLabel = Instance.new("TextLabel"); pathStatsLabel.Size = UDim2.new(1, -12, 0, 15); pathStatsLabel.Position = UDim2.new(0, 6, 0, 40); pathStatsLabel.BackgroundTransparency = 1; pathStatsLabel.Text = "Dist : 0 studs | Time : 0.0s | Pauses : 0"; pathStatsLabel.TextSize = 10; pathStatsLabel.Font = Enum.Font.Gotham; pathStatsLabel.TextXAlignment = Enum.TextXAlignment.Left; pathStatsLabel.ZIndex = 7; pathStatsLabel.Parent = pageWalk

local quickSlotButtons = {}
for i = 1, QUICK_SLOT_COUNT do
	local col, row = (i - 1) % 5, math.floor((i - 1) / 5)
	local btn = Instance.new("TextButton"); btn.Size = UDim2.new(0.192, -2, 0, 25); btn.Position = UDim2.new(0.02 + col * 0.196, 0, 0, 60 + row * 29); btn.Text = tostring(i); btn.Font = Enum.Font.GothamBold; btn.TextSize = 11; btn.Parent = pageWalk; Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6); styleBtn(btn, "neutral"); quickSlotButtons[i] = btn
end

local pathSlotMinus = Instance.new("TextButton"); pathSlotMinus.Size = UDim2.new(0.48, -4, 0, 28); pathSlotMinus.Position = UDim2.new(0, 6, 0, 120); pathSlotMinus.Text = "◀"; pathSlotMinus.Font = Enum.Font.GothamBold; pathSlotMinus.TextSize = 14; pathSlotMinus.Parent = pageWalk; Instance.new("UICorner", pathSlotMinus).CornerRadius = UDim.new(0, 7); styleBtn(pathSlotMinus, "neutral")
local pathSlotPlus = Instance.new("TextButton"); pathSlotPlus.Size = UDim2.new(0.48, -4, 0, 28); pathSlotPlus.Position = UDim2.new(0.5, 2, 0, 120); pathSlotPlus.Text = "▶"; pathSlotPlus.Font = Enum.Font.GothamBold; pathSlotPlus.TextSize = 14; pathSlotPlus.Parent = pageWalk; Instance.new("UICorner", pathSlotPlus).CornerRadius = UDim.new(0, 7); styleBtn(pathSlotPlus, "neutral")

local pathRenameBox = Instance.new("TextBox"); pathRenameBox.Size = UDim2.new(0.76, -8, 0, 28); pathRenameBox.Position = UDim2.new(0, 6, 0, 155); pathRenameBox.PlaceholderText = "Type name..."; pathRenameBox.Text = ""; pathRenameBox.Font = Enum.Font.Gotham; pathRenameBox.TextSize = 12; pathRenameBox.ClearTextOnFocus = false; pathRenameBox.ZIndex = 7; pathRenameBox.Parent = pageWalk; Instance.new("UICorner", pathRenameBox).CornerRadius = UDim.new(0, 7); local pathRenameStroke = Instance.new("UIStroke", pathRenameBox)
local resetWalkNameBtn = Instance.new("TextButton"); resetWalkNameBtn.Size = UDim2.new(0.2, -2, 0, 28); resetWalkNameBtn.Position = UDim2.new(0.77, 2, 0, 155); resetWalkNameBtn.Text = "Clr"; resetWalkNameBtn.Font = Enum.Font.GothamBold; resetWalkNameBtn.TextSize = 10; resetWalkNameBtn.Parent = pageWalk; Instance.new("UICorner", resetWalkNameBtn).CornerRadius = UDim.new(0, 7); styleBtn(resetWalkNameBtn, "neutral")

local recordBtn = Instance.new("TextButton"); recordBtn.Size = UDim2.new(1, -12, 0, 34); recordBtn.Position = UDim2.new(0, 6, 0, 190); recordBtn.Text = "Record"; recordBtn.Font = Enum.Font.GothamBold; recordBtn.TextSize = 13; recordBtn.Parent = pageWalk; Instance.new("UICorner", recordBtn).CornerRadius = UDim.new(0, 7); styleBtn(recordBtn, "danger")
local playBtn = Instance.new("TextButton"); playBtn.Size = UDim2.new(0.48, -4, 0, 34); playBtn.Position = UDim2.new(0, 6, 0, 231); playBtn.Text = "Play"; playBtn.Font = Enum.Font.GothamBold; playBtn.TextSize = 12; playBtn.Parent = pageWalk; Instance.new("UICorner", playBtn).CornerRadius = UDim.new(0, 7); styleBtn(playBtn, "ok")
local reverseBtn = Instance.new("TextButton"); reverseBtn.Size = UDim2.new(0.48, -4, 0, 34); reverseBtn.Position = UDim2.new(0.5, 2, 0, 231); reverseBtn.Text = "Reverse"; reverseBtn.Font = Enum.Font.GothamBold; reverseBtn.TextSize = 12; reverseBtn.Parent = pageWalk; Instance.new("UICorner", reverseBtn).CornerRadius = UDim.new(0, 7); styleBtn(reverseBtn, "primary")
local loopBtn = Instance.new("TextButton"); loopBtn.Size = UDim2.new(0.48, -4, 0, 32); loopBtn.Position = UDim2.new(0, 6, 0, 272); loopBtn.Text = "Loop : OFF"; loopBtn.Font = Enum.Font.GothamBold; loopBtn.TextSize = 11; loopBtn.Parent = pageWalk; Instance.new("UICorner", loopBtn).CornerRadius = UDim.new(0, 7); styleBtn(loopBtn, "neutral")
local addPauseBtn = Instance.new("TextButton"); addPauseBtn.Size = UDim2.new(0.48, -4, 0, 32); addPauseBtn.Position = UDim2.new(0.5, 2, 0, 272); addPauseBtn.Text = "Pause : 0s"; addPauseBtn.Font = Enum.Font.GothamBold; addPauseBtn.TextSize = 11; addPauseBtn.Parent = pageWalk; Instance.new("UICorner", addPauseBtn).CornerRadius = UDim.new(0, 7); styleBtn(addPauseBtn, "primary")
local previewBtn = Instance.new("TextButton"); previewBtn.Size = UDim2.new(1, -12, 0, 30); previewBtn.Position = UDim2.new(0, 6, 0, 311); previewBtn.Text = "Preview : OFF"; previewBtn.Font = Enum.Font.GothamBold; previewBtn.TextSize = 11; previewBtn.Parent = pageWalk; Instance.new("UICorner", previewBtn).CornerRadius = UDim.new(0, 7); styleBtn(previewBtn, "neutral")
local clearPathBtn = Instance.new("TextButton"); clearPathBtn.Size = UDim2.new(0.48, -4, 0, 32); clearPathBtn.Position = UDim2.new(0, 6, 0, 348); clearPathBtn.Text = "Clear this path"; clearPathBtn.Font = Enum.Font.GothamBold; clearPathBtn.TextSize = 10; clearPathBtn.Parent = pageWalk; Instance.new("UICorner", clearPathBtn).CornerRadius = UDim.new(0, 7); styleBtn(clearPathBtn, "danger")
local wipeWalkAllBtn = Instance.new("TextButton"); wipeWalkAllBtn.Size = UDim2.new(0.48, -4, 0, 32); wipeWalkAllBtn.Position = UDim2.new(0.5, 2, 0, 348); wipeWalkAllBtn.Text = "Wipe All Slot"; wipeWalkAllBtn.Font = Enum.Font.GothamBold; wipeWalkAllBtn.TextSize = 10; wipeWalkAllBtn.Parent = pageWalk; Instance.new("UICorner", wipeWalkAllBtn).CornerRadius = UDim.new(0, 7); styleBtn(wipeWalkAllBtn, "danger")

local pathInfo = Instance.new("TextLabel"); pathInfo.Size = UDim2.new(1, -12, 0, 118); pathInfo.Position = UDim2.new(0, 6, 0, 390); pathInfo.BackgroundTransparency = 1; pathInfo.Text = ""; pathInfo.TextSize = 10; pathInfo.Font = Enum.Font.Gotham; pathInfo.TextXAlignment = Enum.TextXAlignment.Left; pathInfo.TextYAlignment = Enum.TextYAlignment.Top; pathInfo.TextWrapped = true; pathInfo.ZIndex = 7; pathInfo.Parent = pageWalk

local fadeElements = {
	slotMinus, slotPlus, renameBox, resetTpNameBtn, clearOneBtn, saveBtn, returnBtn, autoToggle, deathToggle,
	timerMinus, timerPlus, nearToggle, nearMinus, nearPlus, clearAllBtn, tpTranslateBtn, themeBtn,
	pathSlotMinus, pathSlotPlus, recordBtn, playBtn, reverseBtn, loopBtn, addPauseBtn, previewBtn,
	clearPathBtn, wipeWalkAllBtn, pathRenameBox, resetWalkNameBtn
}
for _, btn in ipairs(quickSlotButtons) do table.insert(fadeElements, btn) end

--------------------------- HELPERS & THEME ---------------------------
local function getRoot() local c = LocalPlayer.Character; return c and c:FindFirstChild("HumanoidRootPart") end
local function getHumanoid() local c = LocalPlayer.Character; return c and c:FindFirstChildOfClass("Humanoid") end
local function getSavedTpSlots()
	local t = {}; for i = 1, MAX_SLOTS do if savedPositions[i] then table.insert(t, i) end end; return t
end
local function getOrderedPathSlots(startSlot)
	local t = {}
	for i = startSlot, MAX_SLOTS do if pathData[i] and #pathData[i] >= 2 then table.insert(t, i) end end
	if #t == 0 then for i = 1, MAX_SLOTS do if pathData[i] and #pathData[i] >= 2 then table.insert(t, i) end end end
	return t
end
local function getCurrentPauseSec() return PAUSE_LEVELS[pauseLevelIndex] or 0 end

local function computePathStats(slot)
	local raw = pathData[slot]
	if type(raw) ~= "table" or #raw < 2 then return 0, 0, 0 end
	local dist, pauses, firstTime, lastTime = 0, 0, nil, nil
	for i, pt in ipairs(raw) do
		if type(pt) == "table" then
			if pt.pause and pt.pause > 0 then pauses += 1 end
			if type(pt.time) == "number" then if not firstTime then firstTime = pt.time end; lastTime = pt.time end
			if i > 1 then
				local prev = raw[i - 1]
				local cfA = (typeof(prev) == "CFrame") and prev or (type(prev) == "table" and prev.cf)
				local cfB = (typeof(pt) == "CFrame") and pt or pt.cf
				if cfA and cfB then dist += (cfB.Position - cfA.Position).Magnitude end
			end
		end
	end
	local dur = (firstTime and lastTime and lastTime >= firstTime) and (lastTime - firstTime) or 0
	return math.floor(dist + 0.5), dur, pauses
end

local function applyTransparency()
	guiTransparency = math.clamp(tonumber(guiTransparency) or 0, 0, 80)
	local t = guiTransparency / 100
	main.BackgroundTransparency = t
	headerBar.BackgroundTransparency = math.clamp(t * 0.5, 0, 0.7)
	for _, el in ipairs(fadeElements) do
		if el and el.Parent then
			el.BackgroundTransparency = t
			if el:IsA("TextButton") or el:IsA("TextBox") then el.TextTransparency = 0 end
		end
	end
	transTitle.Text = string.format(tr("trans"), guiTransparency)
	local pct = guiTransparency / 100
	sliderFill.Size = UDim2.new(pct, 0, 1, 0)
	sliderKnob.Position = UDim2.new(pct, -9, 0.5, -9)
end

local function applyTheme()
	local th = THEMES[currentTheme] or THEMES.lightable

	main.BackgroundColor3 = th.mainBg
	mainGrad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, th.grad0),
		ColorSequenceKeypoint.new(0.5, th.gradMid),
		ColorSequenceKeypoint.new(1, th.grad1),
	})
	headerBar.BackgroundColor3 = th.headerBg
	headerDivider.BackgroundColor3 = th.strokeBtn
	borderGrad.Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, th.border0),
		ColorSequenceKeypoint.new(0.5, th.borderMid),
		ColorSequenceKeypoint.new(1, th.border1),
	})
	resizeHandle.BackgroundColor3 = th.resizeBg
	for _, lbl in ipairs({ title, timerLabel, pathSlotLabel, pathStatus }) do lbl.TextColor3 = th.textMain end
	for _, lbl in ipairs({ autoPoolLabel, transTitle, info, pathInfo }) do lbl.TextColor3 = th.textMuted end
	for _, lbl in ipairs({ nearInfoLabel, pathBankLabel, pathStatsLabel }) do lbl.TextColor3 = th.textAccent end

	renameBox.BackgroundColor3 = th.boxBg; renameBox.TextColor3 = th.textMain; renameBox.PlaceholderColor3 = th.textMuted; renameStroke.Color = th.strokeBtn
	pathRenameBox.BackgroundColor3 = th.boxBg; pathRenameBox.TextColor3 = th.textMain; pathRenameBox.PlaceholderColor3 = th.textMuted; pathRenameStroke.Color = th.strokeBtn
	sliderTrack.BackgroundColor3 = th.boxBg; sliderFill.BackgroundColor3 = th.textAccent; sliderKnob.BackgroundColor3 = th.btnPrimary; knobStroke.Color = th.boxBg

	pageBtn.BackgroundColor3 = (currentPage == "TP") and th.btnPrimary or th.btnOk
	minBtn.BackgroundColor3 = th.btnPrimary
	closeBtn.BackgroundColor3 = th.btnDanger

	for btn, data in pairs(styledButtons) do
		local effRole = data.overrideRole or data.role
		if data.stroke then data.stroke.Color = th.strokeBtn end
		if effRole == "primary" then
			btn.BackgroundColor3 = th.btnPrimary
			btn.TextColor3 = th.btnAccentText
		elseif effRole == "danger" then
			btn.BackgroundColor3 = th.btnDanger
			btn.TextColor3 = th.btnAccentText
		elseif effRole == "ok" then
			btn.BackgroundColor3 = th.btnOk
			btn.TextColor3 = th.btnAccentText
		else
			btn.BackgroundColor3 = th.btnNeutral
			btn.TextColor3 = th.btnText
		end
	end
end

local function updateTimerLabel()
	local th = THEMES[currentTheme] or THEMES.lightable
	if autoReturnEnabled then
		local rem = math.max(0, math.ceil(autoReturnTime - (os.clock() - lastReturn)))
		timerLabel.Text = string.format(tr("timerCount"), autoReturnTime, rem)
		timerLabel.TextColor3 = th.textAccent
	else
		timerLabel.Text = string.format(tr("timer"), autoReturnTime)
		timerLabel.TextColor3 = th.textMain
	end
end
local function updateNearLabel() nearInfoLabel.Text = string.format(tr("nearInfo"), NEAR_DISTANCE, NEAR_DISTANCE) end

--------------------------- PREVIEW PER-SLOT (ANTI-LAG) ---------------------------
local function clearPathPreview()
	for _, p in ipairs(pathPreviewParts) do if p then p:Destroy() end end
	table.clear(pathPreviewParts); table.clear(previewBySlot); table.clear(previewCompletedSlots)
end
local function setPreviewSlotVisible(slot, visible)
	local parts = previewBySlot[slot]; if not parts then return end
	for _, dot in ipairs(parts) do
		if dot and dot.Parent then
			dot.Transparency = visible and ((slot == currentSlot) and 0.15 or 0.45) or 1
			local bill = dot:FindFirstChildOfClass("BillboardGui"); if bill then bill.Enabled = visible end
		end
	end
end
local function resetPreviewVisibilityForLoop()
	table.clear(previewCompletedSlots)
	for slot in pairs(previewBySlot) do setPreviewSlotVisible(slot, showPathPreview) end
end
local function onPlaybackReachedSlot(slot, isReversePass)
	if not showPathPreview or not slot then return end
	if not isReversePass then
		if slot > 1 then
			for prev = 1, slot - 1 do
				if not previewCompletedSlots[prev] then previewCompletedSlots[prev] = true; setPreviewSlotVisible(prev, false) end
			end
		end
		setPreviewSlotVisible(slot, true)
	else
		previewCompletedSlots[slot] = nil; setPreviewSlotVisible(slot, true)
	end
end
local function rebuildPathPreview()
	local th = THEMES[currentTheme] or THEMES.lightable
	clearPathPreview(); if not showPathPreview then return end
	for slot = 1, MAX_SLOTS do
		local raw = pathData[slot]
		if raw and #raw >= 2 then
			local step = math.max(1, math.ceil(#raw / MAX_PREVIEW_DOTS))
			local isActive = (slot == currentSlot)
			local slotParts = {}
			for i = 1, #raw, step do
				local pt = raw[i]
				local cf = (typeof(pt) == "CFrame") and pt or (type(pt) == "table" and pt.cf)
				if cf then
					local dot = Instance.new("Part")
					dot.Size = isActive and Vector3.new(0.55, 0.55, 0.55) or Vector3.new(0.4, 0.4, 0.4)
					dot.Anchored = true; dot.CanCollide = false; dot.Material = Enum.Material.Neon
					dot.Color = (type(pt) == "table" and pt.pause and pt.pause > 0) and Color3.fromRGB(235, 185, 65) or (isActive and th.markerColor or th.btnOk)
					dot.Transparency = isActive and 0.15 or 0.45
					dot.CFrame = cf * CFrame.new(0, 1.2, 0); dot.Name = "HamimSfyPathDot_" .. slot; dot.Parent = workspace
					if i == 1 then
						local bill = Instance.new("BillboardGui"); bill.Size = UDim2.new(0, 96, 0, 22); bill.StudsOffset = Vector3.new(0, 1.6, 0); bill.AlwaysOnTop = true; bill.Parent = dot
						local lbl = Instance.new("TextLabel"); lbl.Size = UDim2.new(1, 0, 1, 0); lbl.BackgroundTransparency = 1; lbl.Text = "S" .. slot .. " · " .. (walkNames[slot] or ("Slot " .. slot)); lbl.TextColor3 = th.textMain; lbl.TextStrokeTransparency = 0.65; lbl.Font = Enum.Font.GothamBold; lbl.TextSize = 11; lbl.Parent = bill
					end
					table.insert(slotParts, dot); table.insert(pathPreviewParts, dot)
				end
			end
			previewBySlot[slot] = slotParts
		end
	end
end

local syncingNameBoxes = false
local function syncNameBoxes()
	syncingNameBoxes = true
	renameBox.Text = (tpNames[currentSlot] == "Slot " .. currentSlot) and "" or (tpNames[currentSlot] or "")
	pathRenameBox.Text = (walkNames[currentSlot] == "Slot " .. currentSlot) and "" or (walkNames[currentSlot] or "")
	syncingNameBoxes = false
end

local function refreshQuickSlotButtons()
	local th = THEMES[currentTheme] or THEMES.lightable
	local pageStart = math.floor((currentSlot - 1) / QUICK_SLOT_COUNT) * QUICK_SLOT_COUNT + 1
	local pageEnd = math.min(MAX_SLOTS, pageStart + QUICK_SLOT_COUNT - 1)
	pathBankLabel.Text = string.format(tr("bankRange"), pageStart, pageEnd)
	for i, btn in ipairs(quickSlotButtons) do
		local slotNum = pageStart + i - 1; btn.Text = tostring(slotNum)
		local infoObj = styledButtons[btn]; local hasPath = pathData[slotNum] and #pathData[slotNum] >= 2
		if slotNum == currentSlot then
			btn.BackgroundColor3 = th.btnPrimary; btn.TextColor3 = th.btnAccentText
			if infoObj and infoObj.stroke then infoObj.stroke.Color = th.btnPrimary; infoObj.stroke.Transparency = 0.1 end
		elseif hasPath then
			btn.BackgroundColor3 = th.btnOk; btn.TextColor3 = th.btnAccentText
			if infoObj and infoObj.stroke then infoObj.stroke.Color = th.btnOk; infoObj.stroke.Transparency = 0.25 end
		else
			btn.BackgroundColor3 = th.btnNeutral; btn.TextColor3 = th.btnText
			if infoObj and infoObj.stroke then infoObj.stroke.Color = th.strokeBtn; infoObj.stroke.Transparency = 0.45 end
		end
	end
end

local function updateSlotLabel()
	local th = THEMES[currentTheme] or THEMES.lightable
	local tpName, walkName = tpNames[currentSlot] or ("Slot " .. currentSlot), walkNames[currentSlot] or ("Slot " .. currentSlot)
	slotLabel.Text = savedPositions[currentSlot] and (tpName .. "  ✓") or tpName
	slotLabel.TextColor3 = savedPositions[currentSlot] and th.textAccent or th.textMain
	autoPoolLabel.Text = string.format(tr("autoPool"), #getSavedTpSlots())
	pathSlotLabel.Text = string.format(tr("sharedSlot"), currentSlot, walkName); pathSlotLabel.TextColor3 = th.textMain
	local pts = pathData[currentSlot] and #pathData[currentSlot] or 0
	local st = isRecording and tr("recording") or (isPlaying and (isReverseMode and tr("reversing") or tr("walking")) or tr("idle"))
	pathStatus.Text = string.format(tr("status"), st, pts)
	local dist, dur, pauses = computePathStats(currentSlot)
	pathStatsLabel.Text = string.format(tr("stats"), dist, dur, pauses)
	refreshQuickSlotButtons()
end

local function refreshLanguageUI()
	local shortCode = LANG_SHORT[currentLang] or string.upper(currentLang)
	local themeName = (currentTheme == "cyber") and tr("themeCyber") or tr("themeLight")
	title.Text = tr("title"); renameBox.PlaceholderText = tr("namePh"); pathRenameBox.PlaceholderText = tr("namePh")
	resetTpNameBtn.Text = tr("resetShort"); resetWalkNameBtn.Text = tr("resetShort"); clearOneBtn.Text = tr("delTp")
	saveBtn.Text = tr("save"); returnBtn.Text = tr("tpNow")
	autoToggle.Text = autoReturnEnabled and tr("autoTpOn") or tr("autoTpOff")
	deathToggle.Text = autoReturnOnDeath and tr("deathOn") or tr("deathOff")
	timerMinus.Text = tr("timeMinus"); timerPlus.Text = tr("timePlus")
	nearToggle.Text = nearOnly and tr("nearOn") or tr("nearOff")
	clearAllBtn.Text = tr("wipeAllSlot"); wipeWalkAllBtn.Text = tr("wipeWalkAll")
	tpTranslateBtn.Text = string.format(tr("translate"), shortCode); themeBtn.Text = string.format(tr("themeBtn"), themeName)
	info.Text = tr("tpInfo"); pathInfo.Text = tr("walkInfo")
	recordBtn.Text = isRecording and tr("stopRec") or tr("record")
	playBtn.Text = isPlaying and not isReverseMode and tr("pause") or tr("play")
	reverseBtn.Text = isPlaying and isReverseMode and tr("pause") or tr("reverse")
	loopBtn.Text = isLooping and tr("loopOn") or tr("loopOff")
	addPauseBtn.Text = string.format(tr("pauseStep"), getCurrentPauseSec())
	previewBtn.Text = showPathPreview and tr("previewOn") or tr("previewOff")
	clearPathBtn.Text = tr("clearThisPath")
	updateNearLabel(); applyTheme(); applyTransparency(); updateTimerLabel(); updateSlotLabel()
end

local function removeMarker(slot) if worldMarkers[slot] then worldMarkers[slot]:Destroy(); worldMarkers[slot] = nil end end
local function clearAllMarkers() for s, m in pairs(worldMarkers) do if m then m:Destroy() end; worldMarkers[s] = nil end end
local function createOrUpdateMarker(slot, cframe)
	local th = THEMES[currentTheme] or THEMES.lightable
	removeMarker(slot)
	local part = Instance.new("Part"); part.Size = Vector3.new(1.1, 1.1, 1.1); part.Anchored = true; part.CanCollide = false; part.Material = Enum.Material.Neon; part.Color = th.markerColor; part.Transparency = 0.35; part.CFrame = cframe * CFrame.new(0, 3, 0); part.Name = "HamimSfyMarker_" .. slot; part.Parent = workspace
	local bill = Instance.new("BillboardGui"); bill.Size = UDim2.new(0, 130, 0, 28); bill.StudsOffset = Vector3.new(0, 2.1, 0); bill.AlwaysOnTop = true; bill.Parent = part
	local lbl = Instance.new("TextLabel"); lbl.Size = UDim2.new(1, 0, 1, 0); lbl.BackgroundTransparency = 1; lbl.Text = "◈ " .. (tpNames[slot] or ("Slot " .. slot)); lbl.TextColor3 = th.textMain; lbl.TextStrokeTransparency = 0.65; lbl.Font = Enum.Font.GothamBold; lbl.TextSize = 13; lbl.Parent = bill
	worldMarkers[slot] = part
end

local function teleportToSlot(slot)
	local root, pos = getRoot(), savedPositions[slot]
	if not root or not pos then return false end
	root.CFrame = pos; currentSlot = slot; syncNameBoxes(); updateSlotLabel(); return true
end

local function switchPage(page)
	currentPage = page; pageTP.Visible = (page == "TP"); pageWalk.Visible = (page == "Walk"); pageBtn.Text = page
	scroll.CanvasSize = UDim2.new(0, 0, 0, page == "TP" and 560 or 558); scroll.CanvasPosition = Vector2.new(0, 0)
	applyTheme()
	if page == "Walk" and showPathPreview then rebuildPathPreview() end
end

local function setSlotNameLive(rawText, targetMode)
	if syncingNameBoxes then return end
	local trimmed = rawText:match("^%s*(.-)%s*$")
	local finalName = (trimmed ~= "") and trimmed or ("Slot " .. currentSlot)
	if targetMode == "Walk" then walkNames[currentSlot] = finalName
	else
		tpNames[currentSlot] = finalName
		local m = worldMarkers[currentSlot]
		local lbl = m and m:FindFirstChildOfClass("BillboardGui") and m:FindFirstChildOfClass("BillboardGui"):FindFirstChildOfClass("TextLabel")
		if lbl then lbl.Text = "◈ " .. finalName end
	end
	updateSlotLabel(); saveCache()
end

--------------------------- WALK LOGIC (ANTI-JITTER) ---------------------------
local currentPathIndex, currentPath, animCache = 1, nil, {}
local function clearAnimCache()
	for k, e in pairs(animCache) do
		if e.track then pcall(function() e.track:Stop(0); e.track:Destroy() end) end
		if e.anim then pcall(function() e.anim:Destroy() end) end
		animCache[k] = nil
	end
end
local function releaseCharacterMovement()
	local hum, root = getHumanoid(), getRoot()
	if root then root.Anchored = false; root.AssemblyLinearVelocity = Vector3.zero; root.AssemblyAngularVelocity = Vector3.zero end
	if hum then
		hum.PlatformStand = false; clearAnimCache()
		local animator = hum:FindFirstChildOfClass("Animator")
		if animator then for _, t in ipairs(animator:GetPlayingAnimationTracks()) do pcall(function() t:Stop(0.12) end) end end
		if root then hum:MoveTo(root.Position) end
	end
end
local function stopRecording()
	isRecording = false
	if recordConnection then recordConnection:Disconnect(); recordConnection = nil end
	recordBtn.Text = tr("record"); clearBtnOverride(recordBtn); applyTheme(); updateSlotLabel()
	if showPathPreview then rebuildPathPreview() end
end
local function stopPlaying(keepProgress)
	isPlaying = false; isReverseMode = false
	if playThread then pcall(function() task.cancel(playThread) end); playThread = nil end
	releaseCharacterMovement()
	playBtn.Text = tr("play"); reverseBtn.Text = tr("reverse"); clearBtnOverride(playBtn); clearBtnOverride(reverseBtn); applyTheme()
	if not keepProgress then currentPathIndex = 1; currentPath = nil end
	updateSlotLabel()
end
local function startRecording()
	if isPlaying then stopPlaying(false) end; stopRecording()
	pathData[currentSlot] = {}; isRecording = true; lastSample = 0; recordBtn.Text = tr("stopRec"); setBtnRole(recordBtn, "danger"); applyTheme()
	recordConnection = RunService.Heartbeat:Connect(function()
		if not isRecording then return end
		local root, hum = getRoot(), getHumanoid(); if not root or not hum then return end
		local now, state, velY = os.clock(), hum:GetState(), root.AssemblyLinearVelocity.Y
		local isVert = state == Enum.HumanoidStateType.Jumping or state == Enum.HumanoidStateType.Freefall or state == Enum.HumanoidStateType.Climbing or math.abs(velY) > 9
		if now - lastSample < (isVert and 0.06 or 0.11) then return end
		lastSample = now
		table.insert(pathData[currentSlot], { cf = root.CFrame, state = state, velY = velY, pause = 0, time = now })
		updateSlotLabel()
	end)
end
local function getRigAnimIds(hum)
	if hum and hum.RigType == Enum.HumanoidRigType.R6 then
		return { walk = "rbxassetid://180426354", climb = "rbxassetid://180436334", jump = "rbxassetid://125750702", fall = "rbxassetid://180436148" }
	end
	return { walk = "rbxassetid://507777826", climb = "rbxassetid://507765644", jump = "rbxassetid://507765000", fall = "rbxassetid://507767968" }
end
local function loadCachedTrack(animator, key, id, priority, looped)
	if animCache[key] then return animCache[key].track end
	local ok, a, t = pcall(function()
		local anim = Instance.new("Animation"); anim.AnimationId = id
		local trk = animator:LoadAnimation(anim); trk.Priority = priority; trk.Looped = looped; return anim, trk
	end)
	if ok and t then animCache[key] = { anim = a, track = t }; return t end
	return nil
end
local function buildCombinedPath(pingPong)
	local combined, slots = {}, loopAcrossSlots and getOrderedPathSlots(1) or { currentSlot }
	local function appendSlot(slotIdx, isRev)
		local raw = pathData[slotIdx]; if not raw or #raw < 2 then return end
		local cleaned = {}
		for _, pt in ipairs(raw) do
			if typeof(pt) == "CFrame" then table.insert(cleaned, { cf = pt, state = Enum.HumanoidStateType.Running, velY = 0, pause = 0, time = os.clock() })
			elseif type(pt) == "table" and pt.cf then table.insert(cleaned, { cf = pt.cf, state = pt.state or Enum.HumanoidStateType.Running, velY = pt.velY or 0, pause = pt.pause or 0, time = pt.time or os.clock() }) end
		end
		if #cleaned >= 2 then
			local final = { cleaned[1] }
			for i = 2, #cleaned do
				local prevPos, curPos = final[#final].cf.Position, cleaned[i].cf.Position
				if (curPos - prevPos).Magnitude >= MIN_POINT_DIST or math.abs(curPos.Y - prevPos.Y) >= 0.75 or (cleaned[i].pause or 0) > 0 then
					table.insert(final, cleaned[i])
				end
			end
			cleaned = final
		end
		if not isRev then
			for _, pt in ipairs(cleaned) do table.insert(combined, { cf = pt.cf, state = pt.state, velY = pt.velY, pause = pt.pause, time = pt.time, slot = slotIdx, revPass = false }) end
		else
			for i = #cleaned, 1, -1 do local pt = cleaned[i]; table.insert(combined, { cf = pt.cf * CFrame.Angles(0, math.pi, 0), state = pt.state, velY = -(pt.velY or 0), pause = pt.pause, time = pt.time, slot = slotIdx, revPass = true }) end
		end
	end
	for _, s in ipairs(slots) do appendSlot(s, false) end
	if pingPong then for i = #slots, 1, -1 do appendSlot(slots[i], true) end end
	return combined
end

local function startPlaying(pingPong)
	local raw, orderedSlots = pathData[currentSlot], getOrderedPathSlots(1)
	if (not raw or #raw < 2) and #orderedSlots == 0 then pathStatus.Text = tr("noPath"); return end
	if isRecording then stopRecording() end
	if isPlaying then
		local same = (isReverseMode == (pingPong == true)); stopPlaying(same); if same then return end
	end
	local cleaned = buildCombinedPath(pingPong == true); if #cleaned < 2 then pathStatus.Text = tr("shortPath"); return end
	local root, hum = getRoot(), getHumanoid(); if not root or not hum then return end

	isReverseMode = (pingPong == true); currentPath = cleaned; currentPathIndex = math.clamp(currentPathIndex, 1, #currentPath); isPlaying = true
	playBtn.Text = isReverseMode and tr("play") or tr("pause"); reverseBtn.Text = isReverseMode and tr("pause") or tr("reverse")
	setBtnRole(playBtn, isReverseMode and "ok" or "primary")
	setBtnRole(reverseBtn, isReverseMode and "primary" or "ok")
	applyTheme(); updateSlotLabel()
	if showPathPreview then resetPreviewVisibilityForLoop() end

	root.Anchored = true; hum.PlatformStand = true; root.CFrame = currentPath[currentPathIndex].cf
	onPlaybackReachedSlot(currentPath[currentPathIndex].slot, currentPath[currentPathIndex].revPass)
	currentPathIndex = math.min(currentPathIndex + 1, #currentPath)

	clearAnimCache()
	local animator, ids = hum:FindFirstChildOfClass("Animator"), getRigAnimIds(hum)
	local walkTrack, climbTrack, jumpTrack, fallTrack
	if animator then
		walkTrack = loadCachedTrack(animator, "walk", ids.walk, Enum.AnimationPriority.Movement, true)
		climbTrack = loadCachedTrack(animator, "climb", ids.climb, Enum.AnimationPriority.Movement, true)
		jumpTrack = loadCachedTrack(animator, "jump", ids.jump, Enum.AnimationPriority.Action, false)
		fallTrack = loadCachedTrack(animator, "fall", ids.fall, Enum.AnimationPriority.Movement, true)
	end
	local lastState, lastAnimChange = nil, 0

	playThread = task.spawn(function()
		local function stopAll()
			for _, trk in ipairs({ walkTrack, climbTrack, jumpTrack, fallTrack }) do if trk and trk.IsPlaying then trk:Stop(0.08) end end
		end
		local function setAnimSmooth(state, speedScale)
			local now = os.clock()
			if lastState == Enum.HumanoidStateType.Jumping and state == Enum.HumanoidStateType.Freefall and (now - lastAnimChange) < 0.16 then return end
			if state ~= lastState then
				lastState = state; lastAnimChange = now; stopAll()
				if state == Enum.HumanoidStateType.Climbing and climbTrack then climbTrack:Play(0.1)
				elseif state == Enum.HumanoidStateType.Jumping and jumpTrack then jumpTrack:Play(0.08)
				elseif state == Enum.HumanoidStateType.Freefall and fallTrack then fallTrack:Play(0.14)
				elseif walkTrack then walkTrack:Play(0.12) end
			end
			local active = (state == Enum.HumanoidStateType.Climbing and climbTrack) or (state == Enum.HumanoidStateType.Jumping and jumpTrack) or (state == Enum.HumanoidStateType.Freefall and fallTrack) or walkTrack
			if active and active.AdjustSpeed then pcall(function() active:AdjustSpeed(math.clamp(speedScale or 1, 0.5, 1.75)) end) end
		end
		local ok, err = pcall(function()
			repeat
				for i = currentPathIndex, #currentPath do
					if not isPlaying then currentPathIndex = i; break end
					root, hum = getRoot(), getHumanoid(); if not root or not hum then return end
					local pt = currentPath[i]; onPlaybackReachedSlot(pt.slot, pt.revPass)
					local prev = currentPath[math.max(i - 1, 1)]; local targetCF, startCF = pt.cf, root.CFrame
					local dist = (targetCF.Position - startCF.Position).Magnitude; local dy = targetCF.Position.Y - startCF.Position.Y
					local eff, isAir = pt.state, false
					if eff == Enum.HumanoidStateType.Running and dy > 1.2 and dist < 6 then eff = Enum.HumanoidStateType.Climbing
					elseif eff == Enum.HumanoidStateType.Running and dy > 0.75 then eff = Enum.HumanoidStateType.Jumping; isAir = true
					elseif eff == Enum.HumanoidStateType.Jumping or eff == Enum.HumanoidStateType.Freefall then isAir = true end
					local dur = math.abs((pt.time or 0) - (prev.time or 0))
					if dur <= 0 or dur > 1.0 then dur = math.clamp(dist / (eff == Enum.HumanoidStateType.Climbing and 11 or 16), isAir and 0.06 or 0.045, 0.45) end
					dur = math.clamp(dur, isAir and 0.055 or 0.035, 0.7)
					setAnimSmooth(eff, math.clamp((dist / math.max(dur, 0.035)) / 16, 0.6, 1.75))
					local _, sYaw, _ = startCF:ToOrientation(); local _, tYaw, _ = targetCF:ToOrientation()
					local yawDiff = ((tYaw - sYaw + math.pi) % (2 * math.pi)) - math.pi
					local t0 = os.clock()
					while isPlaying do
						local r = getRoot(); if not r then return end
						local a = math.clamp((os.clock() - t0) / dur, 0, 1)
						local pos = startCF.Position:Lerp(targetCF.Position, a)
						r.CFrame = isAir and (CFrame.new(pos) * CFrame.Angles(0, sYaw + yawDiff * a, 0)) or startCF:Lerp(targetCF, a)
						if a >= 1 then break end; RunService.RenderStepped:Wait()
					end
					if isPlaying and pt.pause and pt.pause > 0 then
						stopAll(); lastState = nil; local pEnd = os.clock() + pt.pause
						while isPlaying and os.clock() < pEnd do task.wait(0.05) end
					end
					if isPlaying then currentPathIndex = i + 1 end
				end
				if isPlaying and currentPathIndex > #currentPath then
					if isLooping then
						currentPath = buildCombinedPath(isReverseMode); local lr = getRoot(); if not lr or #currentPath < 2 then return end
						resetPreviewVisibilityForLoop(); currentPathIndex = 1; lr.CFrame = currentPath[1].cf
						onPlaybackReachedSlot(currentPath[1].slot, currentPath[1].revPass); currentPathIndex = math.min(2, #currentPath); lastState = nil; lastAnimChange = 0
					else break end
				end
			until not isLooping or not isPlaying
		end)
		stopAll(); releaseCharacterMovement()
		if not ok then warn("[HamimSfy] Playback error:", err) end
		if isPlaying then
			isPlaying = false; isReverseMode = false; currentPathIndex = 1; currentPath = nil
			clearBtnOverride(playBtn); clearBtnOverride(reverseBtn); applyTheme(); updateSlotLabel()
		end
	end)
end

--------------------------- SLIDER & RESIZE ---------------------------
local dragging = false
local function updateSlider(inputPos)
	local rel = math.clamp((inputPos - sliderTrack.AbsolutePosition.X) / math.max(sliderTrack.AbsoluteSize.X, 1), 0, 1)
	guiTransparency = math.floor(rel * 100 + 0.5); applyTransparency()
end
sliderTrack.InputBegan:Connect(function(inp) if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then dragging = true; updateSlider(inp.Position.X) end end)
sliderKnob.InputBegan:Connect(function(inp) if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then dragging = true end end)

local resizing, resizeStartMouse, resizeStartSize = false, Vector2.zero, FULL_SIZE
resizeHandle.InputBegan:Connect(function(inp)
	if isMinimized or isClosing then return end
	if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
		resizing = true; main.Draggable = false
		resizeStartMouse = Vector2.new(inp.Position.X, inp.Position.Y); resizeStartSize = main.Size
	end
end)
UserInputService.InputChanged:Connect(function(inp)
	if inp.UserInputType == Enum.UserInputType.MouseMovement or inp.UserInputType == Enum.UserInputType.Touch then
		if dragging then updateSlider(inp.Position.X) end
		if resizing then
			local delta = Vector2.new(inp.Position.X, inp.Position.Y) - resizeStartMouse
			FULL_SIZE = UDim2.new(0, math.clamp(resizeStartSize.X.Offset + delta.X, MIN_W, MAX_W), 0, math.clamp(resizeStartSize.Y.Offset + delta.Y, MIN_H, MAX_H))
			main.Size = FULL_SIZE
		end
	end
end)
UserInputService.InputEnded:Connect(function(inp)
	if inp.UserInputType == Enum.UserInputType.MouseButton1 or inp.UserInputType == Enum.UserInputType.Touch then
		dragging = false; if resizing then resizing = false; main.Draggable = true end
	end
end)

--------------------------- WIPES, MINIMIZE & EXIT ---------------------------
local tpWipeConfirm, tpWipeSeq, walkWipeConfirm, walkWipeSeq, saveSeq = false, 0, false, 0, 0
local function armConfirm3s(isTp, btn, defaultKey, onConfirm)
	local flag = isTp and tpWipeConfirm or walkWipeConfirm
	if not flag then
		if isTp then tpWipeConfirm = true; tpWipeSeq += 1 else walkWipeConfirm = true; walkWipeSeq += 1 end
		local seq = isTp and tpWipeSeq or walkWipeSeq
		for rem = 3, 1, -1 do
			if (isTp and (not tpWipeConfirm or tpWipeSeq ~= seq)) or (not isTp and (not walkWipeConfirm or walkWipeSeq ~= seq)) then return end
			btn.Text = string.format(tr("confirm3s"), rem); task.wait(1)
		end
		if isTp and tpWipeConfirm and tpWipeSeq == seq then tpWipeConfirm = false; btn.Text = tr(defaultKey)
		elseif not isTp and walkWipeConfirm and walkWipeSeq == seq then walkWipeConfirm = false; btn.Text = tr(defaultKey) end
	else
		if isTp then tpWipeConfirm = false; tpWipeSeq += 1 else walkWipeConfirm = false; walkWipeSeq += 1 end
		onConfirm()
	end
end

clearAllBtn.MouseButton1Click:Connect(function() task.spawn(function() armConfirm3s(true, clearAllBtn, "wipeAllSlot", function()
	clearAllMarkers(); savedPositions = {}; for i = 1, MAX_SLOTS do tpNames[i] = "Slot " .. i end
	saveCache(); syncNameBoxes(); updateSlotLabel(); clearAllBtn.Text = tr("cleared")
	task.delay(0.8, function() if not tpWipeConfirm then clearAllBtn.Text = tr("wipeAllSlot") end end)
end) end) end)

wipeWalkAllBtn.MouseButton1Click:Connect(function() task.spawn(function() armConfirm3s(false, wipeWalkAllBtn, "wipeWalkAll", function()
	stopRecording(); stopPlaying(false); clearPathPreview(); pathData = {}; currentPath = nil; currentPathIndex = 1
	for i = 1, MAX_SLOTS do walkNames[i] = "Slot " .. i end
	saveCache(); syncNameBoxes(); updateSlotLabel(); wipeWalkAllBtn.Text = tr("cleared")
	task.delay(0.8, function() if not walkWipeConfirm then wipeWalkAllBtn.Text = tr("wipeWalkAll") end end)
end) end) end)

local function cleanupScript() autoReturnEnabled = false; stopRecording(); stopPlaying(false); clearAllMarkers(); clearPathPreview() end
closeBtn.MouseButton1Click:Connect(function()
	if isClosing then return end; isClosing = true; cleanupScript(); blackoutOverlay.Visible = true
	for i = 1, 3 do blackoutOverlay.BackgroundTransparency = 0.25; blackoutOverlay.BackgroundColor3 = (i % 2 == 1) and Color3.fromRGB(24, 144, 255) or Color3.fromRGB(0, 196, 212); task.wait(0.045); blackoutOverlay.BackgroundTransparency = 0.9; task.wait(0.03) end
	local tw = TweenService:Create(main, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Size = UDim2.new(0, FULL_SIZE.X.Offset, 0, 2), BackgroundTransparency = 1 })
	tw:Play(); tw.Completed:Connect(function() gui:Destroy() end)
end)
gui.Destroying:Connect(function() cleanupScript(); releaseCharacterMovement() end)

minBtn.MouseButton1Click:Connect(function()
	if isMinAnimating or isClosing then return end; isMinAnimating = true; isMinimized = not isMinimized
	if isMinimized then
		scroll.Visible = false; resizeHandle.Visible = false; pageBtn.Visible = false; closeBtn.Visible = false
		title.TextXAlignment = Enum.TextXAlignment.Left; title.Position = UDim2.new(0, 10, 0, 4); title.Size = UDim2.new(1, -46, 0, 26)
		minBtn.Text = "+"; minBtn.Position = UDim2.new(1, -34, 0, 5)
		local tw = TweenService:Create(main, TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.In), { Size = MINI_SIZE })
		tw:Play(); tw.Completed:Connect(function() isMinAnimating = false end)
	else
		local tw = TweenService:Create(main, TweenInfo.new(0.24, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Size = FULL_SIZE })
		tw:Play(); tw.Completed:Connect(function()
			title.TextXAlignment = Enum.TextXAlignment.Center; title.Position = UDim2.new(0, 56, 0, 4); title.Size = UDim2.new(1, -116, 0, 26)
			minBtn.Text = "—"; minBtn.Position = UDim2.new(1, -58, 0, 5)
			pageBtn.Visible = true; closeBtn.Visible = true; scroll.Visible = true; resizeHandle.Visible = true
			isMinAnimating = false
		end)
	end
end)

--------------------------- EVENTS ---------------------------
pageBtn.MouseButton1Click:Connect(function() switchPage(currentPage == "TP" and "Walk" or "TP") end)
local function selectSlot(slot) currentSlot = math.clamp(slot, 1, MAX_SLOTS); syncNameBoxes(); updateSlotLabel(); if showPathPreview then rebuildPathPreview() end end
local function shiftBank(dir)
	local b = math.floor((currentSlot - 1) / QUICK_SLOT_COUNT) * QUICK_SLOT_COUNT + 1 + dir * QUICK_SLOT_COUNT
	if b < 1 then b = math.floor((MAX_SLOTS - 1) / QUICK_SLOT_COUNT) * QUICK_SLOT_COUNT + 1 elseif b > MAX_SLOTS then b = 1 end
	selectSlot(b)
end
for _, btn in ipairs(quickSlotButtons) do btn.MouseButton1Click:Connect(function() local n = tonumber(btn.Text); if n then selectSlot(n) end end) end
slotPlus.MouseButton1Click:Connect(function() selectSlot(currentSlot + 1) end); slotMinus.MouseButton1Click:Connect(function() selectSlot(currentSlot - 1) end)
pathSlotPlus.MouseButton1Click:Connect(function() shiftBank(1) end); pathSlotMinus.MouseButton1Click:Connect(function() shiftBank(-1) end)
renameBox:GetPropertyChangedSignal("Text"):Connect(function() setSlotNameLive(renameBox.Text, "TP") end); renameBox.FocusLost:Connect(function() setSlotNameLive(renameBox.Text, "TP") end)
pathRenameBox:GetPropertyChangedSignal("Text"):Connect(function() setSlotNameLive(pathRenameBox.Text, "Walk") end); pathRenameBox.FocusLost:Connect(function() setSlotNameLive(pathRenameBox.Text, "Walk") end)
resetTpNameBtn.MouseButton1Click:Connect(function() tpNames[currentSlot] = "Slot " .. currentSlot; syncNameBoxes(); updateSlotLabel(); saveCache() end)
resetWalkNameBtn.MouseButton1Click:Connect(function() walkNames[currentSlot] = "Slot " .. currentSlot; syncNameBoxes(); updateSlotLabel(); saveCache() end)
tpTranslateBtn.MouseButton1Click:Connect(function() currentLangIndex = (currentLangIndex % #LANG_ORDER) + 1; currentLang = LANG_ORDER[currentLangIndex]; refreshLanguageUI(); saveCache() end)
themeBtn.MouseButton1Click:Connect(function()
	currentTheme = (currentTheme == "lightable") and "cyber" or "lightable"
	refreshLanguageUI(); saveCache()
	if showPathPreview then rebuildPathPreview() end
end)
clearOneBtn.MouseButton1Click:Connect(function() removeMarker(currentSlot); savedPositions[currentSlot] = nil; saveCache(); updateSlotLabel() end)
timerPlus.MouseButton1Click:Connect(function() autoReturnTime = math.clamp(autoReturnTime + 1, 1, 500); updateTimerLabel() end)
timerMinus.MouseButton1Click:Connect(function() autoReturnTime = math.clamp(autoReturnTime - 1, 1, 500); updateTimerLabel() end)
saveBtn.MouseButton1Click:Connect(function()
	local r = getRoot(); if not r then return end; savedPositions[currentSlot] = r.CFrame; createOrUpdateMarker(currentSlot, r.CFrame); saveCache(); updateSlotLabel()
	saveSeq += 1; local seq = saveSeq; saveBtn.Text = tr("saved"); task.delay(0.6, function() if saveSeq == seq then saveBtn.Text = tr("save") end end)
end)
returnBtn.MouseButton1Click:Connect(function() teleportToSlot(currentSlot) end)
autoToggle.MouseButton1Click:Connect(function()
	autoReturnEnabled = not autoReturnEnabled
	if autoReturnEnabled then autoToggle.Text = tr("autoTpOn"); setBtnRole(autoToggle, "ok"); autoCycleIndex = 1; lastReturn = os.clock()
	else autoToggle.Text = tr("autoTpOff"); clearBtnOverride(autoToggle) end
	applyTheme(); updateTimerLabel()
end)
deathToggle.MouseButton1Click:Connect(function()
	autoReturnOnDeath = not autoReturnOnDeath; deathToggle.Text = autoReturnOnDeath and tr("deathOn") or tr("deathOff")
	if autoReturnOnDeath then setBtnRole(deathToggle, "ok") else clearBtnOverride(deathToggle) end
	applyTheme()
end)
nearToggle.MouseButton1Click:Connect(function()
	nearOnly = not nearOnly
	if nearOnly then
		nearToggle.Text = tr("nearOn")
		setBtnRole(nearToggle, "ok")
	else
		nearToggle.Text = tr("nearOff")
		clearBtnOverride(nearToggle)
		for _, m in pairs(worldMarkers) do
			if m then
				m.Transparency = 0.35
				local b = m:FindFirstChildOfClass("BillboardGui")
				if b then b.Enabled = true end
			end
		end
	end
	applyTheme()
end)
local function stepNear(d) NEAR_DISTANCE = math.clamp(NEAR_DISTANCE + d, NEAR_MIN, NEAR_MAX); updateNearLabel(); saveCache() end
nearMinus.MouseButton1Click:Connect(function() stepNear(-NEAR_STEP) end); nearPlus.MouseButton1Click:Connect(function() stepNear(NEAR_STEP) end)
recordBtn.MouseButton1Click:Connect(function() if isRecording then stopRecording() else startRecording() end end)
playBtn.MouseButton1Click:Connect(function() startPlaying(false) end); reverseBtn.MouseButton1Click:Connect(function() startPlaying(true) end)
loopBtn.MouseButton1Click:Connect(function()
	isLooping = not isLooping; loopBtn.Text = isLooping and tr("loopOn") or tr("loopOff")
	if isLooping then setBtnRole(loopBtn, "ok") else clearBtnOverride(loopBtn) end
	applyTheme()
end)
addPauseBtn.MouseButton1Click:Connect(function()
	pauseLevelIndex = (pauseLevelIndex % #PAUSE_LEVELS) + 1; local sec = getCurrentPauseSec()
	local raw = pathData[currentSlot]; if raw and #raw > 0 and type(raw[#raw]) == "table" then raw[#raw].pause = sec end
	addPauseBtn.Text = string.format(tr("pauseStep"), sec); updateSlotLabel(); if showPathPreview then rebuildPathPreview() end
end)
previewBtn.MouseButton1Click:Connect(function()
	showPathPreview = not showPathPreview; previewBtn.Text = showPathPreview and tr("previewOn") or tr("previewOff")
	if showPathPreview then setBtnRole(previewBtn, "ok") else clearBtnOverride(previewBtn) end
	applyTheme(); rebuildPathPreview()
end)
clearPathBtn.MouseButton1Click:Connect(function() stopRecording(); stopPlaying(false); pathData[currentSlot] = nil; currentPath = nil; currentPathIndex = 1; clearPathPreview(); updateSlotLabel() end)

--------------------------- LOOP & INIT ---------------------------
local nearAccum, timerAccum, fxClock = 0, 0, 0
RunService.Heartbeat:Connect(function(dt)
	if isClosing then return end
	local now = os.clock(); local th = THEMES[currentTheme] or THEMES.lightable
	fxClock = (fxClock + dt * 45) % 360; borderGrad.Rotation = fxClock
	local pulse = 0.5 + 0.5 * math.sin(now * 5.5)
	mainStroke.Color = isRecording and Color3.fromRGB(226, 78, 96) or (isPlaying and th.textAccent or Color3.new(1, 1, 1))
	mainStroke.Thickness = (isRecording or isPlaying) and (1.8 + pulse * 0.8) or (1.3 + pulse * 0.25)

	if autoReturnEnabled then
		timerAccum += dt; if timerAccum >= 0.1 then timerAccum = 0; updateTimerLabel() end
		if (now - lastReturn) >= autoReturnTime then
			local list = getSavedTpSlots()
			if #list > 0 then
				if autoCycleIndex > #list then autoCycleIndex = 1 end
				if teleportToSlot(list[autoCycleIndex]) then autoCycleIndex += 1; lastReturn = now; updateTimerLabel() end
			end
		end
	end
	if nearOnly then
		nearAccum += dt
		if nearAccum >= NEAR_CHECK_INTERVAL then
			nearAccum = 0; local root = getRoot()
			if root then
				for _, m in pairs(worldMarkers) do
					if m and m.Parent then
						local vis = (m.Position - root.Position).Magnitude <= NEAR_DISTANCE
						m.Transparency = vis and 0.35 or 1
						local b = m:FindFirstChildOfClass("BillboardGui"); if b then b.Enabled = vis end
					end
				end
			end
		end
	end
end)

LocalPlayer.CharacterAdded:Connect(function(char)
	stopRecording(); stopPlaying(false)
	if autoReturnOnDeath then
		task.spawn(function() local r = char:WaitForChild("HumanoidRootPart", 5); if r and savedPositions[currentSlot] then task.wait(0.2); teleportToSlot(currentSlot) end end)
	end
end)

loadCache()
blackoutOverlay.Visible = false; blackoutOverlay.BackgroundTransparency = 1
for slot, cf in pairs(savedPositions) do if cf then createOrUpdateMarker(slot, cf) end end
switchPage("TP"); syncNameBoxes(); refreshLanguageUI()
