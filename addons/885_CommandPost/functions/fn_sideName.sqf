/*
 * Display name of a command post side.
 * Missions can rename the sides: BPD_CP_westName = "the 885th"; BPD_CP_eastName = "the Droid Army";
 *
 * Arguments: 0: side string "WEST" / "EAST" / ""
 */
params ["_side"];
switch (_side) do {
    case "WEST": {missionNamespace getVariable ["BPD_CP_westName", "the Republic"]};
    case "EAST": {missionNamespace getVariable ["BPD_CP_eastName", "the CIS"]};
    default {"nobody"};
}
