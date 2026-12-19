/* FF_TSI pylons (Faction Forge): a vehicle of this faction spawns with the pylon loadout of its class (FF_pylons[]). A
   loadout already changed by the mission (Eden's pylon editor, scripts) is left alone. */
params ["_v"];
if (!local _v || {!alive _v} || {_v getVariable ["FF_pylonsDone", false]}) exitWith {};
private _want = getArray (configOf _v >> "FF_pylons");
if (count _want == 0) exitWith {};
_v setVariable ["FF_pylonsDone", true];
private _def = (configProperties [configOf _v >> "Components" >> "TransportPylonsComponent" >> "pylons", "isClass _x"]) apply {toLower getText (_x >> "attachment")};
if !(((getPylonMagazines _v) apply {toLower _x}) isEqualTo _def) exitWith {};
[_v, _want] call FF_TSI_fnc_pylonApply;
