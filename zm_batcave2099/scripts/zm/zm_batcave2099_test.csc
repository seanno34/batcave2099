#using scripts\zm\zm_usermap;
#using scripts\zm\_zm_weapons;

#namespace zm_batcave2099_test;

function main()
{
	zm_weapons::load_weapon_spec_from_table( "gamedata/weapons/zm/zm_batcave2099_weapons.csv", 1 );
	zm_usermap::main();
}
