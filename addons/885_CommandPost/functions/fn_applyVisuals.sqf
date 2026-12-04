/*
 * Client: colour one command post's hologram and map marker for this player.
 * Hologram works like Battlefront II: the insignia of whichever side the capture meter leans to
 * (Republic / CIS) glows with a strength that follows the meter. While neutralising, the old owner's logo
 * fades out; while capturing, the new side's logo fades in and is fully lit once captured. It pulses
 * while someone is actively capturing. Blue = friendly, red = enemy (per player: setObjectTexture is local).
 *
 * Arguments:
 *   0: command post <OBJECT>
 *   1: pulse phase, true = dim half of the pulse <BOOL> (default false)
 */
params ["_cp", ["_dim", false]];
private _owner = _cp getVariable ["BPD_CP_owner", ""];
private _rel = [_owner] call BPD_CP_fnc_relation;

private _v = _cp getVariable ["BPD_CP_progress", 0];
private _lean = ["EAST", "WEST"] select (_v >= 0);
private _strength = abs _v;
private _alpha = [0, 0.15 + 0.6 * _strength] select (_strength > 0.02);
if (_dim && {(_cp getVariable ["BPD_CP_state", 0]) in [1, 2]}) then {_alpha = _alpha * 0.45};
private _rgb = [[1, 1, 1], [0, 0.25, 1], [1, 0, 0]] select ([_lean] call BPD_CP_fnc_relation);
private _tex = format ["#(argb,8,8,3)color(%1,%2,%3,%4,ca)", _rgb select 0, _rgb select 1, _rgb select 2, (round (_alpha * 100)) / 100];
_cp setObjectTexture [1, ["", _tex] select (_lean == "WEST" && {_alpha > 0})];
_cp setObjectTexture [2, ["", _tex] select (_lean == "EAST" && {_alpha > 0})];

// Map marker: flag + capture circle
private _id = _cp getVariable ["BPD_CP_id", -1];
if (_id < 0) exitWith {};
private _mk = format ["BPD_CP_mk_%1", _id];
private _area = format ["BPD_CP_area_%1", _id];
private _color = ["ColorWhite", "ColorBlue", "ColorRed"] select _rel;
private _radius = _cp getVariable ["BPD_CP_radius", 12];

if (markerType _mk == "") then {
    createMarkerLocal [_area, getPosATL _cp];
    _area setMarkerShapeLocal "ELLIPSE";
    _area setMarkerBrushLocal "SolidBorder";
    _area setMarkerAlphaLocal 0.35;
    createMarkerLocal [_mk, getPosATL _cp];
    _mk setMarkerTypeLocal "mil_flag";
    BPD_CP_markers set [_id, _cp];
};
_area setMarkerPosLocal getPosATL _cp;
_area setMarkerSizeLocal [_radius, _radius];
_area setMarkerColorLocal _color;
_mk setMarkerPosLocal getPosATL _cp;
_mk setMarkerColorLocal _color;
_mk setMarkerTextLocal (_cp getVariable ["BPD_CP_name", "Command Post"]);
