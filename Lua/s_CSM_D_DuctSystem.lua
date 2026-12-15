local s_CSM_D_DuctSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")
local ProtoCommMacroEnum = require("Global.GlobalSystem.NetWorkManager.ProtoCommMacroEnum")
local SPDuctActorType = UE.ESPDuctActorType
local INTERACT_RANGE_DUCT_CHECK_INTERVAL = 0.5
local METER_TO_UE_UNIT = 100

function s_CSM_D_DuctSystem:OnConstruct(WaitingList)
  _SP.Logger.Log(string.format("s_CSM_D_DuctSystem:OnConstruct"))
  self.ObjectPool = {}
  self.OnDuctStateChangeDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.SystemDataLoadedID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnDuctSystemDataLoaded, self, self.CPPCallBack_OnDuctSystemDataLoaded)
  self.DuctEnterEventID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnDuctEnter, self, self.OnDuctEnter)
  self.DuctExitEventID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnDuctExit, self, self.OnDuctExit)
  local DuctSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPDuctMananger.StaticClass())
  if nil == DuctSystem then
    _SP.Logger.LogWarn(string.format("s_CSM_D_DuctSystem:OnConstruct DuctSystem not found"))
    return
  end
  self.OnUnlockRspHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_RES_UNLOCKED_WIND_ROADS.cmd, self, self.Rsp_OnUnlockDuct)
  self.OnUnlockNtfHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_UNLOCK_WIND_ROAD_NTF.cmd, self, self.Ntf_OnUnlockDuct)
  self.OnUnlockByCostNtfHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_RES_UNLOCK_WIND_ROAD_BY_COST.cmd, self, self.Ntf_OnUnlockDuctByCost)
  self.DuctInstancesList = {}
  self.ShowOrHideInstanceList = {}
  self.ShowOrHideInstanceListSize = 0
  self.ShowOrHideInstanceIndex = 1
  self.ShowOrHideInstanceIDIndexMap = {}
  self.DuctInstanceDatasList = {}
  self.CurrentCostDuctID = nil
  self:InitDataTable()
  self.PendingCreateList = {}
  self.PendingDestroyList = {}
  self.UnlockedDuctList = {}
  self.InteractRangeDuctEventMap = {}
  self.InteractRangeDuctCheckGroupMap = {}
  self.InteractRangeDuctReportedMap = {}
  self.InteractRangeDuctConditionEventMap = {}
  self.InteractRangeDuctCheckTimer = 0
  self.FrameShowOrHideNum = 5
  self.FrameCreateNum = 5
  self.FrameDestroyNum = 5
  self.HideReasons = 0
  self.HorizontalDuctType = SPDuctActorType.Horizontal
  DuctSystem:InitDuctSystemConfig(self.ParentSubModule.SubModuleConfig.DuctSystemConfig)
  DuctSystem:InitDuctInstanceDataTable(self.ParentSubModule.SubModuleConfig.DuctInstanceTable)
  self.Timer_CreateInstance = _SP.DeclarationUtil.LuaTimerEvent()
  self.Timer_CreateInstance:Bind(self, self.OnCreateDuctInstance)
  self.WaitingListHandle = WaitingList:RegisterWaitingList("DuctSystem")
end

function s_CSM_D_DuctSystem:OnCreateDuctInstance()
  local VisibilityModule = self.ParentSubModule.MainModule:GetSubModule("VisibilityModule")
  if nil == VisibilityModule then
    return
  end
  local IsVisibility, CameraDistance
  local OperationCount = 0
  local x, y, z = 0, 0, 0
  local Radius = 0
  if 0 == self.HideReasons and nil ~= self.DuctInstancesList and self.FrameShowOrHideNum > 0 then
    local InstanceIDList = self.ShowOrHideInstanceList
    local InstanceCount = self.ShowOrHideInstanceListSize
    if InstanceCount > 0 then
      local StartIndex = self.ShowOrHideInstanceIndex
      if InstanceCount < StartIndex then
        StartIndex = 1
      end
      local LastValidIndex
      for Offset = 0, InstanceCount - 1 do
        local CurrentIndex = (StartIndex + Offset - 1) % InstanceCount + 1
        local InstanceID = InstanceIDList[CurrentIndex]
        local value = self.DuctInstancesList[InstanceID]
        if nil ~= value and value.InstanceData.DuctType ~= self.HorizontalDuctType then
          Radius = value.ActiveState and self.DeactiveRadius or self.LoadRadius
          x, y, z = self:GetLocationByInstanceID(InstanceID)
          IsVisibility, CameraDistance = VisibilityModule:CheckStaticObjectVisibility(InstanceID, self.SystemNameIndex, x, y, z, Radius)
          LastValidIndex = CurrentIndex
          if IsVisibility ~= value.ActiveState then
            OperationCount = OperationCount + 1
            if IsVisibility then
              self:ActiveDuct(InstanceID)
            else
              self:DeactiveDuct(InstanceID)
            end
            if OperationCount >= self.FrameShowOrHideNum then
              break
            end
          end
        end
      end
      if nil ~= LastValidIndex then
        self.ShowOrHideInstanceIndex = LastValidIndex + 1
      else
        self.ShowOrHideInstanceIndex = StartIndex + 1
      end
    end
  end
  OperationCount = 0
  x, y, z = 0, 0, 0
  if nil ~= self.PendingCreateList then
    for InstanceID, value in pairs(self.PendingCreateList) do
      if nil ~= value then
        x, y, z = self:GetLocationByInstanceID(InstanceID)
        IsVisibility, CameraDistance = VisibilityModule:CheckStaticObjectVisibility(InstanceID, self.SystemNameIndex, x, y, z, self.LoadRadius)
        if IsVisibility then
          if OperationCount < self.FrameCreateNum then
            OperationCount = OperationCount + 1
            self.PendingCreateList[InstanceID] = nil
            if nil == self.DuctInstancesList[InstanceID] then
              self:CreateDuctInstance(InstanceID)
            end
          else
            break
          end
        end
      end
    end
  end
end

function s_CSM_D_DuctSystem:OnInitializeNetworkData(WaitingList)
  if _SP.NetWork:IsNetMode() then
    self.WaitingListHandle_Initialize = WaitingList:RegisterWaitingList(self.ParentSubModule.SubModulePath .. tostring("DuctSystem"))
    self:RequestUnlockedDuctList()
  end
end

function s_CSM_D_DuctSystem:RequestUnlockedDuctList()
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_REQ_UNLOCKED_WIND_ROADS, {}, false)
end

function s_CSM_D_DuctSystem:RequestUnlockWindRoadByCost()
  if self.CurrentCostDuctID == nil then
    _SP.Logger.LogWarn(string.format("s_CSM_D_DuctSystem:RequestUnlockWindRoadByCost CurrentCostDuctID is nil"))
    return
  end
  local body = {
    wind_road_id = self.CurrentCostDuctID
  }
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_REQ_UNLOCK_WIND_ROAD_BY_COST, body, false)
end

