local TypedRemote = require(script.TypedRemote)

return {
	BuyItem = TypedRemote.func("BuyItem"),
	ClaimDaily = TypedRemote.func("ClaimDaily"),
	ClaimPlaytime = TypedRemote.func("ClaimPlaytime"),
	RedeemCode = TypedRemote.func("RedeemCode"),
	SetSetting = TypedRemote.func("SetSetting"),
	TutorialStep = TypedRemote.func("TutorialStep"),
	Spin = TypedRemote.func("Spin"),
	Inventory = TypedRemote.func("Inventory"),
	Quests = TypedRemote.func("Quests"),
	Social = TypedRemote.func("Social"),
	Admin = TypedRemote.func("Admin"),
	Rounds = TypedRemote.func("Rounds"),
	RoundResult = TypedRemote.event("RoundResult"),
	Notify = TypedRemote.event("Notify"),
}
