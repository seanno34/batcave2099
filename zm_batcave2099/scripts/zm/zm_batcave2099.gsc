#using scripts\codescripts\struct;
#using scripts\shared\aat_shared;
#using scripts\shared\clientfield_shared;
#using scripts\shared\exploder_shared;
#using scripts\shared\flag_shared;
#using scripts\shared\util_shared;

#using scripts\shared\ai\zombie_utility;
#using scripts\zm\zm_usermap;
#using scripts\zm\_zm;
#using scripts\zm\_zm_zonemgr;
#using scripts\zm\_zm_weapons;
#using scripts\zm\_zm_weap_ballistic_knife;
#using scripts\zm\_zm_perk_widows_wine;
#using scripts\zm\zm_batcave2099_electric_cherry;
#using scripts\zm\_zm_perks;
#using scripts\zm\_zm_score;
#using scripts\zm\_zm_utility;

#precache( "triggerstring", "ZOMBIE_BUTTON_BUY_CLEAR_DEBRIS_COST", "1000" );
#precache( "triggerstring", "ZOMBIE_BUTTON_BUY_OPEN_DOOR_COST", "1500" );
#precache( "triggerstring", "ZOMBIE_BUTTON_BUY_OPEN_DOOR_COST", "2000" );
#precache( "triggerstring", "ZOMBIE_NEED_POWER" );
#precache( "triggerstring", "ZOMBIE_RANDOM_PERK_BUY", "1500" );
#precache( "triggerstring", "ZOMBIE_RANDOM_PERK_ELSEWHERE" );
#precache( "triggerstring", "ZOMBIE_RANDOM_PERK_TOO_MANY", "13" );
#precache( "triggerstring", "ZM_BATCAVE2099_ELECTRIC_CHERRY", "2000" );
#precache( "triggerstring", "ZM_BATCAVE2099_PART" );
#precache( "triggerstring", "ZM_BATCAVE2099_RESTORE" );
#precache( "triggerstring", "ZM_BATCAVE2099_RESTORE_PARTS" );
#precache( "triggerstring", "ZM_BATCAVE2099_PARTS_FOUND" );
#precache( "triggerstring", "ZM_BATCAVE2099_CAR_DAMAGED" );
#precache( "triggerstring", "ZM_BATCAVE2099_CAR_READY" );
#precache( "triggerstring", "ZM_BATCAVE2099_TRAP_ACTIVE" );
#precache( "triggerstring", "ZM_BATCAVE2099_TRAP_WAIT" );
#precache( "triggerstring", "ZM_BATCAVE2099_SECRET_BUY" );
#precache( "model", "veh_zm_batcave2099_batmobile_up" );
#precache( "model", "p7_crate_plastic_tech_01" );
#precache( "model", "p7_zm_batcave2099_bat_turret" );
#precache( "model", "tag_origin" );
#precache( "model", "p7_zm_der_door_buy_std_onepiece" );
#precache( "model", "p7_barricade_metal_gate_02" );
#precache( "model", "p7_sin_rock_park_08" );
#precache( "model", "wpn_batarang_2099_projectile" );
#precache( "model", "wpn_batarang_2099_up_projectile" );
#precache( "model", "p7_zm_batcave2099_love_note" );
#precache( "model", "p7_zm_batcave2099_bat_red_eyes" );
#precache( "model", "p7_zm_batcave2099_secret_wall" );
#precache( "model", "p7_zm_batcave2099_trophy_stand" );
#precache( "model", "fx_zm_batcave2099_beam" );
#precache( "model", "c_zm_batcave2099_joker_body1" );
#precache( "model", "c_zm_batcave2099_joker_body2" );
#precache( "model", "c_zm_batcave2099_joker_head1" );
#precache( "model", "c_zm_batcave2099_joker_head2" );
#precache( "model", "c_zm_batcave2099_joker_head3" );
#precache( "fx", "fire/fx_fire_vehicle_sector" );
#precache( "fx", "zombie/fx_muz_md_rifle_3p_ugw_zmb" );
#precache( "fx", "weapon/fx_ai_human_tracer_fire_single" );
#precache( "fx", "zombie/fx_fire_torso_zmb" );
#precache( "fx", "dlc0/factory/fx_teleporter_elec_strike_os" );
#precache( "fx", "electric/fx_elec_sparks_burst_xsm_omni_blue_os" );
#precache( "fx", "explosions/fx_exp_grenade_emp" );

#namespace zm_batcave2099;

function autoexec batcave2099_clientfields()
{
	clientfield::register( "world", "batcave_restore_flash", 1, 1, "int" );
	clientfield::register( "world", "batcave_pool_lights", 1, 1, "int" );
	clientfield::register( "world", "batcave_tunnel_lights", 1, 1, "int" );
	clientfield::register( "world", "batcave_ledge_lights", 1, 1, "int" );
	clientfield::register( "allplayers", "batcave_flashlight", 1, 1, "int" );
}

function main()
{
	level.dog_rounds_allowed = 0;
	level._zombie_custom_add_weapons = &batcave2099_add_weapons;
	level.zombie_init_done = &batcave2099_joker_skin;

	zm_usermap::main();
	batcave2099_keep_start_spawns();

	level.player_starting_points = 50000;
	level.perk_purchase_limit = 13;
	level thread batcave2099_starting_points();

	level.zone_manager_init_func = &batcave2099_zone_init;
	level.create_spawner_list_func = &batcave2099_create_spawner_list;

	start_zones = [];
	start_zones[0] = "start_zone";
	level thread zm_zonemgr::manage_zones( start_zones );
	level thread batcave2099_fog();
	level thread batcave2099_waterfall_sound();
	level thread batcave2099_debris_rock_sound();
	level thread batcave2099_station_power();
	level thread batcave2099_pool_lights();
	level thread batcave2099_tunnel_lights();
	level thread batcave2099_power_lights();
	level thread batcave2099_cave_beam();
	level thread batcave2099_flashlight();
	level thread batcave2099_wunderfizz();
	level thread batcave2099_upgraded_hands();
	level.batcave_vehicle_power_on = false;
	level thread batcave2099_batmobile_reveal();
	level thread batcave2099_platform_lights();
	level thread batcave2099_love_note();
	level thread batcave2099_batmobile_beam();
	level thread batcave2099_batmobile_restore();
	level thread batcave2099_grapnel();
	level thread batcave2099_batarang_pierce();
	level thread batcave2099_batarang_spin();
	level thread batcave2099_batarang_wall();
	level thread batcave2099_batdrive_killzone();
	level thread batcave2099_joker_skin_watch();
	level thread batcave2099_armory_door_buy();
	level thread batcave2099_secret_wall();
	level thread batcave2099_secret_ledges();
	level thread batcave2099_bat_hunt();
	level thread batcave2099_pap_keep();
}

function batcave2099_armory_door_buy()
{
	wait 1;
	doors = GetEntArray( "armory_door", "targetname" );
	foreach ( door in doors )
	{
		if ( isdefined( door.classname ) && door.classname == "script_model" )
		{
			door NotSolid();
		}
	}
}

function batcave2099_joker_skin()
{
	if ( isdefined( self.archetype ) && self.archetype != "zombie" )
	{
		return;
	}
	self batcave2099_joker_skin_set();
}

function batcave2099_joker_skin_watch()
{
	for ( ;; )
	{
		if ( isdefined( level.zombie_team ) )
		{
			zombies = GetAITeamArray( level.zombie_team );
			foreach ( zombie in zombies )
			{
				if ( isdefined( zombie ) && isalive( zombie ) && ( !isdefined( zombie.model ) || !IsSubStr( zombie.model, "joker" ) ) )
				{
					zombie batcave2099_joker_skin_set();
				}
			}
		}
		wait 0.5;
	}
}

function batcave2099_joker_skin_set()
{
	body = "c_zm_batcave2099_joker_body1";
	if ( isdefined( self.model ) && IsSubStr( self.model, "body2" ) )
	{
		body = "c_zm_batcave2099_joker_body2";
	}
	else if ( !isdefined( self.model ) || ( !IsSubStr( self.model, "body1" ) && !IsSubStr( self.model, "joker" ) ) )
	{
		if ( RandomInt( 2 ) == 1 )
		{
			body = "c_zm_batcave2099_joker_body2";
		}
	}

	head = "c_zm_batcave2099_joker_head1";
	roll = RandomInt( 3 );
	if ( roll == 1 )
	{
		head = "c_zm_batcave2099_joker_head2";
	}
	else if ( roll == 2 )
	{
		head = "c_zm_batcave2099_joker_head3";
	}

	self SetModel( body );
	self DetachAll();
	self Attach( head, "", true );
	self.headModel = head;
}

function batcave2099_grapnel()
{
	for ( ;; )
	{
		level waittill( "connected", player );
		player thread batcave2099_grapnel_watch();
	}
}

function batcave2099_grapnel_watch()
{
	self endon( "disconnect" );
	self thread batcave2099_grapnel_ammo_watch();
	self thread batcave2099_grapnel_attack_watch();

	for ( ;; )
	{
		self waittill( "weapon_fired", weapon );
		if ( !self batcave2099_holding_grapnel( weapon ) )
		{
			continue;
		}
		if ( !self batcave2099_grapnel_shot_allowed() )
		{
			continue;
		}
		self thread batcave2099_grapnel_fire();
	}
}

function batcave2099_grapnel_attack_watch()
{
	self endon( "disconnect" );

	for ( ;; )
	{
		while ( !self AttackButtonPressed() )
		{
			wait 0.05;
		}

		if ( self batcave2099_holding_grapnel( self GetCurrentWeapon() ) && self batcave2099_grapnel_has_ammo() )
		{
			self thread batcave2099_grapnel_fire();
		}

		while ( self AttackButtonPressed() )
		{
			wait 0.05;
		}
	}
}

function batcave2099_holding_grapnel( weapon )
{
	if ( isdefined( weapon ) && isdefined( weapon.name ) && IsSubStr( weapon.name, "grapnel_gun" ) )
	{
		return true;
	}

	current = self GetCurrentWeapon();
	if ( isdefined( current ) && isdefined( current.name ) && IsSubStr( current.name, "grapnel_gun" ) )
	{
		return true;
	}

	return false;
}

function batcave2099_grapnel_ammo_watch()
{
	self endon( "disconnect" );
	self.batcave_grapnel_seen_clip = 0;

	for ( ;; )
	{
		weapon = self GetCurrentWeapon();
		if ( self batcave2099_holding_grapnel( weapon ) )
		{
			clip = self GetWeaponAmmoClip( weapon );
			if ( clip > 0 )
			{
				self.batcave_grapnel_seen_clip = clip;
			}
		}
		wait 0.05;
	}
}

function batcave2099_grapnel_has_ammo()
{
	weapon = self GetCurrentWeapon();
	if ( !self batcave2099_holding_grapnel( weapon ) )
	{
		return false;
	}

	return self GetWeaponAmmoClip( weapon ) > 0;
}

function batcave2099_grapnel_shot_allowed()
{
	if ( self batcave2099_grapnel_has_ammo() )
	{
		return true;
	}

	return isdefined( self.batcave_grapnel_seen_clip ) && self.batcave_grapnel_seen_clip > 0;
}

function batcave2099_grapnel_upgraded( weapon )
{
	return isdefined( weapon ) && isdefined( weapon.name ) && IsSubStr( weapon.name, "grapnel_gun_upgraded" );
}

function batcave2099_grapnel_fire()
{
	self endon( "disconnect" );
	if ( isdefined( self.batcave_grapnel_busy ) && self.batcave_grapnel_busy )
	{
		return;
	}

	weapon = self GetCurrentWeapon();
	if ( !self batcave2099_holding_grapnel( weapon ) )
	{
		return;
	}
	if ( !self batcave2099_grapnel_shot_allowed() )
	{
		return;
	}

	self.batcave_grapnel_busy = true;
	self.batcave_grapnel_seen_clip = 0;
	clip = self GetWeaponAmmoClip( weapon );
	self PlaySound( "grapnel_gun_fire" );
	start = self GetEye();
	dir = AnglesToForward( self GetPlayerAngles() );
	max_hits = 1;
	range = 1675;
	if ( self batcave2099_grapnel_upgraded( weapon ) )
	{
		max_hits = 10;
		range = 3750;
	}
	hit_zombie = self batcave2099_pierce_line( start, dir, max_hits, 150, weapon, range );
	if ( hit_zombie < 1 )
	{
		trace = BulletTrace( start, start + ( dir * range ), true, self );
		if ( trace["fraction"] < 1 )
		{
			self batcave2099_grapnel_pull( trace["position"] );
		}
	}

	if ( clip > 0 && self GetWeaponAmmoClip( weapon ) >= clip )
	{
		self SetWeaponAmmoClip( weapon, clip - 1 );
	}
	self.batcave_grapnel_seen_clip = self GetWeaponAmmoClip( weapon );

	wait 0.4;
	self.batcave_grapnel_busy = false;
}

