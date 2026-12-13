-- WELO HUB // SHREK BACKROOMS - TUDO AJUSTADO (RAYFIELD)

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")
local VirtualInputManager = pcall(function() return game:GetService("VirtualInputManager") end) and game:GetService("VirtualInputManager") or nil

local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

local Rayfield = loadstring(game:HttpGet("https://sirius.menu/rayfield"))()

local Window = Rayfield:CreateWindow({
	Name = "Welo Hub | Shrek Backrooms",
	LoadingTitle = "Welo Hub",
	LoadingSubtitle = "ESP + Coins/SearchItems + Ataque",
	ConfigurationSaving = { Enabled = false },
	KeySystem = false
})

local Config = {
	AimbotAtivo = false,
	AutoAtacar = false,
	AutoTpMonstro = false,
	HitboxAtiva = false,
	AutoColetar = false,
	EspAtivo = false,
	DistanciaAimbot = 160,
	SuavidadeMira = 0.3,
	TamanhoHitbox = 22,
	DelayAcao = 0.16,
	DistanciaTp = 4
}

local EspObjetos = {}
local HitboxSalvos = {}

local function getChar()
	return LocalPlayer.Character
end

local function getHrp()
	local char = getChar()
	return char and char:FindFirstChild("HumanoidRootPart")
end

local function getPastaMonstros()
	return Workspace:FindFirstChild("Monsters")
end

local function getPastaSearchItems()
	return Workspace:FindFirstChild("SearchItems")
end

local function pegarParteBase(inst)
	if not inst then return nil end
	if inst:IsA("BasePart") then
		return inst
	elseif inst:IsA("Model") then
		return inst:FindFirstChild("HumanoidRootPart")
			or inst:FindFirstChild("UpperTorso")
			or inst:FindFirstChild("Torso")
			or inst:FindFirstChild("Head")
			or inst.PrimaryPart
			or inst:FindFirstChildWhichIsA("BasePart", true)
	end
	return inst:FindFirstChildWhichIsA("BasePart", true)
end

local function pegarVida(modelo)
	if not modelo then return nil end

	local cfg = modelo:FindFirstChild("Configuration")
	if cfg then
		local healthVal = cfg:FindFirstChild("Health")
		if healthVal and (healthVal:IsA("NumberValue") or healthVal:IsA("IntValue")) then
			return healthVal.Value
		end
	end

	local hum = modelo:FindFirstChildOfClass("Humanoid") or modelo:FindFirstChildWhichIsA("Humanoid", true)
	if hum then
		return hum.Health
	end

	return nil
end

local function limparEsp()
	for alvo, itens in pairs(EspObjetos) do
		for _, obj in ipairs(itens) do
			pcall(function()
				if obj and obj.Parent then
					obj:Destroy()
				end
			end)
		end
		EspObjetos[alvo] = nil
	end
end

local function criarOuAtualizarEsp(modelo)
	if not modelo or not modelo.Parent then return end
	local parte = pegarParteBase(modelo)
	if not parte or not parte:IsA("BasePart") then return end

	local hrp = getHrp()
	local dist = hrp and math.floor((parte.Position - hrp.Position).Magnitude) or 0
	local vida = pegarVida(modelo)
	local textoVida = vida ~= nil and ("HP: " .. tostring(math.floor(vida))) or "HP: ?"

	local entry = EspObjetos[modelo]
	if not entry then
		local criadas = {}

		local hl = Instance.new("Highlight")
		hl.Name = "Welo_HL"
		hl.FillColor = Color3.fromRGB(255, 55, 55)
		hl.OutlineColor = Color3.fromRGB(255, 230, 90)
		hl.FillTransparency = 0.55
		hl.OutlineTransparency = 0
		hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
		hl.Adornee = modelo
		hl.Parent = LocalPlayer:FindFirstChildOfClass("PlayerGui") or Workspace
		table.insert(criadas, hl)

		local bb = Instance.new("BillboardGui")
		bb.Name = "Welo_ESP"
		bb.Adornee = parte
		bb.Size = UDim2.new(0, 190, 0, 44)
		bb.StudsOffset = Vector3.new(0, 3.5, 0)
		bb.AlwaysOnTop = true
		bb.MaxDistance = 1000
		bb.Parent = LocalPlayer:FindFirstChildOfClass("PlayerGui") or Workspace
		table.insert(criadas, bb)

		local frame = Instance.new("Frame")
		frame.Size = UDim2.new(1, 0, 1, 0)
		frame.BackgroundColor3 = Color3.fromRGB(15, 17, 22)
		frame.BackgroundTransparency = 0.25
		frame.BorderSizePixel = 0
		frame.Parent = bb

		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0, 8)
		corner.Parent = frame

		local lbl = Instance.new("TextLabel")
		lbl.Name = "Texto"
		lbl.Size = UDim2.new(1, -8, 1, -4)
		lbl.Position = UDim2.new(0, 4, 0, 2)
		lbl.BackgroundTransparency = 1
		lbl.TextColor3 = Color3.fromRGB(255, 255, 255)
		lbl.TextStrokeTransparency = 0.2
		lbl.TextScaled = true
		lbl.Font = Enum.Font.GothamBold
		lbl.Parent = frame

		entry = {
			Items = criadas,
			Label = lbl,
			Billboard = bb,
			Highlight = hl
		}
		EspObjetos[modelo] = entry
	end

	if entry.Billboard and entry.Billboard.Adornee ~= parte then
		entry.Billboard.Adornee = parte
	end
	if entry.Label then
		entry.Label.Text = string.format("%s | %s | %dm", modelo.Name, textoVida, dist)
	end
