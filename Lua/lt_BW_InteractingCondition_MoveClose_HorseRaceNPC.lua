local lt_BW_InteractingCondition_MoveClose_HorseRaceNPC = require("Module/MainModule_BigWorld/SM_BW_InteractingObject/Conditions/lt_BW_InteractingCondition_ConditionBase"):New()
local SubModuleConfig = require("Module/MainModule_BigWorld/SM_BW_InteractingObject/SMC_BW_InteractingObject")

function lt_BW_InteractingCondition_MoveClose_HorseRaceNPC:OnInitialize(ConditionConfig)
  self.TriggerDistance = ConditionConfig.TriggerDistance
  self.RangeCheckType = ConditionConfig.RangeCheckType
  self.RaceCharacterManager = self.ParentSubModule:GetOtherSubModule("RaceCharacterManager")
  if not self.RaceCharacterManager then
    _SP.Logger.LogError("HorseRaceLog [Item] OnInitialize not found RaceCharacterManager")
  end
  self.NPCInstanceIDs = nil
  local InteractingActorLoc = self.InteractingActor:K2_GetActorLocation()
  self.LuaInteractingActorLoc = _SP.BaseType.FVector:new(InteractingActorLoc.X, InteractingActorLoc.Y, InteractingActorLoc.Z)
end

function lt_BW_InteractingCondition_MoveClose_HorseRaceNPC:OnUnInitialize()
  self.RaceCharacterManager = nil
  self.NPCInstanceIDs = nil
  self.LuaInteractingActorLoc = nil
end

function lt_BW_InteractingCondition_MoveClose_HorseRaceNPC:IsSpatialTickCondition()
  return false
end

function lt_BW_InteractingCondition_MoveClose_HorseRaceNPC:GetSpatialTickDistance()
  return self.TriggerDistance
end

function lt_BW_InteractingCondition_MoveClose_HorseRaceNPC:OnCoreTick()
  if not self:GetNPCInstanceIDs() then
    return
  end
  if not self.RaceCharacterManager then
    return
  end
  for i = 1, #self.NPCInstanceIDs do
    local NPCLocUE = self.RaceCharacterManager:GetRaceCharacterLocation(self.NPCInstanceIDs[i])
    if NPCLocUE then
      local NPCLoc = _SP.BaseType.FVector:new(NPCLocUE.X, NPCLocUE.Y, NPCLocUE.Z)
      local Delta = NPCLoc - self.LuaInteractingActorLoc
      if Delta:length() <= self.TriggerDistance then
        self:OnConditionFinish()
        break
      end
    end
  end
end

function lt_BW_InteractingCondition_MoveClose_HorseRaceNPC:GetNPCInstanceIDs()
  if self.NPCInstanceIDs then
    return true
  end
  self.NPCInstanceIDs = {}
  local HorseRaceModule = _SP.ModuleManager:GetSubModule("HorseRaceGameplay")
  if HorseRaceModule then
    local PlayerProcess = HorseRaceModule:GetAllPlayerRacePathProcess()
    for _, RacePathProcess in pairs(PlayerProcess) do
      if not RacePathProcess.IsPlayer then
        self.NPCInstanceIDs[#self.NPCInstanceIDs + 1] = RacePathProcess.InstanceID
      end
    end
    return true
  end
  return false
end

return lt_BW_InteractingCondition_MoveClose_HorseRaceNPC
