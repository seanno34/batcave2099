\\\\\\\\\\\\\\\\\\\\\\BLACK OPS 3 - Ballistic Knife \\\\\\\\\\\\\\\\\\\\\\

INSTRUCTIONS:

1. Extract to main folder.

2. Go to "Call of Duty Black Ops III\zone_source\all\assetlist" and open zm_patch.csv

3. Comment out this line  scriptparsetree,scripts\zm\_zm_weap_ballistic_knife.gsc
        should look like  //scriptparsetree,scripts\zm\_zm_weap_ballistic_knife.gsc

4. Add this line to your maps .zone:
   
scriptparsetree,scripts\zm\_zm_weap_ballistic_knife.gsc
weapon,knife_ballistic_zm
weapon,knife_ballistic_upgraded_zm

5. Add on to your zm_levelcommon_weapons.csv:

knife_ballistic,knife_ballistic_upgraded,,2000,,,,,,TRUE,FALSE,FALSE,,,FALSE,TRUE,special,,,

6. Add the contents in the yourmap folder into your maps folder.

7. On your user_alias add:

#Ballistic Knife
wpn_bal_knife_whoosh_close,,loaded,prj\bolt\whoosh\close\close_00.wav,,,,,,,,BUS_FX,grp_weapon,snp_wpn_3p,,35,0,60,60,50,450,3000,allon,default,allon,default,6,reject,8,oldest,0,300,50,90,0.25,1,no,3d,default,,looping,,1,0,50,200,80,0.2,no,no,,0,,yes,,,,,,,,,yes,no,no,0,0,yes,no,,,,,no,no,no,yes,,,,,,,,,,,,,800,3000,,no,no,no,no,no,no,no,,,,
wpn_bal_knife_whoosh_close,,loaded,prj\bolt\whoosh\close\close_01.wav,,,,,,,,BUS_FX,grp_weapon,snp_wpn_3p,,35,0,60,60,50,450,3000,allon,default,allon,default,6,reject,8,oldest,0,300,50,90,0.25,1,no,3d,default,,looping,,1,0,50,200,80,0.2,no,no,,0,,yes,,,,,,,,,yes,no,no,0,0,yes,no,,,,,no,no,no,yes,,,,,,,,,,,,,800,3000,,no,no,no,no,no,no,no,,,,
wpn_bal_knife_whoosh_close,,loaded,prj\bolt\whoosh\close\close_02.wav,,,,,,,,BUS_FX,grp_weapon,snp_wpn_3p,,35,0,60,60,50,450,3000,allon,default,allon,default,6,reject,8,oldest,0,300,50,90,0.25,1,no,3d,default,,looping,,1,0,50,200,80,0.2,no,no,,0,,yes,,,,,,,,,yes,no,no,0,0,yes,no,,,,,no,no,no,yes,,,,,,,,,,,,,800,3000,,no,no,no,no,no,no,no,,,,
wpn_bal_knife_whoosh_dist,,loaded,prj\bolt\whoosh\dist\dist_00.wav,,,,,wpn_bal_knife_whoosh_close,,,BUS_FX,grp_weapon,snp_wpn_3p,,35,0,60,60,250,2000,3000,allon,default,allon,default,6,reject,8,oldest,0,300,50,90,0.25,1,no,3d,default,,looping,,1,0,50,200,80,0.2,no,no,,0,,yes,,,,,,,,,yes,no,no,0,0,yes,no,,,,,no,no,no,yes,,,,,,,,,,,,,800,3000,,no,no,no,no,no,no,no,,,,
wpn_bal_knife_whoosh_dist,,loaded,prj\bolt\whoosh\dist\dist_01.wav,,,,,wpn_bal_knife_whoosh_close,,,BUS_FX,grp_weapon,snp_wpn_3p,,35,0,60,60,250,2000,3000,allon,default,allon,default,6,reject,8,oldest,0,300,50,90,0.25,1,no,3d,default,,looping,,1,0,50,200,80,0.2,no,no,,0,,yes,,,,,,,,,yes,no,no,0,0,yes,no,,,,,no,no,no,yes,,,,,,,,,,,,,800,3000,,no,no,no,no,no,no,no,,,,
wpn_bal_knife_whoosh_dist,,loaded,prj\bolt\whoosh\dist\dist_02.wav,,,,,wpn_bal_knife_whoosh_close,,,BUS_FX,grp_weapon,snp_wpn_3p,,35,0,60,60,250,2000,3000,allon,default,allon,default,6,reject,8,oldest,0,300,50,90,0.25,1,no,3d,default,,looping,,1,0,50,200,80,0.2,no,no,,0,,yes,,,,,,,,,yes,no,no,0,0,yes,no,,,,,no,no,no,yes,,,,,,,,,,,,,800,3000,,no,no,no,no,no,no,no,,,,
wpn_bal_knife_dryfire_npc,,loaded,wpn\crossbow\dry_fire\npc\dry_fire_00.wav,,,,,,,,BUS_FX,grp_weapon_3p,snp_wpn_3p,,0,0,85,85,500,500,1802,cosdelay,alloff,cosdelay,default,6,priority,2,oldest,-88,84,20,90,0.25,0.8,no,3d,default,,nonlooping,,1,0,0,0,0,0.25,no,no,,0,,no,,,,,,,,,yes,no,no,0,0,yes,no,,,,,no,no,no,yes,,,,,,,,,,,,,800,3000,,no,no,no,no,no,no,no,,,,
wpn_bal_knife_dryfire_plr,,loaded,wpn\crossbow\dry_fire\plr\dry_fire_00.wav,,,,,,,,BUS_FX,grp_weapon,snp_wpn_1p,,70,0,88,88,0,10000,10000,allon,default,allon,default,2,oldest,8,oldest,0,0,90,90,0.25,1,no,2d,front,,nonlooping,,1,0,0,0,0,0.25,no,no,,0,,no,,,,,,,,,yes,no,no,0,0,yes,no,,,,,no,no,no,yes,,,,,,,,,,,,,800,3000,,no,no,no,no,no,no,no,,,,
wpn_bal_knife_fire_npc,,loaded,wpn\melee\ballistic_knife\plr\shot\shot_00.wav,,,,,,,,BUS_FX,grp_weapon_3p,snp_wpn_3p,,0,0,85,85,300,750,1802,cosdelay,alloff,cosdelay,default,6,priority,1,reject,-80,80,90,91,0.25,0.8,no,3d,default,,nonlooping,,1,0,0,0,0,0.25,no,no,,0,,no,,,,,,,,,yes,no,no,0,0,yes,no,,,,,no,no,no,yes,,,,,,,,,,,,,800,3000,,no,no,no,no,no,no,no,,,,
wpn_bal_knife_fire_npc,,loaded,wpn\melee\ballistic_knife\plr\shot\shot_01.wav,,,,,,,,BUS_FX,grp_weapon_3p,snp_wpn_3p,,0,0,85,85,300,750,1802,cosdelay,alloff,cosdelay,default,6,priority,1,reject,-80,80,90,91,0.25,0.8,no,3d,default,,nonlooping,,1,0,0,0,0,0.25,no,no,,0,,no,,,,,,,,,yes,no,no,0,0,yes,no,,,,,no,no,no,yes,,,,,,,,,,,,,800,3000,,no,no,no,no,no,no,no,,,,
wpn_bal_knife_fire_npc,,loaded,wpn\melee\ballistic_knife\plr\shot\shot_02.wav,,,,,,,,BUS_FX,grp_weapon_3p,snp_wpn_3p,,0,0,85,85,300,750,1802,cosdelay,alloff,cosdelay,default,6,priority,1,reject,-80,80,90,91,0.25,0.8,no,3d,default,,nonlooping,,1,0,0,0,0,0.25,no,no,,0,,no,,,,,,,,,yes,no,no,0,0,yes,no,,,,,no,no,no,yes,,,,,,,,,,,,,800,3000,,no,no,no,no,no,no,no,,,,
wpn_bal_knife_fire_plr,,loaded,wpn\melee\ballistic_knife\plr\shot\shot_00.wav,,,,,,,,BUS_FX,grp_weapon,snp_wpn_1p,,65,0,96,97,0,10000,10000,allon,default,allon,default,8,priority,2,oldest,-80,80,90,91,0.25,1,no,2d,front,,nonlooping,,1,0,0,0,0,0.25,no,no,,0,,no,,,,,,,,,yes,no,no,0,0,yes,no,,,,,no,no,no,yes,,,,,,,,,,,,,800,3000,,no,no,no,no,no,no,no,,,,
wpn_bal_knife_fire_plr,,loaded,wpn\melee\ballistic_knife\plr\shot\shot_01.wav,,,,,,,,BUS_FX,grp_weapon,snp_wpn_1p,,65,0,96,97,0,10000,10000,allon,default,allon,default,8,priority,2,oldest,-80,80,90,91,0.25,1,no,2d,front,,nonlooping,,1,0,0,0,0,0.25,no,no,,0,,no,,,,,,,,,yes,no,no,0,0,yes,no,,,,,no,no,no,yes,,,,,,,,,,,,,800,3000,,no,no,no,no,no,no,no,,,,
wpn_bal_knife_fire_plr,,loaded,wpn\melee\ballistic_knife\plr\shot\shot_02.wav,,,,,,,,BUS_FX,grp_weapon,snp_wpn_1p,,65,0,96,97,0,10000,10000,allon,default,allon,default,8,priority,2,oldest,-80,80,90,91,0.25,1,no,2d,front,,nonlooping,,1,0,0,0,0,0.25,no,no,,0,,no,,,,,,,,,yes,no,no,0,0,yes,no,,,,,no,no,no,yes,,,,,,,,,,,,,800,3000,,no,no,no,no,no,no,no,,,,
wpn_bal_knife_fire_pap_npc,,loaded,wpn\pap\systemized\npc\wpn_pap_first.wav,,,,,wpn_bal_knife_fire_npc,,,BUS_FX,grp_weapon_3p,snp_wpn_3p,,60,0,80,80,1000,6000,6000,defaultmin,default,alloff,rcurve3,8,priority,3,oldest,0,0,40,90,0.25,0.8,no,3d,default,,nonlooping,,1,0,1500,12000,0,0.5,no,yes,,0,,no,water,over,,,,,,,yes,no,no,0,0,yes,no,,,,,no,no,no,yes,,,,,,,,,,,,,1500,6000,,no,no,no,no,no,no,no,,,,
wpn_bal_knife_fire_pap_plr,,loaded,wpn\pap\systemized\plr\wpn_pap_first.wav,,,,,wpn_bal_knife_fire_plr,,,BUS_FX,grp_weapon,snp_wpn_1p_shot,,65,0,84,84,0,10000,10000,allon,default,allon,default,8,priority,1,oldest,0,0,90,90,0.25,1,no,2d,front,,nonlooping,,1,0,0,0,0,0.25,no,yes,,0,,no,water,over,,,,,,,yes,no,no,0,0,yes,no,,,,,no,no,no,yes,,,,,,,,,,,,,800,3000,,no,no,no,no,no,no,no,,,,
wpn_melee_balistic_firstraise_npc,,loaded,wpn\melee\ballistic_knife\first_raise\ballistic_firstraise.wav,,,,,,,,BUS_HDRFX,grp_hdrfx,snp_wpn_3p,,10,0,87,87,250,700,900,allon,default,allon,default,4,priority,8,oldest,175,175,40,90,0.25,1,no,3d,default,,nonlooping,,1,0,50,150,90,0.25,no,yes,,0,,no,,,,,,,,,yes,no,no,0,0,yes,yes,,,,,no,no,no,yes,,,,,,,,,,,,,800,3000,,no,no,no,no,no,no,no,,,,
wpn_melee_balistic_firstraise_plr,,loaded,wpn\melee\ballistic_knife\first_raise\ballistic_firstraise.wav,,,,,,,,BUS_HDRFX,grp_hdrfx,snp_foley,wpn_melee_knife_plr,10,93,89,89,0,10000,10000,allon,default,allon,default,1,reject,8,oldest,175,175,90,90,0.25,1,no,2d,wpn_all,,nonlooping,,1,0,0,0,0,0.25,yes,yes,,0,,no,,,,,,,,,yes,no,no,0,0,yes,yes,,,,,no,no,no,yes,,,,,,,,,,,,,800,3000,,no,no,no,no,no,no,no,,,,
fly_bal_knife_load,,loaded,wpn\melee\ballistic_knife\foley\bal_knife_load.wav,,,,,,,,BUS_FX,grp_foley,snp_foley,,60,0,90,94,0,10000,10000,allon,default,allon,default,8,priority,8,oldest,-88,84,70,70,0.25,1,no,2d,front_mostly,,nonlooping,,1,0,0,0,0,0.25,no,yes,,0,,no,water,over,,,,,,,yes,no,no,0,0,yes,no,,,,,no,no,no,yes,,,,,,,,,,,,,800,3000,,no,no,no,no,no,no,no,,,,
fly_bal_knife_load_npc,,loaded,wpn\melee\ballistic_knife\foley\bal_knife_load.wav,,,,,,,,BUS_FX,grp_foley,snp_foley,,10,0,75,78,150,1000,1000,allon,default,allon,default,4,priority,8,oldest,-90,90,15,30,0.25,1,no,3d,default,,nonlooping,,1,0,50,500,75,0.25,no,yes,,0,,no,,,,,,,,,yes,no,no,0,0,yes,no,,,,,no,no,no,yes,,,,,,,,,,,,,800,3000,,no,no,no,no,no,no,no,,,,

