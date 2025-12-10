local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerScriptService = game:GetService("ServerScriptService")

local UnitBoosters = require(script:WaitForChild("UnitBoosters"))
local PlayerDataTemplate = require(ReplicatedStorage:WaitForChild("PlayerData"))
local ProfileStore = require(ServerScriptService:WaitForChild("Packages"):WaitForChild("ProfileStore"))

local DATA_STORE_KEY = "Production"
if RunService:IsStudio() then 
	DATA_STORE_KEY = "Test104"
end

local PlayerStore = ProfileStore.New(DATA_STORE_KEY, PlayerDataTemplate.DEFAULT_PLAYER_DATA)
local Profiles: {[player]: typeof(PlayerStore:StartSessionAsync())} = {}

local Local = {}
local Shared = {}

--[[
	███████╗██╗  ██╗████████╗███████╗██████╗ ███╗   ██╗ █████╗ ██╗     
	██╔════╝╚██╗██╔╝╚══██╔══╝██╔════╝██╔══██╗████╗  ██║██╔══██╗██║     
	█████╗   ╚███╔╝    ██║   █████╗  ██████╔╝██╔██╗ ██║███████║██║     
	██╔══╝   ██╔██╗    ██║   ██╔══╝  ██╔══██╗██║╚██╗██║██╔══██║██║     
	███████╗██╔╝ ██╗   ██║   ███████╗██║  ██║██║ ╚████║██║  ██║███████╗
	╚══════╝╚═╝  ╚═╝   ╚═╝   ╚══════╝╚═╝  ╚═╝╚═╝  ╚═══╝╚═╝  ╚═╝╚══════╝
	██████╗  ██╗   ██╗████████╗██████╗ ██╗   ██╗████████╗              
	██╔═══██╗██║   ██║╚══██╔══╝██╔══██╗██║   ██║╚══██╔══╝              
	██║   ██║██║   ██║   ██║   ██████╔╝██║   ██║   ██║                 
	██║   ██║██║   ██║   ██║   ██╔═══╝ ██║   ██║   ██║                 
	╚██████╔╝╚██████╔╝   ██║   ██║     ╚██████╔╝   ██║                 
	 ╚═════╝  ╚═════╝    ╚═╝   ╚═╝      ╚═════╝    ╚═╝     
	================= 👤 External Output =================
]]

--// ==============================
--// 📁 Folder Creation
--// ==============================

local function CreatValueTypesAndInputData(player: Player, Table, folder)

	for name, value in pairs(Table) do 

		if typeof(value) == "table" then 

			local Children
			if folder.Name == "Inventory" then 
				Children = Instance.new("StringValue")
				Children.Name = tostring(name)
				Children.Parent = folder
				Children.Value = value.ID
			else 
				Children = Instance.new("Folder")
				Children.Name = tostring(name)
				Children.Parent = folder
			end

			CreatValueTypesAndInputData(player, value, Children)

		elseif typeof(value) == "number" then 

			local number = Instance.new("NumberValue")
			number.Name = tostring(name)
			number.Parent = folder
			number.Value = value

		elseif typeof(value) == "boolean" then 

			local boolean = Instance.new("BoolValue")
			boolean.Name = tostring(name)
			boolean.Parent = folder
			boolean.Value = value

		elseif typeof(value) == "string" then 

			if typeof(name) == "number" then 

				local String = Instance.new("StringValue")
				String.Name = tostring(value)
				String.Parent = folder
				String.Value = value
			else

				local String = Instance.new("StringValue")
				String.Name = tostring(name)
				String.Parent = folder
				String.Value = value
			end
		else 

			print("I dont know what to do with that data!!")
		end
	end

end

local function CreatExternalData(player: Player)

	--// ==============================
	--// 📁 Folder Creation
	--// ==============================

	-- Create the "Inventory" folder
	local PlayerData = Instance.new("Folder")
	PlayerData.Name = "PlayerData"
	PlayerData.Parent = player

	--// ==============================
	--// 📊 Data Creation
	--// ==============================

	local data = Shared.GetData(player)
	if not data then return end 

	CreatValueTypesAndInputData(player, data, PlayerData)

