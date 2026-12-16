-- WELO HUB - RP BRASIL V11 COMPLETO (AUTO FARM AJUSTADO + INVISÍVEL PERMANENTE ATÉ DESLIGAR)
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")
local TeamsService = game:GetService("Teams")
local UserInputService = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")

local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")

if PlayerGui:FindFirstChild("WELO_RPBrasil_Overlay") then
	pcall(function()
		PlayerGui:FindFirstChild("WELO_RPBrasil_Overlay"):Destroy()
	end)
end

local Rayfield = loadstring(game:HttpGet("https://sirius.menu/rayfield"))()

local Window = Rayfield:CreateWindow({
	Name = "WELO HUB // RP BRASIL V11",
	LoadingTitle = "Welo Hub RP Brasil",
	LoadingSubtitle = "Rayfield Edition • Auto Farm + Invisível Fixo",
	ConfigurationSaving = { Enabled = false },
	KeySystem = false
})

----------------------------------------------------
-- ESTADOS GLOBAIS
----------------------------------------------------
local AimbotAtivo = false
local FovVisivel = false
local FovTamanho = 260
local TeclaBindAimbot = nil
local EsperandoTeclaBind = false

-- Fica ativo até o jogador desligar explicitamente
local InvisivelPermanenteAtivo = false
local DisfarceVisualLixoAtivo = true

local EspAtivo = false
local EspLixoContadorAtivo = false
local InstantInteractAtivo = false
local AntiLagAtivo = false
local ProtecaoMovimentoAtiva = true

local ViewAtivo = false
local JogadorViewSelecionado = nil
local ZoomOriginalMin = LocalPlayer.CameraMinZoomDistance
local ZoomOriginalMax = LocalPlayer.CameraMaxZoomDistance

local AutoFarmLixoAtivo = false
local FarmSessionId = 0
local PromptAlvoFarm = nil
local LixosColetadosCiclo = 0
local META_LIXOS = 25

local TeamSelecionado = nil
local CargoSelecionado = nil

local FlyAtivo = false
local FlyVelocidade = 80
local NoclipAtivo = false
local FlyVelObj = nil
local FlyGyroObj = nil

local CacheDesc = {}
local UltimoCacheTempo = 0
local TransparenciasSalvas = {}

local function obterDescendantsOtimizado()
	local agora = os.clock()
	if #CacheDesc == 0 or (agora - UltimoCacheTempo) > 4.0 then
		local ok, res = pcall(function()
			return Workspace:GetDescendants()
		end)
		if ok and type(res) == "table" then
			CacheDesc = res
			UltimoCacheTempo = agora
		end
	end
	return CacheDesc
end

local function notificar(titulo, msg, tempo)
	pcall(function()
		Rayfield:Notify({
			Title = titulo or "Welo Hub",
			Content = tostring(msg or ""),
			Duration = tempo or 3.0
		})
	end)
end

----------------------------------------------------
-- OVERLAY DE FOV, ESP E BOTÃO EXTERNO
----------------------------------------------------
local OverlayGui = Instance.new("ScreenGui")
OverlayGui.Name = "WELO_RPBrasil_Overlay"
OverlayGui.ResetOnSpawn = false
OverlayGui.IgnoreGuiInset = true
OverlayGui.Parent = PlayerGui

local FovCircle = Instance.new("Frame")
FovCircle.Name = "FovCircle"
FovCircle.AnchorPoint = Vector2.new(0.5, 0.5)
FovCircle.Position = UDim2.new(0.5, 0, 0.5, 0)
FovCircle.Size = UDim2.new(0, FovTamanho * 2, 0, FovTamanho * 2)
FovCircle.BackgroundTransparency = 1
FovCircle.Visible = false
FovCircle.Parent = OverlayGui

local FovCorner = Instance.new("UICorner")
FovCorner.CornerRadius = UDim.new(1, 0)
FovCorner.Parent = FovCircle

local FovStroke = Instance.new("UIStroke")
FovStroke.Color = Color3.fromRGB(220, 220, 220)
FovStroke.Thickness = 2
FovStroke.Parent = FovCircle

local ExternalAimBtn = Instance.new("TextButton")
ExternalAimBtn.Name = "ExternalAimBtn"
ExternalAimBtn.Size = UDim2.new(0, 155, 0, 48)
ExternalAimBtn.Position = UDim2.new(0.76, 0, 0.16, 0)
ExternalAimBtn.BackgroundColor3 = Color3.fromRGB(22, 22, 26)
ExternalAimBtn.Text = "AIM: OFF"
ExternalAimBtn.TextColor3 = Color3.fromRGB(190, 190, 198)
ExternalAimBtn.Font = Enum.Font.GothamBold
ExternalAimBtn.TextSize = 14
ExternalAimBtn.Active = true
ExternalAimBtn.Draggable = true
ExternalAimBtn.Parent = OverlayGui

local ExtCorner = Instance.new("UICorner")
ExtCorner.CornerRadius = UDim.new(0, 8)
ExtCorner.Parent = ExternalAimBtn

local ExtStroke = Instance.new("UIStroke")
ExtStroke.Color = Color3.fromRGB(95, 95, 105)
ExtStroke.Thickness = 1.8
ExtStroke.Parent = ExternalAimBtn

----------------------------------------------------
-- INVISÍVEL PERMANENTE ATÉ O PLAYER DESLIGAR
----------------------------------------------------
local function deveManterInvisivel()
	return InvisivelPermanenteAtivo or (AutoFarmLixoAtivo and DisfarceVisualLixoAtivo)
end

local function esconderObjetoVisual(obj)
	if not obj or not obj.Parent then return end
	if obj:IsA("BasePart") and obj.Name ~= "HumanoidRootPart" then
		if TransparenciasSalvas[obj] == nil then
			TransparenciasSalvas[obj] = obj.LocalTransparencyModifier
		end
		pcall(function()
			obj.LocalTransparencyModifier = 1
		end)
	elseif obj:IsA("Decal") or obj:IsA("BillboardGui") then
		pcall(function()
			obj.Enabled = false
		end)
	end