function batcave2099_is_batarang( weapon )
{
	if ( !isdefined( weapon ) )
	{
		return false;
	}
	if ( isdefined( weapon.name ) && IsSubStr( weapon.name, "grapnel_gun" ) )
	{
		return false;
	}
	if ( isdefined( weapon.isBallisticKnife ) && weapon.isBallisticKnife )
	{
		return true;
	}
	if ( isdefined( weapon.name ) && IsSubStr( weapon.name, "knife_ballistic" ) )
	{
		return true;
	}

	return false;
}

function batcave2099_is_batarang_upgraded( weapon )
{
	if ( !batcave2099_is_batarang( weapon ) )
	{
		return false;
	}
	if ( zm_weapons::is_weapon_upgraded( weapon ) )
	{
		return true;
	}
	if ( isdefined( weapon.name ) && IsSubStr( weapon.name, "upgraded" ) )
	{
		return true;
	}

	return false;
}

function batcave2099_held_batarang()
{
	weapons = self GetWeaponsListPrimaries();
	foreach ( weapon in weapons )
	{
		if ( batcave2099_is_batarang( weapon ) && self HasWeapon( weapon ) )
		{
			return weapon;
		}
	}

	return undefined;
}

function batcave2099_strip_batarang()
{
	weapons = self GetWeaponsList( true );
	foreach ( weapon in weapons )
	{
		if ( batcave2099_is_batarang( weapon ) )
		{
			self TakeWeapon( weapon );
		}
	}

	plain = GetWeapon( "knife_ballistic" );
	if ( isdefined( plain ) && plain != level.weaponNone && self HasWeapon( plain ) )
	{
		self TakeWeapon( plain );
	}

	upgraded = GetWeapon( "knife_ballistic_upgraded" );
	if ( isdefined( upgraded ) && upgraded != level.weaponNone && self HasWeapon( upgraded ) )
	{
		self TakeWeapon( upgraded );
	}
}

function batcave2099_batarang_slot_count()
{
	count = 0;
	weapons = self GetWeaponsListPrimaries();
	foreach ( weapon in weapons )
	{
		if ( zm_weapons::is_weapon_included( weapon ) || zm_weapons::is_weapon_upgraded( weapon ) )
		{
			count++;
		}
	}

	return count;
}

function batcave2099_give_batarang( weapon )
{
	self batcave2099_strip_batarang();

	limit = zm_utility::get_player_weapon_limit( self );
	if ( self batcave2099_batarang_slot_count() >= limit )
	{
		current = self GetCurrentWeapon();
		if ( isdefined( current ) && current != level.weaponNone && !zm_utility::is_offhand_weapon( current ) )
		{
			self TakeWeapon( current );
		}
	}

	self GiveWeapon( weapon );
	clip_size = 1;
	if ( isdefined( weapon.clipSize ) && weapon.clipSize > 0 )
	{
		clip_size = weapon.clipSize;
	}
	stock = 4;
	if ( isdefined( weapon.maxammo ) && weapon.maxammo > 0 )
	{
		stock = weapon.maxammo;
	}
	self SetWeaponAmmoClip( weapon, clip_size );
	self SetWeaponAmmoStock( weapon, stock );
	self SwitchToWeapon( weapon );
	self GiveStartAmmo( weapon );
}

function batcave2099_batarang_wall()
{
	players = GetPlayers();
	foreach ( player in players )
	{
		player thread batcave2099_batarang_wall_player();
	}

	for ( ;; )
	{
		level waittill( "connected", player );
		player thread batcave2099_batarang_wall_player();
	}
}

function batcave2099_batarang_wall_player()
{
	self endon( "disconnect" );

	for ( ;; )
	{
		if ( !isdefined( self.check_override_wallbuy_purchase ) || self.check_override_wallbuy_purchase != &batcave2099_batarang_wall_purchase )
		{
			if ( isdefined( self.check_override_wallbuy_purchase ) )
			{
				self.batcave_prev_wallbuy = self.check_override_wallbuy_purchase;
			}
			self.check_override_wallbuy_purchase = &batcave2099_batarang_wall_purchase;
		}
		wait 0.25;
	}
}

function batcave2099_batarang_wall_purchase( weapon, trigger )
{
	if ( !batcave2099_is_batarang( weapon ) )
	{
		if ( isdefined( self.batcave_prev_wallbuy ) )
		{
			return self [[ self.batcave_prev_wallbuy ]]( weapon, trigger );
		}
		return false;
	}

	held = self batcave2099_held_batarang();
	if ( isdefined( held ) )
	{
		before = self GetWeaponAmmoClip( held ) + self GetWeaponAmmoStock( held );
		capacity = 5;
		if ( isdefined( held.maxammo ) && held.maxammo > 0 )
		{
			capacity = held.maxammo + 1;
		}
		if ( before >= capacity )
		{
			return true;
		}

		cost = zm_weapons::get_ammo_cost( weapon );
		if ( batcave2099_is_batarang_upgraded( held ) )
		{
			cost = zm_weapons::get_upgraded_ammo_cost( weapon );
		}
		if ( !self zm_score::can_player_purchase( cost ) )
		{
			zm_utility::play_sound_on_ent( "no_purchase" );
			return true;
		}

		self zm_score::minus_to_player_score( cost );
		clip_size = 1;
		if ( isdefined( held.clipSize ) && held.clipSize > 0 )
		{
			clip_size = held.clipSize;
		}
		stock = capacity - clip_size;
		if ( stock < 0 )
		{
			stock = 0;
		}
		self SetWeaponAmmoClip( held, clip_size );
		self SetWeaponAmmoStock( held, stock );
		zm_utility::play_sound_on_ent( "purchase" );
		return true;
	}

	cost = zm_weapons::get_weapon_cost( weapon );
	if ( !self zm_score::can_player_purchase( cost ) )
	{
		zm_utility::play_sound_on_ent( "no_purchase" );
		return true;
	}

	self zm_score::minus_to_player_score( cost );
	self batcave2099_give_batarang( weapon );
	if ( !isdefined( self batcave2099_held_batarang() ) && !self HasWeapon( weapon ) )
	{
		self zm_score::add_to_player_score( cost );
		zm_utility::play_sound_on_ent( "no_purchase" );
		return true;
	}

	zm_utility::play_sound_on_ent( "purchase" );
	return true;
}

function batcave2099_batarang_pierce()
{
	for ( ;; )
	{
		level waittill( "connected", player );
		player thread batcave2099_batarang_pierce_watch();
	}
}

function batcave2099_batarang_pierce_watch()
{
	self endon( "disconnect" );
	self thread batcave2099_batarang_pierce_grenade();

	for ( ;; )
	{
		self waittill( "weapon_fired", weapon );
		self batcave2099_batarang_try_pierce( weapon );
	}
}

function batcave2099_batarang_pierce_grenade()
{
	self endon( "disconnect" );

	for ( ;; )
	{
		self waittill( "grenade_fire", grenade, weapon );
		self batcave2099_batarang_try_pierce( weapon );
	}
}

function batcave2099_batarang_try_pierce( weapon )
{
	if ( !batcave2099_is_batarang_upgraded( weapon ) )
	{
		weapon = self GetCurrentWeapon();
	}
	if ( !batcave2099_is_batarang_upgraded( weapon ) )
	{
		return;
	}
	if ( isdefined( self.batcave_batarang_pierce_time ) && self.batcave_batarang_pierce_time == GetTime() )
	{
		return;
	}

	self.batcave_batarang_pierce_time = GetTime();
	start = self GetEye();
	dir = AnglesToForward( self GetPlayerAngles() );
	self batcave2099_pierce_line( start, dir, 10, 1500, weapon, 8000 );
}

function batcave2099_batarang_spin()
{
	for ( ;; )
	{
		level waittill( "connected", player );
		player thread batcave2099_batarang_spin_watch();
	}
}

function batcave2099_batarang_spin_watch()
{
	self endon( "disconnect" );
	self thread batcave2099_batarang_spin_missile();
	self thread batcave2099_batarang_spin_fired();
	self thread batcave2099_batarang_attack_watch();

	for ( ;; )
	{
		self waittill( "grenade_fire", projectile, weapon );
		self batcave2099_batarang_start_spin( projectile, weapon );
	}
}

function batcave2099_batarang_attack_watch()
{
	self endon( "disconnect" );
	was_down = false;

	for ( ;; )
	{
		down = self AttackButtonPressed();
		if ( down && !was_down && batcave2099_is_batarang( self GetCurrentWeapon() ) )
		{
			self batcave2099_batarang_check_bats();
		}
		was_down = down;
		wait 0.05;
	}
}

function batcave2099_batarang_spin_fired()
{
	self endon( "disconnect" );

	for ( ;; )
	{
		self waittill( "weapon_fired", weapon );
		if ( !batcave2099_is_batarang( weapon ) )
		{
			weapon = self GetCurrentWeapon();
		}
		if ( !batcave2099_is_batarang( weapon ) )
		{
			continue;
		}

		self batcave2099_batarang_check_bats();
		wait 0.05;
		projectile = self batcave2099_batarang_find_missile();
		self batcave2099_batarang_start_spin( projectile, weapon );
	}
}

function batcave2099_batarang_find_missile()
{
	if ( !isdefined( level.missileEntities ) )
	{
		return undefined;
	}

	for ( i = level.missileEntities.size - 1; i >= 0; i-- )
	{
		missile = level.missileEntities[i];
		if ( !isdefined( missile ) || isdefined( missile.batcave_spinning ) )
		{
			continue;
		}
		if ( isdefined( missile.owner ) && missile.owner == self )
		{
			return missile;
		}
	}

	return undefined;
}

function batcave2099_batarang_spin_missile()
{
	self endon( "disconnect" );

	for ( ;; )
	{
		self waittill( "missile_fire", projectile, weapon );
		self batcave2099_batarang_start_spin( projectile, weapon );
	}
}

function batcave2099_batarang_start_spin( projectile, weapon )
{
	if ( !batcave2099_is_batarang( weapon ) )
	{
		weapon = self GetCurrentWeapon();
	}
	if ( !batcave2099_is_batarang( weapon ) )
	{
		return;
	}
	if ( !isdefined( projectile ) || isdefined( projectile.batcave_spinning ) )
	{
		return;
	}

	projectile.batcave_spinning = true;
	self batcave2099_batarang_check_bats();
	projectile thread batcave2099_batarang_spin_flight( weapon );
	projectile thread batcave2099_batarang_bat_watch();
}

function batcave2099_batarang_spin_flight( weapon )
{
	self endon( "death" );

	model = "wpn_batarang_2099_projectile";
	if ( batcave2099_is_batarang_upgraded( weapon ) )
	{
		model = "wpn_batarang_2099_up_projectile";
	}

	self Hide();
	self SetInvisibleToAll();

	visual = spawn( "script_model", self.origin );
	visual.angles = self.angles;
	visual SetModel( model );
	visual NotSolid();
	visual thread batcave2099_batarang_spin_visual( self );
	visual thread batcave2099_batarang_visual_cleanup( self );

	self waittill( "stationary" );
	if ( isdefined( visual ) )
	{
		visual Delete();
	}
}

function batcave2099_batarang_visual_cleanup( projectile )
{
	self endon( "death" );
	projectile waittill( "death" );
	if ( isdefined( self ) )
	{
		self Delete();
	}
}

