local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

local M1Detector = {}
M1Detector.__index = M1Detector

function M1Detector.new(
    onM1,
    trace,
    animationRegistry,
    onExecution,
    onAnimation,
    config
)
    local self = setmetatable({}, M1Detector)

    self.OnM1 = onM1
    self.Trace = trace
    self.AnimationRegistry = animationRegistry
    self.OnExecution = onExecution
    self.OnAnimation = onAnimation
    self.Config = config
    self.Connections = {}
    self.AnimationConnections = {}
    self.ExecutionConnections = {}

    return self
end

function M1Detector:GetObservationDistance(character)
    local localCharacter = LocalPlayer.Character

    if not localCharacter then
        return nil
    end

    local root = localCharacter:FindFirstChild("HumanoidRootPart")
    local targetRoot = character:FindFirstChild("HumanoidRootPart")

    if not root or not targetRoot then
        return nil
    end

    return (root.Position - targetRoot.Position).Magnitude
end

function M1Detector:GetObservationZone(distance)
    if distance == nil then
        return "UNKNOWN"
    end

    if distance <= self.Config.Range then
        return "NEAR"
    end

    if distance <= self.Config.TrackingRange then
        return "EXTENDED"
    end

    return "OUTSIDE"
end

function M1Detector:IsWithinObservationRange(character)
    local distance = self:GetObservationDistance(character)

    if distance == nil then
        return false
    end

    return distance <= self.Config.TrackingRange
end

function M1Detector:Watch(player, character)
    self:Unwatch(player)

    local lastCurrentM1At = nil

    local connection =
        character:GetAttributeChangedSignal("CurrentM1"):Connect(function()
            if player.Character ~= character then
                return
            end

            local m1 = character:GetAttribute("CurrentM1")

            lastCurrentM1At = os.clock()

            if type(m1) == "number" then
                self.OnM1(player, character, m1)
            end
        end)

    self.Connections[player] = connection

    task.spawn(function()
        local info = character:FindFirstChild("Info")
            or character:WaitForChild("Info", 5)

        if not info
            or player.Character ~= character
            or self.Connections[player] ~= connection then
            return
        end

        self.ExecutionConnections[player] =
            info.ChildAdded:Connect(function(child)
                if child.Name ~= "NoJump" then
                    return
                end

                if not self:IsWithinObservationRange(character) then
                    return
                end

                if player.Character ~= character then
                    return
                end

                local m1 = character:GetAttribute("CurrentM1")

                if not (type(m1) == "number" and m1 >= 1 and m1 <= 4) then
                    return
                end

                if self.OnExecution then
                    self.OnExecution(player, character, m1)
                end

                if self.Trace:IsEnabled("M1_EXECUTION_CANDIDATE") then
                    local distance = self:GetObservationDistance(character)
                    local zone = self:GetObservationZone(distance)

                    self.Trace:Log(
                        "M1_EXECUTION_CANDIDATE",
                        player.Name,
                        "M1=" .. tostring(m1),
                        "distance=" .. (
                            distance
                            and string.format("%.2f", distance)
                            or "UNKNOWN"
                        ),
                        "zone=" .. zone
                    )
                end
            end)
    end)

    if self.Config.Observations.AttackerAnimations then
        task.spawn(function()
            local humanoid = character:FindFirstChildOfClass("Humanoid")
                or character:WaitForChild("Humanoid", 5)

            local animator = humanoid and (
                humanoid:FindFirstChildOfClass("Animator")
                or humanoid:WaitForChild("Animator", 5)
            )

            if not animator
                or player.Character ~= character
                or self.Connections[player] ~= connection then
                return
            end

            self.AnimationConnections[player] =
                animator.AnimationPlayed:Connect(function(track)
                    local animation = track.Animation
                    local priority = track.Priority

                    if not self:IsWithinObservationRange(character) then
                        return
                    end

                    if not animation
                        or (
                            priority ~= Enum.AnimationPriority.Action
                            and priority ~= Enum.AnimationPriority.Action2
                            and priority ~= Enum.AnimationPriority.Action3
                            and priority ~= Enum.AnimationPriority.Action4
                        ) then
                        return
                    end

                    local id = animation.AnimationId:match("(%d+)$")
                    local moveset = character:GetAttribute("Moveset")

                    local stage = character:GetAttribute("CurrentM1")
                    local classification = "UNKNOWN"

                    if self.OnAnimation and id and moveset then
                        self.OnAnimation(
                            player,
                            character,
                            moveset,
                            stage,
                            id
                        )
                    end

                    if not self.Trace:IsEnabled("ACTION_ANIM") then
                        return
                    end

                    if id and moveset and type(stage) == "number" then
                        classification = self.AnimationRegistry:Classify(
                            moveset,
                            stage,
                            id
                        )
                    end

                    self.Trace:Log(
                        "ACTION_ANIM",
                        player.Name,
                        "moveset=" .. tostring(moveset),
                        "name=" .. animation.Name,
                        "path=" .. animation:GetFullName(),
                        "priority=" .. track.Priority.Name,
                        "sinceCurrentM1=" .. (
                            lastCurrentM1At
                            and string.format(
                                "%.1fms",
                                (os.clock() - lastCurrentM1At) * 1000
                            )
                            or "none"
                        ),
                        "id=" .. tostring(id),
                        "classification=" .. classification,
                        "CurrentM1=" .. tostring(character:GetAttribute("CurrentM1")),
                        "LastM1=" .. tostring(character:GetAttribute("LastM1"))
                    )
                end)
        end)
    end
end

function M1Detector:Unwatch(player)
    local connection = self.Connections[player]

    if connection then
        connection:Disconnect()
        self.Connections[player] = nil
    end

    local executionConnection = self.ExecutionConnections[player]

    if executionConnection then
        executionConnection:Disconnect()
        self.ExecutionConnections[player] = nil
    end

    local animationConnection = self.AnimationConnections[player]

    if animationConnection then
        animationConnection:Disconnect()
        self.AnimationConnections[player] = nil
    end
end

function M1Detector:Stop()
    for player in pairs(self.Connections) do
        self:Unwatch(player)
    end
end

return M1Detector
