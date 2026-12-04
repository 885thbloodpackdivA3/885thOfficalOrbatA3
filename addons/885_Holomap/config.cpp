class CfgPatches
{
    class BPD_Holomap
    {
        name = "885th Holomap";
        author = "885th Bloodpack Division";
        requiredVersion = 2.14;
        // Models are referenced (not copied) from LS Core and 3AS Props (3AS Terrains)
        requiredAddons[] = {"A3_Structures_F", "A3_Weapons_F", "cba_main", "cba_xeh", "ace_interact_menu", "ls_holoprojector", "3AS_Prop_Terminals"};
        units[] = {"BPD_Holoprojector", "BPD_Item_Holoprojector", "BPD_BriefingTable_GAR", "BPD_BriefingTable_Rect", "BPD_BriefingTable_Octa"};
        weapons[] = {"BPD_HoloprojectorItem"};
    };
};

// Eden/Zeus placement: under the 885th's own heading, "Briefing / Logistical".
// Props live in the Props (Empty) tab under the 885th's own props heading.
class CfgEditorCategories
{
    class Cat885thRepublic
    {
        displayName = "[885th] Republic Props";
    };
};
class CfgEditorSubcategories
{
    class Sub885thBriefingLogi
    {
        displayName = "Briefing / Logistical";
    };
};

class CfgFunctions
{
    class BPD_HM
    {
        tag = "BPD_HM";
        class main
        {
            file = "\885_Holomap\functions";
            class getState {};
            class setState {};
            class layout {};
            class inArea {};
            class ranges {};
            class deploy {};
            class pack {};
            class selectArea {};
            class initActions {};
            class loop {};
            class tableHolo {};
            class buildMesh {};
            class projectPosition {};
            class spawnParticles {};
            class updateLive {};
            class pointerToggle {};
            class pointerTick {};
            class draw {};
        };
    };
};

class Extended_PostInit_EventHandlers
{
    class BPD_Holomap_postInit
    {
        init = "call compile preprocessFileLineNumbers '\885_Holomap\XEH_postInit.sqf'";
    };
};

class CfgWeapons
{
    class CBA_MiscItem;
    class CBA_MiscItem_ItemInfo;
    class BPD_HoloprojectorItem: CBA_MiscItem
    {
        scope = 2;
        scopeArsenal = 2;
        author = "885th Bloodpack Division";
        displayName = "[885th] Portable Holoprojector";
        descriptionShort = "Deployable holographic map. Self-interact > Equipment > Deploy holomap.";
        // Model and icon are referenced from Legion Studios: Core (not copied)
        picture = "\ls\core\addons\holoprojector\data\ui\bountyPuck_ui_ca.paa";
        model = "\ls\core\addons\holoprojector\bountyPuck\ls_holoprojector_bountyPuck.p3d";
        class ItemInfo: CBA_MiscItem_ItemInfo
        {
            mass = 6;
        };
    };
};

/*
 * Holomap layout per class:
 *   BPD_HM_width  - hologram width in metres; -1 = 80% of the object's smaller side
 *   BPD_HM_height - hologram base above the object origin; -1 = just above the object's top
 *   BPD_HM_cells  - terrain samples along the long side (tables: map is a rectangle filling the top)
 *   BPD_HM_fill   - auto size: fraction of the table's length/depth the map covers (default 0.9)
 *   BPD_HM_portable - 1 = can be packed into an item
 *   BPD_HM_ranges[] - zoom steps in metres (map width); index 2 must be 1 km (the default)
 */
class CfgVehicles
{
    class House_Small_F;
    class BPD_Holoprojector: House_Small_F
    {
        scope = 2;
        scopeCurator = 2;
        author = "885th Bloodpack Division";
        displayName = "[885th] Holoprojector (deployed)";
        model = "\ls\core\addons\holoprojector\bountyPuck\ls_holoprojector_bountyPuck.p3d";
        editorPreview = "\ls\core\addons\holoprojector\data\ui\editorPreviews\ls_holoprojector_bountyPuck_static.jpg";
        editorCategory = "Cat885thRepublic";
        editorSubcategory = "Sub885thBriefingLogi";
        vehicleClass = "Small_items";
        icon = "iconObject_1x1";
        mapSize = 0.3;
        armor = 500;
        destrType = "DestructNo";
        hiddenSelections[] = {"body", "glow"};
        hiddenSelectionsTextures[] = {
            "\ls\core\addons\holoprojector\bountyPuck\data\body_co.paa",
            "\ls\core\addons\holoprojector\bountyPuck\data\glow_co.paa"
        };
        BPD_HM_width = 1.6;
        BPD_HM_height = 1.0;
        BPD_HM_cells = 48;
        BPD_HM_portable = 1;
    };

    // --- Briefing tables on 3AS Props models (3AS Terrains mod)
    class 3AS_Holotable_GAR;
    class BPD_BriefingTable_GAR: 3AS_Holotable_GAR
    {
        author = "885th Bloodpack Division";
        displayName = "[885th] Briefing Table (Republic)";
        editorCategory = "Cat885thRepublic";
        editorSubcategory = "Sub885thBriefingLogi";
        BPD_HM_width = -1;
        BPD_HM_height = -1;
        BPD_HM_cells = 72;
        BPD_HM_ranges[] = {250, 500, 1000, 2000, 5000, 10000, 20000, 50000};
        BPD_HM_portable = 0;
    };
    class 3AS_HoloTable_Rectangle_Prop;
    class BPD_BriefingTable_Rect: 3AS_HoloTable_Rectangle_Prop
    {
        author = "885th Bloodpack Division";
        displayName = "[885th] Briefing Table (Rectangle)";
        editorCategory = "Cat885thRepublic";
        editorSubcategory = "Sub885thBriefingLogi";
        BPD_HM_width = -1;
        BPD_HM_height = -1;
        BPD_HM_cells = 72;
        BPD_HM_ranges[] = {250, 500, 1000, 2000, 5000, 10000, 20000, 50000};
        BPD_HM_portable = 0;
    };
    class 3AS_HoloTable_Octagon_Prop;
    class BPD_BriefingTable_Octa: 3AS_HoloTable_Octagon_Prop
    {
        author = "885th Bloodpack Division";
        displayName = "[885th] Briefing Table (Octagon)";
        editorCategory = "Cat885thRepublic";
        editorSubcategory = "Sub885thBriefingLogi";
        BPD_HM_width = -1;
        BPD_HM_height = -1;
        BPD_HM_cells = 72;
        BPD_HM_ranges[] = {250, 500, 1000, 2000, 5000, 10000, 20000, 50000};
        BPD_HM_portable = 0;
    };

    class Item_Base_F;
    class BPD_Item_Holoprojector: Item_Base_F
    {
        scope = 2;
        scopeCurator = 2;
        author = "885th Bloodpack Division";
        displayName = "[885th] Portable Holoprojector";
        vehicleClass = "Items";
        editorCategory = "Cat885thRepublic";
        editorSubcategory = "Sub885thBriefingLogi";
        class TransportItems
        {
            class _xx_BPD_HoloprojectorItem
            {
                name = "BPD_HoloprojectorItem";
                count = 1;
            };
        };
    };
};
