local SystemFunctionControllerInfoData_Enable = {}

function SystemFunctionControllerInfoData_Enable:OnConstruct(ParentControllerInfo)
  self.ParentControllerInfo = ParentControllerInfo
  self.SystemFunctionType = self.ParentControllerInfo.SPSystemFunctionType
  self.EnableInfoMap = {}
  self.EnableParamsMap = {}
  self.EnableParamsConstMap = _SP.SPUtil.MakeConst(self.EnableParamsMap)
  self.DisableInfoMap = {}
  self.DisableParamsMap = {}
  self.DisableParamsConstMap = _SP.SPUtil.MakeConst(self.DisableParamsMap)
  self.bCurrentFunctionEnable = true
  self.bCurrentFunctionEnableChange = false
  local SystemCfg = _SP.SystemFunctionController.Config.SystemFunctionConfig[self.SystemFunctionType]
  if SystemCfg and SystemCfg.DefaultEnable then
    self:SetEnable("Default", {})
  else
    self.bCurrentFunctionEnable = false
  end
end

function SystemFunctionControllerInfoData_Enable:SetEnable(EnableReason, ParamsTbl)
  if self.EnableInfoMap[EnableReason] ~= nil then
    if self.ParentControllerInfo.ParentSubSystem.ParentSubModule:IsVerboseLog() then
      _SP.Logger.LogWithGFrameNumber("[SystemFunctionController] SystemFunctionControllerInfoData_Enable:OnEnable EnableReason : %s is already enabled, FunctionType: %s", EnableReason, tostring(self.SystemFunctionType))
    end
    return
  end
  local EnableInfoTbl = self.ParentControllerInfo.ParentSubSystem:BorrowTempTable()
  EnableInfoTbl.EnableReason = EnableReason
  EnableInfoTbl.EnableParams = ParamsTbl
  EnableInfoTbl.EnableStartTime = os.time()
  self.EnableInfoMap[EnableReason] = EnableInfoTbl
  self.EnableParamsMap[EnableReason] = ParamsTbl
  local ParentModule = self.ParentControllerInfo.ParentSubSystem.ParentSubModule
  if ParentModule.bEnableDebug and "Default" ~= EnableReason then
    _SP.Logger.LogWithGFrameNumber("[SystemFunctionController] SystemFunctionControllerInfoData_Enable:SetEnable FunctionType: %s, EnableReason: %s", ParentModule:GetSystemFunctionName(self.SystemFunctionType), ParentModule:GetDisableSourceName(EnableReason))
  end
  self:OnRefreshDisableInfo()
end

function SystemFunctionControllerInfoData_Enable:OnStopEnable(EnableReason)
  if self.EnableInfoMap[EnableReason] == nil then
    if self.ParentControllerInfo.ParentSubSystem.ParentSubModule:IsVerboseLog() then
      _SP.Logger.LogWithGFrameNumber("[SystemFunctionController] SystemFunctionControllerInfoData_Enable:OnStopEnable EnableReason : %s is not enabled, FunctionType: %s", EnableReason, tostring(self.SystemFunctionType))
    end
    return
  end
  self.ParentControllerInfo.ParentSubSystem:ReturnTempTable(self.EnableInfoMap[EnableReason])
  self.EnableInfoMap[EnableReason] = nil
  self.EnableParamsMap[EnableReason] = nil
  local ParentModule = self.ParentControllerInfo.ParentSubSystem.ParentSubModule
  if ParentModule.bEnableDebug then
    _SP.Logger.LogWithGFrameNumber("[SystemFunctionController] SystemFunctionControllerInfoData_Enable:OnStopEnable FunctionType: %s, EnableReason: %s", ParentModule:GetSystemFunctionName(self.SystemFunctionType), ParentModule:GetDisableSourceName(EnableReason))
  end
  self:OnRefreshDisableInfo()
end