function s_CSM_D_DuctSystem:OnInitialize()
  self.DynamicScaleChangeEventID = _SP.DynamicScaleSystem:RegisterCurrentScaleLevelChangedDelegate(self, self.OnDynamicScaleChange)
  self:OnDynamicScaleChange()
  self:CreateObjectPool()
  self.WorldRegionModule = self.ParentSubModule:GetOtherSubModule("WorldRegionModule")
  self.OnWorldStateEnterHandle = _SP.WorldStateSystem:RegisterOnWorldStateEnter(self, self.OnWorldStateEnter)
  self.OnWorldStateLeaveHandle = _SP.WorldStateSystem:RegisterOnWorldStateLeave(self, self.OnWorldStateLeave)
  local WorldEnemyEncounter = _SP.ModuleManager:GetSubModule("WorldEnemyEncounter")
  if nil ~= WorldEnemyEncounter then
    self.DelegateHandle_OnBattleStarted = WorldEnemyEncounter:RegisterOnWorldBattleStarted(self, self.OnBattleStarted)
    self.DelegateHandle_OnBattleFinished = WorldEnemyEncounter:RegisterOnWorldBattleFinished(self, self.OnBattleFinished)
  end
  self.PrepareDuctAsset = false
  local InstanceSystem = self.ParentSubModule.MainModule:GetSubModule("InstanceSystemModule")
  if nil ~= InstanceSystem then
    self.SystemNameIndex = UE.ESPLESystemType.DuctEditMode
    self.InstanceStateChangeBindID = InstanceSystem:RegisterOnInstanceStateChangeEvent(self.SystemNameIndex, self, self.OnInstanceStateChange)
  end
  local MapModule = self.ParentSubModule:GetOtherSubModule("MapSubModule")
  if MapModule and self.SystemNameIndex then
    self.MapSetTagBindID = MapModule:RegisterSystemSetTagNotify(self.SystemNameIndex, self, self.OnSetMapTagNotify)
    self.MapRemoveTagBindID = MapModule:RegisterSystemRemoveTagNotify(self.SystemNameIndex, self, self.OnRemoveMapTagNotify)
  end
  local NavigationModule = self.ParentSubModule:GetOtherSubModule("NavigationSubModule")
  if NavigationModule then
    NavigationModule:RegisterSetNavPointDelegate(_SP.DataManager.DataEnumTypeConfig.NavObjectType.Duct, self, self.OnSetNavPoint)
  end
  self.DuctUnlockUI = self.ParentSubModule:GetOtherSubModule("DuctUnlockUI")
  if self.DuctUnlockUI then
    self.OnUnlockPanelCloseID = self.DuctUnlockUI:RegisterOnUnlockPanelClose(self, self.OnUnlockPanelClose)
  end
  local DuctSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPDuctMananger.StaticClass())
  if nil == DuctSystem then
    _SP.Logger.LogWarn(string.format("s_CSM_D_DuctSystem:OnInitialize DuctSystem not found"))
    return
  end
  DuctSystem:EnableSystem()
  self:InitInteractRangeDuctEvents()
end

function s_CSM_D_DuctSystem:OnUnlockPanelClose()
  if not self.CurrentCostDuctID then
    return
  end
  local instanceid = self.CurrentCostDuctID
  local instance = self.DuctInstancesList[instanceid]
  if instance then
    instance:BroadcastInteractingObjectMessage(self.ParentSubModule.SubModuleConfig.DuctUseCostCloseUIMessage)
  end
  self.CurrentCostDuctID = nil
end

function s_CSM_D_DuctSystem:OnUnInitialize()
  _SP.Logger.Log(string.format("s_CSM_D_DuctSystem:OnUnInitialize"))
  if self.DuctEnterEventID ~= nil then
    _SP.CppEventCenter:UnRegisterCppEvent(self.DuctEnterEventID)
    self.DuctEnterEventID = nil
  end
  if nil ~= self.DuctExitEventID then
    _SP.CppEventCenter:UnRegisterCppEvent(self.DuctExitEventID)
    self.DuctExitEventID = nil
  end
  if nil ~= self.DelegateHandle_OnBattleStarted then
    local WorldEnemyEncounter = _SP.ModuleManager:GetSubModule("WorldEnemyEncounter")
    if nil ~= WorldEnemyEncounter then
      WorldEnemyEncounter:UnRegisterOnWorldBattleStarted(self.DelegateHandle_OnBattleStarted)
      WorldEnemyEncounter:UnRegisterOnWorldBattleFinished(self.DelegateHandle_OnBattleFinished)
    end
  end
  self.DelegateHandle_OnBattleStarted = nil
  self.DelegateHandle_OnBattleFinished = nil
  if nil ~= self.OnWorldStateEnterHandle then
    _SP.WorldStateSystem:UnRegisterOnWorldStateEnter(self.OnWorldStateEnterHandle)
    _SP.WorldStateSystem:UnRegisterOnWorldStateLeave(self.OnWorldStateLeaveHandle)
  end
  self.OnWorldStateEnterHandle = nil
  self.OnWorldStateLeaveHandle = nil
  local GlobalEventModule = self.ParentSubModule:GetOtherSubModule("GlobalEvent")
  if nil ~= GlobalEventModule and nil ~= self.InteractRangeDuctUnlockConditionChangeHandle then
    GlobalEventModule:UnregisterUnlockConditionChange(self.InteractRangeDuctUnlockConditionChangeHandle)
    self.InteractRangeDuctUnlockConditionChangeHandle = nil
  end
  self.WorldRegionModule = nil
  local MapModule = self.ParentSubModule:GetOtherSubModule("MapSubModule")
  if MapModule then
    if self.MapSetTagBindID then
      MapModule:UnRegisterSystemSetTagNotify(self.SystemNameIndex, self.MapSetTagBindID)
      self.MapSetTagBindID = nil
    end
    if self.MapRemoveTagBindID then
      MapModule:UnRegisterSystemRemoveTagNotify(self.SystemNameIndex, self.MapRemoveTagBindID)
      self.MapRemoveTagBindID = nil
    end
  end
  local NavigationModule = self.ParentSubModule:GetOtherSubModule("NavigationSubModule")
  if NavigationModule then
    NavigationModule:UnRegisterSetNavPointDelegate(_SP.DataManager.DataEnumTypeConfig.NavObjectType.Duct)
  end
  if self.DuctUnlockUI and self.OnUnlockPanelCloseID then
    self.DuctUnlockUI:UnregisterOnUnlockPanelClose(self.OnUnlockPanelCloseID)
    self.OnUnlockPanelCloseID = nil
  end
  if self.ReconnectingHandle then
    _SP.NetWork:UnRegisterNetHandler(self.ReconnectingHandle)
    self.ReconnectingHandle = nil
  end
  if nil ~= self.NetOnEstablish then
    _SP.NetWork:UnRegisterNetHandler(self.NetOnEstablish)
    self.NetOnEstablish = nil
  end
  local InstanceSystem = self.ParentSubModule.MainModule:GetSubModule("InstanceSystemModule")
  if nil ~= InstanceSystem and nil ~= self.InstanceStateChangeBindID then
    InstanceSystem:UnRegisterOnInstanceStateChangeEvent(self.SystemNameIndex, self.InstanceStateChangeBindID)
    self.InstanceStateChangeBindID = nil
  end
  if nil ~= self.DuctInstancesList then
    self.ShowOrHideInstanceList = {}
    self.ShowOrHideInstanceListSize = 0
    self.ShowOrHideInstanceIndex = 1
    self.ShowOrHideInstanceIDIndexMap = {}
    for InstanceId, _ in pairs(self.DuctInstancesList) do
      self:DestroyDuctInstance(InstanceId)
    end
    self.DuctInstancesList = nil
  end
  self.DuctInstanceDatasList = {}
  self.UnlockedDuctList = {}
  self.InteractRangeDuctEventMap = {}
  self.InteractRangeDuctCheckGroupMap = {}
  self.InteractRangeDuctReportedMap = {}
  self.InteractRangeDuctConditionEventMap = {}
  self.InteractRangeDuctCheckTimer = 0
  self.ShowOrHideInstanceList = {}
  self.ShowOrHideInstanceListSize = 0
  self.ShowOrHideInstanceIndex = 1
  self.ShowOrHideInstanceIDIndexMap = {}
  self.PendingCreateList = {}
  self.PendingDestroyList = {}
  self.PrepareDuctAsset = false
  self.CurrentCostDuctID = nil
  if nil ~= self.Timer_CreateInstance then
    self.Timer_CreateInstance:UnBind()
    self.Timer_CreateInstance:Reset()
    self.Timer_CreateInstance = nil
  end
  if nil ~= self.DynamicScaleChangeEventID then
    _SP.DynamicScaleSystem:UnRegisterCurrentScaleLevelChangedDelegate(self.DynamicScaleChangeEventID)
    self.DynamicScaleChangeEventID = nil
  end
