Game = Object:extend()

function Game:init()
	G = self

	self:set_globals()
end

function Game:start_up()
	self.SOUND_MANAGER = {
		thread = love.thread.newThread("game/sound_manager.lua"),
		channel = love.thread.getChannel("sound_request"),
		load_channel = love.thread.getChannel("load_channel"),
	}
	self.SOUND_MANAGER.thread:start(1)

	local sound_loaded, prev_file = false, "none"
	while not sound_loaded and false do
		--Monitor the channel for any new requests
		local request = self.SOUND_MANAGER.load_channel:pop() -- Value from channel
		if request then
			--If the request is for an update to the music track, handle it here
			if request == "finished" then
				sound_loaded = true
			else
				prev_file = request
			end
		end
		love.timer.sleep(0.001)
	end

	self.SHADERS = {}
	local shader_files = love.filesystem.getDirectoryItems("resources/shaders")
	for k, filename in ipairs(shader_files) do
		local extension = string.sub(filename, -3)
		if extension == ".fs" then
			local shader_name = string.sub(filename, 1, -4)
			self.SHADERS[shader_name] = love.graphics.newShader("resources/shaders/" .. filename)
		end
	end

	self:set_render_settings()
	self.E_MANAGER = EventManager()

	local id = 0
	for key, value in pairs(self.SCENE.objects) do
		if not value.id then
			value.id = id
			id = id + 1
		end
	end

    self:init_game_objects()
    self:start_run()
end

function Game:set_render_settings()
	love.graphics.setDefaultFilter(
	    'nearest',
	    'nearest', 1)

	love.graphics.setLineStyle("rough")

    self.WINDOW = {
        width = 720,
        height = 920,
        scale = 1
    }

    love.window.setMode(self.WINDOW.width, self.WINDOW.height, {
        resizable = false,
        vsync = 1,
        fullscreen = false
    })

    self.asset_atli = {
        { name = "tile1", path = "resources/textures/tile1.png", px = 113, py = 57 },
        { name = "tile2", path = "resources/textures/tile2.png", px = 113, py = 57 },
        { name = "background", path = "resources/textures/background.png", px = 251, py = 210 },
        { name = "player", path = "resources/textures/player.png", px = 134, py = 184, target_size_x = 40, target_size_y = 64 },
    }

    for i = 1, #self.asset_atli do
        self.ASSET_ATLAS[self.asset_atli[i].name] = {}
        self.ASSET_ATLAS[self.asset_atli[i].name].name = self.asset_atli[i].name
        self.ASSET_ATLAS[self.asset_atli[i].name].image = love.graphics.newImage(self.asset_atli[i].path, {})
        self.ASSET_ATLAS[self.asset_atli[i].name].type = self.asset_atli[i].type
        self.ASSET_ATLAS[self.asset_atli[i].name].px = self.asset_atli[i].px
        self.ASSET_ATLAS[self.asset_atli[i].name].py = self.asset_atli[i].py
        if self.asset_atli[i].target_size_x then
            self.ASSET_ATLAS[self.asset_atli[i].name].scalex = self.asset_atli[i].target_size_x / self.ASSET_ATLAS[self.asset_atli[i].name].image:getWidth()
            self.ASSET_ATLAS[self.asset_atli[i].name].scaley = self.asset_atli[i].target_size_y / self.ASSET_ATLAS[self.asset_atli[i].name].image:getHeight()
        end
    end

    for _, v in pairs(G.I.SPRITE) do
        v:reset()
    end
end

function Game:start_run()
    play_sound("ambience", 1, 1, true)
end

function Game:init_game_objects()
    -- Фон
    self.background = Background()
    table.insert(self.SCENE.objects, self.background)

    self.player = Player(G.WINDOW.height / 2 - 70, G.WINDOW.width)
    table.insert(self.SCENE.objects, self.player)

    -- Создание врагов (спавнер)
    self.enemy_spawner = EnemySpawner()
    table.insert(self.SCENE.objects, self.enemy_spawner)

    -- Система пуль
    self.bullet_manager = BulletManager()
    table.insert(self.SCENE.objects, self.bullet_manager)

    -- Система частиц
    self.particle_manager = ParticleManager()
    table.insert(self.SCENE.objects, self.particle_manager)
