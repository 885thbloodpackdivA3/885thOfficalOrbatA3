// 885th Command Posts - Battlefront II (2005) style capture points.
// Server owns the capture state; every client draws colours, map markers, the HUD bar and announcements.

if (isServer) then {
    if (isNil "BPD_CP_list") then {BPD_CP_list = []};
    // Fallback: register every post already in the mission (register skips ones already done)
    {[_x] call BPD_CP_fnc_register} forEach (allMissionObjects "BPD_CommandPost");
    [{call BPD_CP_fnc_serverTick}, 1] call CBA_fnc_addPerFrameHandler;
};

if (hasInterface) then {
    BPD_CP_markers = createHashMap; // post id -> post object, for this client's local map markers
    ["BPD_CP_ownerChanged", {_this call BPD_CP_fnc_announce}] call CBA_fnc_addEventHandler;
    [{call BPD_CP_fnc_clientTick}, 0.25] call CBA_fnc_addPerFrameHandler;
    call BPD_CP_fnc_zeusAttributes; // Zeus Enhanced double-click settings, if ZEN is loaded
};
