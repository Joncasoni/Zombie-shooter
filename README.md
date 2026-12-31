# Zombie-shooter

## Dead Signal • Relay Nine

Open project.godot in Godot 4.8 and press F5. Choose Solo or Host on this PC.
Each friend runs the same build on a separate computer, enters the host's reachable IP and chooses Join squad. Once everyone has loaded, the host presses F or D-pad up to begin. One playable host plus up to three guests. Leave the host running for the entire match.

This is direct ENet on UDP 24680. Start on the same LAN. Internet play needs an existing reachable network route to the host. There is no matchmaking, relay, password or host migration. Use with trusted friends. Online options leave the simulation running.

### Controls

| Action | Keyboard / mouse | Controller (Xbox labels) |
| --- | --- | --- |
| Move / look | WASD / mouse | Left / right stick |
| Sprint | Hold Shift | Hold left stick click |
| Fire / aim | Left / right mouse | RT / LT |
| Reload | R | X |
| Buy or revive | E | A |
| Swap pistol and secondary | Q | Y |
| Options | Esc | Start |

The options menu saves controller sensitivity, radial dead zone, invert Y and bumper firing locally. Enter the IP using a keyboard.

### First playtest

The two ground-floor halls are Dispatch and Turbine. Stores and Med Bay are small rooms behind them. Both staircases lead to Control, which overlooks the main floor. Watch the six red vents. Try splitting the team across floors, then retreat down the other staircase. Downed players can be revived up close or return at the next round.

Start with a Kestrel 9 and 500 points. A damaging shot earns 10 points once, even if several pellets hit. Each kill earns another 100 for the shooter. Surviving a round gives everyone 150. Reload from unlimited reserves.

Buy the Vesper 31 carbine in Dispatch for 650 or the Kiln 8 shotgun in Turbine for 800. Night Shift upstairs offers one random secondary per player per round. Check the gun and rarity before paying 950. It replaces the previous secondary. The starter pistol stays with you.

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
```

For the network test start these in four terminals within 18 seconds. Each should print RESULT true.

```sh
godot --headless --script tests/squad.gd -- --host
godot --headless --script tests/squad.gd -- --join 127.0.0.1 --shooter
godot --headless --script tests/squad.gd -- --join 127.0.0.1
godot --headless --script tests/squad.gd -- --join 127.0.0.1
```

This is a mechanics prototype. The title art, concrete texture and dispenser illustration are original AI-generated assets. Character and weapon models are procedural placeholders. No third-party game assets are included.
