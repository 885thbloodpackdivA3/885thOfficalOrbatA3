/*
 * XEH init for BPD_SlideScreen (every machine). Waits until the mission is
 * running so the Eden fields (pattern + count) have been applied, then sets up.
 * Count 0 = no slideshow; the screen keeps its default image.
 */
params ["_screen"];

[{time > 0}, {
    params ["_screen"];
    if (isNull _screen) exitWith {};
    private _count = round (_screen getVariable ["BPD_SL_count", 0]);
    if (_count <= 0) exitWith {};
    private _pattern = _screen getVariable ["BPD_SL_pattern", "slides\Slide%1.jpg"];
    [_screen, [_pattern, _count], 0] call BPD_SL_fnc_setup;
}, [_screen]] call CBA_fnc_waitUntilAndExecute;