function batcave2099_batarang_spin_visual( projectile )
{
	self endon( "death" );
	spin = 0;

	while ( isdefined( projectile ) )
	{
		spin = spin + 48;
		if ( spin >= 360 )
		{
			spin = spin - 360;
		}
		self.origin = projectile.origin;
		self.angles = ( projectile.angles[0], projectile.angles[1], projectile.angles[2] + spin );
		wait 0.05;
	}
}

function batcave2099_pierce_line( start, dir, max_hits, damage, weapon, range )
{
	if ( !isdefined( range ) )
	{
		range = 4000;
	}
	wall_trace = BulletTrace( start, start + ( dir * range ), false, self );
	max_dist = range;
	if ( wall_trace["fraction"] < 1 )
	{
		max_dist = Distance( start, wall_trace["position"] ) + 12;
	}

	zombies = GetAITeamArray( level.zombie_team );
	ordered = [];
	foreach ( zombie in zombies )
	{
		if ( !IsAlive( zombie ) )
		{
			continue;
		}

		center = zombie.origin + ( 0, 0, 36 );
		along = VectorDot( center - start, dir );
		if ( along < 12 || along > max_dist )
		{
			continue;
		}

		closest = start + ( dir * along );
		if ( Distance( center, closest ) > 32 )
		{
			continue;
		}

		zombie.batcave_pierce_along = along;
		ordered[ordered.size] = zombie;
	}

	for ( i = 0; i < ordered.size; i++ )
	{
		for ( j = i + 1; j < ordered.size; j++ )
		{
			if ( ordered[j].batcave_pierce_along < ordered[i].batcave_pierce_along )
			{
				swap = ordered[i];
				ordered[i] = ordered[j];
				ordered[j] = swap;
			}
		}
	}

	hits = 0;
	for ( i = 0; i < ordered.size && hits < max_hits; i++ )
	{
		if ( IsAlive( ordered[i] ) )
		{
			ordered[i] DoDamage( damage, ordered[i].origin + ( 0, 0, 36 ), self, self, "none", "MOD_PROJECTILE", 0, weapon );
			hits++;
		}
	}

	batcave2099_bats_along_segment( start, start + ( dir * max_dist ) );
	return hits;
}

function batcave2099_grapnel_pull( dest )
{
	self endon( "disconnect" );
	goal = dest + ( 0, 0, 40 );
	if ( Distance( self.origin, goal ) < 64 )
	{
		return;
	}

	linker = spawn( "script_model", self.origin );
	linker SetModel( "tag_origin" );
	linker.angles = self.angles;
	self PlayerLinkToDelta( linker, "tag_origin", 1, 180, 180, 180, 180 );

	for ( i = 0; i < 40; i++ )
	{
		if ( !isdefined( self ) || !IsAlive( self ) )
		{
			break;
		}

		here = self.origin;
		delta = goal - here;
		if ( Length( delta ) < 48 )
		{
			break;
		}

		step = VectorNormalize( delta ) * 36;
		next = here + step;
		check = BulletTrace( here + ( 0, 0, 36 ), next + ( 0, 0, 36 ), false, self );
		if ( check["fraction"] < 1 )
		{
			break;
		}

		linker.origin = next;
		wait 0.05;
	}

	if ( isdefined( self ) )
	{
		self Unlink();
	}
	if ( isdefined( linker ) )
	{
		linker Delete();
	}
}

function batcave2099_pap_keep()
{
	for ( ;; )
	{
		level waittill( "connected", player );
		player thread batcave2099_pap_keep_player();
	}
}

function batcave2099_pap_keep_player()
{
	self endon( "disconnect" );
	self thread batcave2099_pap_remember_weapon();

	for ( ;; )
	{
		self waittill( "pap_taken" );
		packed = self.batcave_pap_weapon;
		wait 0.25;
		if ( !isdefined( packed ) || self batcave2099_has_pap_weapon( packed ) )
		{
			continue;
		}

		give = packed;
		if ( !zm_weapons::is_weapon_upgraded( packed ) )
		{
			upgrade = zm_weapons::get_upgrade_weapon( packed, false );
			if ( isdefined( upgrade ) && upgrade != level.weaponNone )
			{
				give = upgrade;
			}
		}
		if ( !isdefined( give ) || give == level.weaponNone )
		{
			continue;
		}

		self zm_weapons::weapon_give( give );
		self GiveStartAmmo( give );
		self SwitchToWeapon( give );
	}
}

function batcave2099_pap_remember_weapon()
{
	self endon( "disconnect" );

	for ( ;; )
	{
		weapon = self GetCurrentWeapon();
		if ( batcave2099_is_batarang( weapon ) || ( isdefined( weapon ) && isdefined( weapon.name ) && IsSubStr( weapon.name, "grapnel_gun" ) ) )
		{
			self.batcave_pap_weapon = weapon;
		}
		else if ( !( level flag::exists( "pack_machine_in_use" ) && level flag::get( "pack_machine_in_use" ) ) )
		{
			self.batcave_pap_weapon = undefined;
		}
		wait 0.05;
	}
}

function batcave2099_has_pap_weapon( packed )
{
	if ( self HasWeapon( packed ) )
	{
		return true;
	}

	upgrade = zm_weapons::get_upgrade_weapon( packed, false );
	if ( isdefined( upgrade ) && upgrade != level.weaponNone && self HasWeapon( upgrade ) )
	{
		return true;
	}

	weapons = self GetWeaponsListPrimaries();
	foreach ( weapon in weapons )
	{
		if ( batcave2099_is_batarang( packed ) && batcave2099_is_batarang( weapon ) )
		{
			return true;
		}
		if ( isdefined( packed.name ) && IsSubStr( packed.name, "grapnel_gun" ) && isdefined( weapon.name ) && IsSubStr( weapon.name, "grapnel_gun" ) )
		{
			return true;
		}
	}

	return false;
}

function batcave2099_upgraded_hands()
{
	for ( ;; )
	{
		level waittill( "connected", player );
		player thread batcave2099_upgraded_hands_watch();
	}
}

function batcave2099_upgraded_hands_watch()
{
	self endon( "disconnect" );

	for ( ;; )
	{
		self waittill( "weapon_change_complete" );
		weapon = self GetCurrentWeapon();
		if ( batcave2099_is_batarang_upgraded( weapon ) && !( isdefined( self.batcave_hands_refresh ) && self.batcave_hands_refresh ) )
		{
			self thread batcave2099_refresh_upgraded_hands( weapon );
		}
	}
}

function batcave2099_refresh_upgraded_hands( weapon )
{
	self endon( "disconnect" );
	self.batcave_hands_refresh = true;

	if ( !isdefined( weapon ) || !self HasWeapon( weapon ) )
	{
		plain = GetWeapon( "knife_ballistic_upgraded" );
		if ( isdefined( plain ) && plain != level.weaponNone )
		{
			self GiveWeapon( plain );
			self GiveStartAmmo( plain );
			self SwitchToWeapon( plain );
			self waittill( "weapon_change_complete" );
		}
	}

	self.batcave_hands_refresh = false;
}

function batcave2099_keep_start_spawns()
{
	// Stock spawn code randomly picks side 1 or 2, then drops every start point marked for the other side.
	// These four points are all script_int 1, so a side-2 roll leaves no spawn and the map crashes.
	spawns = struct::get_array( "initial_spawn", "script_noteworthy" );
	foreach ( spawn in spawns )
	{
		spawn.script_int = 0;
	}
}

function batcave2099_starting_points()
{
	level flag::wait_till( "initial_blackscreen_passed" );

	players = GetPlayers();
	foreach ( player in players )
	{
		player.score = 50000;
		player.pers["score"] = 50000;
	}

	level.zombie_vars["zombie_spawn_delay"] = zm::get_zombie_spawn_delay( 10 );
}

function batcave2099_station_power()
{
	displays = GetEntArray( "batcave_station_display", "targetname" );
	foreach ( display in displays )
	{
		display Hide();
	}

	level flag::wait_till( "power_on" );

	displays = GetEntArray( "batcave_station_display", "targetname" );
	foreach ( display in displays )
	{
		display Show();
	}
}

function batcave2099_pool_lights()
{
	level flag::wait_till( "power_on" );

	lights = GetEntArray( "batcave_pool_rim", "targetname" );
	foreach ( light in lights )
	{
		light MoveTo( ( light.origin[0], light.origin[1], -70 ), 0.35, 0.05, 0.1 );
	}

	level clientfield::set( "batcave_pool_lights", 1 );
}

function batcave2099_tunnel_lights()
{
	level flag::wait_till( "power_on" );
	level util::set_lighting_state( 0 );

	lights = GetEntArray( "batcave_tunnel_led", "targetname" );
	foreach ( light in lights )
	{
		light thread batcave2099_tunnel_light_wake();
	}

	level clientfield::set( "batcave_tunnel_lights", 1 );
}

function batcave2099_cave_beam()
{
	HideMiscModels( "batcave_cave_beam" );

	lights = GetEntArray( "batcave_cave_beam", "targetname" );
	foreach ( light in lights )
	{
		if ( isdefined( light.classname ) && light.classname == "light" )
		{
			light.batcave_beam_origin = light.origin;
			light.origin = light.origin + ( 0, 0, -20000 );
		}
	}

	level flag::wait_till( "power_on" );
	level util::set_lighting_state( 0 );

	ShowMiscModels( "batcave_cave_beam" );

	lights = GetEntArray( "batcave_cave_beam", "targetname" );
	foreach ( light in lights )
	{
		if ( isdefined( light.classname ) && light.classname == "light" && isdefined( light.batcave_beam_origin ) )
		{
			light.origin = light.batcave_beam_origin;
		}
	}
}

function batcave2099_tunnel_light_wake()
{
	origin = self.origin;
	self MoveTo( origin + ( 0, 0, 1 ), 0.05 );
	self waittill( "movedone" );
	self MoveTo( origin, 0.05 );
}

function batcave2099_flashlight()
{
	for ( ;; )
	{
		level waittill( "connected", player );
		player thread batcave2099_flashlight_watch();
	}
}

function batcave2099_flashlight_watch()
{
	self endon( "disconnect" );
	self.batcave_flashlight_on = 0;
	last_press = 0;

	for ( ;; )
	{
		if ( self UseButtonPressed() )
		{
			now = GetTime();
			if ( last_press > 0 && ( now - last_press ) <= 350 )
			{
				if ( self.batcave_flashlight_on )
				{
					self.batcave_flashlight_on = 0;
				}
				else
				{
					self.batcave_flashlight_on = 1;
				}
				self clientfield::set( "batcave_flashlight", self.batcave_flashlight_on );
				last_press = 0;
			}
			else
			{
				last_press = now;
			}

			while ( self UseButtonPressed() )
			{
				wait 0.05;
			}
		}
		wait 0.05;
	}
}

function batcave2099_wunderfizz()
{
	machines = GetEntArray( "batcave_wunderfizz", "targetname" );
	if ( machines.size == 0 )
	{
		origins = [];
		origins[0] = ( -85.61, 2883.54, 16 );
		origins[1] = ( 2818.33, 2851.33, 232.5 );
		origins[2] = ( 2435.55, 2206.29, 162.022 );
		machines = [];

		foreach ( origin in origins )
		{
			machines[machines.size] = spawn( "script_origin", origin );
		}
	}

	level.batcave_wunderfizz_machines = machines;
	level.batcave_wunderfizz_active = RandomInt( machines.size );
	level.batcave_wunderfizz_uses = 0;
	level.batcave_wunderfizz_move_at = RandomIntRange( 3, 7 );

	foreach ( machine in machines )
	{
		machine Hide();
		machine thread batcave2099_wunderfizz_think();
	}
}

