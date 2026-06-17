{
    for(;;)
    {
        level waittill("connected", player);
        player thread onPlayerSpawned();
    }
}

onPlayerSpawned()
{
    self endon("disconnect");

    for(;;)
    {
        self waittill("spawned_player");

        if(!isDefined(self.menuInit))
        {
            self.menuInit = true;
            self.menuOpen = false;onPlayerConnect()

            self.currentMenu = "main";
            self.currentOption = 0;

            self.savedOrigin = self.origin;
            self.savedAngles = self.angles;

            self thread maps\mp\menu\input::watchMenuOpen();
            self thread maps\mp\menu\input::watchControls();
        }
    }
}