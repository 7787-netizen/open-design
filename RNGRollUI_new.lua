local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui", 10)
if not playerGui then return end

local remoteFolder = ReplicatedStorage:WaitForChild("LeaderstatsRemotes", 10)
if not remoteFolder then return end

local rollPetRemote = remoteFolder:WaitForChild("RollPet")
local getRollDataRemote = remoteFolder:WaitForChild("GetRollData")

local rollData = getRollDataRemote:InvokeServer()
local ROLL_COST = rollData.RollCost
local PETS = rollData.Pets
local RARITY_ORDER = rollData.RarityOrder

local RARITY_COLORS = {
	Common    = Color3.fromRGB(180, 180, 180),
	Rare      = Color3.fromRGB(80, 140, 255),
	Epic      = Color3.fromRGB(180, 80, 255),
	Legendary = Color3.fromRGB(255, 200, 50),
	Mythic    = Color3.fromRGB(255, 60, 60),
}

local screenGui = Instance.new("ScreenGui")
screenGui.Name = "RNGRollGui"
screenGui.ResetOnSpawn = false
screenGui.Parent = playerGui

-- Sounds (using common Roblox asset IDs)
local tickSound = Instance.new("Sound")
tickSound.SoundId = "rbxassetid://6895079853"
tickSound.Volume = 0.5
tickSound.Parent = screenGui

local winSound = Instance.new("Sound")
winSound.SoundId = "rbxassetid://2865227271"
winSound.Volume = 0.8
winSound.Parent = screenGui

local tensionSound = Instance.new("Sound")
tensionSound.SoundId = "rbxassetid://8918237951" -- Whoosh/Sweep
tensionSound.Volume = 0.4
tensionSound.Parent = screenGui

local snapSound = Instance.new("Sound")
snapSound.SoundId = "rbxassetid://131238466" -- Thud/Click
snapSound.Volume = 0.7
snapSound.Parent = screenGui

-- Clean UI Toggle Button
local rollButton = Instance.new("TextButton")
rollButton.Name = "RollToggle"
rollButton.Size = UDim2.new(0, 160, 0, 50)
rollButton.Position = UDim2.new(0.02, 0, 0.02, 0)
rollButton.BackgroundColor3 = Color3.fromRGB(30, 180, 80)
rollButton.Font = Enum.Font.GothamBold
rollButton.Text = "ROLL EGG\n" .. ROLL_COST .. " Aura"
rollButton.TextColor3 = Color3.new(1, 1, 1)
rollButton.TextScaled = true
rollButton.Parent = screenGui
local rollCorner = Instance.new("UICorner")
rollCorner.CornerRadius = UDim.new(0, 12)
rollCorner.Parent = rollButton

-- Vertical Spinner Panel
local rollPanel = Instance.new("Frame")
rollPanel.Size = UDim2.fromScale(0.4, 0.6)
rollPanel.Position = UDim2.fromScale(0.5, 0.5)
rollPanel.AnchorPoint = Vector2.new(0.5, 0.5)
rollPanel.BackgroundColor3 = Color3.fromRGB(20, 25, 35)
rollPanel.Visible = false
rollPanel.Parent = screenGui
Instance.new("UICorner", rollPanel).CornerRadius = UDim.new(0, 16)
local panelStroke = Instance.new("UIStroke", rollPanel)
panelStroke.Color = Color3.fromRGB(255, 200, 50)
panelStroke.Thickness = 3

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 40)
title.BackgroundTransparency = 1
title.Font = Enum.Font.GothamBold
title.Text = "SPINNING..."
title.TextColor3 = Color3.new(1, 1, 1)
title.TextScaled = true
title.Parent = rollPanel

local wheelContainer = Instance.new("Frame")
wheelContainer.Size = UDim2.fromScale(0.8, 0.6)
wheelContainer.Position = UDim2.fromScale(0.1, 0.2)
wheelContainer.BackgroundColor3 = Color3.fromRGB(15, 20, 25)
wheelContainer.ClipsDescendants = true
wheelContainer.Parent = rollPanel
Instance.new("UICorner", wheelContainer).CornerRadius = UDim.new(0, 8)
Instance.new("UIStroke", wheelContainer).Color = Color3.fromRGB(100, 100, 100)
Instance.new("UIStroke", wheelContainer).Thickness = 2

local strip = Instance.new("Frame")
strip.Size = UDim2.fromScale(1, 10)
strip.BackgroundTransparency = 1
strip.Parent = wheelContainer

local listLayout = Instance.new("UIListLayout")
listLayout.SortOrder = Enum.SortOrder.LayoutOrder
listLayout.Padding = UDim.new(0, 10)
listLayout.Parent = strip

