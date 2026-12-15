local lt_SystemFunctionStateChangerHandle = {}

function lt_SystemFunctionStateChangerHandle:OnConstruct(SystemFunctionType, InfoCenterSystem)
  self.SystemFunctionType = SystemFunctionType
  self.InfoCenterSystem = InfoCenterSystem
end

function lt_SystemFunctionStateChangerHandle:CollectUnlockStateChangeInfo(bIsUnlock, UnlockState)
  local ParamsTable = self.ParamsTblList_Unlock or self.InfoCenterSystem:BorrowTempTable()
  ParamsTable.IsUnlock = bIsUnlock
  ParamsTable.UnlockState = UnlockState
  self.bIsUnlock = bIsUnlock
  self.ParamsTblList_Unlock = ParamsTable
  self.bStateChanged_Unlock = true
end

function lt_SystemFunctionStateChangerHandle:ApplyUnlockStateChange_Internal()
  self.InfoCenterSystem:OnSystemFunctionUnlockStateChange(self.SystemFunctionType, self.bIsUnlock, self.ParamsTblList_Unlock)
  self.InfoCenterSystem:ReturnTempTable(self.ParamsTblList_Unlock)
  self.ParamsTblList_Unlock = nil
end

function lt_SystemFunctionStateChangerHandle:CollectEnableStateChangeInfo(bIsEnable, EnableParams, DisableParams)
  local ParamsTable = self.ParamsTblList_Enable or self.InfoCenterSystem:BorrowTempTable()
  ParamsTable.EnableParams = EnableParams
  ParamsTable.DisableParams = DisableParams
  self.bIsEnable = bIsEnable
  self.ParamsTblList_Enable = ParamsTable
  self.bStateChanged_Enable = true
end

function lt_SystemFunctionStateChangerHandle:ApplyEnableStateChange_Internal()
  self.InfoCenterSystem:OnSystemFunctionEnableStateChange(self.SystemFunctionType, self.bIsEnable, self.ParamsTblList_Enable)
  self.InfoCenterSystem:ReturnTempTable(self.ParamsTblList_Enable)
  self.ParamsTblList_Enable = nil
end

function lt_SystemFunctionStateChangerHandle:CollectLoadStateChangeInfo(bIsLoad, LoadParams, WaitingList, SwitcherHandle, SwitcherParams)
  local ParamsTable = self.ParamsTblList_Load or self.InfoCenterSystem:BorrowTempTable()
  ParamsTable.LoadParams = LoadParams
  ParamsTable.WaitingList = WaitingList
  ParamsTable.SwitcherHandle = SwitcherHandle
  ParamsTable.SwitcherParams = SwitcherParams
  self.bIsLoad = bIsLoad
  self.ParamsTblList_Load = ParamsTable
  self.bStateChanged_Load = true
end

function lt_SystemFunctionStateChangerHandle:ApplyLoadStateChange_Internal()
  self.InfoCenterSystem:OnSystemFunctionLoadStateChange(self.SystemFunctionType, self.bIsLoad, self.ParamsTblList_Load, self.ParamsTblList_Load.WaitingList)
  self.InfoCenterSystem:ReturnTempTable(self.ParamsTblList_Load)
  self.ParamsTblList_Load = nil
end

function lt_SystemFunctionStateChangerHandle:CollectActiveStateChangeInfo(bIsActive, ParamsTblList)
  self.bIsActive = bIsActive
  self.ParamsTblList_Active = ParamsTblList
  self.bStateChanged_Active = true
end

function lt_SystemFunctionStateChangerHandle:ApplyActiveStateChange_Internal()
  self.InfoCenterSystem:OnSystemFunctionActiveStateChange(self.SystemFunctionType, self.bIsActive, self.ParamsTblList_Active)
  self.InfoCenterSystem:ReturnTempTable(self.ParamsTblList_Active)
  self.ParamsTblList_Active = nil
end

return lt_SystemFunctionStateChangerHandle
