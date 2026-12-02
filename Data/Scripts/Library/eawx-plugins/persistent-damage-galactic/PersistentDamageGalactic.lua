require("deepcore/std/class")
require("deepcore/crossplot/crossplot")

PersistentDamageGalactic = class()
local persistent_damage_library = require("hardpoint-lists/PersistentDamageLibrary")

local function get_base_unit_type_name(type_name)
	local unit_script = ModContentLoader.get_space_object_script(type_name)
	if unit_script == nil then
		return nil
	end

	if unit_script.Flags ~= nil and unit_script.Flags.DAMAGEINHERIT ~= nil then
		local damage_script = ModContentLoader.get_space_object_script(unit_script.Flags.DAMAGEINHERIT)
		if damage_script ~= nil then
			return damage_script.Source_Unit_Name
		end
	end

	return unit_script.Source_Unit_Name
end

local function get_build_cost(type_name, is_space_hero)
	local unit_type = Find_Object_Type(type_name)
	if unit_type == nil then
		DebugMessage("Persistent damage: unknown unit type %s", type_name)
		return nil
	end

	local build_cost = unit_type.Get_Build_Cost()
	if build_cost ~= nil and build_cost > 0 then
		return build_cost
	end

	if is_space_hero then
		local base_type_name = get_base_unit_type_name(type_name)
		if base_type_name ~= nil and string.upper(base_type_name) ~= string.upper(type_name) then
			local base_unit_type = Find_Object_Type(base_type_name)
			if base_unit_type ~= nil then
				local base_build_cost = base_unit_type.Get_Build_Cost()
				if base_build_cost ~= nil and base_build_cost > 0 then
					return base_build_cost
				end
			end
		end
	end

	DebugMessage("Persistent damage: no usable build cost for %s", type_name)
	return nil
end

local function get_display_name(type_name, display_names, object_name)
	local unit_data = persistent_damage_library.GetUnitData(type_name)
	local display_name = (unit_data and unit_data.display_name) or display_names[type_name]
	if display_name == nil or display_name == "" then
		display_name = object_name
	end
	if display_name == nil or display_name == "" then
		return type_name
	end
	return display_name
end

function PersistentDamageGalactic:new(gc)
	self.repair_data = {}
	self.object_type_names = {}
	for _, object_name in ipairs(persistent_damage_library.GetObjectTypeNames()) do
		local normalized_name = string.upper(object_name)
		local unit_data = persistent_damage_library.GetUnitData(normalized_name)
		if type(unit_data) ~= "table" or type(unit_data.repair_data) ~= "table" then
			error("Persistent damage data is missing for " .. object_name)
		end
		self.repair_data[normalized_name] = unit_data.repair_data
		self.object_type_names[normalized_name] = unit_data.object_type_name
	end

	self.display_names = require("DisplayNameLibrary")
end

function PersistentDamageGalactic:update()
	for type_name, object_type_name in pairs(self.object_type_names) do
		local repair_data = self.repair_data[type_name]
		local objects = Find_All_Objects_Of_Type(object_type_name)
		if objects == nil then
			objects = {}
		end
		if type(objects) ~= "table" then
			DebugMessage("Persistent damage: failed repair scan for %s", object_type_name)
		else
			for _, object in pairs(objects) do
				if TestValid(object) then
					local object_id = object.Get_Object_ID()
					local owner = object.Get_Owner()
					if object_id ~= nil and owner ~= nil then
						local damage_key = persistent_damage_library.GetGlobalKey(type_name, object_id)
						local current_health = GlobalValue.Get(damage_key)
						if current_health ~= nil then
							if type(current_health) ~= "number" then
								error("Invalid persistent damage value for " .. damage_key)
							elseif current_health <= 0 or current_health >= 90 then
								GlobalValue.Set(damage_key, nil)
							else
								local repair_amount = repair_data.AMOUNT or 10
								if type(repair_amount) ~= "number" or repair_amount <= 0 then
									error("Persistent damage repair amount must be positive for " .. type_name)
								end

								local repair_fee = repair_data.COST
								if repair_fee == nil then
									local is_space_hero = object.Is_Category("SpaceHero")
									local build_cost = get_build_cost(type_name, is_space_hero)
									if build_cost ~= nil then
										repair_fee = tonumber(Dirty_Floor(build_cost * repair_amount / 200))
									end
								elseif type(repair_fee) == "number" then
									repair_fee = math.abs(repair_fee)
								else
									error("Persistent damage repair cost must be numeric for " .. type_name)
								end

								if repair_fee ~= nil then
									local credits = owner.Get_Credits()
									if credits >= repair_fee then
										local new_health = current_health + repair_amount
										if new_health >= 90 then
											GlobalValue.Set(damage_key, nil)
											new_health = 100
										else
											GlobalValue.Set(damage_key, new_health)
										end
										owner.Give_Money(-repair_fee)

										if owner.Is_Human() then
											local short_name = get_display_name(
												type_name,
												self.display_names,
												object.Get_Name()
											)
											crossplot:publish("GALACTIC_SSD_REPAIRED", short_name, new_health, repair_fee)
										end
										DebugMessage(
											"Persistent damage: repaired %s to %s%% for %s credits",
											damage_key,
											tostring(new_health),
											tostring(repair_fee)
										)
									else
										DebugMessage(
											"Persistent damage: %s needs %s credits; owner has %s",
											damage_key,
											tostring(repair_fee),
											tostring(credits)
										)
									end
								end
							end
						end
					end
				end
			end
		end
	end
end

return PersistentDamageGalactic
