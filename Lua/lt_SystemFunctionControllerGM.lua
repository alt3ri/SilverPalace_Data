local SystemFunctionControllerGM = {}

function SystemFunctionControllerGM:OnConstruct(SystemFunctionInfoCenter)
  self.SystemFunctionInfoCenter = SystemFunctionInfoCenter
  self._ObserverInfoMap = {}
  self._TableMaxDeep = 3
end

function SystemFunctionControllerGM:GetSystemFunctionName(SystemFunctionType)
  local SystemFunctionName = _SP.FindValueKeyInTbl(_SP.SystemFunctionController.Config.SystemFunctionType, SystemFunctionType)
  return nil ~= SystemFunctionName and string.format("%s(%d)", SystemFunctionName, SystemFunctionType) or nil
end

function SystemFunctionControllerGM:PrintSimpleInfo(SystemFunctionType)
  if type(SystemFunctionType) ~= "number" then
    _SP.Logger.LogWarn("[SystemFunctionControllerGM] Param 1 is SystemFunctionType !")
    return
  end
  local SystemFunctionName = self:GetSystemFunctionName(SystemFunctionType)
  if nil == SystemFunctionName then
    _SP.Logger.LogWarn("[SystemFunctionControllerGM] Invalid SystemFunctionType = %q !", SystemFunctionType)
    return
  end
  local FunctionInfo = self.SystemFunctionInfoCenter:FindFunctionInfo(SystemFunctionType)
  if nil == FunctionInfo then
    _SP.Logger.LogWarn("[SystemFunctionControllerGM] SystemFunctionControllerInfo not found by SystemFunctionType = %q !", SystemFunctionName)
    return
  end
  _SP.Logger.LogFormat("[SystemFunctionControllerGM] System: %s, Valid: %q, Unlock: %q, Enable: %q, Load: %q, Active: %q", SystemFunctionName, FunctionInfo.IsValid, FunctionInfo:IsUnlock(), FunctionInfo:CheckCurrentIsEnable(), FunctionInfo:IsCurrentLoad(), FunctionInfo:IsCurrentActive())
end

function SystemFunctionControllerGM:PrintAllSimpleInfo()
  local TypeDecoderSystem = self.SystemFunctionInfoCenter:GetSubModuleOtherSystem("TypeDecoderSystem")
  if not TypeDecoderSystem then
    _SP.Logger.LogWarn("[SystemFunctionControllerGM] TypeDecoderSystem not found !")
    return
  end
  local FunctionTypeArray = TypeDecoderSystem:GetAllFunctionType()
  FunctionTypeArray:ForEach(function(index, SystemFunctionType)
    self:PrintSimpleInfo(SystemFunctionType)
  end)
end

