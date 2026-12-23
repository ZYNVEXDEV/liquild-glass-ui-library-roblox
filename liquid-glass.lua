--!strict
-- LiquidGlass v5.4 — Full code + SetBackground + SetAccent
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local Tween = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local RunService = game:GetService("RunService")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")
local VirtualUser = game:GetService("VirtualUser")

local Library = {}
local WHITE = Color3.new(1, 1, 1)
local SMOKE = Color3.fromRGB(16, 18, 26)
local ACCENT_STATE = {color = Color3.fromRGB(222, 192, 138)}
local ACCENT = ACCENT_STATE.color
local DANGER = Color3.fromRGB(255, 90, 110)
local SUCCESS = Color3.fromRGB(80, 220, 120)

local function warn_(...)
	warn("[LiquidGlass]", ...)
end

local function new(class: string, props: {[string]: any}, parent: Instance?): any
	local ok, o = pcall(function()
		local inst: any = Instance.new(class)
		for k, v in props do
			pcall(function() inst[k] = v end)
		end
		inst.Parent = parent
		return inst
	end)
	if not ok then
		warn_("new() failed:", class, o)
		return nil
	end
	return o
end

local function tween(o: Instance?, props: {[string]: any}, t: number?, style: Enum.EasingStyle?, dir: Enum.EasingDirection?)
	if not o then return end
	local ok, err = pcall(function()
		Tween:Create(o, TweenInfo.new(t or 0.25, style or Enum.EasingStyle.Quint, dir or Enum.EasingDirection.Out), props):Play()
	end)
	if not ok then warn_("tween failed:", err) end
end

local function spring(o: Instance?, props: {[string]: any}, t: number?)
	tween(o, props, t or 0.45, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
end

local function glass(o: GuiObject?, radius: number, alpha: number, glow: boolean?)
	if not o then return end
	o.BackgroundColor3 = WHITE
	o.BackgroundTransparency = alpha
	o.BorderSizePixel = 0
	new("UICorner", {CornerRadius = UDim.new(0, radius)}, o)
	local stroke = new("UIStroke", {
		Color = WHITE, Thickness = 1,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	}, o)
	new("UIGradient", {Rotation = 55, Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.1),
		NumberSequenceKeypoint.new(0.5, 0.92),
		NumberSequenceKeypoint.new(1, 0.4),
	})}, stroke)
	if glow then
		local inner = new("UIStroke", {
			Color = ACCENT_STATE.color, Thickness = 0.5,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
			Transparency = 0.85,
		}, o)
		new("UIGradient", {Rotation = -35, Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 0.7),
			NumberSequenceKeypoint.new(0.5, 0.95),
			NumberSequenceKeypoint.new(1, 0.85),
		})}, inner)
	end
end

local function label(parent: Instance?, text: string, size: number?): TextLabel?
	if not parent then return nil end
	return new("TextLabel", {
		BackgroundTransparency = 1, Text = text, TextColor3 = WHITE,
		Font = Enum.Font.GothamMedium, TextSize = size or 14,
		TextXAlignment = Enum.TextXAlignment.Left,
		Position = UDim2.fromOffset(14, 0), Size = UDim2.new(1, -28, 0, 42),
	}, parent)
end

local function isPress(i: InputObject): boolean
	return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch
end

local function isMove(i: InputObject): boolean
	return i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch
end

local UPPER = "ÀÁẢÃẠĂẰẮẲẴẶÂẦẤẨẪẬĐÈÉẺẼẸÊỀẾỂỄỆÌÍỈĨỊÒÓỎÕỌÔỒỐỔỖỘƠỜỚỞỠỢÙÚỦŨỤƯỪỨỬỮỰỲÝỶỸỴАБВГДЕЁЖЗИЙКЛМНОПРСТУФХЦЧШЩЪЫЬЭЮЯÇÑÖÜÄŞĞ"
local LOWER = "àáảãạăằắẳẵặâầấẩẫậđèéẻẽẹêềếểễệìíỉĩịòóỏõọôồốổỗộơờớởỡợùúủũụưừứửữựỳýỷỹỵабвгдеёжзийклмнопрстуфхцчшщъыьэюяçñöüäşğ"
local lowerMap: {[string]: string} = {}
local lowerCodes = {}
for _, code in utf8.codes(LOWER) do table.insert(lowerCodes, utf8.char(code)) end
local n = 0
for _, code in utf8.codes(UPPER) do
	n += 1
	lowerMap[utf8.char(code)] = lowerCodes[n]
end
local function fold(text: string): string
	return (string.gsub(string.lower(text), utf8.charpattern, lowerMap))
end

local KEYS = string.split("Tìm kiếm|Ẩn menu|Hiện menu|Chính|Cài đặt|Chào|Chạy nhanh|Góc nhìn|Giờ|Sáng|Tối|Đóng menu|Chào anh|Xóa|Không có kết quả|Đồng ý|Hủy|Xác nhận", "|")
local LANGUAGES = [[
vi|Tiếng Việt|Tìm kiếm|Ẩn menu|Hiện menu|Chính|Cài đặt|Chào|Chạy nhanh|Góc nhìn|Giờ|Sáng|Tối|Đóng menu|Chào anh|Xóa|Không có kết quả|Đồng ý|Hủy|Xác nhận
en|English|Search|Hide menu|Show menu|Main|Settings|Greet|Run fast|Field of view|Time|Day|Night|Close menu|Hello|Clear|No results|Yes|Cancel|Confirm
zh|中文|搜索|隐藏菜单|显示菜单|主页|设置|打招呼|快速奔跑|视野|时间|白天|夜晚|关闭菜单|你好|清除|无结果|是|取消|确认
ja|日本語|検索|メニューを隠す|メニュー表示|メイン|設定|あいさつ|高速移動|視野角|時間|昼|夜|メニューを閉じる|こんにちは|クリア|結果なし|はい|キャンセル|確認
ko|한국어|검색|메뉴 숨기기|메뉴 보기|메인|설정|인사|빠르게 달리기|시야각|시간|낮|밤|메뉴 닫기|안녕하세요|지우기|결과 없음|예|취소|확인
th|ไทย|ค้นหา|ซ่อนเมนู|แสดงเมนู|หลัก|ตั้งค่า|ทักทาย|วิ่งเร็ว|มุมมอง|เวลา|กลางวัน|กลางคืน|ปิดเมนู|สวัสดี|ล้าง|ไม่พบผลลัพธ์|ใช่|ยกเลิก|ยืนยัน
id|Indonesia|Cari|Sembunyikan|Tampilkan|Utama|Pengaturan|Sapa|Lari cepat|Sudut pandang|Waktu|Siang|Malam|Tutup menu|Halo|Hapus|Tidak ada hasil|Ya|Batal|Konfirmasi
es|Español|Buscar|Ocultar menú|Ver menú|Principal|Ajustes|Saludar|Correr rápido|Campo de visión|Hora|Día|Noche|Cerrar menú|Hola|Borrar|Sin resultados|Sí|Cancelar|Confirmar
fr|Français|Rechercher|Masquer|Afficher|Accueil|Réglages|Saluer|Course rapide|Champ de vision|Heure|Jour|Nuit|Fermer le menu|Bonjour|Effacer|Aucun résultat|Oui|Annuler|Confirmer
de|Deutsch|Suchen|Menü aus|Menü an|Start|Einstellungen|Grüßen|Schnell laufen|Sichtfeld|Zeit|Tag|Nacht|Menü schließen|Hallo|Löschen|Keine Ergebnisse|Ja|Abbrechen|Bestätigen
pt|Português|Pesquisar|Ocultar menu|Mostrar menu|Principal|Ajustes|Saudar|Correr rápido|Campo de visão|Hora|Dia|Noite|Fechar menu|Olá|Limpar|Sem resultados|Sim|Cancelar|Confirmar
ru|Русский|Поиск|Скрыть меню|Показать меню|Главная|Настройки|Привет|Быстрый бег|Угол обзора|Время|День|Ночь|Закрыть меню|Здравствуйте|Очистить|Нет результатов|Да|Отмена|Подтвердить
ar|العربية|بحث|إخفاء القائمة|إظهار القائمة|الرئيسية|الإعدادات|تحية|جري سريع|مجال الرؤية|الوقت|نهار|ليل|إغلاق القائمة|مرحبا|مسح|لا نتائج|نعم|إلغاء|تأكيد
hi|हिन्दी|खोजें|मेनू छिपाएँ|मेनू दिखाएँ|मुख्य|सेटिंग्स|अभिवादन|तेज़ दौड़|दृश्य क्षेत्र|समय|दिन|रात|मेनू बंद करें|नमस्ते|साफ़ करें|कोई परिणाम नहीं|हाँ|रद्द करें|पुष्टि करें
it|Italiano|Cerca|Nascondi menu|Mostra menu|Principale|Impostazioni|Saluta|Corsa veloce|Campo visivo|Ora|Giorno|Notte|Chiudi menu|Ciao|Cancella|Nessun risultato|Sì|Annulla|Conferma
tr|Türkçe|Ara|Menüyü gizle|Menüyü göster|Ana|Ayarlar|Selamla|Hızlı koş|Görüş açısı|Saat|Gündüz|Gece|Menüyü kapat|Merhaba|Temizle|Sonuç yok|Evet|İptal|Onayla]]

