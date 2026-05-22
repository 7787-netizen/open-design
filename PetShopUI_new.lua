local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local HttpService = game:GetService("HttpService")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui", 10)
if not playerGui then return end

local remoteFolder = ReplicatedStorage:WaitForChild("LeaderstatsRemotes", 10)
if not remoteFolder then return end

local equipPetRemote = remoteFolder:WaitForChild("EquipPet", 10)
local unequipPetRemote = remoteFolder:WaitForChild("UnequipPet", 10)
local getPetDataRemote = remoteFolder:WaitForChild("GetPetData", 10)
local getLuckDataRemote = remoteFolder:WaitForChild("GetLuckData", 10)

local petData = getPetDataRemote:InvokeServer()

local rarityOrder = {
	Mythic = 1,
	Legendary = 2,
	Epic = 3,
	Rare = 4,
	Common = 5,
}

local rarityColors = {
	Common = Color3.fromRGB(180, 180, 180),
	Rare = Color3.fromRGB(80, 140, 255),
	Epic = Color3.fromRGB(180, 80, 255),
	Legendary = Color3.fromRGB(255, 200, 50),
	Mythic = Color3.fromRGB(255, 60, 60),
}

local screenGui = script.Parent
if not screenGui:IsA("ScreenGui") then
	local existingGui = playerGui:FindFirstChild("PetShopGui")
	if existingGui and existingGui:IsA("ScreenGui") then
		screenGui = existingGui
	else
		screenGui = Instance.new("ScreenGui")
		screenGui.Name = "PetShopGui"
		screenGui.Parent = playerGui
	end
end
screenGui.Name = "PetShopGui"
screenGui.ResetOnSpawn = false
screenGui.DisplayOrder = 25

-- Inventory toggle button
local toggleButton = Instance.new("TextButton")
toggleButton.Name = "ShopToggle"
toggleButton.Size = UDim2.new(0, 160, 0, 50)
toggleButton.Position = UDim2.new(0.98, 0, 0.02, 0)
toggleButton.AnchorPoint = Vector2.new(1, 0)
toggleButton.BackgroundColor3 = Color3.fromRGB(30, 120, 180)
toggleButton.Font = Enum.Font.GothamBold
toggleButton.Text = "PETS"
toggleButton.TextColor3 = Color3.new(1, 1, 1)
toggleButton.TextScaled = true
toggleButton.Parent = screenGui
Instance.new("UICorner", toggleButton).CornerRadius = UDim.new(0, 12)

-- Main inventory frame
local shopFrame = Instance.new("Frame")
shopFrame.Name = "ShopFrame"
shopFrame.Size = UDim2.new(0.6, 0, 0.7, 0)
shopFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
shopFrame.AnchorPoint = Vector2.new(0.5, 0.5)
shopFrame.BackgroundColor3 = Color3.fromRGB(20, 25, 35)
shopFrame.Visible = false
shopFrame.Parent = screenGui
Instance.new("UICorner", shopFrame).CornerRadius = UDim.new(0, 16)
local stroke = Instance.new("UIStroke", shopFrame)
stroke.Color = Color3.new(1, 1, 1)
stroke.Thickness = 2
stroke.Transparency = 0.5

local titleBar = Instance.new("Frame")
titleBar.Size = UDim2.new(1, 0, 0, 50)
titleBar.BackgroundColor3 = Color3.fromRGB(30, 35, 45)
titleBar.Parent = shopFrame
Instance.new("UICorner", titleBar).CornerRadius = UDim.new(0, 16)

local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(1, -20, 1, 0)
titleLabel.Position = UDim2.fromOffset(20, 0)
titleLabel.BackgroundTransparency = 1
titleLabel.Font = Enum.Font.GothamBold
titleLabel.Text = "PET INVENTORY"
titleLabel.TextColor3 = Color3.new(1, 1, 1)
titleLabel.TextScaled = true
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.Parent = titleBar

local countDisplay = Instance.new("TextLabel")
countDisplay.Size = UDim2.new(0, 100, 0, 30)
countDisplay.Position = UDim2.new(1, -150, 0, 10)
countDisplay.BackgroundColor3 = Color3.fromRGB(40, 45, 55)
countDisplay.Font = Enum.Font.GothamBold
countDisplay.Text = "0 / 10"
countDisplay.TextColor3 = Color3.new(1, 1, 1)
countDisplay.Parent = titleBar
Instance.new("UICorner", countDisplay).CornerRadius = UDim.new(0, 8)

local closeButton = Instance.new("TextButton")
closeButton.Size = UDim2.fromOffset(30, 30)
closeButton.Position = UDim2.new(1, -40, 0, 10)
closeButton.BackgroundColor3 = Color3.fromRGB(200, 50, 50)
closeButton.Font = Enum.Font.GothamBold
closeButton.Text = "X"
closeButton.TextColor3 = Color3.new(1, 1, 1)
closeButton.Parent = titleBar
Instance.new("UICorner", closeButton).CornerRadius = UDim.new(0, 8)

local scrollFrame = Instance.new("ScrollingFrame")
scrollFrame.Size = UDim2.new(1, -20, 1, -70)
scrollFrame.Position = UDim2.new(0, 10, 0, 60)
scrollFrame.BackgroundTransparency = 1
scrollFrame.ScrollBarThickness = 5
scrollFrame.Parent = shopFrame

