local M1AnimationRegistry = {}
M1AnimationRegistry.__index = M1AnimationRegistry

function M1AnimationRegistry.new()
    local self = setmetatable({}, M1AnimationRegistry)

    self.Learned = {}
    self.RequiredSamples = 2

    return self
end

function M1AnimationRegistry:Record(moveset, stage, animationId)
    local learned = self.Learned

    if not learned[moveset] then
        learned[moveset] = {}
    end

    if not learned[moveset][stage] then
        learned[moveset][stage] = {}
    end

    local stateRegistry = learned[moveset][stage]
    local samples = (stateRegistry[animationId] or 0) + 1

    stateRegistry[animationId] = samples

    return samples
end

function M1AnimationRegistry:Classify(moveset, stage, animationId)
    local movesetRegistry = self.Learned[moveset]

    if not movesetRegistry then
        return "UNKNOWN"
    end

    local stateRegistry = movesetRegistry[stage]

    if not stateRegistry then
        return "UNKNOWN"
    end

    local samples = stateRegistry[animationId] or 0

    if samples >= self.RequiredSamples then
        return "RECOGNIZED"
    elseif samples > 0 then
        return "UNCONFIRMED"
    end

    return "UNKNOWN"
end

function M1AnimationRegistry:Clear()
    table.clear(self.Learned)
end

return M1AnimationRegistry
