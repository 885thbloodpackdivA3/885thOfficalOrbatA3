/* FF_TSI random gear in the Eden editor: a soldier placed in the editor shows a random pick straight away, and so do the
   soldiers of a mission that is opened (each still in his class default). */
private _disp = findDisplay 313;
if (isNull _disp) exitWith {};
if !(_disp getVariable ["FF_TSI_randomEH", false]) then {
    _disp setVariable ["FF_TSI_randomEH", true];
    // after every editor action (placing, pasting, undo...) look for soldiers that have no pick yet; the editor sets a
    // new soldier up after the action, so look a moment later. Copies and edited loadouts are not class defaults: kept
    add3DENEventHandler ["OnHistoryChange", {[] spawn {uiSleep 0.1; call FF_TSI_fnc_randomEden}}];
};
{
    if (_x isKindOf "CAManBase" && {isNil {_x getVariable "FF_loadoutDone"}}) then {[_x] call FF_TSI_fnc_loadoutUnit};
    if (_x isKindOf "CAManBase" && {isNil {_x getVariable "FF_randomDone"}} && {isArray (configOf _x >> "FF_random")}) then {[_x] call FF_TSI_fnc_randomUnit};
    if (_x isKindOf "CAManBase" && {isNil {_x getVariable "FF_identityDone"}}) then {[_x] call FF_TSI_fnc_identityUnit};
    if (isNil {_x getVariable "FF_pylonsDone"} && {isArray (configOf _x >> "FF_pylons")}) then {[_x] call FF_TSI_fnc_pylonUnit};
    // random parts and paint: rolled once into the vehicle's Eden appearance, so the editor shows it and the mission keeps it
    // (a vehicle whose appearance was already set in Edit Vehicle Appearance is left alone)
    if (!(_x isKindOf "CAManBase") && {isNil {_x getVariable "FF_partsDone"}} && {isArray (configOf _x >> "FF_randParts") || {isArray (configOf _x >> "FF_randPaint")}}) then {
        _x setVariable ["FF_partsDone", true];
        private _cur = (_x get3DENAttribute "VehicleCustomization") param [0, [[], []]];
        if (((_cur param [0, []]) isEqualTo []) && {(_cur param [1, []]) isEqualTo []}) then {
            private _paint = getArray (configOf _x >> "FF_randPaint");
            private _anims = [];
            {_anims append [_x, round random 1]} forEach getArray (configOf _x >> "FF_randParts");
            _x set3DENAttribute ["VehicleCustomization", [[[], [selectRandom _paint, 1]] select (count _paint > 0), _anims]];
        };
    };
} forEach (all3DENEntities # 0);
