#include "\885_Holomap\script_macros.hpp"
/*
 * Samples the terrain once per area/zoom change and caches everything static:
 * particle positions/colours, grid, border, north arrow, place names and caption.
 * All cached points are ASL; Draw3D converts them to AGL each frame.
 *
 * The map is a rectangle in the table's own axes (u = table right, v = table front),
 * so it fills the tabletop and turns with the table; the north arrow shows true north.
 * The puck's layout has dir 0, i.e. a north-up square.
 * "Range" is the map's width along its LONGER side.
 */
params ["_projector", "_state"];
_state params ["_center", "_rangeIndex"];

([_projector] call BPD_HM_fnc_layout) params ["_anchor", "_widthU", "_widthV", "_cells", "_dir"];
private _ranges = [_projector] call BPD_HM_fnc_ranges;
private _range = _ranges select ((_rangeIndex max 0) min (count _ranges - 1));

private _long = _widthU max _widthV;
private _scale = _long / _range;
private _spanU = _widthU / _scale;
private _spanV = _widthV / _scale;
private _cellsU = (round (_cells * _widthU / _long)) max 8;
private _cellsV = (round (_cells * _widthV / _long)) max 8;
private _stepU = _spanU / _cellsU;
private _stepV = _spanV / _cellsV;
private _hu = _widthU / 2;
private _hv = _widthV / 2;

private _right = [cos _dir, -(sin _dir)];
private _forward = [sin _dir, cos _dir];
private _r3 = [_right select 0, _right select 1, 0];
private _f3 = [_forward select 0, _forward select 1, 0];

// local map metres (u,v) -> world [x,y]
private _fnc_world = {
    params ["_u", "_v"];
    [
        (_center select 0) + (_right select 0) * _u + (_forward select 0) * _v,
        (_center select 1) + (_right select 1) * _u + (_forward select 1) * _v
    ]
};
// local table metres (a,b) on a base point -> ASL
private _fnc_table = {
    params ["_base", "_a", "_b"];
    _base vectorAdd (_r3 vectorMultiply _a) vectorAdd (_f3 vectorMultiply _b)
};

// --- Height samples: rows run along the table front (v), columns along its right (u)
private _raw = [];
private _heights = [];
private _min = 1e10;
private _max = -1e10;
for "_row" from 0 to _cellsV do {
    for "_col" from 0 to _cellsU do {
        private _h = getTerrainHeightASL ([-_spanU / 2 + _col * _stepU, -_spanV / 2 + _row * _stepV] call _fnc_world);
        _raw pushBack _h;
        _h = _h max 0; // sea is drawn flat at sea level
        _heights pushBack _h;
        _min = _min min _h;
        _max = _max max _h;
    };
};
private _relief = (_max - _min) max 1;
private _zScale = (_scale * HM_VEXAG) min ((_widthU min _widthV) * HM_MAX_RELIEF_RATIO / _relief);

private _mesh = createHashMapFromArray [
    ["projector", _projector], ["center", _center], ["range", _range],
    ["spanU", _spanU], ["spanV", _spanV], ["cellsU", _cellsU], ["cellsV", _cellsV],
    ["right", _right], ["forward", _forward],
    ["scale", _scale], ["zScale", _zScale], ["minHeight", _min], ["heights", _heights],
    ["anchor", _anchor], ["widthU", _widthU], ["widthV", _widthV], ["width", _long],
    ["relief", (_max - _min) * _zScale], ["particleSize", 0.9 * _long / _cells]
];

// --- Particles: model-space positions relative to the projector + colour
private _particles = [];
for "_row" from 0 to _cellsV do {
    for "_col" from 0 to _cellsU do {
        private _i = _row * (_cellsU + 1) + _col;
        private _h = _heights select _i;
        private _posASL = ([_anchor, -_hu + _col * _stepU * _scale, -_hv + _row * _stepV * _scale] call _fnc_table)
            vectorAdd [0, 0, (_h - _min) * _zScale];
        private _color = if ((_raw select _i) <= 0) then {
            [0.05, 0.2, 0.75, 0.55]
        } else {
            private _t = (_h - _min) / _relief;
            [0.05 + 0.45 * _t, 0.45 + 0.5 * _t, 1, 0.85]
        };
        _particles pushBack [_projector worldToModel (ASLToAGL _posASL), _color];
    };
};
_mesh set ["particles", _particles];

// --- Static lines on the hologram floor: border + grid
private _lines = [];
private _floor = _anchor vectorAdd [0, 0, -0.01];
private _corners = [[-_hu, -_hv], [_hu, -_hv], [_hu, _hv], [-_hu, _hv]] apply {[_floor, _x select 0, _x select 1] call _fnc_table};
for "_i" from 0 to 3 do {
    _lines pushBack [_corners select _i, _corners select ((_i + 1) mod 4), [0.35, 0.85, 1, 0.9], 2];
    // faint beams from the puck's emitter to the corners (tables project from their own top)
    if (getNumber (configOf _projector >> "BPD_HM_portable") == 1) then {
        _lines pushBack [(getPosASL _projector) vectorAdd [0, 0, 0.05], _corners select _i, [0.1, 0.6, 1, 0.15], 1];
    };
};

