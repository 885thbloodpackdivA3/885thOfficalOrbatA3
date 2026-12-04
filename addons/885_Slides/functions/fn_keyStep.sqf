/*
 * Keybind handler: step the nearest screen (within 50 m) that the local
 * player is presenting on. Returns false (does nothing) otherwise.
 */
params ["_dir"];
if (isNil "BPD_SL_screens") exitWith {false};
BPD_SL_screens = BPD_SL_screens select {!isNull _x};

private _best = objNull;
private _bestDist = 50;
{
    private _d = player distance _x;
    if (_d < _bestDist && {[_x] call BPD_SL_fnc_isBriefer}) then { _best = _x; _bestDist = _d };
} forEach BPD_SL_screens;

if (isNull _best) exitWith {false};
[_best, _dir] call BPD_SL_fnc_step;
true
