	--The index is the suffix of the popup dummy.
	--FriendlyName is the name that replaces "minor Warlords" in the news feed
	--Planets* is the list of planets that will flip from the unplayable warlords faction, sorted by which planets should be preferred for the capital/hero spawn
	--LeaderTable is the list of space heroes and/or [team] = {unit} that passes the leaders to the government script. Must be at least {} as the crossplot also inits the display
		--{"NO_LEGITIMACY"} will remove the faction from the Legitimacy system
	--LeaderEndingNames controls the name on the end game screen
	--PlanetParticle sets a replacement planet ownership particle
	
	--HeroList* is the list of heroes that will be spawned (will be despawned first if they already exist)
	--IntroText*/IntroHolo* are the multimedia parameters for the introduction
	--StartYear and LastYear are optional constraints that remove a group based on the starting year
	--UnlockList*/LockList* are the optional lists of units to un/lock
	--RemoveList* is the optional list of objects to despawn (mostly for SSD heroes)
	--FactionOverride is an optional name of a faction that is also a valid target in addition to Minor Warlords
	--FactionOverride2, 3 is the same
	--FighterHero is the table of pairs that sets fighter hero assignments {{fighter1,host1},{fighter2,host2}...}
	
	--Fields marked with an asterisk can be replaced with a year indexed table with different values for different starting years
	--{{"era1_hero"}, [x] = {"erax_hero"...}, [y] = {"era1_hero","eray_hero"}...} where alternate heroes will spawn instead if the year is above x
	--Or {era1text, [x] = alttext, [y] = alttext2...} where alttext will play instead if the year is above x

return {
		["ZAARIN_EMPIRE"] = {
			FriendlyName = "Zaarin's Coup Forces",
			Planets = {"GWAR", "OMAR", "SERENITY", "TOPHALION", "SEMAG", "OTTEGA"},
			LeaderTable = {"ZAARIN_GLORY"},
			LeaderEndingNames = {"Grand Admiral Zaarin"},
			HeroList = {"Zaarin_Glory", "Raveen_Predominant", "Arden_Lyn_Team", "Din_Zeplin", "Harkov_Protector"},
			LastYear = 0,
			FactionOverride = "Sector_Forces",
			FactionOverride2 = "Zsinj_Empire",
			FactionOverride3 = "Holdouts",
			IntroText = "TODO",
			IntroHolo = "Imperial_Naval_Officer_Loop"
		},
}
