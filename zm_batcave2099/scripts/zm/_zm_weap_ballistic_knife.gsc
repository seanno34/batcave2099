// Decompiled by Serious. Credits to Scoba for his original tool, Cerberus, which I heavily upgraded to support remaining features, other games, and other platforms.
#using scripts\codescripts\struct;
#using scripts\shared\util_shared;
#using scripts\shared\clientfield_shared;
#using scripts\zm\_zm_stats;

#define RETRIEVE_TRIGGER_HEIGHT 100
#define RETRIEVE_TRIGGER_RADIUS 50

#namespace _zm_weap_ballistic_knife;

function init()
{
	if(!isdefined(level.ballistic_knife_autorecover))
	{
		level.ballistic_knife_autorecover = 1;
	}
}

function on_spawn(watcher, player)
{
	player endon("death");
	player endon("disconnect");
	player endon("zmb_lost_knife");
	level endon("game_ended");
	self waittill("stationary", endpos, normal, angles, attacker, prey, bone);
	isfriendly = 0;
	if(isdefined(endpos))
	{
		retrievable_model = spawn("script_model", endpos);
		stuck_model = "wpn_batarang_2099_projectile";
		if ( isdefined( watcher.weapon ) && isdefined( watcher.weapon.name ) && IsSubStr( watcher.weapon.name, "upgraded" ) )
		{
			stuck_model = "wpn_batarang_2099_up_projectile";
		}
		retrievable_model setmodel( stuck_model );
		retrievable_model setowner(player);
		retrievable_model.owner = player;
		// Accepted stuck tilt: +70 degrees of pitch. Baking this rotation into the xmodel crashes map load, so keep the tilt here.
		retrievable_model.angles = ( angles[0] + 70, angles[1], angles[2] );
		retrievable_model.weapon = watcher.weapon;
		if(isdefined(prey))
		{
			if(isplayer(prey) && player.team == prey.team)
			{
				isfriendly = 1;
			}
			else if(isai(prey) && player.team == prey.team)
			{
				isfriendly = 1;
			}
			if(!isfriendly)
			{
				retrievable_model linkto(prey, bone);
				retrievable_model thread force_drop_knives_to_ground_on_death(player, prey);
			}
			else if(isfriendly)
			{
				retrievable_model physicslaunch(normal, (randomint(10), randomint(10), randomint(10)));
				normal = (0, 0, 1);
			}
		}
		watcher.objectarray[watcher.objectarray.size] = retrievable_model;
		if(isfriendly)
		{
			retrievable_model waittill("stationary");
		}
		retrievable_model thread drop_knives_to_ground(player);
		if(isfriendly)
		{
			player notify("ballistic_knife_stationary", retrievable_model, normal);
		}
		else
		{
			player notify("ballistic_knife_stationary", retrievable_model, normal, prey);
		}
	}
}

function on_spawn_retrieve_trigger(watcher, player)
{
	player endon("death");
	player endon("disconnect");
	player endon("zmb_lost_knife");
	level endon("game_ended");
	player waittill("ballistic_knife_stationary", retrievable_model, normal, prey);
	if(!isdefined(retrievable_model))
	{
		return;
	}
	vec_scale = 10;
	trigger_pos = [];
	if ( isdefined( prey ) && ( isPlayer( prey ) || isAI( prey ) ) )
	{
		trigger_pos[0] = prey.origin[0];
		trigger_pos[1] = prey.origin[1];
		trigger_pos[2] = prey.origin[2] + vec_scale;
	}
	else
	{
		trigger_pos[0] = retrievable_model.origin[0] + (vec_scale * normal[0]);
		trigger_pos[1] = retrievable_model.origin[1] + (vec_scale * normal[1]);
		trigger_pos[2] = retrievable_model.origin[2] + (vec_scale * normal[2]);
	}
	
	//This highlights the model
	retrievable_model clientfield::set( "retrievable", 1 );
	
    // I know it's jank but not sure why it breaks otherwhise
	if(isdefined(level.ballistic_knife_autorecover) && level.ballistic_knife_autorecover)
	{
	    trigger_pos[2] -= RETRIEVE_TRIGGER_HEIGHT / 2;
		pickup_trigger = spawn( "trigger_radius", (trigger_pos[0], trigger_pos[1], trigger_pos[2]), 0, RETRIEVE_TRIGGER_RADIUS, RETRIEVE_TRIGGER_HEIGHT );
	}
	else
	{
	    trigger_pos[2] -= RETRIEVE_TRIGGER_HEIGHT / 2;
		pickup_trigger = spawn( "trigger_radius", (trigger_pos[0], trigger_pos[1], trigger_pos[2]), 0, RETRIEVE_TRIGGER_RADIUS, RETRIEVE_TRIGGER_HEIGHT );
	}
	pickup_trigger.owner = player;
	retrievable_model.retrievabletrigger = pickup_trigger;
	hint_string = &"WEAPON_BALLISTIC_KNIFE_PICKUP";
	if(isdefined(hint_string))
	{
		pickup_trigger sethintstring(hint_string);
	}
	else
	{
		pickup_trigger sethintstring(&"GENERIC_PICKUP");
	}
	pickup_trigger setteamfortrigger(player.team);
	player clientclaimtrigger(pickup_trigger);
	pickup_trigger enablelinkto();
	if(isdefined(prey))
	{
		pickup_trigger linkto(prey);
	}
	else
	{
		pickup_trigger linkto(retrievable_model);
	}
	if(isdefined(level.knife_planted))
	{
		[[level.knife_planted]](retrievable_model, pickup_trigger, prey);
	}
	retrievable_model thread watch_use_trigger(pickup_trigger, retrievable_model, &pick_up, watcher.weapon, watcher.pickupsoundplayer, watcher.pickupsound);
	player thread watch_shutdown(pickup_trigger, retrievable_model);
}

