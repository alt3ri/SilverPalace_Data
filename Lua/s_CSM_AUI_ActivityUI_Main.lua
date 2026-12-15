local s_CSM_AUI_ActivityUI_Main = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

local function NotifyActivityWidgetReady(Callback, bReady, LuaObject, Context)
  if LuaObject then
    Callback(LuaObject, bReady, Context)
  else
    Callback(bReady)
  end
end

function s_CSM_AUI_ActivityUI_Main:OnConstruct(waitingList)
  self.OnActivityPreparationChangedUIDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnActivitySelectionCommittedUIDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
end

function s_CSM_AUI_ActivityUI_Main:OnInitialize(waitingList)
  self.HandleProxy = self.ParentSubModule:InitializeSubSystemFunctionHandle(self, {
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.ActivityMain,
    AudioID = 0
  })
  self.ActivityModule = self:GetOtherSubModule("Activity")
  self.RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  self.BindIDActivityListUpdate = self.ActivityModule:RegisterActivityListUpdateDelegate(self, self.OnActivityListUpdate)
  self.BindIDActivityUnlockResult = self.ActivityModule:RegisterActivityUnlockResultDelegate(self, self.OnActivityUnlockResult)
  local TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")
  self.NetDisConnectedHandle = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.DisConnected, self, self.OnNetDisconnected)
  self.NetOnEstablishHandle = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.OnEstablish, self, self.OnNetEstablish)
  self.LimitTimeActivityList = {}
  self.UnLimitTimeActivityList = {}
  self.LimitTimeActivityID2Index = {}
  self.UnLimitTimeActivityID2Index = {}
  self.SelectActivityID = 0
  self.SelectActivityIndex = 0
  self.SelectNavigationContextId = nil
  self._SelectTaskID = 0
  self._PendingSelectTaskID = 0
  self.PreSelectActivityIndex = 0
  self.bSelectLimitTime = false
  self.OnActivityListUpdateUIDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.LazyActivityWidgets = {}
  self.PendingLazyRequests = {}
  self.ActivityOpenRequests = {}
  self._PendingPreparation = nil
  self.ActivitySelectionSerial = 0
  self.ActivitySessionSerial = 0
  self.LazyReleaseTick = nil
  self.LazyTickSerial = 0
  self.LazyTickerHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
end

function s_CSM_AUI_ActivityUI_Main:OnCoreTick(DeltaTime)
  self.LazyTickSerial = self.LazyTickSerial + 1
  self:_PumpActivityPreparation()
  for Key, State in pairs(self.LazyActivityWidgets) do
    if not State.Ready and self.LazyTickSerial - State.StartTick >= 300 then
      self.LazyActivityWidgets[Key] = nil
      _SP.Logger.LogWarn("Activity lazy widget timeout Module:%s Widget:%s ActivityID:%s", State.Module, State.Widget, tostring(State.ActivityID))
      for _, Callback in ipairs(State.Waiters) do
        Callback(false)
      end
      State.Handle:ReleaseAll()
    end
  end
  if self.LazyReleaseTick and self.LazyTickSerial >= self.LazyReleaseTick then
    self.LazyReleaseTick = nil
    self:ReleaseLazyActivityWidgets()
  end
  local Pending = self.PendingLazyRequests
  self.PendingLazyRequests = {}
  for _, Request in ipairs(Pending) do
    if not Request.RequestOwner or self.ActivityOpenRequests[Request.RequestOwner] == Request.OpenRequest then
      local SubModule = self:GetOtherSubModule(Request.SubModuleName)
      if SubModule and SubModule.bCreatedViewModel then
        self:EnsureActivityWidget(Request.SubModuleName, Request.WidgetName, Request.ActivityID, Request.Callback, Request.RequestOwner, Request.OpenRequest, Request.CallbackObject, Request.CallbackContext)
      elseif self.LazyTickSerial - Request.StartTick < 120 then
        self.PendingLazyRequests[#self.PendingLazyRequests + 1] = Request
      else
        _SP.Logger.LogWarn("Activity lazy widget ViewModel timeout Module:%s Widget:%s ActivityID:%s", tostring(Request.SubModuleName), tostring(Request.WidgetName), tostring(Request.ActivityID))
        NotifyActivityWidgetReady(Request.Callback, false, Request.CallbackObject, Request.CallbackContext)
      end
    end
  end
end

function s_CSM_AUI_ActivityUI_Main:OnInitializeNetworkData(waitingList)
end

function s_CSM_AUI_ActivityUI_Main:OnActive()
end

function s_CSM_AUI_ActivityUI_Main:OnClear(waitingList)
end

function s_CSM_AUI_ActivityUI_Main:OnUnInitialize()
  if self.LazyTickerHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.LazyTickerHandle)
    self.LazyTickerHandle = nil
  end
  self:CancelActivityPreparation("UnInitialize")
  self.ActivitySessionSerial = self.ActivitySessionSerial + 1
  self.ActivitySelectionSerial = self.ActivitySelectionSerial + 1
  self.ActivityOpenRequests = {}
  for _, Request in ipairs(self.PendingLazyRequests or {}) do
    NotifyActivityWidgetReady(Request.Callback, false, Request.CallbackObject, Request.CallbackContext)
  end
  self.PendingLazyRequests = {}
  self:ReleaseLazyActivityWidgets()
  if nil ~= self.BindIDActivityListUpdate then
    self.ActivityModule:UnRegisterActivityListUpdateDelegate(self.BindIDActivityListUpdate)
    self.BindIDActivityListUpdate = nil
  end
  if nil ~= self.BindIDActivityUnlockResult then
    self.ActivityModule:UnRegisterActivityUnlockResultDelegate(self.BindIDActivityUnlockResult)
    self.BindIDActivityUnlockResult = nil
  end
  if nil ~= self.OnActivityListUpdateUIDelegate then
    self.OnActivityListUpdateUIDelegate:RemoveAll()
    self.OnActivityListUpdateUIDelegate = nil
  end
  if nil ~= self.OnActivityPreparationChangedUIDelegate then
    self.OnActivityPreparationChangedUIDelegate:RemoveAll()
    self.OnActivityPreparationChangedUIDelegate = nil
  end
  if nil ~= self.OnActivitySelectionCommittedUIDelegate then
    self.OnActivitySelectionCommittedUIDelegate:RemoveAll()
    self.OnActivitySelectionCommittedUIDelegate = nil
  end
  if nil ~= self.NetDisConnectedHandle then
    _SP.NetWork:UnRegisterNetHandler(self.NetDisConnectedHandle)
    self.NetDisConnectedHandle = nil
  end
  if nil ~= self.NetOnEstablishHandle then
    _SP.NetWork:UnRegisterNetHandler(self.NetOnEstablishHandle)
    self.NetOnEstablishHandle = nil
  end
end

function s_CSM_AUI_ActivityUI_Main:OnSystemFunctionLoad(Params, WaitingList)
  _SP.Logger.Log("s_CSM_A_Activity_Main:OnSystemFunctionLoad")
  if _SP.SystemFunctionController:IsSystemFunctionUnlock(_SP.SystemFunctionController.Config.SystemFunctionType.ActivityMain) then
    self.ActivityModule:RequestActivityList()
    if WaitingList then
      self.WaitingListHandle = WaitingList:RegisterWaitingList("ActivityMain_RequestActivityList")
    end
  end
end

