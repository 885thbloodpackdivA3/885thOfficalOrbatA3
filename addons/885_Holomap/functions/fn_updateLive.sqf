#include "\885_Holomap\script_macros.hpp"
/*
 * Builds the live layer twice a second: friendly squads, the viewer's own
 * position, and mission markers this client can already see on its map.
 * Viewers on another side than the projector only get terrain.
 */
params ["_projector", "_mesh"];
private _live = createHashMapFromArray [["squads", []], ["ships", []], ["enemies", []], ["you", []], ["icons", []], ["lines", []]];
if (count _mesh == 0) exitWith {_live};

private _side = _projector getVariable [HM_SIDE, west];
if (side group player != _side) exitWith {_live};

private _fnc_inArea = {[_this, _mesh] call BPD_HM_fnc_inArea};
private _sampleStep = (_mesh get "spanU") / (_mesh get "cellsU");

// Altitude above terrain -> height above the hologram surface, true scale, capped
private _scale = _mesh get "scale";
private _fnc_altitude = {
    params ["_alt", "_ceiling"];
    [(_alt * _scale) min _ceiling, if (_alt >= 1000) then {format ["%1 km", (_alt / 1000) toFixed 1]} else {format ["%1 m", round _alt]}]
};
private _fnc_label = {
    params ["_name", "_alt"];
    if (_alt == "") then {_name} else {format ["%1  (%2)", _name, _alt]}
};

// Map markers: NATO for troops, vehicles and enemies; JLTS GAR / CIS only for capital ships
// (third argument true), falling back to NATO when JLTS isn't loaded.
// Kind is one of: inf, motor, mech, armor, air, plane, uav, naval, installation, unknown.
if (isNil "BPD_HM_jltsMarkers") then {
    BPD_HM_jltsMarkers = fileExists "\MRC\JLTS\Core_mod\data\markers\gar_inf.paa"
        && {fileExists "\MRC\JLTS\Core_mod_droids\data\markers\cis_inf.paa"};
};
private _fnc_marker = {
    params ["_kind", "_gar", ["_jlts", false]];
    if (_jlts && BPD_HM_jltsMarkers) exitWith {
        if (_gar) then {format ["\MRC\JLTS\Core_mod\data\markers\gar_%1.paa", _kind]}
        else {format ["\MRC\JLTS\Core_mod_droids\data\markers\cis_%1.paa", _kind]}
    };
    private _nato = createHashMapFromArray [["motor", "motor_inf"], ["mech", "mech_inf"]];
    format ["\A3\ui_f\data\map\markers\nato\%1_%2.paa", ["o", "b"] select _gar, _nato getOrDefault [_kind, _kind]]
};
private _fnc_vehKind = {
    params ["_v"];
    switch (true) do {
        case (unitIsUAV _v): {"uav"};
        case (_v isKindOf "Plane"): {"plane"};
        case (_v isKindOf "Helicopter"): {"air"};
        case (_v isKindOf "Tank"): {"armor"};
        case (_v isKindOf "Wheeled_APC_F"): {"mech"};
        case (_v isKindOf "Car"): {"motor"};
        case (_v isKindOf "Ship"): {"naval"};
        case (_v isKindOf "StaticWeapon"): {"installation"};
        case (_v isKindOf "CAManBase"): {"inf"};
        default {"unknown"};
    }
};
// the projector's own side counts as GAR unless it is OPFOR
private _ownGar = _side != east;

// --- Friendly forces: one icon per crewed vehicle (typed, aircraft at altitude),
// and one infantry icon per group whose leader is on foot.
// Entry: [top, foot, icon, label, color]
private _squads = [];
private _myGroup = group player;
private _seen = [];
private _airCeiling = (_mesh get "width") * 0.35;
{
    private _grp = _x;
    if (side _grp == _side) then {
        private _color = if (_grp == _myGroup) then {[1, 0.8, 0.2, 1]} else {[0.35, 0.75, 1, 1]};
        {
            private _veh = vehicle _x;
            if (_veh != _x && {alive _veh} && {!(_veh in _seen)} && {(_veh getVariable ["IPMCS_type", ""]) == ""}) then {
                _seen pushBack _veh;
                private _pos = getPosASL _veh;
                if (_pos call _fnc_inArea) then {
                    private _kind = [_veh] call _fnc_vehKind;
                    private _altAGL = (getPosATL _veh) select 2;
                    private _lift = 0;
                    private _altText = "";
                    if (_veh isKindOf "Air" && {_altAGL > 5}) then {
                        ([_altAGL, _airCeiling] call _fnc_altitude) params ["_h", "_t"];
                        _lift = _h;
                        _altText = _t;
                    };
                    _squads pushBack [
                        [_pos, _mesh, 0.07 + _lift] call BPD_HM_fnc_projectPosition,
                        [_pos, _mesh, 0] call BPD_HM_fnc_projectPosition,
                        [_kind, _ownGar] call _fnc_marker,
                        [format ["%1 - %2", groupId _grp, getText (configOf _veh >> "displayName")], _altText] call _fnc_label,
                        _color
                    ];
                };
            };
        } forEach units _grp;

        private _leader = leader _grp;
        if (alive _leader && {vehicle _leader == _leader} && {(getPosASL _leader) call _fnc_inArea}) then {
            _squads pushBack [
                [getPosASL _leader, _mesh, 0.07] call BPD_HM_fnc_projectPosition,
                [getPosASL _leader, _mesh, 0] call BPD_HM_fnc_projectPosition,
                ["inf", _ownGar] call _fnc_marker,
                groupId _grp,
                _color
            ];
        };
    };
    if (count _squads >= HM_MAX_SQUADS) exitWith {};
} forEach allGroups;
_live set ["squads", _squads];

