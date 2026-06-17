spawnBot()
{
    self.bot = addTestClient();
}

teleportBot()
{
    if(isDefined(self.bot))
        self.bot setOrigin(self.origin + (60,0,0));
}

saveBotPos()
{
    if(isDefined(self.bot))
        self.botSaved = self.bot.origin;
}

loadBotPos()
{
    if(isDefined(self.bot))
        self.bot setOrigin(self.botSaved);
}