/*
 * Is a world position inside the holomap's (possibly rotated) rectangle?
 * 0: world position [x,y(,z)], 1: mesh
 */
params ["_world", "_mesh"];
private _center = _mesh get "center";
private _r = _mesh get "right";
private _f = _mesh get "forward";
private _dx = (_world select 0) - (_center select 0);
private _dy = (_world select 1) - (_center select 1);
abs (_dx * (_r select 0) + _dy * (_r select 1)) <= (_mesh get "spanU") / 2
    && {abs (_dx * (_f select 0) + _dy * (_f select 1)) <= (_mesh get "spanV") / 2}
