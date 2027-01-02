# Relay Nine art direction

January 2027 · Alien movement

The test scene in tests/preview_falls.tscn puts the five species under one set of lights. This is useful for silhouette and movement checks. A staged lineup cannot tell us whether a player can read a full wave. Repeat the comparison during combat before signing off on lighting.

## Reference review

- [Dead Space corridor](https://www.windowscentral.com/report-dead-space-remake-launch-early-2023) — The brightest patch is deeper in the corridor. It draws the eye through the doorway and picks out the silhouette in front of it. On our Watch Floor, both edges of the room, the vent, weapon and alien trim compete for attention. Start by shaping the light behind approaching enemies.
- [Returnal combat](https://www.shacknews.com/article/122200/returnal-combat-trailer-shows-off-gunplay-melee-and-squirmy-wormy-foes-to-slay) — Bright attacks cross broad areas of subdued color. Our Oracle eye and Siphon horns read well, but a Hunter’s forearms can vanish against a dark vent. Separate attack motion from decorative light and test without color.
- [Black Ops III Zombies, Shadows of Evil](https://www.resetera.com/threads/i-really-want-a-full-game-with-a-setting-similar-to-the-city-in-the-black-ops-3-zombies-map-shadows-of-evil-screenshots-warning.868062/) — Use the first-person street views to judge how landmarks and differently lit routes support navigation. Our numbered doors work at a standstill. Give each route a distinct shape visible during a sprint.

These are visual references for original work. Keep Relay Nine's extraterrestrial anatomy, equipment and compact route layout.

## Passes

| Pass | Work | How to judge it |
| --- | --- | --- |
| 25 · Approved | Directional deaths, five additional Blender clips and short-lived residue | Fire from opposite sides. Bodies should react differently, stop blocking immediately and leave the floor clear of lasting clutter. |
| 26 · Approved | Relight the Watch Floor and Power Hall as a pilot. Group the lights, reduce competing trim, add contact shading near feet and vents. | Compare identical views before and after with power on and off. Track a Hunter's hands at 5 and 12 meters. Verify that an unpowered exit is still legible. |
| 26B · Approved | Extend the approved lighting to six wings and the upper gallery. | Inspect all 10 preview cameras with power off and on. Compare frame times in the busiest room on Windows. |
| 27 · Approved | Differentiate ceramic, rubber and metal on the pistol, Bandrunner and one doorway. Add roughness variation, wear around handles and grime in recesses. | Inspect at normal field of view and during reloads. Keep details that survive movement. |
| 28 · Approved | Improve alien weight and attack readability with planted turns, upper-body anticipation and clearer group spacing in animation. | Record a mixed wave and a Needleback rush in grayscale. Check that players can read attack starts without changing damage timing. |
| 29 · Approved | Give Garrison, Power Hall and the airlock distinct silhouettes, equipment and wear patterns. | Sprint a loop without relying on room names. Keep door, switch, vent and pickup locations fixed. |
| 30 · Approved | Add exterior depth through distant terrain, restrained dust and more convincing window reflections. | Compare from indoors and outdoors. Retain sightlines and check performance on the densest wave. |

## Pass 26 review

In the Pass 25 captures, Power Hall's yellow bands were brighter than the approaching Hunter. The pilot reduces their glow and directs the key lights across the approach. The breaker stays amber on emergency power and shifts to teal on restoration. A cool light stays on over the Watch Floor so a player can read the exit before activating the grid.

Open tests/preview_light.tscn with F6. Use Left and Right to change cameras, Space for power and M for lateral movement. The near Hunter starts 5 m away and the far Hunter in Power Hall starts 12 m away. Test whether the far Hunter's hands stay visible beside the turbine. Compare the lit pistol against the dark vent view and watch for lost detail in its white finish.

The automated checks cover power changes, shadow settings, mesh reuse and contact placement. Godot Compatibility captures use software rendering. Assess frame times on Windows with the normal renderer before merging the wing lighting.

## Pass 27 review

Compare the same Watch Floor view during a reload and while aiming past the door. Look for glare on the Pip-9 jacket and check that the Bandrunner hood frames the target without catching distracting highlights. The preview cycles through both guns, a wall display and a door. Use Space to compare live and emergency light. Compare both sides of the moving door during a run. Check the six charge indicators after firing and the price after buying another door.

## Mechanics roadmap

In a two-player simulation, 16 of the first 20 rounds were exclusively Hunters. Pass 31 reduces that to seven. Check how the new mix feels with friends, especially when a Warden speeds up Hunters during a revive. These simulations check composition, not human difficulty.

| Pass | Focus | Playtest question |
| --- | --- | --- |
| 31 · Test | Gradual mixed survival waves | Can both players spot the new threat and change tactics before it reaches them? |
| 32 · Proposed | Weapon-specific workbench upgrades | Can two builds of the same weapon reward different play styles? |
| 33 · Proposed | Equipment and shield choices | Do players have a reason to choose different equipment? |
| 34 · Proposed | Oracle encounter | Can players read boss attacks through a crowd? |
| 35 · Proposed | Optional co-op objectives | Is the reward worth splitting up for? |
| 36 · Proposed | Gun Game balance and multiplayer options | Can a player recover from a knife setback? |
| 37 · Proposed | Windows performance and visual polish | Do crowded waves stay smooth on the host and guest? |

## Review routine

Capture the same camera position, weapon, render settings and power state on both branches. Include a 10-second combat clip and a still. Compare frame times on the same PC, including the slowest 1% of frames. Check the host and guest view. Keep one pass on test until approved, and record any tradeoff before extending it to the whole station.
