Enemy = Object:extend()

function Enemy:init(x, y, pattern_type)
    self.x = x
    self.y = y
    self.radius = 15
    self.type = "enemy"
    self.dead = false
    self.hp = 3
    self.max_hp = 3

    -- Параметры движения
    self.speed = 100
    self.angle = 0
    self.time = 0

    -- Паттерн стрельбы
    self.pattern_type = pattern_type or "circle"
    self.shoot_timer = 0
    self.shoot_interval = 2

    -- Паттерн движения
    self.movement_type = "sin"
    self.start_x = x
    self.start_y = y
    self.amplitude = 100
    self.frequency = 1

    -- Цвет
    self.color = {1, 0.3, 0.3, 1}
end

function Enemy:update(dt)
    self.time = self.time + dt
    self.shoot_timer = self.shoot_timer + dt

    -- Движение
    if self.movement_type == "sin" then
        self.x = self.start_x + math.sin(self.time * self.frequency) * self.amplitude
        self.y = self.start_y + math.cos(self.time * self.frequency * 0.7) * self.amplitude * 0.5
    elseif self.movement_type == "circle" then
        self.x = self.start_x + math.cos(self.time * self.frequency) * self.amplitude
        self.y = self.start_y + math.sin(self.time * self.frequency) * self.amplitude
    end

    -- Стрельба
    if self.shoot_timer >= self.shoot_interval then
        self.shoot_timer = 0
        self:shoot()
    end
end

function Enemy:shoot()
    local player = G.player
    if not player or player.dead then return end

    -- Вычисление угла на игрока
    local dx = player.x - self.x
    local dy = player.y - self.y
    local angle = math.atan2(dy, dx)

    if self.pattern_type == "circle" then
        -- Круговой выстрел (8 пуль)
        for i = 0, 7 do
            local a = angle + i * math.pi / 4
            G.bullet_manager:add_bullet(self.x, self.y, a, 200, "enemy", 1)
        end
    elseif self.pattern_type == "aim" then
        -- Прицельный выстрел
        G.bullet_manager:add_bullet(self.x, self.y, angle, 300, "enemy", 1)
    elseif self.pattern_type == "spiral" then
        -- Спираль
        local speed = 150
        for i = 0, 4 do
            local a = angle + i * 0.3
            G.bullet_manager:add_bullet(self.x, self.y, a, speed + i * 20, "enemy", 1)
        end
    end
end

function Enemy:get_hitbox()
    return {
        x = self.x,
        y = self.y,
        radius = self.radius * 0.7
    }
end

function Enemy:take_damage(damage)
    self.hp = self.hp - damage
    play_sound("fall", 1, 0.3)

    -- Эффект попадания
    G.particle_manager:add_explosion(self.x, self.y, 10, {1, 1, 0}, 0.5)

    if self.hp <= 0 then
        self.dead = true
        G.score = G.score + 100
        -- play_sound("explosion", 0.8, 0.5)
        G.particle_manager:add_explosion(self.x, self.y, 30, {1, 0.3, 0}, 1)
        return true
    end
    return false
end

function Enemy:draw()
    local scale = self.hp / self.max_hp
    love.graphics.setColor(self.color[1], self.color[2], self.color[3], 1)
    love.graphics.circle("fill", self.x, self.y, self.radius * scale)

    -- Глаза (смотрят на игрока)
    if G.player then
        local angle = math.atan2(G.player.y - self.y, G.player.x - self.x)
        for i = -1, 1, 2 do
            local eye_x = self.x + math.cos(angle + i * 0.5) * self.radius * 0.6
            local eye_y = self.y + math.sin(angle + i * 0.5) * self.radius * 0.6
            love.graphics.setColor(1, 1, 1, 1)
            love.graphics.circle("fill", eye_x, eye_y, 4)
            love.graphics.setColor(0, 0, 0, 1)
            love.graphics.circle("fill", 
                eye_x + math.cos(angle) * 2,
                eye_y + math.sin(angle) * 2,
                2)
        end
    end

    -- HP бар
    if self.hp < self.max_hp then
        love.graphics.setColor(1, 0, 0, 1)
        love.graphics.rectangle("fill", self.x - 15, self.y - self.radius - 10, 30, 3)
        love.graphics.setColor(0, 1, 0, 1)
        love.graphics.rectangle("fill", self.x - 15, self.y - self.radius - 10, 30 * (self.hp / self.max_hp), 3)
    end
end
