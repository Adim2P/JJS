local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

local PlayerTracker = {}
PlayerTracker.__index = PlayerTracker

function PlayerTracker.new(
    detector,
    observeRemoteHealth,
    trace,
    onRemoteHealth
)
    local self = setmetatable({}, PlayerTracker)

    self.Detector = detector
    self.OnRemoteHealth = onRemoteHealth
    self.ObserveRemoteHealth = observeRemoteHealth
    self.Trace = trace
    self.Connections = {}
    self.HealthConnections = {}
    self.Started = false

    return self
end

function PlayerTracker:WatchSelf(character)
    if self.SelfConnection then
        self.SelfConnection:Disconnect()
    end

    self.SelfConnection = character.AttributeChanged:Connect(function(attribute)
        if attribute ~= "BlockTry"
            and attribute ~= "Stun"
            and attribute ~= "Ragdoll" then
            return
        end

        self.Trace:Log(
            "SELF_" .. string.upper(attribute),
            "value=" .. tostring(character:GetAttribute(attribute))
        )
    end)
end

function PlayerTracker:WatchRemoteHealth(player, character)
    local previousConnection = self.HealthConnections[player]

    if previousConnection then
        previousConnection:Disconnect()
        self.HealthConnections[player] = nil
    end

    if not self.ObserveRemoteHealth then
        return
    end

    local playerConnection = self.Connections[player]

    task.spawn(function()
        local humanoid = character:FindFirstChildOfClass("Humanoid")
            or character:WaitForChild("Humanoid", 5)

        if not humanoid
            or not humanoid:IsA("Humanoid")
            or player.Character ~= character
            or self.Connections[player] ~= playerConnection then
            return
        end

        local previousHealth = humanoid.Health

        self.HealthConnections[player] =
            humanoid.HealthChanged:Connect(function(health)
                if player.Character ~= character then
                    return
                end

                local healthLoss = previousHealth - health
                previousHealth = health

                if healthLoss <= 0 then
                    return
                end

                local distance =
                    self.Detector:GetObservationDistance(character)

                local zone =
                    self.Detector:GetObservationZone(distance)

                if zone ~= "NEAR" and zone ~= "EXTENDED" then
                    return
                end

                self.Trace:Log(
                    "OTHER_HEALTH_LOSS",
                    player.Name,
                    "loss=" .. string.format("%.2f", healthLoss),
                    "distance=" .. string.format("%.2f", distance),
                    "zone=" .. zone
                )

                if self.OnRemoteHealth then
                    self.OnRemoteHealth(player, os.clock())
                end
            end)
    end)
end

function PlayerTracker:Watch(player)
    if player == LocalPlayer or self.Connections[player] then
        return
    end

    self.Connections[player] =
        player.CharacterAdded:Connect(function(character)
            self.Detector:Watch(player, character)
            self:WatchRemoteHealth(player, character)
        end)

    if player.Character then
        self.Detector:Watch(player, player.Character)
        self:WatchRemoteHealth(player, player.Character)
    end
end

function PlayerTracker:Unwatch(player)
    local connection = self.Connections[player]

    if not connection then
        return
    end

    connection:Disconnect()
    self.Connections[player] = nil

    self.Detector:Unwatch(player)

    local healthConnection = self.HealthConnections[player]

    if healthConnection then
        healthConnection:Disconnect()
        self.HealthConnections[player] = nil
    end
end

function PlayerTracker:Start()
    if self.Started then
        return
    end

    self.Started = true

    self.PlayerAddedConnection =
        Players.PlayerAdded:Connect(function(player)
            self:Watch(player)
        end)

    self.PlayerRemovingConnection =
        Players.PlayerRemoving:Connect(function(player)
            self:Unwatch(player)
        end)

    self.SelfCharacterConnection =
        LocalPlayer.CharacterAdded:Connect(function(character)
            self:WatchSelf(character)
        end)

    if LocalPlayer.Character then
        self:WatchSelf(LocalPlayer.Character)
    end

    for _, player in Players:GetPlayers() do
        self:Watch(player)
    end
end

function PlayerTracker:Stop()
    if not self.Started then
        return
    end

    self.Started = false

    self.PlayerAddedConnection:Disconnect()
    self.PlayerRemovingConnection:Disconnect()
    self.SelfCharacterConnection:Disconnect()

    if self.SelfConnection then
        self.SelfConnection:Disconnect()
        self.SelfConnection = nil
    end

    for player in pairs(self.Connections) do
        self:Unwatch(player)
    end
end

return PlayerTracker
