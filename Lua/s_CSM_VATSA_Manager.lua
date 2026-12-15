local s_CSM_VATSA_Manager = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
s_CSM_VATSA_Manager.ForceMobilePlatform = false

function s_CSM_VATSA_Manager:OnConstruct(waitingList)
  self:ConstructSystem(waitingList)
end

function s_CSM_VATSA_Manager:ConstructSystem(waitingList)
  self.AssetsPreparedID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnVATAssetsPrepared, self, self.CPPCallBack_OnAssetsPrepared)
  self:LoadData(waitingList)
end

function s_CSM_VATSA_Manager:LoadData(waitingList)
  local configPath
  local isMobile = false
  if s_CSM_VATSA_Manager.ForceMobilePlatform then
    configPath = _SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_VATManagerSystemConfig, "SingleAvatarSystemConfigPathMobile")
    isMobile = true
  else
    configPath = _SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_VATManagerSystemConfig, "SingleAvatarSystemConfigPath")
    isMobile = false
  end
  if configPath then
    self:GetVATSystem():SetMobilePlatform(isMobile)
    self:GetVATSystem():SetSystemConfigPath(configPath)
    self:GetVATSystem():AsyncLoadSystemConfig()
    if waitingList then
      self.WaitingListHandle = waitingList:RegisterWaitingList("VATSingleAvatarSystemConfigLoad")
    end
    _SP.Logger.Log(string.format("[VATSingleAvatar] OnConstruct - Config path set: %s, IsMobile: %s", configPath, tostring(isMobile)))
  else
    _SP.Logger.LogCfgError("C_VATManagerSystemConfig", isMobile and "SingleAvatarSystemConfigPathMobile" or "SingleAvatarSystemConfigPath", nil, "[VATSingleAvatar] OnConstruct - Config path not found!")
  end
end

function s_CSM_VATSA_Manager:CPPCallBack_OnAssetsPrepared()
  if self.WaitingListHandle then
    self.WaitingListHandle:OnWaitingOver()
    self.WaitingListHandle = nil
  end
end

function s_CSM_VATSA_Manager:CPPCallBack_OnAssetsPreparedAfterForceSetPlatform()
  self:PreOrderAllAvatarGroup()
end

function s_CSM_VATSA_Manager:OnInitialize(waitingList)
  self:GMAddDebugPanel()
end

function s_CSM_VATSA_Manager:OnInitializeNetworkData(waitingList)
end

function s_CSM_VATSA_Manager:OnActive()
end

function s_CSM_VATSA_Manager:OnClear(waitingList)
end

function s_CSM_VATSA_Manager:OnUnInitialize()
  self:GetVATSystem():ClearSystem()
  _SP.CppEventCenter:UnRegisterCppEvent(self.AssetsPreparedID)
  _SP.Logger.Log("[VATSingleAvatar] OnUnInitialize - System cleared")
end

function s_CSM_VATSA_Manager:GetVATSystem()
  local VATSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.UVATSingleAvatarSystem.StaticClass())
  if nil == VATSystem then
    _SP.Logger.LogError("[VATSingleAvatar] GetVATSystem - UVATSingleAvatarSystem (Facade) is nil")
  end
  return VATSystem
end

function s_CSM_VATSA_Manager:IsSystemReady()
  local VATSystem = self:GetVATSystem()
  return VATSystem and VATSystem:IsSystemReady()
end

function s_CSM_VATSA_Manager:IsMobilePlatform()
  return s_CSM_VATSA_Manager.ForceMobilePlatform
end

function s_CSM_VATSA_Manager:UpdateTimeDilation()
  local VATSystem = self:GetVATSystem()
  if VATSystem then
    VATSystem:UpdateTimeDilation()
  end
end

function s_CSM_VATSA_Manager:PreOrderAllAvatarGroup()
  print("XXXXXXXXX PreOrderAllAvatarGroup called")
  self:GetVATSystem():UTF_PreOrderAllAvatarAssets()
end

function s_CSM_VATSA_Manager:SpawnPedestrianActorInFront(GroupID)
  local FVec_CharacterLocation, FVec_CharacterForward
  local X, Y, Z = 0, 0, 0
  local FX, FY, FZ = 0, 0, 0
  local RoleManagerModule = _SP.ModuleManager:GetSubModule("RoleManager")
  if RoleManagerModule then
    X, Y, Z = RoleManagerModule:GetCharacterLocation()
    FVec_CharacterLocation = _SP.TypeConversion.toUEVector(_SP.BaseType.FVector:new(X, Y, Z))
    FX, FY, FZ = RoleManagerModule:GetCharacterDirection()
    FVec_CharacterForward = _SP.TypeConversion.toUEVector(_SP.BaseType.FVector:new(FX, FY, FZ))
  else
    _SP.Logger.LogWarn(string.format("SpawnPedestrianActorInFront RoleManagerModule is nil, can't get character location"))
    return
  end
  self:GetVATSystem():UTF_SpawnPedestrianActor(GroupID, FVec_CharacterLocation + FVec_CharacterForward * 100.0, FVec_CharacterLocation)
