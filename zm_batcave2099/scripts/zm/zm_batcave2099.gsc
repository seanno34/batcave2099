#using scripts\zm\zm_usermap;
#using scripts\zm\_zm_zonemgr;

#namespace zm_batcave2099;

function main()
{
	level.dog_rounds_allowed = 0;

	zm_usermap::main();

	level.zone_manager_init_func = &batcave2099_zone_init;

	start_zones = [];
	start_zones[0] = "start_zone";
	level thread zm_zonemgr::manage_zones( start_zones );
	level thread batcave2099_fog();
}

function batcave2099_zone_init()
{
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
