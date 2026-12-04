/*
 * Can the local player take control of this screen?
 * Yes when nobody is presenting or the presenter has left the server.
 * Zeus and logged-in admins can always take over.
 */
params ["_screen"];
private _uid = (_screen getVariable ["BPD_SL_briefer", []]) param [0, ""];
if (_uid != "" && {_uid == getPlayerUID player}) exitWith {false};
if (_uid == "") exitWith {true};
if ((allPlayers findIf {getPlayerUID _x == _uid}) < 0) exitWith {true};
!isNull (getAssignedCuratorLogic player) || {serverCommandAvailable "#kick"}