end

local function aplicarEstadoInvisivel(esconder)
	local char = LocalPlayer.Character
	if not char then return end

	if esconder then
		for _, obj in ipairs(char:GetDescendants()) do
			esconderObjetoVisual(obj)
		end
	else
		for obj, val in pairs(TransparenciasSalvas) do
			pcall(function()
				if obj and obj.Parent then
					obj.LocalTransparencyModifier = val
				end
			end)
			TransparenciasSalvas[obj] = nil
		end
		for _, obj in ipairs(char:GetDescendants()) do
			if obj:IsA("BasePart") and obj.Name ~= "HumanoidRootPart" then
				pcall(function()
					obj.LocalTransparencyModifier = 0
				end)
			elseif obj:IsA("Decal") or obj:IsA("BillboardGui") then
				pcall(function()
					obj.Enabled = true
				end)
			end
		end
	end
end

local function forcarInvisivelAgora()
	if deveManterInvisivel() then
		aplicarEstadoInvisivel(true)
	end
end

local function conectarCharInvisivel(char)
	if not char then return end
	char.DescendantAdded:Connect(function(desc)
		if deveManterInvisivel() then
			task.wait(0.03)
			esconderObjetoVisual(desc)
		end
	end)
end

if LocalPlayer.Character then
	conectarCharInvisivel(LocalPlayer.Character)
	if deveManterInvisivel() then
		aplicarEstadoInvisivel(true)
	end
end

local function estaFarmRodando(sessionId)
	return AutoFarmLixoAtivo and (not sessionId or FarmSessionId == sessionId)
end

local function esperarFarmSeguro(segundos, sessionId)
	local passado = 0
	while passado < segundos do
		if not estaFarmRodando(sessionId) then
			return false
		end
		forcarInvisivelAgora()
		local passo = math.min(0.06, segundos - passado)
		task.wait(passo)
		passado += passo
	end
	forcarInvisivelAgora()
	return estaFarmRodando(sessionId)
end

----------------------------------------------------
-- VIEW DA VISÃO DE OUTROS JOGADORES
----------------------------------------------------
local function restaurarCameraPropria()
	pcall(function()
		local cam = Workspace.CurrentCamera
		if cam then
			cam.CameraType = Enum.CameraType.Custom
			local char = LocalPlayer.Character
			local hum = char and char:FindFirstChildOfClass("Humanoid")
			if hum then
				cam.CameraSubject = hum
			end
		end
		LocalPlayer.CameraMinZoomDistance = ZoomOriginalMin
		LocalPlayer.CameraMaxZoomDistance = ZoomOriginalMax
	end)
end

local function setViewJogador(ativo)
	ViewAtivo = ativo
	if not ativo then
		restaurarCameraPropria()
		return
	end

	if not JogadorViewSelecionado or not JogadorViewSelecionado.Parent then
		for _, plr in ipairs(Players:GetPlayers()) do
			if plr ~= LocalPlayer then
				JogadorViewSelecionado = plr
				break
			end
		end
	end

	if not JogadorViewSelecionado or JogadorViewSelecionado == LocalPlayer then
		ViewAtivo = false
		restaurarCameraPropria()
		notificar("View", "Nenhum outro jogador disponível.", 3)
		return
	end

	pcall(function()
		local cam = Workspace.CurrentCamera
		if cam then
			cam.CameraType = Enum.CameraType.Scriptable
		end
	end)
end

----------------------------------------------------
-- PROTEÇÃO DE MOVIMENTO / FLY / NOCLIP
----------------------------------------------------
local function restaurarColisaoPersonagem()
	local char = LocalPlayer.Character
	if not char then return end
	for _, part in ipairs(char:GetDescendants()) do
		if part:IsA("BasePart") and part.Name ~= "HumanoidRootPart" then
			part.CanCollide = true
		end
	end
end

local function pararFly()
	if FlyGyroObj then FlyGyroObj:Destroy() FlyGyroObj = nil end
	if FlyVelObj then FlyVelObj:Destroy() FlyVelObj = nil end
	local char = LocalPlayer.Character
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if hum then
		hum.PlatformStand = false
	end
end

function iniciarFly()
	pararFly()
	local char = LocalPlayer.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	if not hrp then return end

	FlyGyroObj = Instance.new("BodyGyro")
	FlyGyroObj.P = 4000
	FlyGyroObj.D = 320
	FlyGyroObj.MaxTorque = Vector3.new(3e5, 3e5, 3e5)
	FlyGyroObj.CFrame = hrp.CFrame
	FlyGyroObj.Parent = hrp

	FlyVelObj = Instance.new("BodyVelocity")
	FlyVelObj.Velocity = Vector3.zero
	FlyVelObj.MaxForce = Vector3.new(3e5, 3e5, 3e5)
	FlyVelObj.Parent = hrp
end

local function teleportarSeguro(targetCFrame, sessionId)
	if sessionId and not estaFarmRodando(sessionId) then
		return false
	end

	forcarInvisivelAgora()

	local char = LocalPlayer.Character
	local hrp = char and char:FindFirstChild("HumanoidRootPart")
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if not hrp then return false end

	if ProtecaoMovimentoAtiva and hum then
		hum.PlatformStand = false
	end

	pcall(function()
		hrp.AssemblyLinearVelocity = Vector3.zero
		hrp.AssemblyAngularVelocity = Vector3.zero
		hrp.CFrame = targetCFrame
	end)

	forcarInvisivelAgora()
	return true
end

