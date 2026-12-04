// Client keybinds for presenting. Defaults are Page Down / Page Up, which is
// what presentation clickers send. Rebind under Options > Controls > Configure Addons.
if (!hasInterface) exitWith {};
if (isNil "BPD_SL_screens") then { BPD_SL_screens = [] };

["885th Briefing Slides", "BPD_SL_next", ["Next slide", "Only while you are presenting on a slide screen"],
    { [1] call BPD_SL_fnc_keyStep }, {}, [0xD1, [false, false, false]]] call CBA_fnc_addKeybind;
["885th Briefing Slides", "BPD_SL_prev", ["Previous slide", "Only while you are presenting on a slide screen"],
    { [-1] call BPD_SL_fnc_keyStep }, {}, [0xC9, [false, false, false]]] call CBA_fnc_addKeybind;
