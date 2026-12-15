local s_BW_IntersectionSchedule_Manager = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_BW_IntersectionSchedule_Manager:OnConstruct(WaitingList)
  self.System = nil
  self.bIntersectionDisabledByWorldState = false
  self.OnEnterWorldStateHandle = _SP.WorldStateSystem:RegisterOnWorldStateEnter(self, self.OnEnterWorldState)
  self.OnLeaveWorldStateHandle = _SP.WorldStateSystem:RegisterOnWorldStateLeave(self, self.OnLeaveWorldState)
  self.AssetsPreparedID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnIntersectionScheduleAssetsPrepared, self, self.CPPCallBack_OnAssetsPrepared)
  local IntersectionConfigPath = _SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_IntersectionScheduleConfig, "IntersectionDAPath")
  if nil == IntersectionConfigPath or "" == IntersectionConfigPath then
    _SP.Logger.LogWarn("[IntersectionSchedule] OnConstruct \230\156\170\229\143\150\229\136\176\232\183\175\229\143\163\233\133\141\231\189\174\232\183\175\229\190\132 \232\161\168=C_IntersectionSchedule Key=IntersectionDAPath\239\188\140\232\183\175\229\143\163\232\176\131\229\186\166\228\184\141\228\188\154\229\144\175\229\138\168")
  end
  local System = self:GetSystem()
  if System then
    if WaitingList then
      self.WaitingListHandle = WaitingList:RegisterWaitingList("IntersectionSchedule_Manager")
    end
    if nil ~= IntersectionConfigPath and "" ~= IntersectionConfigPath then
      System:SetConfigPath(IntersectionConfigPath)
    end
    System:PrepareSystemAssets()
  else
    _SP.Logger.LogWarn("[IntersectionSchedule] OnConstruct \232\142\183\229\143\150 USPIntersectionSystem \229\164\177\232\180\165\239\188\140\232\183\175\229\143\163\232\176\131\229\186\166\228\184\141\228\188\154\229\144\175\229\138\168")
  end
end

function s_BW_IntersectionSchedule_Manager:GetSystem()
  if self.System == nil then
    self.System = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPIntersectionSystem.StaticClass())
  end
  return self.System
end

function s_BW_IntersectionSchedule_Manager:OnInitialize(WaitingList)
  self.InstanceSystem = self.ParentSubModule.MainModule:GetSubModule("InstanceSystemModule")
  if self.InstanceSystem then
    self.SystemNameIndex = UE.ESPLESystemType.IntersectionScheduleEditMode
  else
    _SP.Logger.LogWarn("[IntersectionSchedule] OnInitialize \232\142\183\229\143\150 InstanceSystemModule \229\164\177\232\180\165\239\188\140\232\183\175\229\143\163\230\181\129\233\128\129\228\186\139\228\187\182\228\184\141\228\188\154\232\167\166\229\143\145")
  end
  self:RegisterCallbacks()
  self:OnScaleLevelChanged()
  self:GMAddDebugPanel()
end

function s_BW_IntersectionSchedule_Manager:RegisterCallbacks()
  if self.OnScaleLevelChangedBindID == nil then
    self.OnScaleLevelChangedBindID = _SP.DynamicScaleSystem:RegisterCurrentScaleLevelChangedDelegate(self, self.OnScaleLevelChanged)
  end
  if self.InstanceSystem and nil == self.InstanceStateChangedEventID then
    self.InstanceStateChangedEventID = self.InstanceSystem:RegisterOnInstanceStateChangeEvent(self.SystemNameIndex, self, self.OnInstanceStateChanged)
  end
end

function s_BW_IntersectionSchedule_Manager:UnRegisterCallbacks()
  if self.OnScaleLevelChangedBindID then
    _SP.DynamicScaleSystem:UnRegisterCurrentScaleLevelChangedDelegate(self.OnScaleLevelChangedBindID)
    self.OnScaleLevelChangedBindID = nil
  end
  if self.InstanceSystem and self.InstanceStateChangedEventID then
    self.InstanceSystem:UnRegisterOnInstanceStateChangeEvent(self.SystemNameIndex, self.InstanceStateChangedEventID)
    self.InstanceStateChangedEventID = nil
  end
end

function s_BW_IntersectionSchedule_Manager:OnActive(WaitingList)
  self:RegisterCallbacks()
  self:OnScaleLevelChanged()
end

function s_BW_IntersectionSchedule_Manager:OnClear(WaitingList)
  self:UnRegisterCallbacks()
end

function s_BW_IntersectionSchedule_Manager:OnUnInitialize()
  self:UnRegisterCallbacks()
  if self.AssetsPreparedID then
    _SP.CppEventCenter:UnRegisterCppEvent(self.AssetsPreparedID)
    self.AssetsPreparedID = nil
  end
  if self.OnEnterWorldStateHandle then
    _SP.WorldStateSystem:UnRegisterOnWorldStateEnter(self.OnEnterWorldStateHandle)
    self.OnEnterWorldStateHandle = nil
  end
  if self.OnLeaveWorldStateHandle then
    _SP.WorldStateSystem:UnRegisterOnWorldStateLeave(self.OnLeaveWorldStateHandle)
    self.OnLeaveWorldStateHandle = nil
  end
  self.System = nil
end

