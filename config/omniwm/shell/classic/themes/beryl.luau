-- beryl の配色（~/ghq/github.com/Allianaab2m/beryl.vim の lua/beryl/palette.lua から手で写したもの）。
-- beryl はダークだけなので，macOS がライトのときも同じ色を使う。
local beryl = {
    background = "#112B26", -- bg
    surface = "#1E3732", -- bg_hl
    elevatedSurface = "#2A433E", -- nontext
    foreground = "#E4F4EF", -- fg
    secondaryForeground = "#AFC2BD", -- fg_dim
    mutedForeground = "#7F9A93", -- comment
    border = "#55635F", -- gray
    accent = "#24C0A1", -- emerald_light
    accentForeground = "#112B26", -- bg
    success = "#24C0A1", -- emerald_light
    warning = "#F2C46D", -- type
    error = "#E07A50", -- error_bright
    focus = "#24C0A1", -- emerald_light
    shadow = "#0D201C", -- bg_dark
    scrim = "#0D201C66", -- bg_dark
    badge = "#F28B9B", -- red_beryl
    red = "#E07A50", -- error_bright
    orange = "#F4A77A", -- string
    yellow = "#F2C46D", -- type
    green = "#24C0A1", -- emerald_light
    mint = "#A9E3D6", -- mint
    teal = "#5FD9BC", -- keyword
    cyan = "#BEEAE0", -- bright.cyan
    blue = "#7FBCE8", -- aquamarine
    indigo = "#A4B1EE", -- indigo
    purple = "#C9A6F5", -- number
    pink = "#F28B9B", -- red_beryl
    brown = "#C9633A", -- error
    gray = "#7F9A93", -- comment
}

return {
    light = beryl,
    dark = beryl,
}
