--!strict
-- LiquidGlass: ModuleScript, đặt trong ReplicatedStorage, gọi từ LocalScript.
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local Tween = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")

local Library = {}
local WHITE = Color3.new(1, 1, 1)
local SMOKE = Color3.fromRGB(16, 18, 26)
local ACCENT = Color3.fromRGB(222, 192, 138)

local function new(class: string, props: {[string]: any}, parent: Instance?): any
	local o: any = Instance.new(class)
	for k, v in props do o[k] = v end
	o.Parent = parent
	return o
end

local function tween(o: Instance, props: {[string]: any}, t: number?)
	Tween:Create(o, TweenInfo.new(t or 0.25, Enum.EasingStyle.Quint), props):Play()
end

local function bounce(o: Instance, props: {[string]: any})
	Tween:Create(o, TweenInfo.new(0.4, Enum.EasingStyle.Back), props):Play()
end

local function glass(o: GuiObject, radius: number, alpha: number)
	o.BackgroundColor3 = WHITE
	o.BackgroundTransparency = alpha
	o.BorderSizePixel = 0
	new("UICorner", {CornerRadius = UDim.new(0, radius)}, o)
	local stroke = new("UIStroke", {Color = WHITE, Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border}, o)
	new("UIGradient", {Rotation = 55, Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0.15),
		NumberSequenceKeypoint.new(0.5, 0.9),
		NumberSequenceKeypoint.new(1, 0.45),
	})}, stroke)
end

local function label(parent: Instance, text: string, size: number?): TextLabel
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

-- nút phóng nhẹ khi rê vào, lún xuống khi bấm
local function springy(button: GuiButton, grow: number)
	local s = new("UIScale", {}, button)
	button.MouseEnter:Connect(function() tween(s, {Scale = grow}) end)
	button.MouseLeave:Connect(function() tween(s, {Scale = 1}) end)
	button.InputBegan:Connect(function(i)
		if isPress(i) then tween(s, {Scale = 0.88}, 0.1) end
	end)
	button.InputEnded:Connect(function(i)
		if isPress(i) then bounce(s, {Scale = 1}) end
	end)
end

-- các mục bung ra lần lượt
local function cascade(container: Instance, startDelay: number)
	local order = 0
	for _, child in container:GetChildren() do
		if child:IsA("GuiButton") and child.Visible then
			local s = child:FindFirstChildOfClass("UIScale") or new("UIScale", {}, child)
			s.Scale = 0.6
			task.delay(startDelay + order * 0.06, function() bounce(s, {Scale = 1}) end)
			order += 1
		end
	end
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

-- chữ thường, tính cả chữ hoa tiếng Việt
local function fold(text: string): string
	return (string.gsub(string.lower(text), utf8.charpattern, lowerMap))
end

local KEYS = string.split("Tìm kiếm|Ẩn menu|Hiện menu|Chính|Cài đặt|Chào|Chạy nhanh|Góc nhìn|Giờ|Sáng|Tối|Đóng menu|Chào anh|Lời nhắn|Gõ rồi Enter", "|")
local LANGUAGES = [[
vi|Tiếng Việt|Tìm kiếm|Ẩn menu|Hiện menu|Chính|Cài đặt|Chào|Chạy nhanh|Góc nhìn|Giờ|Sáng|Tối|Đóng menu|Chào anh|Lời nhắn|Gõ rồi Enter
en|English|Search|Hide menu|Show menu|Main|Settings|Greet|Run fast|Field of view|Time|Day|Night|Close menu|Hello|Message|Type, then Enter
zh|中文|搜索|隐藏菜单|显示菜单|主页|设置|打招呼|快速奔跑|视野|时间|白天|夜晚|关闭菜单|你好|消息|输入后按回车
ja|日本語|検索|メニューを隠す|メニュー表示|メイン|設定|あいさつ|高速移動|視野角|時間|昼|夜|メニューを閉じる|こんにちは|メッセージ|入力してEnter
ko|한국어|검색|메뉴 숨기기|메뉴 보기|메인|설정|인사|빠르게 달리기|시야각|시간|낮|밤|메뉴 닫기|안녕하세요|메시지|입력 후 Enter
th|ไทย|ค้นหา|ซ่อนเมนู|แสดงเมนู|หลัก|ตั้งค่า|ทักทาย|วิ่งเร็ว|มุมมอง|เวลา|กลางวัน|กลางคืน|ปิดเมนู|สวัสดี|ข้อความ|พิมพ์แล้วกด Enter
id|Indonesia|Cari|Sembunyikan|Tampilkan|Utama|Pengaturan|Sapa|Lari cepat|Sudut pandang|Waktu|Siang|Malam|Tutup menu|Halo|Pesan|Ketik lalu Enter
es|Español|Buscar|Ocultar menú|Ver menú|Principal|Ajustes|Saludar|Correr rápido|Campo de visión|Hora|Día|Noche|Cerrar menú|Hola|Mensaje|Escribe y Enter
fr|Français|Rechercher|Masquer|Afficher|Accueil|Réglages|Saluer|Course rapide|Champ de vision|Heure|Jour|Nuit|Fermer le menu|Bonjour|Message|Tapez puis Entrée
de|Deutsch|Suchen|Menü aus|Menü an|Start|Einstellungen|Grüßen|Schnell laufen|Sichtfeld|Zeit|Tag|Nacht|Menü schließen|Hallo|Nachricht|Tippen, dann Enter
pt|Português|Pesquisar|Ocultar menu|Mostrar menu|Principal|Ajustes|Saudar|Correr rápido|Campo de visão|Hora|Dia|Noite|Fechar menu|Olá|Mensagem|Digite e Enter
ru|Русский|Поиск|Скрыть меню|Показать меню|Главная|Настройки|Привет|Быстрый бег|Угол обзора|Время|День|Ночь|Закрыть меню|Здравствуйте|Сообщение|Введите и Enter
ar|العربية|بحث|إخفاء القائمة|إظهار القائمة|الرئيسية|الإعدادات|تحية|جري سريع|مجال الرؤية|الوقت|نهار|ليل|إغلاق القائمة|مرحبا|رسالة|اكتب ثم Enter
hi|हिन्दी|खोजें|मेनू छिपाएँ|मेनू दिखाएँ|मुख्य|सेटिंग्स|अभिवादन|तेज़ दौड़|दृश्य क्षेत्र|समय|दिन|रात|मेनू बंद करें|नमस्ते|संदेश|लिखें, फिर Enter
it|Italiano|Cerca|Nascondi menu|Mostra menu|Principale|Impostazioni|Saluta|Corsa veloce|Campo visivo|Ora|Giorno|Notte|Chiudi menu|Ciao|Messaggio|Scrivi e Invio
tr|Türkçe|Ara|Menüyü gizle|Menüyü göster|Ana|Ayarlar|Selamla|Hızlı koş|Görüş açısı|Saat|Gündüz|Gece|Menüyü kapat|Merhaba|Mesaj|Yazıp Enter]]

