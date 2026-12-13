-- WELO HUB // 1 HIT + INSTANT PROMPT + HITBOX + RAYFIELD

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")
local VirtualInputManager = pcall(function() return game:GetService("VirtualInputManager") end) and game:GetService("VirtualInputManager") or nil

local LocalPlayer = Players.LocalPlayer
local Camera = Workspace.CurrentCamera

local Rayfield = loadstring(game:HttpGet("https://sirius.menu/rayfield"))()

local Window = Rayfield:CreateWindow({
	Name = "Welo Hub | 1 Hit & Hitbox",
	LoadingTitle = "Welo Hub",
	LoadingSubtitle = "1 Hit + Instant Prompt + Hitbox",
	ConfigurationSaving = { Enabled = false },
	KeySystem = false
})

local Config = {
	UmHitAtivo = false,
	AutoAtacar = false,
	AutoTpMonstro = false,
	HitboxAtiva = false,
	InstantPromptAtivo = false,
	AutoColetar = false,
	EspAtivo = false,
	AimbotAtivo = false,
	TamanhoHitbox = 28,
	DelayAcao = 0.1,
	DistanciaTp = 4,
	DistanciaAimbot = 180,
	SuavidadeMira = 0.35
}

local HitboxOriginais = {}
local EspObjetos = {}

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

local function pegarParteAlvo(modelo)
	if not modelo then return nil end
	if modelo:IsA("BasePart") then return modelo end
	return modelo:FindFirstChild("HumanoidRootPart")
		or modelo:FindFirstChild("UpperTorso")
		or modelo:FindFirstChild("Torso")
		or modelo:FindFirstChild("Head")
		or modelo.PrimaryPart
		or modelo:FindFirstChildWhichIsA("BasePart", true)
end

local function pegarVida(modelo)
	if not modelo then return nil end
	local cfg = modelo:FindFirstChild("Configuration")
	if cfg then
		local h = cfg:FindFirstChild("Health")
		if h and (h:IsA("NumberValue") or h:IsA("IntValue")) then
			return h.Value, h
		end
	end
	local hum = modelo:FindFirstChildOfClass("Humanoid") or modelo:FindFirstChildWhichIsA("Humanoid", true)
	if hum then
		return hum.Health, hum
	end
	return nil, nil
end

local function forcarUmHit(modelo)
	if not modelo then return end

	local cfg = modelo:FindFirstChild("Configuration")
	if cfg then
		local h = cfg:FindFirstChild("Health")
		if h and (h:IsA("NumberValue") or h:IsA("IntValue")) then
			pcall(function() h.Value = 0 end)
		end
	end

	local hum = modelo:FindFirstChildOfClass("Humanoid") or modelo:FindFirstChildWhichIsA("Humanoid", true)
	if hum then
		pcall(function()
			hum.Health = 0
		end)
	end
end

local function cliqueRapido()
	local char = getChar()
	if char then
		local tool = char:FindFirstChildOfClass("Tool")
		if tool then
			pcall(function() tool:Activate() end)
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
			task.wait(0.015)
			VirtualInputManager:SendMouseButtonEvent(x, y, 0, false, game, 1)
		end)
	end
end

local function aplicarHitboxReal(ativar)
	local pasta = getPastaMonstros()
	if not pasta then return end

	for _, monstro in ipairs(pasta:GetChildren()) do
		if monstro:IsA("Model") then
			for _, obj in ipairs(monstro:GetDescendants()) do
				if obj:IsA("BasePart") and obj.Name ~= "HumanoidRootPart" then
					-- mantém partes visuais intactas e foca na parte principal de contato
				end
			end
			local parte = pegarParteAlvo(monstro)
			if parte and parte:IsA("BasePart") then
				if ativar then
					if not HitboxOriginais[parte] then
						HitboxOriginais[parte] = {
							Size = parte.Size,
							Transparency = parte.Transparency,
							CanCollide = parte.CanCollide,
							Massless = parte.Massless
						}
					end
					pcall(function()
						parte.Massless = true
						parte.CanCollide = false
						parte.Size = Vector3.new(Config.TamanhoHitbox, Config.TamanhoHitbox, Config.TamanhoHitbox)
						parte.Transparency = math.max(parte.Transparency, 0.7)
					end)
				else
					local orig = HitboxOriginais[parte]
					if orig then
						pcall(function()
							parte.Size = orig.Size
							parte.Transparency = orig.Transparency
							parte.CanCollide = orig.CanCollide
							parte.Massless = orig.Massless
						end)
						HitboxOriginais[parte] = nil
					end
				end
			end
		end
	end
