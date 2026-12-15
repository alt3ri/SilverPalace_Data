local SM_Common_Air_Duct = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_Common_Air_Duct.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_Air_Duct/SMC_Common_Air_Duct"):New()
SM_Common_Air_Duct.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_Air_Duct/SL_Common_Air_Duct"):New()
SM_Common_Air_Duct.WidgetName_UnlockPanel = "UMG_Popup_Air_Duct_UnLocK_Panel"
SM_Common_Air_Duct.SystemFunctionGroup_DuctUnlockUI = "DuctUnlockUI"
SM_Common_Air_Duct.SystemReason_UnlockPanel = "DuctUnlockUI"
SM_Common_Air_Duct.CameraConfigID = 1

function SM_Common_Air_Duct:OnConstruct(MainModuleConfig)
  self.OnUnlockPanelCloseDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.TimerEvent_CameraAnimation = _SP.DeclarationUtil:LuaTimerEvent()
  self.TimerEvent_CameraAnimation:Bind(self, self.OnCameraAnimEnd)
end

function SM_Common_Air_Duct:OnInitialize(MainModuleConfig)
  self.HandleProxy = self:InitializeSystemFunctionHandle({
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.DuctUnlockUI,
    WidgetName = SM_Common_Air_Duct.WidgetName_UnlockPanel
  })
end

function SM_Common_Air_Duct:OnUnInitialize()
  self:_StopCameraIn()
  self.TimerEvent_CameraAnimation = nil
  self.DuctID = nil
  self.UnlockPanelOpened = nil
  self.OnUnlockPanelCloseDelegate = nil
  self.HandleProxy = nil
end

function SM_Common_Air_Duct:NeedAutoTickSystem()
  return true
end

function SM_Common_Air_Duct:NeedAutoTickSubModule()
  return true
end

function SM_Common_Air_Duct:OnCoreTick(DeltaTime)
  if self.TimerEvent_CameraAnimation ~= nil then
    self.TimerEvent_CameraAnimation:TickEvent(DeltaTime)
  end
end

function SM_Common_Air_Duct:OnSystemFunctionActive(Params, SystemFunctionType)
  local DuctID = self:_GetDuctIDFromActiveParams(Params)
  if nil == DuctID then
    _SP.Logger.LogWarn("SM_Common_Air_Duct:OnSystemFunctionActive DuctID is nil")
    self:_FinishActive()
    return
  end
  if not self:_IsDuctLocked(DuctID) then
    _SP.Logger.LogWarn(string.format("SM_Common_Air_Duct:OnSystemFunctionActive DuctID=%s is not locked, skip unlock panel", tostring(DuctID)))
    self:_FinishActive()
    return
  end
  self.DuctID = DuctID
  self.UnlockPanelOpened = true
  self:_PlayCameraIn(DuctID)
end

function SM_Common_Air_Duct:OnSystemFunctionDeActive(Params, SystemFunctionType)
  self:_StopCameraIn()
  local ClosedDuctID, bWasOpened = self:_ConsumePanelCloseState()
  local Proxy = self:GetSystemFunctionHandleProxy(SystemFunctionType)
  if nil ~= Proxy then
    Proxy:CloseWidget(self, Proxy.FunctionHandleParam)
  end
  if bWasOpened then
    self:_BroadcastUnlockPanelClose(ClosedDuctID)
  end
end

function SM_Common_Air_Duct:_ConsumePanelCloseState()
  local ClosedDuctID = self.DuctID
  local bWasOpened = self.UnlockPanelOpened == true
  self.DuctID = nil
  self.UnlockPanelOpened = nil
  return ClosedDuctID, bWasOpened
end

function SM_Common_Air_Duct:_BroadcastUnlockPanelClose(DuctID)
  if self.OnUnlockPanelCloseDelegate == nil then
    return
  end
  self.OnUnlockPanelCloseDelegate:Broadcast(DuctID)
end

function SM_Common_Air_Duct:_GetDuctIDFromActiveParams(Params)
  if nil == Params or nil == Params.ActiveParams then
    return nil
  end
  local UnlockParams = Params.ActiveParams[SM_Common_Air_Duct.SystemReason_UnlockPanel]
  if nil == UnlockParams then
    return nil
  end
  return UnlockParams.DuctID
