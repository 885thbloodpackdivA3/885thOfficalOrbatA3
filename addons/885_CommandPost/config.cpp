class CfgPatches
{
    class BPD_CommandPost
    {
        name = "885th Command Posts";
        author = "885th Bloodpack Division";
        requiredVersion = 2.14;
        // Model and textures are referenced (not copied) from Legion Studios: Core (ls_props)
        requiredAddons[] = {"A3_Structures_F", "A3_UI_F", "cba_main", "cba_xeh", "ls_props"};
        units[] = {"BPD_CommandPost", "BPD_CommandPost_Republic", "BPD_CommandPost_CIS"};
        weapons[] = {};
    };
};

class CfgEditorCategories
{
    class Cat885thGameplay
    {
        displayName = "[885th] Gameplay";
    };
};
class CfgEditorSubcategories
{
    class Sub885thCommandPosts
    {
        displayName = "Command Posts";
    };
};

class CfgFunctions
{
    class BPD_CP
    {
        tag = "BPD_CP";
        class main
        {
            file = "\885_CommandPost\functions";
            class register {};
            class serverTick {};
            class setOwner {};
            class relation {};
            class sideName {};
            class applyVisuals {};
            class clientTick {};
            class announce {};
            class zeusAttributes {};
        };
    };
};

class Extended_PostInit_EventHandlers
{
    class BPD_CommandPost_postInit
    {
        init = "call compile preprocessFileLineNumbers '\885_CommandPost\XEH_postInit.sqf'";
    };
};

// Runs for every command post (Eden, Zeus or script spawned), subclasses included
class Extended_InitPost_EventHandlers
{
    class BPD_CommandPost
    {
        class BPD_CommandPost_register
        {
            init = "if (isServer) then {[_this select 0] call BPD_CP_fnc_register};";
        };
    };
};

// Battlefront II (2005) announcer lines: clone officer for Republic players, droid officer for CIS players
class CfgSounds
{
    class BPD_CP_rep_captured
    {
        name = "BPD_CP_rep_captured";
        sound[] = {"\885_CommandPost\sounds\rep_captured.wss", 1, 1};
        titles[] = {};
    };
    class BPD_CP_rep_enemyCaptured
    {
        name = "BPD_CP_rep_enemyCaptured";
        sound[] = {"\885_CommandPost\sounds\rep_enemyCaptured.wss", 1, 1};
        titles[] = {};
    };
    class BPD_CP_cis_captured
    {
        name = "BPD_CP_cis_captured";
        sound[] = {"\885_CommandPost\sounds\cis_captured.wss", 1, 1};
        titles[] = {};
    };
    class BPD_CP_cis_enemyCaptured
    {
        name = "BPD_CP_cis_enemyCaptured";
        sound[] = {"\885_CommandPost\sounds\cis_enemyCaptured.wss", 1, 1};
        titles[] = {};
    };
};

class CBA_Extended_EventHandlers_base;

// Hologram hum that loops at a post while it is being captured or neutralised
class CfgSFX
{
    class BPD_CP_CaptureLoop
    {
        // {file, volume, pitch, audible distance (m), probability, min/mid/max delay}
        sound0[] = {"\885_CommandPost\sounds\capture_loop.wss", 1.5, 1, 60, 1, 0, 0, 0};
        sounds[] = {"sound0"};
        empty[] = {"", 0, 0, 0, 0, 0, 0, 0};
    };
};

// Pop-ups shown on capture / loss. %1 = title, %2 = text
class CfgNotifications
{
    class BPD_CP_Friendly
    {
        title = "%1";
        description = "%2";
        iconPicture = "\A3\ui_f\data\Map\Markers\Military\flag_CA.paa";
        color[] = {0.25, 0.55, 1, 1};
        duration = 6;
        priority = 7;
    };
    class BPD_CP_Enemy: BPD_CP_Friendly
    {
        color[] = {1, 0.2, 0.15, 1};
    };
    class BPD_CP_Neutral: BPD_CP_Friendly
    {
        color[] = {1, 1, 1, 1};
    };
};

/*
 * Command post settings per class (all can be overridden per object in Eden):
 *   BPD_CP_owner  - starting owner: "" neutral, "WEST" Republic, "EAST" CIS
 *   BPD_CP_radius - capture radius in metres
 *   BPD_CP_time   - seconds for one soldier to take a neutral post (an enemy post takes twice as long:
 *                   neutralise, then capture). More soldiers capture faster, up to 2x.
 */
