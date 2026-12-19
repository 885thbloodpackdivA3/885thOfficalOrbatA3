/*
 * Client, four times a second:
 *  - redraw posts whose owner, capture meter, pulse phase or this player's side changed
 *    (also covers JIP and Zeus-placed posts)
 *  - drop markers of deleted posts
 *  - show the capture logo (fills up with progress) while the player stands on a post
 */
private _list = missionNamespace getVariable ["BPD_CP_list", []];
private _me = str (side group player);
private _dim = (floor (diag_tickTime * 2)) mod 2 == 1; // pulse: 0.5 s bright, 0.5 s dim

{
    private _cp = _x;
    if (isNull _cp) then {continue};
    private _capturing = (_cp getVariable ["BPD_CP_state", 0]) in [1, 2];
    private _key = [
        _cp getVariable ["BPD_CP_owner", ""], _me, _cp getVariable ["BPD_CP_id", -1], getPosATL _cp,
        round ((_cp getVariable ["BPD_CP_progress", 0]) * 40), _capturing && _dim,
        _cp getVariable ["BPD_CP_name", ""], _cp getVariable ["BPD_CP_radius", 12] // redraw map marker after Zeus edits
    ];
    if !(_key isEqualTo (_cp getVariable ["BPD_CP_visKey", []])) then {
        _cp setVariable ["BPD_CP_visKey", _key];
        [_cp, _dim] call BPD_CP_fnc_applyVisuals;
    };
} forEach _list;

{
    if (isNull _y || {!(_y in _list)}) then {
        deleteMarkerLocal format ["BPD_CP_mk_%1", _x];
        deleteMarkerLocal format ["BPD_CP_area_%1", _x];
        BPD_CP_markers deleteAt _x;
    };
} forEach +BPD_CP_markers;

// ---- Capture logo
private _disp = findDisplay 46;
if (isNull _disp) exitWith {};
private _hud = uiNamespace getVariable ["BPD_CP_hudLogo", []];
// Capture logo: a grey faction logo with a coloured copy on top that fills from the bottom up
// (the coloured copy sits in a controls group whose height = capture progress, which clips it).
if (_hud isEqualTo [] || {isNull (_hud select 0)}) then {
    private _h = safeZoneH * 0.11;
    private _w = _h * 3 / 4; // square on screen
    // Right side of the screen, below where hints appear
    private _lx = safeZoneX + safeZoneW - _w - safeZoneW * 0.03;
    private _ly = safeZoneY + safeZoneH * 0.35;
    private _back = _disp ctrlCreate ["RscPicture", -1];
    _back ctrlSetPosition [_lx, _ly, _w, _h];
    private _grp = _disp ctrlCreate ["RscControlsGroupNoScrollbars", -1];
    _grp ctrlSetPosition [_lx, _ly + _h, _w, 0];
    private _fill = _disp ctrlCreate ["RscPicture", -1, _grp];
    _fill ctrlSetPosition [0, -_h, _w, _h];
    private _txt = _disp ctrlCreate ["RscStructuredText", -1];
    // Text under the logo, right-aligned to the logo's right edge
    private _tw = 0.5;
    _txt ctrlSetPosition [_lx + _w - _tw, _ly + _h + 0.005, _tw, 0.08];
    {_x ctrlCommit 0; _x ctrlShow false} forEach [_back, _grp, _fill, _txt];
    _hud = [_txt, _back, _grp, _fill, [_lx, _ly, _w, _h]];
    uiNamespace setVariable ["BPD_CP_hudLogo", _hud];
};
_hud params ["_txt", "_back", "_grp", "_fill", "_geo"];
_geo params ["_lx", "_ly", "_lw", "_lh"];
private _ctrls = [_txt, _back, _grp, _fill];

private _unit = vehicle player;
private _here = objNull;
if (alive player) then {
    {
        if (!isNull _x && {(_x distance2D _unit) <= (_x getVariable ["BPD_CP_radius", 12])} && {abs (((getPosASL _x) select 2) - ((getPosASL _unit) select 2)) < 8}) exitWith {_here = _x};
    } forEach _list;
};

if (isNull _here) exitWith {
    {_x ctrlShow false} forEach _ctrls;
};

private _owner = _here getVariable ["BPD_CP_owner", ""];
private _v = _here getVariable ["BPD_CP_progress", 0];
private _state = _here getVariable ["BPD_CP_state", 0];
private _name = _here getVariable ["BPD_CP_name", "Command Post"];
private _colors = [[1, 1, 1, 1], [0.25, 0.55, 1, 1], [1, 0.2, 0.15, 1]];

// Logo of whichever side the meter leans to (or the side starting to capture from neutral),
// filled to the meter's level in that side's colour
private _p = abs _v;
private _logoSide = switch (true) do {
    case (_p > 0.02): {["EAST", "WEST"] select (_v > 0)};
    case (_state == 1): {"WEST"};
    case (_state == 2): {"EAST"};
    default {_owner};
};
if (_logoSide == "") then {
    {_x ctrlShow false} forEach [_back, _grp, _fill];
} else {
    private _logo = ["\ls\core\addons\data\insignias\cis_ca.paa", "\ls\core\addons\data\insignias\republic_ca.paa"] select (_logoSide == "WEST");
    private _col = +(_colors select ([_logoSide] call BPD_CP_fnc_relation));
    if (_dim && {_state in [1, 2]}) then {_col set [3, 0.6]}; // pulse while capturing
    _back ctrlSetText _logo;
    _back ctrlSetTextColor [0.55, 0.55, 0.55, 0.4];
    _fill ctrlSetText _logo;
    _fill ctrlSetTextColor _col;
    _grp ctrlSetPosition [_lx, _ly + _lh * (1 - _p), _lw, _lh * _p];
    _grp ctrlCommit 0;
    _fill ctrlSetPosition [0, -_lh * (1 - _p), _lw, _lh];
    _fill ctrlCommit 0;
    {_x ctrlShow true} forEach [_back, _grp, _fill];
};

private _ownerName = [_owner] call BPD_CP_fnc_sideName;
private _status = switch (_state) do {
    case 3: {"CONTESTED"};
    case 1;
    case 2: {
        private _cap = ["EAST", "WEST"] select (_state == 1);
        private _who = toUpper ([_cap] call BPD_CP_fnc_sideName);
        switch (true) do {
            case (_owner == _cap): {format ["%1 SECURING", _who]};
            case (_owner != ""): {format ["%1 NEUTRALIZING", _who]};
            default {format ["%1 CAPTURING", _who]};
        };
    };
    default {
        if (_here getVariable ["BPD_CP_locked", false]) then {"LOCKED"} else {
            if (_owner == "") then {"NEUTRAL"} else {format ["HELD BY %1", toUpper _ownerName]};
        };
    };
};
private _hex = ["#FFFFFF", "#4D8CFF", "#FF3326"] select ([_owner] call BPD_CP_fnc_relation);
_txt ctrlSetStructuredText parseText format [
    "<t align='right' shadow='2' size='1.1' color='%3'>%1</t><br/><t align='right' shadow='2' size='0.85'>%2</t>",
    toUpper _name, _status, _hex
];
_txt ctrlShow true;
