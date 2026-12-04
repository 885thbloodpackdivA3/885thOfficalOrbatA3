// Client-side only: every client renders the holomap it is standing at.
if (!hasInterface) exitWith {};

BPD_HM_current = objNull;     // projector/table being rendered on this client
BPD_HM_mesh = createHashMap;  // cached terrain + static overlay for it
BPD_HM_live = createHashMap;  // squads, enemies, YOU, markers (refreshed twice a second)
BPD_HM_nextParticles = 0;
BPD_HM_nextLive = 0;
BPD_HM_iconCache = createHashMap;

BPD_HM_pointerTarget = objNull; // holomap this client is presenting on
BPD_HM_pointerLocal = [];       // where this client is aiming (world [x,y])
BPD_HM_pointerNextSend = 0;

[] call BPD_HM_fnc_initActions;
[{call BPD_HM_fnc_loop}, 0.25] call CBA_fnc_addPerFrameHandler;
[{call BPD_HM_fnc_pointerTick}, 0.1] call CBA_fnc_addPerFrameHandler;
addMissionEventHandler ["Draw3D", {call BPD_HM_fnc_draw}];