----------------------------------------------------
-- ANTI-LAG / MODO PC LEVE
----------------------------------------------------
local function aplicarTirarLag()
	AntiLagAtivo = true
	pcall(function()
		Lighting.GlobalShadows = false
		Lighting.EnvironmentSpecularScale = 0
		Lighting.EnvironmentDiffuseScale = 0
		for _, v in ipairs(Lighting:GetChildren()) do
			if v:IsA("PostEffect") or v:IsA("Atmosphere") then
				v.Enabled = false
			end
		end
	end)

	task.spawn(function()
		local desc = obterDescendantsOtimizado()
		for i = 1, #desc do
			local obj = desc[i]
			if obj:IsA("BasePart") then
				pcall(function()
					obj.Material = Enum.Material.SmoothPlastic
					obj.Reflectance = 0
					obj.CastShadow = false
				end)
			elseif obj:IsA("Decal") or obj:IsA("Texture") or obj:IsA("ParticleEmitter") or obj:IsA("Trail") then
				pcall(function()
					obj.Enabled = false
				end)
			end
			if i % 600 == 0 then
				task.wait()
			end
		end
	end)
end

----------------------------------------------------
-- SPAWN DO TIME + FORÇAR TEAM & CARGO
----------------------------------------------------
local function irParaSpawnDoTeam(targetTeam)
	if not targetTeam then
		return false, "Nenhum Team selecionado."
	end

	local nomeTeamLower = targetTeam.Name:lower()

	for _, obj in ipairs(obterDescendantsOtimizado()) do
		if obj:IsA("SpawnLocation") then
			local mesmaCor = (obj.TeamColor == targetTeam.TeamColor and not obj.Neutral)
			local mesmoNome = obj.Name:lower():find(nomeTeamLower, 1, true)
			if mesmaCor or mesmoNome then
				if teleportarSeguro(obj.CFrame + Vector3.new(0, 3.2, 0), nil) then
					return true, "Spawn do team (" .. obj.Name .. ")"
				end
			end
		end
	end

	return false, "Esse time não tem spawn próprio. TP cancelado."
end

local function forcarTrocaDeTeam(targetTeam)
	if not targetTeam then return end
	pcall(function()
		LocalPlayer.Team = targetTeam
		LocalPlayer.TeamColor = targetTeam.TeamColor
	end)
end

local function forcarTrocaDeCargo(nomeCargo)
	if not nomeCargo or nomeCargo == "" then return end
	pcall(function()
		if LocalPlayer:GetAttribute("Cargo") ~= nil then
			LocalPlayer:SetAttribute("Cargo", nomeCargo)
		end
	end)
end

LocalPlayer.CharacterAdded:Connect(function(char)
	table.clear(TransparenciasSalvas)
	conectarCharInvisivel(char)
	char:WaitForChild("HumanoidRootPart", 5)

	if deveManterInvisivel() then
		task.wait(0.15)
		aplicarEstadoInvisivel(true)
	end

	if not ViewAtivo then
		task.wait(0.25)
		restaurarCameraPropria()
	end

	if FlyAtivo then
		task.wait(0.45)
		iniciarFly()
	end
end)

----------------------------------------------------
-- AUTO FARM LIXO POR TP + PROMPT NO CAMINHÃO
----------------------------------------------------
local function obterPosicaoAlvo(obj, prompt)
	if prompt and prompt.Parent then
		local ok, cf = pcall(function() return prompt.Parent:GetPivot() end)
		if ok and cf then return cf.Position end
	end
	if obj and (obj:IsA("BasePart") or obj:IsA("Model")) then
		local ok, cf = pcall(function() return obj:GetPivot() end)
		if ok and cf then return cf.Position end
	end
	return nil
end

local function ehCaminhaoDeLixo(obj)
	if not obj then return false end
	local n = string.lower(tostring(obj.Name or ""))
	return string.find(n, "caminhao de lixo", 1, true) ~= nil
		or string.find(n, "caminhão de lixo", 1, true) ~= nil
		or (string.find(n, "caminhao", 1, true) ~= nil and string.find(n, "lixo", 1, true) ~= nil)
		or (string.find(n, "caminhão", 1, true) ~= nil and string.find(n, "lixo", 1, true) ~= nil)
end

local function ehPromptDeLixoCaminhao(prompt)
	if not prompt or not prompt:IsA("ProximityPrompt") then return false end
	local n = string.lower(tostring(prompt.Name or ""))
	local act = string.lower(tostring(prompt.ActionText or ""))
	local objTxt = string.lower(tostring(prompt.ObjectText or ""))
	return string.find(n, "lixo", 1, true) ~= nil
		or string.find(act, "lixo", 1, true) ~= nil
		or string.find(objTxt, "lixo", 1, true) ~= nil
end

local function ehObjetoLixoColeta(obj, prompt)
	if not obj or not obj.Parent then return false end
	local atual = prompt and prompt.Parent
	while atual and atual ~= Workspace do
		if ehCaminhaoDeLixo(atual) then
			return false
		end
		if atual.Name == "LixoModel" or atual.Name == "Lixo" or atual.Name == "Lixeira" then
			return true
		end
		atual = atual.Parent
	end

	local n = string.lower(tostring(obj.Name or ""))
	if string.find(n, "lixo", 1, true) or string.find(n, "trash", 1, true) or string.find(n, "saco", 1, true) then
		return true
	end
	return false
end

local function encontrarPromptCaminhaoLixo()
	local caminhao = nil
	for _, obj in ipairs(obterDescendantsOtimizado()) do
		if ehCaminhaoDeLixo(obj) and (obj:IsA("Model") or obj:IsA("BasePart")) then
			caminhao = obj
			break
		end
	end

	if not caminhao then return nil, nil end

	for _, desc in ipairs(caminhao:GetDescendants()) do
		if desc:IsA("ProximityPrompt") and desc.Enabled and ehPromptDeLixoCaminhao(desc) then
			return caminhao, desc
		end
	end

	for _, desc in ipairs(caminhao:GetDescendants()) do
		if desc:IsA("ProximityPrompt") and desc.Enabled then
			return caminhao, desc
		end
	end

	return caminhao, nil
end

