/*
 * Put slide _index (0-based) on the screen for everyone. -1 = blank (black).
 * [screen, index] call BPD_SL_fnc_show;
 */
params ["_screen", "_index"];
private _slides = _screen getVariable ["BPD_SL_slides", []];
if (_slides isEqualTo []) exitWith {};

private _tex = "#(rgb,8,8,3)color(0,0,0,1)";
if (_index < 0) then {
    // remember where we were so "Unblank" / Page Down returns there
    _screen setVariable ["BPD_SL_last", (_screen getVariable ["BPD_SL_index", 0]) max 0, true];
    _index = -1;
} else {
    _index = _index min (count _slides - 1);
    _tex = _slides select _index;
};

_screen setVariable ["BPD_SL_index", _index, true];
_screen setObjectTextureGlobal [_screen getVariable ["BPD_SL_sel", 0], _tex];