function batcave2099_wunderfizz_think()
{
	trigger = spawn( "trigger_radius_use", self.origin + ( 0, 0, 40 ), 0, 72, 80 );
	trigger TriggerIgnoreTeam();
	trigger SetCursorHint( "HINT_NOICON" );
	trigger UseTriggerRequireLookAt();
	trigger.busy = false;
	self.wunder_trigger = trigger;

	self thread batcave2099_wunderfizz_hints();

	for ( ;; )
	{
		trigger waittill( "trigger", player );

		if ( trigger.busy )
		{
			continue;
		}

		if ( !level flag::get( "power_on" ) || !batcave2099_wunderfizz_is_active() )
		{
			continue;
		}

		if ( !zm_perks::vending_trigger_can_player_use( player ) )
		{
			wait 0.1;
			continue;
		}

		if ( isdefined( player.is_drinking ) && player.is_drinking > 0 )
		{
			wait 0.1;
			continue;
		}

		perk = batcave2099_wunderfizz_pick( player );
		if ( !isdefined( perk ) || !player zm_utility::can_player_purchase_perk() )
		{
			self PlaySound( "evt_perk_deny" );
			wait 0.5;
			continue;
		}

		if ( !player zm_score::can_player_purchase( 1500 ) )
		{
			self PlaySound( "evt_perk_deny" );
			wait 0.5;
			continue;
		}

		trigger.busy = true;
		PlaySoundAtPosition( "evt_bottle_dispense", self.origin );
		player zm_score::minus_to_player_score( 1500 );
		player.perk_purchased = perk;
		player notify( "perk_purchased", perk );

		gun = player zm_perks::perk_give_bottle_begin( perk );
		player thread batcave2099_batfizz_yeah();
		evt = player util::waittill_any_return( "fake_death", "death", "player_downed", "weapon_change_complete", "perk_abort_drinking", "disconnect" );
		if ( evt == "weapon_change_complete" )
		{
			player thread zm_perks::wait_give_perk( perk, true );
		}
		player zm_perks::perk_give_bottle_end( gun, perk );

		trigger.busy = false;

		level.batcave_wunderfizz_uses++;
		if ( level.batcave_wunderfizz_uses >= level.batcave_wunderfizz_move_at && level.batcave_wunderfizz_machines.size > 1 )
		{
			batcave2099_wunderfizz_move();
		}

		level notify( "batcave_wunderfizz_update" );
	}
}


function batcave2099_batfizz_yeah()
{
	self endon( "disconnect" );
	self endon( "death" );
	self endon( "player_downed" );
	self endon( "perk_abort_drinking" );

	timeout = GetTime() + 3000;
	while ( GetTime() < timeout )
	{
		weapon = self GetCurrentWeapon();
		if ( isdefined( weapon ) && weapon.isPerkBottle )
		{
			break;
		}
		wait 0.05;
	}

	weapon = self GetCurrentWeapon();
	if ( !isdefined( weapon ) || !weapon.isPerkBottle )
	{
		return;
	}

	// vm_perk_bottle_t7_drink swallow notetrack is at 1.9s. Stock gulp is 0.427s.
	// Wait 0.5s after that gulp so the burp can finish.
	wait 2.83;
	self PlaySound( "batcave_batfizz_yeah" );
}

function batcave2099_wunderfizz_hints()
{
	for ( ;; )
	{
		batcave2099_wunderfizz_set_hint( self.wunder_trigger );

		if ( !level flag::get( "power_on" ) )
		{
			level flag::wait_till( "power_on" );
		}
		else
		{
			level waittill( "batcave_wunderfizz_update" );
		}
	}
}

function batcave2099_wunderfizz_set_hint( trigger )
{
	if ( !level flag::get( "power_on" ) )
	{
		trigger SetHintString( "Power must be activated for Batfizz" );
		return;
	}

	if ( !batcave2099_wunderfizz_is_active() )
	{
		trigger SetHintString( "Batfizz is available elsewhere" );
		return;
	}

	players = GetPlayers();
	if ( players.size > 0 && !players[0] zm_utility::can_player_purchase_perk() )
	{
		trigger SetHintString( "You already have too many perks" );
		return;
	}

	trigger SetHintString( "Hold F for Batfizz [Cost: 1500]" );
}

function batcave2099_wunderfizz_is_active()
{
	return level.batcave_wunderfizz_machines[level.batcave_wunderfizz_active] == self;
}

function batcave2099_wunderfizz_move()
{
	next = level.batcave_wunderfizz_active;
	while ( next == level.batcave_wunderfizz_active )
	{
		next = RandomInt( level.batcave_wunderfizz_machines.size );
	}

	level.batcave_wunderfizz_active = next;
	level.batcave_wunderfizz_uses = 0;
	level.batcave_wunderfizz_move_at = RandomIntRange( 3, 7 );
}

function batcave2099_wunderfizz_pick( player )
{
	perks = [];
	perks[0] = "specialty_quickrevive";
	perks[1] = "specialty_armorvest";
	perks[2] = "specialty_doubletap2";
	perks[3] = "specialty_fastreload";
	perks[4] = "specialty_staminup";
	perks[5] = "specialty_deadshot";
	perks[6] = "specialty_additionalprimaryweapon";
	perks[7] = "specialty_widowswine";

	available = [];
	foreach ( perk in perks )
	{
		if ( !player HasPerk( perk ) && !player zm_perks::has_perk_paused( perk ) )
		{
			available[available.size] = perk;
		}
	}

	if ( available.size == 0 )
	{
		return undefined;
	}

	return available[RandomInt( available.size )];
}

function batcave2099_add_weapons()
{
	zm_weapons::load_weapon_spec_from_table( "gamedata/weapons/zm/zm_batcave2099_weapons.csv", 1 );
}

function batcave2099_zone_init()
{
	batcave2099_assign_window_zones();

	level flag::init( "always_on" );
	level flag::set( "always_on" );

	zm_zonemgr::add_adjacent_zone( "start_zone", "cavern_zone", "enter_cavern_zone" );
	zm_zonemgr::add_adjacent_zone( "start_zone", "west_zone", "enter_cavern_zone" );
	zm_zonemgr::add_adjacent_zone( "cavern_zone", "west_zone", "enter_west_zone" );
	zm_zonemgr::add_adjacent_zone( "cavern_zone", "armory_zone", "enter_armory_zone" );
	zm_zonemgr::add_adjacent_zone( "cavern_zone", "platform_zone", "enter_platform_zone" );
	zm_zonemgr::add_adjacent_zone( "platform_zone", "batdrive_zone", "always_on" );
	zm_zonemgr::add_adjacent_zone( "cavern_zone", "alcove_zone", "always_on" );
	zm_zonemgr::add_adjacent_zone( "alcove_zone", "tunnel_zone", "always_on" );
	zm_zonemgr::add_adjacent_zone( "tunnel_zone", "trophy_zone", "always_on" );
	zm_zonemgr::add_adjacent_zone( "platform_zone", "trophy_zone", "always_on" );
	zm_zonemgr::add_adjacent_zone( "cavern_zone", "trophy_zone", "always_on" );
}

function batcave2099_create_spawner_list( zkeys )
{
	zm_zonemgr::create_spawner_list( zkeys );

	if ( batcave2099_player_in_platform_or_batdrive() )
	{
		return;
	}

	kept = [];
	foreach ( loc in level.zm_loc_types["zombie_location"] )
	{
		if ( isdefined( loc.zone_name ) && loc.zone_name == "batdrive_zone" )
		{
			continue;
		}
		kept[kept.size] = loc;
	}
	level.zm_loc_types["zombie_location"] = kept;
}

function batcave2099_player_in_platform_or_batdrive()
{
	if ( zm_zonemgr::any_player_in_zone( "platform_zone" ) )
	{
		return true;
	}
	if ( zm_zonemgr::any_player_in_zone( "batdrive_zone" ) )
	{
		return true;
	}
	return false;
}

function batcave2099_waterfall_sound()
{
	sound_origin = spawn( "script_origin", ( -56, 1840, 160 ) );
	sound_origin PlayLoopSound( "amb_batcave_waterfall", 1 );
}

function batcave2099_debris_rock_sound()
{
	for ( ;; )
	{
		level waittill( "junk purchased" );
		wait 0.05;

		if ( !GetEntArray( "waterfall_debris", "targetname" ).size )
		{
			PlaySoundAtPosition( "batcave_rubble_crash", ( -56, 1892, 48 ) );
		}
	}
}

function batcave2099_fog()
{
	player = undefined;
	while ( !isdefined( player ) )
	{
		players = GetPlayers();
		if ( players.size > 0 && players[0].sessionstate == "playing" )
		{
			player = players[0];
		}
		else
		{
			wait 0.2;
		}
	}

	wait 1;
	for ( i = 0; i < 8; i++ )
	{
		setVolFog( 800, 2400, 900, 0, 23, 31, 28, 0.18, 16, 40, 46, 0, 1, 0, 0, 90, 0, 0.22 );
		wait 1;
	}

	level.batcave_drive_fog_on = false;
	level.batcave_drive_fog_key = "";
	for ( ;; )
	{
		on_drive = false;
		deepest = undefined;
		players = GetPlayers();
		foreach ( player in players )
		{
			if ( !isdefined( player ) || player.sessionstate != "playing" )
			{
				continue;
			}

			progress = batcave2099_batdrive_progress( player );
			if ( isdefined( progress ) )
			{
				on_drive = true;
				if ( !isdefined( deepest ) || progress > deepest )
				{
					deepest = progress;
				}
			}
		}

		if ( on_drive )
		{
			batcave2099_set_batdrive_fog( deepest );
			level.batcave_drive_fog_on = true;
		}
		else if ( level.batcave_drive_fog_on )
		{
			setVolFog( 800, 2400, 900, 0, 23, 31, 28, 0.6, 16, 40, 46, 0, 1, 0, 0, 90, 0, 0.22 );
			level.batcave_drive_fog_on = false;
			level.batcave_drive_fog_key = "";
		}

		wait 0.2;
	}
}

function batcave2099_batdrive_progress( player )
{
	origin = player.origin;
	if ( origin[2] < 20 || origin[2] > 800 )
	{
		return undefined;
	}

	dx = origin[0] - 2346.55;
	dy = origin[1] - 3932.53;
	progress = ( dx * 0.69357 ) + ( dy * 0.72039 );
	lateral = ( dx * -0.72039 ) + ( dy * 0.69357 );
	if ( progress < -180 || progress > 9960 )
	{
		return undefined;
	}
	if ( abs( lateral ) > 540 )
	{
		return undefined;
	}

	return progress;
}

function batcave2099_set_batdrive_fog( progress )
{
	fog_start = 2440;
	if ( progress < fog_start )
	{
		start_dist = fog_start - progress;
		if ( start_dist < 120 )
		{
			start_dist = 120;
		}
		half_dist = start_dist + 900;
	}
	else
	{
		start_dist = 80;
		half_dist = 420;
	}

	fog_key = start_dist + " " + half_dist;
	if ( isdefined( level.batcave_drive_fog_key ) && level.batcave_drive_fog_key == fog_key )
	{
		return;
	}

	level.batcave_drive_fog_key = fog_key;
	setVolFog( start_dist, half_dist, 900, 0, 8, 8, 10, 0.45, 6, 6, 8, 0, 1, 0, 0, 90, 0, 1 );
}

function batcave2099_batmobile_reveal()
{
	car = GetEnt( "batcave_batmobile", "targetname" );
	hatch_a = GetEnt( "batcave_batmobile_hatch_a", "targetname" );
	hatch_b = GetEnt( "batcave_batmobile_hatch_b", "targetname" );
	clip = GetEnt( "batcave_batmobile_clip", "targetname" );
	hole = GetEnt( "batcave_batmobile_hole", "targetname" );
	lift = GetEnt( "batcave_batmobile_lift", "targetname" );
	lights = GetEntArray( "batcave_batmobile_light", "targetname" );
	if ( !isdefined( car ) || !isdefined( hatch_a ) || !isdefined( hatch_b ) )
	{
		return;
	}

	car Hide();
	if ( isdefined( clip ) )
	{
		clip NotSolid();
	}

	trig = batcave2099_vehicle_power_trigger();
	if ( !isdefined( trig ) )
	{
		return;
	}
	trig waittill( "trigger" );
	level.batcave_vehicle_power_on = true;

	slide = ( 93.26, -75.52, 0 );
	hatch_a MoveTo( hatch_a.origin - slide, 1.4, 0.3, 0.3 );
	hatch_b MoveTo( hatch_b.origin + slide, 1.4, 0.3, 0.3 );
	hatch_a PlaySound( "zmb_turn_on" );
	wait 1.5;

	car Show();
	batcave2099_love_note_attach( car );
	level thread batcave2099_love_note_follow( car );
	car RotateTo( ( 0, 231, 0 ), 2.8, 0.5, 0.5 );
	foreach ( light in lights )
	{
		light.origin = ( light.origin[0], light.origin[1], -36 );
		light MoveTo( light.origin + ( 0, 0, 139 ), 2.8, 0.5, 0.5 );
	}
	car MoveTo( ( 2119, 3632, 99 ), 2.8, 0.5, 0.5 );
	if ( isdefined( lift ) )
	{
		lift MoveTo( ( 2119, 3632, 95 ), 2.8, 0.5, 0.5 );
	}
	car waittill( "movedone" );
	car.angles = ( 0, 231, 0 );

	if ( isdefined( hole ) )
	{
		hole NotSolid();
	}
	if ( isdefined( clip ) )
	{
		clip Solid();
	}
}

