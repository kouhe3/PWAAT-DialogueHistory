using System;
using HarmonyLib;

namespace PWAATDialogueHistory
{
    internal static class HistoryUiState
    {
        public static bool SuppressGame
        {
            get
            {
                try
                {
                    return Plugin.Instance != null && Plugin.Instance.Overlay != null && Plugin.Instance.Overlay.SuppressGame;
                }
                catch
                {
                    return false;
                }
            }
        }
    }

    internal static class PageCapture
    {
        public static void TryCapture(MessageWork message_work)
        {
            try
            {
                if (Plugin.Instance != null && Plugin.Instance.Store != null)
                {
                    Plugin.Instance.Store.CaptureFromWork(message_work, false);
                }
            }
            catch (Exception ex)
            {
                if (Plugin.Log != null) Plugin.Log.LogError("[PWAATDialogueHistory] CAPTURE_EXCEPTION " + ex);
            }
        }
    }

    [HarmonyPatch(typeof(MessageSystem), "CodeProc_02")]
    internal static class CodeProc02Patch
    {
        private static void Prefix(MessageWork message_work)
        {
            PageCapture.TryCapture(message_work);
        }
    }

    [HarmonyPatch(typeof(MessageSystem), "CodeProc_2e")]
    internal static class CodeProc2ePatch
    {
        private static void Prefix(MessageWork message_work)
        {
            PageCapture.TryCapture(message_work);
        }
    }

    [HarmonyPatch(typeof(MessageSystem), "CodeProc_15")]
    internal static class CodeProc15Patch
    {
        private static void Prefix(MessageWork message_work)
        {
            PageCapture.TryCapture(message_work);
        }
    }

    [HarmonyPatch(typeof(MessageSystem), "LoadScenarioMdtFromStreamingAssets")]
    internal static class LoadScenarioMdtPatch
    {
        private static void Prefix(string path)
        {
            try
            {
                if (Plugin.Instance != null) Plugin.Instance.OnScenarioLoaded(path);
            }
            catch
            {
            }
        }
    }

    [HarmonyPatch(typeof(GSMain), "MainLoop")]
    internal static class MainLoopPatch
    {
        private static bool Prefix()
        {
            return !HistoryUiState.SuppressGame;
        }
    }

    [HarmonyPatch(typeof(padCtrl), "GetKey")]
    internal static class PadGetKeyPatch
    {
        private static bool Prefix() { return !HistoryUiState.SuppressGame; }
    }

    [HarmonyPatch(typeof(padCtrl), "GetKeyDown")]
    internal static class PadGetKeyDownPatch
    {
        private static bool Prefix() { return !HistoryUiState.SuppressGame; }
    }

    [HarmonyPatch(typeof(padCtrl), "GetKeyUp")]
    internal static class PadGetKeyUpPatch
    {
        private static bool Prefix() { return !HistoryUiState.SuppressGame; }
    }

    [HarmonyPatch(typeof(padCtrl), "InputAnyKey")]
    internal static class PadInputAnyKeyPatch
    {
        private static bool Prefix() { return !HistoryUiState.SuppressGame; }
    }

    [HarmonyPatch(typeof(padCtrl), "InputAnyKeyPad")]
    internal static class PadInputAnyKeyPadPatch
    {
        private static bool Prefix() { return !HistoryUiState.SuppressGame; }
    }

    [HarmonyPatch(typeof(padCtrl), "InputAnyKeyBord")]
    internal static class PadInputAnyKeyBordPatch
    {
        private static bool Prefix() { return !HistoryUiState.SuppressGame; }
    }

    [HarmonyPatch(typeof(padCtrl), "InputGetKey")]
    internal static class PadInputGetKeyPatch
    {
        private static bool Prefix() { return !HistoryUiState.SuppressGame; }
    }

    [HarmonyPatch(typeof(padCtrl), "InputGetKeyDown")]
    internal static class PadInputGetKeyDownPatch
    {
        private static bool Prefix() { return !HistoryUiState.SuppressGame; }
    }

    [HarmonyPatch(typeof(padCtrl), "InputGetKeyUp")]
    internal static class PadInputGetKeyUpPatch
    {
        private static bool Prefix() { return !HistoryUiState.SuppressGame; }
    }

    [HarmonyPatch(typeof(padCtrl), "InputGetMouseButton")]
    internal static class PadInputGetMouseButtonPatch
    {
        private static bool Prefix() { return !HistoryUiState.SuppressGame; }
    }

    [HarmonyPatch(typeof(padCtrl), "InputGetMouseButtonDown")]
    internal static class PadInputGetMouseButtonDownPatch
    {
        private static bool Prefix() { return !HistoryUiState.SuppressGame; }
    }

    [HarmonyPatch(typeof(padCtrl), "InputGetMouseButtonUp")]
    internal static class PadInputGetMouseButtonUpPatch
    {
        private static bool Prefix() { return !HistoryUiState.SuppressGame; }
    }

    [HarmonyPatch(typeof(InputCtrl), "GetKey")]
    internal static class InputCtrlGetKeyPatch
    {
        private static bool Prefix() { return !HistoryUiState.SuppressGame; }
    }

    [HarmonyPatch(typeof(InputCtrl), "GetKeyDown")]
    internal static class InputCtrlGetKeyDownPatch
    {
        private static bool Prefix() { return !HistoryUiState.SuppressGame; }
    }

    [HarmonyPatch(typeof(InputCtrl), "GetKeyUp")]
    internal static class InputCtrlGetKeyUpPatch
    {
        private static bool Prefix() { return !HistoryUiState.SuppressGame; }
    }
}