function s_CSM_AUI_ActivityUI_Main:OnSystemFunctionActive(Params)
  _SP.Logger.Log("s_CSM_A_Activity_Main:OnSystemFunctionActive")
  self.bIsActive = true
  self.ActivitySessionSerial = self.ActivitySessionSerial + 1
  self.LazyReleaseTick = nil
  self.bSelectLimitTime = true
  self.bExitTracked = false
  self.SwitcherHandle = Params.SwitcherHandle
  self:InitActivityList()
  local bUseActiveParams = _SP.SPUtil.CountTableNum(self.SwitcherHandle.SwitcherParams) <= 0
  self.StartUpArgs = self:GenStartUpArgs(Params, bUseActiveParams)
  self._PendingSelectTaskID = self.StartUpArgs.TaskID or 0
  self.MainExposureSource = self:_ResolveMainExposureSource(Params)
  local ContextId = self.StartUpArgs.NavigationContextId
  if nil ~= ContextId then
    local Controller = self.ViewModel:GetWidgetLuaObject("UMG_Activity_Main")
    if Controller and Controller.WidgetBP then
      _SP.UIManager:SetNavigationContextId(Controller.WidgetBP, ContextId)
    end
  end
  self.ViewModel:OpenWidget("UMG_Activity_Main")
end

function s_CSM_AUI_ActivityUI_Main:OnSystemFunctionDeActive(Params)
  _SP.Logger.Log("s_CSM_A_Activity_Main:OnSystemFunctionDeActive")
  self.bIsActive = false
  self:CancelActivityPreparation("Closed")
  self.ActivitySessionSerial = self.ActivitySessionSerial + 1
  self.ActivitySelectionSerial = self.ActivitySelectionSerial + 1
  self.ActivityOpenRequests = {}
  for _, Request in ipairs(self.PendingLazyRequests) do
    NotifyActivityWidgetReady(Request.Callback, false, Request.CallbackObject, Request.CallbackContext)
  end
  self.PendingLazyRequests = {}
  self:CancelInFlightLazyWidgets()
  self.LazyReleaseTick = self.LazyTickSerial + 2
  self.StartUpArgs = nil
  if not self.bExitTracked then
    self.bExitTracked = true
    local TrackButtonName = self.SubModuleConfig.TrackButtonName
    local bIsGamepad = _SP.GameSettingSystem:GetCurrentInputDevice() == UE.EHardwareDevicePrimaryType.Gamepad
    local bIsEcsExit = not bIsGamepad
    local SelectActivityData = self:GetSelectActivityData()
    local ExitActivityID = SelectActivityData and SelectActivityData.ActivityID or self.SelectActivityID or 0
    local ExitActivityType = SelectActivityData and SelectActivityData.ActivityType or 0
    self:TrackDataReport_Activity_ActivityHomeClick({
      button_name = bIsEcsExit and TrackButtonName.EcsExit or TrackButtonName.OtherExit,
      activity_id = ExitActivityID,
      activity_type = ExitActivityType,
      red_dot = self:_GetActivityRedDotState(ExitActivityID)
    })
  end
  if self.SwitcherHandle and self.SwitcherHandle:IsSwitcherParamsValuable() then
    self.SwitcherHandle:SetSwitcherParams(_SP.SystemFunctionController.Config.SystemFunctionType.ActivityMain, {
      SelectActivityID = self.SelectActivityID,
      SelectTaskID = self:_GetCurrentSelectedTaskID(),
      SelectNavigationContextId = self.SelectNavigationContextId
    })
  end
  self.SelectActivityID = 0
  self.PreSelectActivityIndex = 0
  self.SelectActivityIndex = 0
  self.SelectNavigationContextId = nil
  self._SelectTaskID = 0
  self._PendingSelectTaskID = 0
  self.ViewModel:CloseWidget("UMG_Activity_Main")
end

function s_CSM_AUI_ActivityUI_Main:OnSystemFunctionUpdate(Params, Reason)
  if Reason == _SP.SystemFunctionController.Config.SwitchReason.UserOperation then
    self.StartUpArgs = self:GenStartUpArgs(Params, true)
    self._PendingSelectTaskID = self.StartUpArgs.TaskID or 0
    self:CancelActivityPreparation("Replaced")
    local TargetList = self.StartUpArgs.bLimitTime and self.LimitTimeActivityList or self.UnLimitTimeActivityList
    local Target = TargetList[self.StartUpArgs.ActivityIndex]
    if Target then
      self:SetSelectActivityID(Target.ActivityID, self.StartUpArgs.ActivityIndex, self._PendingSelectTaskID, self.StartUpArgs.bLimitTime)
    end
  end
end

function s_CSM_AUI_ActivityUI_Main:TryExitSystem()
  if self.HandleProxy ~= nil then
    self.HandleProxy:TryExitSystem()
  end
end

function s_CSM_AUI_ActivityUI_Main:MarkExitTracked()
  self.bExitTracked = true
end

function s_CSM_AUI_ActivityUI_Main:InitActivityList()
  self.UnLimitTimeActivityList = self.ActivityModule:GetUnlimitTimeActivityList()
  self.LimitTimeActivityList = self.ActivityModule:GetLimitTimeActivityList()
  self.LimitTimeActivityID2Index = {}
  self.UnLimitTimeActivityID2Index = {}
  self.bHasLimitTimeActivity = false
  self.bHasUnlimitTimeActivity = false
  for Index, ActivityData in ipairs(self.LimitTimeActivityList) do
    self.bHasLimitTimeActivity = true
    self.LimitTimeActivityID2Index[ActivityData.ActivityID] = Index
  end
  for Index, ActivityData in ipairs(self.UnLimitTimeActivityList) do
    self.bHasUnlimitTimeActivity = true
    self.UnLimitTimeActivityID2Index[ActivityData.ActivityID] = Index
  end
end

function s_CSM_AUI_ActivityUI_Main:OnActivityListUpdate()
  _SP.Logger.Log("s_CSM_A_Activity_Main:OnActivityListUpdate")
  if self.WaitingListHandle then
    _SP.Logger.Log("s_CSM_A_Activity_Main:OnActivityListUpdate OnWaitingOver")
    self.WaitingListHandle:OnWaitingOver()
    self.WaitingListHandle = nil
  end
  self:CancelActivityPreparation("ActivityListChanged")
  self:InitActivityList()
  if not self.bIsActive then
    return
  end
  if not self.StartUpArgs then
    self.StartUpArgs = {}
  end
  local ActivityIndex = 1
  local bLimitTime = self.bHasLimitTimeActivity
  if not self.bSelectLimitTime and self.bHasUnlimitTimeActivity then
    bLimitTime = false
  end
  if self.SelectActivityID > 0 then
    local NewSelectIndex, NewSelectLimitTime = self:GetValidActivityIndex(self.SelectActivityID)
    if NewSelectIndex > 0 then
      ActivityIndex = NewSelectIndex
      bLimitTime = NewSelectLimitTime
      self.SelectActivityIndex = NewSelectIndex
      self.bSelectLimitTime = NewSelectLimitTime
    else
      self.SelectActivityID = 0
      self.SelectActivityIndex = 0
      self.SelectNavigationContextId = nil
    end
  end
  self.StartUpArgs.ActivityIndex = ActivityIndex
  self.StartUpArgs.bLimitTime = bLimitTime
  self.OnActivityListUpdateUIDelegate:Broadcast()
end

function s_CSM_AUI_ActivityUI_Main:OnActivityUnlockResult(ActivityID, bSucceed)
  _SP.Logger.LogFormat("s_CSM_A_Activity_Main:OnActivityUnlockResult ActivityID:%d, bSucceed:%s", ActivityID, tostring(bSucceed))
  if bSucceed then
  end
end

function s_CSM_AUI_ActivityUI_Main:OnNetDisconnected()
  _SP.Logger.Log("s_CSM_AUI_ActivityUI_Main:OnNetDisconnected")
  self:CancelActivityPreparation("Disconnected")
end

