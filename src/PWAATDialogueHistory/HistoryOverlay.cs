using System.Collections.Generic;
using System.Text;
using UnityEngine;
using UnityEngine.UI;

namespace PWAATDialogueHistory
{
    internal sealed class HistoryOverlay
    {
        private readonly int fontSize;
        private readonly float opacity;
        private readonly DialogueHistoryStore store;
        private GameObject root;
        private RectTransform viewportRect;
        private RectTransform contentRect;
        private Text headerText;
        private Text bodyText;
        private Text footerText;
        private Font gameFont;
        private bool isOpen;
        private KeyCode suppressKey = KeyCode.None;
        private int suppressUntilFrame = -1;
        private float suppressUntilTime = -1f;
        private float scrollOffset;
        private float maxScroll;

        public HistoryOverlay(int fontSize, float opacity, DialogueHistoryStore store)
        {
            this.fontSize = Mathf.Clamp(fontSize, 18, 72);
            this.opacity = Mathf.Clamp01(opacity);
            this.store = store;
        }

        public bool IsOpen
        {
            get { return isOpen; }
        }

        public bool SuppressGame
        {
            get
            {
                if (isOpen) return true;
                if (suppressKey != KeyCode.None && Input.GetKey(suppressKey)) return true;
                if (Time.frameCount <= suppressUntilFrame) return true;
                if (Time.unscaledTime < suppressUntilTime) return true;
                suppressKey = KeyCode.None;
                return false;
            }
        }

        public void Open(Font font, int language)
        {
            if (root == null) Create();
            if (font != null) gameFont = font;
            if (gameFont == null)
            {
                try { gameFont = Resources.GetBuiltinResource<Font>("Arial.ttf"); } catch { }
            }
            ApplyFonts();
            headerText.text = GetTitleText(language);
            footerText.text = GetFooterText(language);
            root.SetActive(true);
            isOpen = true;
            Canvas.ForceUpdateCanvases();
            RebuildBody(GetEmptyText(language));
            scrollOffset = maxScroll;
            ApplyScroll();
            Canvas.ForceUpdateCanvases();
        }

        public void Close(KeyCode closedByKey)
        {
            isOpen = false;
            suppressKey = closedByKey;
            suppressUntilFrame = Time.frameCount + 1;
            suppressUntilTime = Time.unscaledTime + 0.1f;
            if (root != null) root.SetActive(false);
        }

        public void Destroy()
        {
            isOpen = false;
            suppressKey = KeyCode.None;
            suppressUntilFrame = -1;
            suppressUntilTime = -1f;
            if (root != null)
            {
                Object.Destroy(root);
                root = null;
            }
        }

        public void HandleScrollInput()
        {
            if (!isOpen || root == null) return;
            float before = scrollOffset;
            float wheel = Input.mouseScrollDelta.y;
            if (Mathf.Abs(wheel) > 0.001f)
            {
                scrollOffset -= wheel * 120f;
            }
            if (Input.GetKeyDown(KeyCode.UpArrow) || Input.GetKeyDown(KeyCode.W)) scrollOffset -= 90f;
            if (Input.GetKeyDown(KeyCode.DownArrow) || Input.GetKeyDown(KeyCode.S)) scrollOffset += 90f;
            if (Input.GetKeyDown(KeyCode.PageUp)) scrollOffset -= Mathf.Max(150f, viewportRect.rect.height * 0.8f);
            if (Input.GetKeyDown(KeyCode.PageDown)) scrollOffset += Mathf.Max(150f, viewportRect.rect.height * 0.8f);
            if (Input.GetKeyDown(KeyCode.Home)) scrollOffset = 0f;
            if (Input.GetKeyDown(KeyCode.End)) scrollOffset = maxScroll;
            if (Mathf.Abs(scrollOffset - before) > 0.001f)
            {
                scrollOffset = Mathf.Clamp(scrollOffset, 0f, maxScroll);
                ApplyScroll();
            }
        }

