local lt_BW_InteractingCondition_MoveFarAway_HorseRace = require("Module/MainModule_BigWorld/SM_BW_InteractingObject/Conditions/lt_BW_InteractingCondition_ConditionBase"):New()
local SubModuleConfig = require("Module/MainModule_BigWorld/SM_BW_InteractingObject/SMC_BW_InteractingObject")

function lt_BW_InteractingCondition_MoveFarAway_HorseRace:OnInitialize(ConditionConfig)
  self.TriggerDistance = ConditionConfig.TriggerDistance
  self.RangeCheckType = ConditionConfig.RangeCheckType
  self.RaceCharacterManager = nil
  self.PlayerInstanceID = -1
  local InteractingActorLoc = self.InteractingActor:K2_GetActorLocation()
  self.LuaInteractingActorLoc = _SP.BaseType.FVector2D:new(InteractingActorLoc.X, InteractingActorLoc.Y)
end

function lt_BW_InteractingCondition_MoveFarAway_HorseRace:OnUnInitialize()
  self.RaceCharacterManager = nil
  self.PlayerInstanceID = -1
  self.LuaInteractingActorLoc = nil
end

function lt_BW_InteractingCondition_MoveFarAway_HorseRace:IsSpatialTickCondition()
  return true
end

function lt_BW_InteractingCondition_MoveFarAway_HorseRace:GetSpatialTickDistance()
  return self.TriggerDistance
end

function lt_BW_InteractingCondition_MoveFarAway_HorseRace:IsLeaveRangeSpatialCondition()
  return true
end

function lt_BW_InteractingCondition_MoveFarAway_HorseRace:OnCoreTick()
  local PlayerLoc = self:GetPlayerLoc()
  if not PlayerLoc then
    _SP.Logger.LogError(string.format("lt_BW_InteractingCondition_MoveFarAway_HorseRace:OnCoreTick cant find playerloc"))
  else
    local Delta = PlayerLoc - self.LuaInteractingActorLoc
    if Delta:length() > self.TriggerDistance then
      self:OnConditionFinish()
    end
  end
end

function lt_BW_InteractingCondition_MoveFarAway_HorseRace:GetPlayerLoc()
  if not self.RaceCharacterManager then
    self.RaceCharacterManager = self.ParentSubModule:GetOtherSubModule("RaceCharacterManager")
  end
  if not self.RaceCharacterManager then
    _SP.Logger.LogError(string.format("lt_BW_InteractingCondition_MoveFarAway_HorseRace:GetPlayerLoc not found RaceCharacterManager"))
    return nil
  end
  if self.PlayerInstanceID < 0 then
    local HorseRaceModule = _SP.ModuleManager:GetSubModule("HorseRaceGameplay")
    if HorseRaceModule then
      local HRGameplaySystem = HorseRaceModule:GetSubModuleSystem("HorseRaceGameplaySystem")
      if not HRGameplaySystem then
        _SP.Logger.LogError(string.format("lt_BW_InteractingCondition_MoveFarAway_HorseRace:GetPlayerLoc not found HorseRaceModule"))
        return nil
      end
      self.PlayerInstanceID = HRGameplaySystem.PlayerInstanceID
    else
      _SP.Logger.LogError(string.format("lt_BW_InteractingCondition_MoveFarAway_HorseRace:GetPlayerLoc not found HorseRaceModule"))
    end
  end
  local PlayerLoc = self.RaceCharacterManager:GetRaceCharacterLocation(self.PlayerInstanceID)
  return _SP.BaseType.FVector2D:new(PlayerLoc.X, PlayerLoc.Y)
end

return lt_BW_InteractingCondition_MoveFarAway_HorseRace
