require("deepcore/std/class")
require("eawx-util/StoryUtil")
CONSTANTS = ModContentLoader.get("GameConstants")
require("eawx-util/Sort")

---@class GalacticStatDisplay
GalacticStatDisplay = class()

---@param galactic_conquest GalacticConquest
function GalacticStatDisplay:new(galactic_conquest)
    self.galactic_conquest = galactic_conquest
    self.persistent_damage_library = require("hardpoint-lists/PersistentDamageLibrary")
    self.display_name_library = require("DisplayNameLibrary")
    self.persistent_damage_types = {}
    for _, object_name in ipairs(self.persistent_damage_library.GetObjectTypeNames()) do
        self.persistent_damage_types[string.upper(object_name)] = object_name
    end
    self.id = string.lower(GlobalValue.Get("MOD_ID"))

    local plot_name = StoryUtil.PlayerAgnosticPlots.Galactic
    local plot = Get_Story_Plot(plot_name)
    --DebugMessage("GalacticStatDisplay::new -- story plot is %s", tostring(plot))

    local stat_display_click_event = plot.Get_Event("Stat_Display_Clicked")
    stat_display_click_event.Set_Reward_Parameter(1, self.galactic_conquest.HumanPlayer.Get_Faction_Name())

    ---@private
    self.stat_display_event = plot.Get_Event("Show_Stat_Display")
    --DebugMessage("GalacticStatDisplay::new -- stat display event is %s", tostring(self.stat_display_event))

    crossplot:subscribe("FACTION_DISPLAY_NAME_CHANGE", self.faction_display_name_change, self)
end

