// English help. Use the same command signatures and descriptions as the
// editor so that the offline reference stays in sync with completions.
import '../../core/lang/completions.dart';

const featuresGuide = r'''
SMARTCLICKER FOR WINDOWS
========================

Build a script from a recording, drag blocks into place or write ClickScript.
The editor, blocks and debugger work on the same .cks file.

FIRST STEPS
-----------
  • Open Scripts and create a script. Start with a template or a blank file.
  • Use Tools to pick coordinates, a pixel color or a rectangular region.
  • Use Pictures to capture a button or read text from the screen.
  • Turn on dry run before testing a script. Check its actions in the log.
  • Press F8 to pause or resume and F12 to stop (default shortcuts).

RECORD AND EDIT
---------------
F9 starts recording. Choose clicks, cursor stops or the full path in Settings.
F3 toggles ghost mode while recording. A red frame shows that clicks are being
recorded without reaching other windows. Stop with F12 and review the code.

Ctrl+B switches between code, blocks and a split view. Ctrl+F searches the
current script. Ctrl+Shift+F searches all scripts. Ctrl+K opens commands.
Set breakpoints in the gutter and inspect variables while paused.

RUN AND REVIEW
--------------
Autorun can start a script on a schedule, when an application opens or gains
focus, or when a watched file changes. History lists past runs and errors.
Error reports may contain scripts, logs and a screenshot. Check them before
sharing. Settings also includes backups, shortcuts and the data folder.
''';

const appGuide = r'''
FIND YOUR WAY AROUND
====================

Scripts
  Create a script, choose a template, record actions or import a ZIP.
  The toolbar controls the current script. The menu above the editor offers
  more actions. Drag the divider to resize the log. Right-click a script to
  rename, move or share it. Review references before confirming a rename.
  A shared ZIP can include pictures and other scripts used by run_script.
  Compare duplicate names and review potentially dangerous commands on import.

Tools
  Pick a point, sample a color or select a region. Freeze the screen to keep
  hover effects from changing the target. Press Esc to cancel a selection.
  Window-relative coordinates help when a window moves.

Autorun
  Choose a schedule, program or file trigger. For a program rule choose what
  happens when its window loses focus or closes. Check the rules before
  enabling automatic startup. Use --safe to start without automation.

History
  Review notifications, run times and failures. Open the report folder to
  inspect a ZIP before sending it to anyone.

Help
  Search a guide with Ctrl+F. Export the guides as a ZIP or copy a prompt
  for an AI assistant. The prompt includes your notes, so review it first.

Pictures
  Capture a region, save a PNG, test recognition or read text. Right-click
  a picture to find its uses or update references when renaming it.

Clipboard
  Browse saved entries when clipboard history is enabled. Contents can be
  private. Review the history before sharing a backup.

Settings
  Change language, hotkeys, recording, safety limits, backups, startup and
  the data folder. Review proposed JSON settings before applying them.
  The buttons below the navigation rail open quick settings, commands and
  the mini panel. The mini panel stays above other windows during a run.
''';

const beginnerGuide = r'''
YOUR FIRST FIVE MINUTES
=======================

1. Open Scripts, create a blank script and give it a name.
2. Paste the following code and save it with Ctrl+S.

repeat (5) {
    click(50%, 50%)
    wait(1s)
}
log("Done")

3. Enable dry run and press Run. Watch the log. The script describes five
   clicks at the center of the screen with a one-second pause after each.
4. To try real clicks, put a harmless target at the center of the screen.
   Turn off dry run, press Run and switch windows during the countdown.
5. Press F8 to pause and F12 to stop. If these keys were reassigned, use
   the shortcuts shown in Settings.

RECORD INSTEAD
--------------
Start with F9, perform the steps and press F12. Check the generated waits,
positions and keys before running it again. Esc is recorded during recording.
Use F6 to inspect a point. Use percentages for a position that should follow
screen size, or pixels for an exact location.
''';

const blocksGuide = r'''
BUILD A SCRIPT WITH BLOCKS
==========================

Press Ctrl+B or use the view menu above the editor. Code, Blocks and the split
view edit one script. In split view, drag the divider to adjust the width.

  1. In Control, drag a repeat block onto the canvas. Set the count to 5.
  2. Open Mouse and drag a click inside the loop. Watch the insertion line.
  3. Enter 50% in each coordinate field.
  4. Add a wait below the click inside the loop. Enter 1s.
  5. Switch between words and code labels. Only the labels change.

Click a palette entry to insert it after the selected block. Drag the block
by its label or grip to move it. Dropping it back onto the palette deletes it.
Search by a command name or a word from its description.

White slots hold numbers or text. Type text without quotes. Orange slots
refer to variables. Drag a value block into a slot for a calculation or test.
Use the plus button to add optional parameters. Right-click for more actions.
Comments and code the editor cannot represent directly remain in the script.
''';