local function dispararPromptOuClickAlvo(obj, prompt)
	forcarInvisivelAgora()
	if prompt and prompt.Parent and prompt.Enabled then
		pcall(function()
			prompt.HoldDuration = 0
			prompt.RequiresLineOfSight = false
			if prompt.MaxActivationDistance < 24 then
				prompt.MaxActivationDistance = 24
			end
			if typeof(fireproximityprompt) == "function" then
				fireproximityprompt(prompt)
			end
		end)
		forcarInvisivelAgora()
		return true
	end

	local click = obj and obj:FindFirstChildWhichIsA("ClickDetector", true)
	if click and typeof(fireclickdetector) == "function" then
		pcall(function()
			fireclickdetector(click)
		end)
		forcarInvisivelAgora()
		return true
	end
	return false
end

local ToggleFarmRayfield = nil

local function pararAutoFarmCompletamente(motivo)
	AutoFarmLixoAtivo = false
	FarmSessionId += 1
	PromptAlvoFarm = nil

	if not InvisivelPermanenteAtivo then
		aplicarEstadoInvisivel(false)
	else
		forcarInvisivelAgora()
	end

	if ToggleFarmRayfield then
		pcall(function()
			ToggleFarmRayfield:Set(false)
		end)
	end
	if motivo then
		notificar("Auto Farm Lixo", motivo, 3.5)
	end
end

local function descarregarNoCaminhaoPorTp(sessionId)
	if not estaFarmRodando(sessionId) then return false end

	local caminhao, promptCam = encontrarPromptCaminhaoLixo()
	if not caminhao then
		pararAutoFarmCompletamente("Sem caminhão no mapa! Auto Farm pausado.")
		return false
	end

	local tentativas = 0
	while estaFarmRodando(sessionId) and tentativas < 15 do
		tentativas += 1
		forcarInvisivelAgora()
		caminhao, promptCam = encontrarPromptCaminhaoLixo()
		if not caminhao then
			pararAutoFarmCompletamente("Caminhão não está mais no mapa! Auto Farm pausado.")
			return false
		end

		local posDestino = promptCam and obterPosicaoAlvo(promptCam.Parent, promptCam) or obterPosicaoAlvo(caminhao, nil)
		if not posDestino then break end

		teleportarSeguro(CFrame.new(posDestino + Vector3.new(0, 2.5, 0)), sessionId)
		if not estaFarmRodando(sessionId) then return false end

		if promptCam and promptCam.Parent and promptCam.Enabled then
			PromptAlvoFarm = promptCam
			dispararPromptOuClickAlvo(promptCam.Parent, promptCam)
			if not esperarFarmSeguro(0.35, sessionId) then return false end
			if not promptCam.Enabled then
				break
			end
		else
			if not esperarFarmSeguro(0.4, sessionId) then return false end
		end
	end

	PromptAlvoFarm = nil
	LixosColetadosCiclo = 0
	return estaFarmRodando(sessionId)
end

local function iniciarLoopAutoFarmLixo()
	FarmSessionId += 1
	local meuId = FarmSessionId

	task.spawn(function()
		forcarInvisivelAgora()

		while estaFarmRodando(meuId) do
			forcarInvisivelAgora()
			local caminhao = encontrarPromptCaminhaoLixo()
			if not caminhao then
				pararAutoFarmCompletamente("Sem caminhão no mapa! Auto Farm parado.")
				break
			end

			local char = LocalPlayer.Character
			local hrp = char and char:FindFirstChild("HumanoidRootPart")

			if hrp then
				if LixosColetadosCiclo >= META_LIXOS then
					if not descarregarNoCaminhaoPorTp(meuId) then
						break
					end
				else
					local melhorItem = nil
					local menorDist = math.huge

					for _, obj in ipairs(obterDescendantsOtimizado()) do
						if not estaFarmRodando(meuId) then break end
						if obj:IsA("ProximityPrompt") and obj.Enabled then
							local alvo = obj.Parent or obj
							if ehObjetoLixoColeta(alvo, obj) then
								local posLixo = obterPosicaoAlvo(alvo, obj)
								if posLixo then
									local dist = (posLixo - hrp.Position).Magnitude
									if dist < menorDist then
										menorDist = dist
										melhorItem = {alvo = alvo, prompt = obj, pos = posLixo}
									end
								end
							end
						end
					end

					if melhorItem and estaFarmRodando(meuId) then
						PromptAlvoFarm = melhorItem.prompt
						teleportarSeguro(CFrame.new(melhorItem.pos + Vector3.new(0, 2.5, 0)), meuId)
						if not estaFarmRodando(meuId) then
							PromptAlvoFarm = nil
							break
						end

						forcarInvisivelAgora()
						dispararPromptOuClickAlvo(melhorItem.alvo, melhorItem.prompt)
						if not esperarFarmSeguro(0.28, meuId) then
							PromptAlvoFarm = nil
							break
						end

						if not melhorItem.alvo.Parent or not melhorItem.prompt.Parent or not melhorItem.prompt.Enabled then
							LixosColetadosCiclo += 1
							notificar("TP Lixo", tostring(LixosColetadosCiclo) .. "/" .. tostring(META_LIXOS), 1.5)
						end
						PromptAlvoFarm = nil
					else
						if not esperarFarmSeguro(0.5, meuId) then break end
					end
				end
			end

			if not esperarFarmSeguro(0.22, meuId) then
				break
			end
		end

		PromptAlvoFarm = nil
		if not InvisivelPermanenteAtivo then
			aplicarEstadoInvisivel(false)
		else
			forcarInvisivelAgora()
		end
	end)
end

----------------------------------------------------
-- INSTANT PROMPT & CLICKDETECTOR
----------------------------------------------------
local function configurarPromptOuClick(obj)
	if obj:IsA("ProximityPrompt") then
		pcall(function()
			obj.HoldDuration = 0
			obj.RequiresLineOfSight = false
			if obj.MaxActivationDistance < 24 then
				obj.MaxActivationDistance = 24
			end
		end)
	elseif obj:IsA("ClickDetector") then
		pcall(function()
			if obj.MaxActivationDistance < 24 then
				obj.MaxActivationDistance = 24
			end
		end)
	end