end

function s_CSM_D_DuctSystem:OnClear()
  self.OnDuctStateChangeDelegate = nil
  self.DuctInfoTable = nil
  self.DuctInstanceTable = nil
  self.DuctStateConfigTable = nil
  self.FunctionalNPCInfoTable = nil
  self.HideReasons = 0
  self.ObjectPool = {}
  self.DuctUnlockUI = nil
  if self.OnUnlockRspHandle then
    _SP.NetWork:UnRegisterNetHandler(self.OnUnlockRspHandle)
    self.OnUnlockRspHandle = nil
  end
  if self.OnUnlockNtfHandle then
    _SP.NetWork:UnRegisterNetHandler(self.OnUnlockNtfHandle)
    self.OnUnlockNtfHandle = nil
  end
  if self.OnUnlockByCostNtfHandle then
    _SP.NetWork:UnRegisterNetHandler(self.OnUnlockByCostNtfHandle)
    self.OnUnlockByCostNtfHandle = nil
  end
  _SP.CppEventCenter:UnRegisterCppEvent(self.SystemDataLoadedID)
  self.SystemDataLoadedID = nil
  local DuctSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPDuctMananger.StaticClass())
  if nil == DuctSystem then
    _SP.Logger.LogWarn(string.format("s_CSM_D_DuctSystem:OnClear DuctSystem not found"))
    return
  end
  DuctSystem:DisableSystem()
end

function s_CSM_D_DuctSystem:Rsp_OnUnlockDuct(Msg)
  _SP.Logger.Log("s_CSM_D_DuctSystem:Rsp_OnUnlockDuct")
  self.WaittingUnLockID = 0
  if self.WaitingListHandle_Initialize ~= nil then
    self.WaitingListHandle_Initialize:OnWaitingOver()
    self.WaitingListHandle_Initialize = nil
  end
  if nil == Msg then
    _SP.Logger.LogWarn(string.format("s_CSM_D_DuctSystem:Rsp_OnUnlockDuct, Resp is nil"))
    return
  end
  if 0 == Msg.result then
    local RealUnlockList = self:RefreshUnlockDucts(Msg.wind_roads)
    for _, v in pairs(RealUnlockList) do
      self.OnDuctStateChangeDelegate:Broadcast(v, _SP.DataManager.DataEnumTypeConfig.DuctState.Unlocked)
    end
  else
    _SP.Logger.LogError(string.format("s_CSM_D_DuctSystem:Rsp_OnUnlockDuct Failed, ErrorCode: %s", _SP.NetWork:GetErrorMessage(Msg.result)))
  end
end

function s_CSM_D_DuctSystem:Ntf_OnUnlockDuct(Msg)
  _SP.Logger.Log("s_CSM_D_DuctSystem:Ntf_OnUnlockDuct")
  if nil == Msg then
    _SP.Logger.LogWarn(string.format("s_CSM_D_DuctSystem:Ntf_OnUnlockDuct, Resp is nil"))
    return
  end
  if Msg.wind_road_data then
    local RealUnlockList = self:RefreshUnlockDucts(Msg)
    for _, v in pairs(RealUnlockList) do
      self.OnDuctStateChangeDelegate:Broadcast(v, _SP.DataManager.DataEnumTypeConfig.DuctState.Unlocked)
      self:_PushDuctUnlockTip(tonumber(v))
      if self.CurrentCostDuctID == v then
        self.CurrentCostDuctID = nil
        local instance = self.DuctInstancesList[v]
        if instance then
          instance:BroadcastInteractingObjectMessage(self.ParentSubModule.SubModuleConfig.DuctUseCostUnlockMessage)
        end
      end
    end
  end
end

function s_CSM_D_DuctSystem:Ntf_OnUnlockDuctByCost(Msg)
  _SP.Logger.Log("s_CSM_D_DuctSystem:Ntf_OnUnlockDuctByCost")
  if nil == Msg then
    _SP.Logger.LogWarn(string.format("s_CSM_D_DuctSystem:Ntf_OnUnlockDuctByCost, Resp is nil"))
    return
  end
  if Msg.result ~= ProtoCommMacroEnum.EnmTextCode.ENM_TEXT_OK then
    _SP.Logger.LogWarn(string.format("s_CSM_D_DuctSystem:Ntf_OnUnlockDuctByCost Failed, ErrorCode: %s", _SP.NetWork:GetErrorMessage(Msg.result)))
  end
end

