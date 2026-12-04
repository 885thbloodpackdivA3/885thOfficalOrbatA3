class CfgPatches
{
    class BPD_Slides
    {
        name = "885th Briefing Slides";
        author = "885th Bloodpack Division";
        requiredVersion = 2.14;
        // Screen is the vanilla billboard - no extra mods beyond CBA
        requiredAddons[] = {"A3_Structures_F", "A3_Structures_F_Civ_InfoBoards", "cba_main", "cba_xeh", "cba_keybinding"};
        units[] = {"BPD_SlideScreen"};
        weapons[] = {};
    };
};

// Same 885th heading the holomap tables use: Props > [885th] Republic Props > Briefing / Logistical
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
    class BPD_SL
    {
        tag = "BPD_SL";
        class main
        {
            file = "\885_Slides\functions";
            class setup {};
            class initScreen {};
            class show {};
            class step {};
            class isBriefer {};
            class canTake {};
            class takeControl {};
            class keyStep {};
        };
    };
};

class Extended_PostInit_EventHandlers
{
    class BPD_Slides_postInit
    {
        init = "call compile preprocessFileLineNumbers '\885_Slides\XEH_postInit.sqf'";
    };
};

class Extended_Init_EventHandlers
{
    class BPD_SlideScreen
    {
        class BPD_Slides_init
        {
            init = "_this call BPD_SL_fnc_initScreen";
        };
    };
};

/*
 * Slide screen: the vanilla billboard (about 6 m wide, 5.5 m tall on its legs),
 * texture slot 0 ("camo"). Slides are images in the MISSION folder, found with a
 * file pattern where %1 is the slide number: "slides\Slide%1.jpg" + 12 slides
 * = slides\Slide1.jpg ... slides\Slide12.jpg. .jpg and .paa both work.
 */
class CfgVehicles
{
    class NonStrategic;
    class Land_Billboard_F: NonStrategic {};
    class BPD_SlideScreen: Land_Billboard_F
    {
        scope = 2;
        scopeCurator = 2;
        author = "885th Bloodpack Division";
        displayName = "[885th] Briefing Slide Screen";
        editorCategory = "Cat885thRepublic";
        editorSubcategory = "Sub885thBriefingLogi";
        // Indestructible, so a stray round can't knock the briefing over
        destrType = "DestructNo";
        // Replaces the billboard's single texture field with the slideshow fields
        class Attributes
        {
            class BPD_SL_Pattern
            {
                displayName = "Slide file pattern";
                tooltip = "Slide images in the mission folder. %1 is replaced by the slide number. Example: slides\Slide%1.jpg gives slides\Slide1.jpg, slides\Slide2.jpg ...";
                property = "BPD_SL_Pattern";
                control = "Edit";
                expression = "_this setVariable ['BPD_SL_pattern', _value];";
                defaultValue = "'slides\Slide%1.jpg'";
                typeName = "STRING";
            };
            class BPD_SL_Count
            {
                displayName = "Number of slides";
                tooltip = "How many slides the pattern covers (numbered from 1). 0 = no slideshow, keep the default screen image.";
                property = "BPD_SL_Count";
                control = "EditShort";
                expression = "_this setVariable ['BPD_SL_count', _value];";
                defaultValue = "0";
                typeName = "NUMBER";
                validate = "number";
            };
        };
    };
};