8.(Optional) Go to "Call of Duty Black Ops III\zone_source\all\assetlist" and open core_common.csv(This fixes the origins pap camo)

   Comment out this line  weaponcamo,camo_t7_melee_ballistic_knife
        should look like  //weaponcamo,camo_t7_melee_ballistic_knife


9. Link and build.

10. Credit if used on your map.

\\\\\\\\\\\\\\\\\\\\\\NOTES\\\\\\\\\\\\\\\\\\\\\\

- If you want to use the script for you're own ballistic knife, all you have to know is that too add a new ballistic knife you have to use this line:
         
            zm_weapons::add_retrievable_knife_init_name("knife_ballistic");

  This is so that the game can create a watcher to know when to create the knifes on the floor and all that stuff.
  Also the knife model that is shown as the recoverable model is set in the script "_zm_weap_ballistic_knife.gsc" just look for "wpn_t7_loot_ballistic_knife_projectile" and replace it.

- While adding a bowie/sickle version of the ballistic knife like in BO1 is possible you're gonna have to make a custom model of the ballistic knife, replacing the normal knife with whichever you choose.
\\\\\\\\\\\\\\\\\\\\\\CREDITS\\\\\\\\\\\\\\\\\\\\\\
pmr360 - Tweaking the script so that it could work properly
Luna Ryuko - CoDMayaTools
Scobalula - Greyhound Developer/Maintainer/Research, CoDMayaTools PyCoD implementation code, GreyhoundPackageIndex, GameImageUtil 
Aidian Shafran - CoDCharacterTools, CoDMayaTools Original Developer
DTZxPorter - CoDCharacterTools, Greyhound Original Developer of the entire Wraith Project, Game Research
SE2Dev - CoDMayaTools PyCod Library
ThomasCat - GreyhoundPackageIndex 
Blakintosh - Greyhound MWR Material Support
Eric Maynard - Greyhound Help on BOCW from ModelGetter, ZM Hashes for BOCW Base
ID-Daemon - Greyhound Game Research
raptroes - GameImageUtil's sexy icon you all know you love
YuRaNnNzZZ - GameImageUtil
shiversoftdev - t7-source dump
Treyarch - CoD Black Ops 3/ BO3 Mod tools