function batcave2099_batmobile_beam()
{
	shaft = undefined;
	for ( i = 0; i < 40; i++ )
	{
		shaft = GetEnt( "batcave_batmobile_shaft", "targetname" );
		if ( isdefined( shaft ) )
		{
			break;
		}
		wait 0.1;
	}
	if ( !isdefined( shaft ) )
	{
		shaft = Spawn( "script_model", ( 2119, 3632, -2000 ) );
		shaft.angles = ( 0, 231, 0 );
		shaft SetModel( "fx_zm_batcave2099_beam" );
	}
	shaft Hide();
	shaft NotSolid();
}

function batcave2099_power_lights()
{
	lights = [];
	for ( i = 0; i < 40; i++ )
	{
		lights = GetEntArray( "batcave_power_light", "targetname" );
		if ( lights.size > 0 )
		{
			break;
		}
		wait 0.1;
	}

	foreach ( light in lights )
	{
		light.batcave_power_origin = light.origin;
		light.origin = light.origin + ( 0, 0, -20000 );
	}

	trig = batcave2099_main_power_trigger();
	if ( isdefined( trig ) )
	{
		trig waittill( "trigger" );
	}

	level flag::wait_till( "power_on" );
	wait 0.2;

	foreach ( light in lights )
	{
		if ( isdefined( light.batcave_power_origin ) )
		{
			light MoveTo( light.batcave_power_origin, 0.05 );
		}
	}
}

function batcave2099_main_power_trigger()
{
	target = ( 1157, 2801, 2 );
	for ( i = 0; i < 40; i++ )
	{
		trigs = GetEntArray( "use_elec_switch", "targetname" );
		best = undefined;
		best_dist = 999999;
		foreach ( trig in trigs )
		{
			dist = Distance( trig.origin, target );
			if ( dist < best_dist )
			{
				best = trig;
				best_dist = dist;
			}
		}
		if ( isdefined( best ) && best_dist < 200 )
		{
			return best;
		}
		wait 0.1;
	}
	return undefined;
}

function batcave2099_platform_lights()
{
	lights = [];
	for ( i = 0; i < 40; i++ )
	{
		lights = GetEntArray( "batcave_platform_light", "targetname" );
		if ( lights.size > 0 )
		{
			break;
		}
		wait 0.1;
	}

	while ( !level.batcave_vehicle_power_on )
	{
		wait 0.2;
	}

	exploder::exploder( "batcave_platform_lgts" );
}

function batcave2099_vehicle_power_trigger()
{
	target = ( 1814.5, 3855.5, 100 );
	for ( i = 0; i < 40; i++ )
	{
		trigs = GetEntArray( "use_elec_switch", "targetname" );
		best = undefined;
		best_dist = 999999;
		foreach ( trig in trigs )
		{
			dist = Distance( trig.origin, target );
			if ( dist < best_dist )
			{
				best = trig;
				best_dist = dist;
			}
		}
		if ( isdefined( best ) && best_dist < 200 )
		{
			return best;
		}
		wait 0.1;
	}
	return undefined;
}

function batcave2099_batmobile_restore()
{
	level.batcave_batmobile_parts = 0;
	level.batcave_batmobile_restored = false;
	level.batcave_batmobile_restoring = false;
	level.batcave_trap_active = false;
	level.batcave_trap_cooldown = false;
	level.batcave_fx_flame = "fire/fx_fire_vehicle_sector";
	level.batcave_fx_muzzle = "zombie/fx_muz_md_rifle_3p_ugw_zmb";
	level.batcave_fx_tracer = "weapon/fx_ai_human_tracer_fire_single";
	level.batcave_fx_burn = "zombie/fx_fire_torso_zmb";
	level.batcave_fx_lightning = "dlc0/factory/fx_teleporter_elec_strike_os";
	level.batcave_fx_lightning_sparks = "electric/fx_elec_sparks_burst_xsm_omni_blue_os";

	parts = GetEntArray( "batcave_batmobile_part", "targetname" );
	if ( parts.size == 0 )
	{
		origins = [];
		origins[0] = ( 188, 368, 16 );
		origins[1] = ( 1666.5, 3237, -139.5 );
		origins[2] = ( 198.974, 2818.06, 16 );
		origins[3] = ( 1970.4, 1839.93, 162 );
		origins[4] = ( 2361.02, 2539.1, 232.5 );

		for ( i = 0; i < origins.size; i++ )
		{
			part = Spawn( "script_model", origins[i] );
			part SetModel( "p7_crate_plastic_tech_01" );
			part.targetname = "batcave_batmobile_part";
			parts[parts.size] = part;
		}
	}

	foreach ( part in parts )
	{
		part thread batcave2099_batmobile_part();
	}

	level thread batcave2099_batmobile_workbenches();
	level thread batcave2099_batmobile_body();
	level thread batcave2099_parts_hud_watch();
}

function batcave2099_batmobile_part()
{
	trig = Spawn( "trigger_radius_use", self.origin + ( 0, 0, 24 ), 0, 64, 72 );
	trig TriggerIgnoreTeam();
	trig SetCursorHint( "HINT_NOICON" );
	trig UseTriggerRequireLookAt();
	trig SetHintString( "Hold for part" );

	trig waittill( "trigger", player );
	self Hide();
	self NotSolid();
	trig Delete();

	if ( isdefined( player ) )
	{
		player PlaySound( "batcave_part_found" );
	}

	level.batcave_batmobile_parts++;
	level notify( "batcave_parts_changed" );
	batcave2099_show_parts_hud();
}

function batcave2099_parts_hud_watch()
{
	for ( ;; )
	{
		level waittill( "connected", player );
		player thread batcave2099_parts_hud_player();
	}
}

function batcave2099_parts_hud_player()
{
	self endon( "disconnect" );
	if ( level.batcave_batmobile_parts > 0 && !level.batcave_batmobile_restored )
	{
		self thread batcave2099_parts_hud_show();
	}
}

function batcave2099_show_parts_hud()
{
	players = GetPlayers();
	foreach ( player in players )
	{
		player thread batcave2099_parts_hud_show();
	}
}

function batcave2099_parts_hud_show()
{
	self endon( "disconnect" );
	if ( !isdefined( self.batcave_parts_hud ) )
	{
		self.batcave_parts_hud = NewClientHudElem( self );
		self.batcave_parts_hud.alignX = "center";
		self.batcave_parts_hud.alignY = "top";
		self.batcave_parts_hud.horzAlign = "center";
		self.batcave_parts_hud.vertAlign = "top";
		self.batcave_parts_hud.x = 0;
		self.batcave_parts_hud.y = 72;
		self.batcave_parts_hud.fontScale = 1.8;
		self.batcave_parts_hud.alpha = 1;
		self.batcave_parts_hud.hidewheninmenu = true;
	}
	self.batcave_parts_hud SetText( level.batcave_batmobile_parts + "/5" );
	self.batcave_parts_hud.alpha = 1;
}

function batcave2099_hide_parts_hud()
{
	players = GetPlayers();
	foreach ( player in players )
	{
		if ( isdefined( player.batcave_parts_hud ) )
		{
			player.batcave_parts_hud.alpha = 0;
		}
	}
}

function batcave2099_batmobile_workbenches()
{
	origins = [];
	yaws = [];
	origins[0] = ( 2010.22, 4017.45, 99 );
	yaws[0] = 51.2;
	origins[1] = ( 1679.38, 3605.96, 99 );
	yaws[1] = 51.2;
	origins[2] = ( 2519.6, 3604.07, 99 );
	yaws[2] = 231.2;

	models = GetEntArray( "batcave_workbench", "targetname" );

	for ( i = 0; i < origins.size; i++ )
	{
		bench = undefined;
		foreach ( model in models )
		{
			if ( isdefined( model.model ) && model.model == "p7_zm_batcave2099_workbench" && Distance( model.origin, origins[i] ) < 8 )
			{
				bench = model;
			}
		}

		if ( !isdefined( bench ) )
		{
			bench = Spawn( "script_origin", origins[i] );
			bench.angles = ( 0, yaws[i], 0 );
		}

		level thread batcave2099_batmobile_workbench( bench );
	}
}

function batcave2099_batmobile_workbench( bench )
{
	yaw = 0;
	if ( isdefined( bench.angles ) )
	{
		yaw = bench.angles[1];
	}
	front = ( Sin( yaw ), Cos( yaw ) * -1, 0 );
	side = ( Cos( yaw ), Sin( yaw ), 0 );
	trigs = [];
	spots = [];
	spots[0] = -96;
	spots[1] = -48;
	spots[2] = 0;
	spots[3] = 48;
	spots[4] = 96;
	for ( i = 0; i < spots.size; i++ )
	{
		use_org = bench.origin + ( front * 58 ) + ( side * spots[i] ) + ( 0, 0, 60 );
		trig = Spawn( "trigger_radius_use", use_org, 0, 28, 72 );
		trig TriggerIgnoreTeam();
		trig SetCursorHint( "HINT_NOICON" );
		trig UseTriggerRequireLookAt();
		trig.batcave_bench = bench;
		trig.batcave_front = front;
		trig.batcave_side = side;
		trig thread batcave2099_workbench_hint();
		trig thread batcave2099_workbench_use( bench );
		trigs[trigs.size] = trig;
	}

	while ( !level.batcave_batmobile_restored )
	{
		level waittill( "batcave_bench_used", player, used_bench );
		if ( !isdefined( used_bench ) || used_bench != bench || !isdefined( player ) || !batcave2099_player_at_workbench( player, bench, front, side ) || !level.batcave_vehicle_power_on || level.batcave_batmobile_parts < 5 || level.batcave_batmobile_restoring )
		{
			continue;
		}

		level.batcave_batmobile_restoring = true;
		player thread batcave2099_restore_countdown();
		bench PlayLoopSound( "batcave_tool_loop" );
		held = 0;
		while ( held < 10 && isdefined( player ) && player UseButtonPressed() && batcave2099_player_at_workbench( player, bench, front, side ) && !level.batcave_batmobile_restored )
		{
			wait 0.05;
			held = held + 0.05;
		}
		bench StopLoopSound();
		if ( isdefined( player ) )
		{
			player notify( "batcave_restore_hold_done" );
			if ( isdefined( player.batcave_countdown_hud ) )
			{
				player.batcave_countdown_hud.alpha = 0;
			}
		}

		if ( held >= 10 )
		{
			batcave2099_finish_restore();
		}
		else
		{
			level.batcave_batmobile_restoring = false;
		}
	}

	for ( i = 0; i < trigs.size; i++ )
	{
		if ( isdefined( trigs[i] ) )
		{
			trigs[i] SetHintString( "" );
			trigs[i] Delete();
		}
	}
}

function batcave2099_workbench_use( bench )
{
	self endon( "death" );
	while ( !level.batcave_batmobile_restored )
	{
		self waittill( "trigger", player );
		level notify( "batcave_bench_used", player, bench );
	}
}

function batcave2099_player_at_workbench( player, bench, front, side )
{
	if ( !isdefined( player ) || !isdefined( bench ) )
	{
		return false;
	}

	delta = player.origin - bench.origin;
	along = ( delta[0] * front[0] ) + ( delta[1] * front[1] );
	across = ( delta[0] * side[0] ) + ( delta[1] * side[1] );
	if ( along < 48 || along > 74 )
	{
		return false;
	}
	if ( across < -120 || across > 120 )
	{
		return false;
	}
	if ( abs( player.origin[2] - bench.origin[2] ) > 32 )
	{
		return false;
	}
	return true;
}