function Library.new(title: string, toggleKey: Enum.KeyCode?, loadSeconds: number?)
	local okInit, errInit = pcall(function()
		assert(Players.LocalPlayer, "No LocalPlayer")
	end)
	if not okInit then
		warn_("Init failed:", errInit)
		return nil
	end

	local player = Players.LocalPlayer
	local connections: {RBXScriptConnection} = {}
	local oldGui = player:WaitForChild("PlayerGui"):FindFirstChild("LiquidGlass")
	if oldGui then oldGui:Destroy() end
	local oldBlur = Lighting:FindFirstChild("LiquidGlassBlur")
	if oldBlur then oldBlur:Destroy() end

	local ready = false
	local language = "vi"
	local names: {{string}} = {}
	local words: {[string]: {[string]: string}} = {}
	for _, line in string.split(LANGUAGES, "\n") do
		local parts = string.split(line, "|")
		if parts[1] and #parts > 1 then
			words[parts[1]] = {}
			table.insert(names, {parts[1], parts[2]})
			for index, key in KEYS do
				words[parts[1]][key] = parts[index + 2] or key
			end
		end
	end
	local function T(key: string): string
		return (words[language] and words[language][key]) or key
	end
	local bound: {() -> ()} = {}
	local function bind(update: () -> ())
		table.insert(bound, update)
		pcall(update)
	end

	local gui = new("ScreenGui", {
		Name = "LiquidGlass", ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		IgnoreGuiInset = true,
	}, player:WaitForChild("PlayerGui"))
	if not gui then
		warn_("Cannot create ScreenGui")
		return nil
	end
	local blur = new("BlurEffect", {Name = "LiquidGlassBlur", Size = 10}, Lighting)

	local main = new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(560, 360),
		ClipsDescendants = true,
	}, gui)
	glass(main, 24, 0.28, true)
	main.BackgroundColor3 = SMOKE

	-- ========== BACKGROUND ==========
	local wallpaper = new("ImageLabel", {
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 0,
		ScaleType = Enum.ScaleType.Crop,
		ImageTransparency = 1,
		Visible = false,
	}, main)
	new("UICorner", {CornerRadius = UDim.new(0, 24)}, wallpaper)

	local camera = workspace.CurrentCamera
	local function fitScale(): number
		return math.min(1, camera.ViewportSize.X / 600, camera.ViewportSize.Y / 420)
	end
	local fit = fitScale()
	local scale = new("UIScale", {Scale = fit * 0.85}, main)
	local shown = true

	local mainStroke = main:FindFirstChildOfClass("UIStroke")
	if mainStroke then
		local rim = mainStroke:FindFirstChildOfClass("UIGradient")
		if rim then
			Tween:Create(rim, TweenInfo.new(8, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1), {Rotation = 415}):Play()
		end
	end

	local sheen = new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Size = UDim2.fromOffset(180, 700),
		Position = UDim2.fromScale(0.25, 0.5),
		Rotation = 28, BackgroundColor3 = WHITE, BorderSizePixel = 0,
	}, main)
	new("UIGradient", {Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.5, 0.94),
		NumberSequenceKeypoint.new(1, 1),
	})}, sheen)

	local bar = new("Frame", {
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, 48),
		Active = true,
	}, main)
	local heading = label(bar, title, 17)
	if heading then
		heading.Font = Enum.Font.GothamBold
		heading.Size = UDim2.new(1, -300, 0, 48)
		heading.Position = UDim2.fromOffset(28, 0)
		heading.TextTruncate = Enum.TextTruncate.AtEnd
	end

	local dot = new("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 14, 0, 24),
		Size = UDim2.fromOffset(6, 6),
		BackgroundColor3 = ACCENT_STATE.color,
		BorderSizePixel = 0,
	}, bar)
	new("UICorner", {CornerRadius = UDim.new(1, 0)}, dot)
	Tween:Create(dot, TweenInfo.new(1.4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), {
		BackgroundTransparency = 0.5,
	}):Play()

	local search = new("TextBox", {
		Text = "", PlaceholderText = "Tìm kiếm",
		PlaceholderColor3 = Color3.fromRGB(220, 225, 235),
		TextColor3 = WHITE, Font = Enum.Font.Gotham, TextSize = 13,
		ClearTextOnFocus = false, ClipsDescendants = true,
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -124, 0, 10),
		Size = UDim2.fromOffset(0, 28), Visible = false,
		TextXAlignment = Enum.TextXAlignment.Left,
	}, bar)
	glass(search, 14, 0.86)
	new("UIPadding", {PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 12)}, search)
	bind(function() search.PlaceholderText = T("Tìm kiếm") end)

	local find = new("TextButton", {
		Text = "", AutoButtonColor = false,
		Position = UDim2.new(1, -80, 0, 9),
		Size = UDim2.fromOffset(30, 30),
	}, bar)
	glass(find, 15, 0.82)
	local lens = new("Frame", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(9, 8),
		Size = UDim2.fromOffset(9, 9),
	}, find)
	new("UICorner", {CornerRadius = UDim.new(1, 0)}, lens)
	new("UIStroke", {Color = WHITE, Thickness = 1.6}, lens)
	new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(19, 19),
		Size = UDim2.fromOffset(7, 2), Rotation = 45,
		BackgroundColor3 = WHITE, BorderSizePixel = 0,
	}, find)

	local searching = false
	find.Activated:Connect(function()
		searching = not searching
		if searching then
			search.Visible = true
			tween(search, {Size = UDim2.fromOffset(160, 28)}, 0.35)
			task.wait(0.1)
			search:CaptureFocus()
		else
			search:ReleaseFocus()
			search.Text = ""
			tween(search, {Size = UDim2.fromOffset(0, 28)}, 0.22)
			task.delay(0.22, function()
				if not searching then search.Visible = false end
			end)
		end
	end)

	local close = new("TextButton", {
		Text = "", AutoButtonColor = false,
		Position = UDim2.new(1, -42, 0, 9),
		Size = UDim2.fromOffset(30, 30),
	}, bar)
	glass(close, 15, 0.82)
	for _, angle in {45, -45} do
		local line = new("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(13, 2), Rotation = angle,
			BackgroundColor3 = WHITE, BorderSizePixel = 0,
		}, close)
		new("UICorner", {CornerRadius = UDim.new(1, 0)}, line)
	end

	local function hover(button: TextButton, color: Color3)
		if not button then return end
		local baseSize = button.Size
		button.MouseEnter:Connect(function()
			tween(button, {BackgroundColor3 = color, BackgroundTransparency = 0.35}, 0.2)
			spring(button, {Size = baseSize + UDim2.fromOffset(2, 2)}, 0.3)
		end)
		button.MouseLeave:Connect(function()
			tween(button, {BackgroundColor3 = WHITE, BackgroundTransparency = 0.82}, 0.2)
			spring(button, {Size = baseSize}, 0.3)
		end)
	end
	hover(close, DANGER)
	hover(find, ACCENT_STATE.color)

	local FLOAT_SIZE = 48
	local float = new("TextButton", {
		Text = "", AutoButtonColor = false,
		Position = UDim2.fromOffset(18, 84),
		Size = UDim2.fromOffset(FLOAT_SIZE, FLOAT_SIZE),
	}, gui)
	glass(float, 14, 0.4, true)
	float.BackgroundColor3 = SMOKE

	local iconHolder = new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(22, 22),
		BackgroundTransparency = 1,
	}, float)

	local eye = new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(22, 14),
		BackgroundTransparency = 1,
	}, iconHolder)
	new("UICorner", {CornerRadius = UDim.new(1, 0)}, eye)
	new("UIStroke", {
		Color = WHITE, Thickness = 2,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	}, eye)

	local pupil = new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(7, 7),
		BackgroundColor3 = WHITE,
		BorderSizePixel = 0,
	}, iconHolder)
	new("UICorner", {CornerRadius = UDim.new(1, 0)}, pupil)

	local slash = new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(24, 2),
		Rotation = -45,
		BackgroundColor3 = WHITE,
		BorderSizePixel = 0,
		Visible = false,
	}, iconHolder)
	new("UICorner", {CornerRadius = UDim.new(1, 0)}, slash)

	local function setFloatIcon(visible: boolean)
		if visible then
			slash.Visible = false
			tween(eye, {Size = UDim2.fromOffset(22, 14)}, 0.3)
			tween(pupil, {BackgroundTransparency = 0}, 0.3)
		else
			slash.Visible = true
			tween(eye, {Size = UDim2.fromOffset(22, 4)}, 0.3)
			tween(pupil, {BackgroundTransparency = 1}, 0.3)
		end
	end
	setFloatIcon(true)

	float.MouseEnter:Connect(function()
		tween(float, {BackgroundTransparency = 0.2}, 0.2)
		local stroke = float:FindFirstChildWhichIsA("UIStroke")
		if stroke then tween(stroke, {Color = ACCENT_STATE.color}, 0.2) end
		spring(float, {Size = UDim2.fromOffset(FLOAT_SIZE + 4, FLOAT_SIZE + 4)}, 0.3)
	end)
	float.MouseLeave:Connect(function()
		tween(float, {BackgroundTransparency = 0.4}, 0.2)
		local stroke = float:FindFirstChildWhichIsA("UIStroke")
		if stroke then tween(stroke, {Color = WHITE}, 0.2) end
		spring(float, {Size = UDim2.fromOffset(FLOAT_SIZE, FLOAT_SIZE)}, 0.3)
	end)
	float.InputBegan:Connect(function(i)
		if isPress(i) then
			tween(float, {Size = UDim2.fromOffset(FLOAT_SIZE - 4, FLOAT_SIZE - 4)}, 0.1)
		end
	end)
	float.InputEnded:Connect(function(i)
		if isPress(i) then
			spring(float, {Size = UDim2.fromOffset(FLOAT_SIZE, FLOAT_SIZE)}, 0.4)
		end
	end)

	table.insert(connections, camera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
		fit = fitScale()
		if shown then tween(scale, {Scale = fit}, 0.3) end
	end))

	local function setVisible(visible: boolean)
		shown = visible
		if visible then
			main.Visible = true
			blur.Enabled = true
			spring(scale, {Scale = fit}, 0.5)
			tween(blur, {Size = 10}, 0.4)
		else
			tween(scale, {Scale = 0}, 0.22)
			tween(blur, {Size = 0}, 0.25)
			task.delay(0.22, function()
				if not shown then
					main.Visible = false
					blur.Enabled = false
				end
			end)
		end
		setFloatIcon(visible)
	end
	float.Activated:Connect(function() setVisible(not shown) end)

	main.Visible = false
	float.Visible = false
	task.spawn(function()
		local duration = loadSeconds or 2
		local card = new("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(300, 130),
		}, gui)
		glass(card, 24, 0.28, true)
		card.BackgroundColor3 = SMOKE

		local cardScale = new("UIScale", {Scale = 0.9}, card)
		spring(cardScale, {Scale = 1}, 0.5)

		local titleLabel = label(card, title, 17)
		if titleLabel then
			titleLabel.Font = Enum.Font.GothamBold
			titleLabel.Size = UDim2.new(1, -28, 0, 34)
			titleLabel.Position = UDim2.fromOffset(16, 12)
		end

		local percent = label(card, "0%", 13)
		if percent then
			percent.TextXAlignment = Enum.TextXAlignment.Right
			percent.Position = UDim2.fromOffset(16, 12)
			percent.Size = UDim2.new(1, -32, 0, 34)
			percent.TextColor3 = ACCENT_STATE.color
		end

		local track = new("Frame", {
			Position = UDim2.fromOffset(16, 58),
			Size = UDim2.new(1, -32, 0, 8),
			BackgroundColor3 = WHITE, BackgroundTransparency = 0.78,
			BorderSizePixel = 0,
		}, card)
		new("UICorner", {CornerRadius = UDim.new(1, 0)}, track)

		local fill = new("Frame", {
			Size = UDim2.fromScale(0, 1),
			BackgroundColor3 = ACCENT_STATE.color, BorderSizePixel = 0,
		}, track)
		new("UICorner", {CornerRadius = UDim.new(1, 0)}, fill)

		local ring = new("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.78),
			Size = UDim2.fromOffset(24, 24),
			BackgroundTransparency = 1,
		}, card)
		new("UIStroke", {
			Color = ACCENT_STATE.color, Thickness = 2,
			ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		}, ring)
		new("UICorner", {CornerRadius = UDim.new(1, 0)}, ring)

		local spinnerDot = new("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0),
			Size = UDim2.fromOffset(6, 6),
			BackgroundColor3 = ACCENT_STATE.color,
			BorderSizePixel = 0,
		}, ring)
		new("UICorner", {CornerRadius = UDim.new(1, 0)}, spinnerDot)

		local spinConn = RunService.RenderStepped:Connect(function(dt)
			ring.Rotation = (ring.Rotation + dt * 220) % 360
		end)

		local started = os.clock()
		local progress = 0
		while progress < 1 and gui.Parent do
			task.wait()
			progress = math.min((os.clock() - started) / math.max(duration, 0.1), 1)
			fill.Size = UDim2.fromScale(progress, 1)
			if percent then percent.Text = `{math.floor(progress * 100)}%` end
		end
		if not gui.Parent then spinConn:Disconnect(); return end
		spinConn:Disconnect()

		tween(cardScale, {Scale = 0}, 0.3)
		tween(card, {BackgroundTransparency = 1}, 0.3)
		task.wait(0.3)
		if not gui.Parent then return end
		card:Destroy()
		ready = true
		float.Visible = true
		setVisible(true)
	end)

	new("Frame", {
		Position = UDim2.fromOffset(12, 48),
		Size = UDim2.new(1, -24, 0, 1),
		BackgroundColor3 = WHITE, BackgroundTransparency = 0.88,
		BorderSizePixel = 0,
	}, main)

	local rail = new("Frame", {
		Position = UDim2.fromOffset(8, 56),
		Size = UDim2.new(0, 140, 1, -64),
		BackgroundColor3 = WHITE, BackgroundTransparency = 0.95,
		BorderSizePixel = 0,
		ClipsDescendants = true,
	}, main)
	new("UICorner", {CornerRadius = UDim.new(0, 16)}, rail)

	local userCard = new("Frame", {
		AnchorPoint = Vector2.new(0, 1),
		Position = UDim2.new(0, 0, 1, -2),
		Size = UDim2.new(1, 0, 0, 52),
		BackgroundTransparency = 1,
	}, rail)

	local avatarSize = 34
	local avatarHolder = new("Frame", {
		AnchorPoint = Vector2.new(0, 0.5),
		Position = UDim2.new(0, 8, 0.5, 0),
		Size = UDim2.fromOffset(avatarSize, avatarSize),
		BackgroundColor3 = SMOKE,
		BorderSizePixel = 0,
	}, userCard)
	new("UICorner", {CornerRadius = UDim.new(1, 0)}, avatarHolder)

	local avatar = new("ImageLabel", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		Image = "",
		ImageTransparency = 1,
	}, avatarHolder)
	new("UICorner", {CornerRadius = UDim.new(1, 0)}, avatar)

	new("UIStroke", {
		Color = ACCENT_STATE.color, Thickness = 1.5, Transparency = 0.4,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	}, avatarHolder)

	local online = new("Frame", {
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.fromScale(1, 1),
		Size = UDim2.fromOffset(10, 10),
		BackgroundColor3 = SUCCESS,
		BorderSizePixel = 0,
	}, avatarHolder)
	new("UICorner", {CornerRadius = UDim.new(1, 0)}, online)
	new("UIStroke", {Color = SMOKE, Thickness = 2}, online)
	Tween:Create(online, TweenInfo.new(1.6, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), {
		BackgroundTransparency = 0.4,
	}):Play()

	local displayName = new("TextLabel", {
		BackgroundTransparency = 1,
		Text = player.DisplayName,
		TextColor3 = WHITE,
		Font = Enum.Font.GothamBold,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		AnchorPoint = Vector2.new(0, 0),
		Position = UDim2.fromOffset(48, 9),
		Size = UDim2.new(1, -54, 0, 16),
	}, userCard)

	local username = new("TextLabel", {
		BackgroundTransparency = 1,
		Text = "@" .. player.Name,
		TextColor3 = Color3.fromRGB(200, 205, 215),
		Font = Enum.Font.Gotham,
		TextSize = 10,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		AnchorPoint = Vector2.new(0, 0),
		Position = UDim2.fromOffset(48, 26),
		Size = UDim2.new(1, -54, 0, 14),
	}, userCard)

	task.spawn(function()
		local ok, content = pcall(function()
			return Players:GetUserThumbnailAsync(player.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size100x100)
		end)
		if ok and content and avatar and avatar.Parent then
			avatar.Image = content
			tween(avatar, {ImageTransparency = 0}, 0.4)
		end
	end)

	local function refreshUser()
		displayName.Text = player.DisplayName
		username.Text = "@" .. player.Name
	end
	table.insert(connections, player:GetPropertyChangedSignal("DisplayName"):Connect(refreshUser))

	local side = new("ScrollingFrame", {
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Position = UDim2.fromOffset(6, 6),
		Size = UDim2.new(1, -12, 1, -64),
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollBarThickness = 3,
		ScrollBarImageColor3 = ACCENT_STATE.color,
		ScrollBarImageTransparency = 0.35,
		ScrollingDirection = Enum.ScrollingDirection.Y,
	}, rail)
	new("UIListLayout", {
		Padding = UDim.new(0, 6),
		SortOrder = Enum.SortOrder.LayoutOrder,
	}, side)
	new("UIPadding", {
		PaddingTop = UDim.new(0, 4),
		PaddingBottom = UDim.new(0, 4),
		PaddingLeft = UDim.new(0, 2),
		PaddingRight = UDim.new(0, 6),
	}, side)

	local body = new("Frame", {
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(156, 56),
		Size = UDim2.new(1, -164, 1, -64),
	}, main)

	local dragStart: Vector3? = nil
	local origin = main.Position
	table.insert(connections, bar.InputBegan:Connect(function(i)
		if isPress(i) then dragStart, origin = i.Position, main.Position end
	end))
	table.insert(connections, UIS.InputChanged:Connect(function(i)
		if not isMove(i) then return end
		local rel = (i.Position.X - main.AbsolutePosition.X) / math.max(main.AbsoluteSize.X, 1)
		tween(sheen, {Position = UDim2.fromScale(math.clamp(rel, 0, 1), 0.5)}, 0.6)
		if dragStart then
			local d = i.Position - dragStart
			local halfX, halfY = camera.ViewportSize.X / 2, camera.ViewportSize.Y / 2
			main.Position = UDim2.new(origin.X.Scale, math.clamp(origin.X.Offset + d.X, -halfX, halfX),
				origin.Y.Scale, math.clamp(origin.Y.Offset + d.Y, -halfY, halfY))
		end
	end))
	table.insert(connections, UIS.InputEnded:Connect(function(i)
		if isPress(i) then dragStart = nil end
	end))
	table.insert(connections, UIS.InputBegan:Connect(function(i, typing)
		if ready and not typing and i.KeyCode == (toggleKey or Enum.KeyCode.RightShift) then
			setVisible(not shown)
		end
	end))

	local window = {}
	local pages: {[ScrollingFrame]: TextButton} = {}
	local cleanupTasks: {() -> ()} = {}

	local function registerCleanup(fn: () -> ())
		table.insert(cleanupTasks, fn)
	end

	function window:Destroy()
		for _, c in connections do pcall(function() c:Disconnect() end) end
		for _, fn in cleanupTasks do pcall(fn) end
		if blur then pcall(function() blur:Destroy() end) end
		if gui then pcall(function() gui:Destroy() end) end
	end

	gui.Destroying:Connect(function()
		for _, c in connections do pcall(function() c:Disconnect() end) end
		for _, fn in cleanupTasks do pcall(fn) end
		if blur then pcall(function() blur:Destroy() end) end
	end)

	local closing = false
	close.Activated:Connect(function()
		if closing then return end
		closing = true
		ready = false
		float.Visible = false
		setVisible(false)
		task.delay(0.25, function() window:Destroy() end)
	end)

	local function filter()
		local query = fold(search.Text)
		for page in pages do
			for _, child in page:GetChildren() do
				if child:IsA("GuiButton") or child:GetAttribute("Filterable") then
					local key = child:GetAttribute("Key") or ""
					local match = query == "" or string.find(key, query, 1, true) ~= nil
					child.Visible = match
				end
			end
		end
	end
	search:GetPropertyChangedSignal("Text"):Connect(filter)

	local globe = new("TextButton", {
		Text = "", AutoButtonColor = false,
		Position = UDim2.new(1, -118, 0, 9),
		Size = UDim2.fromOffset(30, 30),
	}, bar)
	glass(globe, 15, 0.82)
	hover(globe, ACCENT_STATE.color)
	for _, width in {14, 6} do
		local ring2 = new("Frame", {
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(width, 14),
		}, globe)
		new("UICorner", {CornerRadius = UDim.new(1, 0)}, ring2)
		new("UIStroke", {Color = WHITE, Thickness = 1.2}, ring2)
	end
	new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(14, 1),
		BackgroundColor3 = WHITE, BorderSizePixel = 0,
	}, globe)

	local menu = new("ScrollingFrame", {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -12, 0, 48),
		Size = UDim2.fromOffset(160, 0),
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollBarThickness = 2,
		Visible = false, ZIndex = 5,
	}, main)
	glass(menu, 14, 0.05)
	menu.BackgroundColor3 = SMOKE
	new("UIListLayout", {SortOrder = Enum.SortOrder.LayoutOrder}, menu)
	new("UIPadding", {PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 4)}, menu)

	local choosing = false
	local function openMenu(open: boolean)
		choosing = open
		if open then
			menu.Visible = true
			menu.Size = UDim2.fromOffset(160, 0)
			spring(menu, {Size = UDim2.fromOffset(160, 250)}, 0.4)
		else
			tween(menu, {Size = UDim2.fromOffset(160, 0)}, 0.22)
			task.delay(0.22, function()
				if not choosing then menu.Visible = false end
			end)
		end
	end
	globe.Activated:Connect(function() openMenu(not choosing) end)

	function window:SetLanguage(code: string)
		if not words[code] then return end
		language = code
		for _, update in bound do pcall(update) end
		filter()
	end

	function window:AddTranslations(code: string, entries: {[string]: string})
		if not words[code] then return end
		for key, value in entries do words[code][key] = value end
		window:SetLanguage(language)
	end

	function window:SetBackground(image: string, fade: number?)
		wallpaper.Image = image
		wallpaper.Visible = true
		tween(wallpaper, {ImageTransparency = math.clamp(fade or 0.55, 0, 1)}, 0.5)
	end

	function window:SetAccent(color: Color3)
		local old = ACCENT_STATE.color
		ACCENT_STATE.color = color
		for _, o in gui:GetDescendants() do
			if o:IsA("UIStroke") then
				if o.Color == old then o.Color = color end
			elseif o:IsA("GuiObject") then
				if o.BackgroundColor3 == old then o.BackgroundColor3 = color end
				if (o:IsA("TextLabel") or o:IsA("TextButton")) and o.TextColor3 == old then
					o.TextColor3 = color
				end
			end
		end
		if heading then
			local hs = heading:FindFirstChildOfClass("UIGradient")
			if hs then hs.Color = ColorSequence.new(WHITE, color) end
		end
	end

	for _, entry in names do
		local item = new("TextButton", {
			Text = entry[2], TextColor3 = WHITE,
			Font = Enum.Font.Gotham, TextSize = 13,
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 0, 30),
			TextXAlignment = Enum.TextXAlignment.Left,
		}, menu)
		new("UIPadding", {PaddingLeft = UDim.new(0, 12)}, item)
		item.MouseEnter:Connect(function()
			tween(item, {BackgroundTransparency = 0.85, TextColor3 = ACCENT_STATE.color}, 0.15)
		end)
		item.MouseLeave:Connect(function()
			tween(item, {BackgroundTransparency = 1, TextColor3 = WHITE}, 0.15)
		end)
		item.Activated:Connect(function()
			window:SetLanguage(entry[1])
			openMenu(false)
		end)
	end

	local toasts = new("Frame", {
		BackgroundTransparency = 1,
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -20, 1, -20),
		Size = UDim2.new(0, 280, 1, -40),
	}, gui)
	new("UIListLayout", {
		Padding = UDim.new(0, 8),
		VerticalAlignment = Enum.VerticalAlignment.Bottom,
	}, toasts)

	function window:Notify(text: string, seconds: number?, kind: string?)
		local slot = new("Frame", {
			BackgroundTransparency = 1,
			Size = UDim2.fromOffset(280, 46),
		}, toasts)
		if not slot then return end
		local toast = new("Frame", {
			Position = UDim2.fromOffset(320, 0),
			Size = UDim2.fromScale(1, 1),
		}, slot)
		glass(toast, 14, 0.2, true)
		toast.BackgroundColor3 = SMOKE

		local barColor = ACCENT_STATE.color
		if kind == "error" then barColor = DANGER
		elseif kind == "success" then barColor = SUCCESS end

		local accentBar = new("Frame", {
			Position = UDim2.fromOffset(0, 8),
			Size = UDim2.fromOffset(3, 30),
			BackgroundColor3 = barColor,
			BorderSizePixel = 0,
		}, toast)
		new("UICorner", {CornerRadius = UDim.new(1, 0)}, accentBar)

		local textLabel = label(toast, T(text))
		if textLabel then
			textLabel.Position = UDim2.fromOffset(16, 0)
		end

		local timer = new("Frame", {
			Position = UDim2.new(0, 14, 1, -5),
			Size = UDim2.new(1, -28, 0, 2),
			BackgroundColor3 = barColor, BorderSizePixel = 0,
		}, toast)
		new("UICorner", {CornerRadius = UDim.new(1, 0)}, timer)
		local dur = seconds or 3
		Tween:Create(timer, TweenInfo.new(dur, Enum.EasingStyle.Linear), {Size = UDim2.fromOffset(0, 2)}):Play()

		spring(toast, {Position = UDim2.new()}, 0.5)

		task.delay(dur, function()
			tween(toast, {Position = UDim2.fromOffset(320, 0)}, 0.35)
			task.wait(0.35)
			if slot then slot:Destroy() end
		end)
	end

	function window:Confirm(title_: string, message: string, onYes: () -> (), onNo: (() -> ())?)
		local overlay = new("Frame", {
			Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = Color3.new(0, 0, 0),
			BackgroundTransparency = 1,
			ZIndex = 20,
		}, gui)

		local box = new("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(300, 160),
		}, overlay)
		glass(box, 18, 0.15, true)
		box.BackgroundColor3 = SMOKE

		local boxScale = new("UIScale", {Scale = 0.85}, box)
		spring(boxScale, {Scale = 1}, 0.45)
		tween(overlay, {BackgroundTransparency = 0.5}, 0.25)

		local tLabel = label(box, title_, 15)
		if tLabel then
			tLabel.Font = Enum.Font.GothamBold
			tLabel.Size = UDim2.new(1, -28, 0, 32)
			tLabel.Position = UDim2.fromOffset(14, 10)
		end

		local mLabel = label(box, message, 12)
		if mLabel then
			mLabel.TextWrapped = true
			mLabel.TextYAlignment = Enum.TextYAlignment.Top
			mLabel.TextColor3 = Color3.fromRGB(200, 205, 215)
			mLabel.Size = UDim2.new(1, -28, 0, 40)
			mLabel.Position = UDim2.fromOffset(14, 44)
		end

		local function btn(text: string, color: Color3, xPos: number, callback: () -> ())
			local b = new("TextButton", {
				Text = text, TextColor3 = WHITE,
				Font = Enum.Font.GothamMedium, TextSize = 13,
				AutoButtonColor = false,
				AnchorPoint = Vector2.new(1, 1),
				Position = UDim2.new(xPos, 0, 1, -14),
				Size = UDim2.fromOffset(80, 30),
			}, box)
			glass(b, 12, 0.75)
			b.MouseEnter:Connect(function()
				tween(b, {BackgroundColor3 = color, BackgroundTransparency = 0.4}, 0.2)
			end)
			b.MouseLeave:Connect(function()
				tween(b, {BackgroundColor3 = WHITE, BackgroundTransparency = 0.75}, 0.2)
			end)
			b.Activated:Connect(callback)
			return b
		end

		local function dismiss()
			tween(boxScale, {Scale = 0.85}, 0.2)
			tween(overlay, {BackgroundTransparency = 1}, 0.2)
			task.wait(0.2)
			overlay:Destroy()
		end

		btn(T("Hủy"), Color3.fromRGB(120, 120, 130), 0.5, function()
			dismiss()
			if onNo then task.spawn(onNo) end
		end)
		btn(T("Đồng ý"), DANGER, 1, function()
			dismiss()
			task.spawn(onYes)
		end)
	end

	function window:Tab(name: string)
		local page = new("ScrollingFrame", {
			BackgroundTransparency = 1, BorderSizePixel = 0,
			Size = UDim2.fromScale(1, 1),
			CanvasSize = UDim2.new(),
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			ScrollBarThickness = 2, Visible = false,
		}, body)
		new("UIListLayout", {Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder}, page)
		new("UIPadding", {
			PaddingTop = UDim.new(0, 2),
			PaddingLeft = UDim.new(0, 2),
			PaddingRight = UDim.new(0, 6),
		}, page)

		local button = new("TextButton", {
			Text = name, TextTruncate = Enum.TextTruncate.AtEnd,
			TextColor3 = WHITE, Font = Enum.Font.GothamMedium,
			TextSize = 14, AutoButtonColor = false,
			Size = UDim2.new(1, 0, 0, 34),
		}, side)
		glass(button, 10, 1)
		local outline = button:FindFirstChildOfClass("UIStroke")
		if outline then outline.Enabled = false end
		local mark = new("Frame", {
			Name = "Mark", AnchorPoint = Vector2.new(0, 0.5),
			Position = UDim2.new(0, 3, 0.5, 0),
			Size = UDim2.fromOffset(3, 0),
			BackgroundColor3 = ACCENT_STATE.color, BorderSizePixel = 0,
		}, button)
		new("UICorner", {CornerRadius = UDim.new(1, 0)}, mark)
		bind(function() button.Text = T(name) end)

		local function select()
			for p, b in pages do
				local active = p == page
				if active and not p.Visible then
					p.Position = UDim2.fromOffset(28, 0)
					p.Visible = true
					tween(p, {Position = UDim2.new()}, 0.4)
					local order = 0
					for _, child in p:GetChildren() do
						if child:IsA("GuiButton") and child.Visible then
							local s = child:FindFirstChildOfClass("UIScale")
							if s then
								s.Scale = 0.88
								task.delay(order * 0.045, function()
									spring(s, {Scale = 1}, 0.45)
								end)
								order += 1
							end
						end
					end
				else
					p.Visible = false
				end
				tween(b, {
					BackgroundTransparency = if active then 0.9 else 1,
					TextColor3 = if active then ACCENT_STATE.color else WHITE,
				})
				local bMark = b:FindFirstChild("Mark")
				if bMark and bMark:IsA("Frame") then
					tween(bMark, {Size = UDim2.fromOffset(3, if active then 18 else 0)}, 0.3)
				end
			end
		end
		pages[page] = button
		button.Activated:Connect(select)
		if not body:GetAttribute("Selected") then
			body:SetAttribute("Selected", true)
			select()
		end

		local tab = {}

		local function row(text: string, height: number?): TextButton?
			local r = new("TextButton", {
				Text = "", AutoButtonColor = false,
				ClipsDescendants = true,
				Size = UDim2.new(1, 0, 0, height or 42),
			}, page)
			if not r then return nil end
			glass(r, 12, 0.94)
			local pop = new("UIScale", {}, r)
			local caption = label(r, text)

			r.MouseEnter:Connect(function()
				tween(r, {BackgroundTransparency = 0.86}, 0.22)
				tween(pop, {Scale = 1.02}, 0.3)
			end)
			r.MouseLeave:Connect(function()
				tween(r, {BackgroundTransparency = 0.94}, 0.22)
				spring(pop, {Scale = 1}, 0.35)
			end)
			r.InputEnded:Connect(function(i)
				if isPress(i) then spring(pop, {Scale = 1}, 0.4) end
			end)
			r.InputBegan:Connect(function(i)
				if not isPress(i) then return end
				tween(pop, {Scale = 0.97}, 0.1)
				local localX = (i.Position.X - r.AbsolutePosition.X) / scale.Scale
				local localY = (i.Position.Y - r.AbsolutePosition.Y) / scale.Scale
				for layer = 1, 2 do
					local ripple = new("Frame", {
						AnchorPoint = Vector2.new(0.5, 0.5),
						BackgroundColor3 = WHITE,
						BackgroundTransparency = 0.72 + layer * 0.08,
						BorderSizePixel = 0,
						Size = UDim2.new(),
						Position = UDim2.fromOffset(localX, localY),
					}, r)
					new("UICorner", {CornerRadius = UDim.new(1, 0)}, ripple)
					tween(ripple, {
						Size = UDim2.fromOffset(600, 600),
						BackgroundTransparency = 1,
					}, 0.7 + layer * 0.15)
					task.delay(0.85, function() ripple:Destroy() end)
				end
			end)
			bind(function()
				if caption then caption.Text = T(text) end
				r:SetAttribute("Key", fold(T(text) .. " " .. text))
			end)
			r.Visible = string.find(r:GetAttribute("Key") or "", fold(search.Text), 1, true) ~= nil
			return r
		end

		function tab:Section(text: string)
			local holder = new("Frame", {
				BackgroundTransparency = 1,
				Size = UDim2.new(1, 0, 0, 30),
			}, page)
			holder:SetAttribute("Filterable", true)
			bind(function()
				holder:SetAttribute("Key", fold(T(text) .. " " .. text))
			end)
			local lbl = label(holder, text, 13)
			if lbl then
				lbl.Font = Enum.Font.GothamBold
				lbl.TextColor3 = ACCENT_STATE.color
				lbl.Size = UDim2.new(1, -28, 1, 0)
				lbl.Position = UDim2.fromOffset(4, 0)
			end
			bind(function() if lbl then lbl.Text = T(text) end end)
		end

		function tab:Divider()
			new("Frame", {
				Size = UDim2.new(1, 0, 0, 1),
				BackgroundColor3 = WHITE,
				BackgroundTransparency = 0.85,
				BorderSizePixel = 0,
			}, page)
		end

		function tab:Paragraph(text: string)
			local holder = new("Frame", {
				BackgroundTransparency = 1,
				Size = UDim2.new(1, 0, 0, 30),
				AutomaticSize = Enum.AutomaticSize.Y,
			}, page)
			holder:SetAttribute("Filterable", true)
			local lbl = label(holder, text, 12)
			if lbl then
				lbl.TextWrapped = true
				lbl.TextYAlignment = Enum.TextYAlignment.Top
				lbl.TextColor3 = Color3.fromRGB(190, 195, 205)
				lbl.Size = UDim2.new(1, -28, 0, 0)
				lbl.Position = UDim2.fromOffset(4, 2)
				lbl.AutomaticSize = Enum.AutomaticSize.Y
			end
			bind(function()
				if lbl then lbl.Text = T(text) end
				holder:SetAttribute("Key", fold(T(text) .. " " .. text))
			end)
		end

		function tab:Button(text: string, callback: () -> (), variant: string?)
			local r = row(text)
			if not r then return end
			if variant then
				local stroke = r:FindFirstChildOfClass("UIStroke")
				if stroke then
					local c = ACCENT_STATE.color
					if variant == "danger" then c = DANGER
					elseif variant == "success" then c = SUCCESS end
					tween(stroke, {Color = c}, 0)
				end
			end
			r.Activated:Connect(function()
				r.BackgroundTransparency = 0.55
				tween(r, {BackgroundTransparency = 0.94}, 0.45)
				task.spawn(function()
					local ok, err = pcall(callback)
					if not ok then warn_("Button callback error:", err) end
				end)
			end)
		end

		function tab:Toggle(text: string, default: boolean, callback: (boolean) -> ())
			local state = default
			local r = row(text)
			if not r then return end
			local track = new("Frame", {
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -12, 0.5, 0),
				Size = UDim2.fromOffset(42, 24),
			}, r)
			glass(track, 12, 0.8)
			local knob = new("Frame", {
				Size = UDim2.fromOffset(18, 18),
				BackgroundColor3 = WHITE,
			}, track)
			new("UICorner", {CornerRadius = UDim.new(1, 0)}, knob)

			local function render()
				if state then
					spring(knob, {Position = UDim2.fromOffset(21, 3)}, 0.45)
					tween(track, {BackgroundColor3 = ACCENT_STATE.color, BackgroundTransparency = 0.2}, 0.3)
					tween(knob, {BackgroundColor3 = SMOKE}, 0.3)
				else
					spring(knob, {Position = UDim2.fromOffset(3, 3)}, 0.45)
					tween(track, {BackgroundColor3 = WHITE, BackgroundTransparency = 0.8}, 0.3)
					tween(knob, {BackgroundColor3 = WHITE}, 0.3)
				end
			end
			render()

			r.Activated:Connect(function()
				state = not state
				knob.Size = UDim2.fromOffset(24, 18)
				spring(knob, {Size = UDim2.fromOffset(18, 18)}, 0.45)
				render()
				task.spawn(function()
					local ok, err = pcall(callback, state)
					if not ok then warn_("Toggle callback error:", err) end
				end)
			end)

			if default then
				task.spawn(function()
					local ok, err = pcall(callback, true)
					if not ok then warn_("Toggle init callback error:", err) end
				end)
			end
		end

		function tab:Slider(text: string, min: number, max: number, default: number, callback: (number) -> ())
			assert(max > min, "max phải lớn hơn min")
			local r = row(text, 58)
			if not r then return end
			local title_ = r:FindFirstChildOfClass("TextLabel")
			if not title_ then return end
			title_.Size = UDim2.new(1, -28, 0, 34)

			local track = new("Frame", {
				Position = UDim2.new(0, 14, 1, -18),
				Size = UDim2.new(1, -28, 0, 6),
				BackgroundTransparency = 0.75,
				BorderSizePixel = 0, Active = true,
			}, r)
			local fill = new("Frame", {BackgroundColor3 = ACCENT_STATE.color, BorderSizePixel = 0}, track)
			local thumb = new("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.fromScale(1, 0.5),
				Size = UDim2.fromOffset(14, 14),
				BackgroundColor3 = WHITE, BorderSizePixel = 0,
			}, fill)
			new("UICorner", {CornerRadius = UDim.new(1, 0)}, thumb)
			new("UIStroke", {Color = ACCENT_STATE.color, Thickness = 2}, thumb)
			new("UICorner", {CornerRadius = UDim.new(1, 0)}, track)
			new("UICorner", {CornerRadius = UDim.new(1, 0)}, fill)

			local sliding = false
			local current = default
			local function set(value: number, fire: boolean)
				value = math.clamp(math.round(value), min, max)
				tween(fill, {Size = UDim2.fromScale((value - min) / (max - min), 1)}, 0.12)
				current = value
				title_.Text = `{T(text)}: {value}`
				if fire then
					task.spawn(function()
						local ok, err = pcall(callback, value)
						if not ok then warn_("Slider callback error:", err) end
					end)
				end
			end
			local function fromX(x: number)
				set(min + (max - min) * (x - track.AbsolutePosition.X) / math.max(track.AbsoluteSize.X, 1), true)
			end
			set(default, false)
			bind(function() title_.Text = `{T(text)}: {current}` end)

			r.InputBegan:Connect(function(i)
				if isPress(i) then
					sliding = true
					page.ScrollingEnabled = false
					fromX(i.Position.X)
				end
			end)
			table.insert(connections, UIS.InputChanged:Connect(function(i)
				if sliding and isMove(i) then fromX(i.Position.X) end
			end))
			table.insert(connections, UIS.InputEnded:Connect(function(i)
				if isPress(i) and sliding then
					sliding = false
					page.ScrollingEnabled = true
				end
			end))
		end

		function tab:Dropdown(text: string, options: {string}, callback: (string) -> ())
			local r = row(text)
			if not r then return end
			local title_ = r:FindFirstChildOfClass("TextLabel")
			if not title_ then return end
			title_.Size = UDim2.new(1, -56, 0, 42)
			title_.TextTruncate = Enum.TextTruncate.AtEnd
			local open = false
			local chosen: string? = nil
			local function renderTitle()
				title_.Text = if chosen then `{T(text)}: {T(chosen)}` else T(text)
			end
			bind(renderTitle)
			local arrow = new("TextLabel", {
				BackgroundTransparency = 1, Text = ">", TextColor3 = ACCENT_STATE.color,
				Font = Enum.Font.GothamBold, TextSize = 14,
				Position = UDim2.new(1, -34, 0, 11),
				Size = UDim2.fromOffset(20, 20),
			}, r)
			local function resize()
				tween(arrow, {Rotation = if open then 90 else 0}, 0.3)
				spring(r, {Size = UDim2.new(1, 0, 0, if open then 42 + #options * 32 else 42)}, 0.4)
			end
			r.Activated:Connect(function()
				open = not open
				resize()
			end)
			for index, option in options do
				local item = new("TextButton", {
					Text = option, TextColor3 = WHITE,
					Font = Enum.Font.Gotham, TextSize = 13,
					Position = UDim2.fromOffset(8, 42 + (index - 1) * 32),
					Size = UDim2.new(1, -16, 0, 28),
					TextXAlignment = Enum.TextXAlignment.Left,
				}, r)
				glass(item, 10, 0.92)
				new("UIPadding", {PaddingLeft = UDim.new(0, 10)}, item)
				local check = new("Frame", {
					AnchorPoint = Vector2.new(1, 0.5),
					Position = UDim2.new(1, -10, 0.5, 0),
					Size = UDim2.fromOffset(0, 0),
					BackgroundColor3 = ACCENT_STATE.color,
					BorderSizePixel = 0,
				}, item)
				new("UICorner", {CornerRadius = UDim.new(1, 0)}, check)
				bind(function() item.Text = T(option) end)
				item.Activated:Connect(function()
					open = false
					resize()
					chosen = option
					renderTitle()
					task.spawn(function()
						local ok, err = pcall(callback, option)
						if not ok then warn_("Dropdown callback error:", err) end
					end)
				end)
			end
		end

		function tab:Input(text: string, default: string, callback: (string) -> ())
			local r = row(text, 58)
			if not r then return end
			local title_ = r:FindFirstChildOfClass("TextLabel")
			if not title_ then return end
			title_.Size = UDim2.new(1, -28, 0, 32)
			title_.Position = UDim2.fromOffset(14, 4)
			local box = new("TextBox", {
				Text = default,
				PlaceholderText = "...",
				PlaceholderColor3 = Color3.fromRGB(200, 205, 215),
				TextColor3 = WHITE,
				Font = Enum.Font.Gotham, TextSize = 12,
				ClearTextOnFocus = false,
				TextXAlignment = Enum.TextXAlignment.Left,
				Position = UDim2.new(0, 14, 1, -26),
				Size = UDim2.new(1, -28, 0, 22),
			}, r)
			glass(box, 8, 0.85)
			new("UIPadding", {PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10)}, box)
			box.FocusLost:Connect(function()
				task.spawn(function()
					local ok, err = pcall(callback, box.Text)
					if not ok then warn_("Input callback error:", err) end
				end)
			end)
			bind(function()
				title_.Text = T(text)
				r:SetAttribute("Key", fold(T(text) .. " " .. text))
			end)
		end

		function tab:Character()
			local function getHumanoid(): Humanoid?
				local char = player.Character
				if not char then return nil end
				return char:FindFirstChildOfClass("Humanoid")
			end
			local function getRoot(): BasePart?
				local char = player.Character
				if not char then return nil end
				return char:FindFirstChild("HumanoidRootPart") :: BasePart?
			end

			tab:Section("Tốc độ")
			tab:Slider("Tốc độ di chuyển", 8, 200, 16, function(v)
				local h = getHumanoid()
				if h then h.WalkSpeed = v end
			end)
			tab:Button("Reset tốc độ", function()
				local h = getHumanoid()
				if h then h.WalkSpeed = 16 end
				window:Notify("Đã reset tốc độ", 2, "success")
			end)

			tab:Section("Nhảy")
			tab:Slider("Lực nhảy", 50, 500, 50, function(v)
				local h = getHumanoid()
				if h then h.JumpPower = v end
			end)
			tab:Button("Reset lực nhảy", function()
				local h = getHumanoid()
				if h then h.JumpPower = 50 end
				window:Notify("Đã reset lực nhảy", 2, "success")
			end)

			local infConn: RBXScriptConnection? = nil
			tab:Toggle("Nhảy vô hạn", false, function(on)
				if on then
					infConn = UIS.InputBegan:Connect(function(i, typing)
						if typing then return end
						if i.KeyCode == Enum.KeyCode.Space then
							local h = getHumanoid()
							if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end
						end
					end)
					registerCleanup(function()
						if infConn then infConn:Disconnect(); infConn = nil end
					end)
				else
					if infConn then infConn:Disconnect(); infConn = nil end
				end
			end)

			local noclipConn: RBXScriptConnection? = nil
			tab:Toggle("Xuyên vật thể (Noclip)", false, function(on)
				if on then
					noclipConn = RunService.Stepped:Connect(function()
						local char = player.Character
						if not char then return end
						for _, part in char:GetDescendants() do
							if part:IsA("BasePart") then
								part.CanCollide = false
							end
						end
					end)
					registerCleanup(function()
						if noclipConn then noclipConn:Disconnect(); noclipConn = nil end
					end)
				else
					if noclipConn then noclipConn:Disconnect(); noclipConn = nil end
					local char = player.Character
					if char then
						for _, part in char:GetDescendants() do
							if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
								part.CanCollide = true
							end
						end
					end
				end
			end)

			tab:Toggle("Bất tử (client)", false, function(on)
				local char = player.Character
				if not char then return end
				local h = char:FindFirstChildOfClass("Humanoid")
				if h then
					if on then
						h.MaxHealth = math.huge
						h.Health = math.huge
					else
						h.MaxHealth = 100
						h.Health = 100
					end
				end
			end)

			tab:Slider("Độ cao hip", -5, 10, 0, function(v)
				local h = getHumanoid()
				if h then h.HipHeight = v end
			end)

			tab:Button("Hồi sinh nhân vật", function()
				local char = player.Character
				if char then
					local h = char:FindFirstChildOfClass("Humanoid")
					if h then h.Health = 0 end
				end
			end, "danger")
		end

		function tab:Movement()
			local function getRoot(): BasePart?
				local char = player.Character
				if not char then return nil end
				return char:FindFirstChild("HumanoidRootPart") :: BasePart?
			end

			local flying = false
			local flyBV: BodyVelocity? = nil
			local flyBG: BodyGyro? = nil
			local flyConn: RBXScriptConnection? = nil

			local function stopFly()
				flying = false
				if flyBV then pcall(function() flyBV:Destroy() end); flyBV = nil end
				if flyBG then pcall(function() flyBG:Destroy() end); flyBG = nil end
				if flyConn then pcall(function() flyConn:Disconnect() end); flyConn = nil end
			end

			tab:Section("Bay")
			tab:Toggle("Bay (Fly)", false, function(on)
				if on then
					flying = true
					local hrp = getRoot()
					if not hrp then
						window:Notify("Không tìm thấy nhân vật", 2, "error")
						return
					end

					local ok1, bv = pcall(function() return Instance.new("BodyVelocity") end)
					if ok1 and bv then
						bv.MaxForce = Vector3.new(1e5, 1e5, 1e5)
						bv.Velocity = Vector3.zero
						bv.P = 1250
						bv.Parent = hrp
						flyBV = bv
					end
					local ok2, bg = pcall(function() return Instance.new("BodyGyro") end)
					if ok2 and bg then
						bg.MaxTorque = Vector3.new(1e5, 1e5, 1e5)
						bg.P = 1250
						bg.D = 50
						bg.Parent = hrp
						flyBG = bg
					end

					flyConn = RunService.RenderStepped:Connect(function()
						if not flying then return end
						local cam = workspace.CurrentCamera
						local move = Vector3.zero
						if UIS:IsKeyDown(Enum.KeyCode.W) then move += cam.CFrame.LookVector end
						if UIS:IsKeyDown(Enum.KeyCode.S) then move -= cam.CFrame.LookVector end
						if UIS:IsKeyDown(Enum.KeyCode.A) then move -= cam.CFrame.RightVector end
						if UIS:IsKeyDown(Enum.KeyCode.D) then move += cam.CFrame.RightVector end
						if UIS:IsKeyDown(Enum.KeyCode.Space) then move += Vector3.yAxis end
						if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then move -= Vector3.yAxis end

						if flyBV and flyBV.Parent then flyBV.Velocity = move * 80 end
						if flyBG and flyBG.Parent then flyBG.CFrame = cam.CFrame end
					end)
					registerCleanup(stopFly)
				else
					stopFly()
				end
			end)

			tab:Section("Dịch chuyển")
			local playerNames = {}
			for _, p in Players:GetPlayers() do
				if p ~= player then table.insert(playerNames, p.Name) end
			end
			if #playerNames > 0 then
				tab:Dropdown("Teleport tới người chơi", playerNames, function(name)
					local target = Players:FindFirstChild(name)
					if target and target.Character then
						local hrp = target.Character:FindFirstChild("HumanoidRootPart")
						local myHrp = getRoot()
						if hrp and myHrp then
							myHrp.CFrame = hrp.CFrame + Vector3.new(0, 2, 0)
							window:Notify(`Đã tới {name}`, 2, "success")
						end
					end
				end)
			end
		end

		function tab:Visuals()
			tab:Section("Hiển thị")

			tab:Toggle("Fullbright", false, function(on)
				if on then
					Lighting.Brightness = 2
					Lighting.ClockTime = 14
					Lighting.FogEnd = 100000
					Lighting.GlobalShadows = false
				else
					Lighting.Brightness = 1
					Lighting.GlobalShadows = true
				end
			end)

			tab:Slider("Góc nhìn (FOV)", 40, 120, 70, function(v)
				workspace.CurrentCamera.FieldOfView = v
			end)

			local crosshairGui: ScreenGui? = nil
			tab:Toggle("Tâm ngắm (Crosshair)", false, function(on)
				if on then
					if crosshairGui then crosshairGui:Destroy() end
					crosshairGui = new("ScreenGui", {
						Name = "LGCrosshair",
						IgnoreGuiInset = true,
						ResetOnSpawn = false,
					}, player:WaitForChild("PlayerGui"))
					if not crosshairGui then return end
					local center = new("Frame", {
						AnchorPoint = Vector2.new(0.5, 0.5),
						Position = UDim2.fromScale(0.5, 0.5),
						Size = UDim2.fromOffset(0, 0),
						BackgroundTransparency = 1,
					}, crosshairGui)
					for _, dir in {Vector2.new(1, 0), Vector2.new(-1, 0), Vector2.new(0, 1), Vector2.new(0, -1)} do
						new("Frame", {
							AnchorPoint = Vector2.new(0.5, 0.5),
							Position = UDim2.fromOffset(dir.X * 10, dir.Y * 10),
							Size = if dir.X ~= 0 then UDim2.fromOffset(8, 2) else UDim2.fromOffset(2, 8),
							BackgroundColor3 = WHITE,
							BorderSizePixel = 0,
						}, center)
					end
				else
					if crosshairGui then crosshairGui:Destroy(); crosshairGui = nil end
				end
			end)

			local espFolder: Folder? = nil
			local espConn: RBXScriptConnection? = nil
			local function removeESP()
				if espFolder then pcall(function() espFolder:Destroy() end); espFolder = nil end
				if espConn then pcall(function() espConn:Disconnect() end); espConn = nil end
			end

			tab:Toggle("ESP (khung + tên)", false, function(on)
				if on then
					if espFolder then espFolder:Destroy() end
					espFolder = new("Folder", {Name = "LG_ESP"}, workspace)
					if not espFolder then return end
					espConn = RunService.RenderStepped:Connect(function()
						if not espFolder then return end
						for _, box in espFolder:GetChildren() do
							local p = Players:FindFirstChild(box.Name)
							if not p or not p.Character then
								box:Destroy()
							else
								local hrp = p.Character:FindFirstChild("HumanoidRootPart")
								if hrp and box:IsA("Highlight") then
									box.Adornee = hrp
								end
							end
						end
						for _, p in Players:GetPlayers() do
							if p ~= player and p.Character then
								local hrp = p.Character:FindFirstChild("HumanoidRootPart")
								if hrp and espFolder and not espFolder:FindFirstChild(p.Name) then
									local hl = new("Highlight", {
										Name = p.Name,
										Adornee = hrp,
										FillTransparency = 1,
										OutlineColor = ACCENT_STATE.color,
										OutlineSize = 2,
									}, espFolder)
									if hl then
										new("BillboardGui", {
											Name = "Label",
											Adornee = hrp,
											Size = UDim2.fromOffset(100, 20),
											StudsOffset = Vector3.new(0, 2.5, 0),
											AlwaysOnTop = true,
										}, hl)
									end
								end
							end
						end
					end)
					registerCleanup(removeESP)
				else
					removeESP()
				end
			end)
			registerCleanup(removeESP)
		end

		function tab:Misc()
			tab:Section("Tiện ích")

			local afkConn: RBXScriptConnection? = nil
			tab:Toggle("Chống AFK", false, function(on)
				if on then
					afkConn = player.Idled:Connect(function()
						VirtualUser:CaptureController()
						VirtualUser:ClickButton2(Vector2.zero)
					end)
					registerCleanup(function()
						if afkConn then afkConn:Disconnect(); afkConn = nil end
					end)
				else
					if afkConn then afkConn:Disconnect(); afkConn = nil end
				end
			end)

			tab:Button("Chơi lại (Rejoin)", function()
				TeleportService:Teleport(game.PlaceId, player)
			end)

			tab:Button("Đổi server", function()
				local ok, response = pcall(function()
					return game:HttpGet(
						`https://games.roblox.com/v1/games/{game.PlaceId}/servers/Public?sortOrder=Asc&limit=100`
					)
				end)
				if not ok then
					window:Notify("Không thể lấy server list", 2, "error")
					return
				end
				local ok2, data = pcall(function() return HttpService:JSONDecode(response) end)
				if ok2 and data and data.data then
					for _, srv in data.data do
						if srv.id ~= game.JobId then
							TeleportService:TeleportToPlaceInstance(game.PlaceId, srv.id, player)
							return
						end
					end
				end
				window:Notify("Không tìm thấy server", 2, "error")
			end)

			tab:Section("Nhân vật")
			tab:Button("Freeze", function()
				local char = player.Character
				if char then
					local h = char:FindFirstChildOfClass("Humanoid")
					if h then
						h.WalkSpeed = 0
						h.JumpPower = 0
					end
				end
			end)
			tab:Button("Unfreeze", function()
				local char = player.Character
				if char then
					local h = char:FindFirstChildOfClass("Humanoid")
					if h then
						h.WalkSpeed = 16
						h.JumpPower = 50
					end
				end
			end)
		end

		return tab
	end

	return window
end

return Library
