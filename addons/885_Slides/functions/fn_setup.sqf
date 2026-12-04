/*
 * Turn an object into a briefing slide screen. Run on EVERY machine
 * (an object's init field does that; BPD_SlideScreen calls it for you).
 *
 * [screen, slides, selection] call BPD_SL_fnc_setup;
 *   slides    - array of image paths, or [pattern, count] where %1 = slide number
 *   selection - hidden selection name or index (default 0 = billboard face)
 *
 * Any retexturable object works, e.g. a plain vanilla billboard's init field:
 *   [this, ["slides\Slide%1.jpg", 12]] call BPD_SL_fnc_setup;
 */
params [["_screen", objNull, [objNull]], ["_slides", [], [[]]], ["_sel", 0, ["", 0]]];
if (isNull _screen) exitWith {};

if (count _slides == 2 && {(_slides select 0) isEqualType ""} && {(_slides select 1) isEqualType 0}) then {
    _slides params ["_pattern", "_count"];
    _slides = [];
    for "_i" from 1 to _count do { _slides pushBack format [_pattern, _i] };
};

_screen setVariable ["BPD_SL_slides", _slides];
_screen setVariable ["BPD_SL_sel", _sel];
if (_slides isEqualTo []) exitWith {};

// Server puts slide 1 up once. Clients that join later get the current
// slide automatically (setObjectTextureGlobal is synced to JIP).
if (isServer && {isNil {_screen getVariable "BPD_SL_index"}}) then {
    [_screen, 0] call BPD_SL_fnc_show;
};

if (!hasInterface || {_screen getVariable ["BPD_SL_actions", false]}) exitWith {};
_screen setVariable ["BPD_SL_actions", true];
if (isNil "BPD_SL_screens") then { BPD_SL_screens = [] };
BPD_SL_screens pushBackUnique _screen;

// Scroll-menu actions (the screen is too big for a sensible ACE point)
private _r = 25;
_screen addAction ["<t color='#66ccff'>Take control of slides</t>",
    { [_this select 0] call BPD_SL_fnc_takeControl }, nil, 6, false, true, "",
    "[_target] call BPD_SL_fnc_canTake", _r];
_screen addAction ["Next slide  <t color='#999999'>(Page Down)</t>",
    { [_this select 0, 1] call BPD_SL_fnc_step }, nil, 5.9, false, false, "",
    "[_target] call BPD_SL_fnc_isBriefer", _r];
_screen addAction ["Previous slide  <t color='#999999'>(Page Up)</t>",
    { [_this select 0, -1] call BPD_SL_fnc_step }, nil, 5.8, false, false, "",
    "[_target] call BPD_SL_fnc_isBriefer", _r];
_screen addAction ["First slide",
    { [_this select 0, 0] call BPD_SL_fnc_show; hintSilent "Slide 1"; }, nil, 5.7, false, false, "",
    "[_target] call BPD_SL_fnc_isBriefer", _r];
_screen addAction ["Blank screen",
    { [_this select 0, -1] call BPD_SL_fnc_show }, nil, 5.6, false, true, "",
    "[_target] call BPD_SL_fnc_isBriefer && {(_target getVariable ['BPD_SL_index', 0]) >= 0}", _r];
_screen addAction ["Unblank screen",
    { [_this select 0, 0] call BPD_SL_fnc_step }, nil, 5.6, false, true, "",
    "[_target] call BPD_SL_fnc_isBriefer && {(_target getVariable ['BPD_SL_index', 0]) < 0}", _r];
_screen addAction ["<t color='#ffaa44'>Release slide control</t>",
    { (_this select 0) setVariable ["BPD_SL_briefer", [], true]; hintSilent "Slide control released."; },
    nil, 5.5, false, true, "", "[_target] call BPD_SL_fnc_isBriefer", _r];
