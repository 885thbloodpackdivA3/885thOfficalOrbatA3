/* Puts a loadout on a soldier without making the game drop a backpack (Faction Forge). Shared by Faction Forge and the
   exported faction mod (copied into it as fn_setLoadout.sqf), so it only uses engine commands.
   [unit, loadout] call ...
   The game gives a soldier the backpack of his class a moment AFTER his init. Gear given before that (by his class's init,
   a mod's script, Zeus...) makes the game put that backpack on the ground next to him when it arrives. So while his own
   backpack is not there yet, the loadout goes on without its backpack, and the backpack follows as soon as the game has
   made his (the same wait ALiVE's ORBAT Creator units use). A later call before then replaces the backpack to give. */
params ["_u", "_lo"];
if (isNull _u || {!local _u} || {!(_lo isEqualType [])} || {count _lo < 10}) exitWith {};
private _late = !(_u getVariable ["FF_bpReady", false])
    && {isNull unitBackpack _u}
    && {(getText (configOf _u >> "backpack")) != ""};
if (!_late) exitWith {_u setUnitLoadout _lo};
_lo = +_lo;
_u setVariable ["FF_bpWant", +(_lo # 5)];
_lo set [5, []];
_u setUnitLoadout _lo;
if (_u getVariable ["FF_bpWatch", false]) exitWith {};
_u setVariable ["FF_bpWatch", true];
_u spawn {
    // (an agent - createAgent - never gets his class's backpack: after 3 seconds he gets the one he should have)
    private _t = diag_tickTime + 3;
    waitUntil {sleep 0.05; isNull _this || {!alive _this} || {!isNull unitBackpack _this} || {diag_tickTime > _t}};
    if (isNull _this || {!alive _this} || {!local _this}) exitWith {};
    sleep 0.05;
    _this setVariable ["FF_bpReady", true];
    _this setVariable ["FF_bpWatch", false];
    private _w = _this getVariable "FF_bpWant";
    _this setVariable ["FF_bpWant", nil];
    if (isNil "_w") exitWith {};
    private _c = getUnitLoadout _this;
    // (the game's own backpack is already the one he should have, contents and all: nothing to do)
    if ((_c # 5) isEqualTo _w) exitWith {};
    _c set [5, _w];
    _this setUnitLoadout _c;
};
