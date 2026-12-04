#include "\885_Holomap\script_macros.hpp"
/*
 * Spawns one batch of glowing terrain particles (local to this client).
 * Each lives slightly longer than HM_REFRESH so batches overlap without gaps.
 */
params ["_projector", "_mesh"];
if (isNull _projector) exitWith {};
private _life = HM_REFRESH + 0.3;
private _size = [_mesh getOrDefault ["particleSize", 0.03]];
{
    _x params ["_rel", "_color"];
    drop [
        "\A3\data_f\kouleSvetlo.p3d", "", "Billboard",
        0, _life,
        _rel, [0, 0, 0],
        0, 1.275, 1, 0,          // rotation, weight, volume (neutral buoyancy), rubbing
        _size, [_color], [0],
        0, 0, "", "",
        _projector,              // positions are in this object's model space
        0, false, -1,
        [_color]                 // emissive colour so it glows at night
    ];
} forEach (_mesh getOrDefault ["particles", []]);
