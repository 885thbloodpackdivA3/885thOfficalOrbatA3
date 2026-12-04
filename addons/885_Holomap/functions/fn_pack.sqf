#include "\885_Holomap\script_macros.hpp"
/*
 * Packs a deployed projector back into the unit's inventory,
 * or drops it at their feet if there is no room.
 */
params ["_unit", "_projector"];
if (isNull _projector) exitWith {};

deleteVehicle _projector;
_unit playActionNow "PutDown";

// canAdd has proven unreliable for this item (said "no room" with an emptyish backpack),
// so try each container in turn and confirm by counting what actually arrived.
private _fnc_count = {{_x == HM_ITEM} count (items _unit)};
private _before = call _fnc_count;
switch (true) do {
    case (!isNull uniformContainer _unit && {_unit canAddItemToUniform HM_ITEM}): {_unit addItemToUniform HM_ITEM};
    case (!isNull vestContainer _unit && {_unit canAddItemToVest HM_ITEM}): {_unit addItemToVest HM_ITEM};
    case (!isNull backpackContainer _unit && {_unit canAddItemToBackpack HM_ITEM}): {_unit addItemToBackpack HM_ITEM};
    default {_unit addItem HM_ITEM};
};
if ((call _fnc_count) > _before) then {
    hint "Holoprojector packed.";
} else {
    private _holder = createVehicle ["GroundWeaponHolder", [0, 0, 0], [], 0, "CAN_COLLIDE"];
    _holder setPosATL (getPosATL _unit);
    _holder addItemCargoGlobal [HM_ITEM, 1];
    hint "No inventory room: holoprojector dropped at your feet.";
};
