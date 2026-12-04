/*
 * Maps a world position onto the hologram (ASL), sitting on the sampled terrain.
 * The map may be rotated with its table: u runs along the table's right, v along its front.
 * 0: world position [x,y(,z)], 1: mesh, 2: height above the hologram surface (m)
 */
params ["_world", "_mesh", ["_raise", 0.03]];
private _center = _mesh get "center";
private _r = _mesh get "right";
private _f = _mesh get "forward";
private _spanU = _mesh get "spanU";
private _spanV = _mesh get "spanV";
private _cellsU = _mesh get "cellsU";
private _cellsV = _mesh get "cellsV";

private _dx = (_world select 0) - (_center select 0);
private _dy = (_world select 1) - (_center select 1);
private _u = _dx * (_r select 0) + _dy * (_r select 1);
private _v = _dx * (_f select 0) + _dy * (_f select 1);

private _gx = (((_u / _spanU + 0.5) * _cellsU) max 0) min _cellsU;
private _gy = (((_v / _spanV + 0.5) * _cellsV) max 0) min _cellsV;
private _col = (floor _gx) min (_cellsU - 1);
private _row = (floor _gy) min (_cellsV - 1);
private _tx = _gx - _col;
private _ty = _gy - _row;
private _heights = _mesh get "heights";
private _i = _row * (_cellsU + 1) + _col;
private _sw = _heights select _i;
private _se = _heights select (_i + 1);
private _nw = _heights select (_i + _cellsU + 1);
private _ne = _heights select (_i + _cellsU + 2);
private _h = (_sw * (1 - _tx) + _se * _tx) * (1 - _ty) + (_nw * (1 - _tx) + _ne * _tx) * _ty;

private _scale = _mesh get "scale";
(_mesh get "anchor")
    vectorAdd ([_r select 0, _r select 1, 0] vectorMultiply (_u * _scale))
    vectorAdd ([_f select 0, _f select 1, 0] vectorMultiply (_v * _scale))
    vectorAdd [0, 0, (_h - (_mesh get "minHeight")) * (_mesh get "zScale") + _raise]