function SystemFunctionControllerInfoData_Enable:SetDisable(DisableReason, ParamsTbl)
  if self.DisableInfoMap[DisableReason] ~= nil then
    if self.ParentControllerInfo.ParentSubSystem.ParentSubModule:IsVerboseLog() then
      _SP.Logger.LogWithGFrameNumber("[SystemFunctionController] SystemFunctionControllerInfoData_Enable:SetDisable DisableReason : %s is already disabled, FunctionType: %s", DisableReason, tostring(self.SystemFunctionType))
    end
    return
  end
  local DisableInfoTbl = self.ParentControllerInfo.ParentSubSystem:BorrowTempTable()
  DisableInfoTbl.DisableReason = DisableReason
  DisableInfoTbl.DisableParams = ParamsTbl
  DisableInfoTbl.DisableStartTime = os.time()
  self.DisableInfoMap[DisableReason] = DisableInfoTbl
  self.DisableParamsMap[DisableReason] = ParamsTbl
  local ParentModule = self.ParentControllerInfo.ParentSubSystem.ParentSubModule
  if ParentModule.bEnableDebug and "Default" ~= DisableReason then
    _SP.Logger.LogWithGFrameNumber("[SystemFunctionController] SystemFunctionControllerInfoData_Enable:SetDisable FunctionType: %s, DisableReason: %s", ParentModule:GetSystemFunctionName(self.SystemFunctionType), ParentModule:GetDisableSourceName(DisableReason))
  end
  self:OnRefreshDisableInfo()
end

function SystemFunctionControllerInfoData_Enable:OnStopDisable(DisableReason)
  if self.DisableInfoMap[DisableReason] == nil then
    if self.ParentControllerInfo.ParentSubSystem.ParentSubModule:IsVerboseLog() then
      _SP.Logger.LogWithGFrameNumber("[SystemFunctionController] SystemFunctionControllerInfoData_Enable:OnStopDisable DisableReason : %s is not disabled, FunctionType: %s", DisableReason, tostring(self.SystemFunctionType))
    end
    return
  end
  self.ParentControllerInfo.ParentSubSystem:ReturnTempTable(self.DisableInfoMap[DisableReason])
  self.DisableInfoMap[DisableReason] = nil
  self.DisableParamsMap[DisableReason] = nil
  local ParentModule = self.ParentControllerInfo.ParentSubSystem.ParentSubModule
  if ParentModule.bEnableDebug then
    _SP.Logger.LogWithGFrameNumber("[SystemFunctionController] SystemFunctionControllerInfoData_Enable:OnStopDisable FunctionType: %s, DisableReason: %s", ParentModule:GetSystemFunctionName(self.SystemFunctionType), ParentModule:GetDisableSourceName(DisableReason))
  end
  self:OnRefreshDisableInfo()
end

function SystemFunctionControllerInfoData_Enable:IsDisableByReason(DisableReason)
  return self.DisableInfoMap[DisableReason] ~= nil
end

function SystemFunctionControllerInfoData_Enable:GetDisableInfoMap()
  return self.DisableInfoMap
end

function SystemFunctionControllerInfoData_Enable:OnRefreshDisableInfo()
  local bIsEnable = self:IsCurrentEnable()
  self:CheckEnableStateChange(bIsEnable)
end

function SystemFunctionControllerInfoData_Enable:GetIsMarkAsEnableChanged()
  return self.bCurrentFunctionEnableChange
end

function SystemFunctionControllerInfoData_Enable:MarkAsFunctionEnableStateChange()
  self.bCurrentFunctionEnableChange = true
  self.ParentControllerInfo:MarkChanged()
end

function SystemFunctionControllerInfoData_Enable:CheckEnableStateChange(NewEnableState)
  if NewEnableState ~= self.bCurrentFunctionEnable then
    self:MarkAsFunctionEnableStateChange()
  end
end

function SystemFunctionControllerInfoData_Enable:CollectEnableStateChangeInfo(ChangerHandle)
  ChangerHandle:CollectEnableStateChangeInfo(self:IsCurrentEnable(), self.EnableParamsConstMap, self.DisableParamsConstMap)
end

function SystemFunctionControllerInfoData_Enable:ApplyEnableStateChange()
  local NewEnableState = self:IsCurrentEnable()
  self.bCurrentFunctionEnableChange = false
  self.ParentControllerInfo:MarkChanged()
  self.bCurrentFunctionEnable = NewEnableState
  return true, self.bCurrentFunctionEnable
end

function SystemFunctionControllerInfoData_Enable:IsCurrentEnable()
  local DisableCount = _SP.CountOfTableValue(self.DisableInfoMap)
  local EnableCount = _SP.CountOfTableValue(self.EnableInfoMap)
  local bIsEnable = false
  if DisableCount > 0 then
    bIsEnable = false
  elseif EnableCount > 0 then
    bIsEnable = true
  else
    bIsEnable = false
  end
  if bIsEnable ~= self.bCurrentFunctionEnable then
  end
  return bIsEnable
end

function SystemFunctionControllerInfoData_Enable:GetFunctionHaveBeDisabled()
  local DisableCount = _SP.CountOfTableValue(self.DisableInfoMap)
  if DisableCount > 0 then
    return true
  end
  return false
end

return SystemFunctionControllerInfoData_Enable
