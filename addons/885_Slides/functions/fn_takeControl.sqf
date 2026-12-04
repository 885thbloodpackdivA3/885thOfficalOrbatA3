/*
 * Make the local player the presenter on this screen.
 */
params ["_screen"];
private _old = (_screen getVariable ["BPD_SL_briefer", []]) param [1, ""];
_screen setVariable ["BPD_SL_briefer", [getPlayerUID player, name player], true];

private _n = count (_screen getVariable ["BPD_SL_slides", []]);
private _i = (_screen getVariable ["BPD_SL_index", 0]) max 0;
hint parseText format [
    "<t size='1.2'>You are presenting</t><br/>Slide %1 / %2<br/><br/>Page Down: next slide<br/>Page Up: previous slide<br/>(within 50 m of the screen)%3",
    _i + 1, _n,
    if (_old != "") then { format ["<br/><br/><t color='#ffaa44'>Took over from %1</t>", _old] } else { "" }
];
