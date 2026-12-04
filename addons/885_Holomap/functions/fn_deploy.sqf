#include "\885_Holomap\script_macros.hpp"
/*
 * Places a carried holoprojector in front of the unit, powered off and
 * centred on the deploy position. Works on terrain and building floors.
 */
params [["_unit", player, [objNull]]];
if (!local _unit || {vehicle _unit != _unit}) exitWith {};
if !(HM_ITEM in (items _unit)) exitWith {hint "You are not carrying a holoprojector."};

_unit removeItem HM_ITEM;
_unit playActionNow "PutDown";

private _pos = _unit getRelPos [0.8, 0];
_pos set [2, (getPosATL _unit) select 2];

private _projector = createVehicle [HM_PROP, [0, 0, 0], [], 0, "CAN_COLLIDE"];
_projector setDir (getDir _unit);
_projector setPosATL _pos;

_projector setVariable [HM_SIDE, side group _unit, true];
_projector setVariable [HM_STATE, [(getPosASL _projector) select [0, 2], HM_DEFAULT_RANGE, false, 0], true];
playSound "FD_Start_F";
hint "Holoprojector deployed.\nACE interact > Holomap > Power on.";
_projector
