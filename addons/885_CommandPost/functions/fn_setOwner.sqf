/*
 * Hand a command post to a side (mission scripts / Zeus "Execute code").
 *
 * Arguments:
 *   0: command post <OBJECT>
 *   1: new owner <STRING|SIDE> - "WEST"/west (Republic), "EAST"/east (CIS), "" or civilian (neutral)
 *   2: announce it to everyone <BOOL> (default true)
 *
 * Example: [cp_bridge, east] call BPD_CP_fnc_setOwner;
 */
params [["_cp", objNull, [objNull]], ["_owner", "", ["", west]], ["_announce", true, [true]]];
if (isNull _cp) exitWith {};
if (!isServer) exitWith {_this remoteExecCall ["BPD_CP_fnc_setOwner", 2]};

if (_owner isEqualType west) then {_owner = str _owner};
if !(_owner in ["WEST", "EAST"]) then {_owner = ""};

[_cp] call BPD_CP_fnc_register;
private _old = _cp getVariable ["BPD_CP_owner", ""];
_cp setVariable ["BPD_CP_progress", [0, 1, -1] select (["", "WEST", "EAST"] find _owner), true];
_cp setVariable ["BPD_CP_owner", _owner, true];

if (_announce && {_owner != _old}) then {
    private _by = [_owner, ["WEST", "EAST"] select (_old == "WEST")] select (_owner == "");
    ["BPD_CP_ownerChanged", [_cp, _owner, _old, _by]] call CBA_fnc_globalEvent;
};
