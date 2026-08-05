require "game/object"
require "game/event"
require "game"
require "globals"
require "functions/utils"
require "game/player"
require "game/enemy"
require "game/enemy_spawner"
require "game/bullet"
require "game/particle_manager"
require "game/background"

function love.load()
    G:start_up()
    G.score = 0
    G.lives = 3
    G.camera_x = 0
    G.camera_y = 0
end

function love.update(dt)
    G:update(dt)
end

function love.keypressed(key)
    if key == "a" or key == "d" or key == "s" or key == "left" or key == "right" or key == "down" then
        play_sound('generic1', 1, 0.8)
    end
end

function love.draw()
    G:draw()
end

function love.resize(w, h)
	G.WINDOW.width = w
    G.WINDOW.height = h
end
