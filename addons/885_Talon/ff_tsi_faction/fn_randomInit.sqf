/* FF_TSI random gear: soldiers already in the mission, then every soldier created later (Eden, Zeus, scripts, respawn). */
if (!isNil "FF_TSI_randomInit") exitWith {};
FF_TSI_randomInit = true;
// multiplayer: the server spawns the AI with its copy of this mod; a player whose copy is another export is told
private _ffSt = getText (configFile >> "CfgPatches" >> "ff_tsi_faction" >> "ffExport");
if (isMultiplayer && {isServer}) then {missionNamespace setVariable ["FF_TSI_exportSrv", _ffSt, true]};
if (isMultiplayer && {hasInterface} && {!isServer}) then {
    _ffSt spawn {
        private _t = diag_tickTime + 90;
        waitUntil {uiSleep 1; !isNil "FF_TSI_exportSrv" || {diag_tickTime > _t}};
        if (!isNil "FF_TSI_exportSrv" && {FF_TSI_exportSrv != _this}) then {
            systemChat format ["FF_TSI: the server runs another export of this faction (server: %1, yours: %2). Soldiers spawn with the server's gear - give the server the same mod.", FF_TSI_exportSrv, _this];
        };
    };
};
{[_x] call FF_TSI_fnc_loadoutUnit; [_x] call FF_TSI_fnc_randomUnit; [_x] call FF_TSI_fnc_identityUnit; [_x] call FF_TSI_fnc_attrUnit} forEach allUnits;
{[_x] call FF_TSI_fnc_pylonUnit; [_x] call FF_TSI_fnc_partsUnit} forEach vehicles;
addMissionEventHandler ["EntityCreated", {
    params ["_e"];
    if (_e isKindOf "CAManBase" && {isArray (configOf _e >> "FF_loadout") || {isArray (configOf _e >> "FF_random")} || {isArray (configOf _e >> "FF_identity")} || {isText (configOf _e >> "FF_insignia")} || {isText (configOf _e >> "FF_rank")} || {isArray (configOf _e >> "FF_textures")} || {isArray (configOf _e >> "FF_faces")} || {isArray (configOf _e >> "FF_attr")}}) then {
        _e spawn {sleep 0.1; [_this] call FF_TSI_fnc_loadoutUnit; [_this] call FF_TSI_fnc_randomUnit; [_this] call FF_TSI_fnc_identityUnit; [_this] call FF_TSI_fnc_attrUnit};
    };
    if (isArray (configOf _e >> "FF_pylons")) then {
        _e spawn {sleep 0.1; [_this] call FF_TSI_fnc_pylonUnit};
    };
    if (isArray (configOf _e >> "FF_randParts") || {isArray (configOf _e >> "FF_randPaint")} || {isArray (configOf _e >> "FF_attr") && {!(_e isKindOf "CAManBase")}}) then {
        _e spawn {sleep 0.1; [_this] call FF_TSI_fnc_partsUnit};
    };
}];
