
local item_sprites = {"inserter", "transport-belt", "stone-furnace", "assembling-machine-3", "storage-chest", "sulfur", "utility-science-pack", "laser-turret"}

local function initialize_storage(player) 
    storage.players[player.index] = {controls_active = true, button_count = 0}
end

local function build_sprite_buttons(player)
    local player_storage = storage.players[player.index]

    local button_table = player.gui.relative.my_main.content_frame.button_frame.button_table
    button_table.clear()

    local number_of_buttons = player_storage.button_count
    for i = 1, number_of_buttons do
        local sprite_name = item_sprites[i]
        button_table.add{type="sprite-button", sprite=("item/" .. sprite_name), style="slot_button"}
    end
end

local function build_interface(player)

    
    local player_storage = storage.players[player.index]

    local anchor = {gui = defines.relative_gui_type.decider_combinator_gui, position=defines.relative_gui_position.left}

    local frame = player.gui.relative.add{type="frame", name="my_main", anchor=anchor}

    frame.add{type="label", caption="hello World"}
    local content_frame = frame.add{type="frame", name="content_frame", direction="vertical"}
    local controls_flow = content_frame.add{type="flow", name="controls_flow", direction="horizontal"}

    local button_caption = (player_storage.controls_active) and {"", "deactivate"} or {"", "activate"}
    controls_flow.add{type="button", name="ugg_controls_toggle", caption=button_caption}

    local initial_button_count = player_storage.button_count
    controls_flow.add{type="slider", name="ugg_controls_slider", value=initial_button_count, minimum_value=0, maximum_value=#item_sprites, style="notched_slider", enabled=player_storage.controls_active}
    controls_flow.add{type="textfield", name="ugg_controls_textfield", text=tostring(initial_button_count), numeric=true, allow_decimal=false, allow_negative=false, enabled=player_storage.controls_active}

    local button_frame = content_frame.add{type="frame", name="button_frame", direction="horizontal"}
    button_frame.add{type="table", name="button_table", column_count=#item_sprites, style="filter_slot_table"}
    build_sprite_buttons(player)

end

local function delete_interface(player)
    player.gui.relative.my_main.destroy()
end


script.on_event(defines.events.on_player_created, function(event)


    local player = game.get_player(event.player_index)
    initialize_storage(player)

end)



local function init()
    storage.players = {}

    for _, player in pairs(game.players) do
        initialize_storage(player)
        build_interface(player)
    end

end


script.on_event(defines.events.on_player_joined_game, function(event)
    local player = game.get_player(event.player_index)

    build_interface(player)
end)

script.on_event(defines.events.on_gui_opened, function(event)
    local player =game.get_player(event.player_index)

    delete_interface(player)
    build_interface(player)

end)

script.on_event(defines.events.on_gui_click, function(event)
    if event.element.name == "ugg_controls_toggle" then

    elseif event.element.tags.action == "ugg_select_button" then
        local player = game.get_player(event.player_index)
        local player_storage = storage.players[player.index]

        local clicked_item_name = event.element.tags.item_name
        player_storage.selected_item = clicked_item_name

        build_sprite_buttons(player)
    end
end)

script.on_init(function()

    storage.players = {}

end)

script.on_event(defines.events.on_player_removed, function(event)
    storage.players[event.player_index] = nil
end)