end

local function restaurarHitboxes()
	for parte, dados in pairs(HitboxSalvos) do
		pcall(function()
			if parte and parte.Parent then
				parte.Size = dados.Size
				parte.Transparency = dados.Transparency
				parte.CanCollide = dados.CanCollide
			end
		end)
		HitboxSalvos[parte] = nil
	end
end

local function aplicarHitboxMonstros()
	local pasta = getPastaMonstros()
	if not pasta then return end

	for _, monstro in ipairs(pasta:GetChildren()) do
		if monstro:IsA("Model") then
			local parte = pegarParteBase(monstro)
			if parte and parte:IsA("BasePart") then
				if not HitboxSalvos[parte] then
					HitboxSalvos[parte] = {
						Size = parte.Size,
						Transparency = parte.Transparency,
						CanCollide = parte.CanCollide
					}
				end
				pcall(function()
					parte.Size = Vector3.new(Config.TamanhoHitbox, Config.TamanhoHitbox, Config.TamanhoHitbox)
					parte.Transparency = 0.75
					parte.CanCollide = false
				end)
			end
		end
	end
end

local function acionarAtaque()
	local char = getChar()
	if char then
		local tool = char:FindFirstChildOfClass("Tool")
		if tool then
			pcall(function()
				tool:Activate()
			end)
		end
	end

	if typeof(mouse1click) == "function" then
		pcall(mouse1click)
	end

	if VirtualInputManager and Camera then
		local vp = Camera.ViewportSize
		local x, y = vp.X * 0.5, vp.Y * 0.5
		pcall(function()
			VirtualInputManager:SendMouseButtonEvent(x, y, 0, true, game, 1)
			task.wait(0.02)
			VirtualInputManager:SendMouseButtonEvent(x, y, 0, false, game, 1)
		end)
	end
end

local function coletarItem(inst)
	local hrp = getHrp()
	if not hrp or not inst or not inst.Parent then return end

	local parte = pegarParteBase(inst)
	if parte and parte:IsA("BasePart") then
		pcall(function()
			hrp.CFrame = parte.CFrame * CFrame.new(0, 2, 0)
		end)

		if typeof(firetouchinterest) == "function" then
			pcall(function()
				firetouchinterest(hrp, parte, 0)
				task.wait(0.02)
				firetouchinterest(hrp, parte, 1)
			end)
		end
	end

	local prompt = inst:IsA("ProximityPrompt") and inst or inst:FindFirstChildWhichIsA("ProximityPrompt", true)
	if prompt then
		if typeof(fireproximityprompt) == "function" then
			pcall(fireproximityprompt, prompt)
		else
			pcall(function()
				prompt:InputHoldBegin()
				task.wait(0.05)
				prompt:InputHoldEnd()
			end)
		end
	end

	local click = inst:IsA("ClickDetector") and inst or inst:FindFirstChildWhichIsA("ClickDetector", true)
	if click and typeof(fireclickdetector) == "function" then
		pcall(fireclickdetector, click)
	end
end

-- ABAS RAYFIELD
local TabCombate = Window:CreateTab("Ataque & TP", 4483362458)
local TabVisualColeta = Window:CreateTab("ESP & Coins", 4483362458)

TabCombate:CreateToggle({
	Name = "Aimbot (Gruda na Mira)",
	CurrentValue = false,
	Callback = function(v)
		Config.AimbotAtivo = v
	end
})

TabCombate:CreateToggle({
	Name = "Auto Atacar / Clicar Sozinho",
	CurrentValue = false,
	Callback = function(v)
		Config.AutoAtacar = v
	end
})

