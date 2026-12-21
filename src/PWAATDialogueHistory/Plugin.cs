using System;
using System.Reflection;
using BepInEx;
using BepInEx.Configuration;
using BepInEx.Logging;
using HarmonyLib;
using InControl;
using UnityEngine;
using UnityEngine.UI;

namespace PWAATDialogueHistory
{
    [BepInPlugin(PluginGuid, PluginName, PluginVersion)]
    public class Plugin : BaseUnityPlugin
    {
        public const string PluginGuid = "com.pwaat.dialoguehistory";
        public const string PluginName = "PWAAT Dialogue History";
        public const string PluginVersion = "0.2.1";

        internal static Plugin Instance;
        internal static ManualLogSource Log;

        internal DialogueHistoryStore Store;
        internal HistoryOverlay Overlay;
        private Harmony harmony;
        private KeyCode toggleKey = KeyCode.F1;

        private ConfigEntry<int> maxEntriesConfig;
        private ConfigEntry<int> maxCharsConfig;
        private ConfigEntry<int> fontSizeConfig;
        private ConfigEntry<float> opacityConfig;
        private ConfigEntry<string> toggleKeyConfig;

        private void Awake()
        {
            Instance = this;
            Log = Logger;

            maxEntriesConfig = Config.Bind("History", "MaxEntries", 200, "Maximum dialogue pages kept in memory.");
            maxCharsConfig = Config.Bind("History", "MaxChars", 30000, "Maximum total characters kept in history.");
            fontSizeConfig = Config.Bind("UI", "FontSize", 34, "History text font size.");
            opacityConfig = Config.Bind("UI", "BackgroundOpacity", 0.88f, "History overlay background opacity (0-1).");
            toggleKeyConfig = Config.Bind("General", "ToggleKey", "F1",
                "KeyCode used to toggle dialogue history. Tab is the game's default court-record key; Esc is the game's default options key.");

            int maxEntries = Mathf.Max(10, maxEntriesConfig.Value);
            int maxChars = Mathf.Max(1000, maxCharsConfig.Value);
            Store = new DialogueHistoryStore(maxEntries, maxChars);
            Overlay = new HistoryOverlay(fontSizeConfig.Value, opacityConfig.Value, Store);
            ParseToggleKey(toggleKeyConfig.Value);

            harmony = new Harmony(PluginGuid);
            try
            {
                harmony.PatchAll(Assembly.GetExecutingAssembly());
                Log.LogInfo("[PWAATDialogueHistory] LOADED version=" + PluginVersion);
                Log.LogInfo("[PWAATDialogueHistory] PATCHED");
            }
            catch (Exception ex)
            {
                Log.LogError("[PWAATDialogueHistory] PATCH_FAILED " + ex);
            }
        }

        private void ParseToggleKey(string value)
        {
            try
            {
                if (!string.IsNullOrEmpty(value))
                {
                    toggleKey = (KeyCode)Enum.Parse(typeof(KeyCode), value.Trim(), true);
                }
            }
            catch
            {
                toggleKey = KeyCode.F1;
            }
        }

        private void Update()
        {
            try
            {
                if (Input.GetKeyDown(toggleKey))
                {
                    if (Overlay.IsOpen) CloseHistory(toggleKey, InputControlType.None);
                    else OpenHistory("keyboard");
                    return;
                }
                if (GamepadInput.IsTogglePressed())
                {
                    if (Overlay.IsOpen) CloseHistory(KeyCode.None, GamepadInput.ToggleButton);
                    else OpenHistory("gamepad");
                    return;
                }
                if (!Overlay.IsOpen) return;
                if (Input.GetKeyDown(KeyCode.Escape))
                {
                    CloseHistory(KeyCode.Escape, InputControlType.None);
                    return;
                }
                if (GamepadInput.IsClosePressed())
                {
                    CloseHistory(KeyCode.None, GamepadInput.CloseButton);
                    return;
                }
                Overlay.HandleScrollInput();
            }
            catch (Exception ex)
            {
                Log.LogError("[PWAATDialogueHistory] UPDATE_EXCEPTION " + ex);
            }
        }

        internal void OpenHistory(string source)
        {
            try
            {
                Store.CaptureCurrentPage();
                Overlay.Open(GetGameFont(), GetCurrentLanguage());
                Log.LogInfo("[PWAATDialogueHistory] UI_OPEN entries=" + Store.Count + " source=" + source);
            }
            catch (Exception ex)
            {
                Log.LogError("[PWAATDialogueHistory] OPEN_EXCEPTION " + ex);
            }
        }

        internal void CloseHistory(KeyCode closedByKey, InputControlType closedByGamepadButton)
        {
            try
            {
                Overlay.Close(closedByKey, closedByGamepadButton);
                if (TouchSystem.instance != null)
                {
                    TouchSystem.instance.TouchReset();
                }
                string source = closedByGamepadButton != InputControlType.None ? "gamepad" : "keyboard";
                Log.LogInfo("[PWAATDialogueHistory] UI_CLOSE entries=" + Store.Count + " source=" + source);
            }
            catch (Exception ex)
            {
                Log.LogError("[PWAATDialogueHistory] CLOSE_EXCEPTION " + ex);
            }
        }

        internal void OnScenarioLoaded(string path)
        {
            if (Store != null)
            {
                Store.Clear();
            }
        }

        private Font GetGameFont()
        {
            try
            {
                messageBoardCtrl board = messageBoardCtrl.instance;
                if (board != null && board.line_list != null && board.line_list.Count > 0)
                {
                    Text first = board.line_list[0];
                    if (first != null && first.font != null) return first.font;
                }
            }
            catch
            {
            }
            try
            {
                return Resources.GetBuiltinResource<Font>("Arial.ttf");
            }
            catch
            {
                return null;
            }
        }

        private int GetCurrentLanguage()
        {
            try
            {
                return (int)GSStatic.global_work_.language;
            }
            catch
            {
                return 1;
            }
        }

        private void OnDestroy()
        {
            try
            {
                if (Overlay != null) Overlay.Destroy();
                if (harmony != null) harmony.UnpatchSelf();
            }
            catch
            {
            }
        }
    }
}
