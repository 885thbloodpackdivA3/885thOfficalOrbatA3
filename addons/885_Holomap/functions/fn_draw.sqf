#include "\885_Holomap\script_macros.hpp"
/*
 * Draw3D: everything except the terrain particles. Cached points are ASL.
 */
if (isNull BPD_HM_current || {count BPD_HM_mesh == 0}) exitWith {};
private _mesh = BPD_HM_mesh;
private _live = BPD_HM_live;

private _dist = (positionCameraToWorld [0, 0, 0]) distance BPD_HM_current;
private _text = linearConversion [1.5, 12, _dist, 1, 0.6, true];
private _icon = linearConversion [1.5, 12, _dist, 1, 0.5, true];

// Grid, border, beams, north arrow
{
    _x params ["_a", "_b", "_color", "_width"];
    drawLine3D [ASLToAGL _a, ASLToAGL _b, _color, _width];
} forEach (_mesh get "lines");
{
    _x params ["_p", "_label"];
    drawIcon3D ["", [0.55, 0.8, 0.9, 0.8], ASLToAGL _p, 0, 0, 0, _label, 2, 0.022 * _text, "RobotoCondensed", "center"];
} forEach (_mesh get "gridLabels");
drawIcon3D ["", [1, 0.3, 0.9, 1], ASLToAGL (_mesh get "north"), 0, 0, 0, "N", 2, 0.045 * _text, "RobotoCondensedBold", "center"];
(_mesh get "caption") params ["_capPos", "_capText"];
drawIcon3D ["", [0.65, 0.9, 1, 1], ASLToAGL _capPos, 0, 0, 0, _capText, 2, 0.03 * _text, "RobotoCondensedBold", "center"];

// Place names
{
    _x params ["_p", "_label"];
    drawIcon3D ["", [0.75, 0.9, 1, 0.9], ASLToAGL _p, 0, 0, 0, _label, 2, 0.028 * _text, "RobotoCondensed", "center"];
} forEach (_mesh get "places");

// Presenter pointer: the presenter sees their own aim instantly, everyone else the shared one
private _pointer = [];
private _pointerName = "";
if (BPD_HM_pointerTarget isEqualTo BPD_HM_current && {BPD_HM_pointerLocal isNotEqualTo []}) then {
    _pointer = BPD_HM_pointerLocal;
    _pointerName = name player;
} else {
    private _shared = BPD_HM_current getVariable ["BPD_HM_pointer", []];
    if (count _shared == 4 && {serverTime < (_shared select 1)}) then {
        _pointer = _shared select 0;
        _pointerName = _shared select 2;
    };
};
if (_pointer isNotEqualTo []) then {
    private _p = [_pointer, _mesh, 0.01] call BPD_HM_fnc_projectPosition;
    private _r = 0.035 * ((_mesh get "width") / 1.6);
    private _c = [1, 0.15, 0.85, 1];
    {
        _x params ["_a", "_b"];
        drawLine3D [ASLToAGL (_p vectorAdd _a), ASLToAGL (_p vectorAdd _b), [0, 0, 0, 1], 7];
        drawLine3D [ASLToAGL (_p vectorAdd _a), ASLToAGL (_p vectorAdd _b), _c, 3];
    } forEach [[[-_r, 0, 0], [_r, 0, 0]], [[0, -_r, 0], [0, _r, 0]]];
    drawLine3D [ASLToAGL _p, ASLToAGL (_p vectorAdd [0, 0, 0.25]), [1, 0.15, 0.85, 0.5], 2];
    drawIcon3D ["", [1, 0.45, 0.9, 1], ASLToAGL (_p vectorAdd [0, 0, 0.3]), 0, 0, 0,
        format ["%1  |  GR %2", _pointerName, mapGridPosition _pointer], 2, 0.032 * _text, "RobotoCondensedBold", "center"];
};

if (count _live == 0) exitWith {};

// Zoomed out past HM_LABEL_RANGE (map's long side, metres): unit, enemy and marker text is hidden
// so the table doesn't turn into a wall of overlapping names. Icons, your own squad's label,
// capital ship names and YOU stay.
private _labels = (_mesh get "range") <= HM_LABEL_RANGE;