TabCombate:CreateToggle({
	Name = "TP em Todos os Monstros",
	CurrentValue = false,
	Callback = function(v)
		Config.AutoTpMonstro = v
	end
})

TabCombate:CreateToggle({
	Name = "Aumentar Hitbox dos Monstros",
	CurrentValue = false,
	Callback = function(v)
		Config.HitboxAtiva = v
		if v then
			aplicarHitboxMonstros()
		else
			restaurarHitboxes()
		end
	end
})

TabCombate:CreateSlider({
	Name = "Tamanho da Hitbox",
	Range = {6, 45},
	Increment = 2,
	CurrentValue = 22,
	Callback = function(v)
		Config.TamanhoHitbox = v
		if Config.HitboxAtiva then
			aplicarHitboxMonstros()
		end
	end
})

TabVisualColeta:CreateToggle({
	Name = "ESP Monstros + Vida (HP)",
	CurrentValue = false,
	Callback = function(v)
		Config.EspAtivo = v
		if not v then
			limparEsp()
		end
	end
})

TabVisualColeta:CreateToggle({
	Name = "Auto TP e Pegar Tudo (SearchItems / Coins)",
	CurrentValue = false,
	Callback = function(v)
		Config.AutoColetar = v
	end
})

-- Aimbot suave no RenderStepped
RunService.RenderStepped:Connect(function()
	if not Config.AimbotAtivo or not Camera then return end
	local pasta = getPastaMonstros()
	local hrp = getHrp()
	if not pasta or not hrp then return end

	local melhorParte = nil
	local menorDist = Config.DistanciaAimbot

	for _, monstro in ipairs(pasta:GetChildren()) do
		if monstro:IsA("Model") then
			local parte = pegarParteBase(monstro)
			if parte and parte:IsA("BasePart") then
				local d = (parte.Position - hrp.Position).Magnitude
				if d < menorDist then
					menorDist = d
					melhorParte = parte
				end
			end
		end
	end

	if melhorParte then
		local alvo = CFrame.lookAt(Camera.CFrame.Position, melhorParte.Position)
		Camera.CFrame = Camera.CFrame:Lerp(alvo, Config.SuavidadeMira)
	end
end)

-- Loop de ataque automático
task.spawn(function()
	while true do
		if Config.AutoAtacar then
			acionarAtaque()
		end
		task.wait(Config.DelayAcao)
	end
end)

-- Loop de teleporte em monstros + hitbox
task.spawn(function()
	while true do
		local pasta = getPastaMonstros()
		local hrp = getHrp()

		if Config.HitboxAtiva then
			aplicarHitboxMonstros()
		end

		if Config.AutoTpMonstro and pasta and hrp then
			for _, monstro in ipairs(pasta:GetChildren()) do
				if not Config.AutoTpMonstro then break end
				if monstro:IsA("Model") and monstro.Parent then
					local parte = pegarParteBase(monstro)
					if parte and parte:IsA("BasePart") then
						pcall(function()
							hrp.CFrame = parte.CFrame * CFrame.new(0, 0, -Config.DistanciaTp)
						end)
						if Config.AutoAtacar then
							acionarAtaque()
						end
						task.wait(Config.DelayAcao)
					end
				end
			end
		end

		task.wait(0.25)
	end
end)

-- Loop de coleta em SearchItems (incluindo subpastas)
task.spawn(function()
	while true do
		if Config.AutoColetar then
			local pastaItems = getPastaSearchItems()
			if pastaItems then
				for _, desc in ipairs(pastaItems:GetDescendants()) do
					if not Config.AutoColetar then break end
					if desc:IsA("BasePart") or desc:IsA("Model") or desc:IsA("ProximityPrompt") or desc:IsA("ClickDetector") then
						coletarItem(desc)
						task.wait(0.14)
					end
				end
			end
		end
		task.wait(0.35)
	end
end)

-- Loop do ESP com vida
task.spawn(function()
	while true do
		if Config.EspAtivo then
			local pasta = getPastaMonstros()
			if pasta then
				local validos = {}
				for _, monstro in ipairs(pasta:GetChildren()) do
					if monstro:IsA("Model") then
						validos[monstro] = true
						criarOuAtualizarEsp(monstro)
					end
				end
				for modelo, entry in pairs(EspObjetos) do
					if not validos[modelo] or not modelo.Parent then
						for _, obj in ipairs(entry.Items) do
							pcall(function() obj:Destroy() end)
						end
						EspObjetos[modelo] = nil
					end
				end
			end
		end
		task.wait(0.35)
	end
end)

Rayfield:Notify({
	Title = "Welo Hub Atualizado",
	Content = "ESP, SearchItems/Coins, Hitbox e Auto Atacar prontos!",
	Duration = 4
})
