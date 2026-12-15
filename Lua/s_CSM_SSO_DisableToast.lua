local EnumSourceTable = _SP.DataManager.DataEnumTypeConfig.SystemDisableSource
local ServerDisableSource = EnumSourceTable.ServerDisable
local s_CSM_SSO_DisableToast = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_SSO_DisableToast:OnConstruct()
  self.PendingToastID = 0
  self._OperationToastQueue = {}
  self._OperationToastDisabledSet = {}
  self:BuildToastConfigTable()
end

function s_CSM_SSO_DisableToast:OnInitialize()
  self:RegistSystemFuncToastDelegate()
  self.Observer = self.ParentSubModule:GetSubModuleSystem("Observer")
  if self.Observer then
    self.VehicleToastHandle = self.Observer:RegisterStateChangeDelegate(EnumSourceTable.VehicleInteractState, self, self.OnVehicleInteractStateChanged)
  end
end

function s_CSM_SSO_DisableToast:OnUnInitialize()
  local SystemFunctionController = self.ParentSubModule:GetOtherSubModule("SystemFunctionController")
  if nil ~= SystemFunctionController then
    SystemFunctionController:UnRegisterSwitchCheckFailedDelegate(self.SystemSwitchCheckFailedDelegate)
  end
  if self.Observer and self.VehicleToastHandle then
    self.Observer:UnRegisterStateChangeDelegate(EnumSourceTable.VehicleInteractState, self.VehicleToastHandle)
    self.VehicleToastHandle = nil
  end
end

function s_CSM_SSO_DisableToast:BuildToastConfigTable()
  self.ToastConfigTable = {}
  local DataTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_SystemDisableToast)
  if not DataTable then
    _SP.Logger.LogCfgError("C_SystemDisableToast", nil, nil, "[s_CSM_SSO_DisableToast] C_SystemDisableToast table not found !")
    return
  end
  for _, Row in pairs(DataTable) do
    if Row.SystemFunctionType then
      self.ToastConfigTable[Row.SystemFunctionType] = Row
    else
      _SP.Logger.LogWarn("[s_CSM_SSO_DisableToast] Invalid Toast Config in C_SystemDisableToast, SystemFunctionType is nil! RowID = %s", tostring(Row.ID))
    end
  end
end

function s_CSM_SSO_DisableToast:OnCoreTick(dt)
  if self.PendingToastID ~= nil and 0 ~= self.PendingToastID then
    local Popup = self:GetOtherSubModule("Popup")
    if nil ~= Popup then
      Popup:ShowToastWidgetByID(self.PendingToastID)
    end
    self.PendingToastID = 0
    return
  end
  if #self._OperationToastQueue > 0 then
    if self:IsInForcedGuide() then
      _SP.Logger.Log("s_CSM_SSO_DisableToast:OnCoreTick skip vehicle operation failed toast because of forced guide")
      self:_ClearOperationToastQueue(_SP.DataManager.DataEnumTypeConfig.SystemDisableSource.VehicleInteractState)
    else
      local Popup = self:GetOtherSubModule("Popup")
      if nil ~= Popup then
        Popup:ShowToastWidgetByID(self._OperationToastQueue[1])
        table.remove(self._OperationToastQueue, 1)
      end
    end
  end
end

function s_CSM_SSO_DisableToast:RegistSystemFuncToastDelegate()
  local SystemFunctionController = self.ParentSubModule:GetOtherSubModule("SystemFunctionController")
  if not SystemFunctionController then
    return
  end
  self.SystemSwitchCheckFailedDelegate = SystemFunctionController:RegisterSwitchCheckFailedDelegate(self, self.OnSystemSwitchCheckFailed)
end

function s_CSM_SSO_DisableToast:OnSystemSwitchCheckFailed(SystemFunctionType)
  if not SystemFunctionType then
    return
  end
  self:TryShowSystemFunctionDisableToast(SystemFunctionType)
end

function s_CSM_SSO_DisableToast:TryShowPSCommunicationRestrictionDialog(DisableInfoMap)
  return false
end

