#using scripts\shared\callbacks_shared;
#using scripts\shared\clientfield_shared;
#using scripts\shared\util_shared;
#using scripts\zm\zm_usermap;
#using scripts\zm\_zm_weapons;
#using scripts\zm\_zm_perk_widows_wine;

#precache( "client_fx", "zm_batcave2099/fx_zm_batcave2099_restore_flash" );
#precache( "client_fx", "zm_batcave2099/fx_zm_batcave2099_pool_light" );
#precache( "client_fx", "zm_batcave2099/fx_zm_batcave2099_pool_rim" );
#precache( "client_fx", "zm_batcave2099/fx_zm_batcave2099_flashlight" );
#precache( "client_fx", "zm_batcave2099/fx_zm_batcave2099_tunnel_led" );

#namespace zm_batcave2099;

function autoexec batcave2099_clientfields()
{
	level.batcave_fx_restore_flash = "zm_batcave2099/fx_zm_batcave2099_restore_flash";
	clientfield::register( "world", "batcave_restore_flash", 1, 1, "int", &batcave2099_restore_flash, 0, 0 );
	clientfield::register( "world", "batcave_pool_lights", 1, 1, "int", &batcave2099_pool_lights_on, 0, 0 );
	clientfield::register( "allplayers", "batcave_flashlight", 1, 1, "int", &batcave2099_flashlight, 0, 0 );
	clientfield::register( "world", "batcave_tunnel_lights", 1, 1, "int", &batcave2099_tunnel_lights_on, 0, 0 );
}

function main()
{
	zm_weapons::load_weapon_spec_from_table( "gamedata/weapons/zm/zm_batcave2099_weapons.csv", 1 );
	zm_usermap::main();
	callback::on_localclient_connect( &batcave2099_tunnel_lights_connect );

	players = GetLocalPlayers();
	for ( i = 0; i < players.size; i++ )
	{
		batcave2099_tunnel_lights_connect( i );
	}
}

function batcave2099_restore_flash( localClientNum, oldVal, newVal, bNewEnt, bInitialSnap, fieldName, bWasTimeJump )
{
}

function batcave2099_pool_lights_on( localClientNum, oldVal, newVal, bNewEnt, bInitialSnap, fieldName, bWasTimeJump )
{
	if ( newVal != 1 )
	{
		return;
	}
	if ( !isdefined( level.batcave_pool_light_clients ) )
	{
		level.batcave_pool_light_clients = [];
	}
	if ( isdefined( level.batcave_pool_light_clients[localClientNum] ) )
	{
		return;
	}
	level.batcave_pool_light_clients[localClientNum] = true;

	spots = [];
	spots[spots.size] = ( 1353, 2605, -36 );
	spots[spots.size] = ( 1585, 2605, -36 );
	spots[spots.size] = ( 1121, 2605, -36 );
	spots[spots.size] = ( 1353, 2837, -36 );
	spots[spots.size] = ( 1353, 2373, -36 );
	spots[spots.size] = ( 1953, 2604.8, 108 );
	spots[spots.size] = ( 2053, 2604.8, -28 );
	spots[spots.size] = ( 1777.3, 3071.4, 108 );
	spots[spots.size] = ( 1848, 3142.2, -28 );
	spots[spots.size] = ( 1353, 3264.8, 108 );
	spots[spots.size] = ( 1353, 3364.8, -28 );
	spots[spots.size] = ( 928.7, 3071.4, 108 );
	spots[spots.size] = ( 858, 3142.2, -28 );
	spots[spots.size] = ( 753, 2604.8, 108 );
	spots[spots.size] = ( 653, 2604.8, -28 );
	spots[spots.size] = ( 928.7, 2138.1, 108 );
	spots[spots.size] = ( 858, 2067.3, -28 );
	spots[spots.size] = ( 1353, 1944.8, 108 );
	spots[spots.size] = ( 1353, 1844.8, -28 );
	spots[spots.size] = ( 1777.3, 2138.1, 108 );
	spots[spots.size] = ( 1848, 2067.3, -28 );
	spots[spots.size] = ( 1353, 2604.8, 36 );

	for ( s = 0; s < spots.size; s++ )
	{
		PlayFX( localClientNum, "zm_batcave2099/fx_zm_batcave2099_pool_light", spots[s] );
	}

	rims = [];
	rims[rims.size] = ( 1072, 2605, -70 );
	rims[rims.size] = ( 1634, 2605, -70 );
	rims[rims.size] = ( 1353, 2324, -70 );
	rims[rims.size] = ( 1353, 2886, -70 );
	rims[rims.size] = ( 1160, 2370, -70 );
	rims[rims.size] = ( 1546, 2370, -70 );
	rims[rims.size] = ( 1160, 2840, -70 );
	rims[rims.size] = ( 1546, 2840, -70 );

	yaws = [];
	yaws[yaws.size] = 180;
	yaws[yaws.size] = 0;
	yaws[yaws.size] = 270;
	yaws[yaws.size] = 90;
	yaws[yaws.size] = 225;
	yaws[yaws.size] = 315;
	yaws[yaws.size] = 135;
	yaws[yaws.size] = 45;

	for ( r = 0; r < rims.size; r++ )
	{
		forward = AnglesToForward( ( 72, yaws[r], 0 ) );
		up = AnglesToUp( ( 72, yaws[r], 0 ) );
		PlayFX( localClientNum, "zm_batcave2099/fx_zm_batcave2099_pool_rim", rims[r], forward, up );
	}
}

