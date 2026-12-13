-- WELO HUB // SHREK BACKROOMS (RAYFIELD EDITION - LEVE)

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local VirtualInputManager = pcall(function() return game:GetService("VirtualInputManager") end) and game:GetService("VirtualInputManager") or nil

local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

local Rayfield = loadstring(game:HttpGet("https://sirius.menu/rayfield"))()

local Window = Rayfield:CreateWindow({
	Name = "Welo Hub | Shrek Backrooms",
	LoadingTitle = "Welo Hub",
	LoadingSubtitle = "Rayfield sem travar",
	ConfigurationSaving = {
		Enabled = false
	},
	KeySystem = false
})

local Config = {
	AimbotAtivo = false,
	AutoApertarAtivo = false,
	AutoTpMonstro = false,
	AutoSearchItems = false,
	EspMonstros = false,
	DistanciaAimbot = 140,
	SuavidadeMira = 0.25,
	DelayAcao = 0.22,
	DistanciaTp = 5
}

local EspCache = {}

local function getHrp()
	local char = LocalPlayer.Character
	if not char then return nil end
	return char:FindFirstChild("HumanoidRootPart")
end

local function getPastaMonstros()
	return Workspace:FindFirstChild("Monsters")
end

local function getPastaSearchItems()
	return Workspace:FindFirstChild("SearchItems")
end

local function pegarVidaMonstro(modelo)
	if not modelo then return nil, nil end

	local cfg = modelo:FindFirstChild("Configuration")
	if cfg then
		local healthVal = cfg:FindFirstChild("Health")
		if healthVal and (healthVal:IsA("NumberValue") or healthVal:IsA("IntValue")) then
			return healthVal.Value, healthVal
		end
	end

	local hum = modelo:FindFirstChildOfClass("Humanoid")
	if hum then
		return hum.Health, hum
	end

	return nil, nil
end

local function pegarParteAlvo(modelo)
	if not modelo then return nil end
	return modelo:FindFirstChild("Head")
		or modelo:FindFirstChild("UpperTorso")
		or modelo:FindFirstChild("HumanoidRootPart")
		or modelo.PrimaryPart
		or modelo:FindFirstChildWhichIsA("BasePart")
end

local function limparEsp()
	for modelo, dados in pairs(EspCache) do
		if dados.Highlight then dados.Highlight:Destroy() end
		if dados.Billboard then dados.Billboard:Destroy() end
		EspCache[modelo] = nil
	end
end

local function atualizarEspMonstro(modelo)
	local parte = pegarParteAlvo(modelo)
	if not parte or not parte:IsA("BasePart") then return end

	local vida = pegarVidaMonstro(modelo)
	local hrp = getHrp()
	local dist = hrp and math.floor((parte.Position - hrp.Position).Magnitude) or 0

	local dados = EspCache[modelo]
	if not dados then
		local hl = Instance.new("Highlight")
		hl.Name = "WeloEspHighlight"
		hl.FillTransparency = 0.65
		hl.OutlineTransparency = 0
		hl.FillColor = Color3.fromRGB(255, 65, 65)
		hl.OutlineColor = Color3.fromRGB(255, 210, 80)
		hl.Adornee = modelo
		hl.Parent = modelo

		local bb = Instance.new("BillboardGui")
		bb.Name = "WeloEspTag"
		bb.Adornee = parte
		bb.Size = UDim2.new(0, 170, 0, 42)
		bb.StudsOffset = Vector3.new(0, 3.2, 0)
		bb.AlwaysOnTop = true
		bb.Parent = parte

		local lbl = Instance.new("TextLabel")
		lbl.Size = UDim2.new(1, 0, 1, 0)
		lbl.BackgroundTransparency = 0.35
		lbl.BackgroundColor3 = Color3.fromRGB(18, 20, 26)
		lbl.TextColor3 = Color3.fromRGB(255, 255, 255)
		lbl.TextScaled = true
		lbl.Font = Enum.Font.GothamBold
		lbl.Parent = bb

		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0, 6)
		corner.Parent = lbl

		dados = { Highlight = hl, Billboard = bb, Label = lbl }
		EspCache[modelo] = dados
	end

	local textoVida = vida ~= nil and ("HP: " .. tostring(math.floor(vida))) or "HP: ?"
	dados.Label.Text = string.format("%s | %s | %dm", modelo.Name, textoVida, dist)
end

local function pegarMonstroMaisProximo(maxDist)
	local pasta = getPastaMonstros()
	local hrp = getHrp()
	if not pasta or not hrp then return nil, nil end

	local melhorModelo = nil
	local melhorParte = nil
	local menorDist = maxDist or math.huge

	for _, filho in ipairs(pasta:GetChildren()) do
		if filho:IsA("Model") then
			local parte = pegarParteAlvo(filho)
			if parte and parte:IsA("BasePart") then
				local dist = (parte.Position - hrp.Position).Magnitude
				if dist < menorDist then
					menorDist = dist
					melhorModelo = filho
					melhorParte = parte
				end
			end
		end
	end

	return melhorModelo, melhorParte
end

local function apertarNaTelaOuArma()
	local char = LocalPlayer.Character
	if char then
		local tool = char:FindFirstChildOfClass("Tool")
		if tool then
			pcall(function() tool:Activate() end)
		end
	end

	if typeof(mouse1click) == "function" then
		pcall(mouse1click)
		return
	end

	if VirtualInputManager and Camera then
		local vp = Camera.ViewportSize
		local x, y = vp.X * 0.5, vp.Y * 0.5
		pcall(function()
			VirtualInputManager:SendMouseButtonEvent(x, y, 0, true, game, 1)
			task.wait(0.03)
			VirtualInputManager:SendMouseButtonEvent(x, y, 0, false, game, 1)
		end)
	end
