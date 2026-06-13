#include common_scripts\utility;
#include maps\mp\_utility;
#include maps\mp\gametypes\_hud_util;

init()
{
	level thread maps\mp\bots\_bot::init();

	level thread onPlayerConnect();
	level thread hooks();

	setDvar("scr_sd_roundswitch", 1);

	setDvar("cg_drawversion", 0);
    setDvar("cg_overheadNamesSize", "0.65");
    setDvar("cg_overheadIconSize", "1.1");
    setDvar("cg_overheadRankSize", "0.5");
    setDvar("cg_overheadfont", "2");
    setDvar("cg_overheadtitlesfont", "2");
    setDvar("cg_overheadtitlesize", "0.5");
    setDvar("cg_overheadnamesfarscale", "0.7");
    setDvar("cg_overheadnamesfardist", "512");
    setDvar("cg_overheadnamesneardist", "64");
    setDvar("compassObjectiveWidth", "17.5");
    setDvar("compassObjectiveHeight", "17.5");
    setDvar("ui_smallFont", "0.563");
    setDvar("ui_bigFont", "0.688");
    setDvar("ui_extraBigFont", "1");
    setDvar("r_textureMode", "bilinear");
    setDvar("r_texfiltermipmode", "2");
    setDvar("cg_scoreboardPingText", "0");
	setDvar("g_useHoldTime", 250);
}

onPlayerConnect()
{
	for(;;)
	{
		level waittill("connected", player);
		player thread onPlayerSpawned();

		player setClientDvar("g_teamColor_MyTeam", "0.501961 0.8 1 1");
    	player setClientDvar("g_teamTitleColor_MyTeam", "0.501961 0.8 1 1");
	}
}

onPlayerSpawned()
{
	self endon("disconnect");
	for(;;)
	{
		self waittill("spawned_player");
		if(!self.pers["isBot"] || !isDefined(self.pers["isBot"]))
		{
			if(self isHost())
				setDvar("bots_team", getOtherTeam(self.pers["team"]));

			setPersIfUninitialized("aimbot_strength", 500); //aimbot strength

			//self thread aimbotStrengthMonitor();
			self thread aimbotMonitor();
		}
	}
}

setPersIfUninitialized(key, pers)
{
	if(!isDefined(self.pers[key]))
		self.pers[key] = pers;
}

aimbotStrengthMonitor()
{
	/*
	self endon("disconnect");
	self endon("death");
	self notifyOnPlayerCommand("aimbot_strength", "aimbot_strength");
	for(;;)
	{
		self waittill("aimbot_strength");
		self.pers["aimbot_strength"] = self getClientDvar("aimbot_strength");
	}*/
}

aimbotMonitor()
{
	self endon("disconnect");
	self endon("death");
	for(;;)
	{
		self waittill("weapon_fired");

		aimAt = undefined;
        forward = self getTagOrigin("j_head");
        end = self thread vectorScale(anglesToForward(self getPlayerAngles()), 100000);
        bullet = bulletTrace(forward, end, 0, self)["position"];

		foreach(player in level.players)
        {
            if((player == self) || (!isAlive(player)) || (level.teamBased && self.pers["team"] == player.pers["team"]))
                continue;
            else 
                aimAt = player;
        }

		w = self getCurrentWeapon();

		if(isSubStr(w, "cheytac") || isSubStr(w, "barrett") || isSubStr(w, "wa2000") || isSubStr(w, "m21"))
		{
			if(level.teamBased && aimAt.pers["team"] != self.pers["team"] && aimAt != self)
            {
				if(distance(aimAt.origin, bullet) <= self.pers["aimbot_strength"])
				{
					aimAt thread [[level.callbackPlayerDamage]](self, self, 500, 8, "MOD_RIFLE_BULLET", self getCurrentWeapon(), (0, 0, 0), (0, 0, 0), "body", 0);
				}
			}
		}
	}
}

