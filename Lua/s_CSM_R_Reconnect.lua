local s_CSM_R_Reconnect = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_R_Reconnect:OnConstruct()
  self.CurrentStep = self.SubModuleConfig.Step.Idle
  self.WaitingList = nil
  self.PendingFetches = {}
  self.PendingFetchCount = 0
  self.StepAccTime = 0
  self.DesiredSystemMap = {}
  self.NetHandlerList = {}
  self.PendingResponseNameByCmd = {}
  self.FetchResponseHandlerID = {}
  local TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")
  self.NetHandlerList[#self.NetHandlerList + 1] = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.EstablishPending, self, self.OnEstablishPending)
  self.NetHandlerList[#self.NetHandlerList + 1] = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.DisConnected, self, self.OnDisconnected)
  self.NetHandlerList[#self.NetHandlerList + 1] = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.ReconnectAck, self, self.OnReconnectAck)
end

function s_CSM_R_Reconnect:OnInitialize()
end

function s_CSM_R_Reconnect:OnUnInitialize()
  self:ResetFlow("OnUnInitialize")
  for _, HandlerID in ipairs(self.NetHandlerList) do
    _SP.NetWork:UnRegisterNetHandler(HandlerID)
  end
  self.NetHandlerList = {}
end

function s_CSM_R_Reconnect:OnCoreTick(DeltaTime)
  if self.CurrentStep == self.SubModuleConfig.Step.Idle then
    return
  end
  if self.WaitingList ~= nil then
    self.WaitingList:CheckAndExecuteWaitingList()
  end
  if self.CurrentStep == self.SubModuleConfig.Step.Idle then
    return
  end
  self.StepAccTime = self.StepAccTime + DeltaTime
  if self.StepAccTime > self.SubModuleConfig.StepTimeout then
    _SP.Logger.LogWarn("s_CSM_R_Reconnect:OnCoreTick step timeout, CurrentStep: %s, pending: %s", tostring(self.CurrentStep), self:DumpPendingFetches())
    self:AdvanceCurrentStep("Timeout")
  end
end

function s_CSM_R_Reconnect:OnEstablishPending(info)
  if not _SP.NetWork:IsNetMode() then
    _SP.NetWork:CompleteEstablishPending()
    return
  end
  if nil == info or info.NetEventType ~= "SessionResumed" then
    _SP.Logger.Log("s_CSM_R_Reconnect:OnEstablishPending skip NetEventType: %s", tostring(info and info.NetEventType))
    _SP.NetWork:CompleteEstablishPending()
    return
  end
  if self.CurrentStep ~= self.SubModuleConfig.Step.Idle then
    _SP.Logger.LogWarn("s_CSM_R_Reconnect:OnEstablishPending ignored because flow is already running, CurrentStep: %s", tostring(self.CurrentStep))
    return
  end
  _SP.Logger.LogWithGFrameNumber("s_CSM_R_Reconnect:OnEstablishPending start reconnect data fetch")
  self:StartStep(self.SubModuleConfig.Step.Basic)
end

function s_CSM_R_Reconnect:OnDisconnected()
  if self.CurrentStep ~= self.SubModuleConfig.Step.Idle then
    _SP.Logger.LogWarn("s_CSM_R_Reconnect:OnDisconnected abort running reconnect flow, CurrentStep: %s", tostring(self.CurrentStep))
    self:ResetFlow("Disconnected")
  end
end

function s_CSM_R_Reconnect:OnReconnectAck()
  self:ResetFlow("ReconnectAck")
end

function s_CSM_R_Reconnect:StartStep(Step)
  self.CurrentStep = Step
  self.StepAccTime = 0
  self:ClearWaitingList()
  self.WaitingList = require("Global/Common/WaitingList"):New()
  self.WaitingList:OnConstruct("ReconnectStep_" .. tostring(Step))
  self.WaitingList:BindCallBack(self, self.OnStepWaitingOver)
  self.WaitingList:StartCheck()
  if Step == self.SubModuleConfig.Step.Basic then
    self:StartBasicStep()
  elseif Step == self.SubModuleConfig.Step.Task then
    self:StartTaskStep()
  elseif Step == self.SubModuleConfig.Step.UI then
    self:StartUIStep()
  else
    self:FinishEstablishPending()
    return
  end
  if self.PendingFetchCount <= 0 then
    self:AdvanceCurrentStep("Empty")
  end
end

function s_CSM_R_Reconnect:OnStepWaitingOver()
  self:AdvanceCurrentStep("WaitingOver")
end

function s_CSM_R_Reconnect:AdvanceCurrentStep(Reason)
  local CurrentStep = self.CurrentStep
  _SP.Logger.LogWithGFrameNumber("s_CSM_R_Reconnect:AdvanceCurrentStep from %s reason: %s", tostring(CurrentStep), tostring(Reason))
  self:ClearStepFetchHandlers()
  self:ClearWaitingList()
  self.PendingFetches = {}
  self.PendingFetchCount = 0
  self.StepAccTime = 0
  if CurrentStep == self.SubModuleConfig.Step.Basic then
    self:StartStep(self.SubModuleConfig.Step.Task)
  elseif CurrentStep == self.SubModuleConfig.Step.Task then
    self:StartStep(self.SubModuleConfig.Step.UI)
  else
    self:FinishEstablishPending()
  end
end

function s_CSM_R_Reconnect:FinishEstablishPending()
  self:ResetFlow("Complete")
  local bSuccess = _SP.NetWork:CompleteEstablishPending()
  _SP.Logger.LogWithGFrameNumber("s_CSM_R_Reconnect:FinishEstablishPending CompleteEstablishPending: %s", tostring(bSuccess))
end

function s_CSM_R_Reconnect:ResetFlow(Reason)
  _SP.Logger.LogWithGFrameNumber("s_CSM_R_Reconnect:ResetFlow reason: %s", tostring(Reason))
  self:ClearStepFetchHandlers()
  self:ClearWaitingList()
  self:ClearDesiredSystems()
  self.PendingFetches = {}
  self.PendingFetchCount = 0
  self.StepAccTime = 0
  self.CurrentStep = self.SubModuleConfig.Step.Idle
end

function s_CSM_R_Reconnect:ClearStepFetchHandlers()
  if self.FetchResponseHandlerID ~= nil then
    for _, HandlerID in pairs(self.FetchResponseHandlerID) do
      _SP.NetWork:UnRegisterNetHandler(HandlerID)
    end
  end
  self.FetchResponseHandlerID = {}
  self.PendingResponseNameByCmd = {}
end

function s_CSM_R_Reconnect:ClearWaitingList()
  if self.WaitingList ~= nil then
    self.WaitingList:StopCheck()
    self.WaitingList:UnBindCallBack()
    self.WaitingList:EmptyWaitingList()
    self.WaitingList = nil
  end
end

function s_CSM_R_Reconnect:StartBasicStep()
  _SP.Logger.LogWithGFrameNumber("s_CSM_R_Reconnect:StartBasicStep")
  for _, FetchConfig in ipairs(self.SubModuleConfig.BasicFetchList) do
    self:StartFetch(FetchConfig)
  end
end

function s_CSM_R_Reconnect:StartTaskStep()
  _SP.Logger.LogWithGFrameNumber("s_CSM_R_Reconnect:StartTaskStep")
  self:StartFetch(self.SubModuleConfig.TaskFetch)
end

function s_CSM_R_Reconnect:StartUIStep()
  _SP.Logger.LogWithGFrameNumber("s_CSM_R_Reconnect:StartUIStep")
  for _, FetchConfig in ipairs(self.SubModuleConfig.EdgeFetchList) do
    self:StartFetch(FetchConfig)
  end
  self:StartOpenedUIFetches()
end

function s_CSM_R_Reconnect:StartFetch(FetchConfig)
  if nil == FetchConfig then
    return
  end
  local TargetSystem
  if nil ~= FetchConfig.SubModuleName then
    local TargetSubModule = self:GetOtherSubModule(FetchConfig.SubModuleName)
    if nil == TargetSubModule then
      _SP.Logger.Log("s_CSM_R_Reconnect:StartFetch skip %s, submodule %s not found", tostring(FetchConfig.Name), tostring(FetchConfig.SubModuleName))
      return
    end
    if nil ~= FetchConfig.SystemName then
      TargetSystem = TargetSubModule:GetSubModuleSystem(FetchConfig.SystemName)
      if nil == TargetSystem then
        _SP.Logger.Log("s_CSM_R_Reconnect:StartFetch skip %s, system %s not found", tostring(FetchConfig.Name), tostring(FetchConfig.SystemName))
        return
      end
    end
  end
  local FetchName = FetchConfig.Name
  if nil ~= self.PendingFetches[FetchName] then
    return
  end
  local WaitingKey = FetchConfig.WaitingKey or FetchName
  local bUseTargetWaiting = FetchConfig.UseTargetWaiting == true
  local WaitingHandle
  if not bUseTargetWaiting then
    WaitingHandle = self.WaitingList:RegisterWaitingList(WaitingKey)
    if nil == WaitingHandle then
      _SP.Logger.LogWarn("s_CSM_R_Reconnect:StartFetch register waiting failed: %s", tostring(FetchName))
      return
    end
  end
  self.PendingFetches[FetchName] = {
    Config = FetchConfig,
    Handle = WaitingHandle,
    WaitMsg = FetchConfig.WaitMsg,
    SkipPageComplete = true == FetchConfig.SkipPageComplete
  }
  self.PendingFetchCount = self.PendingFetchCount + 1
  local WaitMsg = FetchConfig.WaitMsg
  if nil == WaitMsg and nil ~= FetchConfig.WaitMsgName then
    local MsgType = _SP.MsgInfo.MsgType[FetchConfig.WaitMsgName]
    WaitMsg = MsgType and MsgType.cmd or nil
  end
  self.PendingFetches[FetchName].WaitMsg = WaitMsg
  if nil ~= WaitMsg and not bUseTargetWaiting then
    self.PendingResponseNameByCmd[WaitMsg] = FetchName
    if nil == self.FetchResponseHandlerID[WaitMsg] then
      self.FetchResponseHandlerID[WaitMsg] = _SP.NetWork:RegisterNetHandler(WaitMsg, self, self.OnPendingFetchMsg, WaitMsg)
    end
    self.PendingFetches[FetchName].WaitCmd = WaitMsg
  end
  _SP.Logger.LogWithGFrameNumber("s_CSM_R_Reconnect:StartFetch %s", tostring(FetchName))
  if nil ~= FetchConfig.RequestFunc then
    FetchConfig.RequestFunc()
    return
  end
  if nil == TargetSystem or nil == FetchConfig.RequestMethod then
    self:FinishFetch(FetchName, "NoRequest")
    return
  end
  local RequestFunc = TargetSystem[FetchConfig.RequestMethod]
  if type(RequestFunc) ~= "function" then
    _SP.Logger.LogWarn("s_CSM_R_Reconnect:StartFetch %s missing method %s", tostring(FetchName), tostring(FetchConfig.RequestMethod))
    self:FinishFetch(FetchName, "MissingMethod")
    return
  end
  if FetchConfig.PassWaitingList then
    RequestFunc(TargetSystem, self.WaitingList)
  elseif nil ~= FetchConfig.RequestArgs then
    RequestFunc(TargetSystem, nil, table.unpack(FetchConfig.RequestArgs))
  else
    RequestFunc(TargetSystem)
  end
end

function s_CSM_R_Reconnect:OnPendingFetchMsg(MsgInfo, WaitCmd)
  local FetchName = self.PendingResponseNameByCmd and self.PendingResponseNameByCmd[WaitCmd]
  if nil == FetchName then
    return
  end
  self:OnFetchResponse(FetchName, MsgInfo)
end

function s_CSM_R_Reconnect:OnFetchResponse(FetchName, MsgInfo)
  local FetchState = self.PendingFetches[FetchName]
  if nil == FetchState then
    return
  end
  if FetchState.SkipPageComplete and nil ~= MsgInfo and type(MsgInfo.page_cur) == "number" and "number" == type(MsgInfo.page_max) and MsgInfo.page_cur < MsgInfo.page_max then
    return
  end
  self:FinishFetch(FetchName, "Response")
end

function s_CSM_R_Reconnect:FinishFetch(FetchName, Reason)
  local FetchState = self.PendingFetches[FetchName]
  if nil == FetchState then
    return
  end
  _SP.Logger.LogWithGFrameNumber("s_CSM_R_Reconnect:FinishFetch %s reason: %s", tostring(FetchName), tostring(Reason))
  local WaitCmd = FetchState.WaitCmd
  self.PendingFetches[FetchName] = nil
  self.PendingFetchCount = math.max(0, self.PendingFetchCount - 1)
  if nil ~= WaitCmd and self.PendingResponseNameByCmd[WaitCmd] == FetchName then
    self.PendingResponseNameByCmd[WaitCmd] = nil
  end
  if nil ~= FetchState.Handle then
    FetchState.Handle:OnWaitingOver()
  end
end

function s_CSM_R_Reconnect:StartOpenedUIFetches()
  local SystemFunctionController = self:GetOtherSubModule("SystemFunctionController")
  if nil == SystemFunctionController then
    return
  end
  local SwitchController = SystemFunctionController:GetSubModuleSystem("SystemFunctionSwitchController")
  if nil == SwitchController then
    return
  end
  local CurrentGroups = SwitchController:GetCurrentGroups({}) or {}
  local DesiredSystemMap = {}
  for _, GroupName in ipairs(CurrentGroups) do
    local Context = SwitchController.CurrentContextMap and SwitchController.CurrentContextMap[GroupName]
    local GroupConfig = Context and Context.SystemFunctionGroupConfig
    local SystemTypeList = GroupConfig and GroupConfig.SystemTypeList or {}
    for _, SystemFunctionType in pairs(SystemTypeList) do
      DesiredSystemMap[SystemFunctionType] = true
      self:AddDesiredSystem(SystemFunctionType)
      self:StartSystemDataFetch(SystemFunctionType)
    end
  end
  local MainModule = self.ParentSubModule and self.ParentSubModule.MainModule
  local SubModules = MainModule and MainModule.SubModules or {}
  for _, SubModule in pairs(SubModules) do
    if nil ~= SubModule and true == SubModule.bCreatedViewModel then
      local ViewModel = SubModule:GetViewModel()
      if nil ~= ViewModel and nil ~= ViewModel.ControllerMap then
        for _, Controller in pairs(ViewModel.ControllerMap) do
          if nil ~= Controller and true == Controller.bIsShow then
            local SystemFunctionType = Controller.WidgetInfo and Controller.WidgetInfo.SystemFunctionType
            if nil ~= SystemFunctionType and true ~= DesiredSystemMap[SystemFunctionType] then
              DesiredSystemMap[SystemFunctionType] = true
              self:AddDesiredSystem(SystemFunctionType)
              self:StartSystemDataFetch(SystemFunctionType)
            end
          end
        end
      end
    end
  end
end

function s_CSM_R_Reconnect:AddDesiredSystem(SystemFunctionType)
  if nil == SystemFunctionType then
    return
  end
  if nil ~= self.DesiredSystemMap[SystemFunctionType] then
    return
  end
  local Handle = _SP.SystemFunctionController:RequestSystemFunctionHandle(SystemFunctionType)
  if nil == Handle then
    _SP.Logger.Log("s_CSM_R_Reconnect:AddDesiredSystem RequestSystemFunctionHandle failed, type: %s", tostring(SystemFunctionType))
    return
  end
  self.DesiredSystemMap[SystemFunctionType] = Handle
  _SP.Logger.LogWithGFrameNumber("s_CSM_R_Reconnect:AddDesiredSystem type: %s", tostring(SystemFunctionType))
end

function s_CSM_R_Reconnect:ClearDesiredSystems()
  self.DesiredSystemMap = {}
end

function s_CSM_R_Reconnect:StartSystemDataFetch(SystemFunctionType)
  local SystemFunctionController = self:GetOtherSubModule("SystemFunctionController")
  if nil == SystemFunctionController then
    return
  end
  local SubModuleName = SystemFunctionController:GetSystemSubModuleName(SystemFunctionType)
  if nil == SubModuleName then
    return
  end
  local TargetSubModule = self:GetOtherSubModule(SubModuleName)
  if nil == TargetSubModule then
    return
  end
  local FetchName = "UI_" .. tostring(SubModuleName)
  if nil ~= self.PendingFetches[FetchName] then
    return
  end
  local WaitingHandle = self.WaitingList:RegisterWaitingList(FetchName)
  if nil == WaitingHandle then
    return
  end
  self.PendingFetches[FetchName] = {Handle = WaitingHandle}
  self.PendingFetchCount = self.PendingFetchCount + 1
  _SP.Logger.LogWithGFrameNumber("s_CSM_R_Reconnect:StartSystemDataFetch submodule: %s", tostring(SubModuleName))
  local bRequested = false
  if type(TargetSubModule.RequestReconnectNetworkData) == "function" then
    TargetSubModule:RequestReconnectNetworkData(self.WaitingList)
    bRequested = true
  else
    local SystemList = TargetSubModule.SystemListConfig and TargetSubModule.SystemListConfig.value or {}
    for i = 1, #SystemList do
      local SubSystem = TargetSubModule:GetSubModuleSystem(SystemList[i].SystemName)
      if nil ~= SubSystem and type(SubSystem.RequestReconnectNetworkData) == "function" then
        SubSystem:RequestReconnectNetworkData(self.WaitingList)
        bRequested = true
      end
    end
  end
  if not bRequested then
    self:FinishFetch(FetchName, "NoUIRequest")
  end
end

function s_CSM_R_Reconnect:DumpPendingFetches()
  local Names = {}
  for Name, _ in pairs(self.PendingFetches) do
    Names[#Names + 1] = Name
  end
  return table.concat(Names, ",")
end

return s_CSM_R_Reconnect
