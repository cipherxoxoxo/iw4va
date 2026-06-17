ufoToggle()
{
    self.noclip = !isDefined(self.noclip);
}

timePlus(){ setDvar("timescale", getDvarFloat("timescale") + .1); }
timeMinus(){ setDvar("timescale", getDvarFloat("timescale") - .1); }
resetTime(){ setDvar("timescale", 1); }