/*
 * Client: how a side looks to this player.
 * Returns 0 = neutral, 1 = friendly (blue), 2 = enemy (red).
 * Players who are neither Republic nor CIS (Zeus, civilians) see the Republic as blue and the CIS as red.
 *
 * Arguments: 0: side string "WEST" / "EAST" / ""
 */
params ["_side"];
if !(_side in ["WEST", "EAST"]) exitWith {0};
private _me = str (side group player);
if !(_me in ["WEST", "EAST"]) then {_me = str playerSide};
if !(_me in ["WEST", "EAST"]) then {_me = "WEST"};
[2, 1] select (_side == _me)
