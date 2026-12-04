#include "\885_Holomap\script_macros.hpp"
/*
 * 3AS rectangle/octagon tables have a static fake hologram (hidden selection 0).
 * Make it transparent while the live map is powered on, restore it when off.
 * Local effect only, run by every client for tables near its camera.
 */
params ["_camPos"];
{
    private _on = ([_x] call BPD_HM_fnc_getState) select 2;
    if ((_x getVariable ["BPD_HM_holoHidden", false]) isNotEqualTo _on) then {
        _x setVariable ["BPD_HM_holoHidden", _on];
        if (_on) then {
            _x setObjectTexture [0, HM_CLEAR_TEXTURE];
        } else {
            _x setObjectTexture [0, (getArray (configOf _x >> "hiddenSelectionsTextures")) param [0, ""]];
        };
    };
} forEach (nearestObjects [_camPos, HM_HIDE_CLASSES, 100]);