end

local function aplicarInstantInteract()
	task.spawn(function()
		local desc = obterDescendantsOtimizado()
		for i = 1, #desc do
			if not InstantInteractAtivo then break end
			configurarPromptOuClick(desc[i])
			if i % 600 == 0 then
				task.wait()
			end
		end
	end)
end

Workspace.DescendantAdded:Connect(function(obj)
	table.insert(CacheDesc, obj)
	if InstantInteractAtivo then
		configurarPromptOuClick(obj)
	end
end)

----------------------------------------------------
-- AIMBOT SEM CONGELAR + VIEW + INVISÍVEL PERMANENTE
----------------------------------------------------
local function obterParteMiraValida(char)
	if not char or not char.Parent then return nil end
	local hum = char:FindFirstChildOfClass("Humanoid")
	if not hum or hum.Health <= 0 then return nil end
	return char:FindFirstChild("Head") or char:FindFirstChild("HumanoidRootPart")
end

local function ehAlvoValidoAimbot(plr, char)
	if not plr or plr == LocalPlayer or not char or not char.Parent then return false end
	local hum = char:FindFirstChildOfClass("Humanoid")
	if not hum or hum.Health <= 0 then return false end
	local meuTime = LocalPlayer.Team
	local timeAlvo = plr.Team
	if meuTime and timeAlvo and meuTime == timeAlvo then
		local nomeTime = string.lower(tostring(meuTime.Name or ""))
		if not string.find(nomeTime, "lobby", 1, true)
			and not string.find(nomeTime, "sem time", 1, true)
			and not string.find(nomeTime, "neutral", 1, true) then
			return false
		end
	end
	return true
end

local function pegarAlvoNoFov(cam)
	if not cam then return nil end
	local melhorParte = nil
	local menorDist = FovTamanho
	local vp = cam.ViewportSize
	local centro = Vector2.new(vp.X * 0.5, vp.Y * 0.5)

	for _, plr in ipairs(Players:GetPlayers()) do
		local char = plr.Character
		if ehAlvoValidoAimbot(plr, char) then
			local parte = obterParteMiraValida(char)
			if parte and parte.Parent then
				local ok, posTela, naTela = pcall(function()
					return cam:WorldToViewportPoint(parte.Position)
				end)
				if ok and posTela and naTela and posTela.Z > 2 then
					local dist = (Vector2.new(posTela.X, posTela.Y) - centro).Magnitude
					if dist <= menorDist then
						menorDist = dist
						melhorParte = parte
					end
				end
			end
		end
	end
	return melhorParte
end

task.spawn(function()
	while true do
		task.wait(0.06)
		pcall(function()
			-- Garante que o invisível nunca suma enquanto estiver ativo
			forcarInvisivelAgora()

			local cam = Workspace.CurrentCamera
			if not cam then return end

			local meuChar = LocalPlayer.Character
			local meuHum = meuChar and meuChar:FindFirstChildOfClass("Humanoid")
			local meuVivo = meuHum and meuHum.Health > 0

			FovCircle.Visible = AimbotAtivo and FovVisivel and (meuVivo == true) and (not ViewAtivo)
			FovCircle.Size = UDim2.new(0, FovTamanho * 2, 0, FovTamanho * 2)

			if ViewAtivo and JogadorViewSelecionado and JogadorViewSelecionado.Parent then
				local charAlvo = JogadorViewSelecionado.Character
				local headAlvo = charAlvo and (charAlvo:FindFirstChild("Head") or charAlvo:FindFirstChild("HumanoidRootPart"))
				if headAlvo and headAlvo:IsA("BasePart") and headAlvo.Parent then
					cam.CameraType = Enum.CameraType.Scriptable
					local frente = headAlvo.CFrame.LookVector
					local origemVisao = headAlvo.Position + Vector3.new(0, 0.45, 0) + (frente * 0.4)
					cam.CFrame = CFrame.lookAt(origemVisao, origemVisao + frente)
				end
				return
			end

			if not meuVivo then return end

			if AutoFarmLixoAtivo and PromptAlvoFarm and PromptAlvoFarm.Parent then
				local posPrompt = obterPosicaoAlvo(PromptAlvoFarm.Parent, PromptAlvoFarm)
				if posPrompt and (posPrompt - cam.CFrame.Position).Magnitude > 1.5 then
					cam.CFrame = CFrame.lookAt(cam.CFrame.Position, posPrompt)
				end
			elseif AimbotAtivo then
				local parteAlvo = pegarAlvoNoFov(cam)
				if parteAlvo and parteAlvo.Parent then
					local posAlvo = parteAlvo.Position
					local posCam = cam.CFrame.Position
					if (posAlvo - posCam).Magnitude > 2.5 then
						local alvoCf = CFrame.lookAt(posCam, posAlvo)
						cam.CFrame = cam.CFrame:Lerp(alvoCf, 0.25)
					end
				end
			end
		end)
	end
end)

----------------------------------------------------
-- ESP ESTÁVEL + CONTADOR DE LIXOS
----------------------------------------------------
local EspCacheJogadores = {}
local MeuLixoCounterGui = nil
local MeuLixoCounterLbl = nil

local function garantirEspJogador(plr)
	if EspCacheJogadores[plr] then
		return EspCacheJogadores[plr]
	end

	local hl = Instance.new("Highlight")
	hl.Name = "WELO_TeamHighlight"
	hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
	hl.Enabled = false
	hl.Parent = OverlayGui

	local boxGui = Instance.new("BillboardGui")
	boxGui.Name = "WELO_GlobalBox"
	boxGui.Size = UDim2.new(4.5, 0, 6.2, 0)
	boxGui.AlwaysOnTop = true
	boxGui.MaxDistance = 600
	boxGui.Enabled = false
	boxGui.Parent = OverlayGui

	local frameBox = Instance.new("Frame")
	frameBox.Name = "BoxFrame"
	frameBox.Size = UDim2.new(1, 0, 1, 0)
	frameBox.BackgroundTransparency = 1
	frameBox.Parent = boxGui

	local strokeBox = Instance.new("UIStroke")
	strokeBox.Name = "BoxStroke"
	strokeBox.Thickness = 2
	strokeBox.Parent = frameBox

	local dados = {hl = hl, boxGui = boxGui, strokeBox = strokeBox}
	EspCacheJogadores[plr] = dados
	return dados
