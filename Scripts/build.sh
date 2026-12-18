#!/usr/bin/env bash
set -e

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
PROJECT="$ROOT/Source/StellarEffects.csproj"
UNITY_PROJECT="$ROOT/Unity/StellarEffectsShaders"
BUNDLES="$UNITY_PROJECT/AssetBundles"
LOG="$ROOT/Build/unity.log"

dotnet build "$PROJECT" -c Release "$@"

if [ ! -f "$ROOT/Plugins/StellarEffects.dll" ]; then
    echo
    echo "Build succeeded but Plugins/StellarEffects.dll was not found."
    exit 1
fi

if [ ! -d "$UNITY_PROJECT" ]; then
    echo
    echo "Unity project not found at $UNITY_PROJECT"
    exit 1
fi

if [ -z "$UNITY_EXE" ]; then
    if [ -x "$HOME/Unity/Hub/Editor/2019.4.18f1/Editor/Unity" ]; then
        UNITY_EXE="$HOME/Unity/Hub/Editor/2019.4.18f1/Editor/Unity"
    elif [ -x "/opt/Unity/Editor/Unity" ]; then
        UNITY_EXE="/opt/Unity/Editor/Unity"
    elif [ -x "/Applications/Unity/Hub/Editor/2019.4.18f1/Unity.app/Contents/MacOS/Unity" ]; then
        UNITY_EXE="/Applications/Unity/Hub/Editor/2019.4.18f1/Unity.app/Contents/MacOS/Unity"
    fi
fi

if [ -z "$UNITY_EXE" ] || [ ! -x "$UNITY_EXE" ]; then
    echo
    echo "Unity 2019.4 not found. Set the UNITY_EXE environment variable to your Unity editor."
    exit 1
fi

mkdir -p "$ROOT/Build"
rm -f "$BUNDLES/StandaloneWindows64/stellareffects" "$BUNDLES/StandaloneLinux64/stellareffects" "$BUNDLES/StandaloneOSX/stellareffects"

echo
echo "Building shader bundles..."
"$UNITY_EXE" -batchmode -quit -projectPath "$UNITY_PROJECT" -executeMethod StellarEffects.Editor.BuildBundles.Build -logFile "$LOG"

BUILT=0

copy_bundle() {
    if [ -f "$BUNDLES/$1/stellareffects" ]; then
        mkdir -p "$ROOT/Shaders/$2"
        cp "$BUNDLES/$1/stellareffects" "$ROOT/Shaders/$2/stellareffects.bundle"
        echo "Done: Shaders/$2/stellareffects.bundle"
        BUILT=1
    fi
}

copy_bundle StandaloneWindows64 Windows
copy_bundle StandaloneLinux64 Linux
copy_bundle StandaloneOSX OSX

rm -f "$ROOT/Shaders/stellareffects.bundle"

if [ "$BUILT" -eq 0 ]; then
    echo "Unity finished but no bundles were produced. See Build/unity.log"
    exit 1
fi

echo
echo "Done: Plugins/StellarEffects.dll"