        private void Create()
        {
            root = new GameObject("PWAATDialogueHistoryCanvas", typeof(RectTransform), typeof(Canvas), typeof(CanvasScaler));
            Object.DontDestroyOnLoad(root);
            Canvas canvas = root.GetComponent<Canvas>();
            canvas.renderMode = RenderMode.ScreenSpaceOverlay;
            canvas.sortingOrder = 32760;
            CanvasScaler scaler = root.GetComponent<CanvasScaler>();
            scaler.uiScaleMode = CanvasScaler.ScaleMode.ScaleWithScreenSize;
            scaler.referenceResolution = new Vector2(1920f, 1080f);
            scaler.screenMatchMode = CanvasScaler.ScreenMatchMode.MatchWidthOrHeight;
            scaler.matchWidthOrHeight = 0.5f;
            Stretch(root.GetComponent<RectTransform>());

            Image background = CreateImage("Background", root.transform, new Color(0.025f, 0.035f, 0.06f, opacity));
            Stretch(background.rectTransform);

            headerText = CreateText("Header", root.transform, 42, new Color(1f, 0.91f, 0.68f, 1f));
            RectTransform headerRect = headerText.rectTransform;
            headerRect.anchorMin = new Vector2(0f, 1f);
            headerRect.anchorMax = new Vector2(1f, 1f);
            headerRect.pivot = new Vector2(0.5f, 1f);
            headerRect.sizeDelta = new Vector2(-160f, 74f);
            headerRect.anchoredPosition = new Vector2(0f, -26f);
            headerText.alignment = TextAnchor.MiddleLeft;

            Image divider = CreateImage("Divider", root.transform, new Color(1f, 1f, 1f, 0.22f));
            RectTransform dividerRect = divider.rectTransform;
            dividerRect.anchorMin = new Vector2(0f, 1f);
            dividerRect.anchorMax = new Vector2(1f, 1f);
            dividerRect.pivot = new Vector2(0.5f, 1f);
            dividerRect.sizeDelta = new Vector2(-160f, 2f);
            dividerRect.anchoredPosition = new Vector2(0f, -108f);

            viewportRect = CreateRect("Viewport", root.transform);
            viewportRect.anchorMin = Vector2.zero;
            viewportRect.anchorMax = Vector2.one;
            viewportRect.offsetMin = new Vector2(80f, 72f);
            viewportRect.offsetMax = new Vector2(-80f, -124f);
            viewportRect.gameObject.AddComponent<RectMask2D>();

            contentRect = CreateRect("Content", viewportRect);
            contentRect.anchorMin = new Vector2(0f, 1f);
            contentRect.anchorMax = new Vector2(0f, 1f);
            contentRect.pivot = new Vector2(0f, 1f);
            contentRect.sizeDelta = new Vector2(1700f, 100f);
            contentRect.anchoredPosition = Vector2.zero;

            bodyText = CreateText("Body", contentRect, fontSize, new Color(0.95f, 0.96f, 0.98f, 1f));
            RectTransform bodyRect = bodyText.rectTransform;
            bodyRect.anchorMin = new Vector2(0f, 1f);
            bodyRect.anchorMax = new Vector2(0f, 1f);
            bodyRect.pivot = new Vector2(0f, 1f);
            bodyRect.sizeDelta = new Vector2(1700f, 100f);
            bodyRect.anchoredPosition = new Vector2(24f, -24f);
            bodyText.lineSpacing = 1.15f;

            footerText = CreateText("Footer", root.transform, 24, new Color(0.78f, 0.82f, 0.9f, 1f));
            RectTransform footerRect = footerText.rectTransform;
            footerRect.anchorMin = new Vector2(0f, 0f);
            footerRect.anchorMax = new Vector2(1f, 0f);
            footerRect.pivot = new Vector2(0.5f, 0f);
            footerRect.sizeDelta = new Vector2(-160f, 40f);
            footerRect.anchoredPosition = new Vector2(0f, 22f);
            footerText.alignment = TextAnchor.MiddleCenter;

            root.SetActive(false);
        }

        private void ApplyFonts()
        {
            if (gameFont == null) return;
            if (headerText != null) headerText.font = gameFont;
            if (bodyText != null) bodyText.font = gameFont;
            if (footerText != null) footerText.font = gameFont;
        }