const imageGuide = r'''
FIND A BUTTON
=============

In Pictures, capture a small, distinctive part of a button and save it as
button.png. Keep the stable edges and leave out clocks and changing numbers.

if (wait_image("button", timeout: 10s)) {
    click_image("button")
}

Use find_image to inspect the result first. A missing match gives null.
Use scale: "auto" if the target changes size. A smaller search region
reduces work and avoids matching a similar button elsewhere.

For a solid color, use Tools to sample a pixel. Allow a small tolerance.

if (pixel_is(50%, 80%, "#22CC44", tolerance: 20)) {
    log("Ready")
}

To compare a region over time, take a snapshot and test it later.

let s = snapshot(10%, 10%, 30%, 20%)
wait(2s)
if (changed(s)) { log("Region changed") }
''';

const ocrGuide = r'''
READ TEXT FROM THE SCREEN
=========================

Select a region in Pictures. Include the whole line and a small border.
Preview recognition before copying the coordinates into a script.
The portable Windows build includes PaddleOCR. The Windows OCR option uses
the recognition languages available on your computer.

repeat (3) {
    let text = read_text(100, 200, 320, 80)
    log(text)
    wait(1m)
}

The four values are left, top, width and height. For numbers, try read_number.
When looking for a word use text_in or wait_text. OCR can add spaces or
confuse similar characters, so exact string equality may miss a match.
If recognition fails, enlarge the text and remove nearby icons from the crop.
''';

const aiMessageGuide = r'''
MESSAGES FROM AN AI ASSISTANT
=============================

The assistant can prepare a message in a local file. Keep the first script
read-only and review the recipient and text before sending anything.

let message = read_file("message.txt")
log(message)

Place message.txt in the data folder under files. Use the file trigger in
Autorun to react to changes. When the destination is ready, use with_window
to limit input to the intended window. Leave sending to a separate manual
action until you have verified focus and timing. Never execute incoming text
as a command.
''';

const usageGuide = r'''
WORK WITH OTHER PROGRAMS
========================

Save a script as scripts/Example.cks in the data folder. Check it without
executing it from a terminal in the application folder.

smart_clicker.exe --check "Example"

The result is written to files/check.json. Exit code 0 means no errors.
With external runs enabled in Settings, the following commands start and
stop a script. A running copy receives the request.

smart_clicker.exe --run "Example"
smart_clicker.exe --stop

Use read_json and write_json for structured data in files. Use relative
paths inside that folder when sharing a project. Use run_script("Folder/Name")
to run another script and use("Folder/Name") to load shared functions.
Use the full folder path when two scripts have the same name.
''';

const commonMistakes = r'''
TROUBLESHOOTING
===============

No clicks? Check dry run, the countdown, the selected window and permissions.
An elevated window may reject input from a regular process.

Wrong position? Check screen versus window coordinates. Use Tools again
after resizing the target. Percentages are relative to the selected area.

Lost keystrokes? Focus the input field first, then wait briefly. Increase
the typing delay or try type("Hello", method: "keys") for key events.

No match? Check the PNG name, scale, region and color tolerance. Test OCR
in Pictures before using it. Prefer text_in over an exact text comparison.

A loop never ends? Include wait inside it and a timeout on waits for external
events. Press F12 to stop. Check the first error and line number in the log.

Cannot start normally? Run smart_clicker.exe --safe. Inspect Autorun and
Settings before turning automation back on. Make a backup before resetting.
''';

const aiPromptHeader = '''
Write a SmartClicker script using only the ClickScript syntax and commands
below. Reply with one code block and short comments. Prefer percentages
where appropriate. Insert waits between actions and in every infinite loop.
''';

String get languageReference =>
    r'''
CLICKSCRIPT LANGUAGE REFERENCE
==============================

Commands wait for completion. Semicolons, async and await are optional.
Use // for a line comment or /* ... */ for a block comment.

let x = 10
x += 5
let a = [1, 2, 3]
a.push(4)
let o = {name: "A", n: 1}
log(a[0], a.length, o.name, o["n"])

50% is a relative coordinate. 960 is a pixel coordinate. 800..1200 picks a
random number on each use. 500ms, 1s, 2m and 1h are durations. Colors can
be written as "#FF0000". Boolean values are true and false. Use null for
a missing value. Operators include + - * / % == != < <= > >= && || !.

if (x > 5) { log(x) } else { log("Small") }
repeat (5) { wait(1s) }
while (x > 0) { x -= 1 }
function twice(n) { return n * 2 }
try { log(twice(2)) } catch (e) { log(e) }

Supply optional arguments by name after positional ones.
with_window("Game", restore: true) {
    if (wait_pixel(50%, 80%, "#22CC44", timeout: 5s, tolerance: 25)) {
        click(50%, 80%, offset: 8)
    }
}

Strings support length, trim, includes, startsWith, endsWith, split, replace,
substring, toUpperCase and toLowerCase. Arrays support push, pop, shift,
unshift, includes, indexOf, join, slice, reverse, sort, concat, map, filter,
forEach, find, some and every. Objects support keys(o), o.has(k), o.remove(k).
There are no classes, imports, promises, regular expressions or setTimeout.
Use type_of(x) to inspect a value.

COMMANDS
--------
''' +
    completions.where((c) => c.isFunction).map((c) => '${c.signature}\n    ${c.hint}').join('\n\n');