function batcave2099_workbench_hint()
{
	self endon( "death" );
	while ( !level.batcave_batmobile_restored )
	{
		at_bench = false;
		players = GetPlayers();
		foreach ( player in players )
		{
			if ( batcave2099_player_at_workbench( player, self.batcave_bench, self.batcave_front, self.batcave_side ) )
			{
				at_bench = true;
			}
		}

		if ( !at_bench )
		{
			self SetHintString( "" );
		}
		else if ( !level.batcave_vehicle_power_on )
		{
			self SetHintString( "I need to turn on the power first." );
		}
		else if ( level.batcave_batmobile_parts < 5 )
		{
			missing = 5 - level.batcave_batmobile_parts;
			self SetHintString( "You're missing " + missing + "/5 parts" );
		}
		else
		{
			self SetHintString( "Hold F for 10 seconds to restore the Batmobile" );
		}
		wait 0.1;
	}

	self SetHintString( "" );
	self notify( "trigger" );
}

function batcave2099_restore_countdown()
{
	self endon( "disconnect" );
	self endon( "batcave_restore_hold_done" );
	if ( !isdefined( self.batcave_countdown_hud ) )
	{
		self.batcave_countdown_hud = NewClientHudElem( self );
		self.batcave_countdown_hud.alignX = "center";
		self.batcave_countdown_hud.alignY = "middle";
		self.batcave_countdown_hud.horzAlign = "center";
		self.batcave_countdown_hud.vertAlign = "middle";
		self.batcave_countdown_hud.x = 0;
		self.batcave_countdown_hud.y = 40;
		self.batcave_countdown_hud.fontScale = 2.2;
		self.batcave_countdown_hud.hidewheninmenu = true;
	}
	self.batcave_countdown_hud.alpha = 1;
	for ( left = 10; left > 0; left-- )
	{
		self.batcave_countdown_hud SetText( "" + left );
		wait 1;
	}
}

function batcave2099_finish_restore()
{
	players = GetPlayers();
	foreach ( player in players )
	{
		player PlayLocalSound( "batcave_transform_swipe" );
	}
	wait 0.5;

	car = GetEnt( "batcave_batmobile", "targetname" );
	if ( isdefined( car ) )
	{
		car SetModel( "veh_zm_batcave2099_batmobile_up" );
		if ( isdefined( level.batcave_love_note ) )
		{
			level.batcave_love_note Hide();
		}
		car thread batcave2099_restore_complete_sound();
	}
	else
	{
		level thread batcave2099_restore_complete_sound();
	}
	level thread batcave2099_restore_flash();
	level.batcave_batmobile_restored = true;
	level.batcave_batmobile_restoring = false;
	level notify( "batcave_batmobile_restored" );
	batcave2099_hide_parts_hud();
	players = GetPlayers();
	foreach ( player in players )
	{
		if ( isdefined( player.batcave_countdown_hud ) )
		{
			player.batcave_countdown_hud.alpha = 0;
		}
	}
}

function batcave2099_restore_complete_sound()
{
	players = GetPlayers();
	foreach ( player in players )
	{
		player PlayLocalSound( "zmb_perks_packa_upgrade" );
	}

	wait 1.99;

	if ( isdefined( self ) && self != level )
	{
		self PlaySound( "im_batman" );
	}
	else
	{
		PlaySoundAtPosition( "im_batman", ( 2119, 3632, -40 ) );
	}
}

function batcave2099_restore_flash()
{
	shaft = GetEnt( "batcave_batmobile_shaft", "targetname" );
	beam = GetEnt( "batcave_batmobile_beam", "targetname" );
	car = GetEnt( "batcave_batmobile", "targetname" );
	base = ( 2119, 3632, 99 );

	if ( isdefined( car ) )
	{
		level thread batcave2099_restore_lightning( car );
	}

	if ( isdefined( beam ) )
	{
		beam.angles = ( -90, 0, 0 );
		beam.origin = ( 2119, 3632, 108 );
	}

	if ( isdefined( shaft ) )
	{
		shaft.angles = ( 0, 231, 0 );
		shaft.origin = ( base[0], base[1], base[2] - 700 );
		shaft NotSolid();
		shaft Show();
		shaft MoveTo( base, 0.7, 0.1, 0.2 );
		shaft waittill( "movedone" );
	}

	wait 2.2;

	if ( isdefined( shaft ) )
	{
		shaft Hide();
		shaft.origin = ( 2119, 3632, -2000 );
	}
	if ( isdefined( beam ) )
	{
		beam.origin = ( 2119, 3632, -2000 );
		beam.angles = ( 90, 0, 0 );
	}

	level notify( "batcave_restore_lightning_done" );
}

function batcave2099_restore_lightning( car )
{
	level endon( "batcave_restore_lightning_done" );
	up = ( 0, 0, 1 );

	while ( isdefined( car ) )
	{
		PlayFX( level.batcave_fx_lightning, car.origin + ( 0, 0, 150 ), up );
		for ( i = 0; i < 8; i++ )
		{
			dir = AnglesToForward( ( 0, car.angles[1] + ( i * 45 ), 0 ) );
			spot = car.origin + ( dir * 175 ) + ( 0, 0, 10 );
			PlayFX( level.batcave_fx_lightning, spot, up );
			PlayFX( level.batcave_fx_lightning, spot + ( 0, 0, 72 ), up );
			PlayFX( level.batcave_fx_lightning_sparks, spot + ( 0, 0, 24 ), up );
		}
		wait 0.16;
	}
}

function batcave2099_batmobile_body()
{
	car = GetEnt( "batcave_batmobile", "targetname" );
	if ( !isdefined( car ) )
	{
		return;
	}

	while ( car.origin[2] < 98 )
	{
		wait 0.2;
	}

	trig = Spawn( "trigger_radius_use", car.origin + ( 0, 0, 36 ), 0, 190, 100 );
	trig TriggerIgnoreTeam();
	trig SetCursorHint( "HINT_NOICON" );
	trig UseTriggerRequireLookAt();
	trig thread batcave2099_body_hint();

	for ( ;; )
	{
		trig waittill( "trigger", player );
		if ( isdefined( player ) && !level.batcave_batmobile_restored && batcave2099_player_at_love_note( player ) )
		{
			level thread batcave2099_play_love_note_sound( player );
			continue;
		}
		if ( !isdefined( player ) || !level.batcave_batmobile_restored )
		{
			continue;
		}
		if ( level.batcave_trap_active || level.batcave_trap_cooldown )
		{
			continue;
		}
		level thread batcave2099_batmobile_trap( car );
	}
}

function batcave2099_body_hint()
{
	self endon( "death" );
	for ( ;; )
	{
		if ( !level.batcave_batmobile_restored )
		{
			if ( batcave2099_any_player_at_love_note() )
			{
				self SetHintString( "Press F" );
			}
			else
			{
				self SetHintString( "This old thing needs fixing up!" );
			}
		}
		else if ( level.batcave_trap_active )
		{
			self SetHintString( "Batmobile trap active" );
		}
		else if ( level.batcave_trap_cooldown )
		{
			self SetHintString( "The Batmobile trap is recharging" );
		}
		else
		{
			self SetHintString( "Let's see what she's got!" );
		}
		wait 0.1;
	}
}

function batcave2099_batmobile_trap( car )
{
	level.batcave_trap_active = true;
	level notify( "batcave_trap_changed" );
	exploder::exploder( "batcave_trap_lgts" );
	car thread batcave2099_trap_engine();

	forward = AnglesToForward( car.angles );
	right = AnglesToRight( car.angles );
	mounts = [];
	mounts[0] = ( -100, 46, 67.4 );
	mounts[1] = ( -72, 46, 62.1 );
	mounts[2] = ( -100, -46, 67.3 );
	mounts[3] = ( -72, -46, 62.4 );

	turrets = [];
	for ( i = 0; i < mounts.size; i++ )
	{
		org = car.origin + ( forward * mounts[i][0] ) + ( right * mounts[i][1] ) + ( 0, 0, mounts[i][2] );
		turret = Spawn( "script_model", org );
		turret.angles = car.angles;
		turret SetModel( "p7_zm_batcave2099_bat_turret" );
		turret.car = car;
		turret thread batcave2099_turret_think();
		turrets[turrets.size] = turret;
	}

	pipes = [];
	pipes[0] = ( -162, 7, 23 );
	pipes[1] = ( -162, -7, 23 );
	pipes[2] = ( -162, 7, 15.5 );
	pipes[3] = ( -162, -7, 15.5 );
	flames = [];
	flame_angles = VectorToAngles( forward * -1 );
	for ( i = 0; i < pipes.size; i++ )
	{
		org = car.origin + ( forward * pipes[i][0] ) + ( right * pipes[i][1] ) + ( 0, 0, pipes[i][2] );
		flame = Spawn( "script_model", org );
		flame.angles = flame_angles;
		flame SetModel( "tag_origin" );
		PlayFXOnTag( level.batcave_fx_flame, flame, "tag_origin" );
		flames[flames.size] = flame;
	}
	flames[0] PlayLoopSound( "batcave_flame_loop" );
	flames[0] thread batcave2099_flame_damage( car, forward );

	wait 40;

	level notify( "batcave_trap_done" );
	car StopLoopSound( 1 );
	flames[0] StopLoopSound();
	for ( i = 0; i < flames.size; i++ )
	{
		if ( isdefined( flames[i] ) )
		{
			flames[i] Delete();
		}
	}
	for ( i = 0; i < turrets.size; i++ )
	{
		if ( isdefined( turrets[i] ) )
		{
			turrets[i] Delete();
		}
	}

	exploder::kill_exploder( "batcave_trap_lgts" );
	level.batcave_trap_active = false;
	level.batcave_trap_cooldown = true;
	level notify( "batcave_trap_changed" );
	wait 60;
	level.batcave_trap_cooldown = false;
	level notify( "batcave_trap_changed" );
}

function batcave2099_trap_engine()
{
	self endon( "death" );
	level endon( "batcave_trap_done" );
	self PlaySound( "batcave_engine_start" );
	wait 3;
	self PlayLoopSound( "batcave_engine_idle", 1 );
}

function batcave2099_turret_think()
{
	self endon( "death" );
	level endon( "batcave_trap_done" );
	self.batcave_hmg_until = 0;

	for ( ;; )
	{
		target = batcave2099_turret_target( self );
		if ( isdefined( target ) )
		{
			aim = target.origin + ( 0, 0, 40 );
			self.angles = VectorToAngles( aim - self.origin );
			start = self.origin + ( AnglesToForward( self.angles ) * 36 ) + ( 0, 0, 10 );
			PlayFX( level.batcave_fx_muzzle, start, AnglesToForward( self.angles ) );
			PlayFX( level.batcave_fx_tracer, start, VectorNormalize( aim - start ) );
			if ( GetTime() >= self.batcave_hmg_until )
			{
				self PlaySound( "batcave_turret_hmg" );
				self.batcave_hmg_until = GetTime() + 2100;
			}
			if ( IsAlive( target ) )
			{
				target DoDamage( target.health + 666, self.origin );
			}
		}
		else
		{
			self.batcave_hmg_until = 0;
		}
		wait 0.2;
	}
}

function batcave2099_turret_target( turret )
{
	zombies = GetAITeamArray( level.zombie_team );
	best = undefined;
	best_dist = 1200;
	eye = turret.origin + ( AnglesToForward( turret.angles ) * 36 ) + ( 0, 0, 18 );
	foreach ( zombie in zombies )
	{
		if ( !IsAlive( zombie ) )
		{
			continue;
		}
		dist = Distance( turret.origin, zombie.origin );
		if ( dist >= best_dist )
		{
			continue;
		}
		aim = zombie.origin + ( 0, 0, 40 );
		trace = BulletTrace( eye, aim, false, turret );
		if ( trace["fraction"] < 1 && Distance( trace["position"], aim ) > 48 )
		{
			continue;
		}
		best = zombie;
		best_dist = dist;
	}
	return best;
}