function SystemFunctionControllerGM:PrintDetailInfo(SystemFunctionType)
  if type(SystemFunctionType) ~= "number" then
    _SP.Logger.LogWarn("[SystemFunctionControllerGM] Param 1 is SystemFunctionType !")
    return
  end
  local SystemFunctionName = self:GetSystemFunctionName(SystemFunctionType)
  if nil == SystemFunctionName then
    _SP.Logger.LogWarn("[SystemFunctionControllerGM] Invalid SystemFunctionType = %q !", SystemFunctionType)
    return
  end
  local FunctionInfo = self.SystemFunctionInfoCenter:FindFunctionInfo(SystemFunctionType)
  if nil == FunctionInfo then
    _SP.Logger.LogWarn("[SystemFunctionControllerGM] SystemFunctionControllerInfo not found by SystemFunctionType = %q !", SystemFunctionName)
    return
  end
  local SectionList = {}
  SectionList[#SectionList + 1] = string.format(">>>>> Valid: %q", FunctionInfo.IsValid)
  SectionList[#SectionList + 1] = string.format(">>>>> Unlock: %q", FunctionInfo:IsUnlock())
  for UnlockSource, UnlockState in pairs(FunctionInfo.FunctionUnlockData.UnlockSource) do
    SectionList[#SectionList + 1] = string.format("UnlockSource = %s, UnlockState = %s", UnlockSource, tostring(UnlockState))
  end
  SectionList[#SectionList + 1] = string.format(">>>>> Enable: %q", FunctionInfo:CheckCurrentIsEnable())
  for EnableReason, EnableInfo in pairs(FunctionInfo.FunctionEnableData.EnableInfoMap) do
    SectionList[#SectionList + 1] = string.format("EnableReason = %s, EnableParams = %s", EnableReason, type(EnableInfo.ParamsTbl) == "table" and _SP.TableToString(EnableInfo.ParamsTbl, self._TableMaxDeep) or tostring(EnableInfo.ParamsTbl))
  end
  for DisableReason, DisableInfo in pairs(FunctionInfo.FunctionEnableData.DisableInfoMap) do
    SectionList[#SectionList + 1] = string.format("DisableReason = %s, DisableParams = %s", DisableReason, type(DisableInfo.ParamsTbl) == "table" and _SP.TableToString(DisableInfo.ParamsTbl, self._TableMaxDeep) or tostring(DisableInfo.ParamsTbl))
  end
  SectionList[#SectionList + 1] = string.format(">>>>> Load: %q", FunctionInfo:IsCurrentLoad())
  for LoadReason, LoadInfo in pairs(FunctionInfo.FunctionLoadData.LoadInfoMap) do
    SectionList[#SectionList + 1] = string.format("LoadReason = %s, LoadParams = %s", LoadReason, type(LoadInfo.ParamsTbl) == "table" and _SP.TableToString(LoadInfo.ParamsTbl, self._TableMaxDeep) or tostring(LoadInfo.ParamsTbl))
  end
  SectionList[#SectionList + 1] = string.format(">>>>> Active: %q", FunctionInfo:IsCurrentActive())
  for ActiveReason, ActiveInfo in pairs(FunctionInfo.FunctionActiveData.ActiveInfoMap) do
    SectionList[#SectionList + 1] = string.format("ActiveReason = %s, ActiveParams = %s", ActiveReason, type(ActiveInfo.ParamsTbl) == "table" and _SP.TableToString(ActiveInfo.ParamsTbl, self._TableMaxDeep) or tostring(ActiveInfo.ParamsTbl))
  end
  for DeActiveReason, DeActiveInfo in pairs(FunctionInfo.FunctionActiveData.DeActiveInfoMap) do
    SectionList[#SectionList + 1] = string.format("DeActiveReason = %s, DeActiveParams = %s", DeActiveReason, type(DeActiveInfo.ParamsTbl) == "table" and _SP.TableToString(DeActiveInfo.ParamsTbl, self._TableMaxDeep) or tostring(DeActiveInfo.ParamsTbl))
  end
  local ObserverHandle = self.SystemFunctionInfoCenter:FindObserverHandle(SystemFunctionType)
  if nil ~= ObserverHandle and ObserverHandle:HasObserverParams() then
    SectionList[#SectionList + 1] = string.format(">>>>> Observer:\r\n%s", _SP.TableToString(ObserverHandle:GetAllObserverParams(), self._TableMaxDeep))
  end
  _SP.Logger.LogFormat("------------------------- %s -------------------------\r\n%s", SystemFunctionName, table.concat(SectionList, "\r\n"))
end

function SystemFunctionControllerGM:PrintAllDetailInfo()
  local TypeDecoderSystem = self.SystemFunctionInfoCenter:GetSubModuleOtherSystem("TypeDecoderSystem")
  if not TypeDecoderSystem then
    _SP.Logger.LogWarn("[SystemFunctionControllerGM] TypeDecoderSystem not found !")
    return
  end
  local FunctionTypeArray = TypeDecoderSystem:GetAllFunctionType()
  FunctionTypeArray:ForEach(function(index, SystemFunctionType)
    self:PrintDetailInfo(SystemFunctionType)
  end)
end

function SystemFunctionControllerGM:RegisterObserver(SystemFunctionType)
  if type(SystemFunctionType) ~= "number" then
    _SP.Logger.LogWarn("[SystemFunctionControllerGM][RegisterObserver] Param 1 is SystemFunctionType !")
    return
  end
  local SystemFunctionName = self:GetSystemFunctionName(SystemFunctionType)
  if nil == SystemFunctionName then
    _SP.Logger.LogWarn("[SystemFunctionControllerGM][RegisterObserver] Invalid SystemFunctionType = %q !", SystemFunctionType)
    return
  end
  if nil ~= self._ObserverInfoMap[SystemFunctionType] then
    _SP.Logger.LogFormat("[SystemFunctionControllerGM][RegisterObserver] System %s already registered !", SystemFunctionName)
    return
  end
  local ObserverHandle = self.SystemFunctionInfoCenter:RequestSystemObserverHandle(SystemFunctionType)
  local LockBindID = ObserverHandle:RegisterOnSystemFunctionLock(self, self._OnSystemLock)
  local UnLockBindID = ObserverHandle:RegisterOnSystemFunctionUnLock(self, self._OnSystemUnLock)
  local EnableBindID = ObserverHandle:RegisterOnSystemFunctionEnable(self, self._OnSystemEnable)
  local DisableBindID = ObserverHandle:RegisterOnSystemFunctionDisable(self, self._OnSystemDisable)
  local LoadBindID = ObserverHandle:RegisterOnSystemFunctionLoad(self, self._OnSystemLoad)
  local UnLoadBindID = ObserverHandle:RegisterOnSystemFunctionUnLoad(self, self._OnSystemUnLoad)
  local ActiveBindID = ObserverHandle:RegisterOnSystemFunctionActive(self, self._OnSystemActive)
  local DeActiveBindID = ObserverHandle:RegisterOnSystemFunctionDeActive(self, self._OnSystemDeActive)
  local SwitchStartBindID = ObserverHandle:RegisterOnSystemFunctionSwitchStart(self, self._OnSystemSwitchStart)
  local SwitchBeforeStepBindID = ObserverHandle:RegisterOnSystemFunctionSwitchBeforeStep(self, self._OnSystemSwitchBeforeStep)
  local SwitchAfterStepBindID = ObserverHandle:RegisterOnSystemFunctionSwitchAfterStep(self, self._OnSystemSwitchAfterStep)
  local SwitchFinishBindID = ObserverHandle:RegisterOnSystemFunctionSwitchFinish(self, self._OnSystemSwitchFinish)
  self._ObserverInfoMap[SystemFunctionType] = {
    ObserverHandle = ObserverHandle,
    LockBindID = LockBindID,
    UnLockBindID = UnLockBindID,
    EnableBindID = EnableBindID,
    DisableBindID = DisableBindID,
    LoadBindID = LoadBindID,
    UnLoadBindID = UnLoadBindID,
    ActiveBindID = ActiveBindID,
    DeActiveBindID = DeActiveBindID,
    SwitchStartBindID = SwitchStartBindID,
    SwitchBeforeStepBindID = SwitchBeforeStepBindID,
    SwitchAfterStepBindID = SwitchAfterStepBindID,
    SwitchFinishBindID = SwitchFinishBindID
  }
  _SP.Logger.LogFormat("[SystemFunctionControllerGM][RegisterObserver] %s", SystemFunctionName)
end

function SystemFunctionControllerGM:RegisterAllObserver()
  local TypeDecoderSystem = self.SystemFunctionInfoCenter:GetSubModuleOtherSystem("TypeDecoderSystem")
  if not TypeDecoderSystem then
    _SP.Logger.LogWarn("[SystemFunctionControllerGM][RegisterAllObserver] TypeDecoderSystem not found !")
    return
  end
  local FunctionTypeArray = TypeDecoderSystem:GetAllFunctionType()
  FunctionTypeArray:ForEach(function(index, SystemFunctionType)
    self:RegisterObserver(SystemFunctionType)
  end)
end

function SystemFunctionControllerGM:UnRegisterObserver(SystemFunctionType)
  if type(SystemFunctionType) ~= "number" then
    _SP.Logger.LogWarn("[SystemFunctionControllerGM][UnRegisterObserver] Param 1 is SystemFunctionType !")
    return
  end
  local SystemFunctionName = self:GetSystemFunctionName(SystemFunctionType)
  if nil == SystemFunctionName then
    _SP.Logger.LogWarn("[SystemFunctionControllerGM][UnRegisterObserver] Invalid SystemFunctionType = %q !", SystemFunctionType)
    return
  end
  local ObserverInfo = self._ObserverInfoMap[SystemFunctionType]
  if nil == ObserverInfo then
    _SP.Logger.LogFormat("[SystemFunctionControllerGM][UnRegisterObserver] System %s not registered yet !", SystemFunctionName)
    return
  end
  local ObserverHandle = ObserverInfo.ObserverHandle
  ObserverHandle:UnRegisterOnSystemFunctionLock(ObserverInfo.LockBindID)
  ObserverHandle:UnRegisterOnSystemFunctionUnLock(ObserverInfo.UnLockBindID)
  ObserverHandle:UnRegisterOnSystemFunctionEnable(ObserverInfo.EnableBindID)
  ObserverHandle:UnRegisterOnSystemFunctionDisable(ObserverInfo.DisableBindID)
  ObserverHandle:UnRegisterOnSystemFunctionLoad(ObserverInfo.LoadBindID)
  ObserverHandle:UnRegisterOnSystemFunctionUnLoad(ObserverInfo.UnLoadBindID)
  ObserverHandle:UnRegisterOnSystemFunctionActive(ObserverInfo.ActiveBindID)
  ObserverHandle:UnRegisterOnSystemFunctionDeActive(ObserverInfo.DeActiveBindID)
  ObserverHandle:UnRegisterOnSystemFunctionSwitchStart(ObserverInfo.SwitchStartBindID)
  ObserverHandle:UnRegisterOnSystemFunctionSwitchBeforeStep(ObserverInfo.SwitchBeforeStepBindID)
  ObserverHandle:UnRegisterOnSystemFunctionSwitchAfterStep(ObserverInfo.SwitchAfterStepBindID)
  ObserverHandle:UnRegisterOnSystemFunctionSwitchFinish(ObserverInfo.SwitchFinishBindID)
  self._ObserverInfoMap[SystemFunctionType] = nil
end

function SystemFunctionControllerGM:UnRegisterAllObserver()
  local TypeDecoderSystem = self.SystemFunctionInfoCenter:GetSubModuleOtherSystem("TypeDecoderSystem")
  if not TypeDecoderSystem then
    _SP.Logger.LogWarn("[SystemFunctionControllerGM] TypeDecoderSystem not found !")
    return
  end
  local FunctionTypeArray = TypeDecoderSystem:GetAllFunctionType()
  FunctionTypeArray:ForEach(function(index, SystemFunctionType)
    self:UnRegisterObserver(SystemFunctionType)
  end)
end

function SystemFunctionControllerGM:_OnSystemLock(SystemFunctionType, Params)
  local SystemFunctionName = self:GetSystemFunctionName(SystemFunctionType)
  _SP.Logger.LogFormat("[SystemFunctionControllerGM] System [%s] lock, Params: %s", SystemFunctionName or tostring(SystemFunctionType), type(Params) == "table" and _SP.TableToString(Params, self._TableMaxDeep) or tostring(Params))
end

function SystemFunctionControllerGM:_OnSystemUnLock(SystemFunctionType, Params)
  local SystemFunctionName = self:GetSystemFunctionName(SystemFunctionType)
  _SP.Logger.LogFormat("[SystemFunctionControllerGM] System [%s] unlock, Params: %s", SystemFunctionName or tostring(SystemFunctionType), type(Params) == "table" and _SP.TableToString(Params, self._TableMaxDeep) or tostring(Params))
end

function SystemFunctionControllerGM:_OnSystemEnable(SystemFunctionType, Params)
  local SystemFunctionName = self:GetSystemFunctionName(SystemFunctionType)
  _SP.Logger.LogFormat("[SystemFunctionControllerGM] System [%s] enable, Params: %s", SystemFunctionName or tostring(SystemFunctionType), type(Params) == "table" and _SP.TableToString(Params, self._TableMaxDeep) or tostring(Params))
end

function SystemFunctionControllerGM:_OnSystemDisable(SystemFunctionType, Params)
  local SystemFunctionName = self:GetSystemFunctionName(SystemFunctionType)
  _SP.Logger.LogFormat("[SystemFunctionControllerGM] System [%s] disable, Params: %s", SystemFunctionName or tostring(SystemFunctionType), type(Params) == "table" and _SP.TableToString(Params, self._TableMaxDeep) or tostring(Params))
end

function SystemFunctionControllerGM:_OnSystemLoad(SystemFunctionType, WaitingList, Params)
  local SystemFunctionName = self:GetSystemFunctionName(SystemFunctionType)
  _SP.Logger.LogFormat("[SystemFunctionControllerGM] System [%s] load, Params: %s", SystemFunctionName or tostring(SystemFunctionType), type(Params) == "table" and _SP.TableToString(Params, self._TableMaxDeep) or tostring(Params))
end

function SystemFunctionControllerGM:_OnSystemUnLoad(SystemFunctionType, Params)
  local SystemFunctionName = self:GetSystemFunctionName(SystemFunctionType)
  _SP.Logger.LogFormat("[SystemFunctionControllerGM] System [%s] unload, Params: %s", SystemFunctionName or tostring(SystemFunctionType), type(Params) == "table" and _SP.TableToString(Params, self._TableMaxDeep) or tostring(Params))
end

function SystemFunctionControllerGM:_OnSystemActive(SystemFunctionType, Params)
  local SystemFunctionName = self:GetSystemFunctionName(SystemFunctionType)
  _SP.Logger.LogFormat("[SystemFunctionControllerGM] System [%s] active, Params: %s", SystemFunctionName or tostring(SystemFunctionType), type(Params) == "table" and _SP.TableToString(Params, self._TableMaxDeep) or tostring(Params))
end

function SystemFunctionControllerGM:_OnSystemDeActive(SystemFunctionType, Params)
  local SystemFunctionName = self:GetSystemFunctionName(SystemFunctionType)
  _SP.Logger.LogFormat("[SystemFunctionControllerGM] System [%s] deactive, Params: %s", SystemFunctionName or tostring(SystemFunctionType), type(Params) == "table" and _SP.TableToString(Params, self._TableMaxDeep) or tostring(Params))
end

function SystemFunctionControllerGM:_OnSystemSwitchStart(SystemFunctionType, SystemFunctionGroup_From, SystemFunctionGroup_To, SystemFunctionGroup_Belong)
  local SystemFunctionName = self:GetSystemFunctionName(SystemFunctionType)
  _SP.Logger.LogFormat("[SystemFunctionControllerGM] System [%s] belongs to %s, switch start from %s to %s", SystemFunctionName or tostring(SystemFunctionType), tostring(SystemFunctionGroup_Belong), tostring(SystemFunctionGroup_From), tostring(SystemFunctionGroup_To))
end

function SystemFunctionControllerGM:_OnSystemSwitchBeforeStep(SystemFunctionType, SystemFunctionGroup_From, SystemFunctionGroup_To, SystemFunctionGroup_Belong, StepName)
  local SystemFunctionName = self:GetSystemFunctionName(SystemFunctionType)
  _SP.Logger.LogFormat("[SystemFunctionControllerGM] System [%s] belongs to %s, switch from %s to %s, before step %s", SystemFunctionName or tostring(SystemFunctionType), tostring(SystemFunctionGroup_Belong), tostring(SystemFunctionGroup_From), tostring(SystemFunctionGroup_To), StepName)
end

function SystemFunctionControllerGM:_OnSystemSwitchAfterStep(SystemFunctionType, SystemFunctionGroup_From, SystemFunctionGroup_To, SystemFunctionGroup_Belong, StepName)
  local SystemFunctionName = self:GetSystemFunctionName(SystemFunctionType)
  _SP.Logger.LogFormat("[SystemFunctionControllerGM] System [%s] belongs to %s, switch from %s to %s, after step %s", SystemFunctionName or tostring(SystemFunctionType), tostring(SystemFunctionGroup_Belong), tostring(SystemFunctionGroup_From), tostring(SystemFunctionGroup_To), StepName)
end

function SystemFunctionControllerGM:_OnSystemSwitchFinish(SystemFunctionType, SystemFunctionGroup_From, SystemFunctionGroup_To, SystemFunctionGroup_Belong, Result)
  local SystemFunctionName = self:GetSystemFunctionName(SystemFunctionType)
  _SP.Logger.LogFormat("[SystemFunctionControllerGM] System [%s] belongs to %s, switch from %s to %s, finish with result = %s", SystemFunctionName or tostring(SystemFunctionType), tostring(SystemFunctionGroup_Belong), tostring(SystemFunctionGroup_From), tostring(SystemFunctionGroup_To), tostring(Result))
end

function SystemFunctionControllerGM:UnlockAllSystemFunction()
  for SystemFunctionName, SystemFunctionType in pairs(_SP.SystemFunctionController.Config.SystemFunctionType) do
    _SP.Logger.LogFormat("[SystemFunctionControllerGM][Unlock] System: %s", SystemFunctionName)
    local FunctionInfo = self.SystemFunctionInfoCenter:FindFunctionInfo(SystemFunctionType)
    if nil ~= FunctionInfo and nil ~= next(FunctionInfo.FunctionUnlockData.UnlockSource) then
      for Source, _ in pairs(FunctionInfo.FunctionUnlockData.UnlockSource) do
        self.SystemFunctionInfoCenter:SetSystemFunctionUnlockState(SystemFunctionType, 1, Source)
      end
    else
      self.SystemFunctionInfoCenter:SetSystemFunctionUnlockState(SystemFunctionType, 1, "GM")
    end
  end
end

function SystemFunctionControllerGM:LockAllSystemFunction()
  for SystemFunctionName, SystemFunctionType in pairs(_SP.SystemFunctionController.Config.SystemFunctionType) do
    _SP.Logger.LogFormat("[SystemFunctionControllerGM][Lock] System: %s", SystemFunctionName)
    local FunctionInfo = self.SystemFunctionInfoCenter:FindFunctionInfo(SystemFunctionType)
    if nil ~= FunctionInfo and nil ~= next(FunctionInfo.FunctionUnlockData.UnlockSource) then
      for Source, _ in pairs(FunctionInfo.FunctionUnlockData.UnlockSource) do
        self.SystemFunctionInfoCenter:SetSystemFunctionUnlockState(SystemFunctionType, 0, Source)
      end
    else
      self.SystemFunctionInfoCenter:SetSystemFunctionUnlockState(SystemFunctionType, 0, "GM")
    end
  end
end

function SystemFunctionControllerGM:UnlockSystemFunction(SystemFunctionType, Source)
  local SystemFunctionName = self:GetSystemFunctionName(SystemFunctionType)
  if nil == SystemFunctionName then
    _SP.Logger.LogWarn("[SystemFunctionControllerGM][Unlock] Invalid SystemFunctionType = %q !", SystemFunctionType)
    return
  end
  _SP.Logger.LogFormat("[SystemFunctionControllerGM][Unlock] System: %s", SystemFunctionName)
  self.SystemFunctionInfoCenter:SetSystemFunctionUnlockState(SystemFunctionType, 1, Source or "GM")
end

function SystemFunctionControllerGM:LockSystemFunction(SystemFunctionType, Source)
  local SystemFunctionName = self:GetSystemFunctionName(SystemFunctionType)
  if nil == SystemFunctionName then
    _SP.Logger.LogWarn("[SystemFunctionControllerGM][Lock] Invalid SystemFunctionType = %q !", SystemFunctionType)
    return
  end
  _SP.Logger.LogFormat("[SystemFunctionControllerGM][Lock] System: %s", SystemFunctionName)
  self.SystemFunctionInfoCenter:SetSystemFunctionUnlockState(SystemFunctionType, 0, Source or "GM")
end

function SystemFunctionControllerGM:SetSystemFunctionEnable(SystemFunctionType, Reason, Params)
  if type(SystemFunctionType) ~= "number" then
    _SP.Logger.LogWarn("[SystemFunctionControllerGM][StartEnable] Param 1 is SystemFunctionType !")
    return
  end
  if type(Reason) ~= "string" then
    _SP.Logger.LogWarn("[SystemFunctionControllerGM][StartEnable] Param 2 is Reason !")
    return
  end
  Reason = tonumber(Reason) or Reason
  local SystemFunctionName = self:GetSystemFunctionName(SystemFunctionType)
  if nil == SystemFunctionName then
    _SP.Logger.LogWarn("[SystemFunctionControllerGM][StartEnable] Invalid SystemFunctionType = %q !", SystemFunctionType)
    return
  end
  _SP.Logger.LogFormat("[SystemFunctionControllerGM][StartEnable] System: %s, Reason: %s, Params: %s", SystemFunctionName, Reason, type(Params) == "table" and _SP.TableToString(Params, self._TableMaxDeep) or tostring(Params))
  self.SystemFunctionInfoCenter:SetSystemFunctionEnable(SystemFunctionType, Reason, Params)
end

function SystemFunctionControllerGM:StopSystemFunctionEnable(SystemFunctionType, Reason)
  if type(SystemFunctionType) ~= "number" then
    _SP.Logger.LogWarn("[SystemFunctionControllerGM][StopEnable] Param 1 is SystemFunctionType !")
    return
  end
  if type(Reason) ~= "string" then
    _SP.Logger.LogWarn("[SystemFunctionControllerGM][StopEnable] Param 2 is Reason !")
    return
  end
  Reason = tonumber(Reason) or Reason
  local SystemFunctionName = self:GetSystemFunctionName(SystemFunctionType)
  if nil == SystemFunctionName then
    _SP.Logger.LogWarn("[SystemFunctionControllerGM][StopEnable] Invalid SystemFunctionType = %q !", SystemFunctionType)
    return
  end
  _SP.Logger.LogFormat("[SystemFunctionControllerGM][StopEnable] System: %s, Reason: %s", SystemFunctionName, Reason)
  self.SystemFunctionInfoCenter:StopSystemFunctionEnable(SystemFunctionType, Reason)
end

function SystemFunctionControllerGM:SetSystemFunctionDisable(SystemFunctionType, Reason, Params)
  if type(SystemFunctionType) ~= "number" then
    _SP.Logger.LogWarn("[SystemFunctionControllerGM][StartDisable] Param 1 is SystemFunctionType !")
    return
  end
  if type(Reason) ~= "string" then
    _SP.Logger.LogWarn("[SystemFunctionControllerGM][StartDisable] Param 2 is Reason !")
    return
  end
  Reason = tonumber(Reason) or Reason
  local SystemFunctionName = self:GetSystemFunctionName(SystemFunctionType)
  if nil == SystemFunctionName then
    _SP.Logger.LogWarn("[SystemFunctionControllerGM][StartDisable] Invalid SystemFunctionType = %q !", SystemFunctionType)
    return
  end
  _SP.Logger.LogFormat("[SystemFunctionControllerGM][StartDisable] System: %s, Reason: %s, Params: %s", SystemFunctionName, Reason, type(Params) == "table" and _SP.TableToString(Params, self._TableMaxDeep) or tostring(Params))
  self.SystemFunctionInfoCenter:SetSystemFunctionDisable(SystemFunctionType, Reason, Params)
end

function SystemFunctionControllerGM:StopSystemFunctionDisable(SystemFunctionType, Reason)
  if type(SystemFunctionType) ~= "number" then
    _SP.Logger.LogWarn("[SystemFunctionControllerGM][StopDisable] Param 1 is SystemFunctionType !")
    return
  end
  if type(Reason) ~= "string" then
    _SP.Logger.LogWarn("[SystemFunctionControllerGM][StopDisable] Param 2 is Reason !")
    return
  end
  Reason = tonumber(Reason) or Reason
  local SystemFunctionName = self:GetSystemFunctionName(SystemFunctionType)
  if nil == SystemFunctionName then
    _SP.Logger.LogWarn("[SystemFunctionControllerGM][StopDisable] Invalid SystemFunctionType = %q !", SystemFunctionType)
    return
  end
  _SP.Logger.LogFormat("[SystemFunctionControllerGM][StopDisable] System: %s, Reason: %s", SystemFunctionName, Reason)
  self.SystemFunctionInfoCenter:StopSystemFunctionDisable(SystemFunctionType, Reason)
end

function SystemFunctionControllerGM:SetSystemFunctionLoad(SystemFunctionType, Reason, Params)
  if type(SystemFunctionType) ~= "number" then
    _SP.Logger.LogWarn("[SystemFunctionControllerGM][StartLoad] Param 1 is SystemFunctionType !")
    return
  end
  if type(Reason) ~= "string" then
    _SP.Logger.LogWarn("[SystemFunctionControllerGM][StartLoad] Param 2 is Reason !")
    return
  end
  local SystemFunctionName = self:GetSystemFunctionName(SystemFunctionType)
  if nil == SystemFunctionName then
    _SP.Logger.LogWarn("[SystemFunctionControllerGM][StartLoad] Invalid SystemFunctionType = %q !", SystemFunctionType)
    return
  end
  _SP.Logger.LogFormat("[SystemFunctionControllerGM][StartLoad] System: %s, Reason: %s, Params: %s", SystemFunctionName, Reason, type(Params) == "table" and _SP.TableToString(Params, self._TableMaxDeep) or tostring(Params))
  self.SystemFunctionInfoCenter:SetSystemFunctionLoad(SystemFunctionType, Reason, Params)
end

function SystemFunctionControllerGM:StopSystemFunctionLoad(SystemFunctionType, Reason)
  if type(SystemFunctionType) ~= "number" then
    _SP.Logger.LogWarn("[SystemFunctionControllerGM][StopLoad] Param 1 is SystemFunctionType !")
    return
  end
  if type(Reason) ~= "string" then
    _SP.Logger.LogWarn("[SystemFunctionControllerGM][StopLoad] Param 2 is Reason !")
    return
  end
  local SystemFunctionName = self:GetSystemFunctionName(SystemFunctionType)
  if nil == SystemFunctionName then
    _SP.Logger.LogWarn("[SystemFunctionControllerGM][StopLoad] Invalid SystemFunctionType = %q !", SystemFunctionType)
    return
  end
  _SP.Logger.LogFormat("[SystemFunctionControllerGM][StopLoad] System: %s, Reason: %s", SystemFunctionName, Reason)
  self.SystemFunctionInfoCenter:StopSystemFunctionLoad(SystemFunctionType, Reason)
end

function SystemFunctionControllerGM:SetSystemFunctionActive(SystemFunctionType, Reason, Params)
  if type(SystemFunctionType) ~= "number" then
    _SP.Logger.LogWarn("[SystemFunctionControllerGM][StartActive] Param 1 is SystemFunctionType !")
    return
  end
  if type(Reason) ~= "string" then
    _SP.Logger.LogWarn("[SystemFunctionControllerGM][StartActive] Param 2 is Reason !")
    return
  end
  local SystemFunctionName = self:GetSystemFunctionName(SystemFunctionType)
  if nil == SystemFunctionName then
    _SP.Logger.LogWarn("[SystemFunctionControllerGM][StartActive] Invalid SystemFunctionType = %q !", SystemFunctionType)
    return
  end
  _SP.Logger.LogFormat("[SystemFunctionControllerGM][StartActive] System: %s, Reason: %s, Params: %s", SystemFunctionName, Reason, type(Params) == "table" and _SP.TableToString(Params, self._TableMaxDeep) or tostring(Params))
  self.SystemFunctionInfoCenter:SetSystemFunctionActive(SystemFunctionType, Reason, Params)
end

function SystemFunctionControllerGM:StopSystemFunctionActive(SystemFunctionType, Reason)
  if type(SystemFunctionType) ~= "number" then
    _SP.Logger.LogWarn("[SystemFunctionControllerGM][StopActive] Param 1 is SystemFunctionType !")
    return
  end
  if type(Reason) ~= "string" then
    _SP.Logger.LogWarn("[SystemFunctionControllerGM][StopActive] Param 2 is Reason !")
    return
  end
  local SystemFunctionName = self:GetSystemFunctionName(SystemFunctionType)
  if nil == SystemFunctionName then
    _SP.Logger.LogWarn("[SystemFunctionControllerGM][StopActive] Invalid SystemFunctionType = %q !", SystemFunctionType)
    return
  end
  _SP.Logger.LogFormat("[SystemFunctionControllerGM][StopActive] System: %s, Reason: %s", SystemFunctionName, Reason)
  self.SystemFunctionInfoCenter:StopSystemFunctionActive(SystemFunctionType, Reason)
end

function SystemFunctionControllerGM:SetSystemFunctionDeActive(SystemFunctionType, Reason, Params)
  if type(SystemFunctionType) ~= "number" then
    _SP.Logger.LogWarn("[SystemFunctionControllerGM][StartDeActive] Param 1 is SystemFunctionType !")
    return
  end
  if type(Reason) ~= "string" then
    _SP.Logger.LogWarn("[SystemFunctionControllerGM][StartDeActive] Param 2 is Reason !")
    return
  end
  local SystemFunctionName = self:GetSystemFunctionName(SystemFunctionType)
  if nil == SystemFunctionName then
    _SP.Logger.LogWarn("[SystemFunctionControllerGM][StartDeActive] Invalid SystemFunctionType = %q !", SystemFunctionType)
    return
  end
  _SP.Logger.LogFormat("[SystemFunctionControllerGM][StartDeActive] System: %s, Reason: %s, Params: %s", SystemFunctionName, Reason, type(Params) == "table" and _SP.TableToString(Params, self._TableMaxDeep) or tostring(Params))
  self.SystemFunctionInfoCenter:SetSystemFunctionDeActive(SystemFunctionType, Reason, Params)
end

function SystemFunctionControllerGM:StopSystemFunctionDeActive(SystemFunctionType, Reason)
  if type(SystemFunctionType) ~= "number" then
    _SP.Logger.LogWarn("[SystemFunctionControllerGM][StopDeActive] Param 1 is SystemFunctionType !")
    return
  end
  if type(Reason) ~= "string" then
    _SP.Logger.LogWarn("[SystemFunctionControllerGM][StopDeActive] Param 2 is Reason !")
    return
  end
  local SystemFunctionName = self:GetSystemFunctionName(SystemFunctionType)
  if nil == SystemFunctionName then
    _SP.Logger.LogWarn("[SystemFunctionControllerGM][StopDeActive] Invalid SystemFunctionType = %q !", SystemFunctionType)
    return
  end
  _SP.Logger.LogFormat("[SystemFunctionControllerGM][StopDeActive] System: %s, Reason: %s", SystemFunctionName, Reason)
  self.SystemFunctionInfoCenter:StopSystemFunctionDeActive(SystemFunctionType, Reason)
end

function SystemFunctionControllerGM:PrintCurrentSystemFunctionGroup()
  local SystemFunctionSwitchController = self.SystemFunctionInfoCenter:GetSubModuleOtherSystem("SystemFunctionSwitchController")
  if nil == SystemFunctionSwitchController then
    _SP.Logger.LogWarn("[SystemFunctionControllerGM] System \"SystemFunctionSwitchController\" not found !")
    return
  end
  if nil == next(SystemFunctionSwitchController.CurrentContextMap) then
    _SP.Logger.Log("[SystemFunctionControllerGM] No current system function group found !")
    return
  end
  for _, Context in pairs(SystemFunctionSwitchController.CurrentContextMap) do
    _SP.Logger.LogFormat("[SystemFunctionControllerGM] ---------- %s", Context:ToString())
  end
end

function SystemFunctionControllerGM:PrintSwitchingSystemFunctionGroup()
  local SystemFunctionSwitchController = self.SystemFunctionInfoCenter:GetSubModuleOtherSystem("SystemFunctionSwitchController")
  if nil == SystemFunctionSwitchController then
    _SP.Logger.LogWarn("[SystemFunctionControllerGM] System \"SystemFunctionSwitchController\" not found !")
    return
  end
  if nil == next(SystemFunctionSwitchController.SwitchingContextMap) then
    _SP.Logger.Log("[SystemFunctionControllerGM] No switching system function group found !")
    return
  end
  for Switcher, ContextInfo in pairs(SystemFunctionSwitchController.SwitchingContextMap) do
    if nil ~= ContextInfo.Context_From then
      _SP.Logger.LogFormat("[SystemFunctionControllerGM] ---------- From %s", ContextInfo.Context_From:ToString())
    end
    if nil ~= ContextInfo.Context_To then
      _SP.Logger.LogFormat("[SystemFunctionControllerGM] ---------- To %s", ContextInfo.Context_To:ToString())
    end
    local StepNum, StepName = Switcher:GetCurrentStep()
    _SP.Logger.LogFormat("[SystemFunctionControllerGM] Step: %s(%s)", StepName, StepNum)
    if nil ~= Switcher.DeActiveSystemList then
      local SectionList = {}
      for _, SystemFunctionType in pairs(Switcher.DeActiveSystemList) do
        SectionList[#SectionList + 1] = self:GetSystemFunctionName(SystemFunctionType) or string.format("Unknown(%s)", tostring(SystemFunctionType))
      end
      _SP.Logger.LogFormat("[SystemFunctionControllerGM] Waiting DeActive: %s", table.concat(SectionList, ", "))
    end
    if nil ~= Switcher.ActiveSystemList then
      local SectionList = {}
      for _, SystemFunctionType in pairs(Switcher.ActiveSystemList) do
        SectionList[#SectionList + 1] = self:GetSystemFunctionName(SystemFunctionType) or string.format("Unknown(%s)", tostring(SystemFunctionType))
      end
      _SP.Logger.LogFormat("[SystemFunctionControllerGM] Waiting Active: %s", table.concat(SectionList, ", "))
    end
  end
end

function SystemFunctionControllerGM:PrintWaitingSystemFunctionGroup()
  local SystemFunctionSwitchController = self.SystemFunctionInfoCenter:GetSubModuleOtherSystem("SystemFunctionSwitchController")
  if nil == SystemFunctionSwitchController then
    _SP.Logger.LogWarn("[SystemFunctionControllerGM] System \"SystemFunctionSwitchController\" not found !")
    return
  end
  if #SystemFunctionSwitchController.PastMutexStack < 1 then
    _SP.Logger.Log("[SystemFunctionControllerGM] No waiting system function group found !")
    return
  end
  for _, Context in ipairs(SystemFunctionSwitchController.PastMutexStack) do
    _SP.Logger.LogFormat("[SystemFunctionControllerGM] ---------- %s", Context:ToString())
  end
end

function SystemFunctionControllerGM:SwitchSystemFunctionGroup(SystemFunctionGroup, SwitchReason)
  if type(SystemFunctionGroup) ~= "string" then
    _SP.Logger.LogWarn("[SystemFunctionControllerGM][SwitchSystemFunctionGroup] Param 1 is SystemFunctionGroup !")
    return
  end
  if _SP.SystemFunctionController.Config.SystemFunctionGroupConfig[SystemFunctionGroup] == nil then
    _SP.Logger.LogWarn("[SystemFunctionControllerGM][SwitchSystemFunctionGroup] Param 1 is not a valid SystemFunctionGroup !")
    return
  end
  if nil == _SP.FindValueKeyInTbl(_SP.SystemFunctionController.Config.SwitchReason, SwitchReason) then
    SwitchReason = _SP.SystemFunctionController.Config.SwitchReason.UserOperation
  end
  local SystemFunctionSwitchController = self.SystemFunctionInfoCenter:GetSubModuleOtherSystem("SystemFunctionSwitchController")
  if nil == SystemFunctionSwitchController then
    _SP.Logger.LogWarn("[SystemFunctionControllerGM][SwitchSystemFunctionGroup] System \"SystemFunctionSwitchController\" not found !")
    return
  end
  local Context = SystemFunctionSwitchController:BuildSwitchContext(SystemFunctionGroup, SwitchReason, "Debug", nil)
  local SwitcherHandle = SystemFunctionSwitchController:SwitchContext(Context)
  if nil == SwitcherHandle then
    _SP.Logger.LogWarn("[SystemFunctionControllerGM][SwitchSystemFunctionGroup] Switch failed !")
  end
end

function SystemFunctionControllerGM:ExitSystemFunctionGroup(SystemFunctionGroup)
  if type(SystemFunctionGroup) ~= "string" then
    _SP.Logger.LogWarn("[SystemFunctionControllerGM][SwitchSystemFunctionGroup] Param 1 is SystemFunctionGroup !")
    return
  end
  if _SP.SystemFunctionController.Config.SystemFunctionGroupConfig[SystemFunctionGroup] == nil then
    _SP.Logger.LogWarn("[SystemFunctionControllerGM][SwitchSystemFunctionGroup] Param 1 is not a valid SystemFunctionGroup !")
    return
  end
  local SystemFunctionSwitchController = self.SystemFunctionInfoCenter:GetSubModuleOtherSystem("SystemFunctionSwitchController")
  if nil == SystemFunctionSwitchController then
    _SP.Logger.LogWarn("[SystemFunctionControllerGM][SwitchSystemFunctionGroup] System \"SystemFunctionSwitchController\" not found !")
    return
  end
  SystemFunctionSwitchController:ExitSystemFunctionGroup(SystemFunctionSwitchController.CurrentContextMap[SystemFunctionGroup])
end

function SystemFunctionControllerGM:ExitCurrentMutexGroup()
  local SystemFunctionSwitchController = self.SystemFunctionInfoCenter:GetSubModuleOtherSystem("SystemFunctionSwitchController")
  if nil == SystemFunctionSwitchController then
    _SP.Logger.LogWarn("[SystemFunctionControllerGM][SwitchSystemFunctionGroup] System \"SystemFunctionSwitchController\" not found !")
    return
  end
  SystemFunctionSwitchController:ExitCurrentMutexGroup()
end

function SystemFunctionControllerGM:ExitToBackground()
  local SystemFunctionSwitchController = self.SystemFunctionInfoCenter:GetSubModuleOtherSystem("SystemFunctionSwitchController")
  if nil == SystemFunctionSwitchController then
    _SP.Logger.LogWarn("[SystemFunctionControllerGM][SwitchSystemFunctionGroup] System \"SystemFunctionSwitchController\" not found !")
    return
  end
  SystemFunctionSwitchController:ExitToBackground()
end

function SystemFunctionControllerGM:ExitAllSystemFunctionGroup(IncludeCriticalGroup)
  if type(IncludeCriticalGroup) ~= "boolean" then
    IncludeCriticalGroup = false
  end
  local SystemFunctionSwitchController = self.SystemFunctionInfoCenter:GetSubModuleOtherSystem("SystemFunctionSwitchController")
  if nil == SystemFunctionSwitchController then
    _SP.Logger.LogWarn("[SystemFunctionControllerGM][SwitchSystemFunctionGroup] System \"SystemFunctionSwitchController\" not found !")
    return
  end
  SystemFunctionSwitchController:ExitAllSystemFunctionGroup(nil, nil, nil, IncludeCriticalGroup)
end

function SystemFunctionControllerGM:PrintSystemJumpDetails(JumpID)
  if type(JumpID) ~= "number" then
    _SP.Logger.LogWarn("[SystemFunctionControllerGM][SystemJump] Param 1 is JumpID from C_SystemJumpTable !")
    return
  end
  local JumpConfig, TypeConfig = _SP.SystemFunctionController:GetSystemJumpConfig(JumpID)
  if nil == JumpConfig then
    return
  end
  if nil == TypeConfig then
    return
  end
  local SectionList = {}
  SectionList[#SectionList + 1] = string.format("JumpID: %d", JumpID)
  SectionList[#SectionList + 1] = string.format("Desc: %s", _SP.SystemFunctionController:GetSystemJumpDesc(JumpID))
  SectionList[#SectionList + 1] = string.format("SystemFunctionGroup: %s", TypeConfig.SystemFunctionGroup)
  SectionList[#SectionList + 1] = string.format("SystemReason: %s", TypeConfig.JumpReason)
  if type(JumpConfig.IntArgs) == "table" and #JumpConfig.IntArgs > 0 then
    local ArgList = {}
    for _, Arg in ipairs(JumpConfig.IntArgs) do
      ArgList[#ArgList + 1] = tostring(Arg)
    end
    SectionList[#SectionList + 1] = string.format("IntArgs: %s", table.concat(ArgList, ", "))
  else
    SectionList[#SectionList + 1] = "IntArgs: None"
  end
  if "table" == type(JumpConfig.StrArgs) and #JumpConfig.StrArgs > 0 then
    local ArgList = {}
    for _, Arg in ipairs(JumpConfig.StrArgs) do
      ArgList[#ArgList + 1] = Arg
    end
    SectionList[#SectionList + 1] = string.format("StrArgs: %s", table.concat(ArgList, ", "))
  else
    SectionList[#SectionList + 1] = "StrArgs: None"
  end
  SectionList[#SectionList + 1] = string.format("UnlockState: %q", _SP.SystemFunctionController:IsSystemJumpUnlock(JumpID))
  SectionList[#SectionList + 1] = string.format("EnableState: %q", _SP.SystemFunctionController:IsSystemJumpEnable(JumpID))
  local CanExecute, Reason = _SP.SystemFunctionController:CanExecuteSystemJump(JumpID)
  SectionList[#SectionList + 1] = string.format("Executable: %q%s", CanExecute, nil ~= Reason and ": " .. Reason or "")
  _SP.Logger.LogFormat("[SystemFunctionControllerGM][SystemJump] %s", table.concat(SectionList, "\r\n"))
end

function SystemFunctionControllerGM:ExecuteSystemJump(JumpID, SwitchReason)
  if type(JumpID) ~= "number" then
    _SP.Logger.LogWarn("[SystemFunctionControllerGM][SystemJump] Param 1 is JumpID from C_SystemJumpTable !")
    return
  end
  if _SP.FindValueKeyInTbl(_SP.SystemFunctionController.Config.SwitchReason, SwitchReason) == nil then
    SwitchReason = _SP.SystemFunctionController.Config.SwitchReason.UserOperation
  end
  local CanExecute, Reason = _SP.SystemFunctionController:CanExecuteSystemJump(JumpID)
  if not CanExecute then
    _SP.Logger.LogWarn("[SystemFunctionControllerGM][SystemJump] Can't execute system jump %s", nil ~= Reason and ": " .. Reason or "!")
    return
  end
  _SP.SystemFunctionController:ExecuteSystemJump(JumpID, SwitchReason)
end

function SystemFunctionControllerGM:InitDebugPanel()
  self._DebugPanelFrameNumber = {
    "SystemGroup",
    "Frame ",
    _SP.GEnv.GameFrameNumber
  }
  self._DebugPanelCurrentMutexGroup = {
    "SystemGroup",
    "Current Group:",
    [[

None]]
  }
  self._DebugPanelSwitchingGroup = {
    "SystemGroup",
    "Switching Group:",
    [[

None]]
  }
  self._DebugPanelWaitingMutexGroup = {
    "SystemGroup",
    "Waiting Group:",
    [[

None]]
  }
  self._DebugPanelFloatingGroup = {
    "SystemGroup",
    "Floating Group:",
    [[

None]]
  }
  self._DebugPanelTickerListenerID = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self.OnFastCoreTick)
  local SystemFunctionSwitchController = self.SystemFunctionInfoCenter:GetSubModuleOtherSystem("SystemFunctionSwitchController")
  if nil ~= SystemFunctionSwitchController then
    self._DebugPanelSwitchStartDelegateBindID = SystemFunctionSwitchController:RegisterSwitchStartDelegate(self, self.UpdateDebugPanelGroupInfo)
    self._DebugPanelSwitchBeforeStepDelegateBindID = SystemFunctionSwitchController:RegisterSwitchBeforeStepDelegate(self, self.UpdateDebugPanelGroupInfo)
    self._DebugPanelSwitchFinishDelegateBindID = SystemFunctionSwitchController:RegisterSwitchFinishDelegate(self, self.UpdateDebugPanelGroupInfo)
  else
    _SP.Logger.LogError("[SystemFunctionControllerGM] System \"SystemFunctionSwitchController\" not found !")
  end
end

function SystemFunctionControllerGM:OnFastCoreTick(DeltaTime)
  if self.SystemFunctionInfoCenter.ParentSubModule:IsVerboseLog() then
    self:UpdateDebugPanelGroupInfo()
  else
    self:UpdateDebugPanelFrameNumber()
  end
end

function SystemFunctionControllerGM:UpdateDebugPanelFrameNumber()
  self._DebugPanelFrameNumber[3] = _SP.GEnv.GameFrameNumber
end

function SystemFunctionControllerGM:GetAttachedDependentString(SystemFunctionSwitchController, Context, StateName)
  local AttachedDependentGroups = Context:GetAttachedDependentGroups()
  if nil == AttachedDependentGroups then
    return ""
  end
  local DependentSectionList = {}
  for _, AttachedDependentGroup in pairs(AttachedDependentGroups) do
    DependentSectionList[#DependentSectionList + 1] = string.format([[

	-%s (%s)]], AttachedDependentGroup.SystemFunctionGroup, "string" == type(StateName) and StateName or SystemFunctionSwitchController:GetGroupStateName(SystemFunctionSwitchController:GetGroupState(AttachedDependentGroup.SystemFunctionGroup)))
  end
  return table.concat(DependentSectionList)
end

function SystemFunctionControllerGM:UpdateDebugPanelGroupInfo()
  self:UpdateDebugPanelFrameNumber()
  local SystemFunctionSwitchController = self.SystemFunctionInfoCenter:GetSubModuleOtherSystem("SystemFunctionSwitchController")
  if SystemFunctionSwitchController.CurrentMutexOrBackgroundContext ~= nil then
    local CurrentGroup = string.format([[

%s (%s)]], SystemFunctionSwitchController.CurrentMutexOrBackgroundContext.SystemFunctionGroup, SystemFunctionSwitchController:GetGroupStateName(SystemFunctionSwitchController:GetGroupState(SystemFunctionSwitchController.CurrentMutexOrBackgroundContext.SystemFunctionGroup)))
    local AttachedDependentString = self:GetAttachedDependentString(SystemFunctionSwitchController, SystemFunctionSwitchController.CurrentMutexOrBackgroundContext)
    self._DebugPanelCurrentMutexGroup[3] = CurrentGroup .. AttachedDependentString
  else
    self._DebugPanelCurrentMutexGroup[3] = [[

None]]
  end
  local SwitchingGroup = ""
  for Switcher, ContextInfo in pairs(SystemFunctionSwitchController.SwitchingContextMap) do
    if Switcher:IsStart() and not Switcher:IsFinish() then
      local StepNum, StepName = Switcher:GetCurrentStep()
      SwitchingGroup = SwitchingGroup .. "\n" .. string.format("%s => %s: %s(%d)", nil ~= ContextInfo.Context_From and ContextInfo.Context_From.SystemFunctionGroup or "None", nil ~= ContextInfo.Context_To and ContextInfo.Context_To.SystemFunctionGroup or "None", StepName, StepNum)
    end
  end
  if "" == SwitchingGroup then
    SwitchingGroup = [[

None]]
  end
  self._DebugPanelSwitchingGroup[3] = SwitchingGroup
  local WaitingGroup = ""
  for _, Context in ipairs(SystemFunctionSwitchController.CutInMutexQueue) do
    WaitingGroup = WaitingGroup .. "\n" .. Context.SystemFunctionGroup .. " (CutIn)" .. self:GetAttachedDependentString(SystemFunctionSwitchController, Context, "CutIn")
  end
  for _, Context in ipairs(SystemFunctionSwitchController.LineUpMutexQueue) do
    WaitingGroup = WaitingGroup .. "\n" .. Context.SystemFunctionGroup .. " (LineUp)" .. self:GetAttachedDependentString(SystemFunctionSwitchController, Context, "LineUp")
  end
  for _, Context in ipairs(SystemFunctionSwitchController.PastMutexStack) do
    WaitingGroup = WaitingGroup .. "\n" .. Context.SystemFunctionGroup .. " (Past)" .. self:GetAttachedDependentString(SystemFunctionSwitchController, Context, "Past")
  end
  for _, Context in ipairs(SystemFunctionSwitchController.BackgroundStack) do
    if SystemFunctionSwitchController:GetGroupState(Context.SystemFunctionGroup) == _SP.SystemFunctionController.Config.SwitchState.Past then
      WaitingGroup = WaitingGroup .. "\n" .. Context.SystemFunctionGroup .. " (Past)" .. self:GetAttachedDependentString(SystemFunctionSwitchController, Context, "Past")
    end
  end
  if "" == WaitingGroup then
    WaitingGroup = [[

None]]
  end
  self._DebugPanelWaitingMutexGroup[3] = WaitingGroup
  local FloatingGroup = ""
  for _, Context in pairs(SystemFunctionSwitchController.CurrentContextMap) do
    if Context:IsFloating() then
      FloatingGroup = FloatingGroup .. "\n" .. Context.SystemFunctionGroup
    end
  end
  if "" == FloatingGroup then
    FloatingGroup = [[

None]]
  end
  self._DebugPanelFloatingGroup[3] = FloatingGroup
end

function SystemFunctionControllerGM:UnInitDebugPanel()
  _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self._DebugPanelTickerListenerID)
  self._DebugPanelSwitchStartDelegateBindID = nil
  self._DebugPanelSwitchBeforeStepDelegateBindID = nil
  self._DebugPanelSwitchFinishDelegateBindID = nil
end

return SystemFunctionControllerGM
