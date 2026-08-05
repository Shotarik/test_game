ParticleManager = Object:extend()

function ParticleManager:init()
    self.particles = {}
end

function ParticleManager:update(dt)
    for i = #self.particles, 1, -1 do
        local p = self.particles[i]
        p.life = p.life - dt

        -- Движение
        p.x = p.x + p.vx * dt
        p.y = p.y + p.vy * dt
        p.vx = p.vx * (1 - dt * 0.5)
        p.vy = p.vy * (1 - dt * 0.5)
        p.vy = p.vy + 50 * dt -- Гравитация

        if p.life <= 0 then
            table.remove(self.particles, i)
        end
    end
end

function ParticleManager:add_particle(x, y, color, size, life)
    table.insert(self.particles, {
        x = x,
        y = y,
        vx = (math.random() - 0.5) * 100,
        vy = (math.random() - 0.5) * 100 - 50,
        color = color or {1, 1, 1, 1},
        size = size or 4,
        life = life or 1,
        max_life = life or 1
    })
end

function ParticleManager:add_explosion(x, y, count, color, life)
    for i = 1, count do
        local angle = math.random() * 2 * math.pi
        local speed = 50 + math.random() * 100
        local p = {
            x = x,
            y = y,
            vx = math.cos(angle) * speed,
            vy = math.sin(angle) * speed,
            color = color or {1, 1, 1, 1},
            size = 2 + math.random() * 4,
            life = life or 0.5 + math.random() * 0.5,
            max_life = life or 1
        }
        table.insert(self.particles, p)
    end
end

function ParticleManager:draw()
    for _, p in ipairs(self.particles) do
        local alpha = p.life / p.max_life
        love.graphics.setColor(
            p.color[1],
            p.color[2],
            p.color[3],
            alpha
        )
        love.graphics.circle("fill", p.x, p.y, p.size * alpha)
    end
end