end

function Game:update(dt)
    self.TIMERS.REAL = self.TIMERS.REAL + dt
    self.TIMERS.TOTAL = self.TIMERS.TOTAL + dt * (self.SPEEDFACTOR or 1)
    self.real_dt = dt
    self.E_MANAGER:update(self.real_dt)

    for i = #self.SCENE.objects, 1, -1 do
        local obj = self.SCENE.objects[i]
        if obj.update then
            obj:update(dt)
        end
        if obj.dead then
            table.remove(self.SCENE.objects, i)
        end
    end
    self:update_camera()
    -- Check for real-time keyboard inputs
    -- move_object(player, player.x, player.y + 500 * dt)
    --
    -- if love.keyboard.isDown("right") or love.keyboard.isDown("d") then
    --     move_object(player, player.x + player.speed * dt, player.y)
    -- elseif love.keyboard.isDown("left") or love.keyboard.isDown("a") then
    --     move_object(player, player.x - player.speed * dt, player.y)
    -- end
    --
    -- if love.keyboard.isDown("space") or love.keyboard.isDown("w") then
    --     if not G.ARGS.jump_cooldown and player.colliding and player.colliding.down == true then
    --         play_sound("jump", 1, 0.5)
    --         G.ARGS.jump_cooldown = true
    --         G.ARGS.jumping_magnitude = 5
    --         G.ARGS.jumping = true
    --         self.E_MANAGER:add_event(Event({
    --             trigger = "condition",
    --             func = function()
    --                 if player.colliding and player.colliding.down == true then
    --                     play_sound("fall", 1, 0.7)
    --                     G.ARGS.jumping = nil
    --                     G.ARGS.jump_cooldown = nil
    --                     return true
    --                 end
    --             end,
    --         }))
    --     end
    -- end
    --
    -- if G.ARGS.jumping == true then
    --     G.ARGS.jumping_magnitude = G.ARGS.jumping_magnitude - 20 * dt
    --     move_object(player, player.x, player.y - 500 * dt - G.ARGS.jumping_magnitude)
    -- end

    -- if love.keyboard.isDown("down") then
    -- 	move_object(player, player.x, player.y + player.speed * dt)
    -- elseif love.keyboard.isDown("up") then
    -- 	move_object(player, player.x, player.y - player.speed * dt)
    -- end
end

function Game:update_camera()
    if self.player then
        -- self.camera_x = self.player.x - self.WINDOW.width / 2
        -- self.camera_y = self.player.y - self.WINDOW.height / 2
    end
end

function Game:draw()
    reset_drawhash()

    love.graphics.push()

    love.graphics.setShader()
    love.graphics.clear(0, 0, 0, 1)
    love.graphics.translate(-self.camera_x, -self.camera_y)

    for _, obj in pairs(self.SCENE.objects) do
        if obj.draw then
            obj:draw()
        end
    end

    love.graphics.pop()

    for k, v in pairs(self.I.SPRITE) do
        if not v.parent then
            love.graphics.push()
            v:translate_container()
            v:draw()
            love.graphics.pop()
        end
    end

    for k, v in pairs(self.I.NODE) do
        if not v.parent then
            love.graphics.push()
            v:translate_container()
            v:draw()
            love.graphics.pop()
        end
    end

    for k, v in pairs(self.I.MOVEABLE) do
        if not v.parent then
            love.graphics.push()
            v:translate_container()
            v:draw()
            love.graphics.pop()
        end
    end

    local fps = love.timer.getFPS()
    love.graphics.print("Current FPS: " .. fps, 10, 10)

    love.graphics.print(G.VERSION, 100, 100)
end
