// 885th Holomap - shared constants
// (no comments on #define lines: keeps the Arma preprocessor happy)
#define HM_ITEM "BPD_HoloprojectorItem"
#define HM_PROP "BPD_Holoprojector"
#define HM_STATE "BPD_HM_state"
#define HM_SIDE "BPD_HM_side"
#define HM_POINTER "BPD_HM_pointer"

// Every class that runs a holomap, and the 3AS tables whose built-in fake hologram we hide
#define HM_CLASSES ["BPD_Holoprojector", "BPD_BriefingTable_GAR", "BPD_BriefingTable_Rect", "BPD_BriefingTable_Octa"]
#define HM_HIDE_CLASSES ["BPD_BriefingTable_Rect", "BPD_BriefingTable_Octa"]
#define HM_CLEAR_TEXTURE "#(argb,8,8,3)color(0,0,0,0)"

// Full map width in metres for each zoom step, and the default step (1 km)
#define HM_RANGES [250, 500, 1000, 2000, 4000, 8000]
#define HM_DEFAULT_RANGE 2

// Vertical exaggeration; tallest hill is capped at this fraction of the map width
#define HM_VEXAG 1.5
#define HM_MAX_RELIEF_RATIO 0.375

// Camera must be this close (m) to render; seconds between particle batches
#define HM_RENDER_DIST 20
#define HM_REFRESH 3

// Presenter pointer: seconds before a silent pointer disappears, keep-alive resend interval
#define HM_POINTER_TIMEOUT 2
#define HM_POINTER_RESEND 1

// Spotted enemies: minimum side knowsAbout (0-4), seconds a contact stays on the map, cap
#define HM_ENEMY_KNOWS 1.5
#define HM_ENEMY_MEMORY 120
#define HM_MAX_ENEMIES 40

#define HM_MAX_SQUADS 60
#define HM_MAX_MARKERS 80
#define HM_MAX_LINE_SEGMENTS 600

// Map width (metres, long side) above which unit/enemy/marker labels are hidden
#define HM_LABEL_RANGE 2000