-- Casino style selection box
local centerSelection = Instance.new("Frame")
centerSelection.Size = UDim2.new(1, 10, 0, 110)
centerSelection.Position = UDim2.fromScale(0.5, 0.5)
centerSelection.AnchorPoint = Vector2.new(0.5, 0.5)
centerSelection.BackgroundTransparency = 1
centerSelection.ZIndex = 10
centerSelection.Parent = wheelContainer
Instance.new("UICorner", centerSelection).CornerRadius = UDim.new(0, 10)
local selStroke = Instance.new("UIStroke", centerSelection)
selStroke.Color = Color3.fromRGB(255, 255, 255)
selStroke.Thickness = 4
selStroke.Transparency = 0.2

local resultLabel = Instance.new("TextLabel")
resultLabel.Size = UDim2.new(1, 0, 0, 40)
resultLabel.Position = UDim2.fromScale(0, 0.85)
resultLabel.BackgroundTransparency = 1
resultLabel.Font = Enum.Font.GothamBold
resultLabel.Text = ""
resultLabel.TextColor3 = Color3.new(1, 1, 1)
resultLabel.TextScaled = true
resultLabel.Parent = rollPanel

local isRolling = false

local function createPetCard(petName, rarity, layoutOrder)
	local petConfig = PETS[petName] or {DisplayName = petName, Color = {255, 255, 255}}
	local rColor = RARITY_COLORS[rarity] or Color3.new(1, 1, 1)
	
	local card = Instance.new("Frame")
	card.Size = UDim2.new(1, 0, 0, 100)
	card.BackgroundColor3 = Color3.fromRGB(30, 35, 45)
	card.LayoutOrder = layoutOrder
	Instance.new("UICorner", card).CornerRadius = UDim.new(0, 10)
	local stroke = Instance.new("UIStroke", card)
	stroke.Color = rColor
	stroke.Thickness = 3
	
	-- Gradient to make it look premium
	local grad = Instance.new("UIGradient")
	grad.Color = ColorSequence.new(Color3.new(1,1,1), Color3.new(0.6,0.6,0.6))
	grad.Rotation = 90
	grad.Parent = card
	
	local nameLabel = Instance.new("TextLabel")
	nameLabel.Size = UDim2.new(1, 0, 0, 30)
	nameLabel.Position = UDim2.fromScale(0, 0.7)
	nameLabel.BackgroundTransparency = 1
	nameLabel.Text = petConfig.DisplayName or petName
	nameLabel.Font = Enum.Font.GothamBold
	nameLabel.TextColor3 = rColor
	nameLabel.TextScaled = true
	nameLabel.Parent = card
	
	local petColor = Color3.fromRGB(petConfig.Color[1], petConfig.Color[2], petConfig.Color[3])
	local icon = Instance.new("Frame")
	icon.Size = UDim2.fromOffset(50, 50)
	icon.Position = UDim2.fromScale(0.5, 0.3)
	icon.AnchorPoint = Vector2.new(0.5, 0)
	icon.BackgroundColor3 = petColor
	Instance.new("UICorner", icon).CornerRadius = UDim.new(1, 0)
	icon.Parent = card
	
	return card
end