function s_CSM_AUI_ActivityUI_Main:OnNetEstablish()
  _SP.Logger.Log("s_CSM_AUI_ActivityUI_Main:OnNetEstablish")
  if self.ActivityModule then
    self.ActivityModule:RequestActivityList()
  end
end

function s_CSM_AUI_ActivityUI_Main:GenStartUpArgs(Params, bUseActiveParams)
  local StartArgs = {
    ActivityIndex = 1,
    bLimitTime = self.bHasLimitTimeActivity
  }
  local ActivityID = 0
  local TaskID = 0
  if bUseActiveParams then
    if Params.ActiveParams.SystemJump then
      local ParamList = Params.ActiveParams.SystemJump.IntArgs
      if nil ~= ParamList then
        ActivityID = ParamList[1]
      end
    elseif Params.ActiveParams.ActivityMainEntry then
      ActivityID = Params.ActiveParams.ActivityMainEntry.ActivityID or 0
      TaskID = tonumber(Params.ActiveParams.ActivityMainEntry.TaskID) or 0
    end
  elseif Params.SwitcherParams then
    ActivityID = Params.SwitcherParams.SelectActivityID or 0
    TaskID = tonumber(Params.SwitcherParams.SelectTaskID) or 0
  end
  local ActivityIndex, bLimitTime = self:GetValidActivityIndex(ActivityID)
  if 0 == ActivityIndex then
    ActivityIndex = 1
    bLimitTime = self.bHasLimitTimeActivity
  elseif not bUseActiveParams and Params.SwitcherParams then
    StartArgs.NavigationContextId = Params.SwitcherParams.SelectNavigationContextId
  end
  StartArgs.ActivityIndex = ActivityIndex
  StartArgs.bLimitTime = bLimitTime
  StartArgs.TaskID = TaskID
  return StartArgs
end

function s_CSM_AUI_ActivityUI_Main:_GetCurrentSelectedTaskID()
  local ActivityData = self:GetSelectActivityData()
  if not ActivityData then
    return 0
  end
  local ActivitySubModuleName = _SP.SystemFunctionController:GetSystemSubModuleName(ActivityData.ClientSystemType)
  local ActivitySubModule = ActivitySubModuleName and self:GetOtherSubModule(ActivitySubModuleName) or nil
  if ActivitySubModule and type(ActivitySubModule.GetSelectedTaskID) == "function" then
    return tonumber(ActivitySubModule:GetSelectedTaskID()) or 0
  end
  return 0
end

function s_CSM_AUI_ActivityUI_Main:GetStartUpArgs()
  return self.StartUpArgs
end

function s_CSM_AUI_ActivityUI_Main:RegisterActivityListUpdateUIDelegate(LuaObject, Callback, ...)
  return self.OnActivityListUpdateUIDelegate:Register(LuaObject, Callback, ...)
end

function s_CSM_AUI_ActivityUI_Main:UnRegisterActivityListUpdateUIDelegate(BindID)
  self.OnActivityListUpdateUIDelegate:UnRegister(BindID)
end

function s_CSM_AUI_ActivityUI_Main:GetValidActivityIndex(ActivityID)
  ActivityID = ActivityID or 0
  local ValidIndex, bLimitTime = 0, false
  ValidIndex = self.LimitTimeActivityID2Index[ActivityID] or 0
  if ValidIndex > 0 then
    bLimitTime = true
  else
    ValidIndex = self.UnLimitTimeActivityID2Index[ActivityID] or 0
    if ValidIndex > 0 then
      bLimitTime = false
    end
  end
  return ValidIndex, bLimitTime
end

function s_CSM_AUI_ActivityUI_Main:IsActivityPageOperationBlocked()
  return self.bIsActive == true and self._PendingPreparation ~= nil
end

function s_CSM_AUI_ActivityUI_Main:SetSelectActivityID(ActivityID, SelectIndex, TaskID, bLimitTime)
  if not self.bIsActive or self._PendingPreparation then
    return false
  end
  local Index, bTargetLimitTime = self:GetValidActivityIndex(ActivityID)
  if Index <= 0 or nil ~= bLimitTime and bLimitTime ~= bTargetLimitTime then
    return false
  end
  local TargetTaskID = nil ~= TaskID and tonumber(TaskID) or self._PendingSelectTaskID
  self._PendingSelectTaskID = 0
  return self:SwitchTabInfo(ActivityID, Index, bTargetLimitTime, TargetTaskID or 0)
end

function s_CSM_AUI_ActivityUI_Main:GetLazyWidgetInfo(SubModuleName, WidgetName)
  local SubModule = self:GetOtherSubModule(SubModuleName)
  if not SubModule then
    return nil, nil, SubModuleName
  end
  local WidgetOwnerName = SubModule.SubModuleConfig and SubModule.SubModuleConfig.ActivityWidgetOwner or SubModuleName
  if WidgetOwnerName ~= SubModuleName then
    SubModule = self:GetOtherSubModule(WidgetOwnerName)
  end
  local Config = SubModule and SubModule.SubModuleConfig
  for _, WidgetInfo in ipairs(Config and Config.LazyWidgetPanelList or {}) do
    if WidgetInfo.WidgetName == WidgetName then
      return WidgetInfo, SubModule, WidgetOwnerName
    end
  end
  return nil, SubModule, WidgetOwnerName
end

function s_CSM_AUI_ActivityUI_Main:CancelActivityWidgetOpen(RequestOwner)
  if self.ActivityOpenRequests and RequestOwner then
    self.ActivityOpenRequests[RequestOwner] = nil
  end
end

function s_CSM_AUI_ActivityUI_Main:OpenActivityWidget(SubModuleName, WidgetName, ActivityID, RequestOwner, OnOpened)
  if not RequestOwner or not WidgetName then
    return false
  end
  local _, SubModule, WidgetOwnerName = self:GetLazyWidgetInfo(SubModuleName, WidgetName)
  if not SubModule then
    _SP.Logger.LogWarn("Activity widget owner missing Module:%s Owner:%s Widget:%s ActivityID:%s", tostring(SubModuleName), tostring(WidgetOwnerName), tostring(WidgetName), tostring(ActivityID))
    return false
  end
  local Request = {
    ActivityID = ActivityID,
    WidgetName = WidgetName,
    RequestOwner = RequestOwner,
    SubModule = SubModule,
    SubModuleName = SubModuleName,
    WidgetOwnerName = WidgetOwnerName,
    OnOpened = OnOpened
  }
  local Index, bLimitTime = self:GetValidActivityIndex(ActivityID)
  local ActivityData = (bLimitTime and self.LimitTimeActivityList or self.UnLimitTimeActivityList)[Index]
  if self.bIsActive and ActivityData and self:_IsActivityPageActive(ActivityData, WidgetName) then
    Request.CenterSessionSerial = self.ActivitySessionSerial
  end
  self.ActivityOpenRequests[RequestOwner] = Request
  if self:EnsureActivityWidget(SubModuleName, WidgetName, ActivityID, self._OnActivityWidgetOpenReady, RequestOwner, Request, self, Request) then
    return true
  end
  local ViewModel = SubModule:GetViewModel()
  if ViewModel and ViewModel:GetWidgetLuaObject(WidgetName) then
    self:_OnActivityWidgetOpenReady(true, Request)
    return true
  end
  self.ActivityOpenRequests[RequestOwner] = nil
  _SP.Logger.LogWarn("Activity widget config missing Module:%s Owner:%s Widget:%s ActivityID:%s", tostring(SubModuleName), tostring(WidgetOwnerName), tostring(WidgetName), tostring(ActivityID))
  return false
end

