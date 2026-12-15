local SM_Common_VATSingleAvatar = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_VATSingleAvatar.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_VATSingleAvatar/SMC_Common_VATSingleAvatar"):New()
SM_Common_VATSingleAvatar.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_VATSingleAvatar/SL_Common_VATSingleAvatar"):New()

function SM_Common_VATSingleAvatar:OnInitialize(MainModuleConfig)
  self.ShowSocketName = ""
end

function SM_Common_VATSingleAvatar:OnUnInitialize()
  self.ShowSocketName = ""
end

function SM_Common_VATSingleAvatar:IsReady()
  return self:GetSubModuleSystem("Manager"):IsSystemReady()
end

function SM_Common_VATSingleAvatar:IsMobilePlatform()
  return self:GetSubModuleSystem("Manager"):IsMobilePlatform()
end

function SM_Common_VATSingleAvatar:PreOrderAllAvatarGroup()
  self:GetSubModuleSystem("Manager"):PreOrderAllAvatarGroup()
end

function SM_Common_VATSingleAvatar:SpawnPedestrianActor(TypeID)
  self:GetSubModuleSystem("Manager"):SpawnPedestrianActorInFront(TypeID)
end

function SM_Common_VATSingleAvatar:SpawnPedestrianActorDeterministic(TypeID)
  self:GetSubModuleSystem("Manager"):SpawnPedestrianActorInFrontDeterministic(TypeID)
end

function SM_Common_VATSingleAvatar:SpawnPedestrianActorDeterministicWithForcedLOD(TypeID, ForcedLOD)
  self:GetSubModuleSystem("Manager"):SpawnPedestrianActorInFrontDeterministicWithForcedLOD(TypeID, ForcedLOD)
end

function SM_Common_VATSingleAvatar:SpawnPedestrianActorMatrix(TypeID, x, y, lod, centerPos)
  self:GetSubModuleSystem("Manager"):SpawnPedestrianActorInFrontWithForcedLODMatrix(TypeID, x, y, lod, centerPos)
end

function SM_Common_VATSingleAvatar:SpawnPedestrianActorMatrixDiff(GroupIDs, x, y, lod, centerPos)
  self:GetSubModuleSystem("Manager"):SpawnPedestrianActorInWithForcedLODMatrixDiff(GroupIDs, x, y, lod, centerPos)
end

function SM_Common_VATSingleAvatar:PedestrianActorChange(TypeID)
  self:GetSubModuleSystem("Manager"):PedestrianActorChange(TypeID)
end

function SM_Common_VATSingleAvatar:PedestrianAvatarChangeAppearance(AppearanceID)
  self:GetSubModuleSystem("Manager"):PedestrianAvatarChangeAppearance(AppearanceID)
end

function SM_Common_VATSingleAvatar:PedestrianAvatarChangeClothColor(ClothColor)
  self:GetSubModuleSystem("Manager"):PedestrianAvatarChangeClothColor(ClothColor)
end

function SM_Common_VATSingleAvatar:UnitTestActorGetShowSocketLocation(str)
  self:GetSubModuleSystem("Manager"):UnitTestActorGetShowSocketLocation(str)
end

function SM_Common_VATSingleAvatar:PedestrianAvatarChangeSkinColor(SkinColor)
  self:GetSubModuleSystem("Manager"):PedestrianAvatarChangeSkinColor(SkinColor)
end

function SM_Common_VATSingleAvatar:UnitTestActorRandomAnimation()
  self:GetSubModuleSystem("Manager"):UnitTestActorRandomAnimation()
end

function SM_Common_VATSingleAvatar:UnitTestActorPlayQueueAnimation()
  self:GetSubModuleSystem("Manager"):UnitTestActorPlayQueueAnimation()
end

function SM_Common_VATSingleAvatar:UnitTestActorSetShowSocketName(SocketName)
  self.ShowSocketName = tostring(SocketName)
end

function SM_Common_VATSingleAvatar:UnitTestActorGetShowSocketLocation()
  if self.ShowSocketName ~= "" then
    return self:GetSubModuleSystem("Manager"):UnitTestActorGetShowSocketLocation(tostring(self.ShowSocketName))
  end
end

function SM_Common_VATSingleAvatar:SpawnAllAppearanceCombinations(GroupID)
  self:GetSubModuleSystem("Manager"):SpawnAllAppearanceCombinations(GroupID)
end

function SM_Common_VATSingleAvatar:ClearAppearanceCombinations()
  self:GetSubModuleSystem("Manager"):ClearAppearanceCombinations()
end

function SM_Common_VATSingleAvatar:DetectAndShowNearbyTestInstance(MaxDistance, MaxAngleDegrees)
  self:GetSubModuleSystem("Manager"):DetectAndShowNearbyTestInstance(MaxDistance, MaxAngleDegrees)
end

function SM_Common_VATSingleAvatar:PrintPlatformInfo()
  self:GetSubModuleSystem("Manager"):PrintPlatformInfo()
end

function SM_Common_VATSingleAvatar:SetForceMobilePlatform(bForce)
  self:GetSubModuleSystem("Manager"):SetForceMobilePlatform(bForce)
end

function SM_Common_VATSingleAvatar:GetForceMobilePlatform()
  return self:GetSubModuleSystem("Manager"):GetForceMobilePlatform()
end

return SM_Common_VATSingleAvatar