end

function SM_Common_Air_Duct:TrackDataReport_Duct_Interaction(Params)
  Params = Params or {}
  local config = _SP.TrackSystem.Config
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.item_id = tonumber(Params.item_id) or 0
  event_data.button_name = tostring(Params.button_name or "")
  event_data.resource_num = tonumber(Params.resource_num) or 0
  event_data.status = tostring(Params.status or "")
  _SP.TrackSystem:ActiveFunctionalTrack(config.Event_ID.Click, config.CategoryType.Air_Duct, config.SubCategoryType.Air_Duct_Interaction, event_data)
end

function SM_Common_Air_Duct:_FinishActive()
  if self.HandleProxy ~= nil then
    self.HandleProxy:OnSystemFunctionActiveFinish()
  end
end

function SM_Common_Air_Duct:_PlayCameraIn(DuctID)
  local DuctCfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_DuctInstanceObject, DuctID)
  if nil == DuctCfg or nil == DuctCfg.Location or nil == DuctCfg.Rotation then
    _SP.Logger.LogCfgError("P_DuctInstanceObject", DuctID, "Location", "SM_Common_Air_Duct:_PlayCameraIn duct config invalid")
    self:OnCameraAnimEnd()
    return
  end
  if nil == _SP.CameraSystem or nil == _SP.BaseType or nil == _SP.TypeConversion then
    _SP.Logger.LogWarn("SM_Common_Air_Duct:_PlayCameraIn camera module is nil")
    self:OnCameraAnimEnd()
    return
  end
  local CameraConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_DuctConfig, SM_Common_Air_Duct.CameraConfigID)
  if nil == CameraConfig or nil == CameraConfig.OffsetPosition or nil == CameraConfig.RelativeRotation or nil == CameraConfig.FOV or nil == CameraConfig.BlendInTime or nil == CameraConfig.BlendOutTime then
    _SP.Logger.LogCfgError("C_DuctConfig", SM_Common_Air_Duct.CameraConfigID, "OffsetPosition", "SM_Common_Air_Duct:_PlayCameraIn camera config invalid")
    self:OnCameraAnimEnd()
    return
  end
  local DuctLocation = _SP.BaseType.FVector:new(DuctCfg.Location.x, DuctCfg.Location.y, DuctCfg.Location.z)
  local DuctRotation = _SP.BaseType.FRotator:new(DuctCfg.Rotation.pitch, DuctCfg.Rotation.yaw, DuctCfg.Rotation.roll)
  local PlayLocation = _SP.TypeConversion.NewTransform(DuctLocation, DuctRotation)
  if nil == PlayLocation then
    self:OnCameraAnimEnd()
    return
  end
  local TargetPosition = _SP.BaseType.FVector:new(CameraConfig.OffsetPosition.x, CameraConfig.OffsetPosition.y, CameraConfig.OffsetPosition.z)
  local TargetRotation = _SP.BaseType.FRotator:new(CameraConfig.RelativeRotation.pitch, CameraConfig.RelativeRotation.yaw, CameraConfig.RelativeRotation.roll)
  local CameraTransform = _SP.TypeConversion.NewTransform(TargetPosition, TargetRotation)
  self.TimerEvent_CameraAnimation:Start(false, CameraConfig.BlendInTime + CameraConfig.BlendOutTime)
  self.AnimCameraID = _SP.CameraSystem:ActivateAnimCameraBySinglePoint(PlayLocation, CameraConfig.FOV, CameraTransform, CameraConfig.BlendInTime, CameraConfig.BlendOutTime)
end

function SM_Common_Air_Duct:OnCameraAnimEnd()
  self:OpenWidget(SM_Common_Air_Duct.WidgetName_UnlockPanel)
end

function SM_Common_Air_Duct:_StopCameraIn()
  if self.TimerEvent_CameraAnimation ~= nil then
    self.TimerEvent_CameraAnimation:Reset()
  end
  if nil ~= self.AnimCameraID and 0 ~= self.AnimCameraID then
    _SP.CameraSystem:DeactivateAnimCamera(self.AnimCameraID)
    self.AnimCameraID = nil
  end
end

