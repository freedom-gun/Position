--------------------------- SERVICES ---------------------------
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local TweenService = game:GetService("TweenService")
local LocalPlayer = Players.LocalPlayer

--------------------------- SETTINGS ---------------------------
local MAX_SLOTS = 50
local currentSlot = 1
local currentPage = "TP"
local autoReturnEnabled = false
local autoReturnOnDeath = false
local autoReturnTime = 10
local isMinimized = false
local isMinAnimating = false
local guiTransparency = 0
local nearOnly = false
local showPathPreview = false
local NEAR_DISTANCE = 80
local NEAR_MIN = 10
local NEAR_MAX = 500
local NEAR_STEP = 10
local NEAR_CHECK_INTERVAL = 0.15

local LANG_ORDER = { "en", "id", "es", "tl", "ru", "zh" }
local LANG_SHORT = {
	en = "EN",
	id = "ID",
	es = "ES",
	tl = "TL",
	ru = "RU",
	zh = "ZH",
}
local currentLangIndex = 1
local currentLang = LANG_ORDER[currentLangIndex]

local LOCALES = {
	en = {
		title = "👻 Position Saver",
		autoPool = "Auto TP Pool : %d saved",
		delTp = "Del TP",
		resetShort = "Clr",
		save = "Save",
		tpNow = "TP Now",
		autoTpOff = "Auto TP\nOFF",
		autoTpOn = "Auto TP\nON",
		deathOff = "Respawn\nOFF",
		deathOn = "Respawn\nON",
		timer = "Timer : %ds",
		timerCount = "Timer : %ds (%ds)",
		timeMinus = "Time -",
		timePlus = "Time +",
		nearInfo = "Near Only : %dm (hide > %d)",
		nearOff = "Near Only\nOFF",
		nearOn = "Near Only\nON",
		wipeOut = "Wipe Out",
		confirm = "Sure? 3s",
		cleared = "Done!",
		trans = "Transparency : %d%%",
		tpInfo = "Type name to save live (no Rename).\nTP & Walk names stay separate. Cache per map.\nAuto TP loops saved slots. Wipe Out = 2x tap.\nNear Only hides markers past set distance.",
		sharedSlot = "Walk Slot : %d (%s)",
		status = "Status : %s | Pts : %d",
		idle = "Idle",
		recording = "Rec",
		walking = "Walk",
		noPath = "Status : No path | Pts : 0",
		shortPath = "Status : Path too short",
		record = "Record",
		stopRec = "Stop Rec",
		play = "Play",
		pause = "Pause",
		loopOff = "Loop : OFF",
		loopOn = "Loop : ON",
		previewOff = "Preview : OFF",
		previewOn = "Preview : ON",
		clearPath = "Clear Path (slot)",
		walkInfo = "Type name to save live.\nRecord = capture. Play/Pause = run or hold.\nPreview = show path dots. Loop = repeat.",
		translate = "Lang : %s",
		namePh = "Type name...",
		saved = "Saved!",
	},
	id = {
		title = "👻 Position Saver",
		autoPool = "Pool Auto TP : %d slot",
		delTp = "Hapus",
		resetShort = "Clr",
		save = "Simpan",
		tpNow = "TP Now",
		autoTpOff = "Auto TP\nOFF",
		autoTpOn = "Auto TP\nON",
		deathOff = "Respawn\nOFF",
		deathOn = "Respawn\nON",
		timer = "Timer : %ds",
		timerCount = "Timer : %ds (%ds)",
		timeMinus = "Waktu -",
		timePlus = "Waktu +",
		nearInfo = "Near Only : %dm (ilang > %d)",
		nearOff = "Near Only\nOFF",
		nearOn = "Near Only\nON",
		wipeOut = "Wipe Out",
		confirm = "Yakin? 3s",
		cleared = "Beress!",
		trans = "Transparan : %d%%",
		tpInfo = "Ngetik nama langsung ke-save.\nNama TP & Jalan beda. Cache per map.\nAuto TP muter semua slot. Wipe Out = klik 2x.\nNear Only ilangin marker lewat jarak set.",
		sharedSlot = "Slot Jalan : %d (%s)",
		status = "Status : %s | Titik : %d",
		idle = "Santai",
		recording = "Rekam",
		walking = "Jalan",
		noPath = "Status : Kosong | Titik : 0",
		shortPath = "Status : Kurang titik",
		record = "Rekam",
		stopRec = "Stop",
		play = "Jalan",
		pause = "Jeda",
		loopOff = "Ulang : OFF",
		loopOn = "Ulang : ON",
		previewOff = "Intip : OFF",
		previewOn = "Intip : ON",
		clearPath = "Buang Jalan (slot)",
		walkInfo = "Ngetik nama langsung ke-save.\nRekam = catat gerak. Jalan/Jeda = play/pause.\nIntip = titik rute. Ulang = loop terus.",
		translate = "Bahasa : %s",
		namePh = "Ketik nama...",
		saved = "Aman!",
	},
	es = {
		title = "👻 Position Saver",
		autoPool = "Auto TP : %d slots",
		delTp = "Borrar",
		resetShort = "Clr",
		save = "Guardar",
		tpNow = "TP Now",
		autoTpOff = "Auto TP\nOFF",
		autoTpOn = "Auto TP\nON",
		deathOff = "Respawn\nOFF",
		deathOn = "Respawn\nON",
		timer = "Timer : %ds",
		timerCount = "Timer : %ds (%ds)",
		timeMinus = "Menos",
		timePlus = "Mas",
		nearInfo = "Near Only : %dm (oculta > %d)",
		nearOff = "Near Only\nOFF",
		nearOn = "Near Only\nON",
		wipeOut = "Wipe Out",
		confirm = "Seguro? 3s",
		cleared = "Listo!",
		trans = "Transparencia : %d%%",
		tpInfo = "Escribir guarda el nombre al toque.\nNombres aparte en TP y Ruta. Cache por mapa.\nAuto TP rota todo. Wipe Out = 2 toques.\nNear Only oculta si pasa la distancia.",
		sharedSlot = "Ruta Slot : %d (%s)",
		status = "Estado : %s | Pts : %d",
		idle = "Quieto",
		recording = "Grabando",
		walking = "Ruta",
		noPath = "Estado : Sin ruta | Pts : 0",
		shortPath = "Estado : Muy corta",
		record = "Grabar",
		stopRec = "Parar",
		play = "Ir",
		pause = "Pausa",
		loopOff = "Bucle : OFF",
		loopOn = "Bucle : ON",
		previewOff = "Ver : OFF",
		previewOn = "Ver : ON",
		clearPath = "Borrar Ruta",
		walkInfo = "Escribir guarda el nombre al toque.\nGrabar = captura. Ir/Pausa = sigue/espera.\nVer = puntos. Bucle = repetir.",
		translate = "Idioma : %s",
		namePh = "Nombre...",
		saved = "Listo!",
	},
	tl = {
		title = "👻 Position Saver",
		autoPool = "Auto TP : %d slots",
		delTp = "Bura",
		resetShort = "Clr",
		save = "Save",
		tpNow = "TP Now",
		autoTpOff = "Auto TP\nOFF",
		autoTpOn = "Auto TP\nON",
		deathOff = "Respawn\nOFF",
		deathOn = "Respawn\nON",
		timer = "Timer : %ds",
		timerCount = "Timer : %ds (%ds)",
		timeMinus = "Bawas",
		timePlus = "Dagdag",
		nearInfo = "Near Only : %dm (wala > %d)",
		nearOff = "Near Only\nOFF",
		nearOn = "Near Only\nON",
		wipeOut = "Wipe Out",
		confirm = "Sure? 3s",
		cleared = "Linis!",
		trans = "Transparency : %d%%",
		tpInfo = "Auto-save pangalan habang tina-type.\nHiwalay TP at Lakad. Cache per map.\nAuto TP = ikot. Wipe Out = 2x tap.\nNear Only = tago marker lagpas distansya.",
		sharedSlot = "Lakad Slot : %d (%s)",
		status = "Status : %s | Pts : %d",
		idle = "Tambay",
		recording = "Rec",
		walking = "Lakad",
		noPath = "Status : Walang lakad | Pts : 0",
		shortPath = "Status : Bitin",
		record = "Record",
		stopRec = "Stop",
		play = "Lakad",
		pause = "Hinto",
		loopOff = "Ulit : OFF",
		loopOn = "Ulit : ON",
		previewOff = "Preview : OFF",
		previewOn = "Preview : ON",
		clearPath = "Burahin Lakad",
		walkInfo = "Auto-save pangalan habang tina-type.\nRecord = kuha. Lakad/Hinto = play/pause.\nPreview = dots. Ulit = loop.",
		translate = "Wika : %s",
		namePh = "Pangalan...",
		saved = "OK!",
	},
	ru = {
		title = "👻 Position Saver",
		autoPool = "Авто-ТП : %d слотов",
		delTp = "Удал.",
		resetShort = "Clr",
		save = "Сохр.",
		tpNow = "TP Now",
		autoTpOff = "Авто-ТП\nВЫКЛ",
		autoTpOn = "Авто-ТП\nВКЛ",
		deathOff = "Респавн\nВЫКЛ",
		deathOn = "Респавн\nВКЛ",
		timer = "Таймер : %dс",
		timerCount = "Таймер : %dс (%dс)",
		timeMinus = "Меньше",
		timePlus = "Больше",
		nearInfo = "Near Only : %dм (скрыть > %d)",
		nearOff = "Near Only\nВЫКЛ",
		nearOn = "Near Only\nВКЛ",
		wipeOut = "Wipe Out",
		confirm = "Точно? 3с",
		cleared = "Готово!",
		trans = "Прозрачность : %d%%",
		tpInfo = "Имя сохраняется при вводе.\nИмена ТП и Пути разные. Кэш на карту.\nАвто-ТП крутит слоты. Wipe Out = 2x.\nNear Only скрывает маркеры дальше лимита.",
		sharedSlot = "Путь Слот : %d (%s)",
		status = "Статус : %s | Точек : %d",
		idle = "Ждёт",
		recording = "Запись",
		walking = "Идёт",
		noPath = "Статус : Пусто | Точек : 0",
		shortPath = "Статус : Короткий",
		record = "Запись",
		stopRec = "Стоп",
		play = "Пуск",
		pause = "Пауза",
		loopOff = "Цикл : ВЫКЛ",
		loopOn = "Цикл : ВКЛ",
		previewOff = "Точки : ВЫКЛ",
		previewOn = "Точки : ВКЛ",
		clearPath = "Удалить путь",
		walkInfo = "Имя сохраняется при вводе.\nЗапись = трек. Пуск/Пауза = ход.\nТочки = вид пути. Цикл = повтор.",
		translate = "Язык : %s",
		namePh = "Имя...",
		saved = "Ок!",
	},
	zh = {
		title = "👻 Position Saver",
		autoPool = "自动TP : %d 个",
		delTp = "删TP",
		resetShort = "Clr",
		save = "保存",
		tpNow = "TP Now",
		autoTpOff = "自动TP\n关",
		autoTpOn = "自动TP\n开",
		deathOff = "复活传\n关",
		deathOn = "复活传\n开",
		timer = "倒计时 : %d秒",
		timerCount = "倒计时 : %d秒 (%d秒)",
		timeMinus = "时间 -",
		timePlus = "时间 +",
		nearInfo = "Near Only : %d米 (超%d隐藏)",
		nearOff = "Near Only\n关",
		nearOn = "Near Only\n开",
		wipeOut = "Wipe Out",
		confirm = "确定? 3秒",
		cleared = "搞定!",
		trans = "透明度 : %d%%",
		tpInfo = "打字直接存名，不用改名键。\nTP和路线名分开。按图缓存。\n自动TP轮流传。Wipe Out点两次。\nNear Only超距离隐藏标记。",
		sharedSlot = "路线槽 : %d (%s)",
		status = "状态 : %s | 点数 : %d",
		idle = "摸鱼",
		recording = "录制",
		walking = "走线",
		noPath = "状态 : 无路线 | 点数 : 0",
		shortPath = "状态 : 太短",
		record = "录制",
		stopRec = "停录",
		play = "开始",
		pause = "暂停",
		loopOff = "循环 : 关",
		loopOn = "循环 : 开",
		previewOff = "看路线 : 关",
		previewOn = "看路线 : 开",
		clearPath = "清路线",
		walkInfo = "打字直接存名。\n录制=抓动作，开始/暂停=跑线。\n看路线=显示点，循环=重复。",
		translate = "语言 : %s",
		namePh = "输入名字...",
		saved = "好!",
	},
}

