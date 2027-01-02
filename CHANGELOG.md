# Unreleased

## Pass 32 · Weapon evolutions

- Added a final Workshop purchase for each Survival gun, with new Blender receiver kits, projectiles, HUD names and effects. Firing sounds are unchanged pending selection.
- Added a practice scene and solo and LAN regression tests. Host and guests should use the same revision.
- Recorded the proposed next map in MAP_02.md.

## Pass 31 · Mixed waves

- Spread Siphons and Wardens through selected regular survival rounds from round 6. Hunter-only breaks, Surge encounters, Needleback rushes, Oracle fights and Max Ammo timing are preserved.
- Added an F6 practice scene and solo and LAN tests for spawn order and variant health.

## Airlock fit revision

- Recessed both airlock collars into their bulkheads and added deck footings, scrubber mounts and braced lintels. Check the two oblique views with Left from the first route preview camera.

## Relay Nine pass 30

- Added a stratified caldera beyond the station, low drifting dust and clearer glazing with simulated ceiling reflections that follow the power grid.
- The F6 route preview now includes five more views of the planet, windows and exterior terrain.

## Relay Nine pass 29

- Added strapped rescue packs above the Garrison bunks, copper induction arches in Power Hall and ceramic pressure seals on both faces of each airlock. The strips follow station power.
- Open tests/preview_route.tscn with F6, cycle views with the arrow keys and toggle power with Space.

## Relay Nine pass 28

- Aliens plant their feet through turns, lean into direction changes and flex their knees under impacts. Neighboring spawns begin on different strides.
- Five additive poses from Blender emphasize existing melee windups, including the Needleback crouch before a sting. Damage timing, collision, paths and networking stay unchanged.
- Run tests/preview_balance.tscn with F6 for a staged mixed pursuit and Needleback rush. Run godot --headless --script tests/balance.gd for ankle drift, pivot, contact, hit and teleport checks.

## Relay Nine pass 27

- Pip-9 and Bandrunner now distinguish brushed metal, grippy rubber and worn ceramic or paint. The same finishes appear on the wall rack and the weapons carried by other players.
- Pressure doors have scuffed bevels, grime near the deck and fasteners, and alignment marks on the outer rails. The price, indicators and opening sequence remain live.
- Open tests/preview_service.tscn with F6. Left and Right select the two reloads, Bandrunner rack and pressure door. Space switches lighting.

## Relay Nine pass 26B

- Extended the lighting pilot to Long Range, Radar Ops, Garrison, Aegis Foundry, Workshop and Suit Bay. All 14 vent lights respond to station power. The six new banks use one shadow caster each.
- New Blender low-profile lamps beneath Long Range. Alien contact shading now works on both decks and stays clear of the sloped stairs.
- The F6 lighting preview now includes 10 camera angles. Use Left or Right to change view, Space to switch power and M to move the Hunters.

## Relay Nine pass 26

- Watch Floor and Power Hall use crossed overhead spotlights, soft shafts and contact shading under aliens. Six vents have recessed lamps. Emergency lighting keeps one cool bank on Watch Floor and leaves the Power Hall breaker in amber.
- Power Hall conduit bands are dimmer. Restoring power brings up the teal bank without changing the lever, spawn or combat logic.
- Open tests/preview_light.tscn with F6. Left and Right switch between Watch Floor, Power Hall and the vent. Space toggles power and M moves the Hunters.

## Relay Nine pass 25

- Five additional Blender falls react to bullet travel, grenade origin or melee direction. The host sends recent impact vectors to LAN guests.
- Bioluminescent traces cool and fade after landing. At most 20 traces and 12 nonblocking bodies remain at once.
- Use F6 on tests/preview_falls.tscn to compare two opposing volleys. See GRAPHICS_ROADMAP.md for the visual review and next passes.

## Relay Nine pass 24

- Vent fans and grilles retract during the final warning and rise again after a breach. Each of the five species has a Blender entrance that blends into pursuit and gives way to attacks or hit reactions.
- LAN guests pick up the entry at its current age. Spawn times, damage and collision shapes are unchanged.
- Run tests/preview_breaches.tscn with F6 for a half-speed loop. Left and Right select a species and Space replays it.

## Relay Nine pass 23

- New Blender field knife and survival plasma sword in first person and multiplayer. Use F6 on tests/preview_melee.tscn for a slow-motion preview.
- Survival and Gun Game apply linear falloff to each pellet from the firing position to the point of impact. Damage stays at the minimum past the second distance. Damage upgrades and headshots still multiply, with rounding at the end.

| Weapon | Full damage through | Minimum reached at | Minimum |
| --- | ---: | ---: | ---: |
| Pip-9 | 12 m | 24 m | 65% |
| Bandrunner | 15 m | 30 m | 60% |
| Hatchjaw | 6 m | 12 m | 30% |
| Chattercoil | 10 m | 20 m | 45% |
| Fartrace | 30 m | 60 m | 85% |
| Sunmaul | 8 m | 16 m | 40% |
| Gridhammer | 22 m | 44 m | 75% |
| Null Choir | 20 m | 40 m | 70% |