end

local function dispararPromptInstantaneo(prompt)
	if not prompt or not prompt:IsA("ProximityPrompt") then return end
	pcall(function()
		prompt.HoldDuration = 0
		prompt.MaxActivationDistance = math.max(prompt.MaxActivationDistance, 50)
	end)

	if typeof(fireproximityprompt) == "function" then
		pcall(fireproximityprompt, prompt)
	else
		pcall(function()
			prompt:InputHoldBegin()
			task.wait(0.02)
			prompt:InputHoldEnd()
		end)
	end
end

local function prepararTodosPrompts()
	for _, desc in ipairs(Workspace:GetDescendants()) do
		if desc:IsA("ProximityPrompt") then
			pcall(function()
				desc.HoldDuration = 0
			end)
			if Config.InstantPromptAtivo then
				dispararPromptInstantaneo(desc)
			end
		end
	end
end

local function limparEsp()
	for _, itens in pairs(EspObjetos) do
		for _, obj in ipairs(itens) do
			pcall(function()
				if obj and obj.Parent then obj:Destroy() end
			end)
		end
	end
	table.clear(EspObjetos)
end

local function atualizarEsp()
	local pasta = getPastaMonstros()
	local hrp = getHrp()
	if not pasta then return end

	local ativos = {}
	for _, monstro in ipairs(pasta:GetChildren()) do
		if monstro:IsA("Model") then
			ativos[monstro] = true
			local parte = pegarParteAlvo(monstro)
			if parte and parte:IsA("BasePart") then
				local dist = hrp and math.floor((parte.Position - hrp.Position).Magnitude) or 0
				local vida = pegarVida(monstro)
				local textoVida = vida ~= nil and ("HP: " .. tostring(math.floor(vida))) or "HP: ?"

				local entry = EspObjetos[monstro]
				if not entry then
					local criadas = {}

					local bb = Instance.new("BillboardGui")
					bb.Name = "Welo_HP_Tag"
					bb.Adornee = parte
					bb.Size = UDim2.new(0, 190, 0, 40)
					bb.StudsOffset = Vector3.new(0, 3.5, 0)
					bb.AlwaysOnTop = true
					bb.Parent = LocalPlayer:FindFirstChildOfClass("PlayerGui") or Workspace
					table.insert(criadas, bb)

					local lbl = Instance.new("TextLabel")
					lbl.Size = UDim2.new(1, 0, 1, 0)
					lbl.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
					lbl.BackgroundTransparency = 0.25
					lbl.TextColor3 = Color3.fromRGB(255, 255, 255)
					lbl.TextScaled = true
					lbl.Font = Enum.Font.GothamBold
					lbl.Parent = bb

					entry = { Items = criadas, Label = lbl, Billboard = bb }
					EspObjetos[monstro] = entry
				end

				if entry.Billboard.Adornee ~= parte then
					entry.Billboard.Adornee = parte
				end
				entry.Label.Text = string.format("%s | %s | %dm", monstro.Name, textoVida, dist)
			end
		end
	end

	for modelo, entry in pairs(EspObjetos) do
		if not ativos[modelo] or not modelo.Parent then
			for _, obj in ipairs(entry.Items) do
				pcall(function() obj:Destroy() end)
			end
			EspObjetos[modelo] = nil
		end
	end
end

-- ABAS RAYFIELD
local TabCombate = Window:CreateTab("Combate & Hitbox", 4483362458)
local TabColeta = Window:CreateTab("Prompt & SearchItems", 4483362458)

TabCombate:CreateToggle({
	Name = "1 Hit (Zerar Vida + Finalizar)",
	CurrentValue = false,
	Callback = function(v)
		Config.UmHitAtivo = v
	end
})

TabCombate:CreateToggle({
	Name = "Clicar / Atacar Sozinho",
	CurrentValue = false,
	Callback = function(v)
		Config.AutoAtacar = v
	end
})

