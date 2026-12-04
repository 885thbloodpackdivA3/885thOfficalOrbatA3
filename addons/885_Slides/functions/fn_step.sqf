/*
 * Move _dir slides (+1 next, -1 previous). From a blank screen, any step
 * brings back the slide that was showing before it was blanked.
 * [screen, dir] call BPD_SL_fnc_step;
 */
params ["_screen", "_dir"];
private _n = count (_screen getVariable ["BPD_SL_slides", []]);
if (_n == 0) exitWith {};

private _i = _screen getVariable ["BPD_SL_index", 0];
_i = if (_i < 0) then {
    _screen getVariable ["BPD_SL_last", 0]
} else {
    ((_i + _dir) max 0) min (_n - 1)
};

[_screen, _i] call BPD_SL_fnc_show;
hintSilent format ["Slide %1 / %2", _i + 1, _n];
