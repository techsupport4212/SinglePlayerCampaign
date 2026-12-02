require("deepcore/std/plugintargets")
local TrackedSpaceUnits = require("eawx-plugins/gcw-space-object-tracker/TrackedSpaceUnits")

return {
	type = "plugin",
	target = PluginTargets.weekly(),
	init = function(self, ctx)
		return TrackedSpaceUnits()
	end
}
