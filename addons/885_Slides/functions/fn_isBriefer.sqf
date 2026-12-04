/*
 * True if the local player is presenting on this screen.
 * [screen] call BPD_SL_fnc_isBriefer;
 */
params ["_screen"];
private _uid = (_screen getVariable ["BPD_SL_briefer", []]) param [0, ""];
_uid != "" && {_uid == getPlayerUID player}