end

function s_CSM_VATSA_Manager:SpawnPedestrianActorInFrontDeterministic(GroupID)
  local RoleManagerModule = _SP.ModuleManager:GetSubModule("RoleManager")
  if nil == RoleManagerModule then
    _SP.Logger.LogWarn(string.format("SpawnPedestrianActorInFrontDeterministic RoleManagerModule is nil"))
    return
  end
  local X, Y, Z = RoleManagerModule:GetCharacterLocation()
  local FX, FY, FZ = RoleManagerModule:GetCharacterDirection()
  local PlayerLocation = UE.FVector(X, Y, Z)
  local forward = UE.FVector(FX, FY, FZ)
  self:GetVATSystem():UTF_SpawnPedestrianActorDeterministic(GroupID, PlayerLocation + forward * 100.0, PlayerLocation)
end

function s_CSM_VATSA_Manager:SpawnPedestrianActorInFrontDeterministicWithForcedLOD(GroupID, ForcedLOD)
  local RoleManagerModule = _SP.ModuleManager:GetSubModule("RoleManager")
  if nil == RoleManagerModule then
    _SP.Logger.LogWarn(string.format("SpawnPedestrianActorInFrontDeterministicWithForcedLOD RoleManagerModule is nil"))
    return
  end
  local X, Y, Z = RoleManagerModule:GetCharacterLocation()
  local FX, FY, FZ = RoleManagerModule:GetCharacterDirection()
  local PlayerLocation = UE.FVector(X, Y, Z)
  local forward = UE.FVector(FX, FY, FZ)
  ForcedLOD = ForcedLOD or -1
  self:GetVATSystem():UTF_SpawnPedestrianActorDeterministicWithForcedLOD(GroupID, PlayerLocation + forward * 100.0, PlayerLocation, ForcedLOD)
end

function s_CSM_VATSA_Manager:SpawnPedestrianActorInFrontWithForcedLOD(GroupID, ForcedLOD)
  local RoleManagerModule = _SP.ModuleManager:GetSubModule("RoleManager")
  if nil == RoleManagerModule then
    _SP.Logger.LogWarn(string.format("SpawnPedestrianActorInFrontWithForcedLOD RoleManagerModule is nil"))
    return
  end
  local X, Y, Z = RoleManagerModule:GetCharacterLocation()
  local FX, FY, FZ = RoleManagerModule:GetCharacterDirection()
  local PlayerLocation = UE.FVector(X, Y, Z)
  local forward = UE.FVector(FX, FY, FZ)
  ForcedLOD = ForcedLOD or -1
  self:GetVATSystem():UTF_SpawnPedestrianActorWithForcedLOD(GroupID, PlayerLocation + forward * 100.0, PlayerLocation, ForcedLOD)
end

function s_CSM_VATSA_Manager:SpawnPedestrianActorInFrontWithForcedLODMatrix(GroupID, xCount, yCount, ForcedLOD, CenterPos)
  local RoleManagerModule = _SP.ModuleManager:GetSubModule("RoleManager")
  if nil == RoleManagerModule then
    _SP.Logger.LogWarn(string.format("SpawnPedestrianActorInFrontWithForcedLODMatrix RoleManagerModule is nil"))
    return
  end
  ForcedLOD = ForcedLOD or -1
  xCount = xCount or 1
  yCount = yCount or 1
  local forward = UE.FVector(1, 0, 0)
  local right = UE.FVector(0, 1, 0)
  local PlayerLocation = CenterPos
  if nil == CenterPos then
    local X, Y, Z = RoleManagerModule:GetCharacterLocation()
    PlayerLocation = UE.FVector(X, Y, Z)
  end
  local ForwardOffset = 100.0
  local XSpacing = 120.0
  local YSpacing = 120.0
  local MatrixOrigin = PlayerLocation + forward * ForwardOffset
  local HalfX = (xCount - 1) * 0.5
  local HalfY = (yCount - 1) * 0.5
  for y = 0, yCount - 1 do
    for x = 0, xCount - 1 do
      local OffsetX = (x - HalfX) * XSpacing
      local OffsetY = (y - HalfY) * YSpacing
      local SpawnLocation = MatrixOrigin + right * OffsetX + forward * OffsetY
      self:GetVATSystem():UTF_SpawnPedestrianActorDeterministicWithForcedLOD(GroupID, SpawnLocation, PlayerLocation, ForcedLOD)
    end
  end