end

local function interagirComItem(inst)
	local hrp = getHrp()
	if not hrp or not inst then return end

	local parte = nil
	if inst:IsA("BasePart") then
		parte = inst
	elseif inst:IsA("Model") then
		parte = inst.PrimaryPart or inst:FindFirstChildWhichIsA("BasePart")
	end

	if parte and parte:IsA("BasePart") then
		pcall(function()
			hrp.CFrame = parte.CFrame * CFrame.new(0, 2.5, 0)
		end)

		local prompt = parte:FindFirstChildOfClass("ProximityPrompt") or inst:FindFirstChildWhichIsA("ProximityPrompt", true)
		if prompt and typeof(fireproximityprompt) == "function" then
			pcall(fireproximityprompt, prompt)
		end

		if typeof(firetouchinterest) == "function" then
			pcall(function()
				firetouchinterest(hrp, parte, 0)
				task.wait(0.03)
				firetouchinterest(hrp, parte, 1)
			end)
		end
	end
end

local TabCombate = Window:CreateTab("Combate & TP", 4483362458)
local TabColeta = Window:CreateTab("SearchItems & ESP", 4483362458)

TabCombate:CreateToggle({
	Name = "Aimbot (Travado no Monstro)",
	CurrentValue = false,
	Callback = function(v)
		Config.AimbotAtivo = v
	end
})

TabCombate:CreateToggle({
	Name = "Ficar Apertando Automaticamente",
	CurrentValue = false,
	Callback = function(v)
		Config.AutoApertarAtivo = v
	end
})

TabCombate:CreateToggle({
	Name = "Teleporte em Todos os Monstros",
	CurrentValue = false,
	Callback = function(v)
		Config.AutoTpMonstro = v
	end
})

TabCombate:CreateSlider({
	Name = "Alcance do Aimbot (Studs)",
	Range = {30, 350},
	Increment = 10,
	CurrentValue = 140,
	Callback = function(v)
		Config.DistanciaAimbot = v
	end
})

TabCombate:CreateSlider({
	Name = "Suavidade da Mira",
	Range = {0.05, 1},
	Increment = 0.05,
	CurrentValue = 0.25,
	Callback = function(v)
		Config.SuavidadeMira = v
	end
})

TabColeta:CreateToggle({
	Name = "TP e Pegar Tudo (SearchItems)",
	CurrentValue = false,
	Callback = function(v)
		Config.AutoSearchItems = v
	end
})

TabColeta:CreateToggle({
	Name = "ESP Monstros + Vida (HP)",
	CurrentValue = false,
	Callback = function(v)
		Config.EspMonstros = v
		if not v then
			limparEsp()
		end
	end
})

-- Aimbot suave sem travar o jogo
RunService.RenderStepped:Connect(function()
	if not Config.AimbotAtivo or not Camera then return end
	local _, parte = pegarMonstroMaisProximo(Config.DistanciaAimbot)
	if parte then
		local alvoCF = CFrame.lookAt(Camera.CFrame.Position, parte.Position)
		Camera.CFrame = Camera.CFrame:Lerp(alvoCF, Config.SuavidadeMira)
	end
end)

-- Loop de ficar apertando
task.spawn(function()
	while true do
		if Config.AutoApertarAtivo then
			apertarNaTelaOuArma()
		end
		task.wait(math.max(0.08, Config.DelayAcao))
	end
end)

-- Loop de teleporte em todos os monstros
task.spawn(function()
	while true do
		if Config.AutoTpMonstro then
			local pasta = getPastaMonstros()
			local hrp = getHrp()
			if pasta and hrp then
				for _, monstro in ipairs(pasta:GetChildren()) do
					if not Config.AutoTpMonstro then break end
					if monstro:IsA("Model") then
						local parte = pegarParteAlvo(monstro)
						if parte and parte:IsA("BasePart") then
							pcall(function()
								hrp.CFrame = parte.CFrame * CFrame.new(0, 0, -Config.DistanciaTp)
							end)
							task.wait(Config.DelayAcao)
						end
					end
				end
			end
		end
		task.wait(0.25)
	end
end)

-- Loop de SearchItems
task.spawn(function()
	while true do
		if Config.AutoSearchItems then
			local pastaItems = getPastaSearchItems()
			if pastaItems then
				for _, item in ipairs(pastaItems:GetChildren()) do
					if not Config.AutoSearchItems then break end
					interagirComItem(item)
					task.wait(Config.DelayAcao)
				end
			end
		end
		task.wait(0.3)
	end
end)

-- Loop leve do ESP com vida dos monstros
task.spawn(function()
	while true do
		if Config.EspMonstros then
			local pasta = getPastaMonstros()
			if pasta then
				local ativos = {}
				for _, monstro in ipairs(pasta:GetChildren()) do
					if monstro:IsA("Model") then
						ativos[monstro] = true
						atualizarEspMonstro(monstro)
					end
				end
				for modelo, dados in pairs(EspCache) do
					if not ativos[modelo] or not modelo.Parent then
						if dados.Highlight then dados.Highlight:Destroy() end
						if dados.Billboard then dados.Billboard:Destroy() end
						EspCache[modelo] = nil
					end
				end
			end
		end
		task.wait(0.4)
	end
end)

Rayfield:Notify({
	Title = "Welo Hub Carregado",
	Content = "Rayfield pronto: Aimbot, Auto Apertar, TP Monstros, SearchItems e HP.",
	Duration = 4
})
