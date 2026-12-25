#using scripts\shared\callbacks_shared;
#using scripts\shared\clientfield_shared;
#using scripts\zm\zm_usermap;
#using scripts\zm\_zm_weapons;
#using scripts\zm\_zm_perk_widows_wine;

#precache( "client_fx", "zm_batcave2099/fx_zm_batcave2099_restore_flash" );

#namespace zm_batcave2099;

function autoexec batcave2099_clientfields()
{
	level.batcave_fx_restore_flash = "zm_batcave2099/fx_zm_batcave2099_restore_flash";
	clientfield::register( "world", "batcave_restore_flash", 1, 1, "int", &batcave2099_restore_flash, 0, 0 );
}

function main()
{
	zm_weapons::load_weapon_spec_from_table( "gamedata/weapons/zm/zm_batcave2099_weapons.csv", 1 );
	zm_usermap::main();
}

function batcave2099_restore_flash( localClientNum, oldVal, newVal, bNewEnt, bInitialSnap, fieldName, bWasTimeJump )
{
}

