local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Kit = ReplicatedStorage:WaitForChild("Kit")
local Cfg = require(Kit:WaitForChild("InventoryConfig"))

local Inventory = {}

local RARITY_RANK = {}
for i, r in Cfg.RarityOrder do
	RARITY_RANK[r] = i
end

local function mult(v: number): string
	return "x" .. (string.format("%.2f", v):gsub("0+$", ""):gsub("%.$", ""))
end

local function bestStat(item): (string, number)
	local bestId, bestValue = Cfg.Stats[1].Id, 1
	for _, stat in Cfg.Stats do
		local v = item.Stats[stat.Id] or 1
		if v > bestValue then
			bestId, bestValue = stat.Id, v
		end
	end
	return bestId, bestValue
end

function Inventory.Build(K, parent: Instance)
	local p = K.Panel({ Name = "Inventory", Title = "INVENTORY", Color = "Ocean", Aspect = 1.5, Size = UDim2.fromScale(0.62, 0.72), Parent = parent })
	p.Frame.Visible = false
	p.Title.Size = UDim2.new(0.36, 0, p.Title.Size.Y.Scale, 0)
	local equippedPill = K.Pill({ Name = "EquippedCount", Text = "0/0", Color = "Primary", Size = UDim2.fromScale(0.15, 0.6), Position = UDim2.fromScale(0.72, 0.5), AnchorPoint = Vector2.new(1, 0.5), Parent = p.Header })
	local slotsPill = K.Pill({ Name = "SlotCount", Text = "0/" .. Cfg.MaxSlots, Color = "Info", Size = UDim2.fromScale(0.17, 0.6), Position = UDim2.fromScale(0.905, 0.5), AnchorPoint = Vector2.new(1, 0.5), Parent = p.Header })
	local body = p.Body

	local tabSpecs = {}
	for _, c in Cfg.Categories do
		table.insert(tabSpecs, { Name = c.Id, Text = c.Name, Color = "Secondary" })
	end
	local tabs = K.TabBar({ Tabs = tabSpecs, Size = UDim2.fromScale(0.6, 0.09), Position = UDim2.fromScale(0, 0), AnchorPoint = Vector2.zero, Parent = body })
	for _, d in tabs:GetDescendants() do
		if d.Name == "Studs" then
			d:Destroy()
		end
	end

	local grid = K.ScrollGrid({ Name = "Grid", Columns = 4, CellAspect = 1, Gap = 0.025, Size = UDim2.fromScale(0.6, 0.765), Position = UDim2.fromScale(0, 0.105), AnchorPoint = Vector2.zero, Parent = body })
	grid.BackgroundTransparency = 1
	for _, d in grid:GetChildren() do
		if d:IsA("UIStroke") then
			d.Enabled = false
		end
	end
	local template = K.Card({ Name = "Template", Rarity = "Common", Title = "Item", Parent = grid })
	template.Visible = false

	local best = K.Button({ Name = "EquipBest", Text = "EQUIP BEST", Color = "Primary", Studs = false, Size = UDim2.fromScale(0.29, 0.11), Position = UDim2.fromScale(0, 1), AnchorPoint = Vector2.new(0, 1), Max = 30, Parent = body })
	local unequipAll = K.Button({ Name = "UnequipAll", Text = "UNEQUIP ALL", Color = "Amber", Studs = false, Size = UDim2.fromScale(0.29, 0.11), Position = UDim2.fromScale(0.6, 1), AnchorPoint = Vector2.new(1, 1), Max = 30, Parent = body })

	local det = K.Inset({ Name = "Details", Style = "Dark", Size = UDim2.fromScale(0.375, 1), Position = UDim2.fromScale(1, 0), AnchorPoint = Vector2.new(1, 0), Parent = body })
	local rarity = K.Text({ Name = "Rarity", Text = "COMMON", Weight = "ExtraBold", Size = UDim2.fromScale(0.9, 0.05), Position = UDim2.fromScale(0.5, 0.045), Max = 22, Parent = det })
	local preview = K.Card({ Name = "Preview", Rarity = "Common", Title = "", Stroke = 0.015, Size = UDim2.fromScale(0.52, 0.52), Position = UDim2.fromScale(0.5, 0.085), AnchorPoint = Vector2.new(0.5, 0), Parent = det })
	preview.SizeConstraint = Enum.SizeConstraint.RelativeXX
	preview.AnchorPoint = Vector2.new(0.5, 0)
	preview.Position = UDim2.fromScale(0.5, 0.08)
	preview.Tile.RarityLabel.Visible = false
	preview.Tile.NameLabel.Visible = false
	local name = K.Text({ Name = "ItemName", Text = "Item", Size = UDim2.fromScale(0.9, 0.07), Position = UDim2.fromScale(0.5, 0.49), Max = 34, Parent = det })
	local stats = {}
	for i, stat in Cfg.Stats do
		local row = K.StatRow({ Name = stat.Id, Label = stat.Name, Value = "x1", Aspect = 6, Size = UDim2.fromScale(0.88, 0.068), Position = UDim2.fromScale(0.5, 0.54 + (i - 1) * 0.078), AnchorPoint = Vector2.new(0.5, 0), Parent = det })
		row.AnchorPoint = Vector2.new(0.5, 0)
		row.Position = UDim2.fromScale(0.5, 0.545 + (i - 1) * 0.077)
		row.Size = UDim2.fromScale(0.88, 0.066)
		local ar = row:FindFirstChildOfClass("UIAspectRatioConstraint")
		if ar then
			ar:Destroy()
		end
		stats[stat.Id] = row
	end
	local equip = K.Button({ Name = "Equip", Text = "EQUIP", Color = "Primary", Studs = false, Size = UDim2.fromScale(0.88, 0.082), Position = UDim2.fromScale(0.5, 0.875), AnchorPoint = Vector2.new(0.5, 1), Max = 30, Parent = det })
	local delete = K.Button({ Name = "Delete", Text = "DELETE", Color = "Danger", Studs = false, Size = UDim2.fromScale(0.88, 0.082), Position = UDim2.fromScale(0.5, 0.97), AnchorPoint = Vector2.new(0.5, 1), Max = 30, Parent = det })
	local empty = K.Text({ Name = "Empty", Text = "Nothing here yet", Weight = "Bold", Size = UDim2.fromScale(0.5, 0.08), Position = UDim2.fromScale(0.3, 0.45), Max = 26, Parent = body })
	empty.Visible = false

	return {
		Panel = p, Frame = p.Frame, Close = p.Close, Tabs = tabs, Grid = grid, Template = template, Best = best, UnequipAll = unequipAll,
		Details = det, Rarity = rarity, Preview = preview, Name = name, Stats = stats, Equip = equip, Delete = delete,
		EquippedPill = equippedPill, SlotsPill = slotsPill, Empty = empty,
	}
