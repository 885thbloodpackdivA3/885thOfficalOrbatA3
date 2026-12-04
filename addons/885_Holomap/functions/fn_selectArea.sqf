#include "\885_Holomap\script_macros.hpp"
/*
 * Opens the map; the next left click sets the holomap centre.
 * Closing the map without clicking cancels.
 */
params ["_projector"];
if (!hasInterface || {isNull _projector}) exitWith {};

BPD_HM_selectTarget = _projector;
openMap [true, false];
hint "Holomap: click the map to choose the centre. Close the map to cancel.";

private _center = ([_projector] call BPD_HM_fnc_getState) select 0;
[{visibleMap}, {
    params ["_center"];
    private _ctrl = (findDisplay 12) displayCtrl 51;
    _ctrl ctrlMapAnimAdd [0, 0.1, _center];
    ctrlMapAnimCommit _ctrl;
}, [_center], 5] call CBA_fnc_waitUntilAndExecute;

BPD_HM_clickEH = addMissionEventHandler ["MapSingleClick", {
    params ["", "_pos", "_alt", "_shift"];
    if (_alt || _shift) exitWith {};
    if (!isNull BPD_HM_selectTarget) then {
        [BPD_HM_selectTarget, 0, [_pos select 0, _pos select 1]] call BPD_HM_fnc_setState;
        hint format ["Holomap centred on grid %1.", mapGridPosition _pos];
    };
    BPD_HM_selectTarget = objNull;
    openMap [false, false];
}];

BPD_HM_mapEH = addMissionEventHandler ["Map", {
    params ["_open"];
    if (!_open) then {
        removeMissionEventHandler ["MapSingleClick", BPD_HM_clickEH];
        removeMissionEventHandler ["Map", BPD_HM_mapEH];
        if (!isNull BPD_HM_selectTarget) then {hintSilent ""};
        BPD_HM_selectTarget = objNull;
    };
}];
