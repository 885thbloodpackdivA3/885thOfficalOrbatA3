/*
 * Client: add command post settings to the Zeus Enhanced (ZEN) attributes window,
 * so a Zeus can double-click a placed post and edit it like in Eden.
 * Does nothing if ZEN isn't loaded (it's not a hard dependency).
 */
if (!isClass (configFile >> "CfgPatches" >> "zen_attributes")) exitWith {};

private _isCP = {_entity isKindOf "BPD_CommandPost"};

[
    "Object",
    ["Command post name", "Shown in capture announcements, on the HUD and on the map."],
    "zen_attributes_edit",
    nil,
    {
        if (_value != "") then {_entity setVariable ["BPD_CP_name", _value, true]};
    },
    {_entity getVariable ["BPD_CP_name", ""]},
    _isCP,
    90
] call zen_attributes_fnc_addAttribute;

[
    "Object",
    ["Owner", "Hand the post to a side (no announcement). Neutral = nobody holds it."],
    "zen_attributes_combo",
    [[
        ["", ["Neutral", ""], "\A3\ui_f\data\Map\Markers\Military\flag_CA.paa"],
        ["WEST", ["Republic", ""], "\ls\core\addons\data\insignias\republic_ca.paa"],
        ["EAST", ["CIS", ""], "\ls\core\addons\data\insignias\cis_ca.paa"]
    ]],
    {
        if (_value != (_entity getVariable ["BPD_CP_owner", ""])) then {
            [_entity, _value, false] call BPD_CP_fnc_setOwner;
        };
    },
    {_entity getVariable ["BPD_CP_owner", ""]},
    _isCP,
    89
] call zen_attributes_fnc_addAttribute;

[
    "Object",
    ["Capture radius (m)", "Soldiers inside this radius capture the post."],
    "zen_attributes_slider",
    [3, 100, 1, false, 0],
    {_entity setVariable ["BPD_CP_radius", round _value, true]},
    {_entity getVariable ["BPD_CP_radius", 12]},
    _isCP,
    88
] call zen_attributes_fnc_addAttribute;

[
    "Object",
    ["Capture time (s)", "Seconds for one soldier to capture a neutral post. Enemy posts take twice as long."],
    "zen_attributes_slider",
    [5, 300, 1, false, 0],
    {_entity setVariable ["BPD_CP_time", round _value, true]},
    {_entity getVariable ["BPD_CP_time", 20]},
    _isCP,
    87
] call zen_attributes_fnc_addAttribute;

[
    "Object",
    ["Locked", "Locked posts can't be captured."],
    "zen_attributes_toolbox",
    [1, 2, ["No", "Yes"]],
    {_entity setVariable ["BPD_CP_locked", _value, true]},
    {_entity getVariable ["BPD_CP_locked", false]},
    _isCP,
    86
] call zen_attributes_fnc_addAttribute;