function GalacticStatDisplay:update()
    DebugMessage("GalacticStatDisplay::update -- update started")
    self.stat_display_event.Clear_Dialog_Text()

    self.stat_display_event.Add_Dialog_Text("TEXT_DOCUMENTATION_BODY_SEPARATOR")
    self.stat_display_event.Add_Dialog_Text("Economic Structures:")
    self.stat_display_event.Add_Dialog_Text("TEXT_DOCUMENTATION_BODY_SEPARATOR")
    
    if Find_Player("local") == Find_Player("HUTT_CARTELS") then
        self.stat_display_event.Add_Dialog_Text(
            "STAT_CANTINA_COUNT",
            EvaluatePerception("Cantina_Count", self.galactic_conquest.HumanPlayer)
        )
    else
        self.stat_display_event.Add_Dialog_Text(
            "STAT_TAX_COUNT",
            EvaluatePerception("Tax_Count", self.galactic_conquest.HumanPlayer)
        )
    end
    
    self.stat_display_event.Add_Dialog_Text(
        "STAT_MINES_COUNT",
        EvaluatePerception("Mines_Count", self.galactic_conquest.HumanPlayer)
    )

    self.stat_display_event.Add_Dialog_Text(
        "STAT_TRADESTATION_COUNT",
        EvaluatePerception("Tradestation_Count", self.galactic_conquest.HumanPlayer)
    )

    self.stat_display_event.Add_Dialog_Text(
        "STAT_REKLAM_COUNT",
        EvaluatePerception("Reklam_Count", self.galactic_conquest.HumanPlayer)
    )
    
    self.stat_display_event.Add_Dialog_Text("TEXT_NONE")
    
    self.stat_display_event.Add_Dialog_Text("TEXT_DOCUMENTATION_BODY_SEPARATOR")
    self.stat_display_event.Add_Dialog_Text("Persistent ship health:")
    self.stat_display_event.Add_Dialog_Text("TEXT_DOCUMENTATION_BODY_SEPARATOR")
    local entries = {}
    local label_counts = {}
    for normalized_type_name, object_type_name in pairs(self.persistent_damage_types) do
        local objects = Find_All_Objects_Of_Type(object_type_name)
        if objects == nil then
            objects = {}
        end
        if type(objects) ~= "table" then
            DebugMessage("GalacticStatDisplay: failed to enumerate %s", object_type_name)
        else
            for _, object in pairs(objects) do
                if TestValid(object) then
                    local owner = object.Get_Owner()
                    if owner ~= nil and owner.Is_Human() then
                        local object_id = object.Get_Object_ID()
                        if object_id ~= nil then
                            local canonical_type_name = string.upper(object.Get_Type().Get_Name())
                            local damage_key = self.persistent_damage_library.GetGlobalKey(canonical_type_name, object_id)
                            local instance_name = object.Get_Name()
                            local current_health = GlobalValue.Get(damage_key)
                            local health_text = "100%%"

                            if current_health ~= nil then
                                if type(current_health) == "number" then
                                    health_text = tostring(current_health) .. "%%"
                                else
                                    DebugMessage("GalacticStatDisplay: invalid ship health value %s", damage_key)
                                    health_text = "Unknown"
                                end
                            end

                            local unit_data = self.persistent_damage_library.GetUnitData(canonical_type_name)
                            local type_display_name = (unit_data and unit_data.display_name)
                                or self.display_name_library[canonical_type_name]
                                or normalized_type_name
                            local display_name = type_display_name
                            if type(instance_name) == "string"
                                and instance_name ~= ""
                                and instance_name ~= type_display_name
                                and string.upper(instance_name) ~= canonical_type_name then
                                display_name = type_display_name .. ", " .. instance_name
                            end

                            label_counts[display_name] = (label_counts[display_name] or 0) + 1
                            table.insert(entries, {
                                label = display_name,
                                health = health_text,
                                object_id = object_id
                            })
                        else
                            DebugMessage("GalacticStatDisplay: %s has no galactic object ID", normalized_type_name)
                        end
                    end
                end
            end
        end
    end

    table.sort(entries, function(first, second)
        if first.label == second.label then
            return tostring(first.object_id) < tostring(second.object_id)
        end
        return first.label < second.label
    end)

    for _, entry in ipairs(entries) do
        local label = entry.label
        if label_counts[label] > 1 then
            label = label .. " [" .. tostring(entry.object_id) .. "]"
        end
        self.stat_display_event.Add_Dialog_Text(label .. ": " .. entry.health)
    end
    
    self.stat_display_event.Add_Dialog_Text("TEXT_NONE")
    self.stat_display_event.Add_Dialog_Text("TEXT_DOCUMENTATION_BODY_SEPARATOR")

    self.stat_display_event.Add_Dialog_Text("STAT_FACTIONS")

    local number_of_planets_per_faction = self.galactic_conquest.Number_Of_Owned_Planets_By_Faction

    for i, faction_name in ipairs(SortKeys(number_of_planets_per_faction,"desc")) do
        local number_of_owned_planets = number_of_planets_per_faction[faction_name]
        if number_of_owned_planets ~= 0 then
            local faction = Find_Player(faction_name)

            if not faction then
                DebugMessage("GalacticStatDisplay::update -- could not find faction %s", tostring(faction_name))
            end

            self.stat_display_event.Add_Dialog_Text("TEXT_DOCUMENTATION_BODY_SEPARATOR")
            self.stat_display_event.Add_Dialog_Text(CONSTANTS.ALL_FACTION_TEXTS[faction_name])
            self.stat_display_event.Add_Dialog_Text("STAT_PLANET_COUNT", number_of_owned_planets)

            local force_percentage = nil
            local income = nil
            local upkeep = nil
            local credits = nil
            local smuggling_income = nil

            if self:should_show(faction_name,"STAT_FORCE_PERCENT") then
                force_percentage = EvaluatePerception("Percent_Forces", faction)
                self.stat_display_event.Add_Dialog_Text("STAT_FORCE_PERCENT", force_percentage)
            end     

            if self:should_show(faction_name,"economic_stats") then
                income = EvaluatePerception("Current_Income", faction)
                self.stat_display_event.Add_Dialog_Text("STAT_INCOME", income)

                if faction == Find_Player("HUTT_CARTELS") then
                    smuggling_income = GlobalValue.Get("HUTT_SMUGGLING_INCOME")

                    if smuggling_income == nil then
                        smuggling_income = 0
                    end
                    self.stat_display_event.Add_Dialog_Text("STAT_INCOME_SMUGGLING", smuggling_income)
                end

                upkeep = tonumber(Dirty_Floor(EvaluatePerception("Total_Maintenance", faction)))
                self.stat_display_event.Add_Dialog_Text("STAT_UPKEEP", upkeep)

                credits = faction.Get_Credits()
                self.stat_display_event.Add_Dialog_Text("STAT_CREDITS", credits)
            end

            DebugMessage(
                "GalacticStatDisplay::update -- Faction %s, planets: %s, forces: %s, income %s, upkeep %s",
                faction_name,
                tostring(number_of_owned_planets),
                tostring(force_percentage),
                tostring(income),
                tostring(upkeep)
            )
        end
    end

    Story_Event("SHOW_STAT_DISPLAY")
end

function GalacticStatDisplay:should_show(faction_name,stat_name)
    --display no statistics beyond planet count for Neutral
    if faction_name == "NEUTRAL" then
        return false
    end
    
    --display force percent and planet count for factions with no AI
    if stat_name == "STAT_FORCE_PERCENT" then
        return true
    end
    
    --display no additional stats for factions with no AI
    if CONSTANTS.ALL_FACTIONS_AI[faction_name] == "None" then
        return false
    end
    
    return true
end

---@param player_name string (must be XML faction name)
---@param new_display_name string
---@param new_particle string (must be XML particle name)
function GalacticStatDisplay:faction_display_name_change(player_name, new_display_name, new_particle)
    if new_display_name then
        CONSTANTS.ALL_FACTION_TEXTS[player_name] = new_display_name
        CONSTANTS.ALL_FACTION_NAMES[player_name] = new_display_name
    end

    if new_particle then
        CONSTANTS.PARTICLES[player_name] = new_particle
    end
end
