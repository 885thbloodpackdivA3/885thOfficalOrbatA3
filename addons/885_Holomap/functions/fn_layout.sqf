#include "\885_Holomap\script_macros.hpp"
/*
 * Where and how big the hologram is for this object, from its class config.
 * Auto sizes (-1) are measured from the model so the map fills the tabletop:
 * a rectangle BPD_HM_fill of the table's length and depth, turned with the table.
 * The puck keeps a fixed-size north-up square.
 * Returns [anchorASL (centre of the hologram base), widthU (along the object's right),
 *          widthV (along the object's front), cells (long side), dir (map rotation, deg)]
 */
params ["_object"];
private _cfg = configOf _object;
private _width = getNumber (_cfg >> "BPD_HM_width");
private _height = getNumber (_cfg >> "BPD_HM_height");
private _cells = getNumber (_cfg >> "BPD_HM_cells");
private _fill = getNumber (_cfg >> "BPD_HM_fill");
if (_cells < 8) then {_cells = 48};
if (_fill <= 0) then {_fill = 0.9};

(boundingBoxReal _object) params ["_low", "_high"];
private _widthU = _width;
private _widthV = _width;
private _dir = 0;
if (_width <= 0) then {
    _widthU = ((((_high select 0) - (_low select 0)) * _fill) max 0.8) min 8;
    _widthV = ((((_high select 1) - (_low select 1)) * _fill) max 0.8) min 8;
    _dir = getDir _object;
};
private _anchor = if (_height < 0) then {
    _object modelToWorldWorld [
        ((_low select 0) + (_high select 0)) / 2,
        ((_low select 1) + (_high select 1)) / 2,
        (_high select 2) + 0.12
    ]
} else {
    (getPosASL _object) vectorAdd [0, 0, _height]
};
[_anchor, _widthU, _widthV, _cells, _dir]
