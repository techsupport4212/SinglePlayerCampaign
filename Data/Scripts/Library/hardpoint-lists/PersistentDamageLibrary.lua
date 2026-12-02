local PersistentDamageLibrary = {
	units = {
		["ACKBAR_GUARDIAN"] = {},
		["ARAMADIA_STAR_DREADNOUGHT"] = {},
		["ASSERTOR_STAR_DREADNOUGHT"] = {},
		["BALAN_JAVELIN"] = {},
		["BELLATOR_STAR_DREADNOUGHT"] = {},
		["BILLE_PRIDE"] = {},
		["BOUHALEC_STAR_DREADNOUGHT"] = {},
		["COMEG_BELLATOR"] = {},
		["CRONUS_NIGHT_HAMMER"] = {},
		["DAALA_KNIGHT_HAMMER"] = {},
		["DARKSABER"] = {},
		["DELVARDUS_NIGHT_HAMMER"] = {},
		["DOMINION"] = {},
		["DROMMEL_GUARDIAN"] = {},
		["DURGA_DARKSABER"] = {},
		["ECLIPSE_STAR_DREADNOUGHT"] = {},
		["EXECUTOR_STAR_DREADNOUGHT"] = {},
		["GRONN_ACULEUS"] = {},
		["GRUNGER_AGGRESSOR"] = {},
		["ISARD_LUSANKYA"] = {},
		["ISARD_LUSANKYA_NO_TRANSITION"] = {},
		["KAINE_REAPER"] = {},
		["KIEZ_WHELM"] = {},
		["KNIGHT_HAMMER"] = {},
		["LEGATOR_STAR_DREADNOUGHT"] = {},
		["MANDATOR_II_DREADNOUGHT"] = {},
		["MANDATOR_III_DREADNOUGHT"] = {},
		["MEGADOR"] = {},
		["PANTHAC"] = {},
		["PELLAEON_MEGADOR"] = {},
		["PELLAEON_REAPER"] = {},
		["RASLAN_RAZORS_KISS"] = {},
		["REAPER"] = {},
		["ROGRISS_DOMINION"] = {},
		["SOVEREIGN_STAR_DREADNOUGHT"] = {},
		["SPAAR_ARAMADIA_SSD"] = {},
		["SYSCO_VENGEANCE"] = {},
		["THORN_ASSERTOR"] = {},
		["VENGEANCE_STAR_DREADNOUGHT"] = {},
		["VISCOUNT_STAR_DEFENDER"] = {},
		["WEDGE_LUSANKYA"] = {},
		["X1_EXECUTOR"] = {},
		["ZSINJ_IRON_FIST_EXECUTOR"] = {},
		["IMPERIAL_I_STAR_DESTROYER"] = {
			object_type_name = "Imperial_I_Star_Destroyer",
			display_name = "Imperial I Star Destroyer",
			is_tr_supported = false,
			damage_data = {
				MAX_HEALTH = 8106,
				MAX_SHIELD = 8000,
				HARDPOINT_HEALTH = 386,
				HARDPOINT_LIST = {
					"HP_Star_Destroyer_Weapon_01",
					"HP_Star_Destroyer_Weapon_02",
					"HP_Star_Destroyer_Weapon_03",
					"HP_Star_Destroyer_Weapon_04",
					"HP_Star_Destroyer_Weapon_05",
					"HP_Star_Destroyer_Weapon_06",
					"HP_Star_Destroyer_Weapon_07",
					"HP_Star_Destroyer_Weapon_08",
					"HP_Star_Destroyer_Weapon_09",
					"HP_Star_Destroyer_Weapon_10",
					"HP_Star_Destroyer_Weapon_11",
					"HP_Star_Destroyer_Weapon_12",
					"HP_Star_Destroyer_Weapon_13",
					"HP_Star_Destroyer_Weapon_14",
					"HP_Star_Destroyer_Weapon_15",
					"HP_Star_Destroyer_Weapon_16",
					"HP_Star_Destroyer_Weapon_17",
					"HP_Star_Destroyer_Weapon_18",
					"HP_Star_Destroyer_Weapon_19"
				}
			}
		},
		["IMPERIAL_II_STAR_DESTROYER"] = {
			object_type_name = "Imperial_II_Star_Destroyer",
			display_name = "Imperial II Star Destroyer",
			is_tr_supported = false,
			damage_data = {
				MAX_HEALTH = 8160,
				MAX_SHIELD = 8500,
				HARDPOINT_HEALTH = 408,
				HARDPOINT_LIST = {
					"HP_Star_Destroyer_2_Weapon_01",
					"HP_Star_Destroyer_2_Weapon_02",
					"HP_Star_Destroyer_2_Weapon_03",
					"HP_Star_Destroyer_2_Weapon_04",
					"HP_Star_Destroyer_2_Weapon_05",
					"HP_Star_Destroyer_2_Weapon_06",
					"HP_Star_Destroyer_2_Weapon_07",
					"HP_Star_Destroyer_2_Weapon_08",
					"HP_Star_Destroyer_2_Weapon_09",
					"HP_Star_Destroyer_2_Weapon_10",
					"HP_Star_Destroyer_2_Weapon_11",
					"HP_Star_Destroyer_2_Weapon_12",
					"HP_Star_Destroyer_2_Weapon_13",
					"HP_Star_Destroyer_2_Weapon_14",
					"HP_Star_Destroyer_2_Weapon_15",
					"HP_Star_Destroyer_2_Weapon_16",
					"HP_Star_Destroyer_2_Weapon_17",
					"HP_Star_Destroyer_2_Weapon_18"
				}
			}
		},
		["THRAWN_GRAND_GREY_WOLF"] = {
			object_type_name = "Thrawn_Grand_Grey_Wolf",
			display_name = "Thrawn's Grey Wolf",
			is_tr_supported = false
		}
	}
}