class CfgVehicles
{
    // Sound source for createSoundSource (CfgSFX above)
    class Sound;
    class BPD_CP_CaptureLoopSound: Sound
    {
        scope = 1;
        sound = "BPD_CP_CaptureLoop";
    };

    class ls_commandPost_base;
    class BPD_CommandPost: ls_commandPost_base
    {
        // Opt in to CBA Extended Event Handlers: CBA skips House_F-type props otherwise,
        // and the InitPost handler that registers the post would never run.
        class EventHandlers
        {
            class CBA_Extended_EventHandlers: CBA_Extended_EventHandlers_base {};
        };

        scope = 2;
        scopeCurator = 2;
        author = "885th Bloodpack Division";
        displayName = "[885th] Command Post (Neutral)";
        editorCategory = "Cat885thGameplay";
        editorSubcategory = "Sub885thCommandPosts";
        editorPreview = "\ls\core\addons\props\data\ui\editorPreviews\ls_commandPost_republic_white.jpg";
        armor = 50000;
        destrType = "DestructNo";
        // No vanilla Zeus attribute window: Zeus Enhanced then opens its own, with the command post settings
        curatorInfoType = "";
        curatorInfoTypeEmpty = "";

        // Index 1 = Republic insignia, 2 = CIS insignia; everything after stays hidden.
        // Colours are set per player by script (blue = friendly, red = enemy, white = neutral).
        hiddenSelections[] = {
            "base",
            "insig_republic",
            "insig_cis",
            "insig_blacksun",
            "insig_zannConsortium",
            "insig_deathwatch",
            "insig_imperial",
            "insig_jedi",
            "insig_mandalorian",
            "insig_rebel",
            "insig_sith"
        };
        hiddenSelectionsTextures[] = {
            "\ls\core\addons\props\commandPost\data\base_co.paa",
            "",
            ""
        };

        BPD_CP_owner = "";
        BPD_CP_radius = 12;
        BPD_CP_time = 20;

        class Attributes
        {
            class BPD_CP_name
            {
                displayName = "Command post name";
                tooltip = "Shown in capture announcements and on the map. Leave empty for an automatic name (Command Post Alpha, Bravo, ...).";
                property = "BPD_CP_name";
                control = "Edit";
                expression = "if (_value != '') then {_this setVariable ['BPD_CP_name', _value]};";
                defaultValue = "''";
                typeName = "STRING";
            };
            class BPD_CP_radius
            {
                displayName = "Capture radius (m)";
                tooltip = "Soldiers inside this radius capture the post.";
                property = "BPD_CP_radius";
                control = "Edit";
                validate = "number";
                expression = "if (_value > 0) then {_this setVariable ['BPD_CP_radius', _value]};";
                defaultValue = "12";
                typeName = "NUMBER";
            };
            class BPD_CP_time
            {
                displayName = "Capture time (s)";
                tooltip = "Seconds for one soldier to capture a neutral post. Enemy posts take twice as long (neutralise, then capture).";
                property = "BPD_CP_time";
                control = "Edit";
                validate = "number";
                expression = "if (_value > 0) then {_this setVariable ['BPD_CP_time', _value]};";
                defaultValue = "20";
                typeName = "NUMBER";
            };
            class BPD_CP_locked
            {
                displayName = "Locked";
                tooltip = "Locked posts cannot be captured (unlock by script: this setVariable ['BPD_CP_locked', false, true]).";
                property = "BPD_CP_locked";
                control = "Checkbox";
                expression = "_this setVariable ['BPD_CP_locked', _value];";
                defaultValue = "false";
                typeName = "BOOL";
            };
        };
    };
    class BPD_CommandPost_Republic: BPD_CommandPost
    {
        displayName = "[885th] Command Post (Republic)";
        editorPreview = "\ls\core\addons\props\data\ui\editorPreviews\ls_commandPost_republic_blue.jpg";
        hiddenSelectionsTextures[] = {
            "\ls\core\addons\props\commandPost\data\base_co.paa",
            "#(argb,8,8,3)color(0,0,1,0.7,ca)",
            ""
        };
        BPD_CP_owner = "WEST";
    };
    class BPD_CommandPost_CIS: BPD_CommandPost
    {
        displayName = "[885th] Command Post (CIS)";
        editorPreview = "\ls\core\addons\props\data\ui\editorPreviews\ls_commandPost_cis_red.jpg";
        hiddenSelectionsTextures[] = {
            "\ls\core\addons\props\commandPost\data\base_co.paa",
            "",
            "#(argb,8,8,3)color(1,0,0,0.7,ca)"
        };
        BPD_CP_owner = "EAST";
    };
};
