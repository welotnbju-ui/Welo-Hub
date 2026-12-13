-- WELO HUB // SHREK BACKROOMS - 1 HIT + AUTO CLICK + HITBOX AMPLIADA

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
	LoadingSubtitle = "1 Hit + Auto Click + Hitbox",
	ConfigurationSaving = { Enabled = false },
	KeySystem = false
})

local Config = {
	UmHitAtivo = false,
	AutoClickAtaque = false,
	HitboxAumentada = false,
	TamanhoHitbox = 18,
	DelayClick = 0.14
}

local HitboxOriginais = {}

local function getHrp()
	local char = LocalPlayer.Character
	return char and char:FindFirstChild("HumanoidRootPart")
end

local function getPastaMonstros()
	return Workspace:FindFirstChild("Monsters")
end

local function pegarParteAlvo(modelo)
	if not modelo then return nil end
	return modelo:FindFirstChild("HumanoidRootPart")
		or modelo:FindFirstChild("UpperTorso")
		or modelo:FindFirstChild("Head")
		or modelo.PrimaryPart
		or modelo:FindFirstChildWhichIsA("BasePart")
end

local function aplicarUmHitNoMonstro(modelo)
	if not modelo then return end

	local cfg = modelo:FindFirstChild("Configuration")
	if cfg then
		local healthVal = cfg:FindFirstChild("Health")
		if healthVal and (healthVal:IsA("NumberValue") or healthVal:IsA("IntValue")) then
			pcall(function()
				if healthVal.Value > 1 then
					healthVal.Value = 1
				end
			end)
		end
	end

	local hum = modelo:FindFirstChildOfClass("Humanoid")
	if hum then
		pcall(function()
			if hum.Health > 1 then
				hum.Health = 1
			end
		end)
	end
end

local function clicarParaAtacar()
	local char = LocalPlayer.Character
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
		return
	end

	if VirtualInputManager and Camera then
		local vp = Camera.ViewportSize
		local x, y = vp.X * 0.5, vp.Y * 0.5
		pcall(function()
			VirtualInputManager:SendMouseButtonEvent(x, y, 0, true, game, 1)
			task.wait(0.025)
			VirtualInputManager:SendMouseButtonEvent(x, y, 0, false, game, 1)
		end)
	end
end

local function atualizarHitboxes(ativar, tamanho)
	local pasta = getPastaMonstros()
	if not pasta then return end

	for _, monstro in ipairs(pasta:GetChildren()) do
		if monstro:IsA("Model") then
			local parte = pegarParteAlvo(monstro)
			if parte and parte:IsA("BasePart") then
				if ativar then
					if not HitboxOriginais[parte] then
						HitboxOriginais[parte] = {
							Size = parte.Size,
							Transparency = parte.Transparency,
							CanCollide = parte.CanCollide
						}
					end
					pcall(function()
						parte.Size = Vector3.new(tamanho, tamanho, tamanho)
						parte.Transparency = math.max(parte.Transparency, 0.75)
						parte.CanCollide = false
					end)
				else
					local orig = HitboxOriginais[parte]
					if orig then
						pcall(function()
							parte.Size = orig.Size
							parte.Transparency = orig.Transparency
							parte.CanCollide = orig.CanCollide
						end)
						HitboxOriginais[parte] = nil
					end
				end
			end
		end
	end
end

local TabAtaque = Window:CreateTab("Ataque & Hitbox", 4483362458)

TabAtaque:CreateToggle({
	Name = "Deixar Vida em 1 Hit (Quando Permitido)",
	CurrentValue = false,
	Callback = function(v)
		Config.UmHitAtivo = v
	end
})

TabAtaque:CreateToggle({
	Name = "Clicar Automaticamente para Atacar",
	CurrentValue = false,
	Callback = function(v)
		Config.AutoClickAtaque = v
	end
})

TabAtaque:CreateToggle({
	Name = "Aumentar Hitbox dos Monstros (Atacar Tudo)",
	CurrentValue = false,
	Callback = function(v)
		Config.HitboxAumentada = v
		atualizarHitboxes(v, Config.TamanhoHitbox)
	end
})

TabAtaque:CreateSlider({
	Name = "Tamanho da Hitbox",
	Range = {6, 40},
	Increment = 2,
	CurrentValue = 18,
	Callback = function(v)
		Config.TamanhoHitbox = v
		if Config.HitboxAumentada then
			atualizarHitboxes(true, Config.TamanhoHitbox)
		end
	end
})

-- Loop de 1 hit + hitbox
task.spawn(function()
	while true do
		local pasta = getPastaMonstros()
		if pasta then
			for _, monstro in ipairs(pasta:GetChildren()) do
				if monstro:IsA("Model") then
					if Config.UmHitAtivo then
						aplicarUmHitNoMonstro(monstro)
					end
					if Config.HitboxAumentada then
						local parte = pegarParteAlvo(monstro)
						if parte and parte:IsA("BasePart") then
							if not HitboxOriginais[parte] then
								HitboxOriginais[parte] = {
									Size = parte.Size,
									Transparency = parte.Transparency,
									CanCollide = parte.CanCollide
								}
							end
							pcall(function()
								parte.Size = Vector3.new(Config.TamanhoHitbox, Config.TamanhoHitbox, Config.TamanhoHitbox)
								parte.Transparency = math.max(parte.Transparency, 0.75)
								parte.CanCollide = false
							end)
						end
					end
				end
			end
		end
		task.wait(0.25)
	end
end)

-- Loop de clique automático para atacar
task.spawn(function()
	while true do
		if Config.AutoClickAtaque then
			local hrp = getHrp()
			local pasta = getPastaMonstros()
			if hrp and pasta then
				local temAlvoPerto = false
				for _, monstro in ipairs(pasta:GetChildren()) do
					if monstro:IsA("Model") then
						local parte = pegarParteAlvo(monstro)
						if parte and parte:IsA("BasePart") then
							local raio = Config.HitboxAumentada and (Config.TamanhoHitbox + 10) or 18
							if (parte.Position - hrp.Position).Magnitude <= raio then
								temAlvoPerto = true
								break
							end
						end
					end
				end
				if temAlvoPerto then
					clicarParaAtacar()
				end
			end
		end
		task.wait(Config.DelayClick)
	end
end)

Rayfield:Notify({
	Title = "Welo Hub Pronto",
	Content = "1 Hit, Auto Click e Hitbox ampliada carregados.",
	Duration = 4
})