Longwatch, Starfall and Arcstring retain full direct damage. Starfall blast falloff and melee damage are unchanged.

## Relay Nine graphics pass 22

- Added six Blender muzzle profiles for eleven ranged weapons, curved projectile trails, impact sparks and local lighting. Aiming reduces the flash. Preview shots with F6 on tests/preview_discharge.tscn and the left and right arrow keys.

## Relay Nine graphics pass 21

- Added three power-responsive tracking dishes beyond the station and a band of stellar dust. Use F6 on tests/preview_uplink.tscn and F4 to switch viewpoints.

## Relay Nine graphics pass 20

- Power Hall now has a moving alternator and illuminated conduits. Six rooms have drifting dust and three additional rooms have overhead light shafts. Run tests/preview_grid.tscn with F6 to cycle the grid.

## Gun Game

- Longwatch, Starfall, Arcstring and Sundering follow Null Choir. The final sword deals 50 damage per swing and the regular knife deals 25. Survival keeps its original damage and vending pool.
- Spread starts and respawns across Relay Nine. Knife kills drop the victim one weapon without advancing the attacker. The scoreboard now separates kills from weapon progress.
- Added a free-for-all on Relay Nine with twelve weapon stages, three-second respawns, and a final scoreboard.
- Play against three bots on Easy, Medium, or Hard, or host a 2–4 player LAN match. All players need the same build.

## Relay Nine graphics pass 19

- Each alien has a distinct fall that blends from its last pose. The preview in tests/preview_falls.tscn alternates sides. Kill credit, collision removal and the 1.44-second cleanup window are unchanged.

## Relay Nine graphics pass 18

- All five aliens react to hits with distinct Blender poses and a brief glow in their own signal color. Hits blend into ongoing attacks. Use F6 on tests/preview_impacts.tscn for a slow-motion lineup.

## Relay Nine graphics pass 17

- Hunters rake across the body, Siphons lunge and Wardens slam with both arms. The new Blender animations follow the existing damage timing. Open tests/preview_strikes.tscn with F6 to compare them.

## Relay Nine graphics pass 15

- New multiplayer helmet, armor and pressure tanks. The helmet follows aim and lifts while crawling. The gun and hands pitch together. Open tests/preview_armor.tscn with F6 to preview solo.

## Cyber Grenades

- Night Shift now offers a two-charge grenade slot for 950 points. Max Ammo replenishes it for the squad. Added configurable throw controls, a vending hologram and a charge counter.

## Squad survival and movement

- Crawl while bleeding out, spectate a teammate after death, and cycle views with Switch weapon.
- Restored Alien Walk 4 with directional emphasis behind the listener. Early Hunters telegraph their first hit. Sprint speed and stamina regeneration increased.

## Relay Nine graphics pass 13

- Infinite Ammo has a luminous three-cell reactor, Plasma Sword has a forked edge, and the Max Ammo case displays cartridges. Segmented floor markers pulse in the final five seconds. Use F6 on `tests/preview_drops.tscn` to try all three.

## Relay Nine graphics pass 12

- Caged lamps flank the Power Hall breaker. Emergency lighting shifts to room colors when the grid comes online. Added light shafts at the tracker, breaker and shield station, sunrise shadows on the deck and in Suit Bay, and colored spill under pickups.

## Relay Nine graphics pass 11

- New double-sided armored doors, caged air returns and ceiling lights. A suspended tracker marks the Watch Floor, and overhead numbers identify four sector entrances. Existing collisions, power, breach timing and prices are unchanged.

## Relay Nine special encounters

- Added Needleback-only rounds at 10, 30, 50 and onward, plus one Eclipse Oracle with Hunters every twentieth round. The boss has a shootable eye and a sweeping beam.
- Added solo preview scenes for rounds 10 and 20. Preserved the full Blender concept catalog.

## Relay Nine graphics pass 9

- Rebuilt Hunters, Siphons and Wardens with articulated Blender models, new shell finishes, moving elbows and planted feet. Attack timing, collision capsules and round composition are unchanged.
- Added five boss and five runner studies to the offline Blender tools.

## Blender Bandrunner

- Rebuilt the Bandrunner in Blender with a protected optic, separate magazine and slide, and a textured finish. First person, wall rack and Night Shift use the same model. Weapon stats are unchanged.

## Relay Nine graphics pass 6

- Wall racks display the actual Bandrunner and Hatchjaw. Powered Night Shift projects each player's own offer in its rarity color. Aegis Foundry now has a segmented induction ring, capacitor stacks and an animated plasma field. Pricing, weapon balance and collisions are unchanged.

## End-of-run results

- Solo shows the round reached and kill total. Squad results show per-player kills, completed revives, downs and bleed-out deaths. Scores stay visible after other players leave.

## Relay Nine graphics pass 5 and squad survival

- Hunters, Siphons and Wardens have distinct silhouettes, jointed strides, attack poses, hit reactions and nonblocking collapses. Aliens immediately repath to the nearest standing player.
- Downed teammates lose their shields. Hold Interact for three seconds to rescue them before 45 seconds expire. Changing rounds does not cancel or reset bleeding. Players who bleed out return with a Pip-9 on the next surviving round.
- Health regenerates at 28 HP per second after 2.8 seconds without damage. Shield recharge is unchanged.
- All peers should use this build for the expanded multiplayer snapshots.