function batcave2099_flame_damage( car, forward )
{
	self endon( "death" );
	level endon( "batcave_trap_done" );
	back = forward * -1;

	for ( ;; )
	{
		zombies = GetAITeamArray( level.zombie_team );
		foreach ( zombie in zombies )
		{
			if ( !IsAlive( zombie ) )
			{
				continue;
			}
			offset = zombie.origin - ( car.origin + ( back * 162 ) );
			along = ( offset[0] * back[0] ) + ( offset[1] * back[1] );
			if ( along < 0 || along > 260 )
			{
				continue;
			}
			side = Distance( zombie.origin, car.origin + ( back * 162 ) + ( back * along ) );
			if ( side > 70 )
			{
				continue;
			}
			PlayFX( level.batcave_fx_burn, zombie.origin + ( 0, 0, 36 ) );
			zombie DoDamage( zombie.health + 666, self.origin );
		}
		wait 0.25;
	}
}

function batcave2099_batdrive_killzone()
{
	trigs = GetEntArray( "batdrive_killzone", "targetname" );
	if ( !trigs.size )
	{
		return;
	}

	for ( ;; )
	{
		players = GetPlayers();
		foreach ( player in players )
		{
			if ( !isalive( player ) )
			{
				continue;
			}
			foreach ( trig in trigs )
			{
				if ( player IsTouching( trig ) )
				{
					player DoDamage( 6, player.origin );
					break;
				}
			}
		}
		wait 0.5;
	}
}

function batcave2099_love_note()
{
	level.batcave_love_note = GetEnt( "batcave_love_note", "targetname" );
	if ( !isdefined( level.batcave_love_note ) )
	{
		return;
	}

	level.batcave_love_note NotSolid();
	level.batcave_love_note Hide();
}

function batcave2099_love_note_attach( car )
{
	if ( !isdefined( level.batcave_love_note ) || !isdefined( car ) )
	{
		return;
	}

	level.batcave_love_note Show();
	level.batcave_love_note LinkTo( car );
}

function batcave2099_love_note_follow( car )
{
	if ( isdefined( level.batcave_love_note_following ) && level.batcave_love_note_following )
	{
		return;
	}
	level.batcave_love_note_following = true;
	level thread batcave2099_love_note_trigger();

	while ( isdefined( car ) && !level.batcave_batmobile_restored )
	{
		if ( isdefined( level.batcave_love_note_trig ) && isdefined( level.batcave_love_note ) )
		{
			level.batcave_love_note_trig.origin = batcave2099_love_note_trigger_origin();
		}
		wait 0.05;
	}

	if ( isdefined( level.batcave_love_note ) )
	{
		level.batcave_love_note Unlink();
		level.batcave_love_note Hide();
	}
	if ( isdefined( level.batcave_love_note_trig ) )
	{
		level.batcave_love_note_trig SetHintString( "" );
		level.batcave_love_note_trig Delete();
	}
	level.batcave_love_note_following = false;
}

function batcave2099_love_note_trigger()
{
	while ( !isdefined( level.batcave_love_note ) )
	{
		wait 0.05;
	}

	level.batcave_love_note_trig = Spawn( "trigger_radius_use", batcave2099_love_note_trigger_origin(), 0, 56, 96 );
	level.batcave_love_note_trig TriggerIgnoreTeam();
	level.batcave_love_note_trig SetCursorHint( "HINT_NOICON" );
	level.batcave_love_note_trig UseTriggerRequireLookAt();
	level.batcave_love_note_trig SetHintString( "Press F" );
	level.batcave_love_note_trig thread batcave2099_love_note_hint();

	while ( isdefined( level.batcave_love_note_trig ) && !level.batcave_batmobile_restored )
	{
		level.batcave_love_note_trig waittill( "trigger", player );
		if ( !batcave2099_player_at_love_note( player ) || level.batcave_batmobile_restored )
		{
			continue;
		}
		level thread batcave2099_play_love_note_sound( player );
	}
}

function batcave2099_love_note_hint()
{
	self endon( "death" );
	while ( !level.batcave_batmobile_restored )
	{
		close = false;
		players = GetPlayers();
		foreach ( player in players )
		{
			if ( batcave2099_player_at_love_note( player ) )
			{
				close = true;
			}
		}

		if ( close )
		{
			self SetHintString( "Press F" );
		}
		else
		{
			self SetHintString( "" );
		}
		wait 0.1;
	}

	self SetHintString( "" );
}

function batcave2099_love_note_trigger_origin()
{
	return ( level.batcave_love_note.origin[0], level.batcave_love_note.origin[1], level.batcave_love_note.origin[2] - 40 );
}

function batcave2099_player_at_love_note( player )
{
	dz = 0;

	if ( !isdefined( player ) || !isdefined( level.batcave_love_note ) )
	{
		return false;
	}

	if ( Distance2D( player.origin, level.batcave_love_note.origin ) > 64 )
	{
		return false;
	}

	dz = level.batcave_love_note.origin[2] - player.origin[2];
	if ( dz < -16 || dz > 80 )
	{
		return false;
	}

	return true;
}

function batcave2099_any_player_at_love_note()
{
	players = GetPlayers();
	foreach ( player in players )
	{
		if ( batcave2099_player_at_love_note( player ) )
		{
			return true;
		}
	}
	return false;
}

function batcave2099_play_love_note_sound( player )
{
	if ( !isdefined( player ) )
	{
		return;
	}
	if ( isdefined( level.batcave_note_sound_playing ) && level.batcave_note_sound_playing )
	{
		return;
	}

	level.batcave_note_sound_playing = true;
	player PlaySound( "batcave_note_surprised" );
	wait 4.2;
	level.batcave_note_sound_playing = false;
}

function batcave2099_bat_hunt()
{
	wait 1;
	level.batcave_bats_destroyed = 0;
	level.batcave_bats_total = 0;
	level.batcave_fx_bat_explode = "explosions/fx_exp_grenade_emp";
	level.batcave_fx_bat_sparks = "electric/fx_elec_sparks_burst_xsm_omni_blue_os";

	bats = GetEntArray( "batcave_bat", "targetname" );
	script_models = GetEntArray( "script_model", "classname" );
	foreach ( ent in script_models )
	{
		if ( !isdefined( ent.model ) || ent.model != "p7_zm_batcave2099_bat_red_eyes" )
		{
			continue;
		}
		already = false;
		foreach ( bat in bats )
		{
			if ( bat == ent )
			{
				already = true;
			}
		}
		if ( !already )
		{
			ent.targetname = "batcave_bat";
			bats[bats.size] = ent;
		}
	}

	misc_models = GetEntArray( "misc_model", "classname" );
	foreach ( ent in misc_models )
	{
		if ( !isdefined( ent.model ) || ent.model != "p7_zm_batcave2099_bat_red_eyes" )
		{
			continue;
		}

		bat = Spawn( "script_model", ent.origin );
		bat.angles = ent.angles;
		bat.targetname = "batcave_bat";
		bat SetModel( "p7_zm_batcave2099_bat_red_eyes" );
		if ( isdefined( ent.modelscale ) )
		{
			bat SetScale( float( ent.modelscale ) );
		}
		ent Delete();
		if ( isdefined( ent ) )
		{
			ent Hide();
		}
		bats[bats.size] = bat;
	}

	level.batcave_bats = bats;
	level.batcave_bats_total = bats.size;
	if ( level.batcave_bats_total < 1 )
	{
		return;
	}

	level thread batcave2099_bats_hud_watch();
}

function batcave2099_batarang_check_bats()
{
	if ( isdefined( self.batcave_batarang_bat_time ) && self.batcave_batarang_bat_time == GetTime() )
	{
		return;
	}

	self.batcave_batarang_bat_time = GetTime();
	batcave2099_refresh_bats();

	start = self GetEye();
	dir = AnglesToForward( self GetPlayerAngles() );
	end = start + ( dir * 8000 );
	trace = BulletTrace( start, end, false, self );
	if ( isdefined( trace["position"] ) )
	{
		end = trace["position"] + ( dir * 80 );
	}

	batcave2099_bats_along_segment( start, end );
}

function batcave2099_refresh_bats()
{
	if ( isdefined( level.batcave_bats ) && level.batcave_bats.size > 0 )
	{
		alive = 0;
		foreach ( bat in level.batcave_bats )
		{
			if ( isdefined( bat ) && !isdefined( bat.batcave_bat_dead ) )
			{
				alive++;
			}
		}
		if ( alive > 0 )
		{
			return;
		}
	}

	bats = GetEntArray( "batcave_bat", "targetname" );
	script_models = GetEntArray( "script_model", "classname" );
	foreach ( ent in script_models )
	{
		if ( !isdefined( ent.model ) || ent.model != "p7_zm_batcave2099_bat_red_eyes" )
		{
			continue;
		}
		already = false;
		foreach ( bat in bats )
		{
			if ( bat == ent )
			{
				already = true;
			}
		}
		if ( !already )
		{
			ent.targetname = "batcave_bat";
			bats[bats.size] = ent;
		}
	}

	level.batcave_bats = bats;
	if ( !isdefined( level.batcave_bats_total ) || level.batcave_bats_total < bats.size )
	{
		level.batcave_bats_total = bats.size;
	}
}

function batcave2099_batarang_bat_watch()
{
	last = self.origin;
	while ( isdefined( self ) )
	{
		here = self.origin;
		batcave2099_bats_along_segment( last, here );
		last = here;
		wait 0.05;
	}

	if ( isdefined( last ) )
	{
		batcave2099_bats_along_segment( last, last );
	}
}

function batcave2099_bats_along_segment( start, end )
{
	if ( !isdefined( level.batcave_bats ) )
	{
		return;
	}

	foreach ( bat in level.batcave_bats )
	{
		if ( !isdefined( bat ) || isdefined( bat.batcave_bat_dead ) )
		{
			continue;
		}
		if ( batcave2099_bat_near_segment( bat, start, end ) )
		{
			bat thread batcave2099_bat_destroy();
		}
	}
}

function batcave2099_bat_near_segment( bat, start, end )
{
	up = ( 0, 0, 1 );
	if ( isdefined( bat.angles ) )
	{
		up = AnglesToUp( bat.angles );
	}

	points = [];
	points[0] = bat.origin;
	points[1] = bat.origin + ( up * 16 );
	points[2] = bat.origin + ( up * 32 );
	points[3] = bat.origin + ( up * 48 );
	points[4] = bat.origin + ( up * 24 );
	for ( i = 0; i < points.size; i++ )
	{
		if ( batcave2099_dist_to_segment( points[i], start, end ) <= 64 )
		{
			return true;
		}
	}

	return false;
}

function batcave2099_dist_to_segment( point, start, end )
{
	delta = end - start;
	len2 = VectorDot( delta, delta );
	if ( len2 < 1 )
	{
		return Distance( point, start );
	}

	t = VectorDot( point - start, delta ) / len2;
	if ( t < 0 )
	{
		t = 0;
	}
	if ( t > 1 )
	{
		t = 1;
	}

	closest = start + ( delta * t );
	return Distance( point, closest );
}

function batcave2099_bat_destroy()
{
	if ( !isdefined( self ) || isdefined( self.batcave_bat_dead ) )
	{
		return;
	}

	self.batcave_bat_dead = true;
	origin = self.origin;
	up = ( 0, 0, 1 );
	if ( isdefined( self.angles ) )
	{
		up = AnglesToUp( self.angles );
	}
	fx_origin = origin + ( up * 24 );
	self Delete();

	PlaySoundAtPosition( "batcave_bat_chirp", fx_origin );
	PlaySoundAtPosition( "batcave_bat_explode", fx_origin );
	PlayFX( level.batcave_fx_bat_explode, fx_origin, up );
	PlayFX( level.batcave_fx_bat_sparks, fx_origin );

	level.batcave_bats_destroyed++;
	batcave2099_show_bats_hud();
	if ( level.batcave_bats_destroyed >= level.batcave_bats_total )
	{
		wait 2;
		batcave2099_hide_bats_hud();
	}
}

function batcave2099_bats_hud_watch()
{
	for ( ;; )
	{
		level waittill( "connected", player );
		player thread batcave2099_bats_hud_player();
	}
}