// --- IPM Capital Ships (optional mod, read at runtime: no dependency).
// Friendly ships always; enemy ships once the projector's side has spotted them.
// Ships jumping through hyperspace or already dying are left out.
// Entry: [top, foot, headingTip, color, label, altitude text]
private _ships = [];
// Republic ships get the Republic cog, Separatist ships the CIS hexagon: by IPM faction first,
// then by side (WEST = GAR, EAST = CIS), then friend/foe.
private _fnc_shipIcon = {
    params ["_faction", "_shipSide", "_friendly"];
    private _gar = switch (true) do {
        case ("republic" in _faction || {"gar" in _faction}): {true};
        case ("cis" in _faction || {"separatist" in _faction} || {"confed" in _faction}): {false};
        case (_shipSide isEqualTo west): {true};
        case (_shipSide isEqualTo east): {false};
        default {_friendly};
    };
    // Republic cog / Separatist hexagon, shipped in this addon (white, tinted when drawn)
    ["\885_Holomap\data\cis_ship_ca.paa", "\885_Holomap\data\gar_ship_ca.paa"] select _gar
};
if (!isNil "IPMCS_ships") then {
    private _shipCeiling = (_mesh get "width") * 0.45;
    {
        private _core = _x;
        if (!isNull _core) then {
            private _st = _core getVariable ["IPMCS_st", [1, 1, 0, 0]];
            private _jt = _core getVariable ["IPMCS_jumpTo", []];
            private _jumping = count _jt > 3 && {serverTime > (_jt select 2)} && {serverTime < (_jt select 3)};
            private _shipSide = _core getVariable ["IPMCS_side", sideUnknown];
            private _friendly = if (!isNil "IPMCS_fnc_isEnemy") then {
                !([_side, _shipSide] call IPMCS_fnc_isEnemy)
            } else {
                _shipSide isEqualType west && {_shipSide == _side || {(_side getFriend _shipSide) >= 0.6}}
            };
            private _pos = getPosASL _core;
            if ((_st select 3) < 2 && {!_jumping}
                && {_friendly || {(_side knowsAbout _core) >= HM_ENEMY_KNOWS}}
                && {_pos call _fnc_inArea}) then {
                private _hull = "";
                private _faction = "";
                if (!isNil "IPMCS_fnc_shipData") then {
                    private _d = [_core getVariable ["IPMCS_type", ""]] call IPMCS_fnc_shipData;
                    _faction = toLowerANSI (_d getOrDefault ["faction", ""]);
                    private _max = _d getOrDefault ["hullHP", 0];
                    if (_max > 0) then {_hull = format ["  hull %1", round (((_st select 0) / _max) * 100 max 0 min 100)] + "%"};
                };
                private _alt = ((getPosATL _core) select 2) max 0;
                ([_alt, _shipCeiling] call _fnc_altitude) params ["_h", "_altText"];
                private _top = [_pos, _mesh, 0.1 + _h] call BPD_HM_fnc_projectPosition;
                // heading: a short line toward where the bow points, on the map's own axes
                private _dir = getDir _core;
                private _ahead = _pos vectorAdd [sin _dir * (_mesh get "range") * 0.05, cos _dir * (_mesh get "range") * 0.05, 0];
                private _tip = [_ahead, _mesh, 0] call BPD_HM_fnc_projectPosition;
                _tip set [2, _top select 2];
                _ships pushBack [
                    _top,
                    [_pos, _mesh, 0] call BPD_HM_fnc_projectPosition,
                    _tip,
                    if (_friendly) then {[0.45, 0.72, 1, 1]} else {[1, 0.35, 0.3, 1]},
                    format ["%1%2", _core getVariable ["IPMCS_name", "Capital ship"], _hull],
                    format ["ALT %1", _altText],
                    [_faction, _shipSide, _friendly] call _fnc_shipIcon
                ];
            };
        };
    } forEach IPMCS_ships;
};
_live set ["ships", _ships];