TabCombate:CreateToggle({
	Name = "Hitbox Grande (Pegar Tudo)",
	CurrentValue = false,
	Callback = function(v)
		Config.HitboxAtiva = v
		aplicarHitboxReal(v)
	end
})

TabCombate:CreateSlider({
	Name = "Tamanho da Hitbox",
	Range = {8, 50},
	Increment = 2,
	CurrentValue = 28,
	Callback = function(v)
		Config.TamanhoHitbox = v
		if Config.HitboxAtiva then
			aplicarHitboxReal(true)
		end
	end
})

TabCombate:CreateToggle({
	Name = "TP nos Monstros",
	CurrentValue = false,
	Callback = function(v)
		Config.AutoTpMonstro = v
	end
})

TabCombate:CreateToggle({
	Name = "Aimbot (Travado no Alvo)",
	CurrentValue = false,
	Callback = function(v)
		Config.AimbotAtivo = v
	end
})

TabColeta:CreateToggle({
	Name = "Instant Prompt (Sem Esperar)",
	CurrentValue = false,
	Callback = function(v)
		Config.InstantPromptAtivo = v
		prepararTodosPrompts()
	end
})

TabColeta:CreateToggle({
	Name = "TP e Pegar Tudo (SearchItems)",
	CurrentValue = false,
	Callback = function(v)
		Config.AutoColetar = v
	end
})

TabColeta:CreateToggle({
	Name = "ESP Vida dos Monstros",
	CurrentValue = false,
	Callback = function(v)
		Config.EspAtivo = v
		if not v then limparEsp() end
	end
})

-- Aimbot suave
RunService.RenderStepped:Connect(function()
	if not Config.AimbotAtivo or not Camera then return end
	local pasta = getPastaMonstros()
	local hrp = getHrp()
	if not pasta or not hrp then return end

	local melhorParte = nil
	local menorDist = Config.DistanciaAimbot

	for _, monstro in ipairs(pasta:GetChildren()) do
		if monstro:IsA("Model") then
			local parte = pegarParteAlvo(monstro)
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

-- Loop de 1 hit + hitbox + clique + TP
task.spawn(function()
	while true do
		local pasta = getPastaMonstros()
		local hrp = getHrp()

		if Config.HitboxAtiva then
			aplicarHitboxReal(true)
		end

		if pasta then
			for _, monstro in ipairs(pasta:GetChildren()) do
				if monstro:IsA("Model") then
					if Config.UmHitAtivo then
						forcarUmHit(monstro)
					end
					if Config.AutoTpMonstro and hrp then
						local parte = pegarParteAlvo(monstro)
						if parte and parte:IsA("BasePart") then
							pcall(function()
								hrp.CFrame = parte.CFrame * CFrame.new(0, 0, -Config.DistanciaTp)
							end)
							if Config.UmHitAtivo or Config.AutoAtacar then
								cliqueRapido()
							end
							task.wait(Config.DelayAcao)
						end
					end
				end
			end
		end

		if Config.AutoAtacar then
			cliqueRapido()
		end

		task.wait(Config.DelayAcao)
	end
end)

-- Loop de Instant Prompt + SearchItems
task.spawn(function()
	while true do
		if Config.InstantPromptAtivo then
			prepararTodosPrompts()
		end

		if Config.AutoColetar then
			local pastaItems = getPastaSearchItems()
			local hrp = getHrp()
			if pastaItems and hrp then
				for _, desc in ipairs(pastaItems:GetDescendants()) do
					if not Config.AutoColetar then break end
					if desc:IsA("BasePart") or desc:IsA("Model") then
						local parte = pegarParteAlvo(desc)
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
					elseif desc:IsA("ProximityPrompt") then
						dispararPromptInstantaneo(desc)
					elseif desc:IsA("ClickDetector") and typeof(fireclickdetector) == "function" then
						pcall(fireclickdetector, desc)
					end
					task.wait(0.1)
				end
			end
		end

		task.wait(0.25)
	end
end)

-- Loop do ESP
task.spawn(function()
	while true do
		if Config.EspAtivo then
			atualizarEsp()
		end
		task.wait(0.35)
	end
end)

Rayfield:Notify({
	Title = "Welo Hub Pronto",
	Content = "1 Hit, Instant Prompt e Hitbox carregados.",
	Duration = 4
})
