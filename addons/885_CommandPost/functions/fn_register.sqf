/*
 * Server: set up a command post and add it to BPD_CP_list.
 * Called from the class InitPost handler for every BPD_CommandPost (Eden, Zeus, createVehicle).
 */
params ["_cp"];
if (!isServer || {isNull _cp}) exitWith {};
if (_cp getVariable ["BPD_CP_registered", false]) exitWith {};
_cp setVariable ["BPD_CP_registered", true];

if (isNil "BPD_CP_list") then {BPD_CP_list = []};
if (isNil "BPD_CP_counter") then {BPD_CP_counter = 0};

private _cfg = configOf _cp;
private _id = BPD_CP_counter;
BPD_CP_counter = BPD_CP_counter + 1;

// Eden attributes / init-field setVariables win over the class defaults
private _owner = _cp getVariable ["BPD_CP_owner", getText (_cfg >> "BPD_CP_owner")];
if !(_owner in ["WEST", "EAST"]) then {_owner = ""};
private _radius = _cp getVariable ["BPD_CP_radius", getNumber (_cfg >> "BPD_CP_radius")];
if (_radius <= 0) then {_radius = 12};
private _time = _cp getVariable ["BPD_CP_time", getNumber (_cfg >> "BPD_CP_time")];
if (_time <= 0) then {_time = 20};

private _name = _cp getVariable ["BPD_CP_name", ""];
if (_name == "") then {
    private _letters = ["Alpha", "Bravo", "Charlie", "Delta", "Echo", "Foxtrot", "Golf", "Hotel", "India", "Juliet", "Kilo", "Lima", "Mike", "November", "Oscar", "Papa", "Quebec", "Romeo", "Sierra", "Tango", "Uniform", "Victor", "Whiskey", "X-Ray", "Yankee", "Zulu"];
    _name = format ["Command Post %1", _letters select (_id mod 26)];
    if (_id >= 26) then {_name = format ["%1 %2", _name, floor (_id / 26) + 1]};
};

_cp allowDamage false;
_cp setVariable ["BPD_CP_id", _id, true];
_cp setVariable ["BPD_CP_name", _name, true];
_cp setVariable ["BPD_CP_radius", _radius, true];
_cp setVariable ["BPD_CP_time", _time, true]; // public so the Zeus attributes window shows it
_cp setVariable ["BPD_CP_owner", _owner, true];
_cp setVariable ["BPD_CP_progress", [0, 1, -1] select (["", "WEST", "EAST"] find _owner), true];
_cp setVariable ["BPD_CP_state", 0, true];
_cp setVariable ["BPD_CP_lastTick", time];
if (isNil {_cp getVariable "BPD_CP_locked"}) then {_cp setVariable ["BPD_CP_locked", false, true]};

// Don't leave the capture hum playing if Zeus deletes the post mid-capture
_cp addEventHandler ["Deleted", {deleteVehicle ((_this select 0) getVariable ["BPD_CP_loopSound", objNull])}];

BPD_CP_list pushBackUnique _cp;
publicVariable "BPD_CP_list";
