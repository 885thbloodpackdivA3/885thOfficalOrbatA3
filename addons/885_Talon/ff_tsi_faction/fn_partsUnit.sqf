/* FF_TSI random parts (Faction Forge): a vehicle of this faction spawns with each of its random parts (FF_randParts[]:
   doors, bags, spare wheels...) on or off at random, once, where it is local (the change is seen by every player). A vehicle
   with  this setVariable ["FF_noRandomParts", true]  in its init keeps its parts. */
params ["_v"];
if (!local _v || {!alive _v} || {_v getVariable ["FF_partsDone", false]} || {_v getVariable ["FF_noRandomParts", false]}) exitWith {};
private _parts = getArray (configOf _v >> "FF_randParts");
private _paint = getArray (configOf _v >> "FF_randPaint");
private _attr = getArray (configOf _v >> "FF_attr");
if (count _parts == 0 && {count _paint == 0} && {count _attr == 0}) exitWith {};
// ATTRIBUTES: fuel, ammunition, damage, lock
for "_i" from 0 to (count _attr - 2) step 2 do {
    private _a = _attr # (_i + 1);
    switch (_attr # _i) do {
        case "fuel": {_v setFuel _a};
        case "ammo": {_v setVehicleAmmo _a};
        case "damage": {_v setDamage _a};
        case "lock": {_v lock _a};
    };
};
_v setVariable ["FF_partsDone", true, true];
// a look already given in Eden (random parts rolled there, or Edit Vehicle Appearance) is kept
private _cust = _v getVariable ["bis_fnc_initVehicle_customization", []];
private _ca = _cust param [1, []]; private _ct = _cust param [0, ""];
if (_ca isEqualType [] && {count _ca > 0 && {(_parts findIf {_x in _ca}) >= 0}}) exitWith {};
if (count _parts == 0 && {_ct isEqualType []} && {(_ct param [0, ""]) in _paint}) exitWith {};
// one of the picked paint schemes (the game's own vehicle function: textures for every player)
if (count _paint > 0) then {[_v, [selectRandom _paint, 1], false] call BIS_fnc_initVehicle};
{_v animateSource [_x, round random 1, true]} forEach _parts;
