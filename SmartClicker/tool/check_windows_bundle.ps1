# Run from SmartClicker after flutter build windows --release.
# Copy only the app-local x64 runtime dependencies of the runner and ONNX.
$ErrorActionPreference = 'Stop'
$root = Resolve-Path 'build/windows/x64/runner/Release'
$vswhere = Join-Path ${env:ProgramFiles(x86)} 'Microsoft Visual Studio/Installer/vswhere.exe'
$vs = & $vswhere -latest -products '*' -requires Microsoft.VisualStudio.Component.VC.Tools.x86.x64 -property installationPath
if (!$vs) { throw 'Visual Studio C++ tools not found' }
$crt = Get-ChildItem "$vs/VC/Redist/MSVC/*/x64/Microsoft.VC*.CRT" -Directory |
    Sort-Object { [version]$_.Parent.Parent.Name } -Descending | Select-Object -First 1
if (!$crt) { throw 'No x64 Visual C++ redistributable found' }
foreach ($dll in 'msvcp140.dll','msvcp140_1.dll','vcruntime140.dll','vcruntime140_1.dll') {
    Copy-Item -LiteralPath (Join-Path $crt.FullName $dll) -Destination $root -Force
}

# Fail closed if a new build output or a local profile would enter the ZIP.
# Review additions when changing the pinned Flutter SDK or dependencies.
$allowed = @(
    'smart_clicker.exe', 'flutter_windows.dll',
    'msvcp140.dll', 'msvcp140_1.dll', 'vcruntime140.dll', 'vcruntime140_1.dll',
    'data/app.so', 'data/icudtl.dat',
    'data/flutter_assets/AssetManifest.bin', 'data/flutter_assets/FontManifest.json',
    'data/flutter_assets/NativeAssetsManifest.json', 'data/flutter_assets/NOTICES.Z',
    'data/flutter_assets/fonts/MaterialIcons-Regular.otf',
    'data/flutter_assets/packages/cupertino_icons/assets/CupertinoIcons.ttf',
    'data/flutter_assets/shaders/ink_sparkle.frag', 'data/flutter_assets/shaders/stretch_effect.frag',
    'data/ocr/onnxruntime.dll', 'data/ocr/ch_PP-OCRv5_mobile_det.onnx',
    'data/ocr/eslav_PP-OCRv5_rec_mobile_infer.onnx', 'data/ocr/ppocrv5_eslav_dict.txt',
    'data/ocr/LICENSES.txt'
)
# Some incremental Flutter builds leave an empty native-assets manifest.
# A clean build does not need it. Never accept extra keys or local paths.
$manifest = Join-Path $root.Path 'native_assets.json'
if (Test-Path -LiteralPath $manifest -PathType Leaf) {
    $content = Get-Content -LiteralPath $manifest -Raw
    if ($content -cnotmatch '^\s*\{\s*"format-version"\s*:\s*\[\s*1\s*,\s*0\s*,\s*0\s*\]\s*,\s*"native-assets"\s*:\s*\{\s*\}\s*\}\s*$') {
        throw 'Unexpected native_assets.json contents'
    }
    $allowed += 'native_assets.json'
}
$files = Get-ChildItem -LiteralPath $root.Path -Recurse -Force -File | ForEach-Object {
    $_.FullName.Substring($root.Path.Length + 1).Replace('\', '/')
}
$unexpected = Compare-Object -ReferenceObject $allowed -DifferenceObject $files -CaseSensitive
if ($unexpected) { throw "Unexpected or missing bundle files: $($unexpected.InputObject -join ', ')" }
Write-Output "Verified $($files.Count) application files against the release allowlist."

# Use a private, disposable portable profile. --check must never run the script.
$temp = New-Item -ItemType Directory -Path (Join-Path ([IO.Path]::GetTempPath()) ([guid]::NewGuid().ToString()))
try {
    Copy-Item "$root/*" -Destination $temp.FullName -Recurse
    $scripts = New-Item -ItemType Directory -Path (Join-Path $temp.FullName 'userdata/scripts') -Force
    Set-Content -LiteralPath (Join-Path $temp.FullName 'userdata/settings.json') -Value '{"language":"en"}' -Encoding ascii
    $exe = Join-Path $temp.FullName 'smart_clicker.exe'
    foreach ($case in @(
        @{Name='valid'; Code='repeat (5) { log("OK") wait(1s) }'; Exit=0},
        @{Name='invalid'; Code='clik(1,2)'; Exit=1},
        @{Name='missing'; Code=$null; Exit=1}
    )) {
        if ($case.Code) {
            Set-Content -LiteralPath (Join-Path $scripts.FullName ($case.Name + '.cks')) -Value $case.Code -Encoding utf8
        }
        $proc = Start-Process -FilePath $exe -ArgumentList '--check',$case.Name -WindowStyle Hidden -PassThru
        if (!$proc.WaitForExit(30000)) {
            $proc.Kill()
            throw "Timeout checking $($case.Name)"
        }
        $report = Get-Content -LiteralPath (Join-Path $temp.FullName 'userdata/files/check.json') -Raw | ConvertFrom-Json
        if ($proc.ExitCode -ne $case.Exit -or $report.script -ne $case.Name -or
            $report.ok -ne ($case.Exit -eq 0) -or $report.found -ne ($null -ne $case.Code)) {
            throw "Unexpected --check result for $($case.Name): $($proc.ExitCode)"
        }
        if ($case.Name -eq 'missing' -and $report.issues[0].message -notlike '*not found*') {
            throw 'The packaged checker did not use the selected language'
        }
        Write-Output "OK --check $($case.Name) (exit $($proc.ExitCode))"
    }
} finally {
    if ($temp.Parent.FullName -eq ([IO.Path]::GetTempPath()).TrimEnd('\') -and $temp.Name -match '^[a-f0-9-]{36}$') {
        Remove-Item -LiteralPath $temp.FullName -Recurse -Force
    }
}
