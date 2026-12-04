885th BRIEFING TEMPLATE
=======================

Needs: the 885th ORBAT mod (885_Slides) + CBA.

WHAT'S IN HERE
  mission.sqm      - VR map: one [885th] Briefing Slide Screen ("briefScreen1")
                     set to 3 slides, and one playable unit ("briefer1") in front of it.
  description.ext  - mission name / load screen text.
  slides\          - Slide1.jpg ... Slide3.jpg (test slides, replace them).

MAKING A BRIEFING FROM GOOGLE SLIDES
  1. Google Slides > File > Page setup > Widescreen 16:9 (or Custom 2048 x 1024 px).
  2. File > Download > PNG image downloads ONE slide (the current one).
     For the whole deck: File > Download > PDF, then convert the PDF pages to
     JPG with any PDF-to-JPG tool.
  3. Make each image 2048 x 1024 and save it as JPG.
  4. Name them Slide1.jpg, Slide2.jpg, Slide3.jpg ... (no leading zeros)
     and put them in this mission's slides\ folder, replacing the test ones.
  5. In Eden, double-click the screen and set "Number of slides" to how many you have.

USING IT IN AN OP
  - Copy this whole folder into your missions folder and rename it,
    e.g. Operation_Name.VR. Then open it in Eden and use
    "Merge" / copy-paste to bring the screen into your real op's map,
    OR place [885th] Briefing Slide Screen in your op yourself
    (Props > [885th] Republic Props > Briefing / Logistical)
    and copy the slides\ folder into that mission.
  - The slides\ folder must be INSIDE the mission folder that you export.

IN THE MISSION
  - Walk up to the screen, scroll: "Take control of slides".
  - Page Down = next slide, Page Up = previous (within 50 m).
  - Scroll menu also has First slide, Blank / Unblank screen, Release slide control.
  - Only the briefer can change slides. Zeus and admins can take over.
  - Every screen is controlled separately.

IF SOMETHING LOOKS WRONG
  - Screen faces the wrong way: rotate it 180 degrees in Eden.
  - Screen floats or sinks: in Eden select it and press the snap-to-ground option,
    or drag it down/up a little.
  - Grid squares look stretched: tell the dev team, the slide size needs changing.
  - Screen shows the default grey board: check the slide count and that the files
    are named exactly Slide1.jpg, Slide2.jpg ...