end


--// ==============================
--// 🎒 INVENTORY & Loadout
--// ==============================

local function AddTroopToExternalInventoryData(player:Player, troopData)

	local stringValue = Instance.new("StringValue")
	stringValue.Parent = player.PlayerData.Inventory
	stringValue.Value = troopData.ID
	stringValue.Name = troopData.ID

	CreatValueTypesAndInputData(player, troopData, stringValue)
end

local function RemoveFromExternalInventory(player: Player, ItemID)

	for _, value in pairs(player.PlayerData.Inventory:GetChildren()) do 

		if value.Value == ItemID then 

			value:Destroy()
			break
		end
	end
end

local function AddToExternalLoadout(player, slot, ItemID)

	player.PlayerData.Loadout:FindFirstChild(slot).Value = ItemID

	for i, item in pairs(player.PlayerData.Inventory:GetChildren()) do
		if item.ID.Value == ItemID then
			item.Equipped.Value = true
			break
		end
	end
end

local function UnEquipExternalItemByID(player, slot)

	for i, item in pairs(player.PlayerData.Inventory:GetChildren()) do
		if item.ID.Value == player.PlayerData.Loadout:FindFirstChild(slot).Value then
			item.Equipped.Value = false
			player.PlayerData.Loadout:FindFirstChild(slot).Value = ""
			break
		end
	end
end

--// ==============================
-- 🎲 Rolls
--// ==============================

local function UpdateRolls(player, amount)

	player.PlayerData.rolls.Value = amount
end

function Shared.ChangeRolls(player: Player, amount: number)
	local data = Shared.GetData(player)
	if not data then return end 

	data.rolls += amount

	UpdateRolls(player, data.rolls)
end


--// ==============================
--// 💰 Curency
--// ==============================

local function UpdateCoins(player, amount)

	player.PlayerData.coins.Value = amount
end

local function UpdateGems(player, amount)

	player.PlayerData.gems.Value = amount
end 

--// ==============================
--// 🎚 Leveling
--// ==============================

local function UpdateExternalXpAndLevel(player: Player, Level, Xp, MaxXp)

	player.PlayerData.Level.LevelValue.Value = Level
	player.PlayerData.Level.Xp.Value = Xp
	player.PlayerData.Level.MaxXp.Value = MaxXp
end

--[[
	██████╗ ██╗      █████╗ ██╗   ██╗███████╗██████╗     ██████╗  █████╗ ████████╗ █████╗ 
	██╔══██╗██║     ██╔══██╗╚██╗ ██╔╝██╔════╝██╔══██╗    ██╔══██╗██╔══██╗╚══██╔══╝██╔══██╗
	██████╔╝██║     ███████║ ╚████╔╝ █████╗  ██████╔╝    ██║  ██║███████║   ██║   ███████║
	██╔═══╝ ██║     ██╔══██║  ╚██╔╝  ██╔══╝  ██╔══██╗    ██║  ██║██╔══██║   ██║   ██╔══██║
	██║     ███████╗██║  ██║   ██║   ███████╗██║  ██║    ██████╔╝██║  ██║   ██║   ██║  ██║
	╚═╝     ╚══════╝╚═╝  ╚═╝   ╚═╝   ╚══════╝╚═╝  ╚═╝    ╚═════╝ ╚═╝  ╚═╝   ╚═╝   ╚═╝  ╚═╝
	========================== PLAYER DATA ============================
--]]

function Local.OnStart()
	for _, player in pairs(Players:GetChildren()) do 
		task.spawn(Local.LoadProfile, player)
	end

	Players.PlayerAdded:Connect(Local.LoadProfile)
	Players.PlayerRemoving:Connect(Local.RemoveProfile)
end

