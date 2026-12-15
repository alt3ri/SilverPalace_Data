local s_CSM_AW_AirWallSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
s_CSM_AW_AirWallSystem.DisableSource = {SystemDisableModule = 1}

function s_CSM_AW_AirWallSystem:OnConstruct(WaitingList)
  _SP.Logger.Log(string.format("s_CSM_AW_AirWallSystem:OnConstruct"))
  self.GlobalDisableFlag = 0
  self.OnAirWallExitInnerBorderDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.SystemDataLoadedID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnAirWallSystemDataLoaded, self, self.CPPCallBack_OnAirWallSystemDataLoaded)
  self.EnterInnerBorderID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnAirWallEnterInnerBorder, self, self.CPPCallBack_OnAirWallEnterInnerBorder)
  self.ExitInnerBorderID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnAirWallExitInnerBorder, self, self.CPPCallBack_OnAirWallExitInnerBorder)
  self.InteractingOuterBorderID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnAirWallInteractingOuterBorder, self, self.CPPCallBack_OnInteractingOuterBorder)
  local AirWallSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPAirWallMananger.StaticClass())
  if nil == AirWallSystem then
    _SP.Logger.LogWarn(string.format("s_CSM_AW_AirWallSystem:OnConstruct AirWallSystem not found"))
    return
  end
  self.Timer_ShowPerfomance = _SP.DeclarationUtil.LuaTimerEvent()
  self.Timer_ShowPerfomance:Bind(self, self.ShowSoftPerfomance)
  self.AirWallInstancesList = {}
  self:InitDataTable()
  self.PendingHorizontalAirWallList = {}
  self.PendingCreateList = {}
  self.PendingDestroyList = {}
  self.IsInAirWallArea = false
  self.ShowedPPEffect = false
  AirWallSystem:InitAirWallSystemConfig(self.ParentSubModule.SubModuleConfig.AirWallSystemConfig)
  AirWallSystem:InitAirWallInstanceDataTable(self.ParentSubModule.SubModuleConfig.AirWallInstanceTable)
  self.WaitingListHandle = WaitingList:RegisterWaitingList("AirWallSystem")
end

function s_CSM_AW_AirWallSystem:OnInitialize(WaitingList)
  local AirWallSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPAirWallMananger.StaticClass())
  if nil == AirWallSystem then
    _SP.Logger.LogWarn(string.format("s_CSM_AW_AirWallSystem:OnInitialize AirWallSystem not found"))
    return
  end
  AirWallSystem:EnableSystem()
  self.PPCheckTime = AirWallSystem:GetPPCheckTime()
  self.PPBlendTime = AirWallSystem:GetPPBlendTime()
  self.VignetteIndex = AirWallSystem:GetVignetteIndex()
  self.ForceDuration = AirWallSystem:GetForceDuration()
  self.TotalCount = 0
  self.PreparCount = 0
  self:CreateAirWall()
  if self.TotalCount > 0 then
    self.WaitingListHandle = WaitingList:RegisterWaitingList("AirWallSystem")
  end
  self.SystemStateObserver = self:GetOtherSubModule("SystemStateObserver")
  if self.SystemStateObserver then
    self.AirWallEnableHandle = self.SystemStateObserver:RegisterOnFunctionalStateChanged(_SP.DataManager.DataEnumTypeConfig.GameFunctionalType.AirWall, self, self.OnAirwallEnableChanged)
  end
end

function s_CSM_AW_AirWallSystem:OnUnInitialize()
  _SP.Logger.Log(string.format("s_CSM_AW_AirWallSystem:OnUnInitialize"))
  for WorldID, _ in pairs(self.AirWallInstancesList) do
    self:DestroyAirWallByWorldID(WorldID)
  end
  self.PendingCreateList = {}
  self.PendingDestroyList = {}
  self.TotalCount = 0
  self.PreparCount = 0
  if self.WaitingListHandle then
    self.WaitingListHandle:OnWaitingOver()
    self.WaitingListHandle = nil
  end
  if self.SystemStateObserver and nil ~= self.AirWallEnableHandle then
    self.SystemStateObserver:UnRegisterOnFunctionalStateChanged(self.AirWallEnableHandle)
    self.AirWallEnableHandle = nil
  end
end

