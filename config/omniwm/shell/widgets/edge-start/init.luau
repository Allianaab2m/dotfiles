-- バーの端に余白を足すだけのウィジェット。OmniShell にはバー端のパディング設定が無いので，
-- 何も描かない箱を leading の先頭・trailing の末尾に置いて左右に余裕を持たせる。
-- 幅は shell.luau の widgets.<name>.width（pt）で変えられる。
function render(ctx)
    local settings = ctx.data.settings or {}
    local width = tonumber(settings.width) or 16
    return ui.box{ w = width, h = 1 }
end
