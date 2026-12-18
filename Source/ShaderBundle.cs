using UnityEngine;

namespace StellarEffects
{
    internal static class ShaderBundle
    {
        private const string Folder = "GameData/StellarEffects/Shaders";
        private const string FileName = "stellareffects.bundle";

        public static string Path
        {
            get { return System.IO.Path.Combine(Folder, PlatformFolder(), FileName); }
        }

        private static string PlatformFolder()
        {
            switch (Application.platform)
            {
                case RuntimePlatform.LinuxPlayer: return "Linux";
                case RuntimePlatform.OSXPlayer: return "OSX";
                default: return "Windows";
            }
        }
    }
}