local gridLayout = Instance.new("UIGridLayout")
gridLayout.CellSize = UDim2.new(0, 150, 0, 180)
gridLayout.CellPadding = UDim2.new(0, 10, 0, 10)
gridLayout.SortOrder = Enum.SortOrder.LayoutOrder
gridLayout.Parent = scrollFrame

local function getPetInventory()
	local leaderstats = player:FindFirstChild("leaderstats")
	if not leaderstats then return {} end
	local petInventory = leaderstats:FindFirstChild("PetInventory")
	if not petInventory then return {} end
	local s, decoded = pcall(function() return HttpService:JSONDecode(petInventory.Value) end)
	if not s or typeof(decoded) ~= "table" then return {} end
	return decoded
end

local function getEquippedPet()
	local leaderstats = player:FindFirstChild("leaderstats")
	if not leaderstats then return "None" end
	local equipped = leaderstats:FindFirstChild("EquippedPet")
	return equipped and equipped.Value or "None"
end

local function buildPetCards()
	for _, child in scrollFrame:GetChildren() do
		if child:IsA("GuiObject") then child:Destroy() end
	end

	local inventory = getPetInventory()
	local equippedPet = getEquippedPet()
	countDisplay.Text = #inventory .. " / 10"

	local petCounts = {}
	for _, petName in inventory do
		petCounts[petName] = (petCounts[petName] or 0) + 1
	end

	local sortedPets = {}
	for petName, count in petCounts do
		local config = petData[petName] or {Rarity = "Common", DisplayName = petName}
		table.insert(sortedPets, {name = petName, count = count, rarity = config.Rarity, config = config})
	end

	table.sort(sortedPets, function(a, b)
		local oA = rarityOrder[a.rarity] or 99
		local oB = rarityOrder[b.rarity] or 99
		if oA ~= oB then return oA < oB end
		return a.name < b.name
	end)

	for order, pet in ipairs(sortedPets) do
		local isEquipped = (equippedPet == pet.name)
		local rColor = rarityColors[pet.rarity] or Color3.fromRGB(180, 180, 180)
		
		local card = Instance.new("TextButton")
		card.Size = UDim2.new(1, 0, 1, 0)
		card.BackgroundColor3 = isEquipped and Color3.fromRGB(30, 50, 40) or Color3.fromRGB(25, 30, 40)
		card.Text = ""
		card.LayoutOrder = order
		card.Parent = scrollFrame
		Instance.new("UICorner", card).CornerRadius = UDim.new(0, 12)
		local cardStroke = Instance.new("UIStroke", card)
		cardStroke.Color = isEquipped and Color3.fromRGB(80, 200, 80) or rColor
		cardStroke.Thickness = isEquipped and 3 or 2
		
		local petColor = Color3.fromRGB(150, 150, 150)
		if pet.config and pet.config.Color then
			petColor = Color3.fromRGB(pet.config.Color[1], pet.config.Color[2], pet.config.Color[3])
		end
		
		local icon = Instance.new("Frame")
		icon.Size = UDim2.fromOffset(80, 80)
		icon.Position = UDim2.fromScale(0.5, 0.4)
		icon.AnchorPoint = Vector2.new(0.5, 0.5)
		icon.BackgroundColor3 = petColor
		icon.Parent = card
		Instance.new("UICorner", icon).CornerRadius = UDim.new(1, 0)
		
		local nameLabel = Instance.new("TextLabel")
		nameLabel.Size = UDim2.new(1, 0, 0, 25)
		nameLabel.Position = UDim2.fromScale(0, 0.7)
		nameLabel.BackgroundTransparency = 1
		nameLabel.Font = Enum.Font.GothamBold
		nameLabel.Text = pet.config.DisplayName or pet.name
		nameLabel.TextColor3 = Color3.new(1, 1, 1)
		nameLabel.TextScaled = true
		nameLabel.Parent = card

		local qtyLabel = Instance.new("TextLabel")
		qtyLabel.Size = UDim2.new(1, 0, 0, 20)
		qtyLabel.Position = UDim2.fromScale(0, 0.85)
		qtyLabel.BackgroundTransparency = 1
		qtyLabel.Font = Enum.Font.Gotham
		qtyLabel.Text = "x" .. pet.count
		qtyLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
		qtyLabel.TextScaled = true
		qtyLabel.Parent = card
		
		if isEquipped then
			local equippedLabel = Instance.new("TextLabel")
			equippedLabel.Size = UDim2.new(1, 0, 0, 20)
			equippedLabel.Position = UDim2.fromScale(0, 0.05)
			equippedLabel.BackgroundTransparency = 1
			equippedLabel.Font = Enum.Font.GothamBold
			equippedLabel.Text = "EQUIPPED"
			equippedLabel.TextColor3 = Color3.fromRGB(80, 200, 80)
			equippedLabel.TextScaled = true
			equippedLabel.Parent = card
		end

		card.MouseButton1Click:Connect(function()
			if isEquipped then
				unequipPetRemote:FireServer()
			else
				equipPetRemote:FireServer(pet.name)
			end
			task.wait(0.1)
			buildPetCards()
		end)
	end
	
	scrollFrame.CanvasSize = UDim2.new(0, 0, 0, math.ceil(#sortedPets / 3) * 190)
end

toggleButton.MouseButton1Click:Connect(function()
	shopFrame.Visible = not shopFrame.Visible
	if shopFrame.Visible then buildPetCards() end
end)

closeButton.MouseButton1Click:Connect(function()
	shopFrame.Visible = false
end)

-- Initial build
task.spawn(function()
	while true do
		if shopFrame.Visible then buildPetCards() end
		task.wait(2)
	end
end)
