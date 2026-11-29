local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Kit = ReplicatedStorage:WaitForChild("Kit")
local Cfg = require(Kit:WaitForChild("QuestsConfig"))

local Quests = {}

local GREY = Color3.fromRGB(150, 150, 150)

local function clock(seconds: number): string
	seconds = math.max(0, math.floor(seconds))
	local d = math.floor(seconds / 86400)
	local h = math.floor(seconds % 86400 / 3600)
	local m = math.floor(seconds % 3600 / 60)
	local s = seconds % 60
	if d > 0 then
		return string.format("%dd %02d:%02d:%02d", d, h, m, s)
	end
	return string.format("%02d:%02d:%02d", h, m, s)
end

function Quests.Find(gui: Instance)
	local win = gui:WaitForChild("Window")
	local body = win:WaitForChild("Body")
	local footer = body:WaitForChild("Footer")
	return {
		Gui = gui, Frame = win, Close = win:FindFirstChild("Close", true), Tabs = body:WaitForChild("Tabs"), Reset = body:WaitForChild("Reset"),
		List = body:WaitForChild("List"), Template = body.List:WaitForChild("Template"), Bonus = footer:WaitForChild("Bonus"),
		ClaimAll = footer:WaitForChild("ClaimAll"), Open = gui:FindFirstChild("Open"),
	}
end

local function view(setData, setId)
	local rows = {}
	for i, entry in (setData and setData.List or {}) do
		local quest = Cfg.Find(setId, entry.Id)
		if quest then
			local state = if entry.Claimed then 3 elseif entry.Progress >= quest.Goal then 1 else 2
			table.insert(rows, { Index = i, Quest = quest, Entry = entry, State = state })
		end
	end
	table.sort(rows, function(a, b)
		if a.State ~= b.State then
			return a.State < b.State
		end
		return a.Index < b.Index
	end)
	return rows
end

function Quests.Ready(data): (number, { [string]: number })
	local total, per = 0, {}
	for _, setId in Cfg.SetOrder do
		local n = 0
		for _, row in view(data and data[setId], setId) do
			if row.State == 1 then
				n += 1
			end
		end
		per[setId] = n
		total += n
	end
	local daily = data and data.Daily
	if daily and not daily.Bonus and #daily.List > 0 then
		local all = true
		for _, entry in daily.List do
			if not entry.Claimed then
				all = false
			end
		end
		if all then
			total += 1
		end
	end
	return total, per
end

function Quests.Render(K, ui, state, data)
	local setId = state.Set
	local rows = view(data and data[setId], setId)
	for _, b in ui.Tabs:GetChildren() do
		if b:IsA("GuiButton") then
			K.SetTabSelected(b, b.Name == setId)
		end
	end
	for _, child in ui.List:GetChildren() do
		if child:IsA("Frame") and child ~= ui.Template then
			child:Destroy()
		end
	end
	local buttons = {}
	for order, row in rows do
		local slot = ui.Template:Clone()
		slot.Name = "Q" .. row.Index
		slot.LayoutOrder = order
		local r = slot.Row
		local quest, entry = row.Quest, row.Entry
		r.QuestTitle.Text = string.format(quest.Text, quest.Goal)
		r.Bar.Fill.Size = UDim2.fromScale(math.clamp(entry.Progress / quest.Goal, 0, 1), 1)
		r.Bar.Amount.Text = math.min(entry.Progress, quest.Goal) .. " / " .. quest.Goal
		r.Reward.Amount.Text = tostring(quest.Reward.Amount)
		local btn = r.Action
		if row.State == 1 then
			btn.Title.Text = "CLAIM"
			K.SetColor(btn, "Primary")
		elseif row.State == 2 then
			btn.Title.Text = "GO"
			K.SetColor(btn, "Cyan")
		else
			btn.Title.Text = "CLAIMED"
			K.SetColor(btn, "Disabled")
			r.QuestTitle.TextColor3 = GREY
			r.IconWell.Icon.ImageTransparency = 0.5
		end
		slot.Visible = true
		slot.Parent = ui.List
		buttons[row.Index] = { Button = btn, State = row.State }
	end

	local total, per = Quests.Ready(data)
	for _, b in ui.Tabs:GetChildren() do
		if b:IsA("GuiButton") and b:FindFirstChild("Badge") then
			local n = per[b.Name] or 0
			b.Badge.Visible = n > 0
			b.Badge.Count.Text = tostring(n)
		end
	end
	ui.ClaimAll.Title.Text = "CLAIM ALL (" .. total .. ")"
	K.SetColor(ui.ClaimAll, if total > 0 then "Primary" else "Disabled")

	local daily = data and data.Daily
	local claimed, count = 0, 0
	for _, entry in (daily and daily.List or {}) do
		count += 1
		if entry.Claimed then
			claimed += 1
		end
	end
	ui.Bonus.Title.Text = if daily and daily.Bonus then "Daily bonus claimed!" else Cfg.DailyBonus.Text .. " (" .. claimed .. "/" .. count .. ")"
	ui.Bonus.Bar.Fill.Size = UDim2.fromScale(if count > 0 then claimed / count else 0, 1)
	ui.Bonus.Amount.Text = "+" .. Cfg.DailyBonus.Reward.Amount
	ui.Reset.Text = "Resets in " .. clock(Cfg.SecondsLeft(setId))
	return buttons
