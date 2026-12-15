local SystemFunctionControllerInfoData_Load = {}

function SystemFunctionControllerInfoData_Load:OnConstruct(ParentControllerInfo)
  self.ParentControllerInfo = ParentControllerInfo
  self.SystemFunctionType = self.ParentControllerInfo.SPSystemFunctionType
  self.LoadInfoMap = {}
  self.LoadParamsMap = {}
  self.LoadParamsConstMap = _SP.SPUtil.MakeConst(self.LoadParamsMap)
  self.bCurrentFunctionLoaded = false
  self.bCurrentFunctionStartLoaded = false
  self.bCurrentFunctionLoadedStateChange = false
end

function SystemFunctionControllerInfoData_Load:SetLoadState(LoadReason, ParamsTbl, WaitingList, SwitcherHandle)
  if nil == WaitingList then
    _SP.Logger.LogWarn("[SystemFunctionController] SystemFunctionControllerInfoData_Load:SetLoadState WaitingList is nil")
    return
  end
  if nil ~= self.LoadInfoMap[LoadReason] then
    if self.ParentControllerInfo.ParentSubSystem.ParentSubModule:IsVerboseLog() then
      _SP.Logger.LogWarn("[SystemFunctionController] SystemFunctionControllerInfoData_Load:SetLoadState LoadReason : %s is already loaded, FunctionType: %s", LoadReason, tostring(self.SPSystemFunctionType))
    end
    return
  end
  local LoadInfoTbl = self.ParentControllerInfo.ParentSubSystem:BorrowTempTable()
  LoadInfoTbl.LoadReason = LoadReason
  LoadInfoTbl.LoadParams = ParamsTbl
  LoadInfoTbl.WaitingList = WaitingList
  LoadInfoTbl.SwitcherHandle = SwitcherHandle
  LoadInfoTbl.LoadStartTime = os.time()
  self.LoadInfoMap[LoadReason] = LoadInfoTbl
  self.LoadParamsMap[LoadReason] = ParamsTbl
  self:OnRefreshLoadInfo()
end

function SystemFunctionControllerInfoData_Load:StopLoadState(LoadReason)
  if self.LoadInfoMap[LoadReason] == nil then
    if self.ParentControllerInfo.ParentSubSystem.ParentSubModule:IsVerboseLog() then
      _SP.Logger.LogWarn("[SystemFunctionController] SystemFunctionControllerInfoData_Load:StopLoadState LoadReason : %s is not loaded, FunctionType: %s", LoadReason, tostring(self.SPSystemFunctionType))
    end
    return
  end
  self.ParentControllerInfo.ParentSubSystem:ReturnTempTable(self.LoadInfoMap[LoadReason])
  self.LoadInfoMap[LoadReason] = nil
  self.LoadParamsMap[LoadReason] = nil
  self:OnRefreshLoadInfo()
end

function SystemFunctionControllerInfoData_Load:OnRefreshLoadInfo()
  local bShouldBeLoaded = self:IsShouldLoaded()
  local bStartLoaded = self.bCurrentFunctionStartLoaded
  local bLoaded = self.bCurrentFunctionLoaded
  if bShouldBeLoaded ~= bStartLoaded then
    self:MarkAsFunctionLoadStateChange()
  end
end

function SystemFunctionControllerInfoData_Load:IsShouldLoaded()
  local LoadCount = _SP.CountOfTableValue(self.LoadInfoMap)
  return LoadCount > 0
end

function SystemFunctionControllerInfoData_Load:CollectLoadStateChangeInfo(ChangerHandle)
  local WaitingList, SwitcherHandle
  for k, v in pairs(self.LoadInfoMap) do
    if v.WaitingList ~= nil then
      if nil == WaitingList then
        WaitingList = v.WaitingList
      elseif WaitingList ~= v.WaitingList then
        _SP.Logger.LogWarn("[SystemFunctionController] SystemFunctionControllerInfoData_Load:CollectLoadStateChangeInfo: Another waiting list passed by load reason: %s", k)
      end
    end
    if nil ~= v.SwitcherHandle then
      if nil == SwitcherHandle then
        SwitcherHandle = v.SwitcherHandle
      elseif SwitcherHandle ~= v.SwitcherHandle then
        _SP.Logger.LogWarn("[SystemFunctionController] SystemFunctionControllerInfoData_Load:CollectLoadStateChangeInfo: Another switcher handle passed by load reason: %s", k)
      end
    end
  end
  ChangerHandle:CollectLoadStateChangeInfo(self:IsShouldLoaded(), self.LoadParamsConstMap, WaitingList, SwitcherHandle, nil ~= SwitcherHandle and SwitcherHandle.SwitcherParams[self.SystemFunctionType] or nil)
end

function SystemFunctionControllerInfoData_Load:MarkAsFunctionLoadStateChange()
  self.bCurrentFunctionLoadedStateChange = true
  self.ParentControllerInfo:MarkChanged()
end

function SystemFunctionControllerInfoData_Load:GetIsMarkAsLoadStateChanged()
  return self.bCurrentFunctionLoadedStateChange
end

function SystemFunctionControllerInfoData_Load:ApplyLoadStateChanged()
  local NewLoadState = self:IsShouldLoaded()
  self.bCurrentFunctionLoadedStateChange = false
  self.ParentControllerInfo:MarkChanged()
  if self.bCurrentFunctionStartLoaded ~= NewLoadState then
    self.bCurrentFunctionStartLoaded = NewLoadState
    return true, self.bCurrentFunctionStartLoaded
  end
  return false, self.bCurrentFunctionStartLoaded
end

return SystemFunctionControllerInfoData_Load
