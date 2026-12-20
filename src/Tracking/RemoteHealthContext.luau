local RemoteHealthContext = {}
RemoteHealthContext.__index = RemoteHealthContext

function RemoteHealthContext.new(window)
    local self = setmetatable({}, RemoteHealthContext)

    self.Window = window
    self.Recent = {}

    return self
end

function RemoteHealthContext:Prune(now)
    for index = #self.Recent, 1, -1 do
        local event = self.Recent[index]
        local age = now - event.At

        if age > self.Window
            or event.Player.Character ~= event.Character then

            table.remove(self.Recent, index)
        end
    end
end

function RemoteHealthContext:Record(player, character, now)
    self:Prune(now)

    table.insert(self.Recent, {
        Player = player,
        Character = character,
        At = now,
    })
end

function RemoteHealthContext:Summarize(victim, now)
    self:Prune(now)

    local executions = 0
    local players = {}
    local playerCount = 0

    for _, event in ipairs(self.Recent) do
        local age = now - event.At

        if age >= 0 and event.Player ~= victim then
            executions = executions + 1

            if not players[event.Player] then
                players[event.Player] = true
                playerCount = playerCount + 1
            end
        end
    end

    return executions, playerCount
end

function RemoteHealthContext:Clear()
    table.clear(self.Recent)
end

return RemoteHealthContext