local function getRandomPetOfRarity(rarity)
	local possible = {}
	for name, data in pairs(PETS) do
		if data.Rarity == rarity then
			table.insert(possible, name)
		end
	end
	if #possible > 0 then
		return possible[math.random(1, #possible)]
	end
	return "Doge"
end

local function startRoll()
	if isRolling then return end
	isRolling = true
	rollPanel.Visible = true
	resultLabel.Text = ""
	title.Text = "SPINNING..."
	panelStroke.Color = Color3.fromRGB(255, 200, 50)
	selStroke.Color = Color3.new(1, 1, 1)
	
	for _, c in strip:GetChildren() do
		if c:IsA("Frame") then c:Destroy() end
	end
	
	rollButton.BackgroundColor3 = Color3.fromRGB(80, 80, 80)
	rollButton.Text = "SPINNING..."
	tensionSound:Play()
	rollPetRemote:FireServer()
end

rollButton.MouseButton1Click:Connect(startRoll)

rollPetRemote.OnClientEvent:Connect(function(winningPetName, winningRarity, wasNew, petConfig)
	if winningPetName == "ERROR" then
		isRolling = false
		rollPanel.Visible = false
		rollButton.BackgroundColor3 = Color3.fromRGB(30, 180, 80)
		rollButton.Text = "ROLL EGG\n" .. ROLL_COST .. " Aura"
		return
	end

	local numCards = 35
	
	-- Balanced tease logic: Don't make it purely obvious.
	local function getTeaseRarity()
		local roll = math.random(1, 100)
		if roll <= 45 then return "Common"
		elseif roll <= 75 then return "Rare"
		elseif roll <= 90 then return "Epic"
		elseif roll <= 98 then return "Legendary"
		else return "Mythic" end
	end

	-- Build the spinning sequence
	for i = 1, numCards - 2 do
		local r = getTeaseRarity()
		local card = createPetCard(getRandomPetOfRarity(r), r, i)
		card.Parent = strip
	end
	
	-- Rigged "miss" card right before the winning card (40% chance to be something good to tease)
	local missRarity1 = "Rare"
	if math.random() > 0.6 then
		if winningRarity == "Mythic" or winningRarity == "Legendary" then missRarity1 = "Epic" 
		else missRarity1 = (math.random() > 0.5) and "Mythic" or "Legendary" end
	end
	local cardBefore = createPetCard(getRandomPetOfRarity(missRarity1), missRarity1, numCards - 1)
	cardBefore.Parent = strip
	
	-- The actual winning card
	local winningCard = createPetCard(winningPetName, winningRarity, numCards)
	winningCard.Parent = strip
	
	-- Rigged "miss" card right after the winning card
	local missRarity2 = "Common"
	if math.random() > 0.6 then
		if winningRarity == "Mythic" or winningRarity == "Legendary" then missRarity2 = "Rare" 
		else missRarity2 = (math.random() > 0.5) and "Mythic" or "Legendary" end
	end
	local cardAfter = createPetCard(getRandomPetOfRarity(missRarity2), missRarity2, numCards + 1)
	cardAfter.Parent = strip
	
	-- Trailing filler cards
	for i = numCards + 2, numCards + 4 do
		local r = getTeaseRarity()
		local card = createPetCard(getRandomPetOfRarity(r), r, i)
		card.Parent = strip
	end
	
	strip.Position = UDim2.fromScale(0, 0)
	
	local cardHeight = 110
	local targetYOffset = -((numCards - 1) * cardHeight) + (wheelContainer.AbsoluteSize.Y / 2) - 50
	
	-- Offset so it stops exactly between the winning card and the adjacent one
	local teaseOffset = 0
	if missRarity1 == "Mythic" or missRarity1 == "Legendary" then
		teaseOffset = 45 -- lands high, almost on the top card
	elseif missRarity2 == "Mythic" or missRarity2 == "Legendary" then
		teaseOffset = -45 -- lands low, almost on the bottom card
	else
		teaseOffset = (math.random() > 0.5) and 40 or -40
	end
	
	local initialTarget = targetYOffset + teaseOffset
	
	local tweenDuration = 4
	local tweenInfo = TweenInfo.new(tweenDuration, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
	local tween = TweenService:Create(strip, tweenInfo, {
		Position = UDim2.new(0, 0, 0, initialTarget)
	})
	
	-- Casino lights & sound ticking
	local tickConnection
	local lastY = 0
	tickConnection = RunService.RenderStepped:Connect(function()
		local currentY = math.abs(strip.Position.Y.Offset)
		if math.abs(currentY - lastY) > cardHeight then
			tickSound:Play()
			lastY = currentY
			
			-- Flashing selection box
			selStroke.Color = Color3.fromRGB(math.random(150,255), math.random(150,255), math.random(150,255))
		end
	end)
	
	tween:Play()
	tween.Completed:Wait()
	
	tickConnection:Disconnect()
	
	-- The Suspense Snap: If it landed off-center, fall into place!
	if teaseOffset ~= 0 then
		task.wait(0.7) -- Dramatic pause
		snapSound:Play()
		local snapTween = TweenService:Create(strip, TweenInfo.new(0.3, Enum.EasingStyle.Bounce, Enum.EasingDirection.Out), {
			Position = UDim2.new(0, 0, 0, targetYOffset)
		})
		snapTween:Play()
		snapTween.Completed:Wait()
	end
	
	winSound:Play()
	
	-- Flash effects when landing
	local winColor = RARITY_COLORS[winningRarity] or Color3.new(1, 1, 1)
	selStroke.Color = winColor
	panelStroke.Color = winColor
	
	title.Text = "HATCHED!"
	resultLabel.TextColor3 = winColor
	resultLabel.Text = string.upper(winningRarity) .. " " .. (petConfig.DisplayName or winningPetName) .. "!"
	
	-- Pulse effect
	for i = 1, 3 do
		selStroke.Thickness = 8
		panelStroke.Thickness = 6
		task.wait(0.1)
		selStroke.Thickness = 4
		panelStroke.Thickness = 3
		task.wait(0.1)
	end
	
	task.wait(1.5)
	isRolling = false
	rollPanel.Visible = false
	rollButton.BackgroundColor3 = Color3.fromRGB(30, 180, 80)
	rollButton.Text = "ROLL EGG\n" .. ROLL_COST .. " Aura"
end)

local function getCurrentAura()
	local leaderstats = player:FindFirstChild("leaderstats")
	if not leaderstats then return 0 end
	local aura = leaderstats:FindFirstChild("Aura")
	return aura and aura.Value or 0
end

task.spawn(function()
	local leaderstats = player:WaitForChild("leaderstats", 10)
	if not leaderstats then return end
	local aura = leaderstats:FindFirstChild("Aura")
	if aura then
		aura.Changed:Connect(function()
			if not isRolling then
				if getCurrentAura() < ROLL_COST then
					rollButton.BackgroundColor3 = Color3.fromRGB(150, 30, 30)
				else
					rollButton.BackgroundColor3 = Color3.fromRGB(30, 180, 80)
				end
			end
		end)
	end
end)
