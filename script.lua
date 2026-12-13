-- WELO HUB // SHREK BACKROOMS (V12 - NOVA EDIÇÃO LEVE)
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

if PlayerGui:FindFirstChild("WeloShrekV12") then
	PlayerGui.WeloShrekV12:Destroy()
end

----------------------------------------------------
-- ESTADO DA NOVA EDIÇÃO
----------------------------------------------------
local Config = {
	AutoGabinete = false,
	AutoCoin = false,
	EspMovel = false,
	MenuVisivel = true,
	AlcanceMax = 60,
	Intervalo = 0.85,
}

local MapaCache = {}
local UltimaAtualizacaoMapa = 0
local EspHighlights = {}
local UltimaPosicao = {}

local function pegarMapaCache(forcar)
	local agora = os.clock()
	if forcar or #MapaCache == 0 or (agora - UltimaAtualizacaoMapa) > 5.0 then
		MapaCache = Workspace:GetDescendants()
		UltimaAtualizacaoMapa = agora
	end
	return MapaCache
end

local function pegarHrp()
	local char = LocalPlayer.Character
	return char and char:FindFirstChild("HumanoidRootPart")
end

local function ehJogadorReal(model)
	if not model then return false end
	if LocalPlayer.Character and model == LocalPlayer.Character then return true end
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr.Character and model == plr.Character then return true end
	end
	return false
end

local function pegarPosicao(obj)
	if not obj then return nil end
	if obj:IsA("BasePart") then
		return obj.Position
	elseif obj:IsA("Model") then
		local ok, cf = pcall(function() return obj:GetPivot() end)
		if ok and cf then return cf.Position end
	end
	return nil
end

----------------------------------------------------
-- ESP APENAS EM MONSTROS QUE SE MECHEM
----------------------------------------------------
local function limparEsp()
	for model, hl in pairs(EspHighlights) do
		if hl and hl.Parent then
			hl:Destroy()
		end
		EspHighlights[model] = nil
	end
end

local function atualizarEspMovel()
	if not Config.EspMovel then
		limparEsp()
		return
	end

	local ativosAgora = {}
	for _, obj in ipairs(pegarMapaCache(false)) do
		if obj:IsA("Model") and not ehJogadorReal(obj) then
			local hum = obj:FindFirstChildOfClass("Humanoid")
			local nome = obj.Name:lower()
			if (hum and hum.Health > 0) or nome:find("shrek") or nome:find("entity") or nome:find("monster") then
				local pos = pegarPosicao(obj)
				if pos then
					local ant = UltimaPosicao[obj]
					UltimaPosicao[obj] = pos
					if ant and (pos - ant).Magnitude > 0.2 then
						ativosAgora[obj] = true
						local hl = EspHighlights[obj]
						if not hl or not hl.Parent then
							hl = Instance.new("Highlight")
							hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
							hl.FillColor = Color3.fromRGB(230, 80, 80)
							hl.FillTransparency = 0.65
							hl.OutlineColor = Color3.fromRGB(255, 210, 210)
							hl.Adornee = obj
							hl.Parent = PlayerGui
							EspHighlights[obj] = hl
						end
					end
				end
			end
		end
	end

	for model, hl in pairs(EspHighlights) do
		if not ativosAgora[model] or not model.Parent then
			if hl and hl.Parent then hl:Destroy() end
			EspHighlights[model] = nil
		end
	end
end

----------------------------------------------------
-- FILE GABINETE & FARM COIN
----------------------------------------------------
local function ehGabinete(prompt)
	local p = prompt and prompt.Parent
	while p and p ~= Workspace do
		local n = p.Name:lower()
		if n:find("file gabinete", 1, true) or (n:find("file") and n:find("gabinete")) or n:find("cabinet") then
			return true
		end
		p = p.Parent
	end
	return false
end

local function rodarGabinete()
	local hrp = pegarHrp()
	if not hrp then return end

	for _, obj in ipairs(pegarMapaCache(false)) do
		if not Config.AutoGabinete then break end
		if obj:IsA("ProximityPrompt") and obj.Enabled and ehGabinete(obj) then
			local pos = pegarPosicao(obj.Parent)
			if pos and (pos - hrp.Position).Magnitude <= Config.AlcanceMax then
				pcall(function()
					hrp.CFrame = CFrame.new(pos + Vector3.new(0, 2, 2.5), pos)
					obj.HoldDuration = 0
					fireproximityprompt(obj)
				end)
				task.wait(0.35)
			end
		end
	end
end

