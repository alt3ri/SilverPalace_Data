local lt_BW_InteractingCondition_BoxCheck_HorseRaceNPC = require("Module/MainModule_BigWorld/SM_BW_InteractingObject/Conditions/lt_BW_InteractingCondition_ConditionBase"):New()
local SubModuleConfig = require("Module/MainModule_BigWorld/SM_BW_InteractingObject/SMC_BW_InteractingObject")

function lt_BW_InteractingCondition_BoxCheck_HorseRaceNPC:OnInitialize(ConditionConfig)
  self.BoxHalfLength = ConditionConfig.BoxLength * 0.5
  self.BoxHalfWidth = ConditionConfig.BoxWidth * 0.5
  self.BoxHalfHeight = ConditionConfig.BoxHeight * 0.5
  local InteractingActorLoc = self.InteractingActor:K2_GetActorLocation()
  local BoxRotatorUE = self.InteractingActor:K2_GetActorRotation()
  self.BoxWorldTransform = _SP.TypeConversion.NewTransform(_SP.BaseType.FVector:new(InteractingActorLoc.X, InteractingActorLoc.Y, InteractingActorLoc.Z + self.BoxHalfHeight), _SP.BaseType.FRotator:new(BoxRotatorUE.Pitch, BoxRotatorUE.Yaw, BoxRotatorUE.Roll))
  self.RangeCheckType = ConditionConfig.RangeCheckType
  self.CheckLocUE = UE.FVector(0, 0, 0)
  self.RaceCharacterManager = self.ParentSubModule:GetOtherSubModule("RaceCharacterManager")
  if not self.RaceCharacterManager then
    _SP.Logger.LogError("HorseRaceLog [Item] OnInitialize not found RaceCharacterManager")
  end
end

function lt_BW_InteractingCondition_BoxCheck_HorseRaceNPC:OnUnInitialize()
  self.BoxHalfLength = nil
  self.BoxHalfWidth = nil
  self.BoxHalfHeight = nil
  self.BoxWorldTransform = nil
  self.RangeCheckType = nil
  self.RaceCharacterManager = nil
  self.NPCInstanceIDs = nil
  self.CheckLocUE = nil
end

function lt_BW_InteractingCondition_BoxCheck_HorseRaceNPC:OnCoreTick()
  if not self:GetNPCInstanceIDs() then
    return
  end
  if not self.RaceCharacterManager then
    return
  end
  local CheckLocUE = self.CheckLocUE
  local HalfL, HalfW, HalfH = self.BoxHalfLength, self.BoxHalfWidth, self.BoxHalfHeight
  for i = 1, #self.NPCInstanceIDs do
    local CheckLoc = self.RaceCharacterManager:GetHurdleCheckPoint(self.NPCInstanceIDs[i])
    if CheckLoc then
      CheckLocUE.X = CheckLoc.X
      CheckLocUE.Y = CheckLoc.Y
      CheckLocUE.Z = CheckLoc.Z
      local LocalPos = self.BoxWorldTransform:InverseTransformPositionNoScale(CheckLocUE)
      local lx, ly, lz = LocalPos.X, LocalPos.Y, LocalPos.Z
      if lx >= -HalfL and HalfL >= lx and ly >= -HalfW and HalfW >= ly and lz >= -HalfH and HalfH >= lz then
        local HorseRaceModule = _SP.ModuleManager:GetSubModule("HorseRaceGameplay")
        if HorseRaceModule then
          local HorseRaceInteractActorSystem = HorseRaceModule:GetSubModuleSystem("HorseRaceInteractActorSystem")
          if HorseRaceInteractActorSystem then
            HorseRaceInteractActorSystem.HurdleInstanceIDToHintArea[self.InteractingInstanceID] = nil
            HorseRaceInteractActorSystem.NPCHurdleInstanceIDToHintArea[self.InteractingInstanceID] = nil
          end
        end
        self:OnConditionFinish()
        break
      end
    end
  end
end

function lt_BW_InteractingCondition_BoxCheck_HorseRaceNPC:GetNPCInstanceIDs()
  if self.NPCInstanceIDs then
    return true
  end
  if not self.NPCInstanceIDs then
    self.NPCInstanceIDs = {}
    local HorseRaceModule = _SP.ModuleManager:GetSubModule("HorseRaceGameplay")
    if HorseRaceModule then
      local PlayerProcess = HorseRaceModule:GetAllPlayerRacePathProcess()
      for _, RacePathProcess in pairs(PlayerProcess) do
        if not RacePathProcess.IsPlayer then
          self.NPCInstanceIDs[#self.NPCInstanceIDs + 1] = RacePathProcess.InstanceID
        end
      end
      return self.NPCInstanceIDs
    end
  end
  return false
end

return lt_BW_InteractingCondition_BoxCheck_HorseRaceNPC
