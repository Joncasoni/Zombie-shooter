# Zombie-shooter

## Dead Signal • Relay Nine

Open project.godot in Godot 4.8 and press F5. Choose Deploy solo or Host squad.
Each friend runs the same build on a separate computer, chooses Join squad, enters the host's reachable IP and selects Connect. Once everyone has loaded, the host presses F or D-pad up to begin. One playable host plus up to three guests. Leave the host running for the entire match.

This is direct ENet on UDP 24680. Start on the same LAN. Internet play needs an existing reachable network route to the host. There is no matchmaking, relay, password or host migration. Use with trusted friends. Online options leave the simulation running.

### Controls

| Action | Keyboard / mouse | Controller (Xbox labels) |
| --- | --- | --- |
| Move / look | WASD / mouse | Left / right stick |
| Sprint | Hold Shift | Hold left stick click |
| Fire / aim | Left / right mouse | RT / LT |
| Jump | Space | A |
| Cyber knife | V or middle click | Right stick click |
| Reload | R | B |
| Buy, unlock or revive | E | X |
| Patch a vent | Hold E | Hold X |
| Swap pistol and secondary | Q | Y |
| Options | Esc | Start |

The options menu saves sound level, controller sensitivity, radial dead zone, invert Y and bumper firing locally. Enter the IP using a keyboard.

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

A remote military watch station tracks ships and relays signals between planets. Everyone starts in the Watch Floor, a 24 × 12 m hall. Approach any split bulkhead and spend 750 points to open it for the whole squad. The four wings are independent. All purchases and damage are resolved by the host.

| Wing | Footprint | Landmark |
| --- | --- | --- |
| Long Range | 24 × 16 m | Server racks, two stairs and the Night Shift dispenser upstairs |
| Radar Ops | 20 × 16 m | Tracking scope, observation window and Hatchjaw shotgun for 800 |
| Garrison | 20 × 16 m | Bunk stacks and a central supply aisle |
| Power Hall | 24 × 16 m | Four illuminated power columns |

Only unlocked sectors spawn attackers. The station has 12 air returns. Red strobes warn that a breach is underway. Once the attacker gets out, hold interact nearby to restore up to three panels. Each panel slows the next breach by 0.62 s. The first six panels per player per round award 10 points each. Further repairs still delay enemies.

The Pip-9 starts with 12 shots and unlimited reloads. Plasma bolts travel at 48 m/s with swept collision checks. First-round enemies have 120 HP and the pistol deals 42 per hit, including headshots in the first round. The pistol gets its headshot multiplier back from round two.

Start at zero points. A damaging shot gives 10 points once, even if multiple pellets hit. The shooter receives 100 more on a kill. Six three-hit kills earn 780 solo, enough for a 750-point door or the Bandrunner wall buy in Watch Floor for 650. The first clear brings every player's cumulative earnings to at least 750 to account for shared kills, counting points already spent. Later clears award 150. Revive downed teammates up close or wait until the next round.

Night Shift upstairs offers one random secondary per player per round. Check the gun and rarity before paying 950. It replaces the previous secondary. The starter pistol stays with you.

| Tier | Chance | Damage multiplier |
| --- | ---: | ---: |
| Common | 40% | 1.0 |
| Uncommon | 30% | 1.2 |
| Rare | 18% | 1.4 |
| Epic | 9% | 1.6 |
| Legendary | 3% | 1.8 |

### Checks

Import the project once before running tests. Run from the project root.

```sh
godot --headless --editor --quit
godot --headless --script tests/mechanics.gd
godot --headless --script tests/opening.gd
godot --headless --script tests/actions.gd
```

For the network test start these in four terminals within 18 seconds. Each should print RESULT true.

```sh
godot --headless --script tests/squad.gd -- --host
godot --headless --script tests/squad.gd -- --join 127.0.0.1 --shooter
godot --headless --script tests/squad.gd -- --join 127.0.0.1
godot --headless --script tests/squad.gd -- --join 127.0.0.1
```

This is a mechanics prototype. The title art, planetary view, material textures and dispenser illustration are original AI-generated assets. The characters, weapons and knife use procedural 3D models. The six sound effects are original generated clips, spatialized in Godot. No third-party game assets are included.
