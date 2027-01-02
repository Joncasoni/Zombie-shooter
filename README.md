# Zombie-shooter

## Dead Signal • Relay Nine

### Gun Game

Choose **Gun Game** and select Easy, Medium, or Hard for a solo match against three bots. For a human free-for-all, choose **Host LAN**. Friends on the same build use **Join squad or Gun Game** and the host IP. With 2–4 players connected, the host presses F or D-pad up.

Everyone starts with a Pip-9. Each gun kill gives you the next weapon. After Null Choir, clear the four stages below. Finish with a sword kill to win. Regular knives deal 25 damage. A knife kill counts on the scoreboard and knocks the victim back one weapon, down to the Pip-9. The attacker keeps their current gun. Respawns take three seconds and favor the point farthest from the nearest living opponent. Reload as usual with unlimited reserve ammo. All doors start open and everyone has pressure access. There are no aliens, pickups, or purchases.

| Stage | Weapon | How it plays |
| --- | --- | --- |
| 9 | Longwatch sniper rifle | Zoom in for a precise shot. Three shots per magazine. |
| 10 | Starfall plasma cannon | Lead moving targets with a slow orb. It bursts on impact and takes 3.2 seconds to reload. Cover blocks splash damage. |
| 11 | Arcstring plasma bow | Aim higher at long range to compensate for arrow drop. The next arrow draws automatically. |
| 12 | Sundering plasma sword | Use Fire or Melee. Two 50-damage hits defeat a full-health player. |

### LAN friends

On the same private Wi-Fi or wired network, open **LAN friends** from the main or pause menu. Choose a callsign and the network adapter used to reach your roommates. Copy your code and share it privately. The other player pastes it into **Add friend**, then you accept their request. Keep both games open. Use **Copy IP** for an online friend who chose **Host squad**, then paste into **Join squad**.

The profile, identity key and contacts live on this computer in user://lan_profile.cfg. Signing out stops presence. There is no central account, public matchmaking or automatic squad invite. Friend codes include a private IPv4 address, display name and device identifier. This is for trusted home LANs only. Use UDP 24681 for the friends list and UDP 24680 for the game on the private network. Guest networks with client isolation can prevent discovery. If the address changes, select the new address and share the updated code again. Keep the profile file private.


Open project.godot in Godot 4.8 and press F5. Choose Deploy solo or Host squad.
Each friend runs the same build on a separate computer, chooses Join squad, enters the host's reachable IP and selects Connect. Once everyone has loaded, the host presses F or D-pad up to begin. One playable host plus up to three guests. Leave the host running for the entire match.

This is direct ENet on UDP 24680. Start on the same LAN. Internet play needs an existing reachable network route to the host. There is no matchmaking, relay, password or host migration. Use with trusted friends. Online options leave the simulation running.

### Controls

| Action | Keyboard / mouse | Controller (Xbox labels) |
| --- | --- | --- |
| Move / look | WASD / mouse | Left / right stick |
| Sprint | Hold Shift | Hold left stick click |
| Crouch or slide from sprint | Hold C or Ctrl | Hold LB (LT with bumper firing) |
| Fire / aim | Left / right mouse | RT / LT |
| Jump | Space | A |
| Throw Cyber Grenade | G | D-pad right |
| Cyber knife | V or middle click | Right stick click |
| Reload | R | B |
| Buy, unlock or revive | E | X |
| Patch a vent | Hold E | Hold X |
| Switch weapon slots | Q | Y |
| Options | Esc | Start |

Open Controls & settings → Edit bindings to reassign keyboard, mouse or controller inputs. Choosing an occupied input swaps its two actions. Esc or Start cancels capture. Analog movement and look remain on the sticks. The game saves bindings, master and music volume, controller sensitivity, radial dead zone, invert Y and the trigger/bumper swap locally. Enter the IP using a keyboard.

### Surge playtest

Use this version on every computer. The network format has changed.

Sprint lasts four seconds at 6.35 m/s. Crouch during a grounded sprint to spend 0.6 seconds of stamina on a slide. Hold crouch to finish low. Stamina recovers at 1.32 seconds per second after 0.85 seconds off sprint. Three quick hits down a healthy player. After 2.8 seconds without a hit, health recovers at 28 HP per second. Another hit restarts the delay.

Every fifth round is a special encounter. Cyan Siphons drain stamina on contact. Magenta Wardens accelerate ordinary Hunters within five metres and line of sight by 30%. Solo introduces the Siphon on round 5. Every round adds 9 base HP and 0.12 m/s to Hunters until speed caps at 4.55 m/s. There is no final round.

