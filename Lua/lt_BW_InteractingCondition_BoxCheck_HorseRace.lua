local lt_BW_InteractingCondition_BoxCheck_HorseRace = require("Module/MainModule_BigWorld/SM_BW_InteractingObject/Conditions/lt_BW_InteractingCondition_ConditionBase"):New()
local SubModuleConfig = require("Module/MainModule_BigWorld/SM_BW_InteractingObject/SMC_BW_InteractingObject")

function lt_BW_InteractingCondition_BoxCheck_HorseRace:OnInitialize(ConditionConfig)
  self.BoxHalfLength = ConditionConfig.BoxLength * 0.5
  self.BoxHalfWidth = ConditionConfig.BoxWidth * 0.5
  self.BoxHalfHeight = ConditionConfig.BoxHeight * 0.5
  local InteractingActorLoc = self.InteractingActor:K2_GetActorLocation()
  local LuaInteractingActorLoc = _SP.BaseType.FVector:new(InteractingActorLoc.X, InteractingActorLoc.Y, InteractingActorLoc.Z + self.BoxHalfHeight)
  local Center = LuaInteractingActorLoc
  local BoxRotator = self.InteractingActor:K2_GetActorRotation()
  local BoxCenterUE = UE.FVector(Center.x, Center.y, Center.z)
  self.BoxWorldTransform = _SP.TypeConversion.NewTransform(BoxCenterUE, BoxRotator)
  self.BoxCenterX, self.BoxCenterY, self.BoxCenterZ = BoxCenterUE.X, BoxCenterUE.Y, BoxCenterUE.Z
  self.BoundingRadiusSq = self.BoxHalfLength * self.BoxHalfLength + self.BoxHalfWidth * self.BoxHalfWidth + self.BoxHalfHeight * self.BoxHalfHeight
  local MinHalf = math.min(self.BoxHalfLength, self.BoxHalfWidth, self.BoxHalfHeight)
  self.InscribedRadiusSq = MinHalf * MinHalf
  self.PlayerCheckLocOffsetUE = UE.FVector(0, 0, 0)
  local PlayerCheckRadius = 0
  local HorseRacingConfig = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_HorseRaceConfig)
  if HorseRacingConfig then
    self.PlayerCheckLocOffsetUE.X = HorseRacingConfig.HorseHurdlesCheckCenterOffsetX
    self.PlayerCheckLocOffsetUE.Y = HorseRacingConfig.HorseHurdlesCheckCenterOffsetY
    self.PlayerCheckLocOffsetUE.Z = HorseRacingConfig.HorseHurdlesCheckCenterOffsetZ
    PlayerCheckRadius = HorseRacingConfig.HorseHurdlesCheckRadius
  end
  self.PlayerCheckRadiusSq = PlayerCheckRadius * PlayerCheckRadius
  local OuterRejectRadius = math.sqrt(self.BoundingRadiusSq) + PlayerCheckRadius
  self.OuterRejectRadiusSq = OuterRejectRadius * OuterRejectRadius
  self.bHasPlayerCheckOffset = 0 ~= self.PlayerCheckLocOffsetUE.X or 0 ~= self.PlayerCheckLocOffsetUE.Y or 0 ~= self.PlayerCheckLocOffsetUE.Z
  self.CircleCenterUE = UE.FVector(0, 0, 0)
  self.RangeCheckType = ConditionConfig.RangeCheckType
  self.RaceCharacterManager = nil
  self.PlayerInstanceID = -1
end

function lt_BW_InteractingCondition_BoxCheck_HorseRace:OnUnInitialize()
  self.RaceCharacterManager = nil
  self.PlayerInstanceID = -1
  self.LuaInteractingActorLoc = nil
  self.BoxWorldTransform = nil
  self.BoxHalfLength = nil
  self.BoxHalfWidth = nil
  self.BoxHalfHeight = nil
  self.BoxCenterX = nil
  self.BoxCenterY = nil
  self.BoxCenterZ = nil
  self.BoundingRadiusSq = nil
  self.InscribedRadiusSq = nil
  self.PlayerCheckLocOffset = nil
  self.PlayerCheckLocOffsetUE = nil
  self.bHasPlayerCheckOffset = nil
  self.CircleCenterUE = nil
  self.PlayerCheckRadiusSq = nil
  self.OuterRejectRadiusSq = nil
  self.RangeCheckType = nil
end

