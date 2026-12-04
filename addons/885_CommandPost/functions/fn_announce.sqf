/*
 * Client: Battlefront-style announcement when a command post changes hands
 * (CBA event "BPD_CP_ownerChanged", raised by the server).
 *
 * Arguments:
 *   0: command post <OBJECT>
 *   1: new owner "WEST" / "EAST" / "" (neutral)
 *   2: old owner
 *   3: side that caused it (capturer, or the side that neutralised it)
 *
 * Voice: on a capture, Republic players hear the BF2 clone officer and CIS players the droid officer
 * ("we've captured a command post" / "the enemy has captured a command post"). Built into the addon.
 * A mission can override or add lines with these classes in its description.ext CfgSounds:
 *   BPD_CP_Captured     - we captured a post
 *   BPD_CP_EnemyCaptured- the enemy captured a post
 *   BPD_CP_Lost         - our post was neutralised (no built-in line)
 *   BPD_CP_Neutralized  - we neutralised an enemy post (no built-in line)
 * e.g. class BPD_CP_Lost {name = "BPD_CP_Lost"; sound[] = {"sounds\cp_lost.ogg", 1, 1}; titles[] = {};};
 */
params ["_cp", "_new", "_old", "_by"];
if (!hasInterface) exitWith {};

private _name = if (isNull _cp) then {"A command post"} else {_cp getVariable ["BPD_CP_name", "A command post"]};
private _byName = [_by] call BPD_CP_fnc_sideName;
private _oldName = [_old] call BPD_CP_fnc_sideName;
private _me = str (side group player);
if !(_me in ["WEST", "EAST"]) then {_me = str playerSide};
private _combatant = _me in ["WEST", "EAST"];

private ["_title", "_text", "_template", "_sound"];
if (_new == "") then {
    _text = format ["%1 has been neutralized by %2. %3 lost control of it.", _name, _byName, _oldName];
    switch (true) do {
        case (!_combatant): {_title = "COMMAND POST NEUTRALIZED"; _template = "BPD_CP_Neutral"; _sound = ""};
        case (_old == _me): {_title = "WE'VE LOST A COMMAND POST"; _template = "BPD_CP_Enemy"; _sound = "BPD_CP_Lost"};
        default {_title = "ENEMY COMMAND POST NEUTRALIZED"; _template = "BPD_CP_Friendly"; _sound = "BPD_CP_Neutralized"};
    };
} else {
    _text = format ["%1 has been captured by %2.", _name, _byName];
    switch (true) do {
        case (!_combatant): {
            _title = format ["COMMAND POST CAPTURED BY %1", toUpper _byName];
            _template = ["BPD_CP_Enemy", "BPD_CP_Friendly"] select (_new == "WEST");
            _sound = "";
        };
        case (_new == _me): {_title = "COMMAND POST CAPTURED"; _template = "BPD_CP_Friendly"; _sound = "BPD_CP_Captured"};
        default {_title = "THE ENEMY HAS CAPTURED A COMMAND POST"; _template = "BPD_CP_Enemy"; _sound = "BPD_CP_EnemyCaptured"};
    };
};

[_template, [_title, _text]] call BIS_fnc_showNotification;
systemChat _text;
if (_sound != "") then {
    if (isClass (missionConfigFile >> "CfgSounds" >> _sound)) exitWith {playSound _sound};
    // Built-in BF2 officer voice of the player's own side (rep = clone, cis = droid)
    private _builtIn = format ["BPD_CP_%1_%2", ["cis", "rep"] select (_me == "WEST"), ["captured", "enemyCaptured"] select (_sound == "BPD_CP_EnemyCaptured")];
    if (_sound in ["BPD_CP_Captured", "BPD_CP_EnemyCaptured"] && {isClass (configFile >> "CfgSounds" >> _builtIn)}) then {playSound _builtIn};
};

if (!isNull _cp) then {
    _cp setVariable ["BPD_CP_visKey", []]; // recolour right away
    [_cp] call BPD_CP_fnc_applyVisuals;
};
