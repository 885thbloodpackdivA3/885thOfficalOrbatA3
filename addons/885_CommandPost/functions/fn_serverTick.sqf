/*
 * Server, once a second: work out who is standing on each command post and move its capture meter.
 *
 * BPD_CP_progress runs from -1 (fully CIS) through 0 (neutral) to +1 (fully Republic), as in Battlefront II:
 *  - one side alone inside the radius pushes the meter its way (more soldiers = faster, up to 2x)
 *  - an enemy-held post must first be drained to 0 (neutralised), then filled to the other end (captured)
 *  - both sides inside = contested, the meter freezes
 *  - nobody inside = the meter drifts back to the current owner (half speed)
 * BPD_CP_state: 0 idle, 1 Republic capturing, 2 CIS capturing, 3 contested.
 */

// Pick up posts the init handler missed (Zeus-placed posts don't fire it), every 3 s.
// register skips posts that are already set up.
if (isNil "BPD_CP_nextScan" || {time >= BPD_CP_nextScan}) then {
    BPD_CP_nextScan = time + 3;
    {[_x] call BPD_CP_fnc_register} forEach (allMissionObjects "BPD_CommandPost");
};

{
    private _cp = _x;
    if (isNull _cp) then {continue};

    private _now = time;
    private _dt = ((_now - (_cp getVariable ["BPD_CP_lastTick", _now])) max 0) min 5;
    _cp setVariable ["BPD_CP_lastTick", _now];

    private _owner = _cp getVariable ["BPD_CP_owner", ""];
    private _target = [0, 1, -1] select (["", "WEST", "EAST"] find _owner);
    private _v = _cp getVariable ["BPD_CP_progress", _target];
    private _oldV = _v;
    private _oldState = _cp getVariable ["BPD_CP_state", 0];
    private _state = 0;

    if !(_cp getVariable ["BPD_CP_locked", false]) then {
        private _radius = _cp getVariable ["BPD_CP_radius", 12];
        private _capTime = _cp getVariable ["BPD_CP_time", 20];
        private _pos = getPosASL _cp;

        // Soldiers on foot plus the crews of ground vehicles parked on the post
        private _men = [];
        {
            if (_x isKindOf "CAManBase") then {_men pushBack _x} else {_men append crew _x};
        } forEach (_cp nearEntities [["CAManBase", "LandVehicle"], _radius + 10]);

        private _nW = 0;
        private _nE = 0;
        {
            private _p = getPosASL _x;
            if (
                alive _x
                && {lifeState _x != "INCAPACITATED"}
                && {!(_x getVariable ["ACE_isUnconscious", false])}
                && {(_pos distance2D _p) <= _radius}
                && {abs ((_p select 2) - (_pos select 2)) < 8}
            ) then {
                switch (side _x) do {
                    case west: {_nW = _nW + 1};
                    case east: {_nE = _nE + 1};
                };
            };
        } forEach _men;

        private _rate = _dt / _capTime;
        switch (true) do {
            case (_nW > 0 && {_nE > 0}): {_state = 3};
            case (_nW > 0): {_state = 1; _v = _v + _rate * ((1 + 0.25 * (_nW - 1)) min 2)};
            case (_nE > 0): {_state = 2; _v = _v - _rate * ((1 + 0.25 * (_nE - 1)) min 2)};
            default {
                // Unattended: drift back to the owner
                private _step = _rate * 0.5;
                if (_v < _target) then {_v = (_v + _step) min _target};
                if (_v > _target) then {_v = (_v - _step) max _target};
            };
        };
        _v = (_v max -1) min 1;
    };

    // Ownership changes
    private _newOwner = _owner;
    switch (_owner) do {
        case "WEST": {if (_v <= 0) then {_newOwner = ""; _v = 0}};
        case "EAST": {if (_v >= 0) then {_newOwner = ""; _v = 0}};
        default {
            if (_v >= 1) then {_newOwner = "WEST"};
            if (_v <= -1) then {_newOwner = "EAST"};
        };
    };

    if (_newOwner != _owner) then {
        _cp setVariable ["BPD_CP_progress", _v, true];
        _cp setVariable ["BPD_CP_owner", _newOwner, true];
        // Who did it: the capturer, or (when neutralised) the side that drained it
        private _by = [_newOwner, ["WEST", "EAST"] select (_owner == "WEST")] select (_newOwner == "");
        ["BPD_CP_ownerChanged", [_cp, _newOwner, _owner, _by]] call CBA_fnc_globalEvent;
    } else {
        if (_v != _oldV) then {_cp setVariable ["BPD_CP_progress", _v, true]};
    };
    if (_state != _oldState) then {_cp setVariable ["BPD_CP_state", _state, true]};

    // Hologram hum while one side is capturing / neutralising (not when contested, idle or already full)
    private _loop = _cp getVariable ["BPD_CP_loopSound", objNull];
    private _moving = _state in [1, 2] && {_v != _oldV};
    if (_moving && {isNull _loop}) then {
        _loop = createSoundSource ["BPD_CP_CaptureLoopSound", getPosATL _cp, [], 0];
        _cp setVariable ["BPD_CP_loopSound", _loop];
    };
    if (!_moving && {!isNull _loop}) then {
        deleteVehicle _loop;
        _cp setVariable ["BPD_CP_loopSound", objNull];
    };
} forEach BPD_CP_list;

// Posts deleted by Zeus/script drop out of the list
if (BPD_CP_list findIf {isNull _x} >= 0) then {
    BPD_CP_list = BPD_CP_list select {!isNull _x};
    publicVariable "BPD_CP_list";
};
