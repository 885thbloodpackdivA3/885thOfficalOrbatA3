#include "\885_Holomap\script_macros.hpp"
/*
 * Presenter side, 10x a second: finds where the centre of the screen meets the
 * hologram terrain and shares that world position (throttled).
 * Shared value: [worldPos [x,y], serverTime expiry, name, UID]
 */
private _projector = BPD_HM_pointerTarget;
if (isNull _projector) exitWith {};

private _mesh = BPD_HM_mesh;
if (!alive _projector || {_projector != BPD_HM_current} || {count _mesh == 0}) exitWith {
    // walked away or table switched off
    [_projector] call BPD_HM_fnc_pointerToggle;
};

private _from = AGLToASL (positionCameraToWorld [0, 0, 0]);
private _dir = (AGLToASL (positionCameraToWorld [0, 0, 1])) vectorDiff _from;

private _anchor = _mesh get "anchor";
private _center = _mesh get "center";
private _scale = _mesh get "scale";
private _right = _mesh get "right";
private _forward = _mesh get "forward";
private _hu = (_mesh get "spanU") / 2;
private _hv = (_mesh get "spanV") / 2;
private _zLow = (_anchor select 2) - 0.01;
private _zHigh = (_anchor select 2) + (_mesh get "relief") + 0.01;

// Table-space point -> world [x,y], or [] when outside the map rectangle
private _fnc_toWorld = {
    private _ax = (_this select 0) - (_anchor select 0);
    private _ay = (_this select 1) - (_anchor select 1);
    private _u = (_ax * (_right select 0) + _ay * (_right select 1)) / _scale;
    private _v = (_ax * (_forward select 0) + _ay * (_forward select 1)) / _scale;
    if (abs _u > _hu || {abs _v > _hv}) then {[]} else {
        [
            (_center select 0) + (_right select 0) * _u + (_forward select 0) * _v,
            (_center select 1) + (_right select 1) * _u + (_forward select 1) * _v
        ]
    }
};
// Is this table-space point below the hologram surface?
private _fnc_below = {
    private _w = _this call _fnc_toWorld;
    if (_w isEqualTo []) exitWith {false};
    (_this select 2) <= (([_w, _mesh, 0] call BPD_HM_fnc_projectPosition) select 2)
};

private _hit = [];
if ((_dir select 2) < -0.001) then {
    // only march through the slab between the hologram floor and its highest hill
    private _tEnter = (((_from select 2) - _zHigh) / -(_dir select 2)) max 0;
    private _tExit = (((_from select 2) - _zLow) / -(_dir select 2)) min 12;
    if (_tExit > _tEnter) then {
        private _steps = 40;
        private _dt = (_tExit - _tEnter) / _steps;
        private _prev = _tEnter;
        for "_i" from 1 to _steps do {
            private _t = _tEnter + _i * _dt;
            if ((_from vectorAdd (_dir vectorMultiply _t)) call _fnc_below) exitWith {
                // refine between the last miss and this hit
                private _lo = _prev;
                private _hi = _t;
                for "_k" from 1 to 6 do {
                    private _mid = (_lo + _hi) / 2;
                    if ((_from vectorAdd (_dir vectorMultiply _mid)) call _fnc_below) then {_hi = _mid} else {_lo = _mid};
                };
                _hit = (_from vectorAdd (_dir vectorMultiply _hi)) call _fnc_toWorld;
            };
            _prev = _t;
        };
    };
};

BPD_HM_pointerLocal = _hit;
if (_hit isEqualTo []) exitWith {};

// share it: on noticeable movement, or as a keep-alive
private _shared = _projector getVariable [HM_POINTER, []];
private _moved = count _shared < 1 || {((_shared select 0) distance2D _hit) > ((_hu max _hv) / 100)};
if (_moved || {time >= BPD_HM_pointerNextSend}) then {
    if (time >= BPD_HM_pointerNextSend - HM_POINTER_RESEND + 0.15) then {
        BPD_HM_pointerNextSend = time + HM_POINTER_RESEND;
        _projector setVariable [HM_POINTER, [_hit, serverTime + HM_POINTER_TIMEOUT, name player, getPlayerUID player], true];
    };
};
