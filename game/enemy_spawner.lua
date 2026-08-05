EnemySpawner = Object:extend()

function EnemySpawner:init()
    self.timer = 0
    self.spawn_interval = 3
    self.wave = 1
    self.enemies_per_wave = 3
    self.spawned_in_wave = 0
    self.wave_delay = 0
    self.in_wave = false
end

function EnemySpawner:update(dt)
    self.timer = self.timer + dt

    if not self.in_wave then
        if self.timer >= self.spawn_interval then
            self:start_wave()
        end
    else
        -- Спавн врагов в волне
        if self.spawned_in_wave < self.enemies_per_wave then
            if self.wave_delay <= 0 then
                self:spawn_enemy()
                self.spawned_in_wave = self.spawned_in_wave + 1
                self.wave_delay = 0.5
            else
                self.wave_delay = self.wave_delay - dt
            end
        else
            -- Волна завершена
            self.in_wave = false
            self.timer = 0
            self.wave = self.wave + 1
            self.spawned_in_wave = 0
            self.enemies_per_wave = self.enemies_per_wave + 1
        end
    end
end

function EnemySpawner:start_wave()
    self.in_wave = true
    -- play_sound("wave_start", 0.8, 0.3)
end

function EnemySpawner:spawn_enemy()
    local x, y
    local margin = 50

    x = math.random(G.camera_x + margin, G.camera_x + G.WINDOW.width - margin)
    y = G.camera_y - margin

    -- Создание врага
    local patterns = {"circle", "aim", "spiral"}
    local pattern = patterns[math.random(1, #patterns)]
    local enemy = Enemy(x, y, pattern)

    -- Настройка сложности
    enemy.hp = 1 + math.floor(self.wave / 3)
    enemy.max_hp = enemy.hp
    enemy.shoot_interval = math.max(0.5, 2 - self.wave * 0.05)
    enemy.speed = 50 + self.wave * 5

    -- Случайное движение
    local movement = {"sin", "circle"}
    enemy.movement_type = movement[math.random(1, #movement)]
    enemy.amplitude = 50 + math.random(0, 100)
    enemy.frequency = 0.5 + math.random(0, 10) / 10

    table.insert(G.SCENE.objects, enemy)
end