end

function Inventory.Sorted(items, equipped, category: string)
	local list = {}
	for uid, entry in items do
		local item = Cfg.Items[entry.Id]
		if item and item.Category == category then
			table.insert(list, { Uid = uid, Id = entry.Id, Item = item, Equipped = equipped[uid] == true })
		end
	end
	table.sort(list, function(a, b)
		if a.Equipped ~= b.Equipped then
			return a.Equipped
		end
		local ra, rb = RARITY_RANK[a.Item.Rarity] or 0, RARITY_RANK[b.Item.Rarity] or 0
		if ra ~= rb then
			return ra > rb
		end
		local sa, sb = Cfg.Score(a.Id), Cfg.Score(b.Id)
		if sa ~= sb then
			return sa > sb
		end
		return a.Uid < b.Uid
	end)
	return list
end

function Inventory.Render(K, ui, state)
	local items = state.Items or {}
	local equipped = state.Equipped or {}
	local category = Cfg.Category(state.Category) or Cfg.Categories[1]
	local list = Inventory.Sorted(items, equipped, category.Id)

	for _, b in ui.Tabs:GetChildren() do
		if b:IsA("GuiButton") then
			K.SetTabSelected(b, b.Name == category.Id)
		end
	end
	local total, inCategory = 0, 0
	for uid in equipped do
		local entry = items[uid]
		if entry and Cfg.Items[entry.Id] and Cfg.Items[entry.Id].Category == category.Id then
			inCategory += 1
		end
	end
	for _ in items do
		total += 1
	end
	ui.EquippedPill.Title.Text = inCategory .. "/" .. category.MaxEquipped
	ui.SlotsPill.Title.Text = total .. "/" .. Cfg.MaxSlots

	for _, child in ui.Grid:GetChildren() do
		if child:IsA("Frame") and child ~= ui.Template then
			child:Destroy()
		end
	end
	if state.Selected and not items[state.Selected] then
		state.Selected = nil
	end
	if state.Selected and Cfg.Items[items[state.Selected].Id].Category ~= category.Id then
		state.Selected = nil
	end
	state.Selected = state.Selected or (list[1] and list[1].Uid)

	local cards = {}
	for i, row in list do
		local card = K.Card({ Name = row.Uid, Rarity = row.Item.Rarity, Title = row.Item.Name, Image = row.Item.Icon, LayoutOrder = i, Parent = ui.Grid })
		local _, v = bestStat(row.Item)
		local label = card.Tile.RarityLabel
		local g = label:FindFirstChildOfClass("UIGradient")
		if g then
			g:Destroy()
		end
		label.Text = if row.Equipped then "EQUIPPED" else mult(v)
		label.TextColor3 = if row.Equipped then Color3.fromRGB(110, 255, 90) else Color3.new(1, 1, 1)
		label.Size = UDim2.fromScale(0.92, 0.17)
		label.Position = UDim2.fromScale(0.5, 0.86)
		local cap = label:FindFirstChildOfClass("UITextSizeConstraint")
		if cap then
			cap.MaxTextSize = 30
		end
		local nameLabel = card.Tile.NameLabel
		nameLabel.Position = UDim2.fromScale(0.5, 0.12)
		nameLabel.Size = UDim2.fromScale(0.92, 0.15)
		card.Tile.Icon.Position = UDim2.fromScale(0.5, 0.49)
		card.Tile.Icon.Size = UDim2.fromScale(0.56, 0.56)
		card.EquippedPill.Visible = false
		card.Select.Visible = row.Uid == state.Selected
		local hit = Instance.new("TextButton")
		hit.Name = "Hit"
		hit.Text = ""
		hit.BackgroundTransparency = 1
		hit.Size = UDim2.fromScale(1, 1)
		hit.ZIndex = 20
		hit.Parent = card
		cards[row.Uid] = hit
	end
	ui.Empty.Visible = #list == 0

	local sel = state.Selected and items[state.Selected]
	local item = sel and Cfg.Items[sel.Id]
	ui.Details.Visible = item ~= nil
	if item then
		ui.Rarity.Text = string.upper(item.Rarity)
		local grad = ui.Rarity:FindFirstChildOfClass("UIGradient")
		if grad then
			grad:Destroy()
		end
		pcall(K.Gradient, ui.Rarity, item.Rarity)
		pcall(K.ApplyRarity, ui.Preview, item.Rarity)
		ui.Preview.Tile.Icon.Image = item.Icon
		ui.Preview.Tile.RarityLabel.Visible = false
		ui.Preview.Tile.NameLabel.Visible = false
		ui.Name.Text = item.Name
		for _, stat in Cfg.Stats do
			local row = ui.Stats[stat.Id]
			local v = item.Stats[stat.Id] or 1
			row.Value.Text = mult(v)
			row.Value.TextColor3 = if v > 1 then Color3.fromRGB(120, 255, 110) else Color3.fromRGB(200, 200, 200)
		end
		local isEquipped = equipped[state.Selected] == true
		ui.Equip.Title.Text = if isEquipped then "UNEQUIP" else "EQUIP"
		K.SetColor(ui.Equip, if isEquipped then "Disabled" else "Primary")
		K.SetColor(ui.Delete, if isEquipped then "Disabled" else "Danger")
	end
	return cards
