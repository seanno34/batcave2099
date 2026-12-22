#using scripts\zm\zm_usermap;
#using scripts\zm\_zm_zonemgr;
#using scripts\zm\_zm_weapons;
#using scripts\zm\_zm_weap_ballistic_knife;

#namespace zm_batcave2099_test;

function main()
{
	level.dog_rounds_allowed = 0;
	level._zombie_custom_add_weapons = &batcave2099_add_weapons;

	zm_usermap::main();

	level.zone_manager_init_func = &batcave2099_zone_init;

	start_zones = [];
	start_zones[0] = "start_zone";
	level thread zm_zonemgr::manage_zones( start_zones );
	level thread batcave2099_fog();
	level thread batcave2099_waterfall_sound();
	level thread batcave2099_debris_rock_sound();
}

function batcave2099_add_weapons()
{
	zm_weapons::load_weapon_spec_from_table( "gamedata/weapons/zm/zm_batcave2099_weapons.csv", 1 );
}

function batcave2099_zone_init()
{
}

function batcave2099_waterfall_sound()
{
	sound_origin = spawn( "script_origin", ( -56, 1840, 160 ) );
	sound_origin PlayLoopSound( "amb_batcave_waterfall", 1 );
}

function batcave2099_debris_rock_sound()
{
	level waittill( "junk purchased" );

	wait 0.35;
	PlaySoundAtPosition( "zmb_break_rock_barrier", ( -56, 1800, 80 ) );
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
		setVolFog( 450, 1050, 900, 0, 194, 201, 189, 0.45, 194, 201, 189, 0, 1, 0, 0, 90, 0, 0.58 );
		wait 1;
	}
}
