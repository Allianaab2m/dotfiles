-- macOS のメニューバーを OmniWM のバーで置き換えるスタイル。
-- 右側は macOS のメニューバーに出していた項目（com.apple.controlcenter の Visible*）を元に，少し足している。
--   NowPlaying → media / AudioVideoModule → privacy / 入力メニュー → input-source
--   WiFi → wifi / Battery（%表示）→ battery / BentoBox → control-center / Clock → clock
-- ScreenMirroring に当たるウィジェットは無いので，control-center から開く。
-- edge-start / edge-end はバー端の余白用（shell/widgets/ の自作ウィジェット）。
-- 配色は themes/beryl.luau。書いていないもの（ウィジェット本体，island など）は default/ から引き継ぐ。
return {
    theme = "beryl",
    leading = { "edge-start", "apple-menu", "app-menu", "omniwm", "workspaces", "scratchpads" },
    center = { "active-window" },
    trailing = {
        "media",
        "privacy",
        "stats",
        "weather",
        "input-source",
        "bluetooth",
        "volume",
        "wifi",
        "battery",
        "control-center",
        "clock",
        "edge-end",
    },
    widgets = {
        ["edge-start"] = { width = 16 },
        ["edge-end"] = { width = 16 },
        stats = { variant = "meters" },
    },
    workspaceBar = {
        position = "overlappingMenuBar",
        height = 24,
        fullWidth = true,
        systemStatsButton = false,
    },
}
