# zm_batcave

Small survival test map. Three zones, one loop, no Easter egg. The first playable version is a grey box. Rock, water, and bats come after a round-5 train feels good.

Scripts in this folder match the Mod Tools install on this machine (`zm_usermap`, zone manager, debris, power, mystery box, perks, Pack-a-Punch). Copy them only after the launcher has created the level.

## Fantasy

A sealed inlet under the Batcave. Players land on a wet quay, buy into the main cavern, and climb a gantry that drops back onto the floor. The Batcomputer is the power switch. Flipping it sinks a false rock wall and wakes the Pack-a-Punch in the armory behind it.

Stock machines and weapons only. No custom perk, no bats, no scripted set pieces in this pass.

## Zones

```
  [catwalk_zone]  gantries, +160 units
        |  drop (one-way jump, no door)
        |  buy 1250 at the stair
  [hub_zone]  cavern floor + armory nook
        ^
        |  buy 750
  [start_zone]  the quay
```

| Zone | targetname | What it is | Opens when |
| --- | --- | --- | --- |
| The Quay | `start_zone` | Spawn. About 512 x 384, ceiling 192. | Map start |
| The Cavern | `hub_zone` | Train loop. About 1024 x 1024, ceiling 384. The armory nook is inside this volume. | Debris `enter_hub`, 750 |
| The Gantries | `catwalk_zone` | 128-wide U along three walls, floor 160 above the cavern. | Debris `enter_catwalk`, 1250 |

Keep the outer 128 units of the cavern floor empty. That ring is the train. Columns and the waterfall sit inside it, at least 128 off the wall. The waterfall collision is a narrow pillar, not a wall across the lap.

The armory is a 192 x 160 pocket off one cavern wall, still inside `hub_zone`. No zombie risers in that pocket. A `script_brushmodel` named `pap_secret_wall` fills the doorway and sinks through the floor when power turns on.

Build the gantry exactly 160 units above the cavern floor and place `_prefabs/library/traverse/t7_zm_jump_down_160_one_way.map` on the drop. Players buy the stair, run the U, and drop back into the train. Zombies do not need to take the jump. They spawn from risers on whichever floor the players are on.

Dog rounds are off in the script until the navmesh is trustworthy.

## What goes where

Prices are the stock Mod Tools values.

**Quay (`start_zone`)**

- 4 player spawns
- 3 barricade windows, each with a zombie pit behind the boards
- 4 risers in those pits
- Shotgun wall buy, `spawnable_weapon_shotgun_pump` (750)
- Quick Revive, `vending_revive_struct` (500 solo, 1500 co-op, works before power in solo)
- Mystery box start, noteworthy `start_chest` (950)
- Debris to the cavern, 750, flag `enter_hub`

**Cavern (`hub_zone`)**

- 6 risers around the perimeter, none in the train ring, none in the armory
- 2 barricade windows
- SMG wall buy, `spawnable_weapon_smg_standard` (1250)
- Rifle wall buy, `spawnable_weapon_ar_standard` (1400)
- Juggernog, `vending_juggernaut_struct` (2500, needs power)
- Double Tap, `vending_doubletap_struct` (2000, needs power)
- Mystery box location 2, noteworthy `chest_2` (950). The box migrates here after a teddy.
- Power switch, `power_switch`. Leave `script_int` unset so it sets the global `power_on` flag.
- Secret wall and Pack-a-Punch, `vending_weapon_upgrade_spawnable` (5000, wakes up with power)
- Debris to the gantry, 1250, flag `enter_catwalk`

**Gantries (`catwalk_zone`)**

- 4 risers
- 2 barricade windows
- Stamin-Up, `vending_marathon_struct` (2000, needs power)
- Bowie, `spawnable_weapon_bowie` (3000)
- The 160-unit one-way drop back to the cavern

Prefab root in Radiant is `map_source`. Everything above except the jump and the mystery-box pair lives in `_prefabs/zm/zm_core/`.

## Radiant entities

These KVPs are what the stock scripts search for. Names have to match exactly.

**Zone volume.** Draw a brush around the playable space, including headroom and the zombie pits. Convert it to `info_volume`. It must not stay a world brush.

- `targetname`: `start_zone`, `hub_zone`, or `catwalk_zone`
- `target`: `start_zone_spawns`, `hub_zone_spawns`, or `catwalk_zone_spawns`

One volume per zone. Do not overlap them. Leave the doorway itself in the gap between volumes. The debris flag is what connects them.

**Risers.** `script_struct`, inside the volume, several feet apart.

- `targetname`: the volume's `target` (`start_zone_spawns`, and so on)
- `script_noteworthy`: `riser_location`

**Player spawns.** Four `script_struct` on the quay, plus four `info_player_start` in the same spots.

- `targetname`: `player_respawn_point`
- `script_noteworthy`: `start_zone`

All four stay in the quay so a downed player never appears in a crowd. Do not set `script_string`.

**Zombie actors.** Two `actor_spawner_zm_factory_zombie` in a closet the player cannot reach. These are the pool. Risers are where zombies appear.

