SUB-LAB on the Steam Deck
=========================

This is the same SUB-LAB as on the Brick: same pages, same buttons, same files,
drawn for the Deck's wide 1280 x 800 screen (track list on the left, new look on every page).


1. Put SUB-LAB on the Deck (Desktop Mode, once)
   1. Hold the power button > Switch to Desktop.
   2. Open Firefox (or Dolphin with the zip you copied over), download SUB-LAB-steamdeck.zip.
   3. In Dolphin, right-click the zip > Extract > Extract archive here. You get a folder called SUB-LAB.
      Move it into your Home folder, so it's  /home/deck/SUB-LAB
   4. Open the Steam app on the desktop > Games menu > Add a Non-Steam Game to My Library > Browse.
      Change "File type" to All Files, go to /home/deck/SUB-LAB, pick  launch.sh  > Open > Add Selected Programs.
   5. (Optional) In Steam, right-click the new "launch.sh" entry > Properties: rename it SUB-LAB.
   6. Double-click "Return to Gaming Mode" on the desktop.


2. Your files (projects, samples, presets)
   They live on the Deck's own storage, in a folder called SUB-LAB-data in your Home
   (/home/deck/SUB-LAB-data). SUB-LAB makes it the first time it starts.
   Put your sounds in its Samples folder: in Desktop Mode with Dolphin, or from your PC with
   SUB-LAB's own Wi-Fi transfer (yellow folder > Wi-Fi transfer).

   A microSD card is extra space. When one is in the Deck, it shows up inside SUB-LAB's Library as
   a folder called "SD Card" - browse it and load sounds from it like any other folder.
   (It's only a shortcut: deleting "SD Card" in the Library never touches the card's files.)
   IMPORTANT: if the Deck offers to "Format SD Card", say NO if the card has files you want.
   Formatting erases everything on it.
   Projects you saved on the Brick's card: copy its Projects folder into SUB-LAB-data so they show
   in the Open list.

   Advanced: card-path.txt in the SUB-LAB folder (one line: another folder) overrides all of this.


3. Buttons
   The Deck's buttons are labelled the Xbox way (A at the bottom). SUB-LAB follows the LETTERS, so
   "press A" means the button with A on it, same as on the Brick.
     D-pad, sticks, A B X Y, L1 R1 (bumpers), L2 R2 (triggers): as on the Brick.
     View button (two squares, left of the screen) = SELECT.    Menu button (three lines) = START.
     The STEAM button and the "..." button belong to Steam.

   The Brick's MENU (help), F1 (Undo) and F2 (Quick save) go on the Deck's back buttons.
   Set this up once in Gaming Mode:
     1. Select SUB-LAB in your library > the controller icon on the right > Edit Layout.
     2. Back Grips:  L4 > Keyboard > U   (Undo)
                     R4 > Keyboard > K   (Quick save)
                     L5 > Keyboard > Esc (help, the Brick's MENU)
     3. Trackpads (the mouse arrow, every page; switch it off in the folder menu > SETTINGS):
          Right Trackpad > "As Mouse"   (slide = move the arrow, press = click = A)
          Left Trackpad  > "Scroll Wheel"  (slide up / down = turn what the arrow is on)
        (The "Gamepad with Mouse Trackpad" template already has the right pad as a mouse.)
     4. The touch screen (pads, the PLAY keyboard, the name keyboard, menus): turn on Steam's real touch so
        several fingers work at once (chords, two pads together):
          Edit Layout > Action Sets > Default > the gear > Add Always-On Command > SYSTEM tab
          > Touchscreen Native Support.
        Without it Steam turns the screen into a mouse: one finger still works, but no chords.
     5. Leave everything else on the standard "Gamepad" layout.


4. Quit
   Yellow folder (top right) > Quit SUB-LAB.
   Emergency exit: press the STEAM button > Exit Game (or hold L5 + the Menu button for 2 seconds,
   once L5 is set up as in section 3).


5. Updates
   Yellow folder > Update SUB-LAB, as on the Brick (needs Wi-Fi). The Deck gets its own updates.


6. Your own pictures for SUB-LAB in Steam (library tile, banner, logo, icon)
   1. Make a folder called Artwork in SUB-LAB-data and put the pictures in it, PNG or JPG, with names that START with:
        tile  (tall library tile, 600 x 900)      wide  (wide banner, 920 x 430)
        hero  (big picture on SUB-LAB's page, 1920 x 620)
        logo  (the title over it, a PNG with a see-through background)     icon  (256 x 256)
      ("Hero 2.png" or "tile final.jpg" are fine.) You don't need all five - only the ones you give are changed.
   2. In SUB-LAB: yellow folder > "Steam library pictures". A window lists what it copied.
      (Or in Desktop Mode: double-click set-artwork.sh in the SUB-LAB folder.)
   3. Double-click "Return to Gaming Mode". Still the old picture? Restart the Deck once.


If something's wrong
   sub-lab.log (in the SUB-LAB folder) says what happened. Yellow folder > "Send crash log" works too.
   controls.txt (made on the first run) lets you change which button does what.