function s_CSM_AUI_ActivityUI_Main:_OnActivityWidgetOpenReady(bReady, Request)
  if self.ActivityOpenRequests[Request.RequestOwner] ~= Request then
    return
  end
  local ViewModel = Request.SubModule:GetViewModel()
  local Detail = bReady and ViewModel and ViewModel:GetWidgetLuaObject(Request.WidgetName)
  if not Detail or Request.ReadyDetail and Request.ReadyDetail ~= Detail then
    self.ActivityOpenRequests[Request.RequestOwner] = nil
    _SP.Logger.LogWarn("Activity widget open failed Module:%s Owner:%s Widget:%s ActivityID:%s", tostring(Request.SubModuleName), tostring(Request.WidgetOwnerName), tostring(Request.WidgetName), tostring(Request.ActivityID))
    if Request.Preparation and self._PendingPreparation == Request.Preparation then
      self:CancelActivityPreparation("OpenFailed")
    end
    if Request.OnOpened then
      Request.OnOpened(false)
    end
    return
  end
  if Request.CenterSessionSerial then
    if not self.bIsActive or self.ActivitySessionSerial ~= Request.CenterSessionSerial then
      self:CancelActivityWidgetOpen(Request.RequestOwner)
      return
    end
    Request.ReadyDetail = Detail
    local Preparation = Request.Preparation or self._PendingPreparation
    if not Preparation then
      return
    end
    if not self:_IsActivityPreparationValid(Preparation) or Preparation.ActivityData.ActivityID ~= Request.ActivityID or Preparation.ActivityData.UMGName ~= Request.WidgetName then
      self:CancelActivityWidgetOpen(Request.RequestOwner)
      return
    end
    Request.Preparation = Preparation
    if not Preparation.bCommitting then
      return
    end
    if not self:_IsActivityPageActive(Preparation.ActivityData, Request.WidgetName) then
      self:CancelActivityWidgetOpen(Request.RequestOwner)
      return
    end
    local MainController = self:_MountActivityDetail(Detail, Detail.bActivityDetailCanNotFocus)
    if not MainController then
      if false == MainController then
        if Request.OnOpened then
          Request.OnOpened(false)
        end
      elseif self._PendingPreparation == Preparation and self.ActivityOpenRequests[Request.RequestOwner] == Request then
        Preparation.DeferredOpenRequest = Request
      end
      return
    end
    if self.ActivityOpenRequests[Request.RequestOwner] ~= Request or not self:_IsActivityPreparationValid(Preparation) then
      return
    end
  end
  self.ActivityOpenRequests[Request.RequestOwner] = nil
  ViewModel:OpenWidget(Request.WidgetName)
  if Request.OnOpened then
    Request.OnOpened(Detail.bIsShow == true)
  end
end

