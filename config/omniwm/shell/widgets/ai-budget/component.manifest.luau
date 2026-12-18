-- AIbar（メニューバーに AI の月額を出していたアプリ）の代わり。
-- OmniWM のバーが macOS のメニューバーに重なってアイコンが見えなくなったので，同じ金額をバーのウィジェットとして出す。
-- 金額は provider.pl が ccusage（Claude Code のログから利用額を出す CLI）で今月分を集計して渡す。
-- AIbar は Cursor の分も足していたが，こちらは Claude Code の分だけ。
return {
    title = "AI budget",
    icon = "dollarsign.circle",
    views = { "bar" },
    capabilities = {
        provider = true,
    },
    provider = {
        command = { "provider.pl" },
    },
    options = {
        cap = {
            type = "number",
            title = "Monthly cap (USD)",
            default = 770,
            -- step は min から数えるので，default と max が min + step の倍数になるようにする。
            -- 外れると manifest ごと読み込まれず，設定画面には「not installed」とだけ出る
            min = 10,
            max = 100000,
            step = 10,
        },
        warningPercent = {
            type = "number",
            title = "Warning at (%)",
            default = 70,
            min = 1,
            max = 100,
            step = 1,
        },
        criticalPercent = {
            type = "number",
            title = "Critical at (%)",
            default = 90,
            min = 1,
            max = 100,
            step = 1,
        },
        refreshMinutes = {
            type = "number",
            title = "Refresh every (min)",
            default = 15,
            min = 1,
            max = 1440,
            step = 1,
        },
    },
}
