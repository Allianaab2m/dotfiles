-- macOS のメニューバーを OmniWM のバーで置き換えるスタイル。
-- 右側は macOS のメニューバーに出していた項目（com.apple.controlcenter の Visible*）を元に，少し足している。
--   NowPlaying → media / AudioVideoModule → privacy / 入力メニュー → input-source
--   WiFi → wifi / Battery（%表示）→ battery / BentoBox → control-center / Clock → clock
-- ScreenMirroring に当たるウィジェットは無いので，control-center から開く。
-- ai-budget は AIbar（AI の月額を出していたアプリ）の代わり（shell/widgets/ の自作ウィジェット）。
-- edge-start / edge-end はバー端の余白用（shell/widgets/ の自作ウィジェット）。
-- 配色は themes/beryl.luau。書いていないもの（ウィジェット本体，island など）は default/ から引き継ぐ。
return {
    theme = "beryl",
    leading = { "edge-start", "apple-menu", "app-menu", "omniwm", "workspaces", "scratchpads" },
    center = { "active-window" },
    trailing = {
        "ai-budget",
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
    -- バーに収まらないとき，下にあるものから隠れる。ここに無いウィジェットはさらにその後で，
    -- 端から内側の順に隠れにくい。default の並びのままだと trailing の一番内側の ai-budget が
    -- 真っ先に消えるので，default の並びを元に自作のものと追加した項目を差し込んでいる
    priority = {
        "edge-start",
        "edge-end",
        "workspaces",
        "app-menu",
        "apple-menu",
        "clock",
        "ai-budget",
        "control-center",
        "battery",
        "omniwm",
        "wifi",
        "volume",
        "input-source",
        "scratchpads",
        "bluetooth",
        "privacy",
        "media",
        "stats",
        "weather",
        "active-window",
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
        -- 既定ではバーの地は macOS の半透明の素材で，パレットの色が乗らない。beryl の bg で塗る。
        -- 文字と強調の色は settings.luau の workspaceBar.textColor / accentColor（設定画面の
        -- Custom Text Color / Custom Accent Color）で beryl の fg と emerald にしている
        barFill = "background",
    },
}
