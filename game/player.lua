Player = Object:extend()

function Player:init(x, y)
    self.x = x
    self.y = y
    self.radius = 10
    self.speed = 300
    self.focus_speed = 150
    self.is_focus = false
    self.hitbox_radius = 4

    -- Параметры стрельбы
    self.shoot_cooldown = 0
    self.shoot_delay = 0.1
    self.power = 1

    -- Анимация движения
    self.angle = 0
    self.trail = {}

    -- Состояния
    self.invincible = 0
    self.dead = false
end

function Player:update(dt)
    -- Обновление инвинсибилити
    if self.invincible > 0 then
        self.invincible = self.invincible - dt
    end

    -- Движение
    local dx, dy = 0, 0

    if love.keyboard.isDown("left") or love.keyboard.isDown("a") then
        dx = -1
    elseif love.keyboard.isDown("right") or love.keyboard.isDown("d") then
        dx = 1
    end

    if love.keyboard.isDown("up") or love.keyboard.isDown("w") then
        dy = -1
    elseif love.keyboard.isDown("down") or love.keyboard.isDown("s") then
        dy = 1
    end

    -- Focus режим (Shift)
    self.is_focus = love.keyboard.isDown("lshift") or love.keyboard.isDown("rshift")
    local speed = self.is_focus and self.focus_speed or self.speed

    if dx ~= 0 or dy ~= 0 then
        local len = math.sqrt(dx*dx + dy*dy)
        dx = dx / len * speed * dt
        dy = dy / len * speed * dt

        -- Сохранение угла для анимации
        self.angle = math.atan2(dy, dx)
    end

    -- Применение движения с коллизией границ
    self.x = self.x + dx
    self.y = self.y + dy

    -- Границы экрана (с учетом камеры)
    local margin = 20
    local screen_w = G.WINDOW.width
    local screen_h = G.WINDOW.height
    local min_x = G.camera_x + margin
    local max_x = G.camera_x + screen_w - margin
    local min_y = G.camera_y + margin
    local max_y = G.camera_y + screen_h - margin

    self.x = math.max(min_x, math.min(max_x, self.x))
    self.y = math.max(min_y, math.min(max_y, self.y))

    -- Стрельба
    if self.shoot_cooldown > 0 then
        self.shoot_cooldown = self.shoot_cooldown - dt
    end

    if love.keyboard.isDown("z") or love.keyboard.isDown("space") then
        self:shoot()
    end

    -- Трейл для эффекта движения
    if self.is_focus then
        table.insert(self.trail, {x = self.x, y = self.y, life = 0.3})
    end

    for i = #self.trail, 1, -1 do
        self.trail[i].life = self.trail[i].life - dt
        if self.trail[i].life <= 0 then
            table.remove(self.trail, i)
        end
    end
end

function Player:shoot()
    if self.shoot_cooldown > 0 then return end

    self.shoot_cooldown = self.shoot_delay

    -- Создание пуль в зависимости от силы
    if self.power >= 3 then
        -- 5 пуль веером
        for i = -2, 2 do
            local angle = -math.pi/2 + i * 0.15
            G.bullet_manager:add_bullet(self.x, self.y, angle, 400, "player", 1)
        end
    elseif self.power >= 2 then
        -- 3 пули веером
        for i = -1, 1 do
            local angle = -math.pi/2 + i * 0.2
            G.bullet_manager:add_bullet(self.x, self.y, angle, 400, "player", 1)
        end
    else
        -- Одиночный выстрел
        G.bullet_manager:add_bullet(self.x, self.y, -math.pi/2, 500, "player", 1)
    end

    -- Звук выстрела
    if self.power >= 3 then
        -- play_sound("shoot_power", 0.8, 0.3)
    else
        -- play_sound("shoot", 1, 0.2)
    end
end

function Player:draw()
    -- Трейл
    love.graphics.setColor(1, 1, 1, 0.3)
    for _, t in ipairs(self.trail) do
        local alpha = t.life / 0.3
        love.graphics.setColor(1, 1, 1, alpha * 0.3)
        love.graphics.circle("fill", t.x, t.y, self.radius * alpha)
    end

    -- Игрок (с миганием при инвинсибилити)
    love.graphics.setColor(1, 1, 1, 1)

    if self.invincible > 0 and math.floor(self.invincible * 20) % 2 == 0 then
        love.graphics.setColor(1, 1, 1, 0.5)
    end

    love.graphics.draw(G.ASSET_ATLAS["player"].image, self.x, self.y, 0, G.ASSET_ATLAS["player"].scalex or 1, G.ASSET_ATLAS["player"].scaley or 1, G.ASSET_ATLAS["player"].image:getWidth() / 2, G.ASSET_ATLAS["player"].image:getHeight() / 2)
    -- Тело игрока (треугольник)
    -- local angle = self.angle or -math.pi/2
    -- local points = {
    --     self.x + math.cos(angle) * self.radius * 1.5,
    --     self.y + math.sin(angle) * self.radius * 1.5,
    --     self.x + math.cos(angle + 2.3) * self.radius,
    --     self.y + math.sin(angle + 2.3) * self.radius,
    --     self.x + math.cos(angle - 2.3) * self.radius,
    --     self.y + math.sin(angle - 2.3) * self.radius,
    -- }
    -- love.graphics.polygon("fill", points)

    -- Хитбокс (показываем только в режиме фокуса)
    if self.is_focus then
        love.graphics.setColor(1, 0, 0, 0.5)
        love.graphics.circle("line", self.x, self.y, self.hitbox_radius)
    end
end

function Player:get_hitbox()
    return {
        x = self.x,
        y = self.y,
        radius = self.hitbox_radius
    }
end

function Player:take_damage()
    if self.invincible > 0 then return false end

    self.invincible = 2
    self.power = math.max(1, self.power - 1)
    G.lives = G.lives - 1

    -- play_sound("damage", 1, 0.5)

    if G.lives <= 0 then
        self.dead = true
        return true
    end

    return false
end
