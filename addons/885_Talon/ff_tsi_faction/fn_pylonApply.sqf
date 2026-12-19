/* Pylons: puts a pylon loadout on a vehicle. Shared by the studio preview and the exported faction mod (copied into it as
   fn_pylonApply.sqf), so it only uses engine commands.
   [vehicle, [[magazine, turret path], ...]]  one entry per pylon, in the order of the vehicle's pylon classes;
   magazine "" = an empty pylon; turret path [] = the pilot fires it, [0] = the gunner. */
params ["_v", "_pylons"];
// the weapons of the old pylon magazines go first (setPylonLoadout adds the new ones)
{
    private _w = getText (configFile >> "CfgMagazines" >> _x >> "pylonWeapon");
    if (_w != "") then {
        _v removeWeaponGlobal _w;
        {_v removeWeaponTurret [_w, _x]} forEach allTurrets [_v, false];
    };
} forEach (getPylonMagazines _v);
{
    _x params [["_m", ""], ["_t", []]];
    _v setPylonLoadout [_forEachIndex + 1, _m, true, _t];
} forEach _pylons;
