# SmartClicker

[Русский](README.md) · **English** · [Download for Windows x64](https://github.com/m8x3a2/SmartClicker/releases/latest) · [Build checks](https://github.com/m8x3a2/SmartClicker/actions/workflows/check.yml)

SmartClicker records mouse and keyboard actions as an editable script. Add a delay, check a pixel, wait for an image or read text from the screen. The text editor and visual blocks share one `.cks` file.

![The same script shown as blocks and code side by side](docs/screenshots/en/04-split.png)

## First run

1. Download `SmartClicker-1.0.0-windows-x64.zip` from [Releases](https://github.com/m8x3a2/SmartClicker/releases). Extract **the entire archive** and open `smart_clicker.exe`. Windows 10 and 11 x64 are supported. No installer is needed.
2. Open **Scripts**, create an empty script, paste the example below and save with `Ctrl+S`. To switch from Russian, open **Настройки → Язык → English**.
3. Enable **Dry run**, click **Run** and watch the log. The default controls are `F8` to pause or resume and `F12` to stop.
4. Before trying real clicks, choose a harmless target, check its color and review the code. Then turn off **Dry run**.

The executable is unsigned. If Windows shows a warning, check where the ZIP came from. To compare the archive with the release's `.sha256` file, run `Get-FileHash .\SmartClicker-1.0.0-windows-x64.zip -Algorithm SHA256` in PowerShell.

## One script, three ways to read it

The script checks a point halfway across the screen and 80% down. When the pixel is close to green `#22CC44`, it clicks and logs `OK`. Otherwise it logs `...`. It waits one second after each check. The final `5 / 5` counts checks. There may be fewer clicks.

### 1. Code

```js
let rounds = 5
let delay = 1s

repeat (rounds) {
    if (pixel_is(50%, 80%, "#22CC44", tolerance: 20)) {
        click(50%, 80%)
        log("OK")
    } else {
        log("...")
    }
    wait(delay)
}

log("5 / 5")
```

![ClickScript editor with a pixel condition and the results of five checks](docs/screenshots/en/01-code.png)

### 2. Blocks with words

Click the puzzle piece above the editor and choose **Blocks**. You can also cycle through views with `Ctrl+B`. The nested blocks show which actions repeat and what happens when the color matches. Edit numbers and text directly in the fields.

![A repeat block containing a color test, click and delay](docs/screenshots/en/02-words.png)

### 3. Blocks with code labels

Click **Aa** below the block categories. The labels change to commands such as `repeat`, `pixel_is` and `click`. Click `</>` to return to words. Choose **Blocks and code** above the editor to see both views side by side, as in the first screenshot.

![The same blocks with ClickScript command names](docs/screenshots/en/03-block-code.png)

## Build your own workflow

### Start with a template

Choose an auto clicker, watch a region or wait for a button. Fill in the fields and preview the script. Pick a finite number of repetitions for your first run. Setting the count to `0` repeats indefinitely.

![Auto clicker template with code preview](docs/screenshots/en/05-templates.png)

### Record actions

Press `F9` to start recording. Quick settings let you capture clicks, cursor stops or the full path. During recording, press `F3` to use ghost mode. It records clicks and keystrokes without sending them to other programs. Mouse wheel events still pass through. Press `F12` to finish.

![Recording options for mouse movement, window focus and coordinates](docs/screenshots/en/07-recording.png)

### Pick a point or read a label

Open **Tools** to pick coordinates, a color or a region. Freeze the screen to select a point without clicking through to the underlying program. In **Pictures**, save a reference image, try matching it or read text from the captured region. PaddleOCR is included in the ZIP and works offline.

![Screen and window coordinates, color picker and visual markers](docs/screenshots/en/08-tools.png)

### Find a command

Press `Ctrl+K` and type part of an action name. Use `Ctrl+Shift+F` to search all scripts. Click a line number to set a breakpoint, then inspect **Variables** below the editor when execution pauses.

![SmartClicker command palette](docs/screenshots/en/06-commands.png)

### Schedule a run

**Autorun** can run a script on a schedule, when a program opens or gains focus, or when a file changes. Keep SmartClicker open or minimized to the system tray. Review completed runs in **History**.

![Daily schedules and a recurring task every 15 minutes](docs/screenshots/en/09-autorun.png)

### Explore the guides

**Help** includes the block editor guide, OCR examples and the ClickScript reference. Press `Ctrl+F` to search a guide or export all guides as a ZIP. To add a language, open **Settings → Language**, export the JSON sample, translate the `text` values and import the file.

![English help with the list of guides](docs/screenshots/en/10-help.png)

## Data and safety

- Scripts, preferences, notes and history live in `%APPDATA%\SmartClicker` by default. In **Settings → Data folder**, choose a different location or use `userdata` beside the executable for portable use. Make a backup before updating.
- Review imported scripts. They can write files, launch programs and turn off dry run with `set_option("dry_run", false)`. Start with `smart_clicker.exe --safe` to disable automation.
- Use `smart_clicker.exe --check "Script name"` to check a script without running it. Results go to `files\check.json`. External starts via `--run` can be disabled in Settings.
- Inspect error reports before sharing them. They can contain source code, logs and a screenshot. The AI prompt includes your notes.

## Build on Windows

Install Flutter 3.47.7 and Visual Studio Build Tools with desktop C++ support and the Windows SDK. Run these commands in PowerShell from the repository root.

```powershell
cd SmartClicker
flutter pub get
flutter analyze
flutter test
flutter build windows --release --dart-define=APP_VERSION=1.0.0
.\tool\check_windows_bundle.ps1
```

Output is in `build\windows\x64\runner\Release`. The bundle check adds the Visual C++ runtime and tests `--check` in a temporary copy. Run `flutter test tool/readme_test.dart` to regenerate both sets of screenshots from the actual widgets with demo data.

[Architecture (Russian)](docs/ARCHITECTURE.md) · [Release workflow](.github/workflows/release.yml)
