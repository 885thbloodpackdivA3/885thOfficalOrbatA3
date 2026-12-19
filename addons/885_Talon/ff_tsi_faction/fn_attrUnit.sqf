/* FF_TSI attributes (Faction Forge): a soldier of this faction gets the skill, stamina, carrying, courage and traits set
   for his class in the studio (FF_attr[]), once, where he is local. Not in the Eden editor (Eden's own attributes win there). */
params ["_u"];
if (!local _u || {!alive _u} || {is3DEN} || {_u getVariable ["FF_attrDone", false]}) exitWith {};
private _a = getArray (configOf _u >> "FF_attr");
if (count _a < 2) exitWith {};
_u setVariable ["FF_attrDone", true];
for "_i" from 0 to (count _a - 2) step 2 do {
    private _v = _a # (_i + 1);
    switch (_a # _i) do {
        case "skill": {_u setSkill _v};
        case "stamina": {_u enableFatigue (_v == "on")};
        case "load": {_u setUnitTrait ["loadCoef", _v]};
        case "courage": {_u allowFleeing _v};
        case "demo": {_u setUnitTrait ["explosiveSpecialist", true]; _u setVariable ["ACE_isEOD", true, true]};
    };
};