function lt_BW_InteractingCondition_BoxCheck_HorseRace:OnCoreTick()
  local CheckLoc = self:GetCheckLoc()
  local PlayerTransform = self:GetPlayerTransform()
  local bIntersect = false
  if not CheckLoc or not PlayerTransform then
    _SP.Logger.LogError(string.format("lt_BW_InteractingCondition_BoxCheck_HorseRace:OnCoreTick cant find playerloc"))
  else
    local CX, CY, CZ = CheckLoc.X, CheckLoc.Y, CheckLoc.Z
    if self.bHasPlayerCheckOffset then
      local WorldOffset = PlayerTransform:TransformVectorNoScale(self.PlayerCheckLocOffsetUE)
      CX = CX + WorldOffset.X
      CY = CY + WorldOffset.Y
      CZ = CZ + WorldOffset.Z
    end
    local dx = CX - self.BoxCenterX
    local dy = CY - self.BoxCenterY
    local dz = CZ - self.BoxCenterZ
    local DistSq = dx * dx + dy * dy + dz * dz
    if DistSq <= self.OuterRejectRadiusSq then
      if DistSq <= self.InscribedRadiusSq then
        bIntersect = true
      else
        local CircleCenterUE = self.CircleCenterUE
        CircleCenterUE.X = CX
        CircleCenterUE.Y = CY
        CircleCenterUE.Z = CZ
        local LocalPos = self.BoxWorldTransform:InverseTransformPositionNoScale(CircleCenterUE)
        local lx, ly, lz = LocalPos.X, LocalPos.Y, LocalPos.Z
        local HalfL, HalfW, HalfH = self.BoxHalfLength, self.BoxHalfWidth, self.BoxHalfHeight
        local clx = lx < -HalfL and -HalfL or lx > HalfL and HalfL or lx
        local cly = ly < -HalfW and -HalfW or ly > HalfW and HalfW or ly
        local clz = lz < -HalfH and -HalfH or lz > HalfH and HalfH or lz
        local ddx = lx - clx
        local ddy = ly - cly
        local ddz = lz - clz
        bIntersect = ddx * ddx + ddy * ddy + ddz * ddz <= self.PlayerCheckRadiusSq
      end
    end
  end
  local HorseRaceModule = _SP.ModuleManager:GetSubModule("HorseRaceGameplay")
  if not bIntersect and self.RaceCharacterManager and HorseRaceModule then
    local CheckLocUE = self.CircleCenterUE
    local PlayerProcess = HorseRaceModule:GetAllPlayerRacePathProcess()
    for _, RacePathProcess in pairs(PlayerProcess) do
      if not RacePathProcess.IsPlayer then
        local NPCCheckLoc = self.RaceCharacterManager:GetHurdleCheckPoint(RacePathProcess.InstanceID)
        if NPCCheckLoc then
          CheckLocUE.X = NPCCheckLoc.X
          CheckLocUE.Y = NPCCheckLoc.Y
          CheckLocUE.Z = NPCCheckLoc.Z
          local LocalPos = self.BoxWorldTransform:InverseTransformPositionNoScale(CheckLocUE)
          local lx, ly, lz = LocalPos.X, LocalPos.Y, LocalPos.Z
          local NPCIntersect = lx >= -self.BoxHalfLength and lx <= self.BoxHalfLength and ly >= -self.BoxHalfWidth and ly <= self.BoxHalfWidth and lz >= -self.BoxHalfHeight and lz <= self.BoxHalfHeight
          if NPCIntersect then
            bIntersect = true
            break
          end
        end
      end
    end
  end
  if bIntersect then
    self:OnConditionFinish()
  end
end

function lt_BW_InteractingCondition_BoxCheck_HorseRace:GetCheckLoc()
  if not self.RaceCharacterManager then
    self.RaceCharacterManager = self.ParentSubModule:GetOtherSubModule("RaceCharacterManager")
  end
  if not self.RaceCharacterManager then
    _SP.Logger.LogError(string.format("lt_BW_InteractingCondition_BoxCheck_HorseRace:GetPlayerLoc not found RaceCharacterManager"))
    return nil
  end
  if self.PlayerInstanceID < 0 then
    local HorseRaceModule = _SP.ModuleManager:GetSubModule("HorseRaceGameplay")
    if HorseRaceModule then
      local HRGameplaySystem = HorseRaceModule:GetSubModuleSystem("HorseRaceGameplaySystem")
      if not HRGameplaySystem then
        _SP.Logger.LogError(string.format("lt_BW_InteractingCondition_BoxCheck_HorseRace:GetPlayerLoc not found HorseRaceModule"))
        return nil
      end
      self.PlayerInstanceID = HRGameplaySystem.PlayerInstanceID
    else
      _SP.Logger.LogError(string.format("lt_BW_InteractingCondition_BoxCheck_HorseRace:GetPlayerLoc not found HorseRaceModule"))
    end
  end
  return self.RaceCharacterManager:GetHurdleCheckPoint(self.PlayerInstanceID)
end

function lt_BW_InteractingCondition_BoxCheck_HorseRace:GetPlayerTransform()
  if not self.RaceCharacterManager then
    self.RaceCharacterManager = self.ParentSubModule:GetOtherSubModule("RaceCharacterManager")
  end
  if not self.RaceCharacterManager then
    _SP.Logger.LogError(string.format("lt_BW_InteractingCondition_BoxCheck_HorseRace:GetPlayerLoc not found RaceCharacterManager"))
    return nil
  end
  if self.PlayerInstanceID < 0 then
    local HorseRaceModule = _SP.ModuleManager:GetSubModule("HorseRaceGameplay")
    if HorseRaceModule then
      local HRGameplaySystem = HorseRaceModule:GetSubModuleSystem("HorseRaceGameplaySystem")
      if not HRGameplaySystem then
        _SP.Logger.LogError(string.format("lt_BW_InteractingCondition_BoxCheck_HorseRace:GetPlayerLoc not found HorseRaceModule"))
        return nil
      end
      self.PlayerInstanceID = HRGameplaySystem.PlayerInstanceID
    else
      _SP.Logger.LogError(string.format("lt_BW_InteractingCondition_BoxCheck_HorseRace:GetPlayerLoc not found HorseRaceModule"))
    end
  end
  return self.RaceCharacterManager:GetRaceCharacterTransform(self.PlayerInstanceID)
end

return lt_BW_InteractingCondition_BoxCheck_HorseRace
