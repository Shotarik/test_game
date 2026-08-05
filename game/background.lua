Background = Object:extend()

function Background:init()
    self.stars = {}
    self.parallax_layers = {
        {speed = 0.1, count = 100},
        {speed = 0.3, count = 50},
        {speed = 0.6, count = 20},
    }

    -- Генерация звезд
    for _, layer in ipairs(self.parallax_layers) do
        for i = 1, layer.count do
            table.insert(self.stars, {
                x = math.random() * 2000 - 1000,
                y = math.random() * 2000 - 1000,
                size = 1 + math.random() * 2,
                speed = layer.speed,
                brightness = 0.3 + math.random() * 0.7
            })
        end
    end
end

function Background:update(dt)
    -- Медленное движение звезд
    for _, star in ipairs(self.stars) do
        star.y = star.y + star.speed * 10 * dt
        if star.y > 1000 then
            star.y = -1000
            star.x = math.random() * 2000 - 1000
        end
    end
end

function Background:draw()
    -- Градиент неба
    love.graphics.setColor(0.05, 0.05, 0.1, 1)
    love.graphics.rectangle("fill", 
        G.camera_x, G.camera_y, 
        G.WINDOW.width, G.WINDOW.height
    )

    -- Звезды
    for _, star in ipairs(self.stars) do
        local screen_x = star.x - G.camera_x * 0.1
        local screen_y = star.y - G.camera_y * 0.1

        -- Отрисовка только видимых звезд
        if screen_x > -10 and screen_x < G.WINDOW.width + 10 and
            screen_y > -10 and screen_y < G.WINDOW.height + 10 then
            love.graphics.setColor(1, 1, 1, star.brightness)
            love.graphics.circle("fill", screen_x, screen_y, star.size)
        end
    end
end