vectorScale(vector, scale)
{
    vec = (vector[0] * scale, vector[1] * scale, vector[2] * scale);
    return vec;
}

hooks()
{
	if(!level.console)
	{
		replaceFunc( maps\mp\gametypes\_hud_message::teamOutcomeNotify, ::on_team_outcome ); // Console HUD Outcome
		replaceFunc( maps\mp\gametypes\_hud_message::matchOutcomeNotify, ::matchOutcomeNotify_Hook ); // Console HUD Outcome

		replaceFunc( maps\mp\gametypes\_killcam::initKCElements, ::new_kc_elements ); // Console HUD Timer

		replaceFunc( maps\mp\gametypes\_gamelogic::displayGameEnd, ::displayGameEndHook ); // Delayed MB Outcome Hook
		replaceFunc( maps\mp\gametypes\_rank::scorePopup, ::scorePopup_renewed ); // Custom MB
		replaceFunc( maps\mp\gametypes\_rank::onPlayerConnect, ::on_new_player_connect ); // Console HUD XP Popup
	}
}

on_team_outcome( winner, isRound, endReasonText )
{
	self endon( "disconnect" );
	self notify( "reset_outcome" );

	wait( 0.5 );

	team = self.pers["team"];

	if ( !isDefined( team ) || ( team != "allies" && team != "axis" ) )
		team = "allies";

	// wait for notifies to finish
	while ( self maps\mp\gametypes\_hud_message::isDoingSplash() )
		wait 0.05;

	self endon( "reset_outcome" );

	if ( level.splitscreen )
	{
		// These are mostly fullscreen values divided by 1.5
		titleSize = 1;
		titleOffset = -76;
		textSize = 0.667;
		textOffset = 12;
		numberSize = 0.833;
		iconSize = 46;
		iconSpacingH = 40;
		iconSpacing = 30;
		scoreSpacing = 0;
		bonusSpacing = 60;
		font = "hudbig";
	}
	else
	{
		titleSize = 1.7;
		titleOffset = -134;
		textSize = 1.1;
		textOffset = 18;
		numberSize = 1.6;
		iconSize = 67;
		iconSpacingH = 60;
		iconSpacing = 45;
		scoreSpacing = 0;
		bonusSpacing = 85;
		font = "hudbig";
	}

	duration = 60000;

	outcomeTitle = createFontString( font, titleSize );
	outcomeTitle setPoint( "CENTER", undefined, 0, titleOffset );
	outcomeTitle.foreground = true;
	outcomeTitle.glowAlpha = 1;
	outcomeTitle.hideWhenInMenu = false;
	outcomeTitle.archived = false;

	outcomeText = createFontString( font, textSize );
	outcomeText setParent( outcomeTitle );
	outcomeText.foreground = true;
	outcomeText setPoint( "TOP", "BOTTOM", 0, textOffset );
	outcomeText.glowAlpha = 1;
	outcomeText.hideWhenInMenu = false;
	outcomeText.archived = false;

	if ( winner == "halftime" )
	{
		outcomeTitle.glowColor = (0.2, 0.3, 0.7);
		outcomeTitle setText( game["strings"]["halftime"] );
		outcomeTitle.color = (1, 1, 1);
		
		winner = "allies";
	}
	else if ( winner == "intermission" )
	{
		outcomeTitle.glowColor = (0.2, 0.3, 0.7);
		outcomeTitle setText( game["strings"]["intermission"] );
		outcomeTitle.color = (1, 1, 1);
		
		winner = "allies";
	}
	else if ( winner == "roundend" )
	{
		outcomeTitle.glowColor = (0.2, 0.3, 0.7);
		outcomeTitle setText( game["strings"]["roundend"] );
		outcomeTitle.color = (1, 1, 1);
		
		winner = "allies";
	}
	else if ( winner == "overtime" )
	{
		outcomeTitle.glowColor = (0.2, 0.3, 0.7);
		outcomeTitle setText( game["strings"]["overtime"] );
		outcomeTitle.color = (1, 1, 1);
		
		winner = "allies";
	}
	else if ( winner == "tie" )
	{
		outcomeTitle.glowColor = (0.2, 0.3, 0.7);
		if ( isRound )
			outcomeTitle setText( game["strings"]["round_draw"] );
		else
			outcomeTitle setText( game["strings"]["draw"] );
		outcomeTitle.color = (1, 1, 1);
		
		winner = "allies";
	}
	else if ( isDefined( self.pers["team"] ) && winner == team )
	{
		outcomeTitle.glowColor = (0, 0, 0);
		if ( isRound )
			outcomeTitle setText( game["strings"]["round_win"] );
		else
			outcomeTitle setText( game["strings"]["victory"] );
		outcomeTitle.color = (0.6, 0.9, 0.6);
	}
	else
	{
		outcomeTitle.glowColor = (0, 0, 0);
		if ( isRound )
			outcomeTitle setText( game["strings"]["round_loss"] );
		else
			outcomeTitle setText( game["strings"]["defeat"] );
		outcomeTitle.color = (0.7, 0.3, 0.2);
	}

	outcomeText.glowColor = ( 0.2, 0.3, 0.7 );
	outcomeText setText( endReasonText );

	outcomeTitle setPulseFX( 100, duration, 1000 );
	outcomeText setPulseFX( 100, duration, 1000 );

	if ( getIntProperty( "useRelativeTeamColors", 0 ) )
		leftIcon = createIcon( game["icons"][team] + "_blue", iconSize, iconSize );
	else
		leftIcon = createIcon( game["icons"][team], iconSize, iconSize );

	leftIcon setParent( outcomeText );
	leftIcon setPoint( "TOP", "BOTTOM", ( iconSpacingH*-1 ), iconSpacing );
	leftIcon.foreground = true;
	leftIcon.hideWhenInMenu = false;
	leftIcon.archived = false;
	leftIcon.alpha = 0;
	leftIcon fadeOverTime( 0.5 );
	leftIcon.alpha = 1;

	if ( getIntProperty( "useRelativeTeamColors", 0 ) )
		rightIcon = createIcon( game["icons"][level.otherTeam[team]] + "_red", iconSize, iconSize );
	else
		rightIcon = createIcon( game["icons"][level.otherTeam[team]], iconSize, iconSize );

	rightIcon setParent( outcomeText );
	rightIcon setPoint( "TOP", "BOTTOM", iconSpacingH, iconSpacing );
	rightIcon.foreground = true;
	rightIcon.hideWhenInMenu = false;
	rightIcon.archived = false;
	rightIcon.alpha = 0;
	rightIcon fadeOverTime( 0.5 );
	rightIcon.alpha = 1;

	leftScore = createFontString( font, numberSize );
	leftScore setParent( leftIcon );
	leftScore setPoint( "TOP", "BOTTOM", 0, scoreSpacing );

	if ( getIntProperty( "useRelativeTeamColors", 0 ) )
		leftScore.glowColor = game["colors"]["blue"];
	else
		leftScore.glowColor = game["colors"][team];

	leftScore.glowAlpha = 1;

	if ( !isRoundBased() || !isObjectiveBased() )
		leftScore setValue( maps\mp\gametypes\_gamescore::_getTeamScore( team ) );
	else
		leftScore setValue( game["roundsWon"][team] );

	leftScore.foreground = true;
	leftScore.hideWhenInMenu = false;
	leftScore.archived = false;
	leftScore setPulseFX( 100, duration, 1000 );

	rightScore = createFontString( font, numberSize );
	rightScore setParent( rightIcon );
	rightScore setPoint( "TOP", "BOTTOM", 0, scoreSpacing );

	if ( getIntProperty( "useRelativeTeamColors", 0 ) )
		rightScore.glowColor = game["colors"]["red"];
	else
		rightScore.glowColor = game["colors"][level.otherTeam[team]];

	rightScore.glowAlpha = 1;

	if ( !isRoundBased() || !isObjectiveBased() )
		rightScore setValue( maps\mp\gametypes\_gamescore::_getTeamScore( level.otherTeam[team] ) );
	else
		rightScore setValue( game["roundsWon"][level.otherTeam[team]] );

	rightScore.foreground = true;
	rightScore.hideWhenInMenu = false;
	rightScore.archived = false;
	rightScore setPulseFX( 100, duration, 1000 );

	matchBonus = undefined;

	if ( isDefined( self.matchBonus ) )
	{
		matchBonus = createFontString( font, textSize );
		matchBonus setParent( outcomeText );
		matchBonus setPoint( "TOP", "BOTTOM", 0, iconSize + bonusSpacing + leftScore.height );
		matchBonus.glowAlpha = 1;
		matchBonus.foreground = true;
		matchBonus.hideWhenInMenu = false;
		matchBonus.color = ( 1,1,0.5 );
		matchBonus.archived = false;
		matchBonus.label = game["strings"]["match_bonus"];
        matchBonus setValue(self.matchBonus);
	}

	self thread maps\mp\gametypes\_hud_message::resetTeamOutcomeNotify( outcomeTitle, outcomeText, leftIcon, rightIcon, leftScore, rightScore, matchBonus );
}