function s_CSM_AW_AirWallSystem:OnClear()
  self.IsInAirWallArea = false
  self.ShowedPPEffect = false
  if self.SystemDataLoadedID ~= nil then
    _SP.CppEventCenter:UnRegisterCppEvent(self.SystemDataLoadedID)
    self.SystemDataLoadedID = nil
  end
  if nil ~= self.EnterInnerBorderID then
    _SP.CppEventCenter:UnRegisterCppEvent(self.EnterInnerBorderID)
    self.EnterInnerBorderID = nil
  end
  if nil ~= self.ExitInnerBorderID then
    _SP.CppEventCenter:UnRegisterCppEvent(self.ExitInnerBorderID)
    self.ExitInnerBorderID = nil
  end
  if nil ~= self.InteractingOuterBorderID then
    _SP.CppEventCenter:UnRegisterCppEvent(self.InteractingOuterBorderID)
    self.InteractingOuterBorderID = nil
  end
  if nil ~= self.Timer_ShowPerfomance then
    self.Timer_ShowPerfomance:UnBind()
    self.Timer_ShowPerfomance:Reset()
    self.Timer_ShowPerfomance = nil
  end
  local AirWallSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPAirWallMananger.StaticClass())
  if nil == AirWallSystem then
    _SP.Logger.LogWarn(string.format("s_CSM_AW_AirWallSystem:OnClear AirWallSystem not found"))
    return
  end
  AirWallSystem:DisableSystem()
end

function s_CSM_AW_AirWallSystem:OnAirwallEnableChanged(bDisable)
  local DisableReason = self.DisableSource.SystemDisableModule
  if nil ~= DisableReason and bDisable then
    self:AddAirWallDisableFlag(DisableReason)
  else
    self:RemoveAirWallDisableFlag(DisableReason)
  end
end

function s_CSM_AW_AirWallSystem:AddAirWallDisableFlag(InFlag)
  if nil == InFlag or 0 == InFlag then
    return
  end
  local OldFlag = self.GlobalDisableFlag
  self.GlobalDisableFlag = self.GlobalDisableFlag | InFlag
  if 0 == OldFlag and 0 ~= self.GlobalDisableFlag then
    self:UpdateAirWallDiableState(true)
  end
end

function s_CSM_AW_AirWallSystem:RemoveAirWallDisableFlag(InFlag)
  if nil == InFlag or 0 == InFlag then
    return
  end
  local OldFlag = self.GlobalDisableFlag
  self.GlobalDisableFlag = self.GlobalDisableFlag & ~InFlag
  _SP.Logger.Log(string.format("s_CSM_AW_AirWallSystem:RemoveAirWallDisableFlag, Flag=%d, OldFlag=%d, NewFlag=%d", InFlag, OldFlag, self.GlobalDisableFlag))
  if 0 ~= OldFlag and 0 == self.GlobalDisableFlag then
    self:UpdateAirWallDiableState(false)
  end
end

function s_CSM_AW_AirWallSystem:UpdateAirWallDiableState(InValue)
  self.DisableState = InValue
  local AirWallSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPAirWallMananger.StaticClass())
  if nil == AirWallSystem then
    _SP.Logger.LogWarn(string.format("s_CSM_AW_AirWallSystem:UpdateAirWallDiableState AirWallSystem not found"))
    return
  end
  AirWallSystem:UpdateAirWallDiableState(InValue)
end

function s_CSM_AW_AirWallSystem:SetPerfomanceTime(InValue)
  self.PerfomanceTime = InValue
  if self.Timer_ShowPerfomance ~= nil then
    self.Timer_ShowPerfomance:Reset()
    self.Timer_ShowPerfomance:Start(false, self.PerfomanceTime)
  end
end

function s_CSM_AW_AirWallSystem:GetIsInAirWallArea()
  return self.IsInAirWallArea
end

function s_CSM_AW_AirWallSystem:CreateAirWall()
  local WorldRegion = self:GetOtherSubModule("WorldRegionModule")
  if not WorldRegion then
    return
  end
  local WorldID = WorldRegion:GetCurrentWorldID()
  self:CreateAirWallByWorldID(WorldID)
end

function s_CSM_AW_AirWallSystem:CreateAirWallByWorldID(WorldID)
  local AirWallList = self.AirWallInstancesList[WorldID]
  if nil == AirWallList then
    self.AirWallInstancesList[WorldID] = {}
  end
  for InstanceID, Value in pairs(self.AirWallInstanceTable) do
    if Value.WorldID and Value.WorldID == WorldID then
      self.TotalCount = self.TotalCount + 1
      self:TryCreateAirWallInstance(InstanceID, WorldID)
    end
  end
end

function s_CSM_AW_AirWallSystem:DestroyAirWallByWorldID(WorldID)
  local AirWallList = self.AirWallInstancesList[WorldID]
  if nil == AirWallList then
    return
  end
  for InstanceId, _ in pairs(AirWallList) do
    self:DestroyAirWallInstance(InstanceId, WorldID)
  end
  self.AirWallInstancesList[WorldID] = nil
