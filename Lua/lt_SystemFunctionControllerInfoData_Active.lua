local lt_SystemFunctionControllerInfoData_Active = {}

function lt_SystemFunctionControllerInfoData_Active:OnConstruct(ParentControllerInfo)
  self.ParentControllerInfo = ParentControllerInfo
  self.SystemFunctionType = self.ParentControllerInfo.SPSystemFunctionType
  self.ActiveInfoMap = {}
  self.ActiveParamsMap = {}
  self.ActiveParamsConstMap = _SP.SPUtil.MakeConst(self.ActiveParamsMap)
  self.DeActiveInfoMap = {}
  self.DeActiveParamsMap = {}
  self.DeActiveParamsConstMap = _SP.SPUtil.MakeConst(self.DeActiveParamsMap)
  self.bCurrentFunctionActive = false
  self.bCurrentFunctionActiveChange = false
end

function lt_SystemFunctionControllerInfoData_Active:SetActiveState(ActiveReason, ParamsTbl, SwitcherHandle)
  if self.ActiveInfoMap[ActiveReason] ~= nil then
    if self.ParentControllerInfo.ParentSubSystem.ParentSubModule:IsVerboseLog() then
      _SP.Logger.LogWithGFrameNumber("[SystemFunctionController] SystemFunctionControllerInfoData_Active:SetActiveState ActiveReason : %s is already active, FunctionType: %s", ActiveReason, tostring(self.SystemFunctionType))
    end
    return
  end
  local ActiveInfoTbl = self.ParentControllerInfo.ParentSubSystem:BorrowTempTable()
  ActiveInfoTbl.ActiveReason = ActiveReason
  ActiveInfoTbl.ActiveParams = ParamsTbl
  ActiveInfoTbl.SwitcherHandle = SwitcherHandle
  ActiveInfoTbl.ActiveStartTime = os.time()
  self.ActiveInfoMap[ActiveReason] = ActiveInfoTbl
  self.ActiveParamsMap[ActiveReason] = ParamsTbl
  self:OnRefreshActiveInfo()
end

function lt_SystemFunctionControllerInfoData_Active:StopActiveState(ActiveReason)
  if self.ActiveInfoMap[ActiveReason] == nil then
    if self.ParentControllerInfo.ParentSubSystem.ParentSubModule:IsVerboseLog() then
      _SP.Logger.LogWithGFrameNumber("[SystemFunctionController] SystemFunctionControllerInfoData_Active:StopActiveState ActiveReason : %s is not active, FunctionType: %s", ActiveReason, tostring(self.SystemFunctionType))
    end
    return
  end
  self.ParentControllerInfo.ParentSubSystem:ReturnTempTable(self.ActiveInfoMap[ActiveReason])
  self.ActiveInfoMap[ActiveReason] = nil
  self.ActiveParamsMap[ActiveReason] = nil
  self:OnRefreshActiveInfo()
end

function lt_SystemFunctionControllerInfoData_Active:SetDeActiveState(DeActiveReason, ParamsTbl, SwitcherHandle)
  if self.DeActiveInfoMap[DeActiveReason] ~= nil then
    if self.ParentControllerInfo.ParentSubSystem.ParentSubModule:IsVerboseLog() then
      _SP.Logger.LogWithGFrameNumber("[SystemFunctionController] SystemFunctionControllerInfoData_Active:SetDeActiveState DeActiveReason : %s is already DeActive, FunctionType: %s", DeActiveReason, tostring(self.SystemFunctionType))
    end
    return
  end
  local DeActiveInfoTbl = self.ParentControllerInfo.ParentSubSystem:BorrowTempTable()
  DeActiveInfoTbl.DeActiveReason = DeActiveReason
  DeActiveInfoTbl.ParamsTbl = ParamsTbl
  DeActiveInfoTbl.SwitcherHandle = SwitcherHandle
  DeActiveInfoTbl.DeActiveStartTime = os.time()
  self.DeActiveInfoMap[DeActiveReason] = DeActiveInfoTbl
  self.DeActiveParamsMap[DeActiveReason] = ParamsTbl
  self:OnRefreshActiveInfo()
end