function s_CSM_D_DuctSystem:RefreshUnlockDucts(UnlockList)
  _SP.Logger.Log("s_CSM_D_DuctSystem:RefreshUnlockDucts")
  local RealUnlockList = {}
  local intanceid
  for _, wind_road in pairs(UnlockList) do
    for _, v in pairs(wind_road.wind_road_id) do
      intanceid = v
      if self:CheckUnlockDuctByID(intanceid) then
        RealUnlockList[#RealUnlockList + 1] = intanceid
      end
    end
  end
  return RealUnlockList
end

function s_CSM_D_DuctSystem:_PushDuctUnlockTip(DuctID)
  local ductCfg = self.DuctInstanceTable and self.DuctInstanceTable[DuctID]
  if nil == ductCfg then
    return
  end
  local BottomPopupModule = self.ParentSubModule:GetOtherSubModule("BottomPopup")
  if nil == BottomPopupModule then
    return
  end
  local Info = {
    TipType = BottomPopupModule.SubModuleConfig.BottomPopupType.Duct,
    Data = {
      DuctID = DuctID,
      SubregionID = ductCfg.SubRegionID
    }
  }
  BottomPopupModule:PushNewTip(Info)
end

function s_CSM_D_DuctSystem:CheckUnlockDuctByID(DuctID)
  local Result = false
  if not self.UnlockedDuctList[DuctID] then
    local data = self.DuctInstanceTable[DuctID]
    if data then
      Result = true
      self.UnlockedDuctList[DuctID] = true
      local instance = self.DuctInstancesList[DuctID]
      if instance then
        instance:CheckDuctState(true)
      end
    else
      _SP.Logger.LogWarn("s_CSM_D_DuctSystem:CheckUnlockDuctByID, Duct with ID " .. DuctID .. " not found in DuctInstanceTable")
    end
  end
  return Result
end

function s_CSM_D_DuctSystem:ParseInteractRangeDuctArgs(Event)
  if nil == Event or nil == Event.Args then
    return nil
  end
  local DuctTypeStr = Event.Args[1]
  local Distance = tonumber(Event.Args[2])
  if nil == DuctTypeStr or nil == Distance then
    return nil
  end
  local DuctTypeMap = {}
  for DuctType in string.gmatch(DuctTypeStr, "[^,]+") do
    local NumDuctType = tonumber(DuctType)
    if nil ~= NumDuctType then
      DuctTypeMap[NumDuctType] = true
    end
  end
  if nil == next(DuctTypeMap) then
    return nil
  end
  return DuctTypeMap, Distance * METER_TO_UE_UNIT
end

function s_CSM_D_DuctSystem:InitInteractRangeDuctEvents()
  local GlobalEventModule = self.ParentSubModule:GetOtherSubModule("GlobalEvent")
  if nil ~= GlobalEventModule then
    self.InteractRangeDuctUnlockConditionChangeHandle = GlobalEventModule:RegisterUnlockConditionChange(self, self.OnInteractRangeDuctUnlockConditionChange)
  end
  self:RefreshInteractRangeDuctEvents()
end

function s_CSM_D_DuctSystem:RefreshInteractRangeDuctEvents()
  self.InteractRangeDuctEventMap = {}
  self.InteractRangeDuctCheckGroupMap = {}
  self.InteractRangeDuctConditionEventMap = {}
  local GlobalEventModule = self.ParentSubModule:GetOtherSubModule("GlobalEvent")
  if nil == GlobalEventModule then
    return
  end
  local SubType = _SP.DataManager.DataEnumTypeConfig.GlobalEventSub.GES_InteractRangeDuct
  local EventList = GlobalEventModule:GetClientEventByType(SubType)
  local PendingEventIDMap = {}
  for _, Event in pairs(EventList or {}) do
    if nil == Event.UnlockConditionID or not GlobalEventModule:IsUnlockConditionReached(Event.UnlockConditionID) then
      PendingEventIDMap[Event.ID] = true
      local DuctTypeMap, Distance = self:ParseInteractRangeDuctArgs(Event)
      if nil ~= DuctTypeMap and nil ~= Distance then
        self.InteractRangeDuctEventMap[Event.ID] = Event
        if nil ~= Event.UnlockConditionID then
          if nil == self.InteractRangeDuctConditionEventMap[Event.UnlockConditionID] then
            self.InteractRangeDuctConditionEventMap[Event.UnlockConditionID] = {}
          end
          self.InteractRangeDuctConditionEventMap[Event.UnlockConditionID][Event.ID] = true
        end
        local GroupKey = tostring(Event.Args[1]) .. "#" .. tostring(Distance)
        local Group = self.InteractRangeDuctCheckGroupMap[GroupKey]
        if nil == Group then
          Group = {
            DuctTypeMap = DuctTypeMap,
            Distance = Distance,
            EventIDMap = {}
          }
          self.InteractRangeDuctCheckGroupMap[GroupKey] = Group
        end
        Group.EventIDMap[Event.ID] = true
      end
    end
  end
  for EventID, _ in pairs(self.InteractRangeDuctReportedMap or {}) do
    if nil == PendingEventIDMap[EventID] then
      self.InteractRangeDuctReportedMap[EventID] = nil
    end
  end
end

function s_CSM_D_DuctSystem:OnInteractRangeDuctUnlockConditionChange(UnlockConditionID, bReached)
  if not bReached or self.InteractRangeDuctConditionEventMap[UnlockConditionID] == nil then
    return
  end
  self:RefreshInteractRangeDuctEvents()
end

function s_CSM_D_DuctSystem:CheckInteractRangeDuctEvents(DeltaTime)
  if next(self.InteractRangeDuctCheckGroupMap or {}) == nil then
    return
  end
  self.InteractRangeDuctCheckTimer = (self.InteractRangeDuctCheckTimer or 0) + DeltaTime
  if self.InteractRangeDuctCheckTimer < INTERACT_RANGE_DUCT_CHECK_INTERVAL then
    return
  end
  self.InteractRangeDuctCheckTimer = 0
  for _, DuctInstance in pairs(self.DuctInstancesList or {}) do
    if nil ~= DuctInstance and DuctInstance.LockState == false and nil ~= DuctInstance.InteractingObjectHandle then
      local DuctType = DuctInstance.InstanceData and DuctInstance.InstanceData.DuctType or nil
      if nil ~= DuctType then
        for _, Group in pairs(self.InteractRangeDuctCheckGroupMap) do
          local DistanceToPlayer = DuctInstance.InteractingObjectHandle:GetDistanceToPlayer()
          if Group.DuctTypeMap[DuctType] and -1 ~= DistanceToPlayer and DistanceToPlayer <= Group.Distance then
            self:ReportInteractRangeDuctEvents(Group)
          end
        end
      end
    end
  end
end

function s_CSM_D_DuctSystem:ReportInteractRangeDuctEvents(Group)
  for EventID, _ in pairs(Group.EventIDMap or {}) do
    if not self.InteractRangeDuctReportedMap[EventID] then
      local Event = self.InteractRangeDuctEventMap[EventID]
      if nil ~= Event then
        _SP.ReporterUtil:ReportEvent(Event.SubType, {
          tostring(Event.ID)
        })
        self.InteractRangeDuctReportedMap[EventID] = true
        self:RemoveInteractRangeDuctEvent(EventID)
      end
    end
  end
end

function s_CSM_D_DuctSystem:RemoveInteractRangeDuctEvent(EventID)
  local Event = self.InteractRangeDuctEventMap[EventID]
  if nil == Event then
    return
  end
  self.InteractRangeDuctEventMap[EventID] = nil
  if nil ~= Event.UnlockConditionID and nil ~= self.InteractRangeDuctConditionEventMap[Event.UnlockConditionID] then
    self.InteractRangeDuctConditionEventMap[Event.UnlockConditionID][EventID] = nil
    if nil == next(self.InteractRangeDuctConditionEventMap[Event.UnlockConditionID]) then
      self.InteractRangeDuctConditionEventMap[Event.UnlockConditionID] = nil
    end
  end
  for GroupKey, Group in pairs(self.InteractRangeDuctCheckGroupMap or {}) do
    if Group.EventIDMap[EventID] then
      Group.EventIDMap[EventID] = nil
      if nil == next(Group.EventIDMap) then
        self.InteractRangeDuctCheckGroupMap[GroupKey] = nil
      end
    end
  end
end

function s_CSM_D_DuctSystem:SetGlobalPause(bIsPause)
  self.bGlobalPaused = bIsPause
  local DuctSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPDuctMananger.StaticClass())
  if nil ~= DuctSystem then
    DuctSystem:SetTickEnabled(not bIsPause)
  end