// --- Spotted enemies: only what the projector's side actually knows, drawn at the
// position it *thinks* they are (best estimate among friendly groups), fading out
// HM_ENEMY_MEMORY seconds after last sighting. No knowledge = not shown.
private _leaders = (allGroups select {side _x == _side && {alive leader _x}}) apply {leader _x};
private _enemies = [];
{
    private _grp = _x;
    if (side _grp != civilian && {(_side getFriend side _grp) < 0.6}) then {
        {
            private _target = vehicle _x;
            if (alive _x && {(_side knowsAbout _target) >= HM_ENEMY_KNOWS}) exitWith {
                private _pos = [];
                private _err = 1e10;
                private _seen = -1;
                {
                    private _k = _x targetKnowledge _target;
                    if (_k select 0) then {
                        _seen = _seen max (_k select 2);
                        if ((_k select 5) < _err) then {_err = _k select 5; _pos = _k select 6;};
                    };
                } forEach _leaders;
                private _age = time - _seen;
                if (count _pos >= 2 && {_seen >= 0} && {_age <= HM_ENEMY_MEMORY} && {_pos call _fnc_inArea}) then {
                    private _kind = [_target] call _fnc_vehKind;
                    if (_kind == "unknown" && {_target isKindOf "LandVehicle"}) then {_kind = "motor"};
                    if (_kind == "unknown" && {_target isKindOf "Air"}) then {_kind = "air"};
                    // enemies are CIS unless they are BLUFOR (e.g. when the projector belongs to OPFOR)
                    private _icon = [_kind, side _grp == west] call _fnc_marker;
                    private _alpha = linearConversion [HM_ENEMY_MEMORY * 0.5, HM_ENEMY_MEMORY, _age, 1, 0.25, true];
                    private _label = if (_age < 10) then {"ENEMY"} else {format ["ENEMY %1s ago", round _age]};
                    _enemies pushBack [
                        [_pos, _mesh, 0.07] call BPD_HM_fnc_projectPosition,
                        [_pos, _mesh, 0] call BPD_HM_fnc_projectPosition,
                        _icon,
                        [1, 0.25, 0.2, _alpha],
                        _label
                    ];
                };
            };
        } forEach units _grp;
    };
    if (count _enemies >= HM_MAX_ENEMIES) exitWith {};
} forEach allGroups;
_live set ["enemies", _enemies];

// --- YOU
if ((getPosASL player) call _fnc_inArea) then {
    _live set ["you", [[getPosASL player, _mesh, 0.02] call BPD_HM_fnc_projectPosition, getDir player]];
};

// --- Mission markers (icons + polylines), using normal marker visibility on this client
private _icons = [];
private _lines = [];
private _cache = BPD_HM_iconCache;
{
    private _marker = _x;
    private _alpha = markerAlpha _marker;
    if (_alpha > 0) then {
        private _colorName = markerColor _marker;
        private _type = markerType _marker;
        private _color = _cache getOrDefault [[_type, _colorName], []];
        if (_color isEqualTo []) then {
            private _cfg = if (_colorName == "Default") then {configFile >> "CfgMarkers" >> _type >> "color"} else {configFile >> "CfgMarkerColors" >> _colorName >> "color"};
            _color = (getArray _cfg) apply {if (_x isEqualType "") then {call compile _x} else {_x}};
            if (count _color < 4) then {_color = [1, 1, 1, 1]};
            _cache set [[_type, _colorName], _color];
        };
        _color = +_color;
        _color set [3, _alpha];

        switch (markerShape _marker) do {
            case "ICON": {
                private _pos = markerPos _marker;
                if (_pos call _fnc_inArea && {count _icons < HM_MAX_MARKERS}) then {
                    private _icon = if (_type in ["", "Empty"]) then {""} else {getText (configFile >> "CfgMarkers" >> _type >> "icon")};
                    _icons pushBack [[_pos, _mesh, 0.04] call BPD_HM_fnc_projectPosition, _icon, _color, markerText _marker, markerDir _marker];
                };
            };
            case "POLYLINE": {
                private _poly = markerPolyline _marker;
                for "_i" from 0 to (count _poly - 4) step 2 do {
                    private _a = [_poly select _i, _poly select (_i + 1)];
                    private _b = [_poly select (_i + 2), _poly select (_i + 3)];
                    if (_a call _fnc_inArea && {_b call _fnc_inArea} && {count _lines < HM_MAX_LINE_SEGMENTS}) then {
                        // split long strokes so they follow the terrain instead of cutting through hills
                        private _pieces = (ceil ((_a distance2D _b) / _sampleStep)) max 1;
                        private _last = [_a, _mesh, 0.015] call BPD_HM_fnc_projectPosition;
                        for "_k" from 1 to _pieces do {
                            private _p = _a vectorAdd ((_b vectorDiff _a) vectorMultiply (_k / _pieces));
                            private _next = [_p, _mesh, 0.015] call BPD_HM_fnc_projectPosition;
                            _lines pushBack [_last, _next, _color];
                            _last = _next;
                        };
                    };
                };
            };
        };
    };
} forEach allMapMarkers;
_live set ["icons", _icons];
_live set ["lines", _lines];

_live