- `script_noteworthy`: `zombie_spawner`
- `count`: `9999`
- `script_forcespawn`: `1`

**Windows.** Place `_prefabs/zm/zm_core/barricade_reciever_wood.map` in a hole. Behind the boards, inside the same zone volume, leave a pit about 64 deep with a floor the zombie can stand on. Then set:

- the `exterior_goal` struct, `script_noteworthy`: `start_zone_barriers`, `hub_zone_barriers`, or `catwalk_zone_barriers`
- the zbarrier, `script_string`: `start_zone`, `hub_zone`, or `catwalk_zone`

The noteworthy is the zone name plus `_barriers`. Windows without it stay active in zones the player has not opened.

**Debris buys.** `trigger_use` in the doorway, and a `script_brushmodel` clip sealing it.

Trigger:

- `targetname`: `zombie_debris`
- `zombie_cost`: `750` or `1250`
- `script_flag`: `enter_hub` or `enter_catwalk`
- `target`: `hub_debris` or `catwalk_debris`

Clip brush (the trigger's target):

- `classname`: `script_brushmodel`
- `targetname`: `hub_debris` or `catwalk_debris`
- `script_noteworthy`: `clip`

**Mystery box.** Do not insert the whole Der Riese box prefab into the map. Open `_prefabs/zm/zm_giant/script/zm_giant_magicboxes.map`, copy one struct/zbarrier pair, paste into `zm_batcave`, and move the pair together.

Start box, on the quay:

- struct `targetname` `treasure_chest_use`, `script_noteworthy` `start_chest`, `zombie_cost` `950`
- zbarrier `script_noteworthy` `start_chest_zbarrier`, same origin and angles as the struct

Second box, in the cavern:

- struct `script_noteworthy` `chest_2`
- zbarrier `script_noteworthy` `chest_2_zbarrier`

The zbarrier noteworthy is the struct noteworthy plus `_zbarrier`. The box always starts on `start_chest`.

**Secret wall.** `script_brushmodel` filling the armory doorway, floor to header.

- `targetname`: `pap_secret_wall`

Optional rock `script_model`s can share that targetname. On power, the script moves every one of them down 256 units, then connects paths. If the slab is taller than 256, change `PAP_WALL_DROP` in `zm_batcave.gsc`. World brushes cannot move. The floor underneath can be a normal world brush. The slab sinks through it.

**Power and machines.** Insert the prefabs and leave their stock KVPs alone. The power switch prefab is already `use_elec_switch`. Perk prefabs are already `zm_perk_machine` with the right `script_noteworthy`. Pack-a-Punch is already `zm_pack_a_punch`.

## First Radiant session

Only the quay. Stop when round 1 is survivable.

1. Launcher, File, New, ZM Mod Level. Name it `zm_batcave`.
2. Copy `scripts/zm/zm_batcave.gsc` and `zm_batcave.csc` from this folder onto the generated files in `usermaps/zm_batcave/scripts/zm/`.
3. In `usermaps/zm_batcave/zone_source/zm_batcave.zone`, confirm these lines exist. Add them if the stub does not have them:

```
scriptparsetree,scripts/zm/zm_batcave.gsc
scriptparsetree,scripts/zm/zm_batcave.csc
```

4. Seal a 512 x 384 x 192 room. Caulk on every outer face. A visible texture on the inside. No leak.
5. Four `info_player_start` and four `player_respawn_point` structs (`script_noteworthy` `start_zone`).
6. One `info_volume`, `targetname` `start_zone`, `target` `start_zone_spawns`.
7. Two `actor_spawner_zm_factory_zombie` with `script_noteworthy` `zombie_spawner`.
8. Three windows with pits, plus four `riser_location` structs targeted by the volume.
9. Compile, Link, Run. Lighting can wait.

Round 1 zombies should come through the windows, and you should be able to walk the whole quay. If the map is black, run Light once, or place a couple of lights and compile again.

Do not place the hub, the door, perks, or the box until that test passes.

## After the quay works

1. Greybox the cavern and the gantry. Seal the new hull. Add volumes, risers, windows, and both debris buys. Confirm each buy removes the clip and that zombies spawn in the new zone only after the buy.
2. Add the four wall buys, four perk machines, both box pairs, the power switch, and the Pack-a-Punch prefab.
3. Add `pap_secret_wall`. Flip the switch. The slab sinks, the bold line "The armory is open." appears, and Pack-a-Punch turns on.
4. Place the 160 drop. Run the loop: quay, cavern, stair, gantry, drop, cavern.
5. Art pass only after that loop survives to round 5. Rock walls, wet floor, a waterfall pillar, consoles around the power switch, then bats.

## Known limits of this pass

- No custom models. The Batcomputer is the stock power-switch prefab until a later art pass.
- Perks other than solo Quick Revive stay dark until power.
- The secret wall is a vertical slide, not a rotating door. Rotation can replace `MoveZ` later without any Radiant change other than the brush shape.
- Dog rounds stay disabled in `main()` until you set `level.dog_rounds_allowed = 1` before `zm_usermap::main()`.