matchOutcomeNotify_Hook( outcome )
{
	team = self.team;
	
	outcomeTitle = createFontString( "bigfixed", 1.0 );
	outcomeTitle setPoint( "TOP", undefined, 0, 50 );
	outcomeTitle.foreground = true;
	outcomeTitle.glowAlpha = 1;
	outcomeTitle.hideWhenInMenu = false;
	outcomeTitle.archived = false;

	outcomeTitle setText( game["strings"][outcome] );
	outcomeTitle.alpha = 0;
	outcomeTitle fadeOverTime( 0.5 );
	outcomeTitle.alpha = 1;	
	
	switch( outcome )
	{
		case "victory":
			outcomeTitle.glowColor = (0.6, 0.9, 0.6);
			break;
		default:
			outcomeTitle.glowColor = (0.9, 0.6, 0.6);
			break;
	}

	centerIcon = createIcon( game["icons"][team], 64, 64 );
	centerIcon setParent( outcomeTitle );
	centerIcon setPoint( "TOP", "BOTTOM", 0, 30 );
	centerIcon.foreground = true;
	centerIcon.hideWhenInMenu = false;
	centerIcon.archived = false;
	centerIcon.alpha = 0;
	centerIcon fadeOverTime( 0.5 );
	centerIcon.alpha = 1;	
	
	wait ( 3.0 );
	
	outcomeTitle destroyElem();
	centerIcon destroyElem();
}

