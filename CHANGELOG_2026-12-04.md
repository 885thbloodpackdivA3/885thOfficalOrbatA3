# 885th Workshop Update — 4 Dec 2026

## 885th Campaign Orbat

**New: Command Posts** (`885_CommandPost`)
- Capturable command posts for the Republic and the CIS, in Eden/Zeus under [885th] Gameplay
- Capture meter: standing in the zone captures it, and the meter drifts back to the owner when nobody is inside. Contested posts are shown, with capture announcements and sounds for each side
- Fix: Zeus-placed posts now register (they're picked up every 3 s)

**New: Holomap and Briefing Tables** (`885_Holomap`)
- Deployable holoprojector item, plus GAR, rectangular and octagonal briefing tables
- 3D hologram of a selected map area, with live unit/ship markers and a pointer
- Under Props > [885th] Republic Props > Briefing / Logistical

**New: Briefing Slides** (`885_Slides`)
- Slide screen the briefer controls, with keybinds
- Briefing template mission (VR) included in the repo

**Crates**
- Arsenal whitelist: removed the Screwball and Stormer customs and added the Cutler P2 helmet

## 885th Bloodpack Division Official Aux Mod

**New: Quad Cannons** (`885th_QuadCannons`), a patch for the HTL CiP Quad Cannon mod
- Cannon rebalanced off the Z7 Chaingun, with light, controllable recoil and toned-down ACE overheating
- Energy packs rebalanced (rounds, damage, weight)
- Fix: ammo and launcher no longer lost when you die or drop the pack mid-swing
- You can deploy with a rifle in hand, and it comes back when you stow
- Keybind, ACE self-interaction and CBA settings
- Skipped automatically if the Quad Cannon mod isn't loaded

**Clone HUD**
- New: **Clone Immersive Mode** (CBA settings > 885th Clone HUD > 14). First-person view from inside the helmet:
  - Brow and cheek plates, blue visor glass with soft edges, and a ray-shield shimmer
  - GPS distance to your nearest objective
  - Clean Visor option that fades the rest of the HUD
  - Clears when you aim down sights, and is off in pilot mode
- Pilot HUD: warning tones, a countermeasure icon and pilot mode improvements
- Tac Map now matches cTab zoom exactly (MicroDAGR, Android and Tablet), and BFT markers follow the MicroDAGR mode
- cTab and Tac Map fixes, intel and HUD event handler fixes, ammo display update
- Message log, settings and vanilla HUD tweaks

**Vehicles**
- LAAT/i (Transport, Gunship, Cerberus): working IR and Visual sensors plus datalink. AGMs can now lock targets on their own
- ARC-170: wider and lower IR cone, ground sensors work at close range, datalink
- V-Wing is now the **Alpha-3 Nimbus V-Wing**:
  - Guns only (no missiles or AGM), with air-superiority sensors and less fuel (1200)
  - The repair action is now **Q7 Damage Control**
  - Fix: eject restored
- Keybinds for ARC-170 deflector power and emergency repair, AT-RT rack optimization, LAAT jump light keybinds

**Weapons**
- New: **Fusion Cutter**. It repairs vehicles, cuts doors, splices, de-wrecks, and has a recharging cell

**Armor**
- ONI helmets get their own voice filter (a deeper clone voice instead of the commando/RC sound)
- Stormer custom armor removed
- Optimizations

**Other**
- Medical, Sounds and Deployable Prowler PBOs rebuilt
- cTab: PBO prefix fix