local function rodarCoin()
	local hrp = pegarHrp()
	if not hrp then return end

	for _, obj in ipairs(pegarMapaCache(false)) do
		if not Config.AutoCoin then break end
		if obj:IsA("BasePart") or obj:IsA("Model") then
			local n = obj.Name:lower()
			if n:find("coin") or n:find("moeda") then
				local pos = pegarPosicao(obj)
				if pos and (pos - hrp.Position).Magnitude <= Config.AlcanceMax then
					pcall(function()
						hrp.CFrame = CFrame.new(pos + Vector3.new(0, 1.5, 0))
					end)
					task.wait(0.2)
				end
			end
		end
	end
end

local function modoLisoUmaVez()
	pcall(function()
		Lighting.GlobalShadows = false
		for _, v in ipairs(Lighting:GetChildren()) do
			if v:IsA("PostEffect") or v:IsA("Atmosphere") then
				v.Enabled = false
			end
		end
	end)

	local desc = pegarMapaCache(true)
	for i = 1, #desc do
		local obj = desc[i]
		if obj:IsA("BasePart") then
			pcall(function()
				obj.CastShadow = false
				obj.Material = Enum.Material.SmoothPlastic
			end)
		elseif obj:IsA("ParticleEmitter") or obj:IsA("Trail") then
			pcall(function() obj.Enabled = false end)
		end
		if i % 600 == 0 then
			task.wait()
		end
	end
end

----------------------------------------------------
-- INTERFACE V12 + ABRIR/FECHAR
----------------------------------------------------
local Gui = Instance.new("ScreenGui")
Gui.Name = "WeloShrekV12"
Gui.ResetOnSpawn = false
Gui.Parent = PlayerGui

local ToggleMenuBtn = Instance.new("TextButton")
ToggleMenuBtn.Size = UDim2.new(0, 118, 0, 28)
ToggleMenuBtn.Position = UDim2.new(0.82, 0, 0.14, 0)
ToggleMenuBtn.BackgroundColor3 = Color3.fromRGB(28, 30, 38)
ToggleMenuBtn.TextColor3 = Color3.fromRGB(240, 242, 248)
ToggleMenuBtn.Font = Enum.Font.GothamBold
ToggleMenuBtn.TextSize = 10
ToggleMenuBtn.Text = "MENU: ABERTO"
ToggleMenuBtn.Active = true
ToggleMenuBtn.Draggable = true
ToggleMenuBtn.Parent = Gui

local Main = Instance.new("Frame")
Main.Size = UDim2.new(0, 230, 0, 195)
Main.Position = UDim2.new(0.03, 0, 0.24, 0)
Main.BackgroundColor3 = Color3.fromRGB(20, 22, 28)
Main.Active = true
Main.Draggable = true
Main.Parent = Gui

local function alternarMenu()
	Config.MenuVisivel = not Config.MenuVisivel
	Main.Visible = Config.MenuVisivel
	ToggleMenuBtn.Text = Config.MenuVisivel and "MENU: ABERTO" or "MENU: FECHADO"
end

ToggleMenuBtn.MouseButton1Click:Connect(alternarMenu)
UserInputService.InputBegan:Connect(function(inp, gp)
	if not gp and inp.KeyCode == Enum.KeyCode.RightControl then
		alternarMenu()
	end
end)

local function addBtn(txt, y, fn)
	local b = Instance.new("TextButton")
	b.Size = UDim2.new(1, -16, 0, 32)
	b.Position = UDim2.new(0, 8, 0, y)
	b.BackgroundColor3 = Color3.fromRGB(34, 38, 48)
	b.TextColor3 = Color3.fromRGB(238, 242, 248)
	b.Font = Enum.Font.GothamBold
	b.TextSize = 11
	b.Text = txt
	b.Parent = Main
	b.MouseButton1Click:Connect(function() fn(b) end)
end

addBtn("FILE GABINETE: OFF", 10, function(b)
	Config.AutoGabinete = not Config.AutoGabinete
	b.Text = Config.AutoGabinete and "FILE GABINETE: ON" or "FILE GABINETE: OFF"
end)

addBtn("FARM COIN: OFF", 48, function(b)
	Config.AutoCoin = not Config.AutoCoin
	b.Text = Config.AutoCoin and "FARM COIN: ON" or "FARM COIN: OFF"
end)

addBtn("ESP MÓVEL: OFF", 86, function(b)
	Config.EspMovel = not Config.EspMovel
	b.Text = Config.EspMovel and "ESP MÓVEL: ON" or "ESP MÓVEL: OFF"
	if not Config.EspMovel then limparEsp() end
end)

addBtn("MODO LISO (1X)", 124, function(b)
	b.Text = "APLICANDO..."
	modoLisoUmaVez()
	b.Text = "MODO LISO: OK"
end)

task.spawn(function()
	while true do
		if Config.AutoGabinete then rodarGabinete() end
		if Config.AutoCoin then rodarCoin() end
		if Config.EspMovel then atualizarEspMovel() end
		task.wait(Config.Intervalo)
	end
end)
