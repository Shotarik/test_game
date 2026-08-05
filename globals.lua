VERSION = "1.0.0"

function Game:set_globals()
    self.VERSION = VERSION

    self.TIMERS = {
        TOTAL=0,
        REAL = 0,
    }

    self.ARGS = {}
    self.FUNCS = {}
    self.ASSET_ATLAS = {}
    self.SETTINGS = {
        SOUND = {
            volume = 50,
            music_volume = 100,
            game_sounds_volume = 100
        },
        WINDOW = {
            screenmode = 'Windowed',
            vsync = 1,
            selected_display = 1,
            display_names = {'[NONE]'},
            DISPLAYS = {
                {
                    name = '[NONE]',
                    screen_res = {w = 1000, h = 650},
                }
            },
        },
    }

    self.SCENE = {
        objects = {
        }
    }
    
    self.I = {
        NODE = {},
        MOVEABLE = {},
        SPRITE = {},
        UIBOX = {},
        POPUP = {},
        CARD = {},
        CARDAREA = {},
        ALERT = {}
    }
    self.ANIMATION_ATLAS = {}
    self.ASSET_ATLAS = {}
    self.MOVEABLES = {}
    self.ANIMATIONS = {}
    self.DRAW_HASH = {}
end

G = Game()
