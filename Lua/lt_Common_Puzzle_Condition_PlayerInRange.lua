local lt_Common_Puzzle_Condition_PlayerInRange = _SP.MakeClass("Module/CommonSubModule/SubModule_Puzzle/Condition/lt_Common_Puzzle_Condition_Base")

function lt_Common_Puzzle_Condition_PlayerInRange:OnConstruct(PuzzleInstance, PuzzleObject, ConditionData)
  self.bInOrOut = ConditionData.bCheckInsideOrOutside
  self.RelativeRotation = _SP.TypeConversion.toLuaRotator(ConditionData.Rotation)
  self.RelativeLocation = _SP.TypeConversion.toLuaVector(ConditionData.Center)
  local BoxExtent = _SP.TypeConversion.toLuaVector(ConditionData.BoxExtent)
  self.AABBBox = _SP.BaseType.AABB3D:new()
  self.AABBBox:Expand(BoxExtent)
  local RelativeBoxTransform = _SP.TypeConversion.NewTransformX(ConditionData.Center, ConditionData.Rotation)
  self.BoxTransform = RelativeBoxTransform * _SP.TypeConversion.NewTransformX(PuzzleInstance.PuzzleInstanceLocationUE, PuzzleInstance.PuzzleInstanceRotationUE)
  self:SetVariantParam(PuzzleObject)
end

function lt_Common_Puzzle_Condition_PlayerInRange:CheckMeet()
  local PlayerLocation
  local CharacterInfo = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPCharacterInfoFacade.StaticClass())
  if nil ~= CharacterInfo then
    local bSuccess, Transform = CharacterInfo:GetCurrentCharacterTransform()
    if bSuccess then
      PlayerLocation = Transform.Translation
    end
  else
    _SP.Logger.LogWarn(string.format("lt_Common_Puzzle_Condition_PlayerInRange:CheckMeet, CharacterInfo is nil"))
  end
  if nil ~= PlayerLocation then
    local RelativePlayerPosUE = self.BoxTransform:InverseTransformPositionNoScale(PlayerLocation)
    local RelativePlayerPos = _SP.TypeConversion.toLuaVector(RelativePlayerPosUE)
    local bInRange = self.AABBBox:Contains(RelativePlayerPos)
    if self.bInOrOut then
      return bInRange
    else
      return not bInRange
    end
  end
  return false
end

function lt_Common_Puzzle_Condition_PlayerInRange:SetVariantParam(PuzzleObject)
  local ExtentParams = {}
  
  local function FormatVector(LuaVector)
    return string.format("%f$%f$%f", LuaVector.x, LuaVector.y, LuaVector.z)
  end
  
  local function FormatRotator(LuaRotator)
    return string.format("%f$%f$%f", LuaRotator.pitch, LuaRotator.yaw, LuaRotator.roll)
  end
  
  local ConfigData = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_PuzzleSystemConfig)
  if nil == ConfigData then
    _SP.Logger.LogCfgError("C_PuzzleSystemConfig", nil, nil, "lt_Common_Puzzle_Condition_PlayerInRange:SetVariantParam: C_PuzzleSystemConfig is nil")
    return
  end
  if nil ~= self.AABBBox then
    ExtentParams[ConfigData.ConditionParam_Extent] = FormatVector(self.AABBBox:Size())
  end
  if nil ~= self.RelativeLocation then
    ExtentParams[ConfigData.ConditionParam_Location] = FormatVector(self.RelativeLocation)
  end
  if nil ~= self.RelativeRotation then
    ExtentParams[ConfigData.ConditionParam_Rotation] = FormatRotator(self.RelativeRotation)
  end
  local Handle = PuzzleObject:GetHandle()
  if nil ~= Handle then
    Handle:SetVariantParam(ExtentParams)
  end
end

function lt_Common_Puzzle_Condition_PlayerInRange:DebugDraw()
  local RangeExtent = self.AABBBox:Size()
  local Color = _SP.BaseType.FVector4:new(1, 0, 0, 1)
end

return lt_Common_Puzzle_Condition_PlayerInRange