function SM_Common_Air_Duct:_IsDuctLocked(DuctID)
  local DuctModule = self:GetOtherSubModule("Duct")
  if nil == DuctModule then
    _SP.Logger.LogWarn("SM_Common_Air_Duct:_IsDuctLocked Duct module is nil")
    return true
  end
  local State = DuctModule:GetDuctLockState(DuctID)
  if nil == State then
    _SP.Logger.LogWarn(string.format("SM_Common_Air_Duct:_IsDuctLocked Duct state is nil, DuctID=%s", tostring(DuctID)))
    return true
  end
  return State == _SP.DataManager.DataEnumTypeConfig.DuctState.Locked
end

function SM_Common_Air_Duct:OpenUnlockPanel(DuctID)
  if nil == DuctID then
    _SP.Logger.LogWarn("SM_Common_Air_Duct:OpenUnlockPanel DuctID is nil")
    return false
  end
  if not self:_IsDuctLocked(DuctID) then
    _SP.Logger.LogWarn(string.format("SM_Common_Air_Duct:OpenUnlockPanel DuctID=%s is already unlocked", tostring(DuctID)))
    return false
  end
  local SwitcherHandle = _SP.SystemFunctionController:SwitchMutexGroup(SM_Common_Air_Duct.SystemFunctionGroup_DuctUnlockUI, _SP.SystemFunctionController.Config.SwitchReason.UserOperation, SM_Common_Air_Duct.SystemReason_UnlockPanel, {DuctID = DuctID}, false)
  return nil ~= SwitcherHandle
end

function SM_Common_Air_Duct:CloseUnlockPanel()
  if self.HandleProxy ~= nil and self.HandleProxy:TryExitSystem() then
    return true
  end
  self:_StopCameraIn()
  self:CloseWidget(SM_Common_Air_Duct.WidgetName_UnlockPanel)
  local ClosedDuctID, bWasOpened = self:_ConsumePanelCloseState()
  if bWasOpened then
    self:_BroadcastUnlockPanelClose(ClosedDuctID)
  end
  return false
end

function SM_Common_Air_Duct:RegisterOnUnlockPanelClose(luaobject, callback, ...)
  if self.OnUnlockPanelCloseDelegate == nil then
    return -1
  end
  return self.OnUnlockPanelCloseDelegate:Register(luaobject, callback, ...)
end

function SM_Common_Air_Duct:UnregisterOnUnlockPanelClose(BindID)
  if self.OnUnlockPanelCloseDelegate == nil or nil == BindID then
    return
  end
  self.OnUnlockPanelCloseDelegate:UnRegister(BindID)
end

function SM_Common_Air_Duct:GetUnlockDuctID()
  return self.DuctID
end

function SM_Common_Air_Duct:GetUnlockCost(DuctID)
  if nil == DuctID then
    return nil, nil
  end
  local DuctCfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_DuctInstanceObject, DuctID)
  if nil == DuctCfg then
    _SP.Logger.LogCfgError("P_DuctInstanceObject", DuctID, "CostID", "SM_Common_Air_Duct:GetUnlockCost Duct config is nil")
    return nil, nil
  end
  return DuctCfg.CostID, DuctCfg.CostCount
end

function SM_Common_Air_Duct:GetCurrencyIconPath(CostID)
  if nil == CostID then
    return nil
  end
  local MoneyCfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_MoneyTable, CostID)
  if nil == MoneyCfg or nil == MoneyCfg.IconPath then
    _SP.Logger.LogCfgError("C_MoneyTable", CostID, "IconPath", "SM_Common_Air_Duct:GetCurrencyIconPath IconPath is nil")
    return nil
  end
  return MoneyCfg.IconPath
end

function SM_Common_Air_Duct:GetCurrencyName(CostID)
  if nil == CostID then
    return nil
  end
  local MoneyCfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_MoneyTable, CostID)
  if nil == MoneyCfg or nil == MoneyCfg.NameID then
    _SP.Logger.LogCfgError("C_MoneyTable", CostID, "NameID", "SM_Common_Air_Duct:GetCurrencyName NameID is nil")
    return nil
  end
  return _SP.MultiLanguageManager:GetLanguageTransData(MoneyCfg.NameID)
end

return SM_Common_Air_Duct
