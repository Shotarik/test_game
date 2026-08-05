BulletManager = Object:extend()

function BulletManager:init()
    self.bullets = {}
    self.enemy_bullets = {}
    self.player_bullets = {}
    self.max_bullets = 1000
end

function BulletManager:update(dt)
    -- Обновление пуль игрока
    for i = #self.player_bullets, 1, -1 do
        local b = self.player_bullets[i]
        b.x = b.x + math.cos(b.angle) * b.speed * dt
        b.y = b.y + math.sin(b.angle) * b.speed * dt

        -- Удаление за пределами экрана
        local margin = 50
        if b.x < G.camera_x - margin or b.x > G.camera_x + G.WINDOW.width + margin or
            b.y < G.camera_y - margin or b.y > G.camera_y + G.WINDOW.height + margin then
            table.remove(self.player_bullets, i)
        end
    end

    -- Обновление вражеских пуль
    for i = #self.enemy_bullets, 1, -1 do
        local b = self.enemy_bullets[i]

        -- Движение
        b.x = b.x + math.cos(b.angle) * b.speed * dt
        b.y = b.y + math.sin(b.angle) * b.speed * dt

        -- Обновление для пуль с особым поведением
        if b.update then
            b:update(dt)
        end

        -- Удаление за пределами экрана
        local margin = 100
        if b.x < G.camera_x - margin or b.x > G.camera_x + G.WINDOW.width + margin or
            b.y < G.camera_y - margin or b.y > G.camera_y + G.WINDOW.height + margin then
            table.remove(self.enemy_bullets, i)
        end
    end

    -- Проверка коллизий
    self:check_collisions()
end

function BulletManager:check_collisions()
    -- Пули игрока vs враги
    for i = #self.player_bullets, 1, -1 do
        local bullet = self.player_bullets[i]
        for _, enemy in pairs(G.SCENE.objects) do
            if enemy.type == "enemy" and not enemy.dead then
                if self:check_circle_collision(bullet, enemy:get_hitbox()) then
                    enemy:take_damage(bullet.damage or 1)
                    table.remove(self.player_bullets, i)
                    break
                end
            end
        end
    end

    -- Вражеские пули vs игрок
    if G.player and not G.player.dead then
        local player_hitbox = G.player:get_hitbox()
        for i = #self.enemy_bullets, 1, -1 do
            local bullet = self.enemy_bullets[i]
            if self:check_circle_collision(bullet, player_hitbox) then
                if G.player:take_damage() then
                    -- Игрок умер
                end
                table.remove(self.enemy_bullets, i)
            end
        end
    end
end

function BulletManager:check_circle_collision(a, b)
    local dx = a.x - b.x
    local dy = a.y - b.y
    local dist = math.sqrt(dx*dx + dy*dy)
    return dist < a.radius + b.radius
end

function BulletManager:add_bullet(x, y, angle, speed, type, damage)
    local bullet = {
        x = x,
        y = y,
        angle = angle,
        speed = speed,
        radius = 3,
        damage = damage or 1,
        type = type,
        color = type == "player" and {1, 1, 0, 1} or {1, 0, 0, 1}
    }

    if type == "player" then
        table.insert(self.player_bullets, bullet)
    else
        table.insert(self.enemy_bullets, bullet)
    end
end

function BulletManager:draw()
    -- Рисование пуль игрока
    love.graphics.setColor(1, 1, 0, 1)
    for _, b in ipairs(self.player_bullets) do
        love.graphics.circle("fill", b.x, b.y, b.radius)
        -- Свечение
        love.graphics.setColor(1, 1, 0, 0.2)
        love.graphics.circle("fill", b.x, b.y, b.radius * 2)
        love.graphics.setColor(1, 1, 0, 1)
    end

    -- Рисование вражеских пуль
    for _, b in ipairs(self.enemy_bullets) do
        love.graphics.setColor(1, 0, 0, 1)
        love.graphics.circle("fill", b.x, b.y, b.radius)
        -- Свечение
        love.graphics.setColor(1, 0, 0, 0.2)
        love.graphics.circle("fill", b.x, b.y, b.radius * 2)
        love.graphics.setColor(1, 0, 0, 1)
    end
end
