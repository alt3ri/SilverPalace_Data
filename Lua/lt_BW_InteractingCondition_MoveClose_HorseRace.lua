local lt_BW_InteractingCondition_MoveClose_HorseRace = require("Module/MainModule_BigWorld/SM_BW_InteractingObject/Conditions/lt_BW_InteractingCondition_ConditionBase"):New()
local SubModuleConfig = require("Module/MainModule_BigWorld/SM_BW_InteractingObject/SMC_BW_InteractingObject")

function lt_BW_InteractingCondition_MoveClose_HorseRace:OnInitialize(ConditionConfig)
  self.TriggerDistance = ConditionConfig.TriggerDistance
  self.RangeCheckType = ConditionConfig.RangeCheckType
  self.RaceCharacterManager = nil
  self.PlayerInstanceID = -1
  self.NPCInstanceIDs = nil
  local InteractingActorLoc = self.InteractingActor:K2_GetActorLocation()
  self.LuaInteractingActorLoc = _SP.BaseType.FVector:new(InteractingActorLoc.X, InteractingActorLoc.Y, InteractingActorLoc.Z)
end

function lt_BW_InteractingCondition_MoveClose_HorseRace:OnUnInitialize()
  self.RaceCharacterManager = nil
  self.PlayerInstanceID = -1
  self.NPCInstanceIDs = nil
  self.LuaInteractingActorLoc = nil
end

function lt_BW_InteractingCondition_MoveClose_HorseRace:IsSpatialTickCondition()
  return false
end

function lt_BW_InteractingCondition_MoveClose_HorseRace:GetSpatialTickDistance()
  return self.TriggerDistance
end

function lt_BW_InteractingCondition_MoveClose_HorseRace:OnCoreTick()
  local bInRange = false
  local PlayerLoc = self:GetPlayerLoc()
  if not PlayerLoc then
    _SP.Logger.LogError(string.format("lt_BW_InteractingCondition_MoveClose_HorseRace:OnCoreTick cant find playerloc"))
  else
    local Delta = PlayerLoc - self.LuaInteractingActorLoc
    if Delta:length() <= self.TriggerDistance then
      bInRange = true
    end
  end
  if not bInRange and self:GetNPCInstanceIDs() and self.RaceCharacterManager then
    for i = 1, #self.NPCInstanceIDs do
      local NPCLocUE = self.RaceCharacterManager:GetRaceCharacterLocation(self.NPCInstanceIDs[i])
      if NPCLocUE then
        local NPCLoc = _SP.BaseType.FVector:new(NPCLocUE.X, NPCLocUE.Y, NPCLocUE.Z)
        local Delta = NPCLoc - self.LuaInteractingActorLoc
        if Delta:length() <= self.TriggerDistance then
          bInRange = true
          break
        end
      end
    end
  end
  if bInRange then
    self:OnConditionFinish()
  end
end

function lt_BW_InteractingCondition_MoveClose_HorseRace:GetPlayerLoc()
  if not self.RaceCharacterManager then
    self.RaceCharacterManager = self.ParentSubModule:GetOtherSubModule("RaceCharacterManager")
  end
  if not self.RaceCharacterManager then
    _SP.Logger.LogError(string.format("lt_BW_InteractingCondition_MoveClose_HorseRace:GetPlayerLoc not found RaceCharacterManager"))
    return nil
  end
  if self.PlayerInstanceID < 0 then
    local HorseRaceModule = _SP.ModuleManager:GetSubModule("HorseRaceGameplay")
    if HorseRaceModule then
      local HRGameplaySystem = HorseRaceModule:GetSubModuleSystem("HorseRaceGameplaySystem")
      if not HRGameplaySystem then
        _SP.Logger.LogError(string.format("lt_BW_InteractingCondition_MoveClose_HorseRace:GetPlayerLoc not found HorseRaceModule"))
        return nil
      end
      self.PlayerInstanceID = HRGameplaySystem.PlayerInstanceID
    else
      _SP.Logger.LogError(string.format("lt_BW_InteractingCondition_MoveClose_HorseRace:GetPlayerLoc not found HorseRaceModule"))
    end
  end
  local PlayerLoc = self.RaceCharacterManager:GetRaceCharacterLocation(self.PlayerInstanceID)
  return _SP.BaseType.FVector:new(PlayerLoc.X, PlayerLoc.Y, PlayerLoc.Z)
end

function lt_BW_InteractingCondition_MoveClose_HorseRace:GetNPCInstanceIDs()
  if self.NPCInstanceIDs then
    return true
  end
  local HorseRaceModule = _SP.ModuleManager:GetSubModule("HorseRaceGameplay")
  if HorseRaceModule then
    local PlayerProcess = HorseRaceModule:GetAllPlayerRacePathProcess()
    if PlayerProcess then
      local NPCInstanceIDs = {}
      for _, RacePathProcess in pairs(PlayerProcess) do
        if not RacePathProcess.IsPlayer then
          NPCInstanceIDs[#NPCInstanceIDs + 1] = RacePathProcess.InstanceID
        end
      end
      if #NPCInstanceIDs > 0 then
        self.NPCInstanceIDs = NPCInstanceIDs
        return true
      end
    end
  end
  return false
end

return lt_BW_InteractingCondition_MoveClose_HorseRace