// Marker polylines
{
    _x params ["_a", "_b", "_color"];
    drawLine3D [ASLToAGL _a, ASLToAGL _b, _color, 3];
} forEach (_live get "lines");

// Marker icons
{
    _x params ["_p", "_tex", "_color", "_label", "_dir"];
    drawIcon3D [_tex, _color, ASLToAGL _p, 0.7 * _icon, 0.7 * _icon, _dir, ["", _label] select _labels, 2, 0.028 * _text, "RobotoCondensedBold", "right"];
} forEach (_live get "icons");

// Friendly forces: typed NATO icon on a stem (aircraft on a tall stem at altitude)
{
    _x params ["_top", "_foot", "_tex", "_name", "_color"];
    drawLine3D [ASLToAGL _foot, ASLToAGL _top, _color, 2];
    // own squad is drawn yellow: its label always stays
    private _show = _labels || {(_color select 0) == 1};
    drawIcon3D [_tex, _color, ASLToAGL _top, 0.8 * _icon, 0.8 * _icon, 0, ["", _name] select _show, 2, 0.028 * _text, "RobotoCondensedBold", "right"];
} forEach (_live get "squads");

// IPM capital ships: big naval icon, heading line, name + hull, altitude
{
    _x params ["_top", "_foot", "_tip", "_color", "_name", "_alt", "_tex"];
    private _stem = +_color;
    _stem set [3, 0.45];
    drawLine3D [ASLToAGL _foot, ASLToAGL _top, _stem, 2];
    drawLine3D [ASLToAGL _top, ASLToAGL _tip, [0, 0, 0, 1], 6];
    drawLine3D [ASLToAGL _top, ASLToAGL _tip, _color, 3];
    drawIcon3D [_tex, _color, ASLToAGL _top, 1.3 * _icon, 1.3 * _icon, 0, _name, 2, 0.032 * _text, "RobotoCondensedBold", "right"];
    if (_labels) then {
        drawIcon3D ["", [0.8, 0.88, 0.95, 0.9], ASLToAGL (_top vectorAdd [0, 0, -0.045]), 0, 0, 0, _alt, 2, 0.024 * _text, "RobotoCondensed", "right"];
    };
} forEach (_live getOrDefault ["ships", []]);

// Spotted enemies: red icon on a stem, fading with age
{
    _x params ["_top", "_foot", "_tex", "_color", "_label"];
    drawLine3D [ASLToAGL _foot, ASLToAGL _top, _color, 2];
    drawIcon3D [_tex, _color, ASLToAGL _top, 0.8 * _icon, 0.8 * _icon, 0, ["", _label] select _labels, 2, 0.028 * _text, "RobotoCondensedBold", "right"];
} forEach (_live getOrDefault ["enemies", []]);

// YOU: heading arrow
private _you = _live get "you";
if (count _you == 2) then {
    _you params ["_p", "_dir"];
    // map north lies along the table's forward axis, so turn the heading with the table
    private _fwd = _mesh get "forward";
    _dir = _dir + ((_fwd select 0) atan2 (_fwd select 1));
    private _s = 0.05;
    private _tip = _p vectorAdd [sin _dir * _s * 1.7, cos _dir * _s * 1.7, 0];
    private _l = _p vectorAdd [sin (_dir - 130) * _s, cos (_dir - 130) * _s, 0];
    private _r = _p vectorAdd [sin (_dir + 130) * _s, cos (_dir + 130) * _s, 0];
    {
        _x params ["_a", "_b"];
        drawLine3D [ASLToAGL _a, ASLToAGL _b, [1, 0.65, 0.05, 1], 4];
    } forEach [[_tip, _l], [_l, _r], [_r, _tip]];
    drawIcon3D ["", [1, 0.65, 0.05, 1], ASLToAGL (_p vectorAdd [0, 0, 0.07]), 0, 0, 0, "YOU", 2, 0.035 * _text, "RobotoCondensedBold", "center"];
};
