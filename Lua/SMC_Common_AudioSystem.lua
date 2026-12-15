local SMC_Common_AudioSystem = {}
SMC_Common_AudioSystem.AudioIDs = {
  30052,
  30017,
  30013,
  30015,
  30004
}

local function BuildAudioDynamicScaleConfig(PointLimits)
  local EDynamicScaleLevel = _SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel
  local TickIntervals = {
    [EDynamicScaleLevel.Lowest] = 0.5,
    [EDynamicScaleLevel.Low] = 0.4,
    [EDynamicScaleLevel.Middle] = 0.3,
    [EDynamicScaleLevel.High] = 0.2,
    [EDynamicScaleLevel.Highest] = 0.1
  }
  local Config = {}
  for Level, TickInterval in pairs(TickIntervals) do
    local Limit = PointLimits and PointLimits[Level]
    Config[Level] = {
      AudioTickInterval = TickInterval,
      PointCullDistance = Limit and Limit.PointCullDistance or 0,
      MaxPointPerAudioID = Limit and Limit.MaxPointPerAudioID or 0,
      MaxActivePointNum = Limit and Limit.MaxActivePointNum or 0
    }
  end
  return Config
end

local EDynamicScaleLevel = _SP.DataManager.DataEnumTypeConfig.EDynamicScaleLevel
local MobilePointLimits = {
  [EDynamicScaleLevel.Highest] = {
    PointCullDistance = 0,
    MaxPointPerAudioID = 8,
    MaxActivePointNum = 64
  },
  [EDynamicScaleLevel.High] = {
    PointCullDistance = 4800,
    MaxPointPerAudioID = 6,
    MaxActivePointNum = 48
  },
  [EDynamicScaleLevel.Middle] = {
    PointCullDistance = 4000,
    MaxPointPerAudioID = 4,
    MaxActivePointNum = 32
  },
  [EDynamicScaleLevel.Low] = {
    PointCullDistance = 3200,
    MaxPointPerAudioID = 3,
    MaxActivePointNum = 24
  },
  [EDynamicScaleLevel.Lowest] = {
    PointCullDistance = 2400,
    MaxPointPerAudioID = 2,
    MaxActivePointNum = 16
  }
}
SMC_Common_AudioSystem.DynamicScaleConfig = {
  [_SP.CommonEnumType.EDynamicScalePlatform.PC] = BuildAudioDynamicScaleConfig(),
  [_SP.CommonEnumType.EDynamicScalePlatform.Mobile] = BuildAudioDynamicScaleConfig(MobilePointLimits),
  [_SP.CommonEnumType.EDynamicScalePlatform.Console] = BuildAudioDynamicScaleConfig(),
  [-1] = BuildAudioDynamicScaleConfig()
}
SMC_Common_AudioSystem.PauseTickInterval = {UIOpen = 0.8, EnterBattle = 0.3}
return SMC_Common_AudioSystem