Between special rounds, the host replaces a few Hunters with other species. A Siphon arrives midway through rounds 6 and 9, and a Warden arrives midway through round 8. Rounds 1–4 and later rounds ending in 1 or 7 are Hunter-only. From round 12, mixed rounds spread two variants through the wave, plus one for squads of three or four. The count rises by one every ten rounds up to five. A sealed vent delays an emergence without skipping a variant.

For solo practice open tests/preview_mixed.tscn, choose Start Round on the root in the Inspector and press F6. Round 6 is the default. From round 2 onward this practice scene starts with the Bandrunner, pistol and 1,850 points. Normal matches still start on round 1.

On rounds 10, 30, 50 and every 20 rounds thereafter, only Needlebacks emerge. Sidestep during the half-second tail windup. On rounds 20, 40, 60 and every 20 rounds thereafter, one Eclipse Oracle leads regular Hunters. Shoot its central eye and duck or take cover during the sweep. The final kill on either encounter still awards Max Ammo.

For solo encounter testing in Godot, open `tests/round_10.tscn` or `tests/round_20.tscn` and press F6. These previews begin with a Bandrunner, shield, 10,000 points, power and open doors. F5 starts the normal game.

The breaker at the far wall of Power Hall restores lighting there and in Long Range and enables Night Shift and the Aegis Foundry shield dispenser for the squad. Use E or X. Wall buys and doors work even when the grid is offline.

### Combat

Jump from solid ground. Tap melee to interrupt a reload and slash once. The host checks for the closest enemy within 1.65 m in the forward arc at the moment of contact. A 120-damage strike kills a fresh first-round enemy, uses no ammo and gives 10 points for a hit plus 100 for a kill.

| Weapon | Role |
| --- | --- |
| Pip-9 | Starting plasma pistol |
| Bandrunner | Carbine |
| Hatchjaw | Pump shotgun |
| Chattercoil | Rapid-fire SMG |
| Fartrace | Marksman rifle |
| Sunmaul | Heavy scattergun |
| Gridhammer | Support gun |
| Null Choir | High-energy rifle |

### Relay Nine playtest

A remote military watch station tracks ships and relays signals between planets. Everyone starts in the Watch Floor, a 24 × 12 m hall. Each unlocked bulkhead raises the next price for the whole squad. The seven doors cost 750, 1,000, 1,250, 1,500, 1,750, 2,000 and 2,250 points in purchase order. The four initial wings open from Watch Floor. Aegis Foundry only opens from Garrison. All purchases and damage are resolved by the host.

| Wing | Footprint | Landmark |
| --- | --- | --- |
| Long Range | 24 × 16 m | Server racks, two stairs and the Night Shift dispenser upstairs |
| Radar Ops | 20 × 16 m | Tracking scope, observation window and Hatchjaw shotgun for 800 |
| Garrison | 20 × 16 m | Bunk stacks and a central supply aisle |
| Power Hall | 24 × 16 m | Four illuminated power columns |
| Aegis Foundry | 20 × 16 m | Shield emitter, paired induction columns and two air returns |
| Workshop | 20 × 12 m | Weapon bench and a pressure suit locker beyond Radar Ops |
| Suit Bay | 16 × 12 m | Observation glass and a second locker beyond Power Hall |
| Sunrise Deck | 24 × 14 m with one recessed corner | Outdoor passage between both airlocks |

Each player can take a free suit from either locker. The suit lasts through death for the rest of the run. The deck has no oxygen timer. Open both connecting doors to finish the loop. The original wing on the other side must be unlocked from Watch Floor before you can buy its connecting door.

Use the Workshop bench with a gun equipped to install one random improvement for 2,500, then 3,500, then 4,500 points per gun. Each copy can gain three different effects from damage, fire rate, reload speed, magazine size and reserve capacity. Revives preserve upgrades. Replacing a weapon or bleeding out removes its upgrades.

At three mods the bench offers a fixed evolution for another 7,500 points (18,000 total). Each gun keeps all three mods. Evolutions are exclusive to Survival. Use the same build on every LAN machine.

| Gun | Evolution | Effect |
| --- | --- | --- |
| Pip-9 | Supernova | 45 splash damage within 2 m, including wall impacts |
| Bandrunner | Arc Runner | Jumps to three more targets within 4 m per hop for 32, 22 and 14 damage |
| Hatchjaw | Hellfire | 22 damage every half second for 3 seconds. Additional pellets refresh the burn |
| Chattercoil | Overdrive | Sustained fire ramps up to 35% faster after ten shots |
| Fartrace | Railbreaker | Pierces up to four aliens, with distance falloff per target |
| Sunmaul | Solar Collapse | Kills explode for 180 damage within 3 m. Explosion kills continue the chain |
| Gridhammer | Thunder Siege | Every 15th shot delivers 95 damage and a 1.2-second stun within 4 m |
| Null Choir | Event Horizon | Every 25th shot pulls aliens within 5 m for 2 seconds, then deals 400 damage |