function s_CSM_SSO_DisableToast:TryShowSystemFunctionDisableToast(SystemFunctionType)
  if type(SystemFunctionType) ~= "number" then
    return false
  end
  local SystemFunctionController = self.ParentSubModule:GetOtherSubModule("SystemFunctionController")
  if not SystemFunctionController then
    return false
  end
  local SystemFunctionInfoCenter = SystemFunctionController:GetSubModuleSystem("SystemFunctionInfoCenter")
  if not SystemFunctionInfoCenter then
    return false
  end
  if not SystemFunctionController:IsSystemFunctionUnlock(SystemFunctionType) then
    local ToastConfig = self.ToastConfigTable[SystemFunctionType]
    if ToastConfig and self:SetPendingToast(ToastConfig.LockToast) then
      return true
    end
  end
  local FunctionInfo = SystemFunctionInfoCenter:FindFunctionInfo(SystemFunctionType)
  if not FunctionInfo then
    return false
  end
  if FunctionInfo:CheckCurrentIsEnable() then
    return false
  end
  local DisableInfoMap = FunctionInfo:GetDisableInfoMap() or {}
  if DisableInfoMap[ServerDisableSource] and self:SetPendingToast(self.ParentSubModule.SubModuleConfig.ServerDisableToastID) then
    return true
  end
  local CurrentCharacterSource = EnumSourceTable.CurrentCharacter
  local CurrentCharacterInfo = DisableInfoMap[CurrentCharacterSource]
  if CurrentCharacterInfo and CurrentCharacterInfo.DisableParams and self:SetPendingToast(CurrentCharacterInfo.DisableParams.ToastID) then
    return true
  end
  if self:TryShowPSCommunicationRestrictionDialog(DisableInfoMap) then
    return true
  end
  for DisableSource, DisableInfo in pairs(DisableInfoMap) do
    if DisableSource ~= CurrentCharacterSource and DisableInfo.DisableParams and self:SetPendingToast(DisableInfo.DisableParams.ToastID) then
      return true
    end
  end
  local ToastConfig = self.ToastConfigTable[SystemFunctionType]
  if not ToastConfig then
    return false
  end
  if ToastConfig.DisableReasonToast then
    for _, ReasonPairStr in ipairs(ToastConfig.DisableReasonToast) do
      local ReasonPair = _SP.SPUtil.split(ReasonPairStr, "=")
      local Reason = ReasonPair[1]
      local ReasonToastID = tonumber(ReasonPair[2])
      if Reason and ReasonToastID then
        local DisableSource = _SP.DataManager.DataEnumTypeConfig.SystemDisableSource[Reason] or Reason
        if DisableInfoMap[DisableSource] and self:SetPendingToast(ReasonToastID) then
          return true
        end
      end
    end
  end
  return self:SetPendingToast(ToastConfig.DisableToast)
end

function s_CSM_SSO_DisableToast:SetPendingToast(ToastID)
  if type(ToastID) ~= "number" or ToastID <= 0 then
    return false
  end
  self.PendingToastID = math.floor(ToastID)
  return true
end

function s_CSM_SSO_DisableToast:OnVehicleInteractStateChanged(InteractState, Source, bSuppressFailureToast)
  if bSuppressFailureToast then
    return
  end
  if self._OperationToastDisabledSet[Source] then
    _SP.Logger.LogWithGFrameNumber("s_CSM_SSO_DisableToast:OnVehicleInteractStateChanged skip toast because of disabled set Source = %s, InteractState = %s", tostring(Source), tostring(InteractState))
    return
  end
  if self:IsInForcedGuide() then
    _SP.Logger.Log("s_CSM_SSO_DisableToast:OnVehicleInteractStateChanged skip toast because of forced guide")
    return
  end
  if InteractState == UE.EVehicleInteractStatus.RejectSystemDisabled then
    local RideSystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.Ride
    if self:TryShowSystemFunctionDisableToast(RideSystemFunctionType) then
      return
    end
  end
  local ToastID = self.ParentSubModule.SubModuleConfig.VehicleInteractToastMap[InteractState]
  if ToastID and ToastID > 0 then
    self._OperationToastQueue[#self._OperationToastQueue + 1] = ToastID
  end
end

function s_CSM_SSO_DisableToast:SetOperationToastEnabled(Source, bEnable)
  _SP.Logger.LogWithGFrameNumber("s_CSM_SSO_DisableToast:SetOperationToastEnabled Source = %s, bEnable = %s", tostring(Source), tostring(bEnable))
  if type(Source) ~= "number" then
    _SP.Logger.LogError("s_CSM_SSO_DisableToast:SetOperationToastEnabled invalid Source type = %s, expect number", type(Source))
    return
  end
  if type(bEnable) ~= "boolean" then
    _SP.Logger.LogError("s_CSM_SSO_DisableToast:SetOperationToastEnabled invalid bEnable type = %s, expect boolean", type(bEnable))
    return
  end
  if bEnable then
    self._OperationToastDisabledSet[Source] = nil
  else
    self._OperationToastDisabledSet[Source] = true
    self:_ClearOperationToastQueue(Source)
  end
end

function s_CSM_SSO_DisableToast:_ClearOperationToastQueue(Source)
  self._OperationToastQueue = {}
end

function s_CSM_SSO_DisableToast:PrintOperationToastState()
  _SP.Logger.LogFormat("[DisableToast] OperationToast queue length = %d", #self._OperationToastQueue)
  local bAnyDisabled = false
  for Source, bDisabled in pairs(self._OperationToastDisabledSet) do
    if bDisabled then
      bAnyDisabled = true
      _SP.Logger.LogFormat("[DisableToast] OperationToast source %s = disabled(suppressed)", tostring(Source))
    end
  end
  if not bAnyDisabled then
    _SP.Logger.Log("[DisableToast] OperationToast all sources enabled(no suppression)")
  end
end

function s_CSM_SSO_DisableToast:IsInForcedGuide()
  local GuideModule = self.ParentSubModule:GetOtherSubModule("Guide")
  if GuideModule and GuideModule:IsForcedHighlight() then
    return true
  end
  return false
end

return s_CSM_SSO_DisableToast
