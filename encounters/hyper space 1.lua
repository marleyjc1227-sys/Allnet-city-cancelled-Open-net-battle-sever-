local encounter1 = {
    name="example encounter"
    path="/server/assets/ezlibs-assets/ezencounters/ezencounters.zip",
    weight=10,
    enemies = {
        {name="Mettaur",rank=7,max_hp=500,starting_hp=500,nickname="Doggie"},
        {name="Gunner",rank=1},
    },
    positions = {
        {0,0,0,0,0,1},
        {0,0,0,0,1,0},
        {0,0,0,0,0,1}
    },
    tiles = {
        {1,1,15,15,1,1},
        {1,1,15,15,1,1},
        {1,1,15,15,1,1}
    },
    teams = {
        {2,2,0,0,1,1},
        {2,2,0,0,1,1},
        {2,2,0,0,1,1}
    },
    obstacles = {
        {name="RockCube"},
    },
    obstacle_positions = {
        {0,0,1,1,0,0},
        {0,0,1,1,0,0},
        {0,0,1,1,0,0}
    },
    player_positions = {
        {0,0,0,0,0,0},
        {1,0,0,0,0,0},
        {0,0,0,0,0,0}
    },
    music={
        path="bcc_battle.mid"
    }
}

return {
    minimum_steps_before_encounter=60,
    encounter_chance_per_step=0.02,
    encounters={encounter1}
}