local unit_data_cache = {}

function PersistentDamageLibrary.GetUnitData(object_type_name)
	if type(object_type_name) ~= "string" then
		error("Persistent damage object type name must be a string")
	end

	local normalized_name = string.upper(object_type_name)
	if unit_data_cache[normalized_name] ~= nil then
		return unit_data_cache[normalized_name]
	end

	local unit_data = PersistentDamageLibrary.units[normalized_name]
	if unit_data == nil then
		return nil
	end

	local result = {
		object_type_name = unit_data.object_type_name or normalized_name,
		repair_data = unit_data.repair_data or {},
		is_tr_supported = unit_data.is_tr_supported ~= false,
		display_name = unit_data.display_name,
		damage_data = unit_data.damage_data
	}
	unit_data_cache[normalized_name] = result
	return result
end

function PersistentDamageLibrary.GetObjectTypeNames()
	local object_type_names = {}
	for object_type_name, _ in pairs(PersistentDamageLibrary.units) do
		local unit_data = PersistentDamageLibrary.GetUnitData(object_type_name)
		table.insert(object_type_names, unit_data.object_type_name)
	end
	return object_type_names
end

function PersistentDamageLibrary.GetDamageData(source_unit_name)
	if type(source_unit_name) ~= "string" then
		error("Persistent damage source type name must be a string")
	end

	local unit_data = PersistentDamageLibrary.GetUnitData(source_unit_name)
	if unit_data ~= nil and unit_data.damage_data ~= nil then
		return unit_data.damage_data
	end
	return require("hardpoint-lists/" .. string.upper(source_unit_name))
end

function PersistentDamageLibrary.GetGlobalKey(type_name, object_id)
	if type(type_name) ~= "string" or object_id == nil then
		error("Persistent damage keys require a type name and object ID")
	end

	return "PERSISTENT_DAMAGE_" .. string.upper(type_name) .. "_" .. tostring(object_id)
end

PersistentDamageLibrary[1] = {}
for object_type_name, unit_data in pairs(PersistentDamageLibrary.units) do
	if unit_data.is_tr_supported ~= false then
		PersistentDamageLibrary[1][object_type_name] = unit_data.repair_data or {}
	end
end

return PersistentDamageLibrary
