local Trace = {}
Trace.__index = Trace

function Trace.new(enabled, events)
    local self = setmetatable({}, Trace)

    self.Enabled = enabled
    self.Events = events or {}
    self.Started = os.clock()

    return self
end

function Trace:IsEnabled(event)
    return self.Enabled
        and self.Events[event] == true
end

function Trace:Log(event, ...)
    if not self:IsEnabled(event) then
        return
    end

    local elapsed = (os.clock() - self.Started) * 1000

    print(
        string.format("[TRACE +%.1fms] %s", elapsed, event),
        ...
    )
end

return Trace
