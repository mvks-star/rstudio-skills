local TypedRemote = require(script.TypedRemote)

return {
	BuyItem = TypedRemote.func("BuyItem"),
	ClaimDaily = TypedRemote.func("ClaimDaily"),
	ClaimPlaytime = TypedRemote.func("ClaimPlaytime"),
	RedeemCode = TypedRemote.func("RedeemCode"),
	SetSetting = TypedRemote.func("SetSetting"),
	TutorialStep = TypedRemote.func("TutorialStep"),
	Notify = TypedRemote.event("Notify"),
}
