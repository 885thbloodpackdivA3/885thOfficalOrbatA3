#include "\885_Holomap\script_macros.hpp"
/*
 * Starts/stops presenting with the pointer on a holomap.
 * While on, whatever you aim at on the hologram is shown to everyone at the table.
 */
params ["_projector"];
if (!hasInterface) exitWith {};

if (BPD_HM_pointerTarget isEqualTo _projector) then {
    // stop: clear the shared pointer if it is still ours
    private _shared = _projector getVariable [HM_POINTER, []];
    if (count _shared == 4 && {(_shared select 3) isEqualTo getPlayerUID player}) then {
        _projector setVariable [HM_POINTER, [], true];
    };
    BPD_HM_pointerTarget = objNull;
    BPD_HM_pointerLocal = [];
    hint "Pointer off.";
} else {
    BPD_HM_pointerTarget = _projector;
    BPD_HM_pointerLocal = [];
    BPD_HM_pointerNextSend = 0;
    hint "Pointer on: aim at the hologram. Everyone at the table sees it.\nUse the action again to stop.";
};
