/* FF_TSI identity (Faction Forge): a soldier of this faction gets the face, voice and name of his class (FF_identity[]) and
   its insignia (FF_insignia), for every player (JIP too). A unit with  this setVariable ["FF_noIdentity", true]  in its init is left alone. */
params ["_u", ["_atInit", false]];
if (!local _u || {!alive _u} || {_u getVariable ["FF_identityDone", false]} || {_u getVariable ["FF_noIdentity", false]}) exitWith {};
private _c = configOf _u;
private _id = getArray (_c >> "FF_identity");
private _ins = getText (_c >> "FF_insignia");
private _tex = getArray (_c >> "FF_textures");
private _rk = getText (_c >> "FF_rank");
private _fcs = getArray (_c >> "FF_faces");
if (count _id < 4 && {_ins == ""} && {count _tex < 2} && {_rk == ""} && {count _fcs == 0}) exitWith {};
// one of the faces picked for his class (IDENTITY > Pick several faces)
if (count _fcs > 0) then {
    if (count _id < 4) then {_id = ["", "", 0, ""]} else {_id = +_id};
    if ((_id # 0) == "") then {_id set [0, _u getVariable ["FF_facePick", selectRandom _fcs]]};
};
// from his class's init (outside Eden): his face straight away, before he is drawn; the rest a moment later, with the same face
if (_atInit && {!is3DEN}) exitWith {
    if (count _id >= 4 && {(_id # 0) != ""}) then {_u setVariable ["FF_facePick", _id # 0]; _u setFace (_id # 0)};
};
// his rank: only while he is still a Private, so a rank from his group, Eden or Zeus stays
if (_rk != "" && {!is3DEN} && {rank _u == "PRIVATE"}) then {_u setRank _rk};
// uniform textures a mod paints on by script (ranks...), saved from the Arsenal: only while he wears that uniform
if (count _tex >= 2 && {uniform _u == (_tex # 0)} && {!(_u getVariable ["FF_randomTex", false])}) then {
    {_x params ["_i", "_t"]; if (is3DEN) then {_u setObjectTexture [_i, _t]} else {_u setObjectTextureGlobal [_i, _t]}} forEach (_tex select [1]);
};
_u setVariable ["FF_identityDone", true];
if (count _id >= 4) then {
    _id params ["_face", "_spk", "_pitch", "_name"];
    if (is3DEN) then {
        if (_face != "") then {_u setFace _face};
        if (_spk != "") then {_u setSpeaker _spk};
        if (_name != "") then {_u setName _name};
    } else {
        [_u, _face, _spk, _pitch, "", _name] call BIS_fnc_setIdentity;
    };
};
if (_ins != "" && {isClass (configFile >> "CfgUnitInsignia" >> _ins)}) then {[_u, _ins] call BIS_fnc_setUnitInsignia};
