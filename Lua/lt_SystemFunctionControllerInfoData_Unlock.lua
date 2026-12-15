local lt_SystemFunctionControllerInfoData_Unlock = {}

function lt_SystemFunctionControllerInfoData_Unlock:OnConstruct(ParentControllerInfo)
  self.ParentControllerInfo = ParentControllerInfo
  self.UnlockSource = {}
  local SystemFunctionConfig = _SP.SystemFunctionController.Config.SystemFunctionConfig[ParentControllerInfo.SPSystemFunctionType]
  if nil ~= SystemFunctionConfig and 1 == SystemFunctionConfig.DefaultUnlock then
    self.UnlockSource.Default = 1
    self.UnlockState = 1
  else
    self.UnlockState = 0
  end
  self.UnlockStateChanged = false
end

function lt_SystemFunctionControllerInfoData_Unlock:_UpdateUnlockState()
  local NewUnlockState = 1
  for Source, UnlockState in pairs(self.UnlockSource) do
    if 0 == UnlockState then
      NewUnlockState = 0
      break
    end
  end
  if self.UnlockState ~= NewUnlockState then
    self.UnlockState = NewUnlockState
    self.UnlockStateChanged = true
    self.ParentControllerInfo:MarkChanged()
  end
end

function lt_SystemFunctionControllerInfoData_Unlock:GetUnlockState(Source)
  if nil ~= Source then
    return self.UnlockSource[Source]
  end
  return self.UnlockState
end

function lt_SystemFunctionControllerInfoData_Unlock:SetUnlockState(UnlockState, Source)
  if type(UnlockState) ~= "number" or type(Source) ~= "string" or self.UnlockSource[Source] == UnlockState then
    return false
  end
  self.UnlockSource[Source] = UnlockState
  self:_UpdateUnlockState()
  return true
end

function lt_SystemFunctionControllerInfoData_Unlock:GetLockSources(OutLockSources)
  if nil == OutLockSources then
    OutLockSources = {}
  end
  for Source, UnlockState in pairs(self.UnlockSource) do
    if 0 == UnlockState then
      OutLockSources[#OutLockSources + 1] = Source
    end
  end
  return OutLockSources
end

function lt_SystemFunctionControllerInfoData_Unlock:GetUnlockSources(OutUnlockSources)
  if nil == OutUnlockSources then
    OutUnlockSources = {}
  end
  for Source, UnlockState in pairs(self.UnlockSource) do
    if 1 == UnlockState then
      OutUnlockSources[#OutUnlockSources + 1] = Source
    end
  end
  return OutUnlockSources
end

function lt_SystemFunctionControllerInfoData_Unlock:IsUnlockStateChanged()
  return self.UnlockStateChanged
end

function lt_SystemFunctionControllerInfoData_Unlock:CollectUnlockStateChangeInfo(ChangerHandle)
  ChangerHandle:CollectUnlockStateChangeInfo(1 == self.UnlockState, self.UnlockState)
end

function lt_SystemFunctionControllerInfoData_Unlock:ApplyUnlockStateChange()
  self.UnlockStateChanged = false
  self.ParentControllerInfo:MarkChanged()
  return true, 1 == self.UnlockState
end

return lt_SystemFunctionControllerInfoData_Unlock
