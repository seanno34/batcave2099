#using scripts\shared\flag_shared;

#using scripts\zm\zm_usermap;
#using scripts\zm\_zm_zonemgr;

#insert scripts\shared\shared.gsh;

// Each buy cost used in Radiant must be precached or the hint string comes up blank.
// Debris costs must match the zombie_cost KVP on those triggers.
#precache( "triggerstring", "ZOMBIE_BUTTON_BUY_CLEAR_DEBRIS_COST", "750" );
#precache( "triggerstring", "ZOMBIE_BUTTON_BUY_CLEAR_DEBRIS_COST", "1250" );
#precache( "triggerstring", "ZOMBIE_RANDOM_WEAPON_COST", "950" );
#precache( "triggerstring", "ZOMBIE_PERK_PACKAPUNCH", "5000" );

#namespace zm_batcave;

// Copy this file over the stub the launcher generates:
//   usermaps/zm_batcave/scripts/zm/zm_batcave.gsc
//
// Zones (info_volume targetname):
//   start_zone    the quay, where players spawn
//   hub_zone      the cavern floor, including the Pack-a-Punch nook
//   catwalk_zone  the gantries
//
// Debris script_flag values, matched below:
//   enter_hub       750, quay -> cavern
//   enter_catwalk   1250, cavern -> gantries
//
// The Pack-a-Punch nook is inside hub_zone. It is not its own zone.
// A script_brushmodel named pap_secret_wall blocks it until power_on.

function main()
{
	// Dogs need a clean navmesh. Leave them off until the greybox plays well.
	level.dog_rounds_allowed = 0;

	zm_usermap::main();

	level.zone_manager_init_func = &batcave_zone_init;

	start_zones = [];
	start_zones[0] = "start_zone";
	level thread zm_zonemgr::manage_zones( start_zones );

	level thread pap_secret_wall();
}

function batcave_zone_init()
{
	// Turn these on after the info_volumes exist. zone_init stops the map
	// if a named zone has no volume yet.
	// zm_zonemgr::add_adjacent_zone( "start_zone", "hub_zone", "enter_hub" );
	// zm_zonemgr::add_adjacent_zone( "hub_zone", "catwalk_zone", "enter_catwalk" );
}

// Radiant setup:
//   script_brushmodel, targetname pap_secret_wall, sealing the nook doorway.
//   Optional script_model rocks can share that targetname and will sink with it.
// The brush must be a script_brushmodel, not world geometry, or it can never move.
// Raise PAP_WALL_DROP if the slab is taller than 256 units.
#define PAP_WALL_DROP 256

function pap_secret_wall()
{
	pieces = GetEntArray( "pap_secret_wall", "targetname" );
	if ( !IsDefined( pieces ) || pieces.size == 0 )
	{
		return;
	}

	foreach ( piece in pieces )
	{
		if ( piece.classname == "script_brushmodel" )
		{
			piece DisconnectPaths();
		}
	}

	level flag::wait_till( "power_on" );

	foreach ( piece in pieces )
	{
		piece MoveZ( PAP_WALL_DROP * -1, 2.5, 0.4, 0.6 );
	}

	pieces[0] waittill( "movedone" );

	foreach ( piece in pieces )
	{
		if ( piece.classname == "script_brushmodel" )
		{
			piece ConnectPaths();
			piece NotSolid();
		}
	}

	Earthquake( 0.35, 1.5, pieces[0].origin, 800 );
	IPrintLnBold( "The armory is open." );
}
