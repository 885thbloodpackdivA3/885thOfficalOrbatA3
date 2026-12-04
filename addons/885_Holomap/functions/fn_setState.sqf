#include "\885_Holomap\script_macros.hpp"
/*
 * Changes one field of a projector's state and broadcasts it (JIP-safe public variable).
 * 0: projector, 1: index (0 center, 1 rangeIndex, 2 powerOn), 2: value
 */
params ["_projector", "_index", "_value"];
if (isNull _projector) exitWith {};
private _state = +([_projector] call BPD_HM_fnc_getState);
_state set [_index, _value];
_state set [3, (_state select 3) + 1];
_projector setVariable [HM_STATE, _state, true];
playSound "FD_Timer_F";
