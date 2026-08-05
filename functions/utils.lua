function play_sound(sound_code, per, vol, loop)
    G.ARGS.play_sound = G.ARGS.play_sound or {}
    G.ARGS.play_sound.type = 'sound'
    G.ARGS.play_sound.time = 0
    G.ARGS.play_sound.crt = 0
    G.ARGS.play_sound.sound_code = sound_code
    G.ARGS.play_sound.per = per
    G.ARGS.play_sound.vol = vol
    G.ARGS.play_sound.pitch_mod = 0
    G.ARGS.play_sound.state = 0
    G.ARGS.play_sound.loop = loop
    G.ARGS.play_sound.sound_settings = G.SETTINGS.SOUND
    G.SOUND_MANAGER.channel:push(G.ARGS.play_sound)
end

--Updates all display information for all displays for a given screenmode. Returns the key for the resolution option cycle
--
---@param screenmode string optional arg for one of 'Windowed', 'Fullscreen', or 'Borderless'
---@param display number optional arg to match fullscreen resolution with only the current display
function GET_DISPLAYINFO(screenmode, display)
    --default the display to the current display, otherwise we need to return all available modes for the selected display
    display = display or G.SETTINGS.WINDOW.selcted_display or 1

    --default to current mode/'windowed', otherwise return all available options for specified mode
    screenmode = screenmode or G.SETTINGS.WINDOW.screenmode or 'Windowed'

    --Get a count of the connected displays and iterate through them to update our window setting options accordingly
    local display_count = love.window.getDisplayCount()
    local res_option = 1 --This is the mode that the fullscreen option will default to for resolution, if we can find it in the list for the current monitor
    local realw, realh = love.window.getMode() --the actual render resolution the window is currently using
    local current_res_values = {w = realw, h = realh}

    --reset names to populate for displays
    G.SETTINGS.WINDOW.display_names = {}

    for i = 1, display_count do
        --reset the screen resolution table for this display and set the name
        G.SETTINGS.WINDOW.DISPLAYS[i] = {}
        G.SETTINGS.WINDOW.DISPLAYS[i].screen_resolutions = {
            strings = {},
            values = {},
        }
        G.SETTINGS.WINDOW.display_names[i] = ''..i

        --Get the render resolution and desktop resolution, this is a workaround to a known OpenGL issue where windows doesn't supply the correct DPI scaling factor
        local render_w, render_h = love.window.getDesktopDimensions(i)
        local unscaled_dims = love.window.getFullscreenModes(i)[1]

        --determine the DPI scale here, this can be used to determine the actual render resolution per display
        G.SETTINGS.WINDOW.DISPLAYS[i].DPI_scale = 1--math.floor((0.5*unscaled_dims.width/render_w + 0.5*unscaled_dims.height/render_h)*500 + 0.5)/500
        G.SETTINGS.WINDOW.DISPLAYS[i].MONITOR_DIMS = unscaled_dims

        if screenmode == 'Fullscreen' then --Iterate through all possible screenmodes and populate the screen_resolutions table
            --if the real resolution of the window is found, make sure we return that value
            for _, v in ipairs(love.window.getFullscreenModes(i)) do
                local _w, _h = v.width*G.SETTINGS.WINDOW.DISPLAYS[i].DPI_scale, v.height*G.SETTINGS.WINDOW.DISPLAYS[i].DPI_scale
                if _w <= G.SETTINGS.WINDOW.DISPLAYS[i].MONITOR_DIMS.width and _h <= G.SETTINGS.WINDOW.DISPLAYS[i].MONITOR_DIMS.height then
                    G.SETTINGS.WINDOW.DISPLAYS[i].screen_resolutions.strings[#G.SETTINGS.WINDOW.DISPLAYS[i].screen_resolutions.strings+1] = ''..v.width..' X '..v.height
                    G.SETTINGS.WINDOW.DISPLAYS[i].screen_resolutions.values[#G.SETTINGS.WINDOW.DISPLAYS[i].screen_resolutions.values+1] = {w = v.width, h = v.height}
                    if i == G.SETTINGS.WINDOW.selected_display and i == display and current_res_values.w == v.width and current_res_values.h == v.height then
                        res_option = #G.SETTINGS.WINDOW.DISPLAYS[i].screen_resolutions.values
                    end
                end
            end
        elseif screenmode == 'Windowed' then 
            G.SETTINGS.WINDOW.DISPLAYS[i].screen_resolutions.strings[1] = '-'
            G.SETTINGS.WINDOW.DISPLAYS[i].screen_resolutions.values[1] = {w = 1280, h = 720}
        elseif screenmode == 'Borderless' then
            G.SETTINGS.WINDOW.DISPLAYS[i].screen_resolutions.strings[1] =
            ''..G.SETTINGS.WINDOW.DISPLAYS[i].MONITOR_DIMS.width/G.SETTINGS.WINDOW.DISPLAYS[i].DPI_scale..' X '
            ..G.SETTINGS.WINDOW.DISPLAYS[i].MONITOR_DIMS.height/G.SETTINGS.WINDOW.DISPLAYS[i].DPI_scale
            G.SETTINGS.WINDOW.DISPLAYS[i].screen_resolutions.values[1] = current_res_values
        end
    end
    return res_option
end

function get_object_at_pos(x, y, exclude)
    local return_object = {}
    for _, content in pairs(G.SCENE.objects) do
        local continue = false
        for i, v in pairs(exclude) do
            if content == v then
                continue = true
            end
        end
        if continue == false then
            if (x < content.x + content.sizex and x > content.x - content.sizex and
                y < content.y + content.sizey and y > content.y - content.sizey) then
                table.insert(return_object, content)
            end
        end
    end

    return (#return_object > 0 and return_object) or nil
end

function raycast(init_pos, direction, params)
    local endpoint = {x = init_pos.x + direction.x, y = init_pos.y + direction.y}
    local ray_hitted = false
    local ray_result = {}

    local step = 1
    local accum_x = init_pos.x < endpoint.x and step or -step
    local accum_y = init_pos.y < endpoint.y and step or -step

    for i = init_pos.x, endpoint.x, accum_x do
        for j = init_pos.y, endpoint.y, accum_y do
            local object = get_object_at_pos(i, j)
            if params and params.exclude then
                for key, value in pairs(params.exclude) do
                    if object == value then
                        object = nil
                    end
                end
            end
            if object then
                ray_result.Instance = object
                ray_hitted = true
                break
            end
        end
    end

    print((ray_hitted and "RAYCAST HITTED") or "RAYCAST DID NOT HIT")

    return (ray_hitted and ray_result) or nil
end

function move_object(object, newx, newy, isteleport)
    if isteleport == true then
        object.x = newx
        object.y = newy
        return
    end
    local newxy = collision_check(object, newx, newy)
    object.x = newxy.x
    object.y = newxy.y
    if object.sprite then
        object.sprite.VT.x = object.x / (G.TILESIZE*G.TILESCALE)
        object.sprite.VT.y = object.y / (G.TILESIZE*G.TILESCALE)
        -- print(object.sprite.VT.x, object.sprite.VT.y)
    end
end

function get_object_size(obj)
    if obj.sprite then
        return {
            x = obj.sprite.VT.w * G.TILESIZE * G.TILESCALE * obj.sprite.VT.scale,
            y = obj.sprite.VT.h * G.TILESIZE * G.TILESCALE * obj.sprite.VT.scale
        }
    end
    return {x = obj.sizex or 32, y = obj.sizey or 32}
end

function collision_check(obj, x, y)
    local last_x = obj.x
    local last_y = obj.y

    local size = get_object_size(obj)
    local calculated_x = 1000 - size.x
    local calculated_y = 650 - size.y

    -- print(x, calculated_x, y, calculated_y)

    local return_x = (x < 0 and 0) or (x >= calculated_x and calculated_x) or x
    local return_y = (y < 0 and 0) or (y >= calculated_y and calculated_y) or y

    -- if Vector_Len({x = obj.x - x, y = obj.y - y}) >= 100 then
        -- local ray = raycast({x = obj.x, y = obj.y}, {x = obj.x - x, y = obj.y - y}, {exclude = {player}})
        -- if ray then
        --     return_x = last_x
        --     return_y = last_y
        -- end
    -- else

    if return_y == calculated_y then
        if not obj.colliding then obj.colliding = {} end
        obj.colliding.down = true
    else
        if obj.colliding and obj.colliding.down then
            obj.colliding.down = nil
        end
    end

    local colliding_objects = get_object_at_pos(x, y, {player})
    if colliding_objects then
        return_x = last_x
        return_y = last_y

        for i,v in pairs(colliding_objects) do
            for key,j in pairs(v) do
                print(key, j)
            end
        end
    end
    -- end

    return {x = return_x, y = return_y}
end

function Vector_Dist(trans1, trans2, mid)
    local x = trans1.x - trans2.x + (mid and 0.5*(trans1.w-trans2.w) or 0)
    local y = trans1.y - trans2.y + (mid and 0.5*(trans1.h-trans2.h) or 0)
    return math.sqrt((x)*(x) + (y)*(y))
end

function Vector_Len(trans1)
    return math.sqrt((trans1.x)*(trans1.x) + (trans1.y)*(trans1.y))
end

function Vector_Sub(trans1, trans2)
    return {x = trans1.x - trans2.x, y = trans1.y - trans2.y}
end

function EMPTY(t)
    if not t then return {} end
    for k, v in pairs(t) do
        t[k] = nil
    end
    return t
end

function reset_drawhash()
    G.DRAW_HASH = EMPTY(G.DRAW_HASH)
end

function add_to_drawhash(obj)
    if obj then
        G.DRAW_HASH[#G.DRAW_HASH+1] = obj
    end
end

function prep_draw(moveable, scale, rotate, offset)
    love.graphics.push()
    love.graphics.scale(G.TILESCALE*G.TILESIZE)
    love.graphics.translate(
        moveable.VT.x+moveable.VT.w/2 + (offset and offset.x or 0) + ((moveable.layered_parallax and moveable.layered_parallax.x) or ((moveable.parent and moveable.parent.layered_parallax and moveable.parent.layered_parallax.x)) or 0),
        moveable.VT.y+moveable.VT.h/2 + (offset and offset.y or 0) + ((moveable.layered_parallax and moveable.layered_parallax.y) or ((moveable.parent and moveable.parent.layered_parallax and moveable.parent.layered_parallax.y)) or 0))
    if moveable.VT.r ~= 0 or moveable.juice or rotate then love.graphics.rotate(moveable.VT.r + (rotate or 0)) end
    love.graphics.translate(
        -scale*moveable.VT.w*(moveable.VT.scale)/2,
        -scale*moveable.VT.h*(moveable.VT.scale)/2)
    love.graphics.scale(moveable.VT.scale*scale)
end


function ease_value(ref_table, ref_value, mod, floored, timer_type, not_blockable, delay, ease_type)
    mod = mod or 0

    G.E_MANAGER:add_event(Event({
        trigger = 'ease',
        blockable = (not_blockable == false),
        blocking = false,
        ref_table = ref_table,
        ref_value = ref_value,
        ease_to = ref_table[ref_value] + mod,
        timer = timer_type,
        delay =  delay or 0.3,
        type = ease_type or nil,
        func = (function(t) if floored then return math.floor(t) else return t end end)
    }))
end

function get_random_position_in_circle(center_x, center_y, radius)
    local angle = math.random() * 2 * math.pi
    local r = math.sqrt(math.random()) * radius
    return {
        x = center_x + math.cos(angle) * r,
        y = center_y + math.sin(angle) * r
    }
end

function lerp(a, b, t)
    return a + (b - a) * t
end

function clamp(value, min, max)
    return math.max(min, math.min(max, value))
end

function angle_diff(a, b)
    local diff = (b - a) % (2 * math.pi)
    if diff > math.pi then diff = diff - 2 * math.pi end
    return diff
end
