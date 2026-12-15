local SM_Common_NPCAvatar = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_NPCAvatar.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_NPCAvatar/SMC_Common_NPCAvatar"):New()
SM_Common_NPCAvatar.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_NPCAvatar/SL_Common_NPCAvatar"):New()

function SM_Common_NPCAvatar:OnConstruct(MainModuleConfig)
end

function SM_Common_NPCAvatar:OnInitialize(MainModuleConfig)
  self.ShowSocketName = ""
end

function SM_Common_NPCAvatar:OnUnInitialize()
  self.ShowSocketName = ""
end

function SM_Common_NPCAvatar:IsReady()
  return self.SubSystems.BigWorldNPCManagerSystem:IsSystemReady()
end

function SM_Common_NPCAvatar:PreOrderAllPedestrianGroup(...)
  self.SubSystems.BigWorldNPCManagerSystem:PreOrderAllPedestrianGroup()
end

function SM_Common_NPCAvatar:SpawnPedestrianActor(GroupID)
  self.SubSystems.BigWorldNPCManagerSystem:SpawnPedestrianActorInFront(GroupID)
end

function SM_Common_NPCAvatar:CreateExposedNPC(AppearanceID)
  return self.SubSystems.BigWorldNPCManagerSystem:CreateNPC(AppearanceID, 3)
end

function SM_Common_NPCAvatar:DestroyNPC(NPCInstanceID)
  return self.SubSystems.BigWorldNPCManagerSystem:DestroyNPC(NPCInstanceID)
end

function SM_Common_NPCAvatar:SetNPCLocation(NPCInstanceID, lua_Location, bTeleport)
  self.SubSystems.BigWorldNPCManagerSystem:SetNPCLocation(NPCInstanceID, lua_Location, bTeleport)
end

function SM_Common_NPCAvatar:SetNPCMoveSpeed(NPCInstanceID, NewSpeed)
  self.SubSystems.BigWorldNPCManagerSystem:SetNPCMoveSpeed(NPCInstanceID)
end

function SM_Common_NPCAvatar:GetNPCHalfHeight(NPCInstanceID)
  return self.SubSystems.BigWorldNPCManagerSystem:GetNPCHalfHeight(NPCInstanceID)
end

function SM_Common_NPCAvatar:SetNPCRotation(NPCInstanceID, lua_Rotation)
  self.SubSystems.BigWorldNPCManagerSystem:SetNPCRotation(NPCInstanceID, lua_Rotation)
end

function SM_Common_NPCAvatar:GetNPCTransform(NPCInstanceID)
  return self.SubSystems.BigWorldNPCManagerSystem:GetNPCTransform(NPCInstanceID)
end

function SM_Common_NPCAvatar:SetNPCHiddenInGame(NPCInstanceID, bIsHidden)
  self.SubSystems.BigWorldNPCManagerSystem:SetNPCHiddenInGame(NPCInstanceID, bIsHidden)
end

function SM_Common_NPCAvatar:SetNPCAnimState(NPCInstanceID, NewAnimState, TimeOffset)
  return self.SubSystems.BigWorldNPCManagerSystem:SetNPCAnimState(NPCInstanceID, NewAnimState, TimeOffset)
end

function SM_Common_NPCAvatar:PushNPCAnimStateQueue(NPCInstanceID, AnimState)
  self.SubSystems.BigWorldNPCManagerSystem:PushNPCAnimStateQueue(NPCInstanceID, AnimState)
end

function SM_Common_NPCAvatar:PedestrianActorChange(GroupID)
  self.SubSystems.BigWorldNPCManagerSystem:PedestrianActorChange(GroupID)
end

function SM_Common_NPCAvatar:PedestrianAvatarChangeAppearance(AppearanceID)
  self.SubSystems.BigWorldNPCManagerSystem:PedestrianAvatarChangeAppearance(AppearanceID)
end

function SM_Common_NPCAvatar:PedestrianAvatarChangeClothColor(ClothColor)
  self.SubSystems.BigWorldNPCManagerSystem:PedestrianAvatarChangeClothColor(ClothColor)
end

function SM_Common_NPCAvatar:PedestrianAvatarChangeSkinColor(SkinColor)
  self.SubSystems.BigWorldNPCManagerSystem:PedestrianAvatarChangeSkinColor(SkinColor)
end

function SM_Common_NPCAvatar:UnitTestActorRandomAnimation()
  self.SubSystems.BigWorldNPCManagerSystem:UnitTestActorRandomAnimation()
end

function SM_Common_NPCAvatar:UnitTestActorPlayQueueAnimation(QueueID)
  self.SubSystems.BigWorldNPCManagerSystem:UnitTestActorPlayQueueAnimation(QueueID)
end

function SM_Common_NPCAvatar:UnitTestActorSetShowSocketName(newStr)
  self.ShowSocketName = tostring(newStr)
end

function SM_Common_NPCAvatar:UnitTestActorGetShowSocketLocation()
  if self.ShowSocketName ~= "" then
    return self.SubSystems.BigWorldNPCManagerSystem:UnitTestActorGetShowSocketLocation(tostring(self.ShowSocketName))
  end
end

return SM_Common_NPCAvatar