function Local.LoadProfile(player: Player)
	local profile = PlayerStore:StartSessionAsync(`{player.UserId}`, {
		Cancel = function()
			return player.Parent ~= Players
		end,
	})

	if profile == nil then 
		return player:Kick("Profile load faild. Please rejoin.")
	end

	profile:AddUserId(player.UserId)
	profile:Reconcile()

	profile.OnSessionEnd:Connect(function()
		Profiles[player] = nil
		player:Kick("Profile session ended. Please rejoin.")
	end)

	local isInGame = player.Parent == Players
	if isInGame then 
		Profiles[player] = profile
		coroutine.wrap(CreatExternalData)(player)
	else 
		profile:EndSession()
	end
end

function Local.RemoveProfile(player: Player)
	local profile = Profiles[player]
	if profile ~= nil then 
		profile:EndSession()
	end
end

function Shared.GetData(player: Player): PlayerDataTemplate.PlayerData?
	local profile = Profiles[player]
	if not profile then return end 

	return profile.Data
end

--[[
	 ██████╗██╗   ██╗██████╗ ██████╗ ███████╗███╗   ██╗ ██████╗██╗   ██╗
	██╔════╝██║   ██║██╔══██╗██╔══██╗██╔════╝████╗  ██║██╔════╝╚██╗ ██╔╝
	██║     ██║   ██║██████╔╝██████╔╝█████╗  ██╔██╗ ██║██║      ╚████╔╝ 
	██║     ██║   ██║██╔══██╗██╔══██╗██╔══╝  ██║╚██╗██║██║       ╚██╔╝  
	╚██████╗╚██████╔╝██║  ██║██║  ██║███████╗██║ ╚████║╚██████╗   ██║   
	 ╚═════╝ ╚═════╝ ╚═╝  ╚═╝╚═╝  ╚═╝╚══════╝╚═╝  ╚═══╝ ╚═════╝   ╚═╝     
    ================= 💰 Curency =================
]]

--Coins

function Shared.ChangeCoins(player: Player, amount: number)
	local data = Shared.GetData(player)
	if not data then return end 

	data.coins += amount

	UpdateCoins(player, data.coins)
end

--Gems

function Shared.ChangeGems(player: Player, amount: number)
	local data = Shared.GetData(player)
	if not data then return end 

	data.gems += amount

	UpdateGems(player, data.gems)
end

--[[
	██╗███╗   ██╗██╗   ██╗███████╗███╗   ██╗████████╗ ██████╗ ██████╗ ██╗   ██╗
	██║████╗  ██║██║   ██║██╔════╝████╗  ██║╚══██╔══╝██╔═══██╗██╔══██╗╚██╗ ██╔╝
	██║██╔██╗ ██║██║   ██║█████╗  ██╔██╗ ██║   ██║   ██║   ██║██████╔╝ ╚████╔╝ 
	██║██║╚██╗██║╚██╗ ██╔╝██╔══╝  ██║╚██╗██║   ██║   ██║   ██║██╔══██╗  ╚██╔╝  
	██║██║ ╚████║ ╚████╔╝ ███████╗██║ ╚████║   ██║   ╚██████╔╝██║  ██║   ██║   
	╚═╝╚═╝  ╚═══╝  ╚═══╝  ╚══════╝╚═╝  ╚═══╝   ╚═╝    ╚═════╝ ╚═╝  ╚═╝   ╚═╝   
    ================= 🎒 INVENTORY & lOADOUT =================
]]

--// ==============================
--// 🔧 Utility Functions
--// ==============================

-- Check if ID exists in the inventory
local function IDExists(Inventory, Loadout, id)
	for _, item in pairs(Inventory) do
		if item.ID == id then
			return true
		end
	end
	for _, item in pairs(Loadout) do
		if item.ID == id then
			return true
		end
	end
	return false
end

-- Generate Unique Item ID
local function GenerateUniqueID(data)
	local id
	repeat
		id = "Item_" .. tostring(math.random(100000, 999999))
	until not IDExists(data.Inventory, data.Loadout, id)
	return id
end

--Generate StatRank
local function GenerateUnitStatRank()
	return UnitBoosters.RollStatRank(), UnitBoosters.RollStatRank(), UnitBoosters.RollStatRank()
