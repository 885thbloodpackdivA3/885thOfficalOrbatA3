#include "\885_Holomap\script_macros.hpp"
/*
 * Client loop (every 0.25 s): picks the nearest powered projector to the camera,
 * rebuilds the terrain when its area/zoom/position changes, refreshes the live
 * layer every 0.5 s and spawns a new particle batch every HM_REFRESH seconds.
 */
private _camPos = positionCameraToWorld [0, 0, 0];
[_camPos] call BPD_HM_fnc_tableHolo;

private _best = objNull;
private _bestDist = HM_RENDER_DIST;
{
    if (alive _x && {([_x] call BPD_HM_fnc_getState) select 2}) then {
        private _d = _x distance _camPos;
        if (_d < _bestDist) then {_best = _x; _bestDist = _d;};
    };
} forEach (nearestObjects [_camPos, HM_CLASSES, HM_RENDER_DIST]);

if (isNull _best) exitWith {
    if (!isNull BPD_HM_current) then {
        BPD_HM_current = objNull;
        BPD_HM_mesh = createHashMap;
        BPD_HM_live = createHashMap;
    };
};

private _state = [_best] call BPD_HM_fnc_getState;
private _key = [_best, _state select 0, _state select 1, (getPosASL _best) apply {round (_x * 20)}, round (getDir _best)];

if (_best != BPD_HM_current || {!((BPD_HM_mesh getOrDefault ["key", []]) isEqualTo _key)}) then {
    BPD_HM_current = _best;
    BPD_HM_mesh = [_best, _state] call BPD_HM_fnc_buildMesh;
    BPD_HM_mesh set ["key", _key];
    BPD_HM_nextParticles = 0;
    BPD_HM_nextLive = 0;
};

if (time >= BPD_HM_nextLive) then {
    BPD_HM_nextLive = time + 0.5;
    BPD_HM_live = [_best, BPD_HM_mesh] call BPD_HM_fnc_updateLive;
};

if (time >= BPD_HM_nextParticles) then {
    BPD_HM_nextParticles = time + HM_REFRESH;
    [_best, BPD_HM_mesh] call BPD_HM_fnc_spawnParticles;
};
