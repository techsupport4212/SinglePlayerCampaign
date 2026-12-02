require("PGBase")
require("deepcore/std/class")
require("eawx-util/StoryUtil")

local PersistentDamageTactical = class()

local persistent_damage_library = require("hardpoint-lists/PersistentDamageLibrary")
local eligible_types = {}
for _, object_name in ipairs(persistent_damage_library.GetObjectTypeNames()) do
	eligible_types[string.upper(object_name)] = true
end

function PersistentDamageTactical:new(damage_data_source_unit_name)
	self.enabled = false
	self.type_name = string.upper(Object.Get_Type().Get_Name())
	if not eligible_types[self.type_name] then
		return
	end

	self.owner = Object.Get_Owner()
	if self.owner == nil then
		DebugMessage("Persistent damage: %s has no owner; skipping tactical tracking", self.type_name)
		return
	end
	self.parent_mode_object_id = Object.Get_Parent_Mode_Object_ID()
	if self.parent_mode_object_id == nil then
		DebugMessage("Persistent damage: %s has no galactic object ID; skipping tactical tracking", self.type_name)
		return
	end

	self.damage_key = persistent_damage_library.GetGlobalKey(self.type_name, self.parent_mode_object_id)
	DebugMessage(
		"Persistent damage: using parent-mode ID %s for %s damage key %s",
		tostring(self.parent_mode_object_id),
		self.type_name,
		self.damage_key
	)
	self.owner_is_human = self.owner.Is_Human()
	local display_names = require("DisplayNameLibrary")
	local unit_data = persistent_damage_library.GetUnitData(self.type_name)
	local object_name = Object.Get_Name()
	self.short_name = (unit_data and unit_data.display_name)
		or display_names[self.type_name]
		or (object_name ~= "" and object_name)
		or self.type_name
	if type(damage_data_source_unit_name) ~= "string" then
		error("Persistent damage source type is missing for " .. self.type_name)
	end
	self.damage_data = persistent_damage_library.GetDamageData(damage_data_source_unit_name)
	self.enabled = true

	local initial_health = 100
	local saved_health = GlobalValue.Get(self.damage_key)
	if saved_health ~= nil then
		if type(saved_health) ~= "number" then
			error("Invalid Persistent damage value for " .. self.damage_key)
		end
		if saved_health > 0 and saved_health < 90 then
			initial_health = saved_health
		else
			GlobalValue.Set(self.damage_key, nil)
		end
	end

	self.last_hull_percent = initial_health
	if initial_health < 100 then
		self:apply_persistent_damage(initial_health)
		self.last_hull_percent = tonumber(Dirty_Floor(Object.Get_Hull() * 100))
		if self.last_hull_percent ~= initial_health then
			DebugMessage(
				"Persistent damage: reapplication targeted %s%% hull for %s; tactical hull is %s%%",
				tostring(initial_health),
				self.type_name,
				tostring(self.last_hull_percent)
			)
		end
		if self.owner_is_human then
			local current_shields = tonumber(Dirty_Floor(Object.Get_Shield() * 100))
			DebugMessage(
				"Persistent damage: re-applied %s at %s%% hull, current shields %s%%",
				self.short_name,
				tostring(initial_health),
				tostring(current_shields)
			)
		end
	end
end

function PersistentDamageTactical:apply_persistent_damage(target_health)
	local max_health = self.damage_data.MAX_HEALTH
	if type(max_health) ~= "number" or max_health <= 0 then
		error("Persistent damage MAX_HEALTH is missing for " .. self.type_name)
	end

	if self.damage_data.HARDPOINT_HEALTH ~= nil and self.damage_data.HARDPOINT_HEALTH > 0 then
		if type(self.damage_data.HARDPOINT_LIST) ~= "table"
			or table.getn(self.damage_data.HARDPOINT_LIST) == 0 then
			error("Persistent damage hardpoint list is missing for " .. self.type_name)
		end
		local hardpoint_list = {}
		for _, hardpoint in pairs(self.damage_data.HARDPOINT_LIST or {}) do
			table.insert(hardpoint_list, hardpoint)
		end
		self:damage_hardpoints(max_health, self.damage_data.HARDPOINT_HEALTH, hardpoint_list, target_health)
	else
		self:damage_hull(max_health, self.damage_data.MAX_SHIELD or self.damage_data.MAX_SHIELDS or 0, target_health)
	end
end

function PersistentDamageTactical:damage_hardpoints(max_health, hardpoint_health, hardpoint_list, target_health)
	local damage_amount = tonumber(Dirty_Floor(((100 - target_health) * max_health) / 100))
	local hardpoints_to_destroy = Dirty_Ceiling(damage_amount / hardpoint_health)

	while hardpoints_to_destroy > 0 and table.getn(hardpoint_list) > 0 do
		local index = GameRandom.Free_Random(1, table.getn(hardpoint_list))
		Object.Take_Damage(99999, hardpoint_list[index])
		table.remove(hardpoint_list, index)
		hardpoints_to_destroy = hardpoints_to_destroy - 1
	end
end

function PersistentDamageTactical:damage_hull(max_health, max_shields, target_health)
	local damage_amount = ((100 - target_health) / 100) * max_health + max_shields
	if GetCurrentTime() > 1 then
		damage_amount = tonumber(Dirty_Floor(damage_amount / 3))
	end
	Object.Take_Damage(damage_amount)
end

function PersistentDamageTactical:update()
	if not self.enabled then
		return
	end

	local current_hull_percent = tonumber(Dirty_Floor(Object.Get_Hull() * 100))
	if current_hull_percent == self.last_hull_percent then
		return
	end

	if self.owner_is_human then
		if current_hull_percent < 90 and self.last_hull_percent >= 90 then
			StoryUtil.ShowScreenText(
				self.short_name .. " hull integrity below 90%. If it survives, it will need galactic-level repairs.",
				10
			)
		elseif current_hull_percent >= 90 and self.last_hull_percent < 90 then
			StoryUtil.ShowScreenText(
				self.short_name .. " hull integrity up to 90% due to field repairs. If not damaged further, it will not need galactic-level repairs.",
				10
			)
		end
	end
	self.last_hull_percent = current_hull_percent

	if current_hull_percent <= 0 or current_hull_percent >= 90 then
		GlobalValue.Set(self.damage_key, nil)
	else
		GlobalValue.Set(self.damage_key, current_hull_percent)
		DebugMessage("Persistent damage: stored %s at %s%% hull", self.damage_key, tostring(current_hull_percent))
	end
end

return PersistentDamageTactical