end

--// ==============================
--// 📦 Inventory Management
--// ==============================

--GenerateStatRank
function Shared.ChangeTroopStatRank(player:Player, UnitID, StatName)
	local data = Shared.GetData(player)
	if not data then return end 
	
	local NewStatRank = UnitBoosters.RollStatRank()
	
	data.Inventory[UnitID]["StatRank"][StatName] = NewStatRank
end

-- Add Item to Inventory
function Shared.AddTroopToInventory(player:Player, troopData)
	local data = Shared.GetData(player)
	if not data then return end 

	troopData.ID = GenerateUniqueID(data)
	
	local UnitDamageStatRank, UnitRangeStatRank, UnitCooldownStatRank = GenerateUnitStatRank()

	troopData["StatsRank"]["Damage"] = UnitDamageStatRank["Name"]
	troopData["StatsRank"]["Range"] = UnitRangeStatRank["Name"]
	troopData["StatsRank"]["Cooldown"] = UnitCooldownStatRank["Name"]

	data.Inventory[troopData.ID] = troopData

	AddTroopToExternalInventoryData(player, troopData)
	return troopData.ID
end

-- Remove Item from Inventory by ID
function Shared.RemoveFromInventoryByID(player: Player, itemID)
	local data = Shared.GetData(player)
	if not data then return end 

	for i, item in pairs(data.Inventory) do
		if item.ID == itemID then
			--table.remove(data.Inventory, i)
			data.Inventory[i] = nil

			RemoveFromExternalInventory(player, itemID)
			break
		end
	end
end

--// ==============================
--// 🛡️ Loadout Management
--// ==============================

function Shared.AddTroopToLoadout(player:Player, Slot, ItemID)
	local data = Shared.GetData(player)
	if not data then return end 

	data.Loadout[Slot] = ItemID

	for i, item in pairs(data.Inventory) do
		if item.ID == ItemID then
			item.Equipped = true
			break
		end
	end

	AddToExternalLoadout(player, Slot, ItemID)
end

-- UnEquip Loadout
function Shared.UnEquipItemByID(player: Player, slot)
	local data = Shared.GetData(player)
	if not data then return end 

	for i, item in pairs(data.Inventory) do
		if item.ID == data.Loadout[slot] then
			item.Equipped = false
			data.Loadout[slot] = ""

			UnEquipExternalItemByID(player, slot)
			break
		end
	end
end

-- Equip Loadout
function Shared.EquipItemByID(player: Player, Slot, ItemID)
	local data = Shared.GetData(player)
	if not data then return end 

	if data.Loadout[Slot] == "" then 

		Shared.AddTroopToLoadout(player, Slot, ItemID)

	elseif data.Loadout[Slot] == ItemID then 

	else 

		Shared.UnEquipItemByID(player, Slot)
		Shared.AddTroopToLoadout(player, Slot, ItemID)
	end
end

--[[
	██╗     ███████╗██╗   ██╗███████╗██╗     ██╗███╗   ██╗ ██████╗ 
	██║     ██╔════╝██║   ██║██╔════╝██║     ██║████╗  ██║██╔════╝ 
	██║     █████╗  ██║   ██║█████╗  ██║     ██║██╔██╗ ██║██║  ███╗
	██║     ██╔══╝  ╚██╗ ██╔╝██╔══╝  ██║     ██║██║╚██╗██║██║   ██║
	███████╗███████╗ ╚████╔╝ ███████╗███████╗██║██║ ╚████║╚██████╔╝
	╚══════╝╚══════╝  ╚═══╝  ╚══════╝╚══════╝╚═╝╚═╝  ╚═══╝ ╚═════╝   
    ================= 🎚️ Leveling =================
]]

local function LevelUp(player: Player)
	local data = Shared.GetData(player)
	if not data then return end 

	data.Level.Xp = 0
	data.Level.LevelValue += 1
	data.Level.MaxXp = math.floor(100 * 1.3^(data.Level.LevelValue - 1))

end