// World grid lines, clipped to the (possibly rotated) rectangle. Works in table metres.
// Liang-Barsky: clip segment [a,b] to |x| <= hu, |y| <= hv; returns [] or [a', b']
private _fnc_clip = {
    params ["_a", "_b"];
    private _t0 = 0;
    private _t1 = 1;
    private _d = _b vectorDiff _a;
    private _ok = true;
    {
        _x params ["_p", "_q"];
        if (_p == 0) then {
            if (_q < 0) then {_ok = false};
        } else {
            private _t = _q / _p;
            if (_p < 0) then {_t0 = _t0 max _t} else {_t1 = _t1 min _t};
        };
    } forEach [
        [-(_d select 0), (_a select 0) + _hu], [_d select 0, _hu - (_a select 0)],
        [-(_d select 1), (_a select 1) + _hv], [_d select 1, _hv - (_a select 1)]
    ];
    if (!_ok || {_t0 > _t1}) then {[]} else {[_a vectorAdd (_d vectorMultiply _t0), _a vectorAdd (_d vectorMultiply _t1)]}
};
// world [x,y] -> table metres [a,b,0]
private _fnc_local = {
    private _dx = (_this select 0) - (_center select 0);
    private _dy = (_this select 1) - (_center select 1);
    [
        (_dx * (_right select 0) + _dy * (_right select 1)) * _scale,
        (_dx * (_forward select 0) + _dy * (_forward select 1)) * _scale,
        0
    ]
};

private _gridStep = 10000;
{if (_range / _x <= 8) exitWith {_gridStep = _x}} forEach [50, 100, 250, 500, 1000, 2000, 5000, 10000];
private _reach = _spanU + _spanV;
private _labels = [];
{
    private _axis = _x; // 0 = eastings (lines of constant x), 1 = northings
    private _c = _center select _axis;
    for "_g" from (ceil ((_c - _reach) / _gridStep) * _gridStep) to (_c + _reach) step _gridStep do {
        private _wa = if (_axis == 0) then {[_g, (_center select 1) - _reach]} else {[(_center select 0) - _reach, _g]};
        private _wb = if (_axis == 0) then {[_g, (_center select 1) + _reach]} else {[(_center select 0) + _reach, _g]};
        private _seg = [_wa call _fnc_local, _wb call _fnc_local] call _fnc_clip;
        if (_seg isNotEqualTo []) then {
            _seg params ["_sa", "_sb"];
            private _pa = [_floor, _sa select 0, _sa select 1] call _fnc_table;
            private _pb = [_floor, _sb select 0, _sb select 1] call _fnc_table;
            _lines pushBack [_pa, _pb, [0.3, 0.7, 0.9, 0.35], 1];
            _labels pushBack [_pa vectorAdd [0, 0, 0.02], [floor (_g / 100), 3] call CBA_fnc_formatNumber];
        };
    };
} forEach [0, 1];

// North arrow just outside the rectangle, pointing to true north
private _nu = _right select 1;   // world north (0,1) in table axes
private _nv = _forward select 1;
private _tEdge = (if (abs _nu > 0.001) then {_hu / abs _nu} else {1e6}) min (if (abs _nv > 0.001) then {_hv / abs _nv} else {1e6});
private _fnc_northPoint = {
    params ["_dist", ["_side", 0]];
    [_floor, _nu * _dist - _nv * _side, _nv * _dist + _nu * _side] call _fnc_table
};
private _tip = [_tEdge + 0.12] call _fnc_northPoint;
_lines pushBack [[_tEdge + 0.03] call _fnc_northPoint, _tip, [1, 0.3, 0.9, 1], 3];
_lines pushBack [_tip, [_tEdge + 0.08, 0.025] call _fnc_northPoint, [1, 0.3, 0.9, 1], 3];
_lines pushBack [_tip, [_tEdge + 0.08, -0.025] call _fnc_northPoint, [1, 0.3, 0.9, 1], 3];
_mesh set ["north", [_tEdge + 0.18] call _fnc_northPoint];
_mesh set ["lines", _lines];
_mesh set ["gridLabels", _labels];

// --- Place names
private _places = [];
{
    private _p = locationPosition _x;
    if ([_p, _mesh] call BPD_HM_fnc_inArea) then {
        _places pushBack [[_p, _mesh, 0.05] call BPD_HM_fnc_projectPosition, text _x];
    };
} forEach (nearestLocations [_center + [0], ["NameCityCapital", "NameCity", "NameVillage", "NameLocal", "Airport"], _reach * 0.6]);
_mesh set ["places", _places select {(_x select 1) != ""}];

// --- Caption along the table's back edge
private _coverage = if (_range < 1000) then {format ["%1 m", _range]} else {format ["%1 km", _range / 1000]};
_mesh set ["caption", [[_floor, 0, -_hv - 0.14] call _fnc_table,
    format ["HOLOMAP  |  GRID %1  |  %2 across  |  grid lines %3 m", mapGridPosition _center, _coverage, _gridStep]]];

_mesh
