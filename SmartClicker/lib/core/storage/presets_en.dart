// English presets. Language changes never rewrite existing user scripts.

const englishExamples = <String, String>{
  'Example 1 - Clicks': '''// Five clicks near the center. Use F8 to pause and F12 to stop.

wait(1s)

repeat (5) {
    click(50%, 50%, offset: 10)
    wait(800..1200)
}

log("Done!")
''',
  'Example 2 - Conditions and pixels': '''// Use F6 to inspect the point and color.

let x = 50%
let y = 50%

log("Pixel color:", pixel(x, y))

if (pixel_is(x, y, "#FFFFFF", tolerance: 20)) {
    click(x, y)
} else {
    log("Different color, skipping click")
}

if (wait_pixel(x, y, "#FF0000", timeout: 5s)) {
    log("Red detected")
} else {
    log("Timed out")
}
''',
  'Example 3 - Window and keyboard':
      '''// Open Notepad and send input only to that window. Use an empty document.

launch("notepad.exe")
wait(1500)

if (focus_window("notepad")) {
    require_window("notepad")
    use_window("notepad")

    click(50%, 50%)
    type("Hello from SmartClicker! ", delay: 30)
    paste("Pasted from the clipboard.")
    key("enter")
    key("ctrl+a")
} else {
    log("Notepad not found")
}

use_screen()
require_window(null)
''',
  'Example 4 - Functions and data': '''// Keep a counter between runs and stop when the battery runs low.

function collect(n) {
    log(`Round \${n}`)
    click(40%, 60%)
    wait(300..500)
    drag(30%, 50%, 70%, 50%, 400)
}

let total = load_data("total", 0)

for (i in 1..3) {
    let battery = battery_level()
    if (battery != null && battery < 15 && !is_charging()) {
        notify("Stop", "Battery low")
        exit()
    }
    collect(i)
    total++
}

save_data("total", total)
log("All-time total:", total)
''',
};

const englishChecks = <String, String>{
  '01 Stop and pause': '''// Watch the counter. Press F8 to pause and resume. Stop with Esc or F12.

let n = 0
repeat (60) {
    n++
    log("counter:", n, "Pause with F8, stop with Esc or F12")
    wait(1s)
}
log("One minute elapsed without a stop request.")
''',
  '02 Ignore simulated shortcuts':
      '''// The script sends F12 and Esc. Only your own keystrokes should stop it.

log("Sending F12…")
key("f12")
wait(500)
log("Sending Esc…")
key("esc")
wait(500)
log("Still running after simulated keys")
log("Press Esc within 15 seconds to stop")
wait(15s)
log("Check global shortcuts in Settings")
''',
  '03 Corner stop': '''// Enable corner stop. Wait for the prompt, then hold the pointer in a corner.

log("Moving to the top left corner…")
move(0, 0)
wait(2s)
log("Scripted movement did not trigger a stop")
move(50%, 50%)
log("Your turn. Move to a corner within 30 seconds.")
wait(30s)
log("Check that corner stop is enabled.")
''',
  '04 Dry run': '''// Run with and without dry run. The pointer should move only on the second run.

log("Moving in a square…")
move(40%, 40%, duration: 300)
move(60%, 40%, duration: 300)
move(60%, 60%, duration: 300)
move(40%, 60%, duration: 300)
key("shift")
log("Done. In dry run the cursor stays still.")
''',
  '05 Click markers and movement':
      '''// Enable click markers. The script simulates clicks, then turns off dry run to move the mouse.

set_option("dry_run", true)
log("Four simulated clicks")
for (p in [[30%, 30%], [70%, 30%], [70%, 70%], [30%, 70%]]) {
    click(p[0], p[1])
    wait(500)
}
set_option("dry_run", false)
set_option("human", true)
log("Moving along a curve from left to right")
move(20%, 50%)
move(80%, 50%)
log("Enable click markers if no rings appeared.")
''',
  '06 Time and loop limits':
      '''// Set a time limit of one minute or a loop limit of 10 before running. Restore it afterwards.

let n = 0
while (true) {
    n++
    log("iteration", n, "elapsed", round(elapsed() / 1000), "s")
    wait(1s)
}
''',
  '07 Retry after error':
      '''// Set two retries and a 3 s delay. This script fails intentionally after 2 seconds.

let attempt = load_data("retry check", 0) + 1
save_data("retry check", attempt)
log("Attempt", attempt, "error in 2 seconds")
wait(2s)
throw "Intentional error on attempt " + attempt
''',
  '08 Startup questions': '''// Answer the questions. Future automatic runs use the last saved answers.

let times = ask("How many times?", 3)
let mode = ask("Mode", "fast", options: ["fast", "slow"])
let loud = ask("Verbose logging?", true)

log("Answers:", times, mode, loud)
repeat (times) {
    if (loud) log("iteration in mode", mode)
    wait(mode == "fast" ? 300 : 1000)
}
log("Done")
''',
  '09 General checks':
      '''// Watch the log for screen and system information. This test presses F12 and moves the pointer.

let times = ask("How many rounds?", 3)
log("1. Rounds", times)

let screen = screen_size()
log("2. Screen:", screen.w, "×", screen.h)

log("3. Center pixel:", pixel(50%, 50%))

let win = active_window()
log("4. Active window:", win == null ? "none" : win.title)

log("5. CPU:", cpu_usage(), "%, RAM:", ram_usage(), "%")

notify("SmartClicker", "6. Script notification")

key("f12")
log("7. Still running after sending F12")

let count = 0
for (i in 1..times) {
    count = count + i
    move(40% + 3% * i, 50%)
    log("8. Round", i, "sum", count, "press F8 to pause")
    wait(1s)
}
save_data("general check", count)
log("9. Persistent value:", load_data("general check", 0))
log("Finished. Stop anytime with Esc or F12.")
''',
};

const englishExpectations = <String, String>{
  '01 Stop and pause': 'limit',
  '02 Ignore simulated shortcuts': 'ok',
  '03 Corner stop': 'limit',
  '04 Dry run': 'ok',
  '05 Click markers and movement': 'ok',
  '06 Time and loop limits': 'limit',
  '07 Retry after error': 'error',
  '08 Startup questions': 'ok',
  '09 General checks': 'ok',
};
