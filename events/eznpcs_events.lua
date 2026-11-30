local eznpcs_events = {}
local eznpcs = require('scripts/ezlibs-scripts/eznpcs/eznpcs')
local ezmemory = require('scripts/ezlibs-scripts/ezmemory')
local ezmystery = require('scripts/ezlibs-scripts/ezmystery')
local ezfarms = require('scripts/ezlibs-scripts/ezfarms')
local ezweather = require('scripts/ezlibs-scripts/ezweather')
local ezwarps = require('scripts/ezlibs-scripts/ezwarps/main')
local ezencounters = require('scripts/ezlibs-scripts/ezencounters/main')
local helpers = require('scripts/ezlibs-scripts/helpers')
local ezbus = require('scripts/ezlibs-scripts/ezbus')
local ezexplosions = require('scripts/ezlibs-scripts/ezexplosions')
local ezquests = require('scripts/ezlibs-scripts/ezquests')
local LibPlugin = require('scripts/ezlibs-custom/nebulous-liberations/main')

local sfx = {
    hurt = '/server/assets/ezlibs-assets/sfx/hurt.ogg',
    item_get = '/server/assets/ezlibs-assets/sfx/item_get.ogg',
    recover = '/server/assets/ezlibs-assets/sfx/recover.ogg',
    card_error = '/server/assets/ezlibs-assets/ezfarms/card_error.ogg'
}

local event1 = {
    name = "Punch",
    action = function(npc, player_id, dialogue, relay_object)
        return async(function()
            local player_mugshot = Net.get_player_mugshot(player_id)
            local next_dialogues = helpers.extract_numbered_properties(dialogue,"Next ")
            Net.play_sound_for_player(player_id, sfx.hurt)
            await(Async.message_player(player_id, "owchie!", player_mugshot.texture_path, player_mugshot.animation_path))
            return first_value_from_table(next_dialogues)
        end)
    end
}

eznpcs.add_event(event1)

local event_snow = {
    name = "Snow",
    action = function(npc, player_id, dialogue, relay_object)
        return async(function()
            local area_id = Net.get_player_area(player_id)
            ezweather.start_snow_in_area(area_id)
            return dialogue.custom_properties["Next 1"]
        end)
    end
}
eznpcs.add_event(event_snow)


local event2 = {
    name = "Buy Gravy",
    action = function(npc, player_id, dialogue)
        return async(function()
            if ezmemory.spend_player_money(player_id, 300) then
                Net.play_sound_for_player(player_id, sfx.item_get)
                await(Async.message_player(player_id, "Got net gravy!"))
                return dialogue.custom_properties["Got Gravy"]
            else
                return dialogue.custom_properties["No Gravy"]
            end
        end)
    end
}
eznpcs.add_event(event2)

local event3 = {
    name = "Drink Gravy",
    action = function(npc, player_id, dialogue, relay_object)
        return async(function()
            local player_mugshot = Net.get_player_mugshot(player_id)
            Net.play_sound_for_player(player_id, sfx.recover)
            Net.message_player(player_id, "\x01...\x01mmm gravy yum", player_mugshot.texture_path, player_mugshot.animation_path)
            return dialogue.custom_properties["Next 1"]
        end)
    end
}
eznpcs.add_event(event3)

local event4 = {
    name = "Cafe Counter Check",
    action = function(npc, player_id, dialogue, relay_object)
        return async(function()
            if relay_object then
                return dialogue.custom_properties["Counter Chat"]
            else
                return dialogue.custom_properties["Direct Chat"]
            end
        end)
    end
}
eznpcs.add_event(event4)

local gift_zenny = {
    name = "Gift Monies",
    action = function(npc, player_id, dialogue)
        return async(function()
            local zenny_amount = tonumber(dialogue.custom_properties["Amount"])
            ezmemory.spend_player_money(player_id, -zenny_amount)
            Net.play_sound_for_player(player_id, sfx.item_get)
            await(Async.message_player(player_id, "Got " .. zenny_amount .. "$!"))
            return dialogue.custom_properties["Next 1"]
        end)
    end
}
eznpcs.add_event(gift_zenny)

