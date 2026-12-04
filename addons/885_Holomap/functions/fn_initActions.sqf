#include "\885_Holomap\script_macros.hpp"
/*
 * ACE actions: deploy from self-interaction / inventory right-click,
 * and a "Holomap" menu on the deployed projector.
 */

// --- Deploy: ACE self-interaction > Equipment
private _deploy = ["BPD_HM_deploy", "Deploy holomap", "\ls\core\addons\holoprojector\data\ui\bountyPuck_ui_ca.paa",
    {[_player] call BPD_HM_fnc_deploy},
    {vehicle _player == _player && {HM_ITEM in (items _player)}}
] call ace_interact_menu_fnc_createAction;
["CAManBase", 1, ["ACE_SelfActions", "ACE_Equipment"], _deploy, true] call ace_interact_menu_fnc_addActionToClass;

// --- Deploy: right-click the item in the inventory
[HM_ITEM, ["CONTAINER", "CLOTHES"], "Deploy holomap", [], "",
    [{true}, {params ["_unit"]; vehicle _unit == _unit}],
    {
        params ["_unit"];
        (findDisplay 602) closeDisplay 2;
        [_unit] call BPD_HM_fnc_deploy;
        false
    },
    false
] call CBA_fnc_addItemContextMenuOption;

// --- Holomap menu on the puck and on every briefing table.
// The menu point sits on top of the object (puck: just above it; table: on the tabletop).
private _root = ["BPD_HM_root", "Holomap", "\ls\core\addons\holoprojector\data\ui\bountyPuck_ui_ca.paa",
    {}, {true}, {}, [],
    {[0, 0, (((boundingBoxReal _target) select 1 select 2) max 0.25) min 1.3]}, 5
] call ace_interact_menu_fnc_createAction;
{[_x, 0, [], _root] call ace_interact_menu_fnc_addActionToClass} forEach HM_CLASSES;

private _children = [
    ["BPD_HM_on", "Power on", "", {[_target, 2, true] call BPD_HM_fnc_setState},
        {!(([_target] call BPD_HM_fnc_getState) select 2)}],
    ["BPD_HM_off", "Power off", "", {[_target, 2, false] call BPD_HM_fnc_setState},
        {([_target] call BPD_HM_fnc_getState) select 2}],
    ["BPD_HM_centreMe", "Centre on me", "", {
        [_target, 0, (getPosASL _player) select [0, 2]] call BPD_HM_fnc_setState;
    }, {true}],
    ["BPD_HM_centreTable", "Centre on table", "", {
        [_target, 0, (getPosASL _target) select [0, 2]] call BPD_HM_fnc_setState;
    }, {true}],
    ["BPD_HM_select", "Select area on map...", "", {[_target] call BPD_HM_fnc_selectArea}, {true}],
    ["BPD_HM_zoomIn", "Zoom in (smaller area)", "", {
        private _ranges = [_target] call BPD_HM_fnc_ranges;
        private _i = ((([_target] call BPD_HM_fnc_getState) select 1) - 1) max 0;
        [_target, 1, _i] call BPD_HM_fnc_setState;
        private _m = _ranges select _i;
        hint format ["Holomap area: %1 across", if (_m < 1000) then {format ["%1 m", _m]} else {format ["%1 km", _m / 1000]}];
    }, {(([_target] call BPD_HM_fnc_getState) select 1) > 0}],
    ["BPD_HM_zoomOut", "Zoom out (larger area)", "", {
        private _ranges = [_target] call BPD_HM_fnc_ranges;
        private _i = ((([_target] call BPD_HM_fnc_getState) select 1) + 1) min (count _ranges - 1);
        [_target, 1, _i] call BPD_HM_fnc_setState;
        private _m = _ranges select _i;
        hint format ["Holomap area: %1 across", if (_m < 1000) then {format ["%1 m", _m]} else {format ["%1 km", _m / 1000]}];
    }, {(([_target] call BPD_HM_fnc_getState) select 1) < (count ([_target] call BPD_HM_fnc_ranges) - 1)}],
    ["BPD_HM_pointerOn", "<t color='#ff66dd'>Start pointer (present)</t>", "", {[_target] call BPD_HM_fnc_pointerToggle},
        {([_target] call BPD_HM_fnc_getState) select 2 && {!(BPD_HM_pointerTarget isEqualTo _target)}}],
    ["BPD_HM_pointerOff", "<t color='#ff66dd'>Stop pointer</t>", "", {[_target] call BPD_HM_fnc_pointerToggle},
        {BPD_HM_pointerTarget isEqualTo _target}],
    ["BPD_HM_centrePointer", "Centre on pointer", "", {
        private _shared = _target getVariable [HM_POINTER, []];
        [_target, 0, _shared select 0] call BPD_HM_fnc_setState;
    }, {
        private _shared = _target getVariable [HM_POINTER, []];
        count _shared == 4 && {serverTime < (_shared select 1)}
    }],
    ["BPD_HM_pack", "<t color='#ffaa44'>Pack up</t>", "", {[_player, _target] call BPD_HM_fnc_pack},
        {getNumber (configOf _target >> "BPD_HM_portable") == 1}]
];
{
    _x params ["_name", "_text", "_icon", "_statement", "_condition"];
    private _action = [_name, _text, _icon, _statement, _condition] call ace_interact_menu_fnc_createAction;
    {[_x, 0, ["BPD_HM_root"], _action] call ace_interact_menu_fnc_addActionToClass} forEach HM_CLASSES;
} forEach _children;