function s_BW_IntersectionSchedule_Manager:OnEnterWorldState(fromState, toState)
  if toState.EWS == UE.EWorldState.EWS_PreFight then
    _SP.Logger.Log("[IntersectionSchedule] OnEnterWorldState: PreFight - DisableSystem")
    self:SetIntersectionSystemEnabled(false)
    self.bIntersectionDisabledByWorldState = true
  end
end

function s_BW_IntersectionSchedule_Manager:OnLeaveWorldState(fromState, toState)
  if self.bIntersectionDisabledByWorldState ~= true then
    return
  end
  local Manager = self
  local FromEWS = fromState and fromState.EWS
  local ToEWS = toState and toState.EWS
  
  local function callFunc()
    _SP.Logger.Log("[IntersectionSchedule] OnLeaveWorldState: EnableSystem")
    Manager:SetIntersectionSystemEnabled(true)
    Manager.bIntersectionDisabledByWorldState = false
  end
  
  if ToEWS == UE.EWorldState.EWS_Normal then
    callFunc()
  elseif FromEWS == UE.EWorldState.EWS_Fight and ToEWS ~= UE.EWorldState.EWS_PostFight and ToEWS ~= UE.EWorldState.EWS_UISystem then
    callFunc()
  elseif FromEWS == UE.EWorldState.EWS_PostFight then
    callFunc()
  elseif FromEWS == UE.EWorldState.EWS_Die then
    callFunc()
  end
end

function s_BW_IntersectionSchedule_Manager:SetIntersectionSystemEnabled(bEnable)
  local System = self:GetSystem()
  if System then
    System:SetSystemEnabled(bEnable)
  end
end

function s_BW_IntersectionSchedule_Manager:CPPCallBack_OnAssetsPrepared()
  if self.WaitingListHandle then
    self.WaitingListHandle:OnWaitingOver()
    self.WaitingListHandle = nil
  end
end

function s_BW_IntersectionSchedule_Manager:OnScaleLevelChanged()
end

function s_BW_IntersectionSchedule_Manager:OnInstanceStateChanged(InstanceState, SystemNameIndex, InstanceIDs)
  if SystemNameIndex ~= self.SystemNameIndex then
    return
  end
  local System = self:GetSystem()
  if not System or not InstanceIDs then
    _SP.Logger.LogWarn(string.format("[IntersectionSchedule] \230\181\129\233\128\129\228\186\139\228\187\182\230\151\160\230\179\149\229\164\132\231\144\134 System=%s \229\174\158\228\190\139\229\136\151\232\161\168=%s", tostring(nil ~= System), tostring(nil ~= InstanceIDs)))
    return
  end
  if InstanceState == UE.ESPLEInstancesState.Active then
    System:AddStreamedIntersections(InstanceIDs)
  elseif InstanceState == UE.ESPLEInstancesState.Deactive then
    System:RemoveStreamedIntersections(InstanceIDs)
  end
end

function s_BW_IntersectionSchedule_Manager:SubmitRequest(Request)
  local System = self:GetSystem()
  return nil ~= System and System:SubmitRequest(Request) or false
end

function s_BW_IntersectionSchedule_Manager:GrantRequest(SystemType, ParticipantID, IntersectionID)
  local System = self:GetSystem()
  return nil ~= System and System:GrantRequest(SystemType, ParticipantID, IntersectionID) or false
end

function s_BW_IntersectionSchedule_Manager:ReleaseRequest(SystemType, ParticipantID, IntersectionID)
  local System = self:GetSystem()
  return nil ~= System and System:ReleaseRequest(SystemType, ParticipantID, IntersectionID) or false
end

function s_BW_IntersectionSchedule_Manager:GMAddDebugPanel()
  local BoxContent_WorldDebug = {
    "ShowIntersectionWorldDebug",
    "HideIntersectionWorldDebug"
  }
  local ScrollBoxInfo_WorldDebug = {
    type = "scrollbox",
    orientation = "horizontal",
    content = BoxContent_WorldDebug
  }
  local InputData_Scale = {
    type = "input",
    hinttext = "input Intersection DrawDebugScale here",
    width = 500,
    value = "1"
  }
end

function s_BW_IntersectionSchedule_Manager:OnLogEnableChanged(bEnable)
  local System = self:GetSystem()
  if System then
    System:SetLogEnable(true == bEnable)
  end
end

function s_BW_IntersectionSchedule_Manager:ShowIntersectionWorldDebug()
  local System = self:GetSystem()
  if System then
    System:ShowWorldDebug()
    _SP.Logger.Log("[IntersectionSchedule] WorldDebug Enabled")
  end
end

function s_BW_IntersectionSchedule_Manager:HideIntersectionWorldDebug()
  local System = self:GetSystem()
  if System then
    System:HideWorldDebug()
    _SP.Logger.Log("[IntersectionSchedule] WorldDebug Disabled")
  end
end

function s_BW_IntersectionSchedule_Manager:SetIntersectionDrawDebugScale(Scale)
  local System = self:GetSystem()
  if System then
    System:SetDrawDebugScale(tonumber(Scale))
    _SP.Logger.LogFormat("[IntersectionSchedule] DrawDebugScale set to %s", tostring(Scale))
  end
end

return s_BW_IntersectionSchedule_Manager