end

function s_CSM_VATSA_Manager:SpawnPedestrianActorInWithForcedLODMatrixDiff(GroupIDs, xCount, yCount, ForcedLOD, CenterPos)
  local RoleManagerModule = _SP.ModuleManager:GetSubModule("RoleManager")
  if nil == RoleManagerModule then
    _SP.Logger.LogWarn(string.format("SpawnPedestrianActorInWithForcedLODMatrixDiff RoleManagerModule is nil"))
    return
  end
  ForcedLOD = ForcedLOD or -1
  xCount = xCount or 1
  yCount = yCount or 1
  local forward = UE.FVector(1, 0, 0)
  local right = UE.FVector(0, 1, 0)
  local PlayerLocation = CenterPos
  if nil == CenterPos then
    local X, Y, Z = RoleManagerModule:GetCharacterLocation()
    PlayerLocation = UE.FVector(X, Y, Z)
  end
  local ForwardOffset = 100.0
  local XSpacing = 120.0
  local YSpacing = 120.0
  local MatrixOrigin = PlayerLocation + forward * ForwardOffset
  local HalfX = (xCount - 1) * 0.5
  local HalfY = (yCount - 1) * 0.5
  local count = 0
  for y = 0, yCount - 1 do
    for x = 0, xCount - 1 do
      local OffsetX = (x - HalfX) * XSpacing
      local OffsetY = (y - HalfY) * YSpacing
      local SpawnLocation = MatrixOrigin + right * OffsetX + forward * OffsetY
      self:GetVATSystem():UTF_SpawnPedestrianActorDeterministicWithForcedLOD(GroupIDs[count], SpawnLocation, PlayerLocation, ForcedLOD)
      count = count + 1
    end
  end
end

function s_CSM_VATSA_Manager:PedestrianActorChange(GroupID)
  self:GetVATSystem():UTF_ChangePedestrianActorFromAvatarTypeID(GroupID)
end

function s_CSM_VATSA_Manager:PedestrianAvatarChangeAppearance(AppearanceID)
  self:GetVATSystem():UTF_ChangeVATInstanceFromAppearanceID(AppearanceID)
end

function s_CSM_VATSA_Manager:PedestrianAvatarChangeClothColor(ClothColor)
  if self:IsMobilePlatform() then
    _SP.Logger.Log("[VATSingleAvatar] PedestrianAvatarChangeClothColor - Not supported on mobile platform")
    return
  end
  self:GetVATSystem():UTF_ChangePedestrianAvatarClothColorSet(ClothColor)
end

function s_CSM_VATSA_Manager:PedestrianAvatarChangeSkinColor(SkinColor)
  if self:IsMobilePlatform() then
    _SP.Logger.Log("[VATSingleAvatar] PedestrianAvatarChangeSkinColor - Not supported on mobile platform")
    return
  end
  self:GetVATSystem():UTF_ChangePedestrianAvatarSkinColorSet(SkinColor)
end

function s_CSM_VATSA_Manager:UnitTestActorRandomAnimation()
  self:GetVATSystem():UTF_VATInstanceNextAnimation()
end

function s_CSM_VATSA_Manager:UnitTestActorPlayQueueAnimation(QueueID)
  self:GetVATSystem():UTF_VATInstanceTryPlayQueueAnim(QueueID)
end

function s_CSM_VATSA_Manager:UnitTestActorGetShowSocketLocation(str)
  self:GetVATSystem():UTF_VATInstanceShowSocketLocation(str)
end

function s_CSM_VATSA_Manager:GMAddDebugPanel()
  local BoxContent_AllLogs = {
    "EnableAllLogs",
    "DisableAllLogs"
  }
  local ScrollBoxInfo_AllLogs = {
    type = "scrollbox",
    orientation = "horizontal",
    content = BoxContent_AllLogs
  }
  local BoxContent_CoreLog = {
    "EnableCoreLog",
    "DisableCoreLog"
  }
  local ScrollBoxInfo_CoreLog = {
    type = "scrollbox",
    orientation = "horizontal",
    content = BoxContent_CoreLog
  }
  local BoxContent_VerboseLog = {
    "EnableVerboseLog",
    "DisableVerboseLog"
  }
  local ScrollBoxInfo_VerboseLog = {
    type = "scrollbox",
    orientation = "horizontal",
    content = BoxContent_VerboseLog
  }
  local BoxContent_DebugStats = {
    "ShowDebugStats",
    "HideDebugStats"
  }
  local ScrollBoxInfo_DebugStats = {
    type = "scrollbox",
    orientation = "horizontal",
    content = BoxContent_DebugStats
  }
  local BoxContent_DetailedStats = {
    "ShowDetailedStats",
    "HideDetailedStats"
  }
  local ScrollBoxInfo_DetailedStats = {
    type = "scrollbox",
    orientation = "horizontal",
    content = BoxContent_DetailedStats
  }