end

function s_CSM_AW_AirWallSystem:OnCoreTick(DeltaTime)
  if self.Timer_ShowPerfomance ~= nil and self.Timer_ShowPerfomance:IsStart() then
    self.Timer_ShowPerfomance:TickEvent(DeltaTime)
  end
  if nil ~= self.PendingCreateList then
    for InstanceID, _ in pairs(self.PendingCreateList) do
      local value = self.PendingCreateList[InstanceID]
      if nil ~= value then
        self.PendingCreateList[InstanceID] = nil
        if nil == self.AirWallInstancesList[value][InstanceID] then
          self:CreateAirWallInstance(InstanceID, value)
        end
      else
        break
      end
    end
  end
  if nil ~= self.PendingDestroyList then
    for InstanceID, _ in pairs(self.PendingDestroyList) do
      local value = self.PendingDestroyList[InstanceID]
      if nil ~= value then
        self.PendingDestroyList[InstanceID] = nil
        self:DestroyAirWallInstance(InstanceID, value)
      else
        break
      end
    end
  end
end

function s_CSM_AW_AirWallSystem:InitDataTable()
  self.AirWallInstanceTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_AirWallInstance)
end

function s_CSM_AW_AirWallSystem:TryCreateAirWallInstance(AirWallInstanceID, WorldID)
  if self.PendingDestroyList[AirWallInstanceID] ~= nil then
    self.PendingDestroyList[AirWallInstanceID] = nil
  end
  self.PendingCreateList[AirWallInstanceID] = WorldID
end

function s_CSM_AW_AirWallSystem:TryDestroyAirWallInstance(AirWallInstanceID, WorldID)
  if self.PendingCreateList[AirWallInstanceID] ~= nil then
    self.PendingCreateList[AirWallInstanceID] = nil
  end
  self.PendingDestroyList[AirWallInstanceID] = WorldID
end

function s_CSM_AW_AirWallSystem:CreateAirWallInstance(AirWallInstanceID, WorldID)
  if self.AirWallInstanceTable[AirWallInstanceID] == nil then
    _SP.Logger.LogWarn(string.format("s_CSM_AW_AirWallSystem:CreateDOInstance, not found DOInstanceData, DOInstanceID=%d", AirWallInstanceID))
    return
  end
  local AirWallSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPAirWallMananger.StaticClass())
  if nil == AirWallSystem then
    _SP.Logger.LogWarn(string.format("s_CSM_AW_AirWallSystem:CreateAirWallInstance AirWallSystem not found"))
    return
  end
  if nil ~= self.AirWallInstancesList[WorldID][AirWallInstanceID] then
    _SP.Logger.LogWarn(string.format("s_CSM_AW_AirWallSystem:CreateAirWallInstance Repeat Create AirWall Instance=%d", AirWallInstanceID))
    return
  end
  local AirWallInstance = _SP.LuaClass_CustomConstruct(require(self.ParentSubModule.SubModuleConfig.AirWallInstanceLuaTablePath), "OnConstruct_Base").New(self.ParentSubModule, AirWallInstanceID, self.AirWallInstanceTable[AirWallInstanceID])
  self.AirWallInstancesList[WorldID][AirWallInstanceID] = AirWallInstance
end

function s_CSM_AW_AirWallSystem:ActiveAirWall(AirWallInstanceID, WorldID)
  if self.AirWallInstancesList[WorldID][AirWallInstanceID] == nil then
    return
  end
  self.AirWallInstancesList[WorldID][AirWallInstanceID]:Active()
end

function s_CSM_AW_AirWallSystem:DeactiveAirWall(AirWallInstanceID, WorldID)
  if self.AirWallInstancesList[WorldID][AirWallInstanceID] == nil then
    return
  end
  self.AirWallInstancesList[WorldID][AirWallInstanceID]:Deactive()
end

function s_CSM_AW_AirWallSystem:DestroyAirWallInstance(AirWallInstanceID, WorldID)
  local AirWallSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPAirWallMananger.StaticClass())
  if nil == AirWallSystem then
    _SP.Logger.LogWarn(string.format("s_CSM_AW_AirWallSystem:DestroyAirWallInstance AirWallSystem not found"))
    return
  end
  if nil == self.AirWallInstancesList[WorldID][AirWallInstanceID] then
    return
  end
  self.AirWallInstancesList[WorldID][AirWallInstanceID]:Destroy()
  self.AirWallInstancesList[WorldID][AirWallInstanceID] = nil
  AirWallSystem:DestroyAirWall(AirWallInstanceID)
