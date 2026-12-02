return {
	Fighters = {
		["LIGHT_FIGHTER"] = {
			DEFAULT = {Initial = 1, Reserve = 2}
		},
		["INTERCEPTOR_HALF"] = {
			DEFAULT = {Initial = 1, Reserve = 1}
		},
		["TIE_DEFENDER_SQUADRON"] = {
			DEFAULT = {Initial = 2, Reserve = 2}
		},
		["BOMBER_HALF"] = {
			DEFAULT = {Initial = 1, Reserve = 1}
		}
	},
	Native = "IMPERIAL",
	FighterFlags = {"ISD"},
	Scripts = {"multilayer", "fighter-spawn", "persistent-damage-tactical"},
	Flags = {DAMAGEINHERIT = "IMPERIAL_I_STAR_DESTROYER"}
}