end

Players.PlayerRemoving:Connect(function(plr)
	if JogadorViewSelecionado == plr then
		JogadorViewSelecionado = nil
		if ViewAtivo then
			ViewAtivo = false
			restaurarCameraPropria()
		end
	end

	local dados = EspCacheJogadores[plr]
	if dados then
		pcall(function()
			if dados.hl then dados.hl:Destroy() end
			if dados.boxGui then dados.boxGui:Destroy() end
		end)
		EspCacheJogadores[plr] = nil
	end
end)

local function atualizarESPTeams()
	for plr, dados in pairs(EspCacheJogadores) do
		if not plr.Parent then
			pcall(function()
				if dados.hl then dados.hl:Destroy() end
				if dados.boxGui then dados.boxGui:Destroy() end
			end)
			EspCacheJogadores[plr] = nil
		end
	end

	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer then
			local dados = garantirEspJogador(plr)
			local char = plr.Character
			local hrp = char and char:FindFirstChild("HumanoidRootPart")
			local hum = char and char:FindFirstChildOfClass("Humanoid")

			if EspAtivo and char and hrp and (not hum or hum.Health > 0) then
				local corTeam = plr.TeamColor and plr.TeamColor.Color or Color3.fromRGB(200, 200, 200)
				dados.hl.Adornee = char
				dados.hl.FillColor = corTeam
				dados.hl.FillTransparency = 0.85
				dados.hl.OutlineColor = corTeam
				dados.hl.OutlineTransparency = 0
				dados.hl.Enabled = true

				dados.boxGui.Adornee = hrp
				dados.strokeBox.Color = corTeam
				dados.boxGui.Enabled = true
			else
				dados.hl.Enabled = false
				dados.boxGui.Enabled = false
			end
		end
	end

	local meuChar = LocalPlayer.Character
	local meuHrp = meuChar and meuChar:FindFirstChild("HumanoidRootPart")
	if EspLixoContadorAtivo and meuHrp then
		if not MeuLixoCounterGui or not MeuLixoCounterGui.Parent then
			MeuLixoCounterGui = Instance.new("BillboardGui")
			MeuLixoCounterGui.Name = "WELO_LixoCounterGui"
			MeuLixoCounterGui.Size = UDim2.new(0, 185, 0, 34)
			MeuLixoCounterGui.StudsOffset = Vector3.new(0, 4.2, 0)
			MeuLixoCounterGui.AlwaysOnTop = true
			MeuLixoCounterGui.MaxDistance = 250
			MeuLixoCounterGui.Parent = OverlayGui

			MeuLixoCounterLbl = Instance.new("TextLabel")
			MeuLixoCounterLbl.Size = UDim2.new(1, 0, 1, 0)
			MeuLixoCounterLbl.BackgroundColor3 = Color3.fromRGB(18, 18, 22)
			MeuLixoCounterLbl.BackgroundTransparency = 0.25
			MeuLixoCounterLbl.TextColor3 = Color3.fromRGB(120, 255, 155)
			MeuLixoCounterLbl.Font = Enum.Font.GothamBold
			MeuLixoCounterLbl.TextSize = 13
			MeuLixoCounterLbl.Parent = MeuLixoCounterGui

			local c = Instance.new("UICorner")
			c.CornerRadius = UDim.new(0, 6)
			c.Parent = MeuLixoCounterLbl
		end
		MeuLixoCounterGui.Adornee = meuHrp
		MeuLixoCounterGui.Enabled = true
		if MeuLixoCounterLbl then
			MeuLixoCounterLbl.Text = "Lixos: " .. tostring(LixosColetadosCiclo) .. "/" .. tostring(META_LIXOS)
		end
	elseif MeuLixoCounterGui then
		MeuLixoCounterGui.Enabled = false
	end
end

task.spawn(function()
	while true do
		task.wait(0.2)
		pcall(atualizarESPTeams)
	end
end)

----------------------------------------------------
-- ABAS RAYFIELD
----------------------------------------------------
local TabAutoFarm = Window:CreateTab("Auto Farm", 4483362458)
local TabTeams = Window:CreateTab("Teams", 4483362458)
local TabAimbot = Window:CreateTab("Aimbot", 4483362458)
local TabEsp = Window:CreateTab("ESP", 4483362458)
local TabInteract = Window:CreateTab("Interação", 4483362458)
local TabUniversal = Window:CreateTab("Universal", 4483362458)

local ToggleInstantRayfield = nil

local function sincronizarInstantRayfield(estado)
	if ToggleInstantRayfield then
		pcall(function()
			ToggleInstantRayfield:Set(estado)
		end)
	end
end

ToggleFarmRayfield = TabAutoFarm:CreateToggle({
	Name = "Auto Farm Lixo por TP (25 / Prompt Lixo)",
	CurrentValue = false,
	Callback = function(v)
		if v then
			local caminhao = encontrarPromptCaminhaoLixo()
			if not caminhao then
				AutoFarmLixoAtivo = false
				notificar("Sem Caminhão", "Não há caminhão de lixo no mapa.", 3.5)
				task.defer(function()
					if ToggleFarmRayfield then
						pcall(function() ToggleFarmRayfield:Set(false) end)
					end
				end)
				return
			end

			AutoFarmLixoAtivo = true
			LixosColetadosCiclo = 0
			InstantInteractAtivo = true
			sincronizarInstantRayfield(true)
			aplicarInstantInteract()
			forcarInvisivelAgora()
			iniciarLoopAutoFarmLixo()
			notificar("Auto Farm TP", "Ligado!", 2.5)
		else
			FarmSessionId += 1
			AutoFarmLixoAtivo = false
			PromptAlvoFarm = nil
			if not InvisivelPermanenteAtivo then
				aplicarEstadoInvisivel(false)
			else
				forcarInvisivelAgora()
			end
			notificar("Auto Farm TP", "Desligado.", 2.2)
		end
	end
})