end

function s_CSM_AW_AirWallSystem:OnInteractingObjectCreateOver(AirWallInteractingObjectID, AirWallType, AirWallInstanceID, LockState)
  local AirWallSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPAirWallMananger.StaticClass())
  if nil == AirWallSystem then
    _SP.Logger.LogWarn(string.format("s_CSM_AW_AirWallSystem:ActiveAirWall AirWallSystem not found"))
    return
  end
  AirWallSystem:OnInteractingObjectCreateOver(AirWallInteractingObjectID, AirWallType, AirWallInstanceID)
  self:TryClearWaitingList()
end

function s_CSM_AW_AirWallSystem:CPPCallBack_OnAirWallEnterInnerBorder()
  self.IsInAirWallArea = true
  self:SetPerfomanceTime(self.PPCheckTime)
end

function s_CSM_AW_AirWallSystem:CPPCallBack_OnAirWallExitInnerBorder()
  self.IsInAirWallArea = false
  self:SetPPEffect(false)
  self:OnAirWallExitInnerBorder()
  if self.Timer_ShowPerfomance ~= nil then
    self.Timer_ShowPerfomance:Reset()
  end
end

function s_CSM_AW_AirWallSystem:CPPCallBack_OnInteractingOuterBorder()
  if self.Timer_ShowPerfomance ~= nil then
    self.Timer_ShowPerfomance:Reset()
  end
  self:OnShowedPerfomance(true)
end

function s_CSM_AW_AirWallSystem:ShowSoftPerfomance()
  self:OnShowedPerfomance(false)
end

function s_CSM_AW_AirWallSystem:OnShowedPerfomance(ForceMove)
  local BottomPopupModule = self:GetOtherSubModule("BottomPopup")
  if BottomPopupModule then
    local Info = {
      TipType = BottomPopupModule.SubModuleConfig.BottomPopupType.MapBoundary,
      Data = {TipTextID = 1000012157}
    }
    BottomPopupModule:PushNewTip(Info)
  end
  self:SetPPEffect(true)
  if ForceMove then
    local AirWallSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPAirWallMananger.StaticClass())
    if nil == AirWallSystem then
      _SP.Logger.LogWarn(string.format("s_CSM_AW_AirWallSystem:OnShowedPerfomance AirWallSystem not found"))
      return
    end
    local Dir = AirWallSystem:GetForceMoveDir()
    local RoleManager = self:GetOtherSubModule("RoleManager")
    if nil ~= RoleManager then
      RoleManager:SetSimulateMove(Dir, self.ForceDuration)
    end
  end
end

function s_CSM_AW_AirWallSystem:SetPPEffect(Show)
  if not Show then
    self.ShowedPPEffect = false
    self.ParentSubModule:SetAirWallPostProcessByBlendTime(false)
    return
  end
  if self.ShowedPPEffect then
    return
  end
  self.ShowedPPEffect = true
  self.ParentSubModule:SetAirWallPostProcessByBlendTime(true, self.PPBlendTime, 0)
end

function s_CSM_AW_AirWallSystem:CPPCallBack_OnAirWallSystemDataLoaded()
  if self.WaitingListHandle then
    self.WaitingListHandle:OnWaitingOver()
    self.WaitingListHandle = nil
  end
end

function s_CSM_AW_AirWallSystem:TryClearWaitingList()
  self.PreparCount = self.PreparCount + 1
  if self.PreparCount == self.TotalCount and self.WaitingListHandle then
    self.WaitingListHandle:OnWaitingOver()
    self.WaitingListHandle = nil
  end
end

function s_CSM_AW_AirWallSystem:OnAirWallExitInnerBorder()
  self.OnAirWallExitInnerBorderDelegate:Broadcast()
end

function s_CSM_AW_AirWallSystem:RegisterOnAirWallExitInnerBorder(luaobject, callback, ...)
  return self.OnAirWallExitInnerBorderDelegate:Register(luaobject, callback, ...)
end

function s_CSM_AW_AirWallSystem:UnRegisterOnAirWallExitInnerBorder(BindID)
  self.OnAirWallExitInnerBorderDelegate:UnRegister(BindID)
end

function s_CSM_AW_AirWallSystem:DebugUpdateAirWall(WorldID, bLoad)
  if bLoad then
    self:CreateAirWallByWorldID(WorldID)
  else
    self:DestroyAirWallByWorldID(WorldID)
  end
end

return s_CSM_AW_AirWallSystem