function lt_SystemFunctionControllerInfoData_Active:StopDeActiveState(DeActiveReason)
  if self.DeActiveInfoMap[DeActiveReason] == nil then
    if self.ParentControllerInfo.ParentSubSystem.ParentSubModule:IsVerboseLog() then
      _SP.Logger.LogWithGFrameNumber("[SystemFunctionController] SystemFunctionControllerInfoData_Active:StopDeActiveState DeActiveReason : %s is not DeActive, FunctionType: %s", DeActiveReason, tostring(self.SystemFunctionType))
    end
    return
  end
  self.ParentControllerInfo.ParentSubSystem:ReturnTempTable(self.DeActiveInfoMap[DeActiveReason])
  self.DeActiveInfoMap[DeActiveReason] = nil
  self.DeActiveParamsMap[DeActiveReason] = nil
  self:OnRefreshActiveInfo()
end

function lt_SystemFunctionControllerInfoData_Active:OnRefreshActiveInfo()
  local bShouldBeActive = self:IsShouldActive()
  self:MarkAsFunctionActiveStateChange(bShouldBeActive ~= self.bCurrentFunctionActive)
end

function lt_SystemFunctionControllerInfoData_Active:IsShouldActive()
  local ActiveCount = _SP.CountOfTableValue(self.ActiveInfoMap)
  local DeActiveCount = _SP.CountOfTableValue(self.DeActiveInfoMap)
  local bIsActive = false
  if DeActiveCount > 0 then
    bIsActive = false
  elseif ActiveCount > 0 then
    bIsActive = true
  else
    bIsActive = false
  end
  return bIsActive
end

function lt_SystemFunctionControllerInfoData_Active:MarkAsFunctionActiveStateChange(Dirty)
  self.bCurrentFunctionActiveChange = Dirty
  self.ParentControllerInfo:MarkChanged()
end

function lt_SystemFunctionControllerInfoData_Active:GetIsMarkAsActiveChanged()
  return self.bCurrentFunctionActiveChange
end

function lt_SystemFunctionControllerInfoData_Active:ApplyActiveStateChanged()
  local NewActiveState = self:IsShouldActive()
  self.bCurrentFunctionActiveChange = false
  self.ParentControllerInfo:MarkChanged()
  if NewActiveState ~= self.bCurrentFunctionActive then
    self.bCurrentFunctionActive = NewActiveState
    return true, self.bCurrentFunctionActive
  end
  return true, self.bCurrentFunctionActive
end

function lt_SystemFunctionControllerInfoData_Active:BuildActiveParams(OutActiveParams)
  local SwitcherHandle
  for k, v in pairs(self.ActiveInfoMap) do
    if v.SwitcherHandle ~= nil then
      if nil == SwitcherHandle then
        SwitcherHandle = v.SwitcherHandle
      elseif SwitcherHandle ~= v.SwitcherHandle then
        _SP.Logger.LogWarn("[SystemFunctionController] lt_SystemFunctionControllerInfoData_Active:BuildActiveParams: Another switcher handle passed by active reason: %s", k)
      end
    end
  end
  for k, v in pairs(self.DeActiveInfoMap) do
    if v.SwitcherHandle ~= nil then
      if nil == SwitcherHandle then
        SwitcherHandle = v.SwitcherHandle
      elseif SwitcherHandle ~= v.SwitcherHandle then
        _SP.Logger.LogWarn("[SystemFunctionController] lt_SystemFunctionControllerInfoData_Active:BuildActiveParams: Another switcher handle passed by deactive reason: %s", k)
      end
    end
  end
  OutActiveParams.ActiveParams = self.ActiveParamsConstMap
  OutActiveParams.DeActiveParams = self.DeActiveParamsConstMap
  if nil ~= SwitcherHandle then
    OutActiveParams.SwitcherHandle = SwitcherHandle
    OutActiveParams.SwitcherParams = SwitcherHandle.SwitcherParams[self.SystemFunctionType]
  end
  return OutActiveParams
end

function lt_SystemFunctionControllerInfoData_Active:CollectActiveStateChangeInfo(ChangerHandle)
  local ActiveParams = self.ParentControllerInfo.ParentSubSystem:BorrowTempTable()
  self:BuildActiveParams(ActiveParams)
  ChangerHandle:CollectActiveStateChangeInfo(self:IsShouldActive(), ActiveParams)
end

return lt_SystemFunctionControllerInfoData_Active