function watch_use_trigger(trigger, model, callback, weapon, playersoundonuse, npcsoundonuse)
{
	self endon("death");
	self endon("delete");
	level endon("game_ended");
	max_ammo = weapon.maxammo + 1;
	autorecover = isdefined(level.ballistic_knife_autorecover) && level.ballistic_knife_autorecover;
	while(true)
	{
		trigger waittill("trigger", player);
		if(!isalive(player))
		{
			continue;
		}
		if(!player isonground() && (!(isdefined(trigger.force_pickup) && trigger.force_pickup)))
		{
			continue;
		}
		if(isdefined(trigger.triggerteam) && player.team != trigger.triggerteam)
		{
			continue;
		}
		if(isdefined(trigger.claimedby) && player != trigger.claimedby)
		{
			continue;
		}
		ammo_stock = player getweaponammostock(weapon);
		ammo_clip = player getweaponammoclip(weapon);
		current_weapon = player getcurrentweapon();
		total_ammo = ammo_stock + ammo_clip;
		
		// see if this player hasn't reloaded yet, we make this check so you can't pick it up before your stock ammo has updated
		//	if your stock ammo hasn't updated then you'll take it but you won't get it in your reserves, it just goes away
		hasReloaded = true;
		if ( total_ammo > 0 && ammo_stock == total_ammo )
			hasReloaded = false;

		if ( total_ammo >= max_ammo || !hasReloaded )
			continue;

		if ( isdefined( playerSoundOnUse ) )
			player playLocalSound( playerSoundOnUse );
		if ( isdefined( npcSoundOnUse ) )
			player playSound( npcSoundOnUse );
			player thread [[callback]](weapon, model, trigger);
			break;
	}
}

function pick_up(weapon, model, trigger)
{
	if(!self hasweapon(weapon))
	{
		self GiveWeapon(weapon);
		self SetWeaponAmmoClip(weapon, 1);
		self SetWeaponAmmoStock(weapon, 0);
		self SwitchToWeapon(weapon);
	}
	else
	{
		current_weapon = self getcurrentweapon();
		if(current_weapon != weapon)
		{
			clip_ammo = self getweaponammoclip(weapon);
			if(!clip_ammo)
			{
				self setweaponammoclip(weapon, 1);
			}
			else
			{
				new_ammo_stock = self getweaponammostock(weapon) + 1;
				self setweaponammostock(weapon, new_ammo_stock);
			}
		}
		else
		{
			new_ammo_stock = self getweaponammostock(weapon) + 1;
			self setweaponammostock(weapon, new_ammo_stock);
		}
	}
	self zm_stats::increment_client_stat("ballistic_knives_pickedup");
	self zm_stats::increment_player_stat("ballistic_knives_pickedup");
	model destroy_ent();
	trigger destroy_ent();
}

function destroy_ent()
{
	if(isdefined(self))
	{
		self delete();
	}
}

function watch_shutdown(trigger, model)
{
	self util::waittill_any("death", "disconnect", "zmb_lost_knife");
	trigger destroy_ent();
	model destroy_ent();
}

function drop_knives_to_ground(player)
{
	player endon("death");
	player endon("zmb_lost_knife");
	for(;;)
	{
		level waittill("drop_objects_to_ground", origin, radius);
		if(distancesquared(origin, self.origin) < (radius * radius))
		{
			self physicslaunch((0, 0, 1), vectorscale((1, 1, 1), 5));
			self thread update_retrieve_trigger(player);
		}
	}
}

function force_drop_knives_to_ground_on_death(player, prey)
{
	self endon("death");
	player endon("zmb_lost_knife");
	prey waittill("death");
	self unlink();
	self physicslaunch((0, 0, 1), vectorscale((1, 1, 1), 5));
	self thread update_retrieve_trigger(player);
}

function update_retrieve_trigger(player)
{
	self endon("death");
	player endon("zmb_lost_knife");
	if(isdefined(level.custom_update_retrieve_trigger))
	{
		self [[level.custom_update_retrieve_trigger]](player);
		return;
	}
	self waittill("stationary");
	trigger = self.retrievabletrigger;
	trigger.origin = (self.origin[0], self.origin[1], self.origin[2] + 10);
	trigger linkto(self);
}