The Oracle resists stuns and pulls. Secondary effects respect walls. Charge belongs to each individual copy, even across weapon swaps and reloads.

**Practice** — Open `tests/preview_evolutions.tscn` in Godot and press F6. Number keys 1–8 equip the guns in table order. Swap between the evolution and its ordinary counterpart with identical mods. This scene starts on round 12 with doors open and a pressure suit.

Restore the grid in Power Hall, enter Garrison and head through its north door to Aegis Foundry. The shield station beneath the suspended ring charges 1,000 points per shield. It supplies 50 points of protection before health takes damage. After four seconds without a hit it restores 10 shield points per second. Going down removes the emitter immediately. Buy it again after a rescue or respawn.

Only unlocked sectors spawn attackers. The station has 14 air returns. Red strobes warn that a breach is underway. Once the attacker gets out, hold interact nearby to restore up to three panels. Each panel slows the next breach by 0.62 s. The first six panels per player per round award 10 points each. Further repairs still delay enemies.

The Pip-9 starts with 12 shots loaded and 60 in reserve. Plasma bolts travel at 48 m/s with swept collision checks. First-round enemies have 120 HP and the pistol deals 42 per hit, including headshots in the first round. The pistol gets its headshot multiplier back from round two.

Start at zero points. A damaging shot gives 10 points once, even if multiple pellets hit. The shooter receives 100 more on a kill. Six three-hit kills earn 780 solo, enough for a 750-point door or the Bandrunner wall buy in Watch Floor for 650. The first clear brings every player's cumulative earnings to at least 750 to account for shared kills, counting points already spent. Later clears award 150.

### End-of-run results

Solo displays the round reached and kills. Squad results include total kills and one row per player, with your row highlighted. A down counts when you fall, a death when you bleed out, and a revive when you complete a rescue. The final squad wipe does not turn unexpired downs into deaths. Signed-in LAN callsigns are shared with the squad for the report. Players without a profile have numbered labels or Host. Return to the main menu when ready.

### Squad survival

Use normal movement and look controls to crawl at 1.05 m/s while down. You cannot fire, sprint, jump or interact. After bleeding out, watch a standing teammate in first person. Switch weapon (Q or Y by default) cycles through surviving teammates.

When a teammate goes down, their 45-second bleed timer continues during round changes and intermissions. Stay within 2.2 metres with a clear path and hold Interact (E or X by default) for three uninterrupted seconds. Timely revives restore 75 HP and preserve both guns and ammunition. Multiple rescuers cannot accelerate the timer.

Bleeding out removes purchased weapons. If a teammate clears the current round, the fallen player returns at the Watch Floor with a loaded Pip-9, 60 reserve rounds and an empty second slot. Points and kills carry over. If nobody remains standing, the run ends. Solo runs still end at zero HP.

Each alien pursues the nearest standing player. Moving closer can draw an alien away from a squadmate without resetting its attack cooldown. Hunters wind up for 0.55, 0.46 and 0.38 seconds on rounds one through three. The knife makes contact after 0.192 seconds. From round four the first hit is immediate. Alien footsteps are louder behind the listener. Hunters rake, Siphons lunge and Wardens strike with both arms. Their brief collapse animations cannot block shots or delay the next round.

Night Shift upstairs offers unlimited purchases at 950 points each while powered. Purchases refresh the offer. Each model always has the same rarity and stats, including when bought from a wall. The first gun purchase fills slot two. After that, the equipped gun is replaced, including the pistol if selected. The other slot keeps its magazine, reserve and rarity. Switch before buying to protect a favorite.

Cyber Grenades appear on 12% of Night Shift rolls until purchased. Spend 950 points for a dedicated two-charge slot. The slot and remaining charges persist through downs, deaths and round changes for the rest of the run. Max Ammo restores both charges for each owner. Infinite Ammo applies to guns only.

Press G or D-pad right to throw in an arc. Impact or a 1.35-second fuse releases a pulse that hits aliens within 4.5 metres, with damage falling from 440 to 100. Solid cover blocks it. Teammates and the thrower are safe. For a guaranteed test offer open tests/preview_cyber.tscn with F6.

Each reload transfers only the available rounds needed to fill the magazine. Switching or using the knife cancels a reload without spending extra rounds. Clearing a round does not replenish reserves.

