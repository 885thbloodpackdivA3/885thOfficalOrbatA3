#include "\885_Holomap\script_macros.hpp"
/*
 * Returns a projector's shared state, with defaults for Eden/Zeus-placed props.
 * State: [center [x,y], rangeIndex, powerOn, revision]
 * Everything starts powered OFF; a trooper switches it on (ACE > Holomap > Power on).
 */
params [["_projector", objNull, [objNull]]];
private _state = _projector getVariable [HM_STATE, []];
if (count _state < 4) then {
    _state = [(getPosASL _projector) select [0, 2], HM_DEFAULT_RANGE, false, 0];
};
_state
