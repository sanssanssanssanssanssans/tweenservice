local module = {}
module.active_tweens = {}
module.easing = {
    linear = function(t) return t end,
    outquad = function(t)return t*(2-t) end,
    outbouce = function(t)if t<1/2.75 then return 7.5625*t*t elseif t<2/2.75 then t=t-(1.5/2.75)return 7.5625*t*t+0.75 elseif t<2.5/2.75 then t=t-(2.25/2.75)return 7.5625*t*t+0.9375 else t=t-(2.625/2.75)return 7.5625*t*t+0.984375 end end
}

function module.create(tar, dur, tarprop, efunc, oncomp)
    efunc = efunc or module.easing.linear
    local tween = {
        target = tar,
        duration = dur,
        time = 0,
        props = {},
        easing_func = efunc,
        on_complete = oncomp,
        is_complete = false
    }
    for key,target_value in pairs(tarprop) do
        tween.props[key] = {
            start_val = tar[key] or 0,--
            target_val = target_value
        }
    end
    table.insert(module.active_tweens, tween)
    return tween
end

function module.update(dt)
    for i=#module.active_tweens, 1, -1 do
        local t = module.active_tweens[i]
        t.time = t.time + dt
        local progress = t.time / t.duration
        if progress >= 1 then
            progress = 1
            t.is_complete = true
        end
        local eased_progress = t.easing_func(progress)
        for key,prop in pairs(t.props) do
            t.target[key] = prop.start_val + (prop.target_val- prop.start_val) * eased_progress
        end
        if t.is_complete then
            if t.on_complete then
                t.on_complete() 
            end
            table.remove(module.active_tweens, i)
        end
    end
end

return module
