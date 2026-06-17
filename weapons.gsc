giveIntervention(){ self giveWeapon("cheytac_mp"); self switchToWeapon("cheytac_mp"); }
giveBarret(){ self giveWeapon("barrett_mp"); self switchToWeapon("barrett_mp"); }
dropWeapon(){ self dropItem(self getCurrentWeapon()); }
refillAmmo(){ self giveMaxAmmo(self getCurrentWeapon()); }