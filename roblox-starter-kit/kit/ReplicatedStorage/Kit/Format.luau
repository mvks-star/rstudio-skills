local Config = require(script.Parent.Config)

local Format = {}

local SUFFIXES = { "", "K", "M", "B", "T", "Qa", "Qi" }

function Format.Number(value: number?): string
	local n = tonumber(value) or 0
	if math.abs(n) < 1000 then
		return tostring(math.floor(n))
	end
	local index = 1
	while math.abs(n) >= 1000 and index < #SUFFIXES do
		n /= 1000
		index += 1
	end
	local text = string.format("%.1f", n):gsub("%.0$", "")
	return text .. SUFFIXES[index]
end

function Format.Reward(reward): string
	if type(reward) ~= "table" then
		return ""
	end
	local parts = {}
	for _, id in Config.CurrencyOrder do
		local amount = reward[id]
		if amount then
			table.insert(parts, Format.Number(amount) .. " " .. Config.Currencies[id].Name)
		end
	end
	if reward.Item then
		local item = Config.Shop[reward.Item]
		table.insert(parts, if item then item.Name else tostring(reward.Item))
	end
	return table.concat(parts, " + ")
end

return Format