        private void RebuildBody(string emptyText)
        {
            bodyText.text = BuildFormattedText(emptyText);
            Canvas.ForceUpdateCanvases();
            float viewW = viewportRect.rect.width;
            float viewH = viewportRect.rect.height;
            if (viewW < 10f) viewW = 1760f;
            if (viewH < 10f) viewH = 880f;
            float pad = 24f;
            float textW = Mathf.Max(100f, viewW - pad * 2f);
            bodyText.rectTransform.sizeDelta = new Vector2(textW, 10f);
            Canvas.ForceUpdateCanvases();
            float height = bodyText.preferredHeight;
            if (float.IsNaN(height) || height < 10f) height = 10f;
            bodyText.rectTransform.sizeDelta = new Vector2(textW, height);
            bodyText.rectTransform.anchoredPosition = new Vector2(pad, -pad);
            float contentH = height + pad * 2f;
            contentRect.sizeDelta = new Vector2(viewW, contentH);
            maxScroll = Mathf.Max(0f, contentH - viewH);
        }

        private string BuildFormattedText(string emptyText)
        {
            if (store.Count == 0) return emptyText;
            StringBuilder sb = new StringBuilder();
            for (int i = 0; i < store.Entries.Count; i++)
            {
                DialogueEntry entry = store.Entries[i];
                if (!string.IsNullOrEmpty(entry.Speaker))
                {
                    sb.Append("<b><color=#F4D36B>").Append(entry.Speaker).Append("</color></b>\n");
                }
                for (int j = 0; j < entry.Lines.Count; j++)
                {
                    sb.Append(entry.Lines[j]).Append('\n');
                }
                if (i < store.Entries.Count - 1) sb.Append('\n');
            }
            return sb.ToString();
        }

        private void ApplyScroll()
        {
            if (contentRect != null) contentRect.anchoredPosition = new Vector2(0f, scrollOffset);
        }

        private static void Stretch(RectTransform rect)
        {
            rect.anchorMin = Vector2.zero;
            rect.anchorMax = Vector2.one;
            rect.offsetMin = Vector2.zero;
            rect.offsetMax = Vector2.zero;
        }

        private static RectTransform CreateRect(string name, Transform parent)
        {
            GameObject go = new GameObject(name, typeof(RectTransform));
            RectTransform rect = go.GetComponent<RectTransform>();
            rect.SetParent(parent, false);
            return rect;
        }

        private static Image CreateImage(string name, Transform parent, Color color)
        {
            GameObject go = new GameObject(name, typeof(RectTransform), typeof(Image));
            go.transform.SetParent(parent, false);
            Image image = go.GetComponent<Image>();
            image.color = color;
            image.raycastTarget = false;
            return image;
        }

        private static Text CreateText(string name, Transform parent, int size, Color color)
        {
            GameObject go = new GameObject(name, typeof(RectTransform), typeof(Text));
            go.transform.SetParent(parent, false);
            Text text = go.GetComponent<Text>();
            text.fontSize = size;
            text.color = color;
            text.raycastTarget = false;
            text.supportRichText = true;
            text.horizontalOverflow = HorizontalWrapMode.Wrap;
            text.verticalOverflow = VerticalWrapMode.Overflow;
            text.alignment = TextAnchor.UpperLeft;
            return text;
        }

        private static string GetTitleText(int language)
        {
            if (language == 5) return "对话历史";
            if (language == 6) return "對話歷史";
            if (language == 0) return "会話履歴";
            return "Dialogue History";
        }

        private static string GetFooterText(int language)
        {
            if (language == 5) return "Tab / Esc 关闭   ·   滚轮 / ↑↓ / PageUp / PageDown 滚动";
            if (language == 6) return "Tab / Esc 關閉   ·   滾輪 / ↑↓ / PageUp / PageDown 捲動";
            if (language == 0) return "Tab / Esc 閉じる   ·   ホイール / ↑↓ / PageUp / PageDown スクロール";
            return "Tab / Esc Close   ·   Wheel / ↑↓ / PageUp / PageDown Scroll";
        }

        private static string GetEmptyText(int language)
        {
            if (language == 5) return "暂无对话记录";
            if (language == 6) return "暫無對話記錄";
            if (language == 0) return "会話履歴はありません";
            return "No dialogue history yet.";
        }
    }
}