end

function s_CSM_D_DuctSystem:OnCoreTick(DeltaTime)
  if self.bGlobalPaused then
    return
  end
  if self.Timer_CreateInstance ~= nil and self.Timer_CreateInstance:IsStart() then
    self.Timer_CreateInstance:TickEvent(DeltaTime)
  end
  self:CheckInteractRangeDuctEvents(DeltaTime)
  local OperationCount = 0
  if nil ~= self.PendingDestroyList then
    for InstanceID, _ in pairs(self.PendingDestroyList) do
      local value = self.PendingDestroyList[InstanceID]
      if nil ~= value and OperationCount < self.FrameDestroyNum then
        OperationCount = OperationCount + 1
        self.PendingDestroyList[InstanceID] = nil
        self:DestroyDuctInstance(InstanceID)
      else
        break
      end
    end
  end
end

function s_CSM_D_DuctSystem:InitDuctInfoID()
end

function s_CSM_D_DuctSystem:CreateObjectPool()
  for i = 1, self.ParentSubModule.SubModuleConfig.ObjectPoolSize do
    local Object = _SP.MakeClass(self.ParentSubModule.SubModuleConfig.DuctInstanceLuaTablePath).New()
    table.insert(self.ObjectPool, Object)
  end
end

function s_CSM_D_DuctSystem:GetLuaObjectFromPool()
  if #self.ObjectPool > 0 then
    return table.remove(self.ObjectPool)
  else
    return _SP.MakeClass(self.ParentSubModule.SubModuleConfig.DuctInstanceLuaTablePath).New()
  end
end

function s_CSM_D_DuctSystem:ReturnLuaObjectToPool(Object)
  table.insert(self.ObjectPool, 1, Object)
end

function s_CSM_D_DuctSystem:InitDataTable()
  self.DuctInstanceTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_DuctInstanceObject)
  self.DuctStateConfigTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_DuctStateConfigTable)
  self.DuctInfoTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_DuctInfoTable)
  self.FunctionalNPCInfoTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_FunctionalNPCInfo)
end

function s_CSM_D_DuctSystem:OnBattleStarted(BattleType)
  self:ConfirmBattleStarted()
end

function s_CSM_D_DuctSystem:OnBattleFinished(BattleType, BattleResult)
  self:ConfirmBattleFinished()
end

function s_CSM_D_DuctSystem:UpdateHideReasons(Bit, bHide)
  local HideReasonsCache = self.HideReasons
  if bHide then
    self.HideReasons = self.HideReasons | Bit
  else
    self.HideReasons = self.HideReasons & ~Bit
  end
  self:UpdateDuctStateByHideReasons(HideReasonsCache)
end

function s_CSM_D_DuctSystem:ConfirmBattleStarted()
  self:UpdateHideReasons(self.ParentSubModule.SubModuleConfig.DuctHideReason.ByFight, true)
end

function s_CSM_D_DuctSystem:ConfirmBattleFinished()
  self:UpdateHideReasons(self.ParentSubModule.SubModuleConfig.DuctHideReason.ByFight, false)
end

function s_CSM_D_DuctSystem:OnWorldStateEnter(FromWorldState, ToWorldState)
  if ToWorldState.EWS == UE.EWorldState.EWS_Dialogue then
    self:UpdateHideReasons(self.ParentSubModule.SubModuleConfig.DuctHideReason.ByScenario, true)
  end
end

function s_CSM_D_DuctSystem:OnWorldStateLeave(FromWorldState, ToWorldState)
  if FromWorldState.EWS == UE.EWorldState.EWS_Dialogue then
    self:UpdateHideReasons(self.ParentSubModule.SubModuleConfig.DuctHideReason.ByScenario, false)
  end
end

function s_CSM_D_DuctSystem:UpdateDuctStateByHideReasons(InHideReasonsCache)
  local bShouldHideCache = 0 ~= InHideReasonsCache
  local bShouldHide = 0 ~= self.HideReasons
  if bShouldHideCache ~= bShouldHide and self.DuctInstancesList ~= nil then
    for InstanceId, DuctInstance in pairs(self.DuctInstancesList) do
      if nil ~= DuctInstance then
        if bShouldHide then
          DuctInstance:Deactive()
        else
          DuctInstance:Active()
        end
      end
    end
  end
end

function s_CSM_D_DuctSystem:ClearPendingFlag(DOInstanceID, bClearCreateList, bClearDestroyList)
  if bClearDestroyList and self.PendingDestroyList[DOInstanceID] ~= nil then
    self.PendingDestroyList[DOInstanceID] = nil
  end
  if bClearCreateList and nil ~= self.PendingCreateList[DOInstanceID] then
    self.PendingCreateList[DOInstanceID] = nil
  end
end

function s_CSM_D_DuctSystem:TryCreateDuctInstance(DuctInstanceID)
  if self.PendingDestroyList[DuctInstanceID] ~= nil then
    self.PendingDestroyList[DuctInstanceID] = nil
  end
  if nil == self.DuctInstanceDatasList[DuctInstanceID] and nil ~= self.DuctInstanceTable[DuctInstanceID] then
    self.DuctInstanceDatasList[DuctInstanceID] = self.DuctInstanceTable[DuctInstanceID]
  end
  self.PendingCreateList[DuctInstanceID] = true
end

function s_CSM_D_DuctSystem:TryDestroyDuctInstance(DuctInstanceID)
  if self.PendingCreateList[DuctInstanceID] ~= nil then
    self.PendingCreateList[DuctInstanceID] = nil
  end
  self.PendingDestroyList[DuctInstanceID] = true
