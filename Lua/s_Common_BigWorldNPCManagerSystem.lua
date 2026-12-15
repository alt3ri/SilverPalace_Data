local s_Common_BigWorldNPCManagerSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_Common_BigWorldNPCManagerSystem:OnConstruct()
  local configPath = _SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_BigWorldNPCManagerConfig, "SystemConfigPath")
  self:GetNPCMgr():SetSystemConfigPath(configPath)
  self:GetNPCMgr():AsyncLoadSystemConfig()
end

function s_Common_BigWorldNPCManagerSystem:OnInitialize()
  self:GetNPCMgr():ReInitSystem()
  self:GetNPCMgr():SetPatrolNPCPoolLifeTime(10.0)
end

function s_Common_BigWorldNPCManagerSystem:OnUnInitialize()
  self:GetNPCMgr():ClearSystem()
end

function s_Common_BigWorldNPCManagerSystem:IsSystemReady()
  return self:GetNPCMgr():IsSystemReady()
end

function s_Common_BigWorldNPCManagerSystem:GetNPCMgr()
  local BigWorldNPCManager = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.UBigWorldNPCManagerSystem.StaticClass())
  if nil == BigWorldNPCManager then
    _SP.Logger.Log(string.format("s_Common_BigWorldNPCManagerSystem UBigWorldNPCManagerSystem is nil"))
    return
  end
  return BigWorldNPCManager
end

function s_Common_BigWorldNPCManagerSystem:EnterTimeDilation()
  self:GetNPCMgr():EnterTimeDilation()
end

function s_Common_BigWorldNPCManagerSystem:CancelTimeDilation()
  self:GetNPCMgr():CancelTimeDilation()
end

function s_Common_BigWorldNPCManagerSystem:CreateNPC(AppearanceID, NPCSubType)
  return self:GetNPCMgr():CreateNPC(AppearanceID, NPCSubType)
end

function s_Common_BigWorldNPCManagerSystem:DestroyNPC(NPCInstanceID)
  self:GetNPCMgr():DestroyNPC(NPCInstanceID)
end

function s_Common_BigWorldNPCManagerSystem:SetNPCLocation(NPCInstanceID, Location, bTeleport)
  local UE_Location = _SP.TypeConversion.toUEVector(Location)
  self:GetNPCMgr():SetNPCLocation(NPCInstanceID, UE_Location, nil ~= bTeleport and bTeleport or true)
end

function s_Common_BigWorldNPCManagerSystem:SetNPCMoveSpeed(NPCInstanceID, NewSpeed)
  self:GetNPCMgr():SetNPCMoveSpeed(NPCInstanceID, NewSpeed)
end

function s_Common_BigWorldNPCManagerSystem:SetNPCRotation(NPCInstanceID, Rotation)
  local UE_Rotation = _SP.TypeConversion.toUERotator(Rotation)
  self:GetNPCMgr():SetNPCRotation(NPCInstanceID, UE_Rotation)
end

function s_Common_BigWorldNPCManagerSystem:GetNPCTransform(NPCInstanceID)
  local Transform = self:GetNPCMgr():GetNPCTransform(NPCInstanceID)
  if nil == Transform then
    return nil
  end
  return Transform
end

function s_Common_BigWorldNPCManagerSystem:GetNPCHalfHeight(NPCInstanceID)
  return self:GetNPCMgr():GetNPCHalfHeight(NPCInstanceID)
end

function s_Common_BigWorldNPCManagerSystem:SetNPCAnimState(NPCInstanceID, NewAnimState, TimeOffset)
  TimeOffset = TimeOffset or 0.0
  self:GetNPCMgr():SetNPCAnimState(NPCInstanceID, NewAnimState, TimeOffset)
end

function s_Common_BigWorldNPCManagerSystem:SetNPCHiddenInGame(NPCInstanceID, bIsHidden)
  self:GetNPCMgr():SetNPCHiddenInGame(NPCInstanceID, bIsHidden)
end

function s_Common_BigWorldNPCManagerSystem:PushNPCAnimStateQueue(NPCInstanceID, AnimState)
  self:GetNPCMgr():PushNPCAnimStateQueue(NPCInstanceID, AnimState)
end

function s_Common_BigWorldNPCManagerSystem:PreOrderAllPedestrianGroup(...)
  self:GetNPCMgr():UTF_PreOrderAllPedestrianGroup()
end

function s_Common_BigWorldNPCManagerSystem:SpawnPedestrianActorInFront(GroupID)
  local RoleManagerModule = _SP.ModuleManager:GetSubModule("RoleManager")
  if nil == RoleManagerModule then
    _SP.Logger.LogWarn(string.format("SpawnPedestrianActorInFront RoleManagerModule is nil"))
    return
  end
  local X, Y, Z = RoleManagerModule:GetCharacterLocation()
  local FX, FY, FZ = RoleManagerModule:GetCharacterDirection()
  local PlayerLocation = UE.FVector(X, Y, Z)
  local forward = UE.FVector(FX, FY, FZ)
  self:GetNPCMgr():UTF_SpawnPedestrianActor(GroupID, PlayerLocation + forward * 100.0, PlayerLocation)
end

function s_Common_BigWorldNPCManagerSystem:PedestrianActorChange(GroupID)
  self:GetNPCMgr():UTF_ChangePedestrianActorFromAvatarTypeID(GroupID)
end

function s_Common_BigWorldNPCManagerSystem:PedestrianAvatarChangeAppearance(AppearanceID)
  self:GetNPCMgr():UTF_ChangePedestrianActorFromAppearanceID(AppearanceID)
end

function s_Common_BigWorldNPCManagerSystem:PedestrianAvatarChangeClothColor(ClothColor)
  self:GetNPCMgr():UTF_ChangePedestrianAvatarClothColorSet(ClothColor)
end

function s_Common_BigWorldNPCManagerSystem:PedestrianAvatarChangeSkinColor(SkinColor)
  self:GetNPCMgr():UTF_ChangePedestrianAvatarSkinColorSet(SkinColor)
end

function s_Common_BigWorldNPCManagerSystem:UnitTestActorRandomAnimation()
  self:GetNPCMgr():UTF_PedestrianActorNextAnimation()
end

function s_Common_BigWorldNPCManagerSystem:UnitTestActorPlayQueueAnimation(QueueID)
  self:GetNPCMgr():UTF_PedestrianActorTryPlayQueueAnim(QueueID)
end

function s_Common_BigWorldNPCManagerSystem:UnitTestActorGetShowSocketLocation(str)
  self:GetNPCMgr():UTF_PedestrianActorShowSocketLocation(str)
end

return s_Common_BigWorldNPCManagerSystem
