saveCfg()
{
    setDvar("cipher_timescale", getDvar("timescale"));
}

loadCfg()
{
    setDvar("timescale", getDvarFloat("cipher_timescale"));
}