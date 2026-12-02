require("deepcore/std/class")

local TrackedSpaceUnits = class()

function TrackedSpaceUnits:new()
	local persistent_damage_library = require("hardpoint-lists/PersistentDamageLibrary")
	self.object_types = persistent_damage_library.GetObjectTypeNames()
	if type(self.object_types) ~= "table" then
		error("PersistentDamageLibrary must provide its tracked-unit list")
	end

	local game_constants = ModContentLoader.get("GameConstants")
	if type(game_constants) ~= "table" or type(game_constants.ALL_FACTIONS) ~= "table" then
		error("GameConstants.ALL_FACTIONS must be available to the GCW space-unit tracker")
	end
	self.faction_names = game_constants.ALL_FACTIONS

	self.valid_object_types = {}
	local added_types = {}
	local function add_type(object_name)
		local normalized_name = string.upper(object_name)
		if not added_types[normalized_name] then
			added_types[normalized_name] = true
			table.insert(self.valid_object_types, object_name)
		end
	end

	for _, object_name in ipairs(self.object_types) do
		if type(object_name) ~= "string" then
			error("PersistentDamageLibrary entries must be object type names")
		else
			add_type(object_name)
		end
	end

	local validated_types = {}
	for _, object_name in pairs(self.valid_object_types) do
		if Find_Object_Type(object_name) == nil then
			DebugMessage("space-unit tracker: unknown object type %s", object_name)
		else
			table.insert(validated_types, object_name)
		end
	end
	self.valid_object_types = validated_types

	self:update()
end

function TrackedSpaceUnits:add_object(tracked_units, object, object_name, is_space_hero)
	if not TestValid(object) then
		return
	end

	local object_id = object.Get_Object_ID()
	if object_id == nil then
		DebugMessage("space-unit tracker: %s has no galactic object ID", object_name)
		return
	end

	local owner = object.Get_Owner()
	if owner == nil then
		DebugMessage("space-unit tracker: %s has no owner", object_name)
		return
	end

	local canonical_type_name = string.upper(object.Get_Type().Get_Name())
	local record_key = canonical_type_name .. ":" .. tostring(object_id)
	tracked_units[record_key] = {
		type_name = canonical_type_name,
		object_id = object_id,
		faction = owner.Get_Faction_Name(),
		name = object.Get_Name(),
		is_space_hero = is_space_hero or object.Is_Category("SpaceHero")
	}
end

function TrackedSpaceUnits:update()
	local tracked_units = {}
	local previous_units = GlobalValue.Get("GCW_TRACKED_SPACE_UNITS")
	if previous_units ~= nil and type(previous_units) ~= "table" then
		DebugMessage("space-unit tracker: stored unit index is not a table")
		previous_units = {}
	end

	for _, object_name in pairs(self.valid_object_types) do
		local objects = Find_All_Objects_Of_Type(object_name)
		if objects == nil then
			objects = {}
		end
		if type(objects) ~= "table" then
			DebugMessage("space-unit tracker: failed to enumerate %s", object_name)
			for record_key, record in pairs(previous_units or {}) do
				if type(record) == "table" and record.type_name == string.upper(object_name) then
					tracked_units[record_key] = record
				end
			end
		else
			for _, object in pairs(objects) do
				self:add_object(tracked_units, object, object_name, false)
			end
		end
	end

	for _, faction_name in pairs(self.faction_names) do
		local player = Find_Player(faction_name)
		if player == nil then
			DebugMessage("space-unit tracker: faction %s is unavailable", faction_name)
			for record_key, record in pairs(previous_units or {}) do
				if type(record) == "table" and record.is_space_hero and record.faction == faction_name then
					tracked_units[record_key] = record
				end
			end
		else
			local objects = Find_All_Objects_Of_Type(player) or {}
			if type(objects) ~= "table" then
				DebugMessage("space-unit tracker: failed to enumerate faction %s", faction_name)
				for record_key, record in pairs(previous_units or {}) do
					if type(record) == "table" and record.is_space_hero and record.faction == faction_name then
						tracked_units[record_key] = record
					end
				end
			else
				for _, object in pairs(objects) do
					if TestValid(object) and object.Is_Category("SpaceHero") then
						local object_name = string.upper(object.Get_Type().Get_Name())
						self:add_object(tracked_units, object, object_name, true)
					end
				end
			end
		end
	end

	-- The live ID index is shared with other plugins.
	GlobalValue.Set("TRACKED_SPACE_UNITS", tracked_units)
end

return TrackedSpaceUnits