TabAutoFarm:CreateToggle({
	Name = "TP Discreto / Visual Invisível no Lixo",
	CurrentValue = true,
	Callback = function(v)
		DisfarceVisualLixoAtivo = v
		if deveManterInvisivel() then
			aplicarEstadoInvisivel(true)
		else
			aplicarEstadoInvisivel(false)
		end
	end
})

local nomesTeams = {}
local mapaTeams = {}
for _, team in ipairs(TeamsService:GetTeams()) do
	table.insert(nomesTeams, team.Name)
	mapaTeams[team.Name] = team
end
if #nomesTeams == 0 then
	table.insert(nomesTeams, "Sem Team")
end

TabTeams:CreateDropdown({
	Name = "Selecionar Team",
	Options = nomesTeams,
	CurrentOption = {nomesTeams[1]},
	MultipleOptions = false,
	Callback = function(opt)
		local escolhido = type(opt) == "table" and opt[1] or opt
		local teamObj = mapaTeams[escolhido]
		if teamObj then
			TeamSelecionado = teamObj
			forcarTrocaDeTeam(teamObj)
			notificar("Team Selecionado", teamObj.Name, 2.5)
		end
	end
})

local listaCargos = {
	"Recruta", "Soldado", "Cabo", "3º Sargento", "2º Sargento", "1º Sargento",
	"Subtenente", "Aspirante", "2º Tenente", "1º Tenente", "Capitão",
	"Major", "Tenente-Coronel", "Coronel", "General", "Comandante",
	"Delegado", "Investigador", "Agente", "Chefe", "Líder"
}

TabTeams:CreateDropdown({
	Name = "Selecionar Cargo",
	Options = listaCargos,
	CurrentOption = {listaCargos[1]},
	MultipleOptions = false,
	Callback = function(opt)
		local escolhido = type(opt) == "table" and opt[1] or opt
		CargoSelecionado = escolhido
		forcarTrocaDeCargo(escolhido)
		notificar("Cargo Selecionado", tostring(escolhido), 2.5)
	end
})

TabTeams:CreateButton({
	Name = "Forçar Team + Cargo",
	Callback = function()
		if TeamSelecionado then forcarTrocaDeTeam(TeamSelecionado) end
		if CargoSelecionado then forcarTrocaDeCargo(CargoSelecionado) end
		notificar("Teams", "Aplicado.", 2.2)
	end
})

TabTeams:CreateButton({
	Name = "Ir para Spawn do Team",
	Callback = function()
		if not TeamSelecionado then
			notificar("Teams", "Selecione um Team primeiro.", 3)
			return
		end
		local _, msg = irParaSpawnDoTeam(TeamSelecionado)
		notificar("Spawn", msg, 3.2)
	end
})

local ToggleAimRayfield = nil
local ToggleFovRayfield = nil

local function sincronizarAimbotVisual(estado)
	AimbotAtivo = estado
	pcall(function()
		if AimbotAtivo then
			ExternalAimBtn.Text = "AIM: ON"
			ExternalAimBtn.TextColor3 = Color3.fromRGB(100, 255, 140)
			ExtStroke.Color = Color3.fromRGB(100, 255, 140)
			FovVisivel = true
			FovCircle.Visible = true
		else
			FovVisivel = false
			FovCircle.Visible = false
			ExternalAimBtn.Text = "AIM: OFF"
			ExternalAimBtn.TextColor3 = Color3.fromRGB(190, 190, 198)
			ExtStroke.Color = Color3.fromRGB(95, 95, 105)
		end
	end)
	if ToggleAimRayfield then
		pcall(function() ToggleAimRayfield:Set(estado) end)
	end
	if ToggleFovRayfield then
		pcall(function() ToggleFovRayfield:Set(FovVisivel) end)
	end
end

ToggleAimRayfield = TabAimbot:CreateToggle({
	Name = "Aimbot Seguro (Sem Travar)",
	CurrentValue = false,
	Callback = function(v)
		sincronizarAimbotVisual(v)
	end
})

ToggleFovRayfield = TabAimbot:CreateToggle({
	Name = "Mostrar Círculo FOV",
	CurrentValue = false,
	Callback = function(v)
		if v and not AimbotAtivo then
			notificar("Aimbot", "Ligue o Aimbot para mostrar o FOV.", 2.5)
			task.defer(function()
				if ToggleFovRayfield then
					pcall(function() ToggleFovRayfield:Set(false) end)
				end
			end)
			return
		end
		FovVisivel = v
		FovCircle.Visible = AimbotAtivo and FovVisivel
	end
})

TabAimbot:CreateSlider({
	Name = "Tamanho do FOV",
	Range = {80, 800},
	Increment = 10,
	CurrentValue = 260,
	Callback = function(v)
		FovTamanho = v
	end
})

TabAimbot:CreateButton({
	Name = "Definir Tecla do Aimbot",
	Callback = function()
		EsperandoTeclaBind = true
		notificar("Keybind", "Aperte uma tecla para vincular.", 3)
	end
})

ExternalAimBtn.MouseButton1Click:Connect(function()
	sincronizarAimbotVisual(not AimbotAtivo)
end)

UserInputService.InputBegan:Connect(function(input, gameProcessed)
	if EsperandoTeclaBind then
		if input.UserInputType == Enum.UserInputType.Keyboard then
			if input.KeyCode == Enum.KeyCode.Backspace or input.KeyCode == Enum.KeyCode.Delete then
				TeclaBindAimbot = nil
				notificar("Keybind", "Tecla removida.", 2.2)
			else
				TeclaBindAimbot = input.KeyCode
				notificar("Keybind", "Tecla: " .. input.KeyCode.Name, 2.2)
			end
			EsperandoTeclaBind = false
		end
		return
	end

	if not gameProcessed and TeclaBindAimbot and input.UserInputType == Enum.UserInputType.Keyboard then
		if input.KeyCode == TeclaBindAimbot then
			sincronizarAimbotVisual(not AimbotAtivo)
		end
	end
end)