local function tr(key)
	local dict = LOCALES[currentLang] or LOCALES.en
	return dict[key] or LOCALES.en[key] or key
end

local CACHE_DIR = "GhostPositionSaver_Cache"
local CACHE_FILE = string.format("%s/place_%d.json", CACHE_DIR, game.PlaceId)
local hasFileApi = (type(writefile) == "function")
	and (type(readfile) == "function")
	and (type(isfile) == "function")

local savedPositions = {}
local tpNames = {}
local walkNames = {}
local worldMarkers = {}
local pathPreviewParts = {}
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
	tpNames[i] = "Slot " .. i
	walkNames[i] = "Slot " .. i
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
		local tpNamesExport = {}
		local walkNamesExport = {}
		for i = 1, MAX_SLOTS do
			if savedPositions[i] then
				posExport[tostring(i)] = cframeToArray(savedPositions[i])
			end
			if tpNames[i] and tpNames[i] ~= ("Slot " .. i) then
				tpNamesExport[tostring(i)] = tpNames[i]
			end
			if walkNames[i] and walkNames[i] ~= ("Slot " .. i) then
				walkNamesExport[tostring(i)] = walkNames[i]
			end
		end

		local payload = HttpService:JSONEncode({
			placeId = game.PlaceId,
			positions = posExport,
			tpNames = tpNamesExport,
			walkNames = walkNamesExport,
			nearDistance = NEAR_DISTANCE,
			lang = currentLang,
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
					tpNames = {},
					walkNames = {},
					nearDistance = NEAR_DISTANCE,
					lang = currentLang,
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

	if type(decoded.tpNames) == "table" then
		for k, v in pairs(decoded.tpNames) do
			local idx = tonumber(k)
			if idx and idx >= 1 and idx <= MAX_SLOTS and type(v) == "string" and v ~= "" then
				tpNames[idx] = v
			end
		end
	elseif type(decoded.names) == "table" then
		for k, v in pairs(decoded.names) do
			local idx = tonumber(k)
			if idx and idx >= 1 and idx <= MAX_SLOTS and type(v) == "string" and v ~= "" then
				tpNames[idx] = v
			end
		end
	end

	if type(decoded.walkNames) == "table" then
		for k, v in pairs(decoded.walkNames) do
			local idx = tonumber(k)
			if idx and idx >= 1 and idx <= MAX_SLOTS and type(v) == "string" and v ~= "" then
				walkNames[idx] = v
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

	if type(decoded.nearDistance) == "number" then
		NEAR_DISTANCE = math.clamp(math.floor(decoded.nearDistance), NEAR_MIN, NEAR_MAX)
	end

	if type(decoded.lang) == "string" and LOCALES[decoded.lang] then
		currentLang = decoded.lang
		for idx, code in ipairs(LANG_ORDER) do
			if code == currentLang then
				currentLangIndex = idx
				break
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

local mainStroke = Instance.new("UIStroke")
mainStroke.Color = Color3.fromRGB(120, 85, 255)
mainStroke.Thickness = 1.2
mainStroke.Transparency = 0.55
mainStroke.Parent = main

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
scroll.CanvasSize = UDim2.new(0, 0, 0, 524)
scroll.Parent = main

local pageTP = Instance.new("Frame")
pageTP.Size = UDim2.new(1, -8, 0, 524)
pageTP.BackgroundTransparency = 1
pageTP.Parent = scroll

local pageWalk = Instance.new("Frame")
pageWalk.Size = UDim2.new(1, -8, 0, 434)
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
autoPoolLabel.Text = "Auto TP Pool : 0 saved"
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
renameBox.Size = UDim2.new(0, 118, 0, 28)
renameBox.Position = UDim2.new(0, 6, 0, 80)
renameBox.PlaceholderText = "Type name..."
renameBox.Text = ""
renameBox.BackgroundColor3 = Color3.fromRGB(35, 35, 42)
renameBox.TextColor3 = Color3.new(1, 1, 1)
renameBox.Font = Enum.Font.Gotham
renameBox.TextSize = 12
renameBox.ClearTextOnFocus = false
renameBox.Parent = pageTP
Instance.new("UICorner", renameBox).CornerRadius = UDim.new(0, 6)

local resetTpNameBtn = Instance.new("TextButton")
resetTpNameBtn.Size = UDim2.new(0, 38, 0, 28)
resetTpNameBtn.Position = UDim2.new(0, 128, 0, 80)
resetTpNameBtn.Text = "Clr"
resetTpNameBtn.BackgroundColor3 = Color3.fromRGB(70, 70, 90)
resetTpNameBtn.TextColor3 = Color3.new(1, 1, 1)
resetTpNameBtn.Font = Enum.Font.GothamBold
resetTpNameBtn.TextSize = 10
resetTpNameBtn.Parent = pageTP
Instance.new("UICorner", resetTpNameBtn).CornerRadius = UDim.new(0, 6)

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
autoToggle.Position = UDim2.new(0, 6, 0, 160)
autoToggle.Text = "Auto TP\nOFF"
autoToggle.BackgroundColor3 = Color3.fromRGB(140, 40, 40)
autoToggle.TextColor3 = Color3.new(1, 1, 1)
autoToggle.Font = Enum.Font.GothamBold
autoToggle.TextSize = 11
autoToggle.Parent = pageTP
Instance.new("UICorner", autoToggle).CornerRadius = UDim.new(0, 6)

local deathToggle = Instance.new("TextButton")
deathToggle.Size = UDim2.new(0, 100, 0, 36)
deathToggle.Position = UDim2.new(0, 114, 0, 160)
deathToggle.Text = "Respawn\nOFF"
deathToggle.BackgroundColor3 = Color3.fromRGB(140, 40, 40)
deathToggle.TextColor3 = Color3.new(1, 1, 1)
deathToggle.Font = Enum.Font.GothamBold
deathToggle.TextSize = 11
deathToggle.Parent = pageTP
Instance.new("UICorner", deathToggle).CornerRadius = UDim.new(0, 6)

local timerLabel = Instance.new("TextLabel")
timerLabel.Size = UDim2.new(1, 0, 0, 16)
timerLabel.Position = UDim2.new(0, 0, 0, 204)
timerLabel.BackgroundTransparency = 1
timerLabel.Text = "Timer : 10s"
timerLabel.TextColor3 = Color3.fromRGB(180, 180, 180)
timerLabel.TextSize = 11
timerLabel.Font = Enum.Font.GothamBold
timerLabel.Parent = pageTP

local timerMinus = Instance.new("TextButton")
timerMinus.Size = UDim2.new(0, 100, 0, 28)
timerMinus.Position = UDim2.new(0, 6, 0, 222)
timerMinus.Text = "Time -"
timerMinus.BackgroundColor3 = Color3.fromRGB(40, 40, 48)
timerMinus.TextColor3 = Color3.new(1, 1, 1)
timerMinus.Font = Enum.Font.Gotham
timerMinus.TextSize = 12
timerMinus.Parent = pageTP
Instance.new("UICorner", timerMinus).CornerRadius = UDim.new(0, 6)

local timerPlus = Instance.new("TextButton")
timerPlus.Size = UDim2.new(0, 100, 0, 28)
timerPlus.Position = UDim2.new(0, 114, 0, 222)
timerPlus.Text = "Time +"
timerPlus.BackgroundColor3 = Color3.fromRGB(40, 40, 48)
timerPlus.TextColor3 = Color3.new(1, 1, 1)
timerPlus.Font = Enum.Font.Gotham
timerPlus.TextSize = 12
timerPlus.Parent = pageTP
Instance.new("UICorner", timerPlus).CornerRadius = UDim.new(0, 6)

local nearInfoLabel = Instance.new("TextLabel")
nearInfoLabel.Size = UDim2.new(1, -12, 0, 16)
nearInfoLabel.Position = UDim2.new(0, 6, 0, 258)
nearInfoLabel.BackgroundTransparency = 1
nearInfoLabel.Text = "Near Only : 80m (hide > 80)"
nearInfoLabel.TextColor3 = Color3.fromRGB(155, 190, 220)
nearInfoLabel.TextSize = 10
nearInfoLabel.Font = Enum.Font.GothamBold
nearInfoLabel.TextXAlignment = Enum.TextXAlignment.Left
nearInfoLabel.Parent = pageTP

local nearToggle = Instance.new("TextButton")
nearToggle.Size = UDim2.new(0, 116, 0, 34)
nearToggle.Position = UDim2.new(0, 6, 0, 276)
nearToggle.Text = "Near Only\nOFF"
nearToggle.BackgroundColor3 = Color3.fromRGB(50, 50, 70)
nearToggle.TextColor3 = Color3.new(1, 1, 1)
nearToggle.Font = Enum.Font.GothamBold
nearToggle.TextSize = 10
nearToggle.Parent = pageTP
Instance.new("UICorner", nearToggle).CornerRadius = UDim.new(0, 6)

local nearMinus = Instance.new("TextButton")
nearMinus.Size = UDim2.new(0, 42, 0, 34)
nearMinus.Position = UDim2.new(0, 126, 0, 276)
nearMinus.Text = "-10"
nearMinus.BackgroundColor3 = Color3.fromRGB(40, 45, 60)
nearMinus.TextColor3 = Color3.new(1, 1, 1)
nearMinus.Font = Enum.Font.GothamBold
nearMinus.TextSize = 10
nearMinus.Parent = pageTP
Instance.new("UICorner", nearMinus).CornerRadius = UDim.new(0, 6)

local nearPlus = Instance.new("TextButton")
nearPlus.Size = UDim2.new(0, 42, 0, 34)
nearPlus.Position = UDim2.new(0, 172, 0, 276)
nearPlus.Text = "+10"
nearPlus.BackgroundColor3 = Color3.fromRGB(40, 45, 60)
nearPlus.TextColor3 = Color3.new(1, 1, 1)
nearPlus.Font = Enum.Font.GothamBold
nearPlus.TextSize = 10
nearPlus.Parent = pageTP
Instance.new("UICorner", nearPlus).CornerRadius = UDim.new(0, 6)

local clearAllBtn = Instance.new("TextButton")
clearAllBtn.Size = UDim2.new(0, 208, 0, 32)
clearAllBtn.Position = UDim2.new(0, 6, 0, 316)
clearAllBtn.Text = "Wipe Out"
clearAllBtn.BackgroundColor3 = Color3.fromRGB(100, 40, 40)
clearAllBtn.TextColor3 = Color3.new(1, 1, 1)
clearAllBtn.Font = Enum.Font.GothamBold
clearAllBtn.TextSize = 12
clearAllBtn.Parent = pageTP
Instance.new("UICorner", clearAllBtn).CornerRadius = UDim.new(0, 6)

local transTitle = Instance.new("TextLabel")
transTitle.Size = UDim2.new(1, -12, 0, 16)
transTitle.Position = UDim2.new(0, 6, 0, 354)
transTitle.BackgroundTransparency = 1
transTitle.Text = "Transparency : 0%"
transTitle.TextColor3 = Color3.fromRGB(180, 180, 180)
transTitle.TextSize = 11
transTitle.Font = Enum.Font.Gotham
transTitle.Parent = pageTP

local sliderTrack = Instance.new("Frame")
sliderTrack.Size = UDim2.new(0, 208, 0, 8)
sliderTrack.Position = UDim2.new(0, 6, 0, 374)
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

local tpTranslateBtn = Instance.new("TextButton")
tpTranslateBtn.Size = UDim2.new(0, 208, 0, 30)
tpTranslateBtn.Position = UDim2.new(0, 6, 0, 392)
tpTranslateBtn.Text = "Lang : EN"
tpTranslateBtn.BackgroundColor3 = Color3.fromRGB(65, 55, 115)
tpTranslateBtn.TextColor3 = Color3.new(1, 1, 1)
tpTranslateBtn.Font = Enum.Font.GothamBold
tpTranslateBtn.TextSize = 11
tpTranslateBtn.Parent = pageTP
Instance.new("UICorner", tpTranslateBtn).CornerRadius = UDim.new(0, 6)

local info = Instance.new("TextLabel")
info.Size = UDim2.new(1, -12, 0, 94)
info.Position = UDim2.new(0, 6, 0, 428)
info.BackgroundTransparency = 1
info.Text = ""
info.TextColor3 = Color3.fromRGB(155, 155, 170)
info.TextSize = 10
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
pathSlotLabel.Text = "Walk Slot : 1 (Slot 1)"
pathSlotLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
pathSlotLabel.TextSize = 13
pathSlotLabel.Font = Enum.Font.GothamBold
pathSlotLabel.TextXAlignment = Enum.TextXAlignment.Left
pathSlotLabel.Parent = pageWalk

local pathStatus = Instance.new("TextLabel")
pathStatus.Size = UDim2.new(1, -12, 0, 18)
pathStatus.Position = UDim2.new(0, 6, 0, 26)
pathStatus.BackgroundTransparency = 1
pathStatus.Text = "Status : Idle | Pts : 0"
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
pathRenameBox.Size = UDim2.new(0, 162, 0, 28)
pathRenameBox.Position = UDim2.new(0, 6, 0, 90)
pathRenameBox.PlaceholderText = "Type name..."
pathRenameBox.Text = ""
pathRenameBox.BackgroundColor3 = Color3.fromRGB(35, 35, 42)
pathRenameBox.TextColor3 = Color3.new(1, 1, 1)
pathRenameBox.Font = Enum.Font.Gotham
pathRenameBox.TextSize = 12
pathRenameBox.ClearTextOnFocus = false
pathRenameBox.Parent = pageWalk
Instance.new("UICorner", pathRenameBox).CornerRadius = UDim.new(0, 6)

local resetWalkNameBtn = Instance.new("TextButton")
resetWalkNameBtn.Size = UDim2.new(0, 40, 0, 28)
resetWalkNameBtn.Position = UDim2.new(0, 174, 0, 90)
resetWalkNameBtn.Text = "Clr"
resetWalkNameBtn.BackgroundColor3 = Color3.fromRGB(70, 70, 90)
resetWalkNameBtn.TextColor3 = Color3.new(1, 1, 1)
resetWalkNameBtn.Font = Enum.Font.GothamBold
resetWalkNameBtn.TextSize = 10
resetWalkNameBtn.Parent = pageWalk
Instance.new("UICorner", resetWalkNameBtn).CornerRadius = UDim.new(0, 6)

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

local previewBtn = Instance.new("TextButton")
previewBtn.Size = UDim2.new(0, 208, 0, 30)
previewBtn.Position = UDim2.new(0, 6, 0, 220)
previewBtn.Text = "Preview : OFF"
previewBtn.BackgroundColor3 = Color3.fromRGB(55, 65, 95)
previewBtn.TextColor3 = Color3.new(1, 1, 1)
previewBtn.Font = Enum.Font.GothamBold
previewBtn.TextSize = 11
previewBtn.Parent = pageWalk
Instance.new("UICorner", previewBtn).CornerRadius = UDim.new(0, 6)

local clearPathBtn = Instance.new("TextButton")
clearPathBtn.Size = UDim2.new(0, 208, 0, 34)
clearPathBtn.Position = UDim2.new(0, 6, 0, 258)
clearPathBtn.Text = "Clear Path (slot)"
clearPathBtn.BackgroundColor3 = Color3.fromRGB(100, 45, 45)
clearPathBtn.TextColor3 = Color3.new(1, 1, 1)
clearPathBtn.Font = Enum.Font.GothamBold
clearPathBtn.TextSize = 12
clearPathBtn.Parent = pageWalk
Instance.new("UICorner", clearPathBtn).CornerRadius = UDim.new(0, 6)

local pathInfo = Instance.new("TextLabel")
pathInfo.Size = UDim2.new(1, -12, 0, 108)
pathInfo.Position = UDim2.new(0, 6, 0, 302)
pathInfo.BackgroundTransparency = 1
pathInfo.Text = ""
pathInfo.TextColor3 = Color3.fromRGB(155, 155, 170)
pathInfo.TextSize = 10
pathInfo.Font = Enum.Font.Gotham
pathInfo.TextXAlignment = Enum.TextXAlignment.Left
pathInfo.TextYAlignment = Enum.TextYAlignment.Top
pathInfo.TextWrapped = true
pathInfo.Parent = pageWalk

--------------------------- FADE ---------------------------
local fadeElements = {
	pageBtn,
	slotMinus, slotPlus, renameBox, resetTpNameBtn, clearOneBtn,
	saveBtn, returnBtn, autoToggle, deathToggle,
	timerMinus, timerPlus, nearToggle, nearMinus, nearPlus, clearAllBtn, tpTranslateBtn,
	pathSlotMinus, pathSlotPlus, recordBtn, playBtn, loopBtn, previewBtn, clearPathBtn,
	pathRenameBox, resetWalkNameBtn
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

local function getSavedTpSlots()
	local list = {}
	for i = 1, MAX_SLOTS do
		if savedPositions[i] then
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
	transTitle.Text = string.format(tr("trans"), guiTransparency)
	local pct = guiTransparency / 100
	sliderFill.Size = UDim2.new(pct, 0, 1, 0)
	sliderKnob.Position = UDim2.new(pct, -9, 0.5, -9)
end

local function updateTimerLabel()
	if autoReturnEnabled then
		local remaining = math.max(0, math.ceil(autoReturnTime - (os.clock() - lastReturn)))
		timerLabel.Text = string.format(tr("timerCount"), autoReturnTime, remaining)
		timerLabel.TextColor3 = Color3.fromRGB(130, 235, 165)
	else
		timerLabel.Text = string.format(tr("timer"), autoReturnTime)
		timerLabel.TextColor3 = Color3.fromRGB(180, 180, 180)
	end
end

local function updateNearLabel()
	nearInfoLabel.Text = string.format(tr("nearInfo"), NEAR_DISTANCE, NEAR_DISTANCE)
end

local function clearPathPreview()
	for _, part in ipairs(pathPreviewParts) do
		if part then
			part:Destroy()
		end
	end
	table.clear(pathPreviewParts)
end

local function rebuildPathPreview()
	clearPathPreview()
	if not showPathPreview then return end
	local raw = pathData[currentSlot]
	if not raw or #raw < 2 then return end

	for i = 1, #raw, 2 do
		local pt = raw[i]
		local cf = (typeof(pt) == "CFrame") and pt or (type(pt) == "table" and pt.cf)
		if cf then
			local dot = Instance.new("Part")
			dot.Size = Vector3.new(0.45, 0.45, 0.45)
			dot.Anchored = true
			dot.CanCollide = false
			dot.Material = Enum.Material.Neon
			dot.Color = Color3.fromRGB(70, 220, 180)
			dot.Transparency = 0.25
			dot.CFrame = cf * CFrame.new(0, 1.2, 0)
			dot.Name = "GhostPathDot"
			dot.Parent = workspace
			table.insert(pathPreviewParts, dot)
		end
	end
end

local syncingNameBoxes = false
local function syncNameBoxes()
	syncingNameBoxes = true
	local tpName = tpNames[currentSlot] or ("Slot " .. currentSlot)
	local walkName = walkNames[currentSlot] or ("Slot " .. currentSlot)
	renameBox.Text = (tpName == "Slot " .. currentSlot) and "" or tpName
	pathRenameBox.Text = (walkName == "Slot " .. currentSlot) and "" or walkName
	syncingNameBoxes = false
end

local function updateSlotLabel()
	local tpName = tpNames[currentSlot] or ("Slot " .. currentSlot)
	local walkName = walkNames[currentSlot] or ("Slot " .. currentSlot)

	if savedPositions[currentSlot] then
		slotLabel.Text = tpName .. "  ✓"
		slotLabel.TextColor3 = Color3.fromRGB(80, 220, 120)
	else
		slotLabel.Text = tpName
		slotLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
	end

	local poolCount = #getSavedTpSlots()
	autoPoolLabel.Text = string.format(tr("autoPool"), poolCount)

	pathSlotLabel.Text = string.format(tr("sharedSlot"), currentSlot, walkName)
	local pts = pathData[currentSlot] and #pathData[currentSlot] or 0
	local st = isRecording and tr("recording") or (isPlaying and tr("walking") or tr("idle"))
	pathStatus.Text = string.format(tr("status"), st, pts)
end

local function refreshLanguageUI()
	local shortCode = LANG_SHORT[currentLang] or string.upper(currentLang)
	title.Text = tr("title")
	renameBox.PlaceholderText = tr("namePh")
	pathRenameBox.PlaceholderText = tr("namePh")
	resetTpNameBtn.Text = tr("resetShort")
	resetWalkNameBtn.Text = tr("resetShort")
	clearOneBtn.Text = tr("delTp")
	saveBtn.Text = tr("save")
	returnBtn.Text = tr("tpNow")
	autoToggle.Text = autoReturnEnabled and tr("autoTpOn") or tr("autoTpOff")
	deathToggle.Text = autoReturnOnDeath and tr("deathOn") or tr("deathOff")
	timerMinus.Text = tr("timeMinus")
	timerPlus.Text = tr("timePlus")
	nearToggle.Text = nearOnly and tr("nearOn") or tr("nearOff")
	clearAllBtn.Text = tr("wipeOut")
	tpTranslateBtn.Text = string.format(tr("translate"), shortCode)
	info.Text = tr("tpInfo")
	pathInfo.Text = tr("walkInfo")
	recordBtn.Text = isRecording and tr("stopRec") or tr("record")
	playBtn.Text = isPlaying and tr("pause") or tr("play")
	loopBtn.Text = isLooping and tr("loopOn") or tr("loopOff")
	previewBtn.Text = showPathPreview and tr("previewOn") or tr("previewOff")
	clearPathBtn.Text = tr("clearPath")
	updateNearLabel()
	applyTransparency()
	updateTimerLabel()
	updateSlotLabel()
end

local function cycleLanguage()
	currentLangIndex = (currentLangIndex % #LANG_ORDER) + 1
	currentLang = LANG_ORDER[currentLangIndex]
	refreshLanguageUI()
	saveCache()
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
	label.Text = "👻 " .. (tpNames[slot] or ("Slot " .. slot))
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
	syncNameBoxes()
	updateSlotLabel()
	return true
end

local function switchPage(page)
	currentPage = page
	pageTP.Visible = (page == "TP")
	pageWalk.Visible = (page == "Walk")
	pageBtn.Text = page
	pageBtn.BackgroundColor3 = (page == "TP") and Color3.fromRGB(70, 60, 120) or Color3.fromRGB(30, 110, 90)
	scroll.CanvasSize = UDim2.new(0, 0, 0, page == "TP" and 524 or 434)
	scroll.CanvasPosition = Vector2.new(0, 0)
	if page == "Walk" and showPathPreview then
		rebuildPathPreview()
	end
end

local function setSlotNameLive(rawText, targetMode)
	if syncingNameBoxes then return end
	local trimmed = rawText:match("^%s*(.-)%s*$")
	local finalName = (trimmed ~= "") and trimmed or ("Slot " .. currentSlot)

	if targetMode == "Walk" then
		walkNames[currentSlot] = finalName
	else
		tpNames[currentSlot] = finalName
		local marker = worldMarkers[currentSlot]
		if marker then
			local bill = marker:FindFirstChildOfClass("BillboardGui")
			local lbl = bill and bill:FindFirstChildOfClass("TextLabel")
			if lbl then
				lbl.Text = "👻 " .. finalName
			end
		end
	end
	updateSlotLabel()
	saveCache()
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
	recordBtn.Text = tr("record")
	recordBtn.BackgroundColor3 = Color3.fromRGB(160, 50, 50)
	updateSlotLabel()
	if showPathPreview then
		rebuildPathPreview()
	end
end

local function stopPlaying(keepProgress)
	isPlaying = false
	if playThread then
		task.cancel(playThread)
		playThread = nil
	end

	releaseCharacterMovement()

	playBtn.Text = tr("play")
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
	recordBtn.Text = tr("stopRec")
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
		pathStatus.Text = tr("noPath")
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
		pathStatus.Text = tr("shortPath")
		return
	end

	local root = getRoot()
	local hum = getHumanoid()
	if not root or not hum then return end

	currentPath = cleaned
	currentPathIndex = math.clamp(currentPathIndex, 1, #currentPath)

	isPlaying = true
	playBtn.Text = tr("pause")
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
			playBtn.Text = tr("play")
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
		clearAllBtn.Text = tr("confirm")
		clearAllBtn.BackgroundColor3 = Color3.fromRGB(180, 80, 40)
		task.delay(3, function()
			if clearAllConfirm and clearAllSeq == seq then
				clearAllConfirm = false
				clearAllBtn.Text = tr("wipeOut")
				clearAllBtn.BackgroundColor3 = Color3.fromRGB(100, 40, 40)
			end
		end)
	else
		clearAllConfirm = false
		clearAllSeq += 1
		clearAllMarkers()
		clearPathPreview()
		savedPositions = {}
		pathData = {}
		currentPath = nil
		currentPathIndex = 1
		clearCacheFile()
		updateSlotLabel()
		clearAllBtn.Text = tr("cleared")
		clearAllBtn.BackgroundColor3 = Color3.fromRGB(40, 120, 60)
		task.delay(0.8, function()
			if not clearAllConfirm then
				clearAllBtn.Text = tr("wipeOut")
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
	clearPathPreview()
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
	clearPathPreview()
end)

minBtn.MouseButton1Click:Connect(function()
	if isMinAnimating then return end
	isMinAnimating = true
	isMinimized = not isMinimized

	if isMinimized then
		scroll.Visible = false
		pageBtn.Visible = false
		title.Visible = false
		closeBtn.Visible = false
		minBtn.Position = UDim2.new(0, 4, 0, 4)

		local tw = TweenService:Create(main, TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.In), {
			Size = UDim2.new(0, 60, 0, 32)
		})
		TweenService:Create(mainStroke, TweenInfo.new(0.22), {
			Color = Color3.fromRGB(0, 235, 255),
			Transparency = 0.15
		}):Play()
		tw:Play()
		tw.Completed:Connect(function()
			isMinAnimating = false
		end)
	else
		local tw = TweenService:Create(main, TweenInfo.new(0.25, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
			Size = UDim2.new(0, 230, 0, 360)
		})
		TweenService:Create(mainStroke, TweenInfo.new(0.25), {
			Color = Color3.fromRGB(120, 85, 255),
			Transparency = 0.55
		}):Play()
		tw:Play()
		tw.Completed:Connect(function()
			scroll.Visible = true
			pageBtn.Visible = true
			title.Visible = true
			minBtn.Position = UDim2.new(1, -54, 0, 4)
			closeBtn.Visible = true
			isMinAnimating = false
		end)
	end
end)

pageBtn.MouseButton1Click:Connect(function()
	switchPage(currentPage == "TP" and "Walk" or "TP")
end)

local function changeSlot(d)
	currentSlot = math.clamp(currentSlot + d, 1, MAX_SLOTS)
	syncNameBoxes()
	updateSlotLabel()
	if showPathPreview then
		rebuildPathPreview()
	end
end
slotPlus.MouseButton1Click:Connect(function() changeSlot(1) end)
slotMinus.MouseButton1Click:Connect(function() changeSlot(-1) end)
pathSlotPlus.MouseButton1Click:Connect(function() changeSlot(1) end)
pathSlotMinus.MouseButton1Click:Connect(function() changeSlot(-1) end)

renameBox:GetPropertyChangedSignal("Text"):Connect(function()
	setSlotNameLive(renameBox.Text, "TP")
end)
renameBox.FocusLost:Connect(function()
	setSlotNameLive(renameBox.Text, "TP")
end)

pathRenameBox:GetPropertyChangedSignal("Text"):Connect(function()
	setSlotNameLive(pathRenameBox.Text, "Walk")
end)
pathRenameBox.FocusLost:Connect(function()
	setSlotNameLive(pathRenameBox.Text, "Walk")
end)

resetTpNameBtn.MouseButton1Click:Connect(function()
	tpNames[currentSlot] = "Slot " .. currentSlot
	syncNameBoxes()
	local marker = worldMarkers[currentSlot]
	if marker then
		local bill = marker:FindFirstChildOfClass("BillboardGui")
		local lbl = bill and bill:FindFirstChildOfClass("TextLabel")
		if lbl then
			lbl.Text = "👻 " .. tpNames[currentSlot]
		end
	end
	updateSlotLabel()
	saveCache()
end)

resetWalkNameBtn.MouseButton1Click:Connect(function()
	walkNames[currentSlot] = "Slot " .. currentSlot
	syncNameBoxes()
	updateSlotLabel()
	saveCache()
end)

tpTranslateBtn.MouseButton1Click:Connect(cycleLanguage)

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
	saveBtn.Text = tr("saved")
	task.delay(0.6, function()
		if saveSeq == seq then
			saveBtn.Text = tr("save")
		end
	end)
end)

returnBtn.MouseButton1Click:Connect(function()
	teleportToSlot(currentSlot)
end)

autoToggle.MouseButton1Click:Connect(function()
	autoReturnEnabled = not autoReturnEnabled
	if autoReturnEnabled then
		autoToggle.Text = tr("autoTpOn")
		autoToggle.BackgroundColor3 = Color3.fromRGB(30, 140, 60)
		autoCycleIndex = 1
		lastReturn = os.clock()
	else
		autoToggle.Text = tr("autoTpOff")
		autoToggle.BackgroundColor3 = Color3.fromRGB(140, 40, 40)
	end
	updateTimerLabel()
end)

deathToggle.MouseButton1Click:Connect(function()
	autoReturnOnDeath = not autoReturnOnDeath
	deathToggle.Text = autoReturnOnDeath and tr("deathOn") or tr("deathOff")
	deathToggle.BackgroundColor3 = autoReturnOnDeath and Color3.fromRGB(30, 140, 60) or Color3.fromRGB(140, 40, 40)
end)

nearToggle.MouseButton1Click:Connect(function()
	nearOnly = not nearOnly
	if nearOnly then
		nearToggle.Text = tr("nearOn")
		nearToggle.BackgroundColor3 = Color3.fromRGB(30, 100, 140)
	else
		nearToggle.Text = tr("nearOff")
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

local function stepNearDistance(delta)
	NEAR_DISTANCE = math.clamp(NEAR_DISTANCE + delta, NEAR_MIN, NEAR_MAX)
	updateNearLabel()
	saveCache()
end
nearMinus.MouseButton1Click:Connect(function() stepNearDistance(-NEAR_STEP) end)
nearPlus.MouseButton1Click:Connect(function() stepNearDistance(NEAR_STEP) end)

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
	loopBtn.Text = isLooping and tr("loopOn") or tr("loopOff")
	loopBtn.BackgroundColor3 = isLooping and Color3.fromRGB(30, 120, 100) or Color3.fromRGB(50, 50, 70)
end)

previewBtn.MouseButton1Click:Connect(function()
	showPathPreview = not showPathPreview
	previewBtn.Text = showPathPreview and tr("previewOn") or tr("previewOff")
	previewBtn.BackgroundColor3 = showPathPreview and Color3.fromRGB(35, 135, 125) or Color3.fromRGB(55, 65, 95)
	rebuildPathPreview()
end)

clearPathBtn.MouseButton1Click:Connect(function()
	stopRecording()
	stopPlaying(false)
	pathData[currentSlot] = nil
	currentPath = nil
	currentPathIndex = 1
	clearPathPreview()
	updateSlotLabel()
end)

--------------------------- LOOPS ---------------------------
local nearAccum = 0
local timerAccum = 0
RunService.Heartbeat:Connect(function(dt)
	local now = os.clock()
	if autoReturnEnabled then
		timerAccum += dt
		if timerAccum >= 0.1 then
			timerAccum = 0
			updateTimerLabel()
		end
		if (now - lastReturn) >= autoReturnTime then
			local list = getSavedTpSlots()
			if #list > 0 then
				if autoCycleIndex > #list then
					autoCycleIndex = 1
				end
				if teleportToSlot(list[autoCycleIndex]) then
					autoCycleIndex += 1
					lastReturn = now
					updateTimerLabel()
				end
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
	saveBtn, returnBtn, autoToggle, deathToggle, nearToggle, nearMinus, nearPlus, clearAllBtn, tpTranslateBtn,
	recordBtn, playBtn, loopBtn, previewBtn, clearPathBtn,
	slotMinus, slotPlus, pathSlotMinus, pathSlotPlus,
	resetTpNameBtn, resetWalkNameBtn, clearOneBtn, timerMinus, timerPlus, pageBtn, minBtn, closeBtn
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
syncNameBoxes()
refreshLanguageUI()