local deal_damage = {
    name = "Damage",
    action = function(npc, player_id, dialogue)
        return async(function()
            local damage_amount = tonumber(dialogue.custom_properties["Amount"])
            local player_hp = tonumber(Net.get_player_health(player_id))
            local new_hp = player_hp - damage_amount
            Net.play_sound_for_player(player_id, sfx.hurt)
            await(Async.message_player(player_id, "Took " .. damage_amount .. " damage!\n new hp =" .. new_hp))
            Net.set_player_health(player_id, new_hp)
            return dialogue.custom_properties["Next 1"]
        end)
    end
}
--Play warp animation on relay_object then hide it from that player
local warp_npc = {
    name = "warp_npc",
    action = function(npc, player_id, dialogue, relay_object)

        return async(function()

            local area_id = Net.get_player_area(player_id)
            Net.provide_asset(area_id, "/server/assets/teleporter.png")
            Net.provide_asset(area_id, "/server/assets/teleporter.animation")

            --Create a bot at the relay object location        
            local warp_in_effect_id = "warp_in_effect_"..relay_object.id
            print('spawning log in effect bot')
            Net.create_bot(warp_in_effect_id, {
                warp_in = false,
                texture_path = "/server/assets/teleporter.png",
                animation_path = "/server/assets/teleporter.animation",
                area_id = area_id,
                x = relay_object.x-.02,
                y = relay_object.y-.02,
                z = relay_object.z
            })

            --Hide the relay object from the player interacting and play the warp animation
            ezmemory.hide_object_from_player(player_id, area_id, relay_object.id)
            --For Testing
            --ezmemory.hide_object_from_player_till_disconnect(player_id, area_id, relay_object.id)
            Net.animate_bot(warp_in_effect_id, "JACK_OUT", false)
            Net.play_sound_for_player(player_id, '/server/assets/teleport.ogg')
            --sleep so that animation plays before bot is removed
            Async.sleep(0.25).and_then(function()
            Net.remove_bot(warp_in_effect_id)
            
            --Move to the next dialogue if there is one
            if dialogue.custom_properties["Next 1"] == nil then
                return
            else
                return dialogue.custom_properties["Next 1"]
            end

            end)
        end)
    end
}

local liberation_item_list = {
	{n="HeroSwrd",d="A Hero Sword Chip. Use it in Liberations!"},
	{n="WideSwrd",d="A Wide Sword Chip. Use it in Liberations!"},
	{n="OldSaber",d="A Saber projection hilt, scarred with age. Use it in Liberations!"},
	{n="HevyShld",d="A heavy shield, great for defense. Use it in Liberations!"},
	{n="HexScyth",d="A wicked scythe which cleaves most anything. Use it in Liberations!"},
	{n="NumGadgt",d="A gadget that's constantly calculating outcomes. Use it in Liberations!"},
	{n="GutsHamr",d="A hammer that takes guts to wield. Use it in Liberations!"},
	{n="ShdwShoe",d="Delicate shoes that let you walk on air. Wear them in Liberations!"}
}

local RematchProgEvent = {
	name = "Refight Liberation",
	action = function(npc, player_id, dialogue, relay_object)
		return async(function()
			return LibPlugin.start_game_for_player(player_id, dialogue.custom_properties["Liberation Map"])
		end)
	end
}

local GrantLiberationAbility = {
	name = "Grant Liberation Mission Ability",
	action = function(npc, player_id, dialogue, relay_object)
		return async(function()
			for i = 1, #liberation_item_list, 1 do
				ezmemory.create_or_update_item(liberation_item_list[i].n, liberation_item_list[i].d, true)
				local item_count = ezmemory.count_player_item(player_id, liberation_item_list[i].n)
				if item_count > 0 then ezmemory.remove_player_item(player_id, liberation_item_list[i].n, item_count) end
			end

			if dialogue.custom_properties["Ability Item"] ~= nil then ezmemory.give_player_item(player_id, dialogue.custom_properties["Ability Item"], 1) end
		end)
	end
}

eznpcs.add_event(deal_damage)
eznpcs.add_event(GrantLiberationAbility)
eznpcs.add_event(RematchProgEvent)
eznpcs.add_event(warp_npc)