end

function s_CSM_D_DuctSystem:CreateDuctInstance(DuctInstanceID)
  if self.DuctInstanceTable[DuctInstanceID] == nil then
    _SP.Logger.LogWarn(string.format("s_CSM_D_DuctSystem:CreateDOInstance, not found DOInstanceData, DOInstanceID=%d", DuctInstanceID))
    return
  end
  if nil == self.DuctInstanceDatasList[DuctInstanceID] and self.DuctInstanceTable[DuctInstanceID] ~= nil then
    self.DuctInstanceDatasList[DuctInstanceID] = self.DuctInstanceTable[DuctInstanceID]
  end
  local DuctSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPDuctMananger.StaticClass())
  if nil == DuctSystem then
    _SP.Logger.LogWarn(string.format("s_CSM_D_DuctSystem:CreateDuctInstance DuctSystem not found"))
    return
  end
  if nil ~= self.DuctInstancesList[DuctInstanceID] then
    _SP.Logger.LogWarn(string.format("s_CSM_D_DuctSystem:CreateDuctInstance Repeat Create Duct Instance=%d", DuctInstanceID))
    return
  end
  self:ClearPendingFlag(DuctInstanceID, true, false)
  local DuctInstance = self:GetLuaObjectFromPool()
  DuctInstance:Init(self.ParentSubModule, DuctInstanceID, self.DuctInstanceTable[DuctInstanceID])
  self.DuctInstancesList[DuctInstanceID] = DuctInstance
  self.ShowOrHideInstanceListSize = self.ShowOrHideInstanceListSize + 1
  self.ShowOrHideInstanceList[self.ShowOrHideInstanceListSize] = DuctInstanceID
  self.ShowOrHideInstanceIDIndexMap[DuctInstanceID] = self.ShowOrHideInstanceListSize
end

function s_CSM_D_DuctSystem:ActiveDuct(DuctInstanceID)
  if self.DuctInstancesList[DuctInstanceID] == nil then
    return
  end
  self.DuctInstancesList[DuctInstanceID]:Active()
end

function s_CSM_D_DuctSystem:DeactiveDuct(DuctInstanceID)
  if self.DuctInstancesList[DuctInstanceID] == nil then
    return
  end
  self.DuctInstancesList[DuctInstanceID]:Deactive()
end

function s_CSM_D_DuctSystem:DestroyDuctInstance(DuctInstanceID)
  local DuctSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPDuctMananger.StaticClass())
  if nil == DuctSystem then
    _SP.Logger.LogWarn(string.format("s_CSM_D_DuctSystem:DestroyDuctInstance DuctSystem not found"))
    return
  end
  if nil == self.DuctInstancesList[DuctInstanceID] then
    return
  end
  self:ClearPendingFlag(DuctInstanceID, false, true)
  self.DuctInstancesList[DuctInstanceID]:Reset()
  self:ReturnLuaObjectToPool(self.DuctInstancesList[DuctInstanceID])
  self.DuctInstancesList[DuctInstanceID] = nil
  local InstanceIndex = self.ShowOrHideInstanceIDIndexMap[DuctInstanceID]
  if nil ~= InstanceIndex then
    local LastIndex = self.ShowOrHideInstanceListSize
    local LastInstanceID = self.ShowOrHideInstanceList[LastIndex]
    if InstanceIndex ~= LastIndex then
      self.ShowOrHideInstanceList[InstanceIndex] = LastInstanceID
      self.ShowOrHideInstanceIDIndexMap[LastInstanceID] = InstanceIndex
    end
    self.ShowOrHideInstanceList[LastIndex] = nil
    self.ShowOrHideInstanceListSize = LastIndex - 1
    self.ShowOrHideInstanceIDIndexMap[DuctInstanceID] = nil
    if InstanceIndex < self.ShowOrHideInstanceIndex then
      self.ShowOrHideInstanceIndex = self.ShowOrHideInstanceIndex - 1
    end
    if self.ShowOrHideInstanceIndex > self.ShowOrHideInstanceListSize then
      self.ShowOrHideInstanceIndex = 1
    end
  end
  DuctSystem:DestroyDuct(DuctInstanceID)
end

function s_CSM_D_DuctSystem:UnlockDuct(DuctInstanceID)
  local DuctSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPDuctMananger.StaticClass())
  if nil == DuctSystem then
    _SP.Logger.LogWarn(string.format("s_CSM_D_DuctSystem:ActiveDuct DuctSystem not found"))
    return
  end
  DuctSystem:UnlockDuct(DuctInstanceID)
end

function s_CSM_D_DuctSystem:OnInteractingObjectCreateOver(DuctInteractingObjectID, DuctType, DuctInstanceID, LockState)
  local DuctSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPDuctMananger.StaticClass())
  if nil == DuctSystem then
    _SP.Logger.LogWarn(string.format("s_CSM_D_DuctSystem:ActiveDuct DuctSystem not found"))
    return
  end
  DuctSystem:OnInteractingObjectCreateOver(DuctInteractingObjectID, DuctType, DuctInstanceID)
  if not LockState then
    self:UnlockDuct(DuctInstanceID)
  end
end

function s_CSM_D_DuctSystem:OnInstanceStateChange(InstanceState, SystemNameIndex, InstanceIDs)
  local SwitchState = UE.ESPLEInstancesState
  if SystemNameIndex ~= self.SystemNameIndex then
    return
  end
  if not self.PrepareDuctAsset then
    self.PrepareDuctAsset = true
    local DuctSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPDuctMananger.StaticClass())
    if nil ~= DuctSystem then
      DuctSystem:PrepareDuctAsset()
    end
  end
  for _, id in pairs(InstanceIDs) do
    if InstanceState == SwitchState.Load then
      self:TryCreateDuctInstance(id)
    elseif InstanceState == SwitchState.Active then
      if nil == self.DuctInstancesList[id] then
        self:CreateDuctInstance(id)
      end
      self:ActiveDuct(id)
    elseif InstanceState == SwitchState.Deactive then
      if nil ~= self.DuctInstancesList[id] then
        self:DeactiveDuct(id)
      end
    elseif InstanceState == SwitchState.Unload then
      self:TryDestroyDuctInstance(id)
    end
  end
end

function s_CSM_D_DuctSystem:OnRemoveMapTagNotify(InstanceIds)
  local MapModule = self.ParentSubModule:GetOtherSubModule("MapSubModule")
  local MapSystem = MapModule.SubSystems.Map
  local WorldID = self.WorldRegionModule:GetCurrentWorldID()
  for _, InstanceID in ipairs(InstanceIds) do
    local TagType = self:GetMapTagTypeByID(InstanceID)
    if self.DuctInstanceTable[InstanceID] ~= nil and nil ~= TagType then
      MapSystem:RemoveTagData(WorldID, TagType, InstanceID)
    end
  end
end