## Fixed weapon rarities

- Each gun has one rarity across wall purchases, Night Shift and both slots. Rarer models appear less often. Removed the random damage bonus and retained each model’s base stats.

## Power Hall breaker

- Face the handle and hold Interact to pull it down. Releasing early cancels the pull. The host synchronizes lever movement and grid power for the squad.

## Relay Nine graphics pass 4

- Added damaged Watch Floor glazing and hanging cables, vent colonies, Garrison bunk gear, Long Range radio equipment, a moving orbital display and Power Hall alternator lights linked to the breaker. These are visual details only.
## LAN friends

- Added device-local profiles, friend requests by code, online status, removal and copying a friend’s LAN address from the main and pause menus. No hosted service is required.

## Relay Nine pass 3.5 and Aegis Foundry

- Added Aegis Foundry beyond Garrison. Restore Power Hall to purchase a regenerating 50-point shield for 1,000 points.
- The squad pays 750 for its first door and 250 more for each subsequent door. Individual wall refills still rise by 100.
- Max Ammo now fills both slots for everyone on collection after the last kill every fifth round. Other kills can drop Infinite Ammo (2%) or the plasma sword (2%).
- Rebuilt all five vending-exclusive guns with moving parts, reloads and recoil. Updated plasma sword geometry and swing timing in both first and third person.
- Multiplayer peers need the same build for the new shield and refill state.

## Relay Nine graphics pass 3 and enemy drops

- Reworked Pip-9, Bandrunner and Hatchjaw models, sights, recoil, gloved grips and magazine changes. The Hatchjaw support hand follows the pump.
- Added a guaranteed squad ammo pickup every fifth round and a rare ten-second plasma sword. Pickups, timers and wall prices are synchronized by the host. All players need this version for multiplayer.
- Wall ammo starts at 250 points and costs 100 more after each successful refill per player. Both wall signs show your current price.

## Player damage audio

- Play the fourth human hit reaction at its recorded pitch and level, with quieter positional audio for teammates.

## Relay Nine graphics pass 2

- Rebuilt Hunter skull plates, jaws, claws and luminous ribs.
- Updated operator armor and helmet, articulated legs and travel-driven movement.
- Added directional sunset shafts on the Watch Floor and weathered station finishes.

## Relay Nine graphics pass 1

- Added support frames, cable runs, service channels, warm window light and cargo hardware on the Watch Floor.
- Added surface normals, updated shared gun finishes and rebuilt the Pip-9 sights and casing.
- Revised Hunter anatomy, squad armor and helmet shapes. Reuse Hunter geometry while keeping species colors independent.
- Release audio players during headless test teardown.

## Footsteps and ammo playtest

- Lowered local footsteps and landings by 12 dB, keeping the same samples and teammate volume.
- Restored the Watch Floor tracking display. Only matching weapon walls sell ammo.

## Loadout playtest

- Crossfade from Relay Pulse on the title screen to Night Drive in the map. Reserve Alien Garden for a future map.

- Added alien hit option 2 at −3 dB for confirmed hits by the local player.
- Switched to padded footstep 3, played one contact per stride at −3 dB.

- Night Shift now restocks immediately. Both weapon slots can be replaced.
- Added finite reserves, partial reloads, matching wall refills and a Watch Floor ammo terminal.
- Added editable keyboard, mouse and gamepad bindings plus a separate music slider.
- Added optional audio hooks for approved clips. Current shooting audio is unchanged.
- Changed multiplayer loadout snapshots and reliable input events. All peers need this build.

## Surge playtest

- Added crouch, sprint stamina, sliding and distinct weapon recoil.
- Added Siphons and Wardens every fifth round, slower Hunter scaling, and three-hit downs.
- Connected Night Shift and two wings’ lighting to a shared breaker. Added vent growths.
- Compressed multiplayer updates and added tests for movement, power and special rounds.

## Hunter playtest

- Renamed all eight weapons and linked the shop prompts and signs to the weapon catalog.
- Added jumping and an animated short-range cyber knife, with host-verified contact.
- Rebuilt the main menu, revised alien plating and movement, and added directional sound and reactive lighting.
- Controller A jumps, X interacts, B reloads and right stick click strikes.

## Planetary relay playtest

- Expanded the start into Watch Floor with four independently purchased military station wings.
- Added powered sliding bulkheads, synchronized repairs and 12 destructible vent seals.
- Added rotating radar scopes, planetary observation galleries, redesigned weapon and alien models, and moving plasma projectiles.
- Rebalanced round one around three pistol hits and one major solo purchase.

## Initial build

- Added Relay Nine, a two-level, five-room survival test map with solo and direct-IP co-op.
- Added host-run waves, headshots, revives, score, two wall buys and Night Shift vending.
- Added mouse, keyboard and configurable controller input with local settings.
- Added Godot headless gameplay and four-peer tests.
