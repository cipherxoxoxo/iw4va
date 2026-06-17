savePosition(){ self.savedOrigin=self.origin; self.savedAngles=self.angles; }
loadPosition(){ self setOrigin(self.savedOrigin); self setPlayerAngles(self.savedAngles); }