A wall slot sells reserve ammo when you carry its gun in either slot, including a rarer vending version. Your first refill costs 250 points. Each successful refill raises your next price by 100 at both walls for the rest of the match. Each teammate has their own price. If you carry two copies, the equipped one gets the ammo. The Pip-9 and weapons without matching wall slots have no purchasable reserve refills. Full reserves cost nothing. Reload after refilling an empty gun.

### Enemy drops

Walk within 1.3 metres of a pickup to collect it. Unclaimed drops disappear after 25 seconds.

- **Max Ammo** drops from the final alien of rounds 5, 10, 15 and every fifth round thereafter. Collect the amber case to fill every equipped and holstered magazine and reserve for the squad. This includes the starter and vending guns. Wall prices stay unchanged.
- **Infinite ammo** has a 2% chance on each other kill. Anyone can collect it for the whole squad. For 30 seconds all guns fire without reloading or consuming ammunition, even if completely empty. An independent Max Ammo refill during this effect is kept.
- **Plasma sword** has a 2% chance on each other kill. It temporarily replaces the collector’s gun for 10 seconds. Hold fire or tap melee to swing. Each sweep deals 900 damage to each exposed alien in a forward arc within 3.15 metres. Your gun returns automatically when the timer runs out. Going down ends the sword early.


### Night Shift rarity

Rarity determines how often a model appears. All shots use the gun's base damage. The odds below apply at the start of each round. After a purchase, the next draw excludes the purchased model and redistributes its chance in proportion to the remaining weights.

| Gun | Rarity | Full pool chance | Magazine | Reserve |
| --- | --- | ---: | ---: | ---: |
| Pip-9 | Common | Starter only | 12 | 60 |
| Bandrunner | Common | 30% | 32 | 160 |
| Hatchjaw | Uncommon | 18% | 8 | 32 |
| Chattercoil | Uncommon | 18% | 42 | 210 |
| Fartrace | Rare | 13% | 14 | 42 |
| Sunmaul | Epic | 9% | 12 | 24 |
| Gridhammer | Epic | 9% | 72 | 216 |
| Null Choir | Legendary | 3% | 40 | 120 |

### Checks

Import the project once before running tests. Run from the project root.

```sh
godot --headless --editor --quit
godot --headless --script tests/mechanics.gd
godot --headless --script tests/revive.gd
godot --headless --script tests/survival.gd
godot --headless --script tests/opening.gd
godot --headless --script tests/actions.gd
godot --headless --script tests/surge.gd
godot --headless --script tests/mixed_waves.gd
godot --headless --script tests/loadout.gd
godot --headless --script tests/ammo.gd
godot --headless --script tests/drops.gd
godot --headless --script tests/foundry.gd
godot --headless --script tests/friends.gd
godot --headless --script tests/hands.gd
godot --headless --script tests/music.gd
godot --headless --script tests/controls.gd
```

For the network test start these in four terminals within 18 seconds. Each should print RESULT true.

```sh
godot --headless --script tests/squad.gd -- --host
godot --headless --script tests/squad.gd -- --join 127.0.0.1 --shooter
godot --headless --script tests/squad.gd -- --join 127.0.0.1
godot --headless --script tests/squad.gd -- --join 127.0.0.1
```

This is a mechanics prototype. The title art, planetary view, material textures and dispenser illustration are original AI-generated assets. The characters, weapons and knife use procedural 3D models. The sound effects are original generated clips, spatialized in Godot. No third-party game assets are included.


### Audio review

Present five prototypes for each new sound or music cue before putting a selection into gameplay. Preserve the current shooting sounds. Your own footsteps use prototype 3 at −15 dB. Teammates’ footsteps remain at −3 dB. The Music slider defaults to 25%. It adjusts the score independently of effects.

- Track 1, Relay Pulse, loops on the main screen and while connecting.
- Track 3, Night Drive, plays inside Relay Nine, including squad staging and pause. Entering or leaving the map crossfades the tracks over 1.25 seconds.
- Track 4, Alien Garden, is reserved for a future map. The copy in `audio/future/alien_garden.ogg` is excluded from Godot import by `.gdignore`. The original WAV remains in the audition archive.


### Surface art

The deck uses [Metal Plate by Poly Haven](https://polyhaven.com/a/metal_plate) under CC0. Editable Blender sources live in `tools/blender`. To regenerate an asset from the project root, run `blender -b --factory-startup --python-exit-code 1 -P tools/blender/forge.py -- bench` with the desired asset name. Reimport in Godot before testing.