end

function s_CSM_VATSA_Manager:EnableAllLogs()
  self:GetVATSystem():SetAllLogsEnable(true)
  _SP.Logger.Log("[VATSingleAvatar] All logs enabled")
end

function s_CSM_VATSA_Manager:DisableAllLogs()
  self:GetVATSystem():SetAllLogsEnable(false)
  _SP.Logger.Log("[VATSingleAvatar] All logs disabled")
end

function s_CSM_VATSA_Manager:EnableCoreLog()
  self:GetVATSystem():SetCoreLogEnable(true)
  _SP.Logger.Log("[VATSingleAvatar] Core log enabled")
end

function s_CSM_VATSA_Manager:DisableCoreLog()
  self:GetVATSystem():SetCoreLogEnable(false)
  _SP.Logger.Log("[VATSingleAvatar] Core log disabled")
end

function s_CSM_VATSA_Manager:EnableVerboseLog()
  self:GetVATSystem():SetVerboseLogEnable(true)
  _SP.Logger.Log("[VATSingleAvatar] Verbose log enabled")
end

function s_CSM_VATSA_Manager:DisableVerboseLog()
  self:GetVATSystem():SetVerboseLogEnable(false)
  _SP.Logger.Log("[VATSingleAvatar] Verbose log disabled")
end

function s_CSM_VATSA_Manager:ShowDebugStats()
  self:GetVATSystem():SetShowDebugStats(true)
  _SP.Logger.Log("[VATSingleAvatar] Debug stats shown")
end

function s_CSM_VATSA_Manager:HideDebugStats()
  self:GetVATSystem():SetShowDebugStats(false)
  _SP.Logger.Log("[VATSingleAvatar] Debug stats hidden")
end

function s_CSM_VATSA_Manager:ShowDetailedStats()
  self:GetVATSystem():SetShowDetailedStats(true)
  _SP.Logger.Log("[VATSingleAvatar] Detailed stats shown")
end

function s_CSM_VATSA_Manager:HideDetailedStats()
  self:GetVATSystem():SetShowDetailedStats(false)
  _SP.Logger.Log("[VATSingleAvatar] Detailed stats hidden")
end

function s_CSM_VATSA_Manager:SpawnAllAppearanceCombinations(GroupID, GridSpacing, MaxColumns)
  GridSpacing = GridSpacing or 200
  MaxColumns = MaxColumns or 10
  self:GetVATSystem():UTF_SpawnAllAppearanceCombinations(GroupID, GridSpacing, MaxColumns)
  _SP.Logger.Log(string.format("[VATSingleAvatar] SpawnAllAppearanceCombinations - GroupID: %d, GridSpacing: %f, MaxColumns: %d", GroupID, GridSpacing, MaxColumns))
end

function s_CSM_VATSA_Manager:ClearAppearanceCombinations()
  self:GetVATSystem():UTF_ClearAppearanceCombinations()
  _SP.Logger.Log("[VATSingleAvatar] ClearAppearanceCombinations")
end

function s_CSM_VATSA_Manager:DetectAndShowNearbyTestInstance(MaxDistance, MaxAngleDegrees)
  MaxDistance = MaxDistance or 500
  MaxAngleDegrees = MaxAngleDegrees or 30
  self:GetVATSystem():UTF_DetectAndShowNearbyTestInstance(MaxDistance, MaxAngleDegrees)
end

function s_CSM_VATSA_Manager:PrintPlatformInfo()
  self:GetVATSystem():UTF_PrintPlatformInfo()
end

function s_CSM_VATSA_Manager:SetForceMobilePlatform(bForce)
  if bForce == s_CSM_VATSA_Manager.ForceMobilePlatform then
    return
  end
  s_CSM_VATSA_Manager.ForceMobilePlatform = bForce
  self:GetVATSystem():ResetPlatform(bForce)
  _SP.CppEventCenter:UnRegisterCppEvent(self.AssetsPreparedID)
  self:ConstructSystem()
  _SP.Logger.Log(string.format("[VATSingleAvatar] SetForceMobilePlatform: %s", tostring(bForce)))
end

function s_CSM_VATSA_Manager:GetForceMobilePlatform()
  return s_CSM_VATSA_Manager.ForceMobilePlatform
end

return s_CSM_VATSA_Manager
