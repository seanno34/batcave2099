#using scripts\shared\callbacks_shared;
#using scripts\shared\clientfield_shared;
#using scripts\shared\util_shared;
#using scripts\zm\zm_usermap;
#using scripts\zm\_zm_weapons;
#using scripts\zm\_zm_perk_widows_wine;
#using scripts\zm\zm_batcave2099_electric_cherry;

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
	clientfield::register( "world", "batcave_ledge_lights", 1, 1, "int", &batcave2099_ledge_lights_on, 0, 0 );
}

function main()
{
	zm_weapons::load_weapon_spec_from_table( "gamedata/weapons/zm/zm_batcave2099_weapons.csv", 1 );
	zm_usermap::main();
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

function batcave2099_ledge_lights_on( localClientNum, oldVal, newVal, bNewEnt, bInitialSnap, fieldName, bWasTimeJump )
{
	if ( newVal != 1 )
	{
		return;
	}
	if ( !isdefined( level.batcave_ledge_light_clients ) )
	{
		level.batcave_ledge_light_clients = [];
	}
	if ( isdefined( level.batcave_ledge_light_clients[localClientNum] ) )
	{
		return;
	}
	level.batcave_ledge_light_clients[localClientNum] = true;
	level thread batcave2099_ledge_fx_keep( localClientNum );
}

function batcave2099_ledge_fx_keep( localClientNum )
{
	spots = [];
	spots[spots.size] = ( 1959.34, 4846.08, 349 );
	spots[spots.size] = ( 1979.48, 4846.08, 349 );
	spots[spots.size] = ( 1999.62, 4846.08, 349 );
	spots[spots.size] = ( 2019.76, 4846.08, 349 );
	spots[spots.size] = ( 2039.9, 4846.08, 349 );
	spots[spots.size] = ( 2060.04, 4846.08, 349 );
	spots[spots.size] = ( 2080.18, 4846.08, 349 );
	spots[spots.size] = ( 2100.32, 4846.08, 349 );
	spots[spots.size] = ( 2120.46, 4846.08, 349 );
	spots[spots.size] = ( 2140.6, 4846.08, 349 );
	spots[spots.size] = ( 2160.74, 4846.08, 349 );
	spots[spots.size] = ( 2180.88, 4846.08, 349 );
	spots[spots.size] = ( 2201.02, 4846.08, 349 );
	spots[spots.size] = ( 2221.16, 4846.08, 349 );
	spots[spots.size] = ( 2221.16, 4866.15, 349 );
	spots[spots.size] = ( 2221.16, 4886.22, 349 );
	spots[spots.size] = ( 2221.16, 4906.28, 349 );
	spots[spots.size] = ( 2221.16, 4926.35, 349 );
	spots[spots.size] = ( 2221.16, 4946.42, 349 );
	spots[spots.size] = ( 2201.02, 4946.42, 349 );
	spots[spots.size] = ( 2180.88, 4946.42, 349 );
	spots[spots.size] = ( 2160.74, 4946.42, 349 );
	spots[spots.size] = ( 2140.6, 4946.42, 349 );
	spots[spots.size] = ( 2120.46, 4946.42, 349 );
	spots[spots.size] = ( 2100.32, 4946.42, 349 );
	spots[spots.size] = ( 2080.18, 4946.42, 349 );
	spots[spots.size] = ( 2060.04, 4946.42, 349 );
	spots[spots.size] = ( 2039.9, 4946.42, 349 );
	spots[spots.size] = ( 2019.76, 4946.42, 349 );
	spots[spots.size] = ( 1999.62, 4946.42, 349 );
	spots[spots.size] = ( 1979.48, 4946.42, 349 );
	spots[spots.size] = ( 1959.34, 4946.42, 349 );
	spots[spots.size] = ( 1959.34, 4926.35, 349 );
	spots[spots.size] = ( 1959.34, 4906.28, 349 );
	spots[spots.size] = ( 1959.34, 4886.22, 349 );
	spots[spots.size] = ( 1959.34, 4866.15, 349 );
	spots[spots.size] = ( 1467.03, 5143.8, 583 );
	spots[spots.size] = ( 1486.35, 5138.37, 583 );
	spots[spots.size] = ( 1505.67, 5132.94, 583 );
	spots[spots.size] = ( 1524.99, 5127.51, 583 );
	spots[spots.size] = ( 1544.3, 5122.08, 583 );
	spots[spots.size] = ( 1563.62, 5116.65, 583 );
	spots[spots.size] = ( 1569.07, 5136.04, 583 );
	spots[spots.size] = ( 1574.52, 5155.42, 583 );
	spots[spots.size] = ( 1579.97, 5174.81, 583 );
	spots[spots.size] = ( 1585.42, 5194.2, 583 );
	spots[spots.size] = ( 1590.87, 5213.59, 583 );
	spots[spots.size] = ( 1596.32, 5232.98, 583 );
	spots[spots.size] = ( 1601.77, 5252.37, 583 );
	spots[spots.size] = ( 1607.22, 5271.76, 583 );
	spots[spots.size] = ( 1612.67, 5291.15, 583 );
	spots[spots.size] = ( 1618.12, 5310.53, 583 );
	spots[spots.size] = ( 1623.57, 5329.92, 583 );
	spots[spots.size] = ( 1629.02, 5349.31, 583 );
	spots[spots.size] = ( 1634.47, 5368.7, 583 );
	spots[spots.size] = ( 1615.15, 5374.13, 583 );
	spots[spots.size] = ( 1595.83, 5379.56, 583 );
	spots[spots.size] = ( 1576.51, 5384.99, 583 );
	spots[spots.size] = ( 1557.2, 5390.42, 583 );
	spots[spots.size] = ( 1537.88, 5395.85, 583 );
	spots[spots.size] = ( 1532.43, 5376.46, 583 );
	spots[spots.size] = ( 1526.98, 5357.08, 583 );
	spots[spots.size] = ( 1521.53, 5337.69, 583 );
	spots[spots.size] = ( 1516.08, 5318.3, 583 );
	spots[spots.size] = ( 1510.63, 5298.91, 583 );
	spots[spots.size] = ( 1505.18, 5279.52, 583 );
	spots[spots.size] = ( 1499.73, 5260.13, 583 );
	spots[spots.size] = ( 1494.28, 5240.74, 583 );
	spots[spots.size] = ( 1488.83, 5221.35, 583 );
	spots[spots.size] = ( 1483.38, 5201.97, 583 );
	spots[spots.size] = ( 1477.93, 5182.58, 583 );
	spots[spots.size] = ( 1472.48, 5163.19, 583 );
	spots[spots.size] = ( 830.03, 5150.3, 681.5 );
	spots[spots.size] = ( 849.35, 5144.87, 681.5 );
	spots[spots.size] = ( 868.67, 5139.44, 681.5 );
	spots[spots.size] = ( 887.99, 5134.01, 681.5 );
	spots[spots.size] = ( 907.3, 5128.58, 681.5 );
	spots[spots.size] = ( 926.62, 5123.15, 681.5 );
	spots[spots.size] = ( 932.07, 5142.54, 681.5 );
	spots[spots.size] = ( 937.52, 5161.92, 681.5 );
	spots[spots.size] = ( 942.97, 5181.31, 681.5 );
	spots[spots.size] = ( 948.42, 5200.7, 681.5 );
	spots[spots.size] = ( 953.87, 5220.09, 681.5 );
	spots[spots.size] = ( 959.32, 5239.48, 681.5 );
	spots[spots.size] = ( 964.77, 5258.87, 681.5 );
	spots[spots.size] = ( 970.22, 5278.26, 681.5 );
	spots[spots.size] = ( 975.67, 5297.65, 681.5 );
	spots[spots.size] = ( 981.12, 5317.03, 681.5 );
	spots[spots.size] = ( 986.57, 5336.42, 681.5 );
	spots[spots.size] = ( 992.02, 5355.81, 681.5 );
	spots[spots.size] = ( 997.47, 5375.2, 681.5 );
	spots[spots.size] = ( 978.15, 5380.63, 681.5 );
	spots[spots.size] = ( 958.83, 5386.06, 681.5 );
	spots[spots.size] = ( 939.51, 5391.49, 681.5 );
	spots[spots.size] = ( 920.2, 5396.92, 681.5 );
	spots[spots.size] = ( 900.88, 5402.35, 681.5 );
	spots[spots.size] = ( 895.43, 5382.96, 681.5 );
	spots[spots.size] = ( 889.98, 5363.58, 681.5 );
	spots[spots.size] = ( 884.53, 5344.19, 681.5 );
	spots[spots.size] = ( 879.08, 5324.8, 681.5 );
	spots[spots.size] = ( 873.63, 5305.41, 681.5 );
	spots[spots.size] = ( 868.18, 5286.02, 681.5 );
	spots[spots.size] = ( 862.73, 5266.63, 681.5 );
	spots[spots.size] = ( 857.28, 5247.24, 681.5 );
	spots[spots.size] = ( 851.83, 5227.85, 681.5 );
	spots[spots.size] = ( 846.38, 5208.47, 681.5 );
	spots[spots.size] = ( 840.93, 5189.08, 681.5 );
	spots[spots.size] = ( 835.48, 5169.69, 681.5 );
	spots[spots.size] = ( 96.74, 5093.77, 833.85 );
	spots[spots.size] = ( 116.44, 5097.59, 833.85 );
	spots[spots.size] = ( 136.14, 5101.42, 833.85 );
	spots[spots.size] = ( 155.84, 5105.25, 833.85 );
	spots[spots.size] = ( 175.54, 5109.08, 833.85 );
	spots[spots.size] = ( 195.24, 5112.91, 833.85 );
	spots[spots.size] = ( 191.4, 5132.68, 833.85 );
	spots[spots.size] = ( 187.56, 5152.45, 833.85 );
	spots[spots.size] = ( 183.71, 5172.22, 833.85 );
	spots[spots.size] = ( 179.87, 5191.99, 833.85 );
	spots[spots.size] = ( 176.03, 5211.76, 833.85 );
	spots[spots.size] = ( 172.18, 5231.53, 833.85 );
	spots[spots.size] = ( 168.34, 5251.3, 833.85 );
	spots[spots.size] = ( 164.5, 5271.07, 833.85 );
	spots[spots.size] = ( 160.65, 5290.84, 833.85 );
	spots[spots.size] = ( 156.81, 5310.62, 833.85 );
	spots[spots.size] = ( 152.97, 5330.39, 833.85 );
	spots[spots.size] = ( 149.13, 5350.16, 833.85 );
	spots[spots.size] = ( 145.28, 5369.93, 833.85 );
	spots[spots.size] = ( 125.58, 5366.1, 833.85 );
	spots[spots.size] = ( 105.88, 5362.27, 833.85 );
	spots[spots.size] = ( 86.18, 5358.44, 833.85 );
	spots[spots.size] = ( 66.48, 5354.61, 833.85 );
	spots[spots.size] = ( 46.78, 5350.78, 833.85 );
	spots[spots.size] = ( 50.63, 5331.01, 833.85 );
	spots[spots.size] = ( 54.47, 5311.24, 833.85 );
	spots[spots.size] = ( 58.31, 5291.47, 833.85 );
	spots[spots.size] = ( 62.16, 5271.7, 833.85 );
	spots[spots.size] = ( 66, 5251.93, 833.85 );
	spots[spots.size] = ( 69.84, 5232.16, 833.85 );
	spots[spots.size] = ( 73.69, 5212.39, 833.85 );
	spots[spots.size] = ( 77.53, 5192.62, 833.85 );
	spots[spots.size] = ( 81.37, 5172.85, 833.85 );
	spots[spots.size] = ( 85.22, 5153.08, 833.85 );
	spots[spots.size] = ( 89.06, 5133.31, 833.85 );
	spots[spots.size] = ( 92.9, 5113.54, 833.85 );
	spots[spots.size] = ( -540.83, 4464.42, 894.69 );
	spots[spots.size] = ( -528.37, 4480.46, 894.69 );
	spots[spots.size] = ( -515.92, 4496.51, 894.69 );
	spots[spots.size] = ( -503.46, 4512.56, 894.69 );
	spots[spots.size] = ( -491, 4528.61, 894.69 );
	spots[spots.size] = ( -478.54, 4544.65, 894.69 );
	spots[spots.size] = ( -466.09, 4560.7, 894.69 );
	spots[spots.size] = ( -453.63, 4576.75, 894.69 );
	spots[spots.size] = ( -441.17, 4592.8, 894.69 );
	spots[spots.size] = ( -428.71, 4608.84, 894.69 );
	spots[spots.size] = ( -416.26, 4624.89, 894.69 );
	spots[spots.size] = ( -403.8, 4640.94, 894.69 );
	spots[spots.size] = ( -391.34, 4656.99, 894.69 );
	spots[spots.size] = ( -378.88, 4673.03, 894.69 );
	spots[spots.size] = ( -366.43, 4689.08, 894.69 );
	spots[spots.size] = ( -353.97, 4705.13, 894.69 );
	spots[spots.size] = ( -341.51, 4721.18, 894.69 );
	spots[spots.size] = ( -329.05, 4737.23, 894.69 );
	spots[spots.size] = ( -344.7, 4749.37, 894.69 );
	spots[spots.size] = ( -360.35, 4761.51, 894.69 );
	spots[spots.size] = ( -376, 4773.65, 894.69 );
	spots[spots.size] = ( -391.65, 4785.8, 894.69 );
	spots[spots.size] = ( -407.3, 4797.94, 894.69 );
	spots[spots.size] = ( -422.94, 4810.08, 894.69 );
	spots[spots.size] = ( -438.59, 4822.23, 894.69 );
	spots[spots.size] = ( -454.24, 4834.37, 894.69 );
	spots[spots.size] = ( -469.89, 4846.51, 894.69 );
	spots[spots.size] = ( -485.54, 4858.65, 894.69 );
	spots[spots.size] = ( -501.18, 4870.8, 894.69 );
	spots[spots.size] = ( -516.83, 4882.94, 894.69 );
	spots[spots.size] = ( -532.48, 4895.08, 894.69 );
	spots[spots.size] = ( -548.13, 4907.22, 894.69 );
	spots[spots.size] = ( -563.78, 4919.37, 894.69 );
	spots[spots.size] = ( -579.42, 4931.51, 894.69 );
	spots[spots.size] = ( -595.07, 4943.65, 894.69 );
	spots[spots.size] = ( -610.72, 4955.8, 894.69 );
	spots[spots.size] = ( -626.37, 4967.94, 894.69 );
	spots[spots.size] = ( -642.02, 4980.08, 894.69 );
	spots[spots.size] = ( -657.67, 4992.22, 894.69 );
	spots[spots.size] = ( -673.31, 5004.37, 894.69 );
	spots[spots.size] = ( -688.96, 5016.51, 894.69 );
	spots[spots.size] = ( -704.61, 5028.65, 894.69 );
	spots[spots.size] = ( -720.26, 5040.79, 894.69 );
	spots[spots.size] = ( -735.91, 5052.94, 894.69 );
	spots[spots.size] = ( -751.55, 5065.08, 894.69 );
	spots[spots.size] = ( -764.01, 5049.03, 894.69 );
	spots[spots.size] = ( -776.47, 5032.99, 894.69 );
	spots[spots.size] = ( -788.93, 5016.94, 894.69 );
	spots[spots.size] = ( -801.38, 5000.89, 894.69 );
	spots[spots.size] = ( -813.84, 4984.84, 894.69 );
	spots[spots.size] = ( -826.3, 4968.8, 894.69 );
	spots[spots.size] = ( -838.76, 4952.75, 894.69 );
	spots[spots.size] = ( -851.21, 4936.7, 894.69 );
	spots[spots.size] = ( -863.67, 4920.65, 894.69 );
	spots[spots.size] = ( -876.13, 4904.6, 894.69 );
	spots[spots.size] = ( -888.59, 4888.56, 894.69 );
	spots[spots.size] = ( -901.05, 4872.51, 894.69 );
	spots[spots.size] = ( -913.5, 4856.46, 894.69 );
	spots[spots.size] = ( -925.96, 4840.41, 894.69 );
	spots[spots.size] = ( -938.42, 4824.37, 894.69 );
	spots[spots.size] = ( -950.88, 4808.32, 894.69 );
	spots[spots.size] = ( -963.33, 4792.27, 894.69 );
	spots[spots.size] = ( -947.69, 4780.13, 894.69 );
	spots[spots.size] = ( -932.04, 4767.99, 894.69 );
	spots[spots.size] = ( -916.39, 4755.84, 894.69 );
	spots[spots.size] = ( -900.74, 4743.7, 894.69 );
	spots[spots.size] = ( -885.09, 4731.56, 894.69 );
	spots[spots.size] = ( -869.44, 4719.41, 894.69 );
	spots[spots.size] = ( -853.8, 4707.27, 894.69 );
	spots[spots.size] = ( -838.15, 4695.13, 894.69 );
	spots[spots.size] = ( -822.5, 4682.99, 894.69 );
	spots[spots.size] = ( -806.85, 4670.84, 894.69 );
	spots[spots.size] = ( -791.2, 4658.7, 894.69 );
	spots[spots.size] = ( -775.55, 4646.56, 894.69 );
	spots[spots.size] = ( -759.91, 4634.41, 894.69 );
	spots[spots.size] = ( -744.26, 4622.27, 894.69 );
	spots[spots.size] = ( -728.61, 4610.13, 894.69 );
	spots[spots.size] = ( -712.96, 4597.99, 894.69 );
	spots[spots.size] = ( -697.31, 4585.84, 894.69 );
	spots[spots.size] = ( -681.66, 4573.7, 894.69 );
	spots[spots.size] = ( -666.02, 4561.56, 894.69 );
	spots[spots.size] = ( -650.37, 4549.42, 894.69 );
	spots[spots.size] = ( -634.72, 4537.27, 894.69 );
	spots[spots.size] = ( -619.07, 4525.13, 894.69 );
	spots[spots.size] = ( -603.42, 4512.99, 894.69 );
	spots[spots.size] = ( -587.77, 4500.84, 894.69 );
	spots[spots.size] = ( -572.13, 4488.7, 894.69 );
	spots[spots.size] = ( -556.48, 4476.56, 894.69 );
	handles = [];
	for ( ;; )
	{
		for ( i = 0; i < spots.size; i++ )
		{
			if ( !isdefined( handles[i] ) || !isfxplaying( localClientNum, handles[i] ) )
			{
				handles[i] = PlayFX( localClientNum, "zm_batcave2099/fx_zm_batcave2099_tunnel_led", spots[i] );
			}
		}
		wait 0.5;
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