TabEsp:CreateToggle({
	Name = "ESP Global Teams",
	CurrentValue = false,
	Callback = function(v)
		EspAtivo = v
		atualizarESPTeams()
	end
})

TabEsp:CreateToggle({
	Name = "ESP Contador de Lixos",
	CurrentValue = false,
	Callback = function(v)
		EspLixoContadorAtivo = v
		atualizarESPTeams()
	end
})

ToggleInstantRayfield = TabInteract:CreateToggle({
	Name = "Instant Prompt + Botões",
	CurrentValue = false,
	Callback = function(v)
		InstantInteractAtivo = v
		if v then
			aplicarInstantInteract()
		end
	end
})

TabInteract:CreateButton({
	Name = "Ativar Prompts Próximos (24 Studs)",
	Callback = function()
		local char = LocalPlayer.Character
		if not char or not char:FindFirstChild("HumanoidRootPart") then return end
		local pos = char.HumanoidRootPart.Position

		for _, obj in ipairs(obterDescendantsOtimizado()) do
			if obj:IsA("ProximityPrompt") and obj.Enabled then
				local parentPos = obj.Parent and obj.Parent:GetPivot().Position
				if parentPos and (parentPos - pos).Magnitude <= 24 then
					obj.HoldDuration = 0
					pcall(function() fireproximityprompt(obj) end)
				end
			elseif obj:IsA("ClickDetector") then
				local parentPos = obj.Parent and obj.Parent:GetPivot().Position
				if parentPos and (parentPos - pos).Magnitude <= 24 then
					pcall(function() fireclickdetector(obj) end)
				end
			end
		end
	end
})

local function listarNomesJogadores()
	local lista = {}
	for _, plr in ipairs(Players:GetPlayers()) do
		if plr ~= LocalPlayer then
			table.insert(lista, plr.Name)
		end
	end
	if #lista == 0 then
		table.insert(lista, "Nenhum jogador")
	end
	return lista
end

local inicialPlayers = listarNomesJogadores()
if inicialPlayers[1] ~= "Nenhum jogador" then
	JogadorViewSelecionado = Players:FindFirstChild(inicialPlayers[1])
end

local DropdownViewPlayer = TabUniversal:CreateDropdown({
	Name = "Selecionar Jogador (View)",
	Options = inicialPlayers,
	CurrentOption = {inicialPlayers[1]},
	MultipleOptions = false,
	Callback = function(opt)
		local escolhido = type(opt) == "table" and opt[1] or opt
		local plrAlvo = Players:FindFirstChild(escolhido)
		if plrAlvo and plrAlvo ~= LocalPlayer then
			JogadorViewSelecionado = plrAlvo
			notificar("View Jogador", "Alvo: " .. plrAlvo.Name, 2.2)
		end
	end
})

local function atualizarListaDropdownView()
	local novosNomes = listarNomesJogadores()
	pcall(function()
		DropdownViewPlayer:Refresh(novosNomes, true)
	end)
end

Players.PlayerAdded:Connect(function()
	task.wait(0.3)
	atualizarListaDropdownView()
end)

Players.PlayerRemoving:Connect(function()
	task.wait(0.3)
	atualizarListaDropdownView()
end)

TabUniversal:CreateButton({
	Name = "Atualizar Lista de Jogadores (View)",
	Callback = function()
		atualizarListaDropdownView()
		notificar("View", "Lista atualizada.", 2)
	end
})

TabUniversal:CreateToggle({
	Name = "View Visão do Jogador",
	CurrentValue = false,
	Callback = function(v)
		setViewJogador(v)
		if ViewAtivo and JogadorViewSelecionado then
			notificar("View", "Vendo: " .. JogadorViewSelecionado.Name, 2.5)
		elseif not v then
			notificar("View", "Câmera normal restaurada.", 2.2)
		end
	end
})

TabUniversal:CreateToggle({
	Name = "Modo Invisível (Fica Até Desligar)",
	CurrentValue = false,
	Callback = function(v)
		InvisivelPermanenteAtivo = v
		if deveManterInvisivel() then
			aplicarEstadoInvisivel(true)
			notificar("Invisível", "Ativado! Só volta ao normal quando você desligar.", 2.8)
		else
			aplicarEstadoInvisivel(false)
			notificar("Invisível", "Desligado! Aparência restaurada.", 2.2)
		end
	end
})

TabUniversal:CreateToggle({
	Name = "Fly (Voar)",
	CurrentValue = false,
	Callback = function(v)
		FlyAtivo = v
		if v then iniciarFly() else pararFly() end
	end
})

TabUniversal:CreateSlider({
	Name = "Velocidade do Fly",
	Range = {16, 220},
	Increment = 5,
	CurrentValue = 80,
	Callback = function(v)
		FlyVelocidade = v
	end
})

TabUniversal:CreateToggle({
	Name = "Noclip",
	CurrentValue = false,
	Callback = function(v)
		NoclipAtivo = v
		if not v then restaurarColisaoPersonagem() end
	end
})

TabUniversal:CreateToggle({
	Name = "Anti-Gatilho Movimento",
	CurrentValue = true,
	Callback = function(v)
		ProtecaoMovimentoAtiva = v
	end
})

TabUniversal:CreateButton({
	Name = "Modo Leve PC (Tirar Lag)",
	Callback = function()
		aplicarTirarLag()
		notificar("Modo Leve", "Gráficos leves aplicados.", 3)
	end
})

atualizarESPTeams()
notificar("Welo Hub RP Brasil V11", "Auto Farm e Invisível fixo carregados!", 3)