function s_CSM_D_DuctSystem:OnSetNavPoint(NavObjectType, PointID)
  self:SetDuctNavigation(PointID)
end

function s_CSM_D_DuctSystem:SetDuctNavigation(DuctID, bRetainBefore)
  local NavModule = self:GetOtherSubModule("NavigationSubModule")
  if not NavModule then
    _SP.Logger.LogError("s_CSM_D_DuctSystem:SetDuctNavigation NavigationSubModule is nil")
    return
  end
  local DuctCfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_DuctInstanceObject, DuctID)
  if not DuctCfg then
    _SP.Logger.LogCfgError("P_DuctInstanceObject", DuctID, nil, "s_CSM_D_DuctSystem:SetDuctNavigation Config error, Duct has no DuctInfoID, DuctID: %d", DuctID)
    return
  end
  local DuctInfoCfg = self:GetDuctIconInfo(DuctID)
  if not DuctInfoCfg then
    _SP.Logger.LogError("s_CSM_D_DuctSystem:SetDuctNavigation Config error, DuctInfoCfg not found, DuctID: %d, DuctInfoID: %d", DuctID)
    return
  end
  local DuctLocation = DuctCfg.Location
  local DuctActorType = self:GetDuctActorType(DuctID)
  if DuctActorType and DuctActorType == self.HorizontalDuctType then
    local SetOnce = false
    local RelativeTeleportID = self:GetRelativeTeleportPointID(DuctID)
    if nil ~= RelativeTeleportID then
      local FunctionalNPCData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_FunctionalNPCTable, RelativeTeleportID)
      if FunctionalNPCData then
        DuctLocation = FunctionalNPCData.Position
        SetOnce = true
      end
    end
    if not SetOnce then
      local DuctSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPDuctMananger.StaticClass())
      if nil ~= DuctSystem then
        DuctLocation = DuctSystem:GetCenterLocationFromCurves(DuctID)
        DuctLocation = _SP.TypeConversion.toLuaVector(DuctLocation)
      else
        _SP.Logger.LogWarn(string.format("s_CSM_D_DuctSystem:SetDuctNavigation DuctSystem not found"))
      end
    end
  end
  NavModule:SetNavigationPointByNPCIconInfo(_SP.DataManager.DataEnumTypeConfig.NavType.Duct, self.SystemNameIndex, DuctID, DuctID, DuctCfg.SubRegionID, DuctLocation, DuctInfoCfg, bRetainBefore)
end

function s_CSM_D_DuctSystem:OnSetMapTagNotify(bSetAll, InstanceIds)
  local MapModule = self.ParentSubModule:GetOtherSubModule("MapSubModule")
  local MapSystem = MapModule.SubSystems.Map
  if not bSetAll then
    for _, InstanceID in ipairs(InstanceIds) do
      self:OnSetMapTagNotifyByID(InstanceID, MapSystem)
    end
    return
  end
  for InstanceID, _ in pairs(self.DuctInstanceTable) do
    self:OnSetMapTagNotifyByID(InstanceID, MapSystem)
  end
end

function s_CSM_D_DuctSystem:OnSetMapTagNotifyByID(InstanceID, MapSystem)
  local DuctInstanceData = self.DuctInstanceTable[InstanceID]
  if DuctInstanceData then
    local TagType = self:GetMapTagTypeByID(InstanceID)
    if TagType then
      local WorldID = self.WorldRegionModule:GetWorldID(DuctInstanceData.SubRegionID)
      local Param = MapSystem:GetTagParam()
      Param.SystemIndex = self.SystemNameIndex
      Param.LocationX = DuctInstanceData.Location.x
      Param.LocationY = DuctInstanceData.Location.y
      Param.LocationZ = DuctInstanceData.Location.z
      Param.SizeX = 1
      Param.SizeY = 1
      Param.SubRegionID = DuctInstanceData.SubRegionID
      local DuctActorType = self:GetDuctActorType(InstanceID)
      if DuctActorType and DuctActorType == self.HorizontalDuctType then
        local DuctSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPDuctMananger.StaticClass())
        if nil ~= DuctSystem then
          local DuctBoundsVec = DuctSystem:GetSpline2DBoundsFromCurves(InstanceID)
          Param.SizeX = DuctBoundsVec.x
          Param.SizeY = DuctBoundsVec.y
          local SetOnce = false
          local RelativeTeleportID = self:GetRelativeTeleportPointID(InstanceID)
          if nil ~= RelativeTeleportID then
            local FunctionalNPCData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_FunctionalNPCTable, RelativeTeleportID)
            if FunctionalNPCData then
              local DuctLocation = FunctionalNPCData.Position
              Param.LocationX = DuctLocation.x
              Param.LocationY = DuctLocation.y
              Param.LocationZ = DuctLocation.z
              SetOnce = true
            end
          end
          if not SetOnce then
            local DuctCenterPos = DuctSystem:GetCenterLocationFromCurves(InstanceID)
            Param.LocationX = DuctCenterPos.x
            Param.LocationY = DuctCenterPos.y
            Param.LocationZ = DuctCenterPos.z
          end
        else
          _SP.Logger.LogWarn(string.format("s_CSM_D_DuctSystem:OnInitialize DuctSystem not found"))
        end
      end
      MapSystem:SetTagData(WorldID, TagType, InstanceID, Param)
    else
      _SP.Logger.LogError("s_CSM_D_DuctSystem:OnSetMapTagNotify Config error, TagType not found, DuctID: %d", InstanceID)
    end
  end
end

function s_CSM_D_DuctSystem:GetDuctActorType(InstanceID)
  local Result
  if self.DuctInstanceTable[InstanceID] == nil then
    _SP.Logger.LogWarn(string.format("s_CSM_D_DuctSystem:GetDuctActorType, not found DOInstanceData, DOInstanceID=%d", InstanceID))
    return Result
  end
  Result = self.DuctInstanceTable[InstanceID].DuctType
  return Result
end

function s_CSM_D_DuctSystem:GetRelativeTeleportPointID(InstanceID)
  local Result
  if self.DuctInstanceTable[InstanceID] == nil then
    _SP.Logger.LogWarn(string.format("s_CSM_D_DuctSystem:GetRelativeTeleportPointID, not found DOInstanceData, DOInstanceID=%d", InstanceID))
    return Result
  end
  if nil ~= self.DuctInstanceTable[InstanceID].TeleportPointID and self.DuctInstanceTable[InstanceID].TeleportPointID > 0 then
    Result = self.DuctInstanceTable[InstanceID].TeleportPointID
  end
  return Result
end

function s_CSM_D_DuctSystem:GetDuctState(InstanceID)
  if self.UnlockedDuctList[InstanceID] then
    return _SP.DataManager.DataEnumTypeConfig.DuctState.Unlocked
  else
    return _SP.DataManager.DataEnumTypeConfig.DuctState.Locked
  end
end