end

function Quests:Start()
	local RemoteBank = require(Kit:WaitForChild("RemoteBank"))
	local PlayerData = require(script.Parent:WaitForChild("PlayerData"))
	local Hud = script.Parent:FindFirstChild("Hud") and require(script.Parent.Hud)
	local K = require(ReplicatedStorage:WaitForChild("Modules"):WaitForChild("UIKit"))
	K.SetTheme("Studs")

	local gui = Players.LocalPlayer:WaitForChild("PlayerGui"):WaitForChild("Quests", 15)
	if not gui then
		warn("[Quests] StarterGui.Quests is missing")
		return
	end
	local ui = Quests.Find(gui)
	ui.Frame.Visible = false

	local state = { Set = Cfg.SetOrder[1] }
	local busy = false

	local function call(action: string, setId: string?, index: number?)
		if busy then
			return
		end
		busy = true
		local ok, res = pcall(function()
			return RemoteBank.Quests:InvokeServer(action, setId, index)
		end)
		busy = false
		if not ok then
			warn("[Quests] " .. tostring(res))
		elseif Hud and Hud.Notify and type(res) == "table" and res.Message ~= "" then
			Hud:Notify(res.Message, if res.Success then Color3.fromRGB(120, 255, 120) else Color3.fromRGB(255, 110, 110))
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
			task.spawn(call, "Opened")
		end
	end

	local refresh
	refresh = function()
		local data = PlayerData:Get("Quests", {})
		local total = Quests.Ready(data)
		if ui.Open and ui.Open:FindFirstChild("Badge") then
			ui.Open.Badge.Visible = total > 0
			ui.Open.Badge.Count.Text = tostring(total)
		end
		if not ui.Frame.Visible then
			return
		end
		for index, info in Quests.Render(K, ui, state, data) do
			info.Button.Activated:Connect(function()
				if info.State == 1 then
					call("Claim", state.Set, index)
				elseif info.State == 2 then
					toggle(false)
				end
			end)
		end
	end

	for _, b in ui.Tabs:GetChildren() do
		if b:IsA("GuiButton") then
			b.Activated:Connect(function()
				state.Set = b.Name
				refresh()
			end)
		end
	end
	ui.ClaimAll.Activated:Connect(function()
		call("ClaimAll")
	end)
	if ui.Close then
		ui.Close.Activated:Connect(function()
			toggle(false)
		end)
	end
	if ui.Open then
		ui.Open.Activated:Connect(function()
			toggle()
			refresh()
		end)
	end

	PlayerData:Wait()
	PlayerData:Watch({ "Quests" }, function()
		refresh()
	end)
	refresh()
	task.spawn(function()
		while true do
			task.wait(1)
			if ui.Frame.Visible then
				ui.Reset.Text = "Resets in " .. clock(Cfg.SecondsLeft(state.Set))
			end
		end
	end)
end

return Quests