function Shared.AddXP(player: Player, amount)
	local data = Shared.GetData(player)
	if not data then return end 

	data.Level.Xp += amount

	if data.Level.Xp >= data.Level.MaxXp then 
		local Extra = data.Level.Xp - data.Level.MaxXp

		LevelUp(player)

		Shared.AddXP(player, Extra)

	end	

	UpdateExternalXpAndLevel(player, data.Level.LevelValue, data.Level.Xp, data.Level.MaxXp)

	--print(data.Level.Xp.."/"..data.Level.MaxXp.."    "..data.Level.LevelValue)

end

--[[
██╗   ██╗███╗   ██╗██╗████████╗    ██╗     ██╗███╗   ███╗██╗████████╗
██║   ██║████╗  ██║██║╚══██╔══╝    ██║     ██║████╗ ████║██║╚══██╔══╝
██║   ██║██╔██╗ ██║██║   ██║       ██║     ██║██╔████╔██║██║   ██║   
██║   ██║██║╚██╗██║██║   ██║       ██║     ██║██║╚██╔╝██║██║   ██║   
╚██████╔╝██║ ╚████║██║   ██║       ███████╗██║██║ ╚═╝ ██║██║   ██║   
 ╚═════╝ ╚═╝  ╚═══╝╚═╝   ╚═╝       ╚══════╝╚═╝╚═╝     ╚═╝╚═╝   ╚═╝   
]]

function Shared.IncreaseMaxUnitLimit(player:Player, amount)
	local data = Shared.GetData(player)
	if not data then return end 

	data.MaxUnits += amount

	player.PlayerData.MaxUnits.Value += amount
end

--[[
████████╗██████╗  █████╗ ██╗████████╗███████╗  
╚══██╔══╝██╔══██╗██╔══██╗██║╚══██╔══╝██╔════╝ 
   ██║   ██████╔╝███████║██║   ██║   ███████╗ 
   ██║   ██╔══██╗██╔══██║██║   ██║   ╚════██║   
   ██║   ██║  ██║██║  ██║██║   ██║   ███████║      
   ╚═╝   ╚═╝  ╚═╝╚═╝  ╚═╝╚═╝   ╚═╝   ╚══════╝   
]]

--[[
███████╗██╗   ██╗███╗   ███╗███╗   ███╗ ██████╗ ███╗   ██╗███╗   ██╗███████╗
██╔════╝██║   ██║████╗ ████║████╗ ████║██╔═══██╗████╗  ██║████╗  ██║██╔════╝
███████╗██║   ██║██╔████╔██║██╔████╔██║██║   ██║██╔██╗ ██║██╔██╗ ██║███████╗
╚════██║██║   ██║██║╚██╔╝██║██║╚██╔╝██║██║   ██║██║╚██╗██║██║╚██╗██║╚════██║
███████║╚██████╔╝██║ ╚═╝ ██║██║ ╚═╝ ██║╚██████╔╝██║ ╚████║██║ ╚████║███████║
╚══════╝ ╚═════╝ ╚═╝     ╚═╝╚═╝     ╚═╝ ╚═════╝ ╚═╝  ╚═══╝╚═╝  ╚═══╝╚══════╝
]]

--[[
 ██████╗ ██████╗ ██████╗ ███████╗███████╗
██╔════╝██╔═══██╗██╔══██╗██╔════╝██╔════╝
██║     ██║   ██║██║  ██║█████╗  ███████╗
██║     ██║   ██║██║  ██║██╔══╝  ╚════██║
╚██████╗╚██████╔╝██████╔╝███████╗███████║
 ╚═════╝ ╚═════╝ ╚═════╝ ╚══════╝╚══════╝
]]

function Shared.AddCode(player:Player, CODE)
	local data = Shared.GetData(player)
	if not data then return end 

	data.CodesRedeemed[CODE] = true
	
	--External Data
	local BoolValue = Instance.new("BoolValue")
	BoolValue.Value = true
	BoolValue.Name = CODE
	BoolValue.Parent = player.PlayerData.CodesRedeemed
end

Local.OnStart()

return Shared
