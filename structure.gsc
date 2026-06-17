getOptions()
{
    options = [];

    switch(self.currentMenu)
    {
        case "main":
            options = ["Player","Bots","Movement","Weapons","Settings"];
        break;

        case "player":
            options = ["Save Position","Load Position"];
        break;

        case "bots":
            options = ["Spawn Bot","Teleport Bot","Save Bot Spot","Load Bot Spot","Freeze Bot"];
        break;

        case "movement":
            options = ["Toggle UFO","Timescale +","Timescale -","Reset Timescale"];
        break;

        case "weapons":
            options = ["Give Intervention","Give Barret","Drop Weapon","Refill Ammo"];
        break;
    }

    return options;
}