function batcave2099_tunnel_lights_connect( localClientNum )
{
	level thread batcave2099_tunnel_lights_delayed( localClientNum );
}

function batcave2099_tunnel_lights_delayed( localClientNum )
{
	wait 1.5;
	batcave2099_tunnel_lights_on( localClientNum, 0, 1, 0, 0, "", 0 );
}

function batcave2099_tunnel_lights_on( localClientNum, oldVal, newVal, bNewEnt, bInitialSnap, fieldName, bWasTimeJump )
{
	if ( newVal != 1 )
	{
		return;
	}
	if ( !isdefined( level.batcave_tunnel_light_clients ) )
	{
		level.batcave_tunnel_light_clients = [];
	}
	if ( isdefined( level.batcave_tunnel_light_clients[localClientNum] ) )
	{
		return;
	}
	level.batcave_tunnel_light_clients[localClientNum] = true;

	lights = GetEntArray( localClientNum, "batcave_tunnel_led", "targetname" );
	for ( i = 0; i < lights.size; i++ )
	{
		PlayFX( localClientNum, "zm_batcave2099/fx_zm_batcave2099_tunnel_led", lights[i].origin );
	}
}

function batcave2099_flashlight( localClientNum, oldVal, newVal, bNewEnt, bInitialSnap, fieldName, bWasTimeJump )
{
	self notify( "batcave_flashlight_off" );
	if ( isdefined( self.batcave_flash_fx ) )
	{
		StopFX( localClientNum, self.batcave_flash_fx );
		self.batcave_flash_fx = undefined;
	}
	if ( isdefined( self.batcave_flash_model ) )
	{
		self.batcave_flash_model Delete();
		self.batcave_flash_model = undefined;
	}
	if ( newVal != 1 )
	{
		return;
	}

	self.batcave_flash_model = util::spawn_model( localClientNum, "tag_origin", self.origin, self.angles );
	self.batcave_flash_fx = PlayFXOnTag( localClientNum, "zm_batcave2099/fx_zm_batcave2099_flashlight", self.batcave_flash_model, "tag_origin" );
	self thread batcave2099_flashlight_follow( localClientNum );
}

function batcave2099_flashlight_follow( localClientNum )
{
	self endon( "disconnect" );
	self endon( "batcave_flashlight_off" );
	self endon( "entityshutdown" );

	for ( ;; )
	{
		if ( !isdefined( self.batcave_flash_model ) )
		{
			return;
		}

		origin = self GetEye();
		angles = self.angles;
		if ( self == GetLocalPlayer( localClientNum ) )
		{
			angles = GetLocalClientAngles( localClientNum );
		}

		self.batcave_flash_model.origin = origin + ( AnglesToForward( angles ) * 22 );
		self.batcave_flash_model.angles = angles;
		wait 0.016;
	}
}