new_kc_elements()
{
	if ( !isDefined( self.kc_skiptext ) )
	{
		self.kc_skiptext = newClientHudElem( self );
		self.kc_skiptext.archived = false;
		self.kc_skiptext.x = 0;
		self.kc_skiptext.alignX = "center";
		self.kc_skiptext.alignY = "top";
		self.kc_skiptext.horzAlign = "center_adjustable";
		self.kc_skiptext.vertAlign = "top_adjustable";
		self.kc_skiptext.sort = 1; // force to draw after the bars
		self.kc_skiptext.font = "default";
		self.kc_skiptext.foreground = true;
		self.kc_skiptext.hideWhenInMenu = true;

		if ( level.splitscreen )
		{
			self.kc_skiptext.y = 20;
			self.kc_skiptext.fontscale = 1.2; // 1.8/1.5
		}
		else
		{
			self.kc_skiptext.y = 32;
			self.kc_skiptext.fontscale = 1.8;
		}
	}

	if ( !isDefined( self.kc_othertext ) )
	{
		self.kc_othertext = newClientHudElem( self );
		self.kc_othertext.archived = false;
		self.kc_othertext.y = 47;
		self.kc_othertext.alignX = "CENTER";
		self.kc_othertext.alignY = "CENTER";
		self.kc_othertext.horzAlign = "center";
		self.kc_othertext.vertAlign = "middle";
		self.kc_othertext.sort = 10; // force to draw after the bars
		self.kc_othertext.font = "small";
		self.kc_othertext.foreground = true;
		self.kc_othertext.hideWhenInMenu = true;

		if ( level.splitscreen )
		{
			self.kc_othertext.x = 16;
			self.kc_othertext.fontscale = 1.2;
		}
		else
		{
			self.kc_othertext.x = 96;
			self.kc_othertext.fontscale = 1.6;
		}
	}

	if ( !isDefined( self.kc_icon ) )
	{
		self.kc_icon = newClientHudElem( self );
		self.kc_icon.archived = false;
		self.kc_icon.x = 16;
		self.kc_icon.y = 16;
		self.kc_icon.alignX = "left";
		self.kc_icon.alignY = "top";
		self.kc_icon.horzAlign = "center";
		self.kc_icon.vertAlign = "middle";
		self.kc_icon.sort = 1; // force to draw after the bars
		self.kc_icon.foreground = true;
		self.kc_icon.hideWhenInMenu = true;
	}

	if ( !level.splitscreen )
	{
		if ( !isdefined( self.kc_timer ) )
		{
			self.kc_timer = createFontString( "hudbig", 1.2 );
			self.kc_timer.archived = false;
			self.kc_timer.x = 0;
			self.kc_timer.alignX = "center";
			self.kc_timer.alignY = "middle";
			self.kc_timer.horzAlign = "center_safearea";
			self.kc_timer.vertAlign = "top_adjustable";
			self.kc_timer.y = 42; //42 is Default
			self.kc_timer.sort = 1; // force to draw after the bars
			self.kc_timer.font = "hudbig";
			self.kc_timer.foreground = true;
			self.kc_timer.hideWhenInMenu = true;
		}
	}
}

