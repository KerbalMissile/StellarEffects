@echo off
setlocal

set "ROOT=%~dp0.."
set "PROJECT=%ROOT%\Source\StellarEffects.csproj"
set "UNITY_PROJECT=%ROOT%\Unity\StellarEffectsShaders"
set "BUNDLES=%UNITY_PROJECT%\AssetBundles"
set "LOG=%ROOT%\Build\unity.log"

dotnet build "%PROJECT%" -c Release %*
if errorlevel 1 (
    echo.
    echo Build failed.
    pause
    exit /b 1
)

if not exist "%ROOT%\Plugins\StellarEffects.dll" (
    echo.
    echo Build succeeded but Plugins\StellarEffects.dll was not found.
    pause
    exit /b 1
)

if not exist "%UNITY_PROJECT%" (
    echo.
    echo Unity project not found at %UNITY_PROJECT%
    pause
    exit /b 1
)

if not defined UNITY_EXE (
    set "UNITY_EXE=C:\Program Files\Unity\Hub\Editor\2019.4.18f1\Editor\Unity.exe"
)

if not exist "%UNITY_EXE%" (
    echo.
    echo Unity 2019.4 not found. Set the UNITY_EXE environment variable to your Unity.exe.
    pause
    exit /b 1
)

if not exist "%ROOT%\Build" mkdir "%ROOT%\Build"

for %%T in (StandaloneWindows64 StandaloneLinux64 StandaloneOSX) do (
    if exist "%BUNDLES%\%%T\stellareffects" del "%BUNDLES%\%%T\stellareffects"
)

echo.
echo Building shader bundles...
"%UNITY_EXE%" -batchmode -quit -projectPath "%UNITY_PROJECT%" -executeMethod StellarEffects.Editor.BuildBundles.Build -logFile "%LOG%"
if errorlevel 1 (
    echo Unity build failed. See Build\unity.log
    pause
    exit /b 1
)

set "BUILT=0"
if exist "%BUNDLES%\StandaloneWindows64\stellareffects" (
    if not exist "%ROOT%\Shaders\Windows" mkdir "%ROOT%\Shaders\Windows"
    copy /y "%BUNDLES%\StandaloneWindows64\stellareffects" "%ROOT%\Shaders\Windows\stellareffects.bundle" >nul
    echo Done: Shaders\Windows\stellareffects.bundle
    set "BUILT=1"
)
if exist "%BUNDLES%\StandaloneLinux64\stellareffects" (
    if not exist "%ROOT%\Shaders\Linux" mkdir "%ROOT%\Shaders\Linux"
    copy /y "%BUNDLES%\StandaloneLinux64\stellareffects" "%ROOT%\Shaders\Linux\stellareffects.bundle" >nul
    echo Done: Shaders\Linux\stellareffects.bundle
    set "BUILT=1"
)
if exist "%BUNDLES%\StandaloneOSX\stellareffects" (
    if not exist "%ROOT%\Shaders\OSX" mkdir "%ROOT%\Shaders\OSX"
    copy /y "%BUNDLES%\StandaloneOSX\stellareffects" "%ROOT%\Shaders\OSX\stellareffects.bundle" >nul
    echo Done: Shaders\OSX\stellareffects.bundle
    set "BUILT=1"
)

if exist "%ROOT%\Shaders\stellareffects.bundle" del "%ROOT%\Shaders\stellareffects.bundle"

if "%BUILT%"=="0" (
    echo Unity finished but no bundles were produced. See Build\unity.log
    pause
    exit /b 1
)

echo.
echo Done: Plugins\StellarEffects.dll

endlocal