end

function Inventory:Start()
	local RemoteBank = require(Kit:WaitForChild("RemoteBank"))
	local PlayerData = require(script.Parent:WaitForChild("PlayerData"))
	local Hud = script.Parent:FindFirstChild("Hud") and require(script.Parent.Hud)
	local module = ReplicatedStorage:WaitForChild("Modules"):WaitForChild("UIKit")
	local K = require(module)
	K.SetTheme("Studs")

	local gui = K.new("ScreenGui", { Name = "KitInventory", ResetOnSpawn = false, IgnoreGuiInset = true, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, Parent = Players.LocalPlayer:WaitForChild("PlayerGui") })
	local ui = Inventory.Build(K, gui)
	local hudButtons = Players.LocalPlayer.PlayerGui:WaitForChild("KitHud", 10)
	hudButtons = hudButtons and hudButtons:WaitForChild("Buttons", 10)
	local openButton
	if hudButtons then
		openButton = K.HUDTile({ Name = "OpenInventory", Text = "Items", Glyph = "I", Color = "Ocean", Size = UDim2.fromScale(1, 1), LayoutOrder = 0, Parent = hudButtons })
	else
		openButton = K.Button({ Name = "OpenInventory", Text = "ITEMS", Color = "Ocean", Studs = false, Size = UDim2.fromScale(0.075, 0.075), Position = UDim2.fromScale(0.015, 0.62), AnchorPoint = Vector2.new(0, 0.5), Max = 24, Parent = gui })
		K.new("UIAspectRatioConstraint", { AspectRatio = 1, Parent = openButton })
	end

	local state = { Category = Cfg.Categories[1].Id, Selected = nil, Items = {}, Equipped = {} }
	local busy = false

	local function report(res)
		if Hud and type(res) == "table" and Hud.Notify then
			Hud:Notify(res.Message or "", if res.Success then Color3.fromRGB(120, 255, 120) else Color3.fromRGB(255, 110, 110))
		end
	end

	local refresh
	local function act(action: string, arg: string?)
		if busy then
			return
		end
		busy = true
		local ok, res = pcall(function()
			return RemoteBank.Inventory:InvokeServer(action, arg)
		end)
		busy = false
		if not ok then
			warn("[Inventory] " .. tostring(res))
			return
		end
		report(res)
	end

	refresh = function()
		local inv = PlayerData:Get("Inventory", {})
		state.Items = inv.Items or {}
		state.Equipped = inv.Equipped or {}
		if not ui.Frame.Visible then
			return
		end
		local cards = Inventory.Render(K, ui, state)
		for uid, hit in cards do
			hit.Activated:Connect(function()
				state.Selected = uid
				refresh()
			end)
		end
	end

	local function toggle(show: boolean?)
		if show == nil then
			show = not ui.Frame.Visible
		end
		ui.Frame.Visible = show
		if show then
			if Hud and Hud.Open then
				Hud:Open("")
			end
			refresh()
		end
	end

	for _, b in ui.Tabs:GetChildren() do
		if b:IsA("GuiButton") then
			b.Activated:Connect(function()
				state.Category = b.Name
				state.Selected = nil
				refresh()
			end)
		end
	end
	ui.Equip.Activated:Connect(function()
		if state.Selected then
			act(if state.Equipped[state.Selected] then "Unequip" else "Equip", state.Selected)
		end
	end)
	ui.Delete.Activated:Connect(function()
		if state.Selected and not state.Equipped[state.Selected] then
			act("Delete", state.Selected)
		end
	end)
	ui.Best.Activated:Connect(function()
		act("EquipBest", state.Category)
	end)
	ui.UnequipAll.Activated:Connect(function()
		act("UnequipAll", state.Category)
	end)
	if ui.Close then
		ui.Close.Activated:Connect(function()
			toggle(false)
		end)
	end
	openButton.Activated:Connect(function()
		toggle()
	end)
	UserInputService.InputBegan:Connect(function(input, processed)
		if not processed and input.KeyCode == Enum.KeyCode.G then
			toggle()
		end
	end)

	PlayerData:Wait()
	PlayerData:Watch({ "Inventory" }, function()
		refresh()
	end)
	refresh()
end

return Inventory