displayGameEndHook( winner, endReasonText )
{	
	// catching gametype, since DM forceEnd sends winner as player entity, instead of string
	foreach ( player in level.players )
	{
		if ( isDefined( player.connectedPostGame ) || player.pers["team"] == "spectator" )
			continue;
		
		if ( level.teamBased )
			player thread maps\mp\gametypes\_hud_message::teamOutcomeNotify( winner, false, endReasonText );
		else
			player thread maps\mp\gametypes\_hud_message::outcomeNotify( winner, endReasonText );
	}
	
	level notify ( "game_win", winner );
	
	maps\mp\gametypes\_gamelogic::roundEndWait( level.postRoundTime, true );
}

scorePopup_renewed( amount, bonus, hudColor, glowAlpha )
{
	self endon( "disconnect" );
	self endon( "joined_team" );
	self endon( "joined_spectators" );
	if ( amount == 0 ) return;
	self notify( "scorePopup" );
	self endon( "scorePopup" );
	self.xpUpdateTotal += amount;
	self.bonusUpdateTotal += bonus;
	wait ( 0.05 );
	if ( self.xpUpdateTotal < 0 ) self.hud_scorePopup.label = &"";
	else self.hud_scorePopup.label = &"MP_PLUS";
	self.hud_scorePopup.color = hudColor;
	self.hud_scorePopup.glowColor = hudColor;
	self.hud_scorePopup.glowAlpha = glowAlpha;

    self.hud_scorePopup setValue(self.xpUpdateTotal);	
    
	self.hud_scorePopup.alpha = 0.85;
	self.hud_scorePopup thread maps\mp\gametypes\_hud::fontPulse( self );
	increment = max( int( self.bonusUpdateTotal / 20 ), 1 );
	if ( self.bonusUpdateTotal )
	{
		while ( self.bonusUpdateTotal > 0 )
		{
			self.xpUpdateTotal += min( self.bonusUpdateTotal, increment );
			self.bonusUpdateTotal -= min( self.bonusUpdateTotal, increment );

            self.hud_scorePopup setValue(self.xpUpdateTotal);
            
			wait ( 0.05 );
		}
	}
	else
	{
		wait ( 1.0 );
	}
	self.hud_scorePopup fadeOverTime( 0.75 );
	self.hud_scorePopup.alpha = 0;
	self.xpUpdateTotal = 0;
}

