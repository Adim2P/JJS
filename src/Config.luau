local Config = {
    Range = 8,
    BlockDuration = 0.8,
    BlockRearmDelay =0.15,
    AbilityOverrideDuration = 0.65,

    TrackingRange = 25,
    RemoteHealthContextWindow = 0.80,
    TintedVisionRange = 75,
    TintedVisionScanInterval = 0.35,

    Features = {
        AutoBlock = false,
        FastInteract = false,
        ShowHiddenKills = false,
        TintedVision = false
    },

    Observations = {
        AttackerAnimations = true,
        RemoteHealth = true,
        RemoteHealthContext = true,
        LocalOutcomes = true,
    },

    -- Diagnostic output control
    DebugLogging = true,

    DebugEvents = {
        -- M1 Observation
        M1_EXECUTION_CANDIDATE = true,
        ACTION_ANIM = true,

        -- Outcome Tracking
        HIT_CANDIDATE = true,
        BLOCK_CANDIDATE = true,
        AMBIGUOUS = true,
        UNCONFIRMED = false,

        -- Animation registry
        LEARN_SAMPLE = false,

        -- Player observation
        OTHER_HEALTH_LOSS = true,
        REMOTE_HEALTH_CONTEXT = true,
        SELF_BLOCKTRY = false,
        SELF_STUN = false,
        SELF_RAGDOLL = false,

        -- Existing combat diagnostics
        BLOCK_SKIP = false,
        M1_ELIGIBLE = false,
        BLOCK_REQUEST_OK = false,
        BLOCK_REQUEST_DENIED = false,

        -- Input diagnostics
        MANUAL_M1_DOWN = false,
        MANUAL_M1_UP = false,
        MANUAL_ABILITY_OVERRIDE = false,
        INPUT_SKIP = false,
        F_DOWN_CALL = false,
        F_DOWN_RETURN = false,
        F_DOWN_ERROR = true,
        F_HOLD_EXTENDED = false,
        F_UP_CALL = false,
        F_UP_RETURN = false
    }
}

return Config
