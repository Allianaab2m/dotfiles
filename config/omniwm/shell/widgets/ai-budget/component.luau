-- 今月の利用額を「$137 / $770」の形で出す。上限に対する割合で色を変える（AIbar の warning / critical と同じ考え方）。
-- クリックするとすぐ集計し直す。

local function dollars(value: number): string
    return string.format("$%d", math.floor(value + 0.5))
end

local function label(provider): (string, string)
    local cost = provider.state.cost
    if type(cost) == "number" then
        return dollars(cost), "foreground"
    end
    if provider.status == "not_approved" then
        -- 初回は OmniWM の確認ダイアログか Settings > Network & Permissions > Programs で許可が要る
        return "approve", "warning"
    end
    if provider.state.error or provider.status == "failed" or provider.status == "exited" then
        return "error", "error"
    end
    return "…", "secondaryForeground"
end

return {
    views = {
        bar = function(ctx)
            local instance = assert(ctx.instance)
            local options = instance.options
            local provider = instance.provider
            local cap = tonumber(options.cap) or 770

            local text, color = label(provider)
            local cost = provider.state.cost
            if type(cost) == "number" then
                local percent = cost / cap * 100
                if percent >= (tonumber(options.criticalPercent) or 90) then
                    color = "error"
                elseif percent >= (tonumber(options.warningPercent) or 70) then
                    color = "warning"
                end
                text = text .. " / " .. dollars(cap)
            end

            return ui.row{
                gap = 4,
                pad = 4,
                radius = 6,
                onClick = function()
                    omniwm.provider.send("refresh", {})
                end,
                ui.symbol{ name = "dollarsign.circle", size = 13, color = color },
                ui.text{ text = text, size = 13, color = color },
            }
        end,
    },
}