function Library.new(title: string, toggleKey: Enum.KeyCode?, loadSeconds: number?)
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
		words[parts[1]] = {}
		table.insert(names, {parts[1], parts[2]})
		for index, key in KEYS do
			words[parts[1]][key] = parts[index + 2]
		end
	end
	local function T(key: string): string
		return words[language][key] or key
	end
	local bound: {() -> ()} = {}
	local function bind(update: () -> ())
		table.insert(bound, update)
		update()
	end
	local gui = new("ScreenGui", {Name = "LiquidGlass", ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling},
		player:WaitForChild("PlayerGui"))
	local blur = new("BlurEffect", {Name = "LiquidGlassBlur", Size = 10}, Lighting)

	local main = new("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(500, 330), ClipsDescendants = true}, gui)
	glass(main, 22, 0.08)
	new("UIGradient", {Rotation = 60, Color = ColorSequence.new(Color3.fromRGB(34, 36, 52), Color3.fromRGB(12, 13, 19))}, main)
	local camera = workspace.CurrentCamera
	local function fitScale(): number
		return math.min(1, camera.ViewportSize.X / 540, camera.ViewportSize.Y / 390)
	end
	local fit = fitScale()
	local scale = new("UIScale", {Scale = fit * 0.8}, main)
	local shown = true

	-- viền màu chủ đề, ánh sáng xoay liên tục
	local outer = main:FindFirstChildOfClass("UIStroke") :: UIStroke
	outer.Color, outer.Thickness = ACCENT, 1.6
	local rim = outer:FindFirstChildOfClass("UIGradient") :: UIGradient
	Tween:Create(rim, TweenInfo.new(6, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1), {Rotation = 415}):Play()

	-- đường sáng trên đỉnh co giãn nhẹ
	local topLine = new("Frame", {AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 1),
		Size = UDim2.new(0.35, 0, 0, 2), BackgroundColor3 = ACCENT, BorderSizePixel = 0}, main)
	new("UIGradient", {Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.5, 0),
		NumberSequenceKeypoint.new(1, 1),
	})}, topLine)
	Tween:Create(topLine, TweenInfo.new(2.2, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true),
		{Size = UDim2.new(0.8, 0, 0, 2)}):Play()

	-- vệt sáng lướt qua mỗi lần mở menu
	local sweep = new("Frame", {BackgroundColor3 = WHITE, BorderSizePixel = 0, Size = UDim2.fromScale(0.3, 1),
		ZIndex = 10, Visible = false}, main)
	new("UIGradient", {Rotation = 15, Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.5, 0.9),
		NumberSequenceKeypoint.new(1, 1),
	})}, sweep)

	local bar = new("Frame", {BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 46), Active = true}, main)
	local heading = label(bar, title, 17)
	heading.Size = UDim2.new(1, -326, 0, 46)
	heading.TextTruncate = Enum.TextTruncate.AtEnd

	-- chữ tiêu đề ánh kim
	local headingShine = new("UIGradient", {Color = ColorSequence.new(WHITE, ACCENT)}, heading)

	local search = new("TextBox", {Text = "", PlaceholderText = "Tìm kiếm", PlaceholderColor3 = Color3.fromRGB(220, 225, 235),
		TextColor3 = WHITE, Font = Enum.Font.Gotham, TextSize = 13, ClearTextOnFocus = false, ClipsDescendants = true,
		AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -162, 0, 9), Size = UDim2.fromOffset(0, 28), Visible = false}, bar)
	glass(search, 14, 0.88)

	bind(function() search.PlaceholderText = T("Tìm kiếm") end)

	-- icon kính lúp vẽ bằng khung, không cần asset
	local find = new("TextButton", {Text = "", AutoButtonColor = false, Position = UDim2.new(1, -118, 0, 8),
		Size = UDim2.fromOffset(30, 30)}, bar)
	glass(find, 15, 0.82)
	local lens = new("Frame", {BackgroundTransparency = 1, Position = UDim2.fromOffset(9, 8), Size = UDim2.fromOffset(9, 9)}, find)
	new("UICorner", {CornerRadius = UDim.new(1, 0)}, lens)
	new("UIStroke", {Color = WHITE, Thickness = 1.6}, lens)
	new("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(19, 19), Size = UDim2.fromOffset(7, 2),
		Rotation = 45, BackgroundColor3 = WHITE, BorderSizePixel = 0}, find)

	local searching = false
	find.Activated:Connect(function()
		searching = not searching
		if searching then
			search.Visible = true
			tween(search, {Size = UDim2.fromOffset(150, 28)}, 0.3)
			search:CaptureFocus()
		else
			search:ReleaseFocus()
			search.Text = ""
			tween(search, {Size = UDim2.fromOffset(0, 28)}, 0.2)
			task.delay(0.2, function()
				if not searching then search.Visible = false end
			end)
		end
	end)

	local close = new("TextButton", {Text = "",
		AutoButtonColor = false, Position = UDim2.new(1, -42, 0, 8), Size = UDim2.fromOffset(30, 30)}, bar)
	glass(close, 15, 0.82)
	for _, angle in {45, -45} do
		local line = new("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(13, 2), Rotation = angle, BackgroundColor3 = WHITE, BorderSizePixel = 0}, close)
		new("UICorner", {CornerRadius = UDim.new(1, 0)}, line)
	end

	local function hover(button: TextButton, color: Color3)
		-- nút tiêu đề phẳng, chỉ hiện nền khi rê vào
		button.BackgroundTransparency = 1
		local ring = button:FindFirstChildOfClass("UIStroke") :: UIStroke
		ring.Enabled = false
		local themed = color == ACCENT
		button.MouseEnter:Connect(function() tween(button, {BackgroundColor3 = if themed then ACCENT else color, BackgroundTransparency = 0.35}, 0.2) end)
		button.MouseLeave:Connect(function() tween(button, {BackgroundColor3 = WHITE, BackgroundTransparency = 1}, 0.2) end)
		springy(button, 1.14)
	end
	hover(close, Color3.fromRGB(255, 90, 110))
	hover(find, ACCENT)

	local float = new("TextButton", {Text = "", TextColor3 = WHITE, Font = Enum.Font.GothamMedium, TextSize = 13,
		AutoButtonColor = false, Position = UDim2.fromOffset(16, 80), Size = UDim2.fromOffset(46, 46)}, gui)
	glass(float, 14, 0.25)
	float.BackgroundColor3 = SMOKE
	local halo = float:FindFirstChildOfClass("UIStroke") :: UIStroke
	halo.Color = ACCENT
	Tween:Create(halo, TweenInfo.new(1.4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), {Thickness = 2.5}):Play()
	springy(float, 1.1)

	-- kéo nút con mắt, luôn nằm trọn trong màn hình
	local floatStart: Vector3? = nil
	local floatOrigin = float.Position
	local floatMoved = false
	local function placeFloat(x: number, y: number)
		float.Position = UDim2.fromOffset(
			math.clamp(x, 0, math.max(0, gui.AbsoluteSize.X - float.Size.X.Offset)),
			math.clamp(y, 0, math.max(0, gui.AbsoluteSize.Y - float.Size.Y.Offset)))
	end
	table.insert(connections, float.InputBegan:Connect(function(i)
		if isPress(i) then floatStart, floatOrigin, floatMoved = i.Position, float.Position, false end
	end))
	table.insert(connections, UIS.InputChanged:Connect(function(i)
		if not floatStart or not isMove(i) then return end
		local d = i.Position - floatStart
		if floatMoved or math.abs(d.X) > 4 or math.abs(d.Y) > 4 then
			floatMoved = true
			placeFloat(floatOrigin.X.Offset + d.X, floatOrigin.Y.Offset + d.Y)
		end
	end))
	table.insert(connections, UIS.InputEnded:Connect(function(i)
		if isPress(i) then floatStart = nil end
	end))
	table.insert(connections, gui:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
		placeFloat(float.Position.X.Offset, float.Position.Y.Offset)
	end))

	local eye = new("Frame", {BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(22, 13)}, float)
	new("UICorner", {CornerRadius = UDim.new(1, 0)}, eye)
	new("UIStroke", {Color = WHITE, Thickness = 1.8}, eye)
	local pupil = new("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(6, 6), BackgroundColor3 = WHITE, BorderSizePixel = 0}, float)
	new("UICorner", {CornerRadius = UDim.new(1, 0)}, pupil)
	local slash = new("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(26, 2), Rotation = -45, BackgroundColor3 = WHITE, BorderSizePixel = 0, Visible = false}, float)

	-- xoay điện thoại hoặc đổi cỡ cửa sổ thì menu co lại cho vừa
	table.insert(connections, camera:GetPropertyChangedSignal("ViewportSize"):Connect(function()
		fit = fitScale()
		if shown then scale.Scale = fit end
	end))

	local function setVisible(visible: boolean)
		shown = visible
		if visible then
			main.Visible = true
			blur.Enabled = true
			Tween:Create(scale, TweenInfo.new(0.35, Enum.EasingStyle.Back), {Scale = fit}):Play()
			tween(blur, {Size = 10}, 0.35)
		else
			tween(scale, {Scale = 0}, 0.2)
			tween(blur, {Size = 0}, 0.2)
			task.delay(0.2, function()
				if not shown then
					main.Visible = false
					blur.Enabled = false
				end
			end)
		end
		slash.Visible = not visible
	end
	float.Activated:Connect(function()
		if floatMoved then
			floatMoved = false
			return
		end
		setVisible(not shown)
	end)
	-- màn loading (chạy theo thời gian)
	main.Visible = false
	float.Visible = false
	task.spawn(function()
		local duration = loadSeconds or 2
		local card = new("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(300, 196)}, gui)
		glass(card, 24, 0)
		new("UIGradient", {Rotation = 60, Color = ColorSequence.new(Color3.fromRGB(34, 36, 52), Color3.fromRGB(10, 11, 16))}, card)
		local intro = new("UIScale", {Scale = 0.8}, card)
		bounce(intro, {Scale = 1})

		-- vòng sáng xoay quanh avatar
		local ring = new("Frame", {BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.new(0.5, 0, 0, 22), Size = UDim2.fromOffset(62, 62)}, card)
		new("UICorner", {CornerRadius = UDim.new(1, 0)}, ring)
		local edge = new("UIStroke", {Color = ACCENT, Thickness = 2.5}, ring)
		local spin = new("UIGradient", {Transparency = NumberSequence.new(0, 1)}, edge)
		Tween:Create(spin, TweenInfo.new(1.1, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1), {Rotation = 360}):Play()
		local face = new("ImageLabel", {BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(50, 50),
			Image = `rbxthumb://type=AvatarHeadShot&id={player.UserId}&w=150&h=150`}, ring)
		new("UICorner", {CornerRadius = UDim.new(1, 0)}, face)

		local function centered(text: string, y: number, size: number): TextLabel
			local l = label(card, text, size)
			l.Position, l.Size = UDim2.fromOffset(16, y), UDim2.new(1, -32, 0, 20)
			l.TextXAlignment = Enum.TextXAlignment.Center
			return l
		end
		new("UIGradient", {Color = ColorSequence.new(WHITE, ACCENT)}, centered(title, 94, 17))
		local status = centered("", 118, 12)
		status.TextTransparency = 0.35
		local track = new("Frame", {Position = UDim2.fromOffset(28, 150), Size = UDim2.new(1, -56, 0, 6),
			BackgroundColor3 = WHITE, BackgroundTransparency = 0.88, BorderSizePixel = 0}, card)
		new("UICorner", {CornerRadius = UDim.new(1, 0)}, track)
		local fill = new("Frame", {Size = UDim2.fromScale(0, 1), BackgroundColor3 = WHITE, BorderSizePixel = 0}, track)
		new("UICorner", {CornerRadius = UDim.new(1, 0)}, fill)
		local shine = new("UIGradient", {Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, ACCENT), ColorSequenceKeypoint.new(0.5, WHITE), ColorSequenceKeypoint.new(1, ACCENT),
		}), Offset = Vector2.new(-1, 0)}, fill)
		Tween:Create(shine, TweenInfo.new(1, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1), {Offset = Vector2.new(1, 0)}):Play()
		local percent = centered("0%", 164, 12)
		local steps = {"Đang khởi tạo", "Đang dựng giao diện", "Sắp xong rồi"}
		local started = os.clock()
		local progress = 0
		while progress < 1 and gui.Parent do
			task.wait()
			progress = math.min((os.clock() - started) / math.max(duration, 0.1), 1)
			fill.Size = UDim2.fromScale(progress, 1)
			percent.Text = `{math.floor(progress * 100)}%`
			status.Text = steps[math.clamp(math.floor(progress * #steps) + 1, 1, #steps)]
		end
		if not gui.Parent then return end
		local out = new("UIScale", {}, card)
		tween(out, {Scale = 0}, 0.3)
		task.wait(0.3)
		if not gui.Parent then return end
		card:Destroy()
		ready = true
		float.Visible = true
		setVisible(true)
	end)

	new("Frame", {Position = UDim2.fromOffset(12, 46), Size = UDim2.new(1, -24, 0, 1), BackgroundColor3 = WHITE,
		BackgroundTransparency = 0.88, BorderSizePixel = 0}, main)
	local rail = new("Frame", {Position = UDim2.fromOffset(8, 54), Size = UDim2.new(0, 126, 1, -62),
		BackgroundColor3 = WHITE, BackgroundTransparency = 0.95, BorderSizePixel = 0}, main)
	new("UICorner", {CornerRadius = UDim.new(0, 14)}, rail)

	local side = new("Frame", {BackgroundTransparency = 1, Position = UDim2.fromOffset(14, 60), Size = UDim2.new(0, 114, 1, -128)}, main)

	-- thẻ người chơi
	local avatar = new("ImageLabel", {BackgroundColor3 = WHITE, BackgroundTransparency = 0.85, BorderSizePixel = 0,
		Image = `rbxthumb://type=AvatarHeadShot&id={player.UserId}&w=48&h=48`,
		Position = UDim2.new(0, 16, 1, -50), Size = UDim2.fromOffset(34, 34)}, main)
	new("UICorner", {CornerRadius = UDim.new(1, 0)}, avatar)
	new("UIStroke", {Color = ACCENT, Thickness = 1.5}, avatar)
	new("TextLabel", {BackgroundTransparency = 1, Text = player.DisplayName, TextColor3 = WHITE, Font = Enum.Font.GothamMedium,
		TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
		Position = UDim2.new(0, 56, 1, -50), Size = UDim2.fromOffset(74, 34)}, main)
	new("UIListLayout", {Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder}, side)
	local body = new("Frame", {BackgroundTransparency = 1, Position = UDim2.fromOffset(142, 54), Size = UDim2.new(1, -150, 1, -62)}, main)

	-- hiệu ứng mỗi lần menu hiện ra
	table.insert(connections, main:GetPropertyChangedSignal("Visible"):Connect(function()
		if not main.Visible then return end
		side.Position = UDim2.fromOffset(-20, 60)
		body.Position = UDim2.fromOffset(142, 84)
		tween(side, {Position = UDim2.fromOffset(14, 60)}, 0.5)
		tween(body, {Position = UDim2.fromOffset(142, 54)}, 0.55)
		cascade(side, 0.08)
		for _, page in body:GetChildren() do
			if page:IsA("ScrollingFrame") and page.Visible then cascade(page, 0.12) end
		end
		sweep.Position = UDim2.fromScale(-0.3, 0)
		sweep.Visible = true
		tween(sweep, {Position = UDim2.fromScale(1.05, 0)}, 0.9)
		task.delay(0.9, function() sweep.Visible = false end)
	end))

	local dragStart: Vector3? = nil
	local origin = main.Position
	table.insert(connections, bar.InputBegan:Connect(function(i)
		if isPress(i) then dragStart, origin = i.Position, main.Position end
	end))
	table.insert(connections, UIS.InputChanged:Connect(function(i)
		if not isMove(i) then return end
		if dragStart then
			local d = i.Position - dragStart
			-- giữ tâm menu trong màn hình để không kéo mất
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

	gui.Destroying:Connect(function()
		for _, c in connections do c:Disconnect() end
		blur:Destroy()
	end)

	local window = {}
	local pages: {[ScrollingFrame]: TextButton} = {}

	function window:Destroy()
		for _, c in connections do c:Disconnect() end
		blur:Destroy()
		gui:Destroy()
	end

	local closing = false
	close.Activated:Connect(function()
		if closing then return end
		closing = true
		ready = false
		float.Visible = false
		setVisible(false)
		task.delay(0.22, function() window:Destroy() end)
	end)

	local function filter()
		local query = fold(search.Text)
		for page in pages do
			for _, child in page:GetChildren() do
				if child:IsA("GuiButton") then
					child.Visible = string.find(child:GetAttribute("Key"), query, 1, true) ~= nil
				end
			end
		end
	end
	search:GetPropertyChangedSignal("Text"):Connect(filter)

	-- nút quả địa cầu và danh sách ngôn ngữ
	local globe = new("TextButton", {Text = "", AutoButtonColor = false, Position = UDim2.new(1, -156, 0, 8),
		Size = UDim2.fromOffset(30, 30)}, bar)
	glass(globe, 15, 0.82)
	hover(globe, ACCENT)
	for _, width in {14, 6} do
		local ring = new("Frame", {BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(width, 14)}, globe)
		new("UICorner", {CornerRadius = UDim.new(1, 0)}, ring)
		new("UIStroke", {Color = WHITE, Thickness = 1.2}, ring)
	end
	new("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(14, 1), BackgroundColor3 = WHITE, BorderSizePixel = 0}, globe)

	local menu = new("ScrollingFrame", {AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 46),
		Size = UDim2.fromOffset(150, 0), CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollBarThickness = 2, Visible = false, ZIndex = 5}, main)
	glass(menu, 12, 0.05)
	menu.BackgroundColor3 = SMOKE
	new("UIListLayout", {SortOrder = Enum.SortOrder.LayoutOrder}, menu)
	local choosing = false
	local function openMenu(open: boolean)
		choosing = open
		if open then menu.Visible = true end
		tween(menu, {Size = UDim2.fromOffset(150, if open then 240 else 0)}, 0.25)
		if not open then
			task.delay(0.25, function()
				if not choosing then menu.Visible = false end
			end)
		end
	end
	globe.Activated:Connect(function() openMenu(not choosing) end)

	local minimize = new("TextButton", {Text = "", AutoButtonColor = false, Position = UDim2.new(1, -80, 0, 8),
		Size = UDim2.fromOffset(30, 30)}, bar)
	glass(minimize, 15, 0.82)
	hover(minimize, ACCENT)
	new("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromOffset(13, 2), BackgroundColor3 = WHITE, BorderSizePixel = 0}, minimize)
	minimize.Activated:Connect(function()
		openMenu(false)
		setVisible(false)
	end)

	-- giữ lại hàm này để script cũ gọi SetBackground không bị lỗi
	function window:SetBackground(_image: any, _fade: number?) end

	-- đổi màu chủ đề cho toàn bộ menu đang mở
	function window:SetAccent(color: Color3)
		local old = ACCENT
		ACCENT = color
		for _, o in gui:GetDescendants() do
			if o:IsA("UIStroke") then
				if o.Color == old then o.Color = color end
			elseif o:IsA("GuiObject") then
				if o.BackgroundColor3 == old then o.BackgroundColor3 = color end
				if (o:IsA("TextLabel") or o:IsA("TextButton")) and o.TextColor3 == old then o.TextColor3 = color end
			end
		end
		headingShine.Color = ColorSequence.new(WHITE, color)
	end

	function window:SetLanguage(code: string)
		if not words[code] then return end
		language = code
		for _, update in bound do update() end
		filter()
	end

	-- thêm bản dịch cho chữ của riêng bạn, khóa là chữ tiếng Việt
	function window:AddTranslations(code: string, entries: {[string]: string})
		if not words[code] then return end
		for key, value in entries do words[code][key] = value end
		window:SetLanguage(language)
	end

	for _, entry in names do
		local item = new("TextButton", {Text = entry[2], TextColor3 = WHITE, Font = Enum.Font.Gotham, TextSize = 13,
			BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 30)}, menu)
		item.Activated:Connect(function()
			window:SetLanguage(entry[1])
			openMenu(false)
		end)
	end

	local toasts = new("Frame", {BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -20, 1, -20), Size = UDim2.new(0, 260, 1, -40)}, gui)
	new("UIListLayout", {Padding = UDim.new(0, 8), VerticalAlignment = Enum.VerticalAlignment.Bottom}, toasts)

	function window:Notify(text: string, seconds: number?)
		local slot = new("Frame", {BackgroundTransparency = 1, Size = UDim2.fromOffset(260, 42)}, toasts)
		local toast = new("Frame", {Position = UDim2.fromOffset(300, 0), Size = UDim2.fromScale(1, 1)}, slot)
		glass(toast, 14, 0.2)
		toast.BackgroundColor3 = SMOKE
		label(toast, T(text))
		local timer = new("Frame", {Position = UDim2.new(0, 14, 1, -5), Size = UDim2.new(1, -28, 0, 2),
			BackgroundColor3 = ACCENT, BorderSizePixel = 0}, toast)
		Tween:Create(timer, TweenInfo.new(seconds or 3, Enum.EasingStyle.Linear), {Size = UDim2.fromOffset(0, 2)}):Play()
		bounce(toast, {Position = UDim2.new()})
		task.delay(seconds or 3, function()
			tween(toast, {Position = UDim2.fromOffset(300, 0)}, 0.4)
			task.wait(0.4)
			slot:Destroy()
		end)
	end

	function window:Confirm(title_: string, message: string, onYes: () -> (), onNo: (() -> ())?)
		local overlay = new("TextButton", {Text = "", AutoButtonColor = false, Size = UDim2.fromScale(1, 1),
			BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 1, BorderSizePixel = 0, ZIndex = 20}, gui)
		tween(overlay, {BackgroundTransparency = 0.5})
		local box = new("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(300, 160)}, overlay)
		glass(box, 18, 0.1)
		box.BackgroundColor3 = SMOKE
		local pop = new("UIScale", {Scale = 0.85}, box)
		bounce(pop, {Scale = 1})
		local head = label(box, T(title_), 16)
		head.Position, head.Size = UDim2.fromOffset(16, 12), UDim2.new(1, -32, 0, 28)
		local text = label(box, T(message), 13)
		text.Position, text.Size = UDim2.fromOffset(16, 46), UDim2.new(1, -32, 0, 50)
		text.TextWrapped = true
		local function answer(symbol: string, offset: number, callback: (() -> ())?)
			local b = new("TextButton", {Text = symbol, TextColor3 = WHITE, Font = Enum.Font.GothamBold, TextSize = 18,
				AutoButtonColor = false, AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, offset, 1, -14),
				Size = UDim2.fromOffset(80, 34)}, box)
			glass(b, 12, 0.8)
			springy(b, 1.08)
			b.Activated:Connect(function()
				overlay:Destroy()
				if callback then task.spawn(callback) end
			end)
		end
		answer("✓", -14, onYes)
		answer("✕", -102, onNo)
	end

	function window:Tab(name: string)
		local page = new("ScrollingFrame", {BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1),
			CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ScrollBarThickness = 2, Visible = false}, body)
		new("UIListLayout", {Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder}, page)
		new("UIPadding", {PaddingTop = UDim.new(0, 2), PaddingLeft = UDim.new(0, 2), PaddingRight = UDim.new(0, 6)}, page)
		local button = new("TextButton", {Text = name, TextTruncate = Enum.TextTruncate.AtEnd, TextColor3 = WHITE, Font = Enum.Font.GothamMedium,
			TextSize = 14, AutoButtonColor = false, Size = UDim2.new(1, 0, 0, 34)}, side)
		glass(button, 10, 1)
		local outline = button:FindFirstChildOfClass("UIStroke") :: UIStroke
		outline.Enabled = false
		local mark = new("Frame", {Name = "Mark", AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 3, 0.5, 0),
			Size = UDim2.fromOffset(3, 0), BackgroundColor3 = ACCENT, BorderSizePixel = 0}, button)
		new("UICorner", {CornerRadius = UDim.new(1, 0)}, mark)
		bind(function() button.Text = T(name) end)

		local function select()
			for p, b in pages do
				if p == page and not p.Visible then
					p.Position = UDim2.fromOffset(24, 0)
					tween(p, {Position = UDim2.new()}, 0.35)
					cascade(p, 0)
				end
				p.Visible = p == page
				local active = p == page
				tween(b, {BackgroundTransparency = if active then 0.9 else 1, TextColor3 = if active then ACCENT else WHITE})
				tween(b:FindFirstChild("Mark") :: Frame, {Size = UDim2.fromOffset(3, if active then 18 else 0)}, 0.3)
			end
		end
		pages[page] = button
		button.Activated:Connect(select)
		if not body:GetAttribute("Selected") then
			body:SetAttribute("Selected", true)
			select()
		end

		local tab = {}
		local function row(text: string, height: number?): TextButton
			local r = new("TextButton", {Text = "", AutoButtonColor = false, ClipsDescendants = true,
				Size = UDim2.new(1, 0, 0, height or 42)}, page)
			glass(r, 12, 0.94)
			local pop = new("UIScale", {}, r)
			local caption = label(r, text)
			local border = r:FindFirstChildOfClass("UIStroke") :: UIStroke
			r.MouseEnter:Connect(function()
				tween(r, {BackgroundTransparency = 0.87}, 0.2)
				tween(border, {Color = ACCENT, Thickness = 1.6}, 0.25)
				tween(caption, {Position = UDim2.fromOffset(19, 0)}, 0.25)
			end)
			r.MouseLeave:Connect(function()
				tween(r, {BackgroundTransparency = 0.94}, 0.2)
				tween(pop, {Scale = 1}, 0.2)
				tween(border, {Color = WHITE, Thickness = 1}, 0.25)
				tween(caption, {Position = UDim2.fromOffset(14, 0)}, 0.25)
			end)
			r.InputEnded:Connect(function(i)
				if isPress(i) then bounce(pop, {Scale = 1}) end
			end)
			r.InputBegan:Connect(function(i)
				if not isPress(i) then return end
				tween(pop, {Scale = 0.97}, 0.1)
				-- gợn sóng tại chỗ bấm
				local ripple = new("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = WHITE,
					BackgroundTransparency = 0.7, BorderSizePixel = 0, Size = UDim2.new(),
					Position = UDim2.fromOffset((i.Position.X - r.AbsolutePosition.X) / scale.Scale,
						(i.Position.Y - r.AbsolutePosition.Y) / scale.Scale)}, r)
				new("UICorner", {CornerRadius = UDim.new(1, 0)}, ripple)
				tween(ripple, {Size = UDim2.fromOffset(500, 500), BackgroundTransparency = 1}, 0.6)
				task.delay(0.6, function() ripple:Destroy() end)
			end)
			bind(function()
				caption.Text = T(text)
				r:SetAttribute("Key", fold(T(text) .. " " .. text))
			end)
			r.Visible = string.find(r:GetAttribute("Key"), fold(search.Text), 1, true) ~= nil
			return r
		end

		local function note(text: string, size: number, color: Color3): TextLabel
			local l = label(page, text, size)
			l.Size, l.AutomaticSize, l.TextWrapped = UDim2.new(1, -20, 0, 24), Enum.AutomaticSize.Y, true
			l.TextColor3 = color
			bind(function() l.Text = T(text) end)
			return l
		end

		function tab:Section(text: string)
			note(text, 13, ACCENT).Font = Enum.Font.GothamBold
		end

		function tab:Paragraph(text: string)
			note(text, 12, Color3.fromRGB(190, 195, 205))
		end

		function tab:Divider()
			new("Frame", {Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = WHITE, BackgroundTransparency = 0.85,
				BorderSizePixel = 0}, page)
		end

		-- hàng chọn màu chủ đề
		function tab:Theme()
			local holder = new("Frame", {BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 36)}, page)
			new("UIListLayout", {FillDirection = Enum.FillDirection.Horizontal, Padding = UDim.new(0, 10),
				HorizontalAlignment = Enum.HorizontalAlignment.Center, VerticalAlignment = Enum.VerticalAlignment.Center}, holder)
			local colors = {Color3.fromRGB(222, 192, 138), Color3.fromRGB(255, 130, 180), Color3.fromRGB(110, 200, 255),
				Color3.fromRGB(150, 230, 170), Color3.fromRGB(180, 150, 255)}
			local dots: {TextButton} = {}
			for index, color in colors do
				local dot = new("TextButton", {Text = "", AutoButtonColor = false, BackgroundColor3 = color,
					BorderSizePixel = 0, Size = UDim2.fromOffset(26, 26)}, holder)
				new("UICorner", {CornerRadius = UDim.new(1, 0)}, dot)
				dots[index] = dot
				springy(dot, 1.2)
				dot.Activated:Connect(function()
					window:SetAccent(color)
					-- chấm màu giữ nguyên màu riêng của nó
					for i, other in dots do other.BackgroundColor3 = colors[i] end
				end)
			end
		end

		function tab:Button(text: string, callback: () -> ())
			local r = row(text)
			r.Activated:Connect(function()
				r.BackgroundTransparency = 0.6
				tween(r, {BackgroundTransparency = 0.94}, 0.4)
				task.spawn(callback)
			end)
		end

		function tab:Toggle(text: string, default: boolean, callback: (boolean) -> ())
			local state = default
			local r = row(text)
			local track = new("Frame", {AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0), Size = UDim2.fromOffset(42, 24)}, r)
			glass(track, 12, 0.8)
			local knob = new("Frame", {Size = UDim2.fromOffset(18, 18), BackgroundColor3 = WHITE}, track)
			new("UICorner", {CornerRadius = UDim.new(1, 0)}, knob)
			local function render()
				bounce(knob, {Position = UDim2.fromOffset(if state then 21 else 3, 3)})
				tween(track, {BackgroundColor3 = if state then ACCENT else WHITE, BackgroundTransparency = if state then 0.2 else 0.8})
			end
			render()
			r.Activated:Connect(function()
				state = not state
				knob.Size = UDim2.fromOffset(24, 18)
				tween(knob, {Size = UDim2.fromOffset(18, 18)}, 0.35)
				render()
				task.spawn(callback, state)
			end)
		end

		function tab:Slider(text: string, min: number, max: number, default: number, callback: (number) -> ())
			assert(max > min, "max phải lớn hơn min")
			local r = row(text, 56)
			local title_ = r:FindFirstChildOfClass("TextLabel") :: TextLabel
			title_.Size = UDim2.new(1, -28, 0, 34)
			local track = new("Frame", {Position = UDim2.new(0, 14, 1, -18), Size = UDim2.new(1, -28, 0, 6),
				BackgroundTransparency = 0.75, BorderSizePixel = 0, Active = true}, r)
			local fill = new("Frame", {BackgroundColor3 = ACCENT, BorderSizePixel = 0}, track)
			local thumb = new("Frame", {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(1, 0.5),
				Size = UDim2.fromOffset(14, 14), BackgroundColor3 = WHITE, BorderSizePixel = 0}, fill)
			new("UICorner", {CornerRadius = UDim.new(1, 0)}, thumb)
			new("UIStroke", {Color = ACCENT, Thickness = 2}, thumb)
			new("UICorner", {CornerRadius = UDim.new(1, 0)}, track)
			new("UICorner", {CornerRadius = UDim.new(1, 0)}, fill)
			local sliding = false
			local current = default
			local function set(value: number, fire: boolean)
				value = math.clamp(math.round(value), min, max)
				tween(fill, {Size = UDim2.fromScale((value - min) / (max - min), 1)}, 0.15)
				current = value
				title_.Text = `{T(text)}: {value}`
				if fire then task.spawn(callback, value) end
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
					bounce(thumb, {Size = UDim2.fromOffset(19, 19)})
					fromX(i.Position.X)
				end
			end)
			table.insert(connections, UIS.InputChanged:Connect(function(i)
				if sliding and isMove(i) then fromX(i.Position.X) end
			end))
			table.insert(connections, UIS.InputEnded:Connect(function(i)
				if sliding and isPress(i) then
					sliding = false
					page.ScrollingEnabled = true
					tween(thumb, {Size = UDim2.fromOffset(14, 14)})
				end
			end))
		end

		function tab:Input(text: string, placeholder: string, callback: (string) -> ())
			local r = row(text)
			local caption = r:FindFirstChildOfClass("TextLabel") :: TextLabel
			caption.Size = UDim2.new(0.5, -14, 0, 42)
			caption.TextTruncate = Enum.TextTruncate.AtEnd
			local box = new("TextBox", {Text = "", PlaceholderText = placeholder, TextColor3 = WHITE, Font = Enum.Font.Gotham,
				TextSize = 13, ClearTextOnFocus = false, ClipsDescendants = true, AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -8, 0.5, 0), Size = UDim2.new(0.5, -8, 0, 28)}, r)
			glass(box, 8, 0.9)
			bind(function() box.PlaceholderText = T(placeholder) end)
			box.FocusLost:Connect(function(enterPressed)
				if enterPressed then task.spawn(callback, box.Text) end
			end)
		end

		function tab:Dropdown(text: string, options: {string}, callback: (string) -> ())
			local r = row(text)
			local title_ = r:FindFirstChildOfClass("TextLabel") :: TextLabel
			title_.Size = UDim2.new(1, -56, 0, 42)
			title_.TextTruncate = Enum.TextTruncate.AtEnd
			local open = false
			local chosen: string? = nil
			local function renderTitle()
				title_.Text = if chosen then `{T(text)}: {T(chosen)}` else T(text)
			end
			bind(renderTitle)
			local arrow = new("TextLabel", {BackgroundTransparency = 1, Text = ">", TextColor3 = ACCENT, Font = Enum.Font.GothamBold,
				TextSize = 14, Position = UDim2.new(1, -34, 0, 11), Size = UDim2.fromOffset(20, 20)}, r)
			local function resize()
				tween(arrow, {Rotation = if open then 90 else 0})
				tween(r, {Size = UDim2.new(1, 0, 0, if open then 42 + #options * 32 else 42)})
			end
			r.Activated:Connect(function()
				open = not open
				resize()
			end)
			for index, option in options do
				local item = new("TextButton", {Text = option, TextColor3 = WHITE, Font = Enum.Font.Gotham, TextSize = 13,
					Position = UDim2.fromOffset(8, 42 + (index - 1) * 32), Size = UDim2.new(1, -16, 0, 28)}, r)
				glass(item, 10, 0.92)
				bind(function() item.Text = T(option) end)
				item.Activated:Connect(function()
					open = false
					resize()
					chosen = option
					renderTitle()
					task.spawn(callback, option)
				end)
			end
		end

		return tab
	end

	return window
end

return Library

--[[ Ví dụ (LocalScript trong StarterPlayerScripts):
local Library = require(game.ReplicatedStorage:WaitForChild("LiquidGlass"))
local window = Library.new("Nyniex Glass")
local main = window:Tab("Chính")
main:Button("Chào", function() window:Notify("Chào anh") end)
main:Toggle("Chạy nhanh", false, function(on)
	local h = game.Players.LocalPlayer.Character and game.Players.LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
	if h then h.WalkSpeed = on and 32 or 16 end
end)
main:Slider("Góc nhìn", 40, 120, 70, function(v) workspace.CurrentCamera.FieldOfView = v end)
main:Dropdown("Giờ", {"Sáng", "Tối"}, function(c) game.Lighting.ClockTime = c == "Sáng" and 9 or 21 end)
main:Input("Lời nhắn", "Gõ rồi Enter", function(text) window:Notify(text) end)
local settings = window:Tab("Cài đặt")
settings:Theme()
settings:Button("Đóng menu", function() window:Destroy() end)
]]
