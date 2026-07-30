


local SIGNAL_COUNT = 10

local function initialize_storage(player) 
    storage.players[player.index] = {visible = false, favorites = {}, window_location = {x = 400, y = 250}}

    for i = 1, SIGNAL_COUNT do
        storage.players[player.index].favorites[i] = nil
    end
end


local function destroy_gui(player) 
    local gui = player.gui.screen.favorite_signals
    
    if gui then
        local player_storage = storage.players[player.index]

        player_storage.window_location = gui.location

        gui.destroy()

    end
end

local function build_gui(player) 
    local gui = player.gui.screen.favorite_signals

    if player.gui.screen.favorite_signals then
        return
    end

    local frame = player.gui.screen.add{
        type = "frame",
        name = "favorite_signals",
        caption = {"", "Favorite Signals"},
        direction = "horizontal"
    }

    frame.location = storage.players[player.index].window_location

    local table = frame.add{type="table", name="fav_signal_table", column_count=5, direction="horizontal"}
    table.style.horizontal_align="center"

    local player_storage = storage.players[player.index]
    for i = 1, SIGNAL_COUNT do
        table.add{type="choose-elem-button", name="favorite_signal_slot_"..i, elem_type="signal", signal=player_storage.favorites[i]}
    end
end

local function delete_interface(player)
    for _, gui_type in pairs(anchors) do
        player.gui.relative["fav-signal_frame_" .. gui_type].destroy()
    end
end


script.on_event(defines.events.on_player_joined_game, function(event)

end)

script.on_event(defines.events.on_lua_shortcut, function(event)

    if event.prototype_name ~= "favorite-signals" then
        return
    end

    local player = game.get_player(event.player_index)
    local player_storage = storage.players[player.index]

    player.set_shortcut_toggled("favorite-signals", not player_storage.visible)

    local is_toggled = player.is_shortcut_toggled("favorite-signals")
    player_storage.visible = is_toggled

    if is_toggled then
        build_gui(player)
    else
        destroy_gui(player)
    end
end)


script.on_event(defines.events.on_gui_elem_changed, function(event)

    game.print(event.element.name)

    local elem = event.element
    if not elem.valid then return end

    if not elem.name:match("^favorite_signal_slot") then
        return
    end

    local index = tonumber(elem.name:match("(%d+)$"))

    local player_storage = storage.players[event.player_index]
    local selected_signal = elem.elem_value

    game.print({"", selected_signal.name})

    player_storage.favorites[index] = selected_signal

end)

script.on_init(function()

    storage.players = {}

end)


script.on_event(defines.events.on_player_created, function(event)
    local player = game.get_player(event.player_index)
    initialize_storage(player)
end)

script.on_event(defines.events.on_player_removed, function(event)
    storage.players[event.player_index] = nil
end)