function s_CSM_AUI_ActivityUI_Main:EnsureActivityWidget(SubModuleName, WidgetName, ActivityID, Callback, RequestOwner, OpenRequest, CallbackObject, CallbackContext)
  local WidgetInfo, SubModule, WidgetOwnerName = self:GetLazyWidgetInfo(SubModuleName, WidgetName)
  if not WidgetInfo then
    return false
  end
  self.LazyReleaseTick = nil
  if not SubModule.bCreatedViewModel or not SubModule:GetViewModel() then
    self.PendingLazyRequests[#self.PendingLazyRequests + 1] = {
      SubModuleName = WidgetOwnerName,
      WidgetName = WidgetName,
      ActivityID = ActivityID,
      Callback = Callback,
      StartTick = self.LazyTickSerial,
      RequestOwner = RequestOwner,
      OpenRequest = OpenRequest,
      CallbackObject = CallbackObject,
      CallbackContext = CallbackContext
    }
    return true
  end
  local Config = SubModule.SubModuleConfig
  local Dependencies = Config.LazyWidgetDependencies and Config.LazyWidgetDependencies[WidgetName] or {}
  local PrepareNames = {}
  for _, Name in ipairs(Dependencies) do
    PrepareNames[#PrepareNames + 1] = Name
  end
  if "ActivityExposure" == WidgetOwnerName and "UMG_ActivityExpose_Main" == WidgetName then
    local ActivityTask = self:GetOtherSubModule("ActivityTask")
    local ExposureConfig = ActivityTask and ActivityTask:GetActivityExposureConfig(ActivityID)
    local BgName = ExposureConfig and ExposureConfig.BgUMGName
    if BgName and self:GetLazyWidgetInfo(WidgetOwnerName, BgName) then
      PrepareNames[#PrepareNames + 1] = BgName
    end
  end
  PrepareNames[#PrepareNames + 1] = WidgetName
  
  local function PrepareNext(Index)
    if Index > #PrepareNames then
      NotifyActivityWidgetReady(Callback, true, CallbackObject, CallbackContext)
      return
    end
    self:EnsureSingleLazyWidget(WidgetOwnerName, PrepareNames[Index], ActivityID, function(bReady)
      if bReady then
        PrepareNext(Index + 1)
      else
        NotifyActivityWidgetReady(Callback, false, CallbackObject, CallbackContext)
      end
    end)
  end
  
  PrepareNext(1)
  return true
end

function s_CSM_AUI_ActivityUI_Main:EnsureSingleLazyWidget(SubModuleName, WidgetName, ActivityID, Callback)
  local WidgetInfo, SubModule, WidgetOwnerName = self:GetLazyWidgetInfo(SubModuleName, WidgetName)
  if not WidgetInfo or not SubModule.bCreatedViewModel then
    Callback(false)
    return
  end
  local Key = WidgetOwnerName .. ":" .. WidgetName
  local State = self.LazyActivityWidgets[Key]
  if State then
    if State.Ready then
      Callback(true)
    else
      State.Waiters[#State.Waiters + 1] = Callback
    end
    return
  end
  if SubModule:GetViewModel():GetWidgetLuaObject(WidgetName) then
    Callback(true)
    return
  end
  local Handle = _SP.UIManager:RequestUILoadHandle({WidgetInfo}, SubModule, Key)
  if not Handle then
    _SP.Logger.LogWarn("Activity lazy widget handle failed Module:%s Widget:%s ActivityID:%s", WidgetOwnerName, WidgetName, tostring(ActivityID))
    Callback(false)
    return
  end
  State = {
    Handle = Handle,
    Ready = false,
    Waiters = {Callback},
    StartTick = self.LazyTickSerial,
    Module = WidgetOwnerName,
    Widget = WidgetName,
    ActivityID = ActivityID
  }
  self.LazyActivityWidgets[Key] = State
  Handle:BindWidgetCreatedEvent(self, self.OnLazyActivityWidgetCreated, Key)
  Handle:LoadWidget()
  Handle:CreateWidget()
end

function s_CSM_AUI_ActivityUI_Main:OnLazyActivityWidgetCreated(ControllerIDList, Key)
  local State = self.LazyActivityWidgets[Key]
  if not State then
    return
  end
  local bReady = nil ~= ControllerIDList and nil ~= next(ControllerIDList)
  if not bReady then
    _SP.Logger.LogWarn("Activity lazy widget create failed Module:%s Widget:%s ActivityID:%s", State.Module, State.Widget, tostring(State.ActivityID))
    State.Handle:ReleaseAll()
    self.LazyActivityWidgets[Key] = nil
  else
    State.Ready = true
  end
  for _, Callback in ipairs(State.Waiters) do
    Callback(bReady)
  end
  State.Waiters = {}
end

function s_CSM_AUI_ActivityUI_Main:ReleaseLazyActivityWidgets()
  local States = self.LazyActivityWidgets or {}
  self.LazyActivityWidgets = {}
  for _, State in pairs(States) do
    for _, Callback in ipairs(State.Waiters) do
      Callback(false)
    end
    State.Handle:ReleaseAll()
  end
end

function s_CSM_AUI_ActivityUI_Main:CancelInFlightLazyWidgets(KeepActivityID)
  for Key, State in pairs(self.LazyActivityWidgets) do
    if not State.Ready and (not KeepActivityID or State.ActivityID ~= KeepActivityID) then
      self.LazyActivityWidgets[Key] = nil
      for _, Callback in ipairs(State.Waiters) do
        Callback(false)
      end
      State.Handle:ReleaseAll()
    end
  end
end

function s_CSM_AUI_ActivityUI_Main:GetSelectActivityData()
  if self.bSelectLimitTime then
    return self.LimitTimeActivityList[self.SelectActivityIndex]
  else
    return self.UnLimitTimeActivityList[self.SelectActivityIndex]
  end
end

function s_CSM_AUI_ActivityUI_Main:_IsActivityPageActive(ActivityData, WidgetName)
  if not _SP.SystemFunctionController:IsSystemFunctionActive(ActivityData.ClientSystemType) then
    return false
  end
  local ActiveParams = _SP.SystemFunctionController:GetSystemFunctionActiveParams(ActivityData.ClientSystemType)
  return ActiveParams.SwitcherHandle == self.SwitcherHandle and ActiveParams.SwitcherParams ~= nil and ActiveParams.SwitcherParams.ActivityID == ActivityData.ActivityID and ActiveParams.SwitcherParams.WidgetName == (WidgetName or ActivityData.UMGName)
end

function s_CSM_AUI_ActivityUI_Main:SwitchTabInfo(ActivityID, SelectIndex, bLimitTime, TaskID)
  if not self.SwitcherHandle then
    return false
  end
  local ActivityData = (bLimitTime and self.LimitTimeActivityList or self.UnLimitTimeActivityList)[SelectIndex]
  if not ActivityData or ActivityData.ActivityID ~= ActivityID then
    return false
  end
  local SubModuleName = _SP.SystemFunctionController:GetSystemSubModuleName(ActivityData.ClientSystemType)
  local SubModule = SubModuleName and self:GetOtherSubModule(SubModuleName)
  if not SubModule then
    return false
  end
  self.ActivitySelectionSerial = self.ActivitySelectionSerial + 1
  local Request = {
    ActivityData = ActivityData,
    SubModule = SubModule,
    SubModuleName = SubModuleName,
    TaskID = TaskID,
    SelectIndex = SelectIndex,
    bLimitTime = bLimitTime,
    SessionSerial = self.ActivitySessionSerial,
    SelectionSerial = self.ActivitySelectionSerial,
    Queries = {},
    PreparedData = {},
    bReuseActivePage = self:_IsActivityPageActive(ActivityData),
    WaitingList = require("Global/Common/WaitingList"):New("ActivityPagePreparation")
  }
  self._PendingPreparation = Request
  self.OnActivityPreparationChangedUIDelegate:Broadcast(true)
  _SP.Logger.LogFormat("[ActivityPageSwitch] Begin Session:%d Selection:%d Current:%d Target:%d Widget:%s", Request.SessionSerial, Request.SelectionSerial, self.SelectActivityID, ActivityID, tostring(ActivityData.UMGName))
  Request.ActivityID = ActivityID
  Request.WidgetName = ActivityData.UMGName
  self.ActivityOpenRequests[self] = Request
  Request.ResourceHandle = Request.WaitingList:RegisterWaitingList("Widget")
  Request.WaitingList:BindCallBack(self, self._OnActivityPreparationReady, Request)
  if not Request.bReuseActivePage and not self:_RegisterActivityQueries(Request) then
    self:CancelActivityPreparation("SourceUnavailable")
    return false
  end
  Request.WaitingList:StartCheck()
  if not self:EnsureActivityWidget(SubModuleName, ActivityData.UMGName, ActivityID, self._OnActivityResourceReady, self, Request, self, Request) then
    local _, Owner = self:GetLazyWidgetInfo(SubModuleName, ActivityData.UMGName)
    local ViewModel = Owner and Owner:GetViewModel()
    self:_OnActivityResourceReady(nil ~= ViewModel and nil ~= ViewModel:GetWidgetLuaObject(ActivityData.UMGName), Request)
  end
  self:_PumpActivityPreparation()
  return true
end

function s_CSM_AUI_ActivityUI_Main:_RegisterActivityQueries(Request)
  local Type = _SP.SystemFunctionController.Config.SystemFunctionType
  local SystemType = Request.ActivityData.ClientSystemType
  local SourceNames = self.SubModuleConfig.ActivityQuerySourcesBySystemType[SystemType]
  if not SourceNames then
    _SP.Logger.LogWarn("Activity preparation source missing SystemType:%s", tostring(SystemType))
    return false
  end
  SourceNames = _SP.CopyTable(SourceNames, {})
  if SystemType == Type.ActivityExposure then
    local ActivityTask = self:GetOtherSubModule("ActivityTask")
    for _, ExtraParam in ipairs(ActivityTask:GetActivityTaskExtraParams(Request.ActivityData.ActivityID) or {}) do
      if tonumber(ExtraParam.SystemFunctionType) == Type.AbyssEntrance then
        SourceNames[#SourceNames + 1] = "AbyssSystem"
        break
      end
    end
  end
  for _, SourceName in ipairs(SourceNames) do
    local SourceConfig = self.SubModuleConfig.ActivityQuerySources[SourceName]
    if not SourceConfig then
      return false
    end
    if "ActivityTask" == SourceName and not self.ActivityModule:IsActivityUnlocked(Request.ActivityData.ActivityID) and not self.ActivityModule:IsActivityFinished(Request.ActivityData.ActivityID) then
      Request.PreparedData.ActivityTask = true
    else
      local Module = self:GetOtherSubModule(SourceName)
      local Source = Module and Module:GetSubModuleSystem(SourceConfig.SystemName)
      if not Source then
        return false
      end
      local Query = {
        ActivityID = Request.ActivityData.ActivityID,
        Request = Request,
        Source = Source,
        SourceName = SourceName,
        Handle = Request.WaitingList:RegisterWaitingList(SourceName),
        Delegate = Source[SourceConfig.DelegateName]
      }
      Query.BindID = Query.Delegate:Register(self, self._OnActivityQueryFinished)
      Request.Queries[#Request.Queries + 1] = Query
    end
  end
  return true
end

function s_CSM_AUI_ActivityUI_Main:_PumpActivityPreparation()
  local Request = self._PendingPreparation
  if not Request or Request.bCommitting then
    return
  end
  for _, Query in ipairs(Request.Queries) do
    if not Query.bSent and not Query.Source:IsActivityQueryPending() then
      if _SP.NetWork:IsNetMode() and _SP.NetWork:GetConnectionState() ~= _SP.NetWork.ConnectionState.Established then
        return
      end
      Query.bSent = true
      _SP.Logger.LogFormat("[ActivityPageSwitch] QueryStart Session:%d Selection:%d ActivityID:%d Source:%s", Request.SessionSerial, Request.SelectionSerial, Query.ActivityID, Query.SourceName)
      if not Query.Source:PrepareActivityData(Query.ActivityID, Query) then
        self:CancelActivityPreparation("QueryRejected")
        return
      end
    end
    if self._PendingPreparation ~= Request then
      return
    end
  end
  Request.WaitingList:CheckAndExecuteWaitingList()
end

function s_CSM_AUI_ActivityUI_Main:_OnActivityResourceReady(bReady, Request)
  if self._PendingPreparation ~= Request then
    return
  end
  _SP.Logger.LogFormat("[ActivityPageSwitch] ResourceResult Session:%d Selection:%d ActivityID:%d Ready:%s", Request.SessionSerial, Request.SelectionSerial, Request.ActivityData.ActivityID, tostring(bReady))
  if not bReady then
    self:CancelActivityPreparation("ResourceFailed")
    return
  end
  Request.ResourceHandle:OnWaitingOver()
end

function s_CSM_AUI_ActivityUI_Main:_OnActivityQueryFinished(ActivityID, bSuccess, Query, PreparedData)
  if not (Query and self._PendingPreparation == Query.Request and Query.bSent) or ActivityID ~= Query.ActivityID or Query.bFinished then
    return
  end
  _SP.Logger.LogFormat("[ActivityPageSwitch] QueryResult Session:%d Selection:%d ActivityID:%d Source:%s Success:%s", Query.Request.SessionSerial, Query.Request.SelectionSerial, ActivityID, Query.SourceName, tostring(bSuccess))
  if not bSuccess then
    self:CancelActivityPreparation("QueryFailed")
    return
  end
  Query.bFinished = true
  if PreparedData then
    Query.Request.PreparedData[Query.SourceName] = PreparedData
  else
    Query.Request.PreparedData[Query.SourceName] = true
  end
  Query.Handle:OnWaitingOver()
end

function s_CSM_AUI_ActivityUI_Main:CancelActivityPreparation(Reason)
  local Request = self._PendingPreparation
  self._PendingPreparation = nil
  self:CancelActivityWidgetOpen(self)
  if "Committed" ~= Reason then
    for RequestOwner, OpenRequest in pairs(self.ActivityOpenRequests or {}) do
      if OpenRequest.CenterSessionSerial == self.ActivitySessionSerial then
        self.ActivityOpenRequests[RequestOwner] = nil
      end
    end
  end
  if not Request then
    return
  end
  self.OnActivityPreparationChangedUIDelegate:Broadcast(false)
  Request.WaitingList:StopCheck()
  Request.WaitingList:UnBindCallBack()
  for _, Query in ipairs(Request.Queries) do
    Query.Delegate:UnRegister(Query.BindID)
  end
  _SP.Logger.LogFormat("[ActivityPageSwitch] End Session:%d Selection:%d Current:%d Target:%d Reason:%s", Request.SessionSerial, Request.SelectionSerial, self.SelectActivityID, Request.ActivityData.ActivityID, Reason or "Canceled")
end

function s_CSM_AUI_ActivityUI_Main:_IsActivityPreparationValid(Request)
  local Index, bLimitTime = self:GetValidActivityIndex(Request.ActivityData.ActivityID)
  return self.bIsActive and self._PendingPreparation == Request and self.ActivitySessionSerial == Request.SessionSerial and self.ActivitySelectionSerial == Request.SelectionSerial and Index == Request.SelectIndex and bLimitTime == Request.bLimitTime
end

function s_CSM_AUI_ActivityUI_Main:_OnActivityPreparationReady(Request)
  if not self:_IsActivityPreparationValid(Request) then
    self:CancelActivityPreparation("InvalidTarget")
    return
  end
  Request.bCommitting = true
  local ActivityData = Request.ActivityData
  local ClientParams = {
    ActivityID = ActivityData.ActivityID,
    WidgetName = ActivityData.UMGName,
    TaskID = Request.TaskID
  }
  if not Request.bReuseActivePage then
    ClientParams.PreparedActivityData = Request.PreparedData
    self.SwitcherHandle:SetSystemFunctionActive({
      _SP.SystemFunctionController.Config.SystemFunctionType.ActivityMain
    })
  end
  self.SwitcherHandle:SetSwitcherParams(ActivityData.ClientSystemType, ClientParams)
  self.SwitcherHandle:SetSystemFunctionActive({
    _SP.SystemFunctionController.Config.SystemFunctionType.ActivityMain,
    ActivityData.ClientSystemType
  })
  if Request.SubModule:SetActivityID(ActivityData.ActivityID, Request.TaskID, ClientParams.PreparedActivityData) == false then
    self:CancelActivityPreparation("ActivationRejected")
    return
  end
  self:ResumeDeferredActivityDetail()
  local _, Owner = self:GetLazyWidgetInfo(Request.SubModuleName, ActivityData.UMGName)
  local ViewModel = Owner and Owner:GetViewModel()
  local Detail = ViewModel and ViewModel:GetWidgetLuaObject(ActivityData.UMGName)
  if self._PendingPreparation == Request and Detail and Detail.bIsShow then
    self:MountAndCommitActivityDetail(Detail, Detail.bActivityDetailCanNotFocus, "AlreadyShown")
  end
  local Handle = _SP.SystemFunctionController:RequestSystemFunctionHandle(ActivityData.ClientSystemType)
  if Handle then
    Handle:OnSystemFunctionActiveFinish()
  end
end

function s_CSM_AUI_ActivityUI_Main:CanMountActivityDetail(Detail)
  local Request = self._PendingPreparation
  if not Request then
    if not (self.bIsActive and not (self.SelectActivityID <= 0) and Detail and Detail.bIsShow) or not Detail.WidgetName then
      return false
    end
    local Selected = self:GetSelectActivityData()
    if not Selected or Selected.ActivityID ~= self.SelectActivityID or not self:_IsActivityPageActive(Selected, Detail.WidgetName) then
      return false
    end
    local SubModuleName = _SP.SystemFunctionController:GetSystemSubModuleName(Selected.ClientSystemType)
    if not SubModuleName then
      return false
    end
    local _, Owner = self:GetLazyWidgetInfo(SubModuleName, Detail.WidgetName)
    local ViewModel = Owner and Owner:GetViewModel()
    return nil ~= ViewModel and Detail.ParentSubModule == Owner and ViewModel:GetWidgetLuaObject(Detail.WidgetName) == Detail
  end
  local _, Owner = self:GetLazyWidgetInfo(Request.SubModuleName, Request.ActivityData.UMGName)
  local ViewModel = Owner and Owner:GetViewModel()
  return Request.bCommitting and self:_IsActivityPreparationValid(Request) and nil ~= Detail and Detail.WidgetName == Request.ActivityData.UMGName and Detail.ParentSubModule == Owner and nil ~= ViewModel and ViewModel:GetWidgetLuaObject(Detail.WidgetName) == Detail
end

local function DescribeActivityWidget(Widget)
  if not Widget then
    return "nil"
  end
  return string.format("%s(vis=%s,opacity=%.2f)", Widget:GetName(), tostring(Widget:GetVisibility()), Widget:GetRenderOpacity())
end

function s_CSM_AUI_ActivityUI_Main:ResumeDeferredActivityDetail()
  local Request = self._PendingPreparation
  if not Request or not Request.bCommitting then
    return
  end
  if Request.DeferredOpenRequest then
    local OpenRequest = Request.DeferredOpenRequest
    Request.DeferredOpenRequest = nil
    local CurrentOpenRequest = self.ActivityOpenRequests[OpenRequest.RequestOwner]
    if CurrentOpenRequest == OpenRequest then
      self:_OnActivityWidgetOpenReady(true, OpenRequest)
    elseif not CurrentOpenRequest then
      self:CancelActivityPreparation("OpenCanceled")
    end
    return
  end
  for _, OpenRequest in pairs(self.ActivityOpenRequests) do
    if OpenRequest.CenterSessionSerial == self.ActivitySessionSerial and OpenRequest.ReadyDetail and OpenRequest.ActivityID == Request.ActivityData.ActivityID and OpenRequest.WidgetName == Request.ActivityData.UMGName then
      self:_OnActivityWidgetOpenReady(true, OpenRequest)
      return
    end
  end
  if Request and Request.DeferredDetail then
    local Detail = Request.DeferredDetail
    Request.DeferredDetail = nil
    if not self:CanMountActivityDetail(Detail) then
      self:CancelActivityPreparation("InvalidTarget")
    elseif not Detail.bIsShow then
      self:CancelActivityPreparation("DetailHidden")
    else
      self:MountAndCommitActivityDetail(Detail, Detail.bActivityDetailCanNotFocus, "MainShown")
    end
  end
end

function s_CSM_AUI_ActivityUI_Main:_MountActivityDetail(Detail, bCanNotFocus)
  local Request = self._PendingPreparation
  if not self:CanMountActivityDetail(Detail) then
    return
  end
  local Controller = self.ViewModel and self.ViewModel:GetWidgetLuaObject("UMG_Activity_Main")
  if not Controller or not Controller.bIsShow then
    if Request then
      Request.DeferredDetail = Detail
    end
    return
  end
  local Main = Controller.WidgetBP
  local Slot = Main.Slot_ActivityContent
  local bRemounted = Detail.WidgetBP and Detail.WidgetBP:GetParent() ~= Slot
  if Slot and bRemounted and Slot:GetChildrenCount() > 0 then
    local PreviousController = _SP.UIManager:FindControllerByID(self.ViewModel:GetControllerIDByUserWidget(Slot:GetChildAt(0)))
    if PreviousController and PreviousController.bIsShow then
      PreviousController.ViewModel:CloseWidget(PreviousController.WidgetName)
    end
  end
  if not self:CanMountActivityDetail(Detail) then
    return
  end
  if not Controller:MountActivityDetail(Detail, bCanNotFocus) then
    _SP.Logger.LogWarn("[ActivityReturnDebug] MountFailed Widget=%s", tostring(Detail.WidgetName))
    if Request and self._PendingPreparation == Request then
      self:CancelActivityPreparation("MountFailed")
    end
    return false
  end
  return Controller, bRemounted
end

function s_CSM_AUI_ActivityUI_Main:MountAndCommitActivityDetail(Detail, bCanNotFocus, DebugSource)
  local Request = self._PendingPreparation
  if not Detail or not Detail.bIsShow then
    return
  end
  local Controller, bRemounted = self:_MountActivityDetail(Detail, bCanNotFocus)
  if not Controller then
    return
  end
  local Main = Controller.WidgetBP
  local Slot = Main.Slot_ActivityContent
  if DebugSource and bRemounted then
    DebugSource = "Remounted"
  end
  if not Request or self._PendingPreparation ~= Request then
    return
  end
  self.SelectNavigationContextId = bCanNotFocus and 1 or 0
  self.SelectActivityID = Request.ActivityData.ActivityID
  self.SelectActivityIndex = Request.SelectIndex
  self.bSelectLimitTime = Request.bLimitTime
  self._SelectTaskID = 0
  local Parent = Detail.WidgetBP:GetParent()
  local Top = Controller.CommonTop and Controller.CommonTop.WidgetBP
  _SP.Logger.LogFormat("[ActivityReturnDebug] Activity=%s Via=%s Main=%s Detail=%s Parent=%s Slot=%s ParentIsSlot=%s Panel_List=%s ListView=%s TabSwitch=%s CommonTop=%s CloseButton=%s", tostring(self.SelectActivityID), DebugSource or "AddChildToPanel", DescribeActivityWidget(Main), DescribeActivityWidget(Detail.WidgetBP), DescribeActivityWidget(Parent), DescribeActivityWidget(Slot), tostring(Parent == Slot), DescribeActivityWidget(Main:GetWidgetFromName("Panel_List")), DescribeActivityWidget(Main.Left_ListView_List_Item), DescribeActivityWidget(Main.TabSwitch), DescribeActivityWidget(Top), DescribeActivityWidget(Top and Top.WBP_Common_Btn_CloseGroup))
  self:CancelActivityPreparation("Committed")
  self.OnActivitySelectionCommittedUIDelegate:Broadcast()
end

function s_CSM_AUI_ActivityUI_Main:OnCurrencyAddClicked(ItemID, ActivityID)
  local ActivityData = self:GetSelectActivityData()
  if not (self.bIsActive and type(ActivityID) == "number" and not (ActivityID <= 0) and ActivityData) or ActivityData.ActivityID ~= ActivityID then
    _SP.Logger.LogWarn("Activity currency click rejected for stale activity ActivityID:%s ItemID:%s", tostring(ActivityID), tostring(ItemID))
    return
  end
  local bHasCurrency = false
  for _, Currency in ipairs(ActivityData.CurrencyList or {}) do
    if Currency.ItemID == ItemID then
      bHasCurrency = true
      break
    end
  end
  local CurrencyAddItemIDs = self.SubModuleConfig.CurrencyAddItemIDs
  if not bHasCurrency or ItemID ~= CurrencyAddItemIDs.PaidDiamond and ItemID ~= CurrencyAddItemIDs.BlindBoxCoin then
    _SP.Logger.LogWarn("Activity currency click rejected for unconfigured item ActivityID:%s ItemID:%s", tostring(ActivityID), tostring(ItemID))
    return
  end
  local SystemFunctionController = _SP.SystemFunctionController
  if not SystemFunctionController then
    _SP.Logger.LogWarn("Activity currency SystemFunctionController is nil ActivityID:%s ItemID:%s", tostring(ActivityID), tostring(ItemID))
    return
  end
  if ItemID == CurrencyAddItemIDs.PaidDiamond then
    SystemFunctionController:SwitchMutexGroup("StoreUI", SystemFunctionController.Config.SwitchReason.UserOperation, "active_reason", {
      _SP.DataManager.DataEnumTypeConfig.ChargeType.ChargeMoney,
      nil
    }, false)
    return
  end
  local SkinBlindBoxModule = self:GetOtherSubModule("SkinBlindBox")
  local PopupModule = self:GetOtherSubModule("Popup")
  if not (SkinBlindBoxModule and type(SkinBlindBoxModule.GetCoinExchangeMax) == "function" and PopupModule) or "function" ~= type(PopupModule.ShowCommonItemExchangePopup) then
    _SP.Logger.LogWarn("Activity currency exchange dependency unavailable ActivityID:%s ItemID:%s", tostring(ActivityID), tostring(ItemID))
    return
  end
  local Params = SkinBlindBoxModule:GetCoinExchangeMax(ActivityID)
  if type(Params) ~= "table" or Params.TargetItemID ~= CurrencyAddItemIDs.BlindBoxCoin or "number" ~= type(Params.SourceItemID) or Params.SourceItemID <= 0 or "number" ~= type(Params.MaxCount) then
    _SP.Logger.LogWarn("Activity currency exchange params invalid ActivityID:%s ItemID:%s", tostring(ActivityID), tostring(ItemID))
    return
  end
  if Params.MaxCount <= 0 then
    _SP.Logger.LogWarn("Activity currency exchange quota exhausted ActivityID:%s ItemID:%s", tostring(ActivityID), tostring(ItemID))
    return
  end
  self._CurrencyExchangeSourceItemID = Params.SourceItemID
  local ShowParams = {
    SourceItemID = Params.SourceItemID,
    TargetItemID = Params.TargetItemID,
    MaxCount = Params.MaxCount,
    DefaultCount = Params.DefaultCount,
    LuaObject = self,
    OnExchangeFail = self._OnCurrencyExchangeFailed
  }
  PopupModule:ShowCommonItemExchangePopup(ShowParams)
end

function s_CSM_AUI_ActivityUI_Main:_OnCurrencyExchangeFailed()
  local SourceItemID = self._CurrencyExchangeSourceItemID
  local Popup = self:GetOtherSubModule("Popup")
  if not Popup then
    _SP.Logger.LogWarn("Activity currency exchange failure Popup unavailable SourceItemID:%s", tostring(SourceItemID))
    return
  end
  local ItemTableReader = self:GetOtherSubModule("ItemTableReader")
  local ItemData = ItemTableReader and ItemTableReader:GetItemInfoById(SourceItemID)
  local NameID = ItemData and (ItemData.NameID or ItemData.Name)
  local ItemName = NameID and _SP.MultiLanguageManager:GetLanguageTransData(NameID) or ""
  local LocIDs = self.SubModuleConfig.LocIDs
  Popup:OnOpenDialog({
    title = _SP.MultiLanguageManager:GetLanguageTransData(LocIDs.CurrencyInsufficientTitle),
    content = _SP.MultiLanguageManager:TryGetLocalizedText(LocIDs.CurrencyRechargeConfirm, nil, ItemName),
    confirmCallBack = self._OnCurrencyRechargeConfirmed,
    cancelCallBack = self._OnCurrencyRechargeCancelled,
    luaObject = self
  })
end

function s_CSM_AUI_ActivityUI_Main:_OnCurrencyRechargeConfirmed()
  local SystemFunctionController = _SP.SystemFunctionController
  if not SystemFunctionController then
    _SP.Logger.LogWarn("Activity currency recharge SystemFunctionController is nil")
    return
  end
  SystemFunctionController:SwitchMutexGroup("StoreUI", SystemFunctionController.Config.SwitchReason.UserOperation, "active_reason", {
    _SP.DataManager.DataEnumTypeConfig.ChargeType.ChargeMoney,
    nil
  }, false)
end

function s_CSM_AUI_ActivityUI_Main:_OnCurrencyRechargeCancelled()
end

function s_CSM_AUI_ActivityUI_Main:_ResolveMainExposureSource(Params)
  local TrackSource = self.SubModuleConfig.TrackSource
  local TrackSourceByPreviousGroup = self.SubModuleConfig.TrackSourceByPreviousGroup or {}
  local ExplicitSource = Params and Params.ActiveParams and (not Params.ActiveParams.SystemJump or not Params.ActiveParams.SystemJump.Source) and Params.ActiveParams.ActivityMainEntry and Params.ActiveParams.ActivityMainEntry.Source
  if ExplicitSource then
    return ExplicitSource
  end
  local PreviousGroup = _SP.SystemFunctionController:GetAnotherSwitchingGroup("ActivityMainEntry")
  _SP.Logger.LogFormat("s_CSM_AUI_ActivityUI_Main:_ResolveMainExposureSource PreviousGroup = %s", tostring(PreviousGroup))
  if PreviousGroup and TrackSourceByPreviousGroup[PreviousGroup] then
    return TrackSourceByPreviousGroup[PreviousGroup]
  end
  return TrackSource.Unknown
end

function s_CSM_AUI_ActivityUI_Main:_GetActivityRedDotState(ActivityID)
  local TrackRedDot = self.SubModuleConfig.TrackRedDot
  if not (self.RedDotUIModule and ActivityID) or 0 == ActivityID then
    return TrackRedDot.None
  end
  local ConfigType = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType
  local bActive = self.RedDotUIModule:IsRedDotActive(ConfigType.ActivityCenter_Tab_Normal, ActivityID) or self.RedDotUIModule:IsRedDotActive(ConfigType.ActivityCenter_Tab_New, ActivityID) or self.RedDotUIModule:IsRedDotActive(ConfigType.ActivityCenter_Tab_Normal_Client, ActivityID)
  return bActive and TrackRedDot.Has or TrackRedDot.None
end

function s_CSM_AUI_ActivityUI_Main:_BuildActivityInfoJson(ActivityList)
  if not ActivityList or 0 == #ActivityList then
    return "[]"
  end
  local parts = {}
  for Index, ActivityData in ipairs(ActivityList) do
    local activity_id = tonumber(ActivityData.ActivityID) or 0
    local activity_type = tonumber(ActivityData.ActivityType) or 0
    local status = tonumber(ActivityData.ActivityState) or 0
    local red_dot = self:_GetActivityRedDotState(ActivityData.ActivityID)
    parts[#parts + 1] = string.format("{\"activity_id\":%d,\"activity_type\":%d,\"status\":%d,\"red_dot\":%d,\"row\":%d}", activity_id, activity_type, status, red_dot, Index)
  end
  return "[" .. table.concat(parts, ",") .. "]"
end

function s_CSM_AUI_ActivityUI_Main:TriggerMainExposureTrack()
  local StartUpArgs = self.StartUpArgs or {}
  local bLimitTime = StartUpArgs.bLimitTime
  local ActivityIndex = StartUpArgs.ActivityIndex or 1
  local DefaultList = bLimitTime and self.LimitTimeActivityList or self.UnLimitTimeActivityList
  local DefaultActivity = DefaultList and DefaultList[ActivityIndex]
  local AllActivityList = {}
  for _, ActivityData in ipairs(self.LimitTimeActivityList or {}) do
    AllActivityList[#AllActivityList + 1] = ActivityData
  end
  for _, ActivityData in ipairs(self.UnLimitTimeActivityList or {}) do
    AllActivityList[#AllActivityList + 1] = ActivityData
  end
  self:TrackDataReport_Activity_ActivityHomeExposure({
    source = self.MainExposureSource,
    default_activity_id = DefaultActivity and DefaultActivity.ActivityID or 0,
    default_activity_type = DefaultActivity and DefaultActivity.ActivityType or 0,
    activity_list = AllActivityList
  })
end

function s_CSM_AUI_ActivityUI_Main:TrackDataReport_Activity_ActivityHomeExposure(Params)
  Params = Params or {}
  local config = _SP.TrackSystem.Config
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.source = tostring(Params.source or "")
  event_data.action_id = tostring(_SP.TrackSystem:UpdateActionID("ActivityCenter"))
  event_data.activity_info = self:_BuildActivityInfoJson(Params.activity_list)
  event_data.activity_id = tostring(Params.default_activity_id or "")
  event_data.activity_type = tostring(Params.default_activity_type or "")
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.Activity, config.CategoryType.Activity, config.SubCategoryType.Activity_Home_Exposure, event_data)
end

function s_CSM_AUI_ActivityUI_Main:TrackDataReport_Activity_ActivityHomeClick(Params)
  Params = Params or {}
  local config = _SP.TrackSystem.Config
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.button_name = tostring(Params.button_name or "")
  event_data.action_id = tostring(_SP.TrackSystem:UpdateActionID("ActivityCenter"))
  event_data.activity_id = tostring(Params.activity_id or "")
  event_data.activity_type = tostring(Params.activity_type or "")
  event_data.red_dot = tostring(Params.red_dot or "")
  if Params.button_name == self.SubModuleConfig.TrackButtonName.ActivityTab then
    event_data.status = tostring(Params.status or "")
  end
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.Activity, config.CategoryType.Activity, config.SubCategoryType.Activity_Home_Click, event_data)
end

function s_CSM_AUI_ActivityUI_Main:TrackDataReport_Activity_ActivityExposure(Params)
  Params = Params or {}
  local config = _SP.TrackSystem.Config
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.activity_type = tostring(Params.activity_type or "")
  event_data.activity_id = tostring(Params.activity_id or "")
  event_data.action_id = tostring(_SP.TrackSystem:UpdateActionID(self.SubModuleConfig.TrackActionName))
  event_data.exposure_scene = tostring(Params.exposure_scene or "")
  event_data.red_dot = tostring(Params.red_dot or "")
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.Click, config.CategoryType.Activity, config.SubCategoryType.Activity_Exposure, event_data)
end

return s_CSM_AUI_ActivityUI_Main
