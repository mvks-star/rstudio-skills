-- Social rewards: one module for every "do a social thing, get a reward" action.
-- Turn actions on/off here; nothing else needs editing. Rewards use the kit reward format ({ Coins = 100 }, { Item = "Crown" }).
--
-- How each action is verified:
--   Group         server checks GroupService:GetGroupsAsync (real check, can re-check later with "Verify")
--   Notifications client prompt result (Roblox gives the server no way to check), one time
--   Event         client RSVP result, one time per EventId (change EventId for a new event = new reward)
--   Invite        client reports how many friends were invited; capped per day (InvitesPerDay)
--   Referral      server reads GetJoinData().ReferredByPlayerId of a NEW player: both sides get a reward
--                 (inviter offline -> reward waits in a DataStore and is given on their next join)
-- Like / favourite cannot be checked by any Roblox API: use like-goal codes (Kit Codes) instead.

local SocialConfig = {}

-- Optional window: a frame with this name anywhere in PlayerGui. Inside it, a button named after each
-- action id (Group, Notifications, Event, Invite). A TextLabel "Reward" inside the button gets the reward text,
-- a GuiObject "Done" inside it is shown once the action is claimed. No window = call Social:Prompt(id) yourself.
SocialConfig.Window = "SocialRewards"

SocialConfig.Actions = {
	Group = {
		Enabled = true,
		Order = 1,
		Name = "Join the group",
		GroupId = 0, -- 0 = off
		Reward = { Coins = 500 },
		-- Members get the player attribute "InGroup" = true (use it for chat tags, doors, x bonus...)
	},
	Notifications = {
		Enabled = true,
		Order = 2,
		Name = "Turn on notifications",
		Reward = { Coins = 250 },
	},
	Event = {
		Enabled = false,
		Order = 3,
		Name = "RSVP to the event",
		EventId = "", -- Roblox experience event id
		Reward = { Gems = 5 },
	},
	Invite = {
		Enabled = true,
		Order = 4,
		Name = "Invite friends",
		RewardPerFriend = { Coins = 50 },
		InvitesPerDay = 5,
		Message = "Come play with me!",
	},
	Referral = {
		Enabled = true,
		Name = "A friend joined from your invite",
		InviterReward = { Gems = 3 },
		NewPlayerReward = { Coins = 200 },
		MaxPerPlayer = 50, -- inviter stops getting rewards after this many referrals
		NewPlayerMaxPlaytime = 300, -- seconds; older players joining via invite are not "new"
	},
}

SocialConfig.PendingStore = "SocialPending_v1"

function SocialConfig.Sorted()
	local list = {}
	for id, info in SocialConfig.Actions do
		if info.Enabled and info.Order then
			table.insert(list, { Id = id, Info = info })
		end
	end
	table.sort(list, function(a, b)
		return a.Info.Order < b.Info.Order
	end)
	return list
end

return SocialConfig