function s_CSM_D_DuctSystem:GetDuctIconID(InstanceID)
  local Result
  if self.DuctInstanceTable[InstanceID] == nil then
    _SP.Logger.LogWarn(string.format("s_CSM_D_DuctSystem:GetDuctIconID, not found DOInstanceData, DOInstanceID=%d", InstanceID))
    return Result
  end
  local DuctState = self:GetDuctState(InstanceID)
  if nil == self.DuctStateConfigTable[DuctState] then
    _SP.Logger.LogWarn(string.format("s_CSM_D_DuctSystem:GetDuctIconID, not found DuctStateConfig, DOInstanceID=%d, DuctState=%d", InstanceID, DuctState))
    return Result
  end
  local DuctInstanceData = self.DuctInstanceTable[InstanceID]
  local DuctType = DuctInstanceData and DuctInstanceData.DuctType or -1
  if -1 ~= DuctType then
    if DuctType == SPDuctActorType.Horizontal then
      Result = self.DuctStateConfigTable[DuctState].HorizontalMapIconID
    else
      Result = self.DuctStateConfigTable[DuctState].VerticalMapIconID
    end
  end
  if nil == Result then
    _SP.Logger.LogWarn(string.format("s_CSM_D_DuctSystem:GetDuctIconID, Result is nil, DOInstanceID=%d, DuctState=%d", InstanceID, DuctState))
  end
  return Result
end

function s_CSM_D_DuctSystem:GetDuctIconInfo(InstanceID)
  if self.DuctInstanceTable[InstanceID] == nil then
    _SP.Logger.LogWarn(string.format("s_CSM_D_DuctSystem:GetDuctIconInfo, not found DOInstanceData, DOInstanceID=%d", InstanceID))
    return nil
  end
  local DuctInstanceData = self.DuctInstanceTable[InstanceID]
  local DuctMapTagType = DuctInstanceData and DuctInstanceData.DuctMapTagType or -1
  local DuctInfoData = self.DuctInfoTable[DuctMapTagType]
  local DuctInfoID = DuctInfoData and DuctInfoData.InfoID or 0
  local DuctIconInfoData = self.FunctionalNPCInfoTable[DuctInfoID]
  return DuctIconInfoData
end

function s_CSM_D_DuctSystem:GetMapTagTypeByID(InstanceID)
  local Result
  if self.DuctInstanceTable[InstanceID] == nil then
    _SP.Logger.LogWarn(string.format("s_CSM_D_DuctSystem:GetMapTagTypeByID, not found DOInstanceData, DOInstanceID=%d", InstanceID))
    return Result
  end
  local DuctMapTagType = self.DuctInstanceTable[InstanceID].DuctMapTagType
  if not DuctMapTagType then
    _SP.Logger.LogWarn(string.format("s_CSM_D_DuctSystem:GetMapTagTypeByID, not found DuctMapTagType, DOInstanceID=%d", InstanceID))
    return Result
  end
  Result = self.ParentSubModule.SubModuleConfig.DuctMapTagTypeMapping[DuctMapTagType]
  return Result
end

function s_CSM_D_DuctSystem:CPPCallBack_OnDuctSystemDataLoaded()
  if self.WaitingListHandle then
    self.WaitingListHandle:OnWaitingOver()
    self.WaitingListHandle = nil
  end
end

function s_CSM_D_DuctSystem:SetCreateInstanceUpdateTime(InValue)
  self.CreateInstanceUpdateTime = InValue
  if self.Timer_CreateInstance ~= nil then
    self.Timer_CreateInstance:Reset()
    self.Timer_CreateInstance:Start(true, self.CreateInstanceUpdateTime)
  end
end

function s_CSM_D_DuctSystem:OnDynamicScaleChange()
  local ScalePlatform = _SP.DynamicScaleSystem:GetScalePlatform()
  local ScaleLevel = _SP.DynamicScaleSystem:GetCurrentScaleLevel()
  local LevelConfig
  local PlatformConfig = self.ParentSubModule.SubModuleConfig.DynamicScaleConfig[ScalePlatform]
  if nil ~= PlatformConfig then
    LevelConfig = PlatformConfig[ScaleLevel]
    if nil == LevelConfig then
      _SP.Logger.LogWarn(string.format("[DuctSystem] Not found %d scale platform config, Use default config", ScaleLevel))
    end
  else
    _SP.Logger.LogWarn(string.format("[DuctSystem] Not found %d scale platform config, Use default config ", ScalePlatform))
  end
  if nil == LevelConfig then
    LevelConfig = self.ParentSubModule.SubModuleConfig.DynamicScaleConfig[-1]
  end
  self.FrameCreateNum = LevelConfig.FrameCreateNum
  self.FrameDestroyNum = LevelConfig.FrameDestroyNum
  self.FrameShowOrHideNum = LevelConfig.FrameShowOrHideNum
  self.LoadRadius = LevelConfig.LoadRadius
  self.DeactiveRadius = LevelConfig.DeactiveRadius
  self:SetCreateInstanceUpdateTime(LevelConfig.CreateInstanceUpdateTime)
end

function s_CSM_D_DuctSystem:GetLocationByInstanceID(InInstanceID)
  if self.DuctInstanceDatasList[InInstanceID] ~= nil then
    return self.DuctInstanceDatasList[InInstanceID].Location.x, self.DuctInstanceDatasList[InInstanceID].Location.y, self.DuctInstanceDatasList[InInstanceID].Location.z
  end
  _SP.Logger.LogWarn(string.format("[s_CSM_D_DuctSystem:GetLocationByInstanceID] Not found %d Instance Data ", InInstanceID))
  return 0, 0, 0
end

function s_CSM_D_DuctSystem:GMUnlockDuct(InValue)
end

function s_CSM_D_DuctSystem:OnDuctEnter(InstanceID)
  _SP.Logger.Log(string.format("s_CSM_D_DuctSystem:OnDuctEnter InstanceID=%s", tostring(InstanceID)))
  self:TrackDuctEnterOrLeave(true, InstanceID)
end

function s_CSM_D_DuctSystem:OnDuctExit(InstanceID)
  _SP.Logger.Log(string.format("s_CSM_D_DuctSystem:OnDuctExit InstanceID=%s", tostring(InstanceID)))
  self:TrackDuctEnterOrLeave(false, InstanceID)
end

function s_CSM_D_DuctSystem:TrackDuctEnterOrLeave(bEnter, InstanceID)
  local ReportStr = "Duct_EnterAndLeave"
  local config = _SP.TrackSystem.Config
  local ActionID = bEnter and _SP.TrackSystem:UpdateActionID(ReportStr) or _SP.TrackSystem:GetActionID(ReportStr)
  local SubCategory = bEnter and config.SubCategoryType.Air_Duct_Enter or config.SubCategoryType.Air_Duct_Leave
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.item_id = InstanceID
  event_data.action_id = ActionID
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.User_Event, config.CategoryType.Subregion_Move, SubCategory, event_data)
end

return s_CSM_D_DuctSystem
