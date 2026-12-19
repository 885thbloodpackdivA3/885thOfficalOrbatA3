/* FF_TSI groups for missions (Faction Forge): spawns one of the faction's groups and gives it a job. Server only.
   [position, group, job, radius] call FF_TSI_fnc_spawnGroup  -> the group (grpNull when it cannot)
   position: a position, an object, a marker or a trigger.  group: its name as in Eden ("Rifle Squad") or its class; "" = a
   random infantry group.  job: "patrol" (walks around), "garrison" (takes the buildings near it), "defend", "" (stands). */
params [["_pos", [0, 0, 0]], ["_grp", ""], ["_job", "patrol"], ["_radius", 150]];
if (!isServer) exitWith {grpNull};
private _all = [];
{{_all pushBack _x} forEach ("true" configClasses _x)} forEach ("true" configClasses (configFile >> "CfgGroups" >> "Indep" >> "FF_TSI"));
if (count _all == 0) exitWith {grpNull};
private _cfg = if (_grp == "") then {
    private _inf = _all select {(("true" configClasses _x) findIf {!((getText (_x >> "vehicle")) isKindOf "CAManBase")}) < 0};
    selectRandom ([_all, _inf] select (count _inf > 0))
} else {
    private _i = _all findIf {configName _x == _grp || {getText (_x >> "name") == _grp}};
    if (_i < 0) then {configNull} else {_all # _i}
};
if (isNull _cfg) exitWith {grpNull};
_pos = _pos call BIS_fnc_position;
private _g = [_pos, independent, _cfg] call BIS_fnc_spawnGroup;
switch (toLower _job) do {
    case "patrol": {[_g, _pos, _radius] call BIS_fnc_taskPatrol};
    case "defend": {[_g, _pos] call BIS_fnc_taskDefend};
    case "garrison": {
        private _spots = [];
        {_spots append (_x buildingPos -1)} forEach (nearestObjects [_pos, ["House", "Building"], _radius]);
        _spots = _spots call BIS_fnc_arrayShuffle;
        {
            if (_forEachIndex < count _spots && {isNull objectParent _x}) then {_x setPosATL (_spots # _forEachIndex); _x disableAI "PATH"; _x setUnitPos "UP"};
        } forEach units _g;
    };
};
_g