on_new_player_connect()
{
	for ( ;; )
	{
		level waittill( "connected", player );

		/#

		if ( getDvarInt( "scr_forceSequence" ) )
			player setPlayerData( "experience", 145499 );

#/
		player.pers["rankxp"] = player maps\mp\gametypes\_persistence::statGet( "experience" );

		if ( player.pers["rankxp"] < 0 ) // paranoid defensive
			player.pers["rankxp"] = 0;

		rankId = player maps\mp\gametypes\_rank::getRankForXp( player maps\mp\gametypes\_rank::getRankXP() );
		player.pers[ "rank" ] = rankId;
		player.pers[ "participation" ] = 0;

		player.xpUpdateTotal = 0;
		player.bonusUpdateTotal = 0;

		prestige = player maps\mp\gametypes\_rank::getPrestigeLevel();
		player setRank( rankId, prestige );
		player.pers["prestige"] = prestige;

		player.postGamePromotion = false;

		if ( !isDefined( player.pers["postGameChallenges"] ) )
		{
			player setClientDvars(	"ui_challenge_1_ref", "",
			                        "ui_challenge_2_ref", "",
			                        "ui_challenge_3_ref", "",
			                        "ui_challenge_4_ref", "",
			                        "ui_challenge_5_ref", "",
			                        "ui_challenge_6_ref", "",
			                        "ui_challenge_7_ref", ""
			                     );
		}

		player setClientDvar(	"ui_promotion", 0 );

		if ( !isDefined( player.pers["summary"] ) )
		{
			player.pers["summary"] = [];
			player.pers["summary"]["xp"] = 0;
			player.pers["summary"]["score"] = 0;
			player.pers["summary"]["challenge"] = 0;
			player.pers["summary"]["match"] = 0;
			player.pers["summary"]["misc"] = 0;

			// resetting game summary dvars
			player setClientDvar( "player_summary_xp", "0" );
			player setClientDvar( "player_summary_score", "0" );
			player setClientDvar( "player_summary_challenge", "0" );
			player setClientDvar( "player_summary_match", "0" );
			player setClientDvar( "player_summary_misc", "0" );
		}


		// resetting summary vars

		player setClientDvar( "ui_opensummary", 0 );

		player maps\mp\gametypes\_missions::updateChallenges();
		player.explosiveKills[0] = 0;
		player.xpGains = [];

		player.hud_scorePopup = newClientHudElem( player );
		player.hud_scorePopup.horzAlign = "center";
		player.hud_scorePopup.vertAlign = "middle";
		player.hud_scorePopup.alignX = "center";
		player.hud_scorePopup.alignY = "middle";
		player.hud_scorePopup.x = 0;

		if ( level.splitScreen )
			player.hud_scorePopup.y = -40;
		else
			player.hud_scorePopup.y = -60;

		player.hud_scorePopup.font = "hudbig";
		player.hud_scorePopup.fontscale = 1;
		player.hud_scorePopup.archived = false;
		player.hud_scorePopup.color = ( 0.5, 0.5, 0.5 );
		player.hud_scorePopup.sort = 10000;
		player.hud_scorePopup maps\mp\gametypes\_hud::fontPulseInit( 3.0 );

		player thread maps\mp\gametypes\_rank::onPlayerSpawned();
		player thread maps\mp\gametypes\_rank::onJoinedTeam();
		player thread maps\mp\gametypes\_rank::onJoinedSpectators();
	}
}