function batcave2099_bats_hud_player()
{
	self endon( "disconnect" );
	if ( level.batcave_bats_destroyed > 0 && level.batcave_bats_destroyed < level.batcave_bats_total )
	{
		self thread batcave2099_bats_hud_show();
	}
}

function batcave2099_show_bats_hud()
{
	players = GetPlayers();
	foreach ( player in players )
	{
		player thread batcave2099_bats_hud_show();
	}
}

function batcave2099_bats_hud_show()
{
	self endon( "disconnect" );
	if ( !isdefined( self.batcave_bats_hud ) )
	{
		self.batcave_bats_hud = NewClientHudElem( self );
		self.batcave_bats_hud.alignX = "right";
		self.batcave_bats_hud.alignY = "top";
		self.batcave_bats_hud.horzAlign = "right";
		self.batcave_bats_hud.vertAlign = "top";
		self.batcave_bats_hud.x = -24;
		self.batcave_bats_hud.y = 24;
		self.batcave_bats_hud.fontScale = 1.8;
		self.batcave_bats_hud.alpha = 1;
		self.batcave_bats_hud.hidewheninmenu = true;
	}
	self.batcave_bats_hud SetText( level.batcave_bats_destroyed + "/" + level.batcave_bats_total );
	self.batcave_bats_hud.alpha = 1;
}

function batcave2099_hide_bats_hud()
{
	players = GetPlayers();
	foreach ( player in players )
	{
		if ( isdefined( player.batcave_bats_hud ) )
		{
			player.batcave_bats_hud.alpha = 0;
		}
	}
}

function batcave2099_pair_window_strings( risers, goals )
{
	pending = [];
	foreach ( riser in risers )
	{
		if ( !isdefined( riser.script_string ) || riser.script_string == "find_flesh" )
		{
			continue;
		}
		pending[pending.size] = riser;
	}

	pair_index = 1;
	unmatched = [];
	for ( i = 0; i < pending.size; i++ )
	{
		riser = pending[i];
		matched = undefined;
		foreach ( goal in goals )
		{
			if ( isdefined( goal.batcave_window_paired ) )
			{
				continue;
			}
			if ( isdefined( goal.script_string ) && goal.script_string == riser.script_string )
			{
				matched = goal;
				break;
			}
		}
		if ( isdefined( matched ) )
		{
			name = "window_pair_" + pair_index;
			riser.script_string = name;
			matched.script_string = name;
			matched.batcave_window_paired = 1;
			pair_index++;
		}
		else
		{
			unmatched[unmatched.size] = riser;
		}
	}
	pending = unmatched;

	while ( pending.size > 0 )
	{
		best_riser = undefined;
		best_goal = undefined;
		best_dist = undefined;
		best_pending = undefined;
		for ( i = 0; i < pending.size; i++ )
		{
			riser = pending[i];
			foreach ( goal in goals )
			{
				if ( isdefined( goal.batcave_window_paired ) )
				{
					continue;
				}
				dist = distancesquared( riser.origin, goal.origin );
				if ( !isdefined( best_dist ) || dist < best_dist )
				{
					best_dist = dist;
					best_riser = riser;
					best_goal = goal;
					best_pending = i;
				}
			}
		}
		if ( !isdefined( best_goal ) )
		{
			break;
		}

		name = "window_pair_" + pair_index;
		best_riser.script_string = name;
		best_goal.script_string = name;
		best_goal.batcave_window_paired = 1;
		pair_index++;

		next = [];
		for ( i = 0; i < pending.size; i++ )
		{
			if ( i != best_pending )
			{
				next[next.size] = pending[i];
			}
		}
		pending = next;
	}
}

function batcave2099_assign_window_zones()
{
	risers = struct::get_array( "riser_location", "script_noteworthy" );
	goals = struct::get_array( "exterior_goal", "targetname" );
	batcave2099_pair_window_strings( risers, goals );
	zones = [];
	zones[0] = "start_zone";
	zones[1] = "west_zone";
	zones[2] = "armory_zone";
	zones[3] = "platform_zone";
	zones[4] = "batdrive_zone";
	zones[5] = "alcove_zone";
	zones[6] = "tunnel_zone";
	zones[7] = "trophy_zone";
	zones[8] = "cavern_zone";

	foreach ( riser in risers )
	{
		if ( !isdefined( riser.script_string ) || riser.script_string == "find_flesh" )
		{
			continue;
		}

		goal = undefined;
		foreach ( candidate in goals )
		{
			if ( isdefined( candidate.script_string ) && candidate.script_string == riser.script_string )
			{
				goal = candidate;
				break;
			}
		}
		if ( !isdefined( goal ) )
		{
			continue;
		}

		player_side = goal.origin + ( anglestoforward( goal.angles ) * 80 );
		zone = batcave2099_zone_at_point( player_side, zones );
		if ( isdefined( zone ) )
		{
			riser.targetname = zone + "_spawners";
		}
	}
}

function batcave2099_zone_at_point( point, zones )
{
	probe = spawn( "script_origin", point );
	found = undefined;
	foreach ( zone in zones )
	{
		volumes = getentarray( zone, "targetname" );
		foreach ( volume in volumes )
		{
			if ( isdefined( volume.classname ) && volume.classname == "info_volume" && probe istouching( volume ) )
			{
				found = zone;
				break;
			}
		}
		if ( isdefined( found ) )
		{
			break;
		}
	}
	probe delete();
	return found;
}

function batcave2099_secret_wall()
{
	chalk = GetEnt( "batcave_secret_chalk", "targetname" );
	if ( isdefined( chalk ) )
	{
		chalk Hide();
		chalk NotSolid();
	}

	wait 1;
	level.batcave_secret_open = false;
	level.func_override_wallbuy_prompt = &batcave2099_secret_grapnel_prompt;

	door = GetEnt( "batcave_secret_door", "targetname" );
	stand = GetEnt( "batcave_secret_stand", "targetname" );
	panel = GetEnt( "batcave_secret_panel", "targetname" );
	if ( !isdefined( door ) || !isdefined( stand ) || !isdefined( panel ) )
	{
		return;
	}

	door NotSolid();
	stand NotSolid();
	stand LinkTo( door );
	level thread batcave2099_show_grapnel_wallmodel();

	trig = Spawn( "trigger_radius_use", ( 2820, 2684, 292 ), 0, 64, 80 );
	trig TriggerIgnoreTeam();
	trig UseTriggerRequireLookAt();
	trig SetCursorHint( "HINT_NOICON" );
	trig SetHintString( &"ZM_BATCAVE2099_SECRET_BUY", 5000 );

	for ( ;; )
	{
		trig waittill( "trigger", player );
		if ( !isdefined( player ) || !isplayer( player ) )
		{
			continue;
		}
		if ( !player zm_score::can_player_purchase( 5000 ) )
		{
			player zm_utility::play_sound_on_ent( "no_purchase" );
			continue;
		}
		player zm_score::minus_to_player_score( 5000 );
		player zm_utility::play_sound_on_ent( "purchase" );
		break;
	}

	trig Delete();
	level.batcave_secret_bought = true;
	level notify( "batcave_secret_bought" );
	if ( isdefined( chalk ) )
	{
		chalk Hide();
		chalk NotSolid();
	}
	panel PlaySound( "batcave_armored_door_open" );
	panel MoveTo( panel.origin + ( 0, 80, 0 ), 2.8 );
	door RotateYaw( 180, 2.8 );
	panel waittill( "movedone" );
	level.batcave_secret_open = true;
}

function batcave2099_secret_grapnel_prompt( player )
{
	if ( isdefined( self.stub ) && isdefined( self.stub.weapon ) && isdefined( self.stub.weapon.name ) && IsSubStr( self.stub.weapon.name, "grapnel_gun" ) )
	{
		if ( !isdefined( level.batcave_secret_open ) || !level.batcave_secret_open )
		{
			self SetHintString( "" );
			return false;
		}
	}
	return true;
}

function batcave2099_show_grapnel_wallmodel()
{
	while ( !isdefined( level._spawned_wallbuys ) )
	{
		wait 0.05;
	}

	for ( ;; )
	{
		foreach ( wallbuy in level._spawned_wallbuys )
		{
			if ( !isdefined( wallbuy.zombie_weapon_upgrade ) || !IsSubStr( wallbuy.zombie_weapon_upgrade, "grapnel_gun" ) )
			{
				continue;
			}
			if ( isdefined( wallbuy.trigger_stub ) )
			{
				wallbuy.trigger_stub.first_time_triggered = true;
				if ( isdefined( wallbuy.trigger_stub.clientFieldName ) )
				{
					level clientfield::set( wallbuy.trigger_stub.clientFieldName, 1 );
				}
			}
		}

		models = GetEntArray( "script_model", "classname" );
		foreach ( model in models )
		{
			if ( !isdefined( model.model ) )
			{
				continue;
			}
			if ( IsSubStr( model.model, "grapnel" ) && Distance( model.origin, ( 2850.5, 2684, 268 ) ) < 80 )
			{
				model Show();
			}
		}
		wait 0.5;
	}
}

function batcave2099_secret_ledges()
{
	level.batcave_secret_bought = false;

	for ( i = 0; i < 40; i++ )
	{
		if ( isdefined( GetEnt( "batcave_ledge_east", "targetname" ) ) && GetEntArray( "batcave_pap_light", "targetname" ).size > 0 )
		{
			break;
		}
		wait 0.1;
	}

	batcave2099_retract_ledge( "batcave_ledge_east", ( 0, 390, 0 ) );
	batcave2099_retract_ledge( "batcave_ledge_mide", ( 43.7, 120.1, 0 ) );
	batcave2099_retract_ledge( "batcave_ledge_midw", ( 56.1, 154, 0 ) );
	batcave2099_retract_ledge( "batcave_ledge_west", ( 73.8, 202.9, 0 ) );

	batcave2099_store_lights( "batcave_pap_light" );
	level thread batcave2099_secret_lights_stay_off();

	while ( !isdefined( level.batcave_secret_bought ) || !level.batcave_secret_bought )
	{
		wait 0.1;
	}

	level clientfield::set( "batcave_ledge_lights", 1 );
	batcave2099_show_lights( "batcave_pap_light" );
	batcave2099_extend_ledge( "batcave_ledge_east" );
	batcave2099_extend_ledge( "batcave_ledge_mide" );
	batcave2099_extend_ledge( "batcave_ledge_midw" );
	batcave2099_extend_ledge( "batcave_ledge_west" );
}

function batcave2099_retract_ledge( name, offset )
{
	ledge = GetEnt( name, "targetname" );
	if ( !isdefined( ledge ) )
	{
		return;
	}
	ledge.batcave_extend_origin = ledge.origin;
	ledge.origin = ledge.origin + offset;
}

function batcave2099_extend_ledge( name )
{
	ledge = GetEnt( name, "targetname" );
	if ( !isdefined( ledge ) || !isdefined( ledge.batcave_extend_origin ) )
	{
		return;
	}
	ledge PlaySound( "batcave_armored_door_open" );
	ledge MoveTo( ledge.batcave_extend_origin, 2.8, 0.4, 0.4 );
}

function batcave2099_secret_lights_stay_off()
{
	level flag::wait_till( "power_on" );
	wait 0.35;
	if ( isdefined( level.batcave_secret_bought ) && level.batcave_secret_bought )
	{
		return;
	}
	batcave2099_hide_lights( "batcave_pap_light" );
}

function batcave2099_store_lights( name )
{
	lights = GetEntArray( name, "targetname" );
	foreach ( light in lights )
	{
		light.batcave_light_origin = light.origin;
		light.origin = light.origin + ( 0, 0, -20000 );
	}
}

function batcave2099_hide_lights( name )
{
	lights = GetEntArray( name, "targetname" );
	foreach ( light in lights )
	{
		if ( isdefined( light.batcave_light_origin ) )
		{
			light.origin = light.batcave_light_origin + ( 0, 0, -20000 );
		}
	}
}

function batcave2099_show_lights( name )
{
	lights = GetEntArray( name, "targetname" );
	foreach ( light in lights )
	{
		if ( isdefined( light.batcave_light_origin ) )
		{
			light.origin = light.batcave_light_origin;
		}
	}
}
