using System;
using System.Collections.Generic;
using UnityEngine;
using UnityEngine.UI;

namespace PWAATDialogueHistory
{
    internal sealed class DialogueEntry
    {
        public string Key;
        public string BaseKey;
        public string Speaker;
        public readonly List<string> Lines = new List<string>();
        public bool IsPartial;
    }

    internal sealed class DialogueHistoryStore
    {
        private readonly List<DialogueEntry> entries = new List<DialogueEntry>();
        private readonly HashSet<string> finalizedKeys = new HashSet<string>();
        private readonly int maxEntries;
        private readonly int maxChars;
        private string currentScene = string.Empty;

        public DialogueHistoryStore(int maxEntries, int maxChars)
        {
            this.maxEntries = Mathf.Max(10, maxEntries);
            this.maxChars = Mathf.Max(1000, maxChars);
        }

        public int Count
        {
            get { return entries.Count; }
        }

        public List<DialogueEntry> Entries
        {
            get { return entries; }
        }

        public void Clear()
        {
            entries.Clear();
            finalizedKeys.Clear();
            currentScene = string.Empty;
        }

        public bool CaptureFromWork(MessageWork work, bool partial)
        {
            if (work == null || work.message_type != WindowType.MAIN) return false;
            messageBoardCtrl board = messageBoardCtrl.instance;
            if (board == null || board.line_list == null) return false;

            List<string> lines = new List<string>();
            for (int i = 0; i < board.line_list.Count; i++)
            {
                Text text = board.line_list[i];
                if (text == null) continue;
                string value = NormalizeLine(text.text);
                if (!string.IsNullOrEmpty(value)) lines.Add(value);
            }
            if (lines.Count == 0) return false;

            string path = work.mdt_path ?? string.Empty;
            string sceneKey = BuildSceneKey(path);
            if (sceneKey != currentScene)
            {
                entries.Clear();
                finalizedKeys.Clear();
                currentScene = sceneKey;
            }

            string baseKey = path + "|" + work.now_no;
            string pageKey = baseKey + "|" + work.mdt_index;
            string speaker = GetSpeakerName(board);

            if (partial)
            {
                if (finalizedKeys.Contains(pageKey)) return false;
                DialogueEntry last = entries.Count > 0 ? entries[entries.Count - 1] : null;
                if (last != null && last.IsPartial && last.BaseKey == baseKey)
                {
                    ReplaceLines(last, lines);
                    last.Speaker = speaker;
                    return true;
                }
                DialogueEntry entry = new DialogueEntry();
                entry.Key = pageKey;
                entry.BaseKey = baseKey;
                entry.Speaker = speaker;
                entry.IsPartial = true;
                entry.Lines.AddRange(lines);
                entries.Add(entry);
                TrimLimits();
                return true;
            }

            if (finalizedKeys.Contains(pageKey)) return false;
            DialogueEntry lastEntry = entries.Count > 0 ? entries[entries.Count - 1] : null;
            if (lastEntry != null && lastEntry.IsPartial && lastEntry.BaseKey == baseKey)
            {
                lastEntry.Key = pageKey;
                lastEntry.IsPartial = false;
                lastEntry.Speaker = speaker;
                ReplaceLines(lastEntry, lines);
                finalizedKeys.Add(pageKey);
                TrimLimits();
                LogCapture(pageKey, lines, speaker);
                return true;
            }

            DialogueEntry added = new DialogueEntry();
            added.Key = pageKey;
            added.BaseKey = baseKey;
            added.Speaker = speaker;
            added.IsPartial = false;
            added.Lines.AddRange(lines);
            entries.Add(added);
            finalizedKeys.Add(pageKey);
            TrimLimits();
            LogCapture(pageKey, lines, speaker);
            return true;
        }

        public bool CaptureCurrentPage()
        {
            try
            {
                MessageWork work = MessageSystem.GetActiveMessageWork();
                if (work == null || work.message_type != WindowType.MAIN) return false;
                return CaptureFromWork(work, true);
            }
            catch (Exception ex)
            {
                if (Plugin.Log != null) Plugin.Log.LogError("[PWAATDialogueHistory] CAPTURE_CURRENT_EXCEPTION " + ex);
                return false;
            }
        }

        private static void ReplaceLines(DialogueEntry entry, List<string> lines)
        {
            entry.Lines.Clear();
            entry.Lines.AddRange(lines);
        }

        private static string NormalizeLine(string value)
        {
            if (string.IsNullOrEmpty(value)) return string.Empty;
            value = value.Replace("\r", string.Empty).Replace("\n", " ");
            return value.Trim();
        }

        private static string BuildSceneKey(string path)
        {
            try
            {
                return (int)GSStatic.global_work_.title + "|" + GSStatic.global_work_.scenario + "|" +
                       (int)GSStatic.global_work_.language + "|" + path;
            }
            catch
            {
                return path;
            }
        }

        private static string GetSpeakerName(messageBoardCtrl board)
        {
            try
            {
                AssetBundleSprite sprite = board.sprite_name;
                if (sprite == null) return string.Empty;
                int title = (int)GSStatic.global_work_.title;
                int language = (int)GSStatic.global_work_.language;
                return SpeakerNameTable.Lookup(title, language, sprite.active, sprite.sprite_no_);
            }
            catch
            {
                return string.Empty;
            }
        }

        private void TrimLimits()
        {
            while (entries.Count > maxEntries && entries.Count > 1)
            {
                entries.RemoveAt(0);
            }
            int total = 0;
            for (int i = 0; i < entries.Count; i++)
            {
                total += EntryLength(entries[i]);
            }
            while (total > maxChars && entries.Count > 1)
            {
                total -= EntryLength(entries[0]);
                entries.RemoveAt(0);
            }
        }

        private static int EntryLength(DialogueEntry entry)
        {
            int total = string.IsNullOrEmpty(entry.Speaker) ? 0 : entry.Speaker.Length;
            for (int i = 0; i < entry.Lines.Count; i++) total += entry.Lines[i].Length;
            return total;
        }

        private static void LogCapture(string key, List<string> lines, string speaker)
        {
            if (Plugin.Log == null) return;
            int chars = 0;
            for (int i = 0; i < lines.Count; i++) chars += lines[i].Length;
            Plugin.Log.LogInfo("[PWAATDialogueHistory] CAPTURE key=" + key + " lines=" + lines.Count +
                               " chars=" + chars + " speaker=" + (speaker ?? string.Empty));
        }
    }
}
