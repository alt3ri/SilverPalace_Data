local SM_Common_UIManager = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_UIManager.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_UIManager/SMC_Common_UIManager"):New()
SM_Common_UIManager.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_UIManager/SL_Common_UIManager"):New()

function SM_Common_UIManager:OnInitialize(MainModuleConfig)
  if self.MainModuleConfig.ModuleType ~= _SP.CommonDefine.ModuleType.VersionUpdate then
    _SP.UIManager.UIManager.TransitionWidgetController:RegisterGeneralTransitionWidget(self:GetViewModel():GetWidgetBlueprintObject("GeneralTransition"))
    _SP.UIManager:RegisterTransitionWidgetAudioConfig()
    _SP.UIManager.UITransitionController:SetDynamicTransitionScopeActive(true)
    local UIManager = _SP.UIManager.UIManager
    local TrackPoint = self:GetViewModel():GetWidgetLuaObject("UINavigationTrackPoint").WidgetBP
    if TrackPoint and TrackPoint:IsValid() and UIManager and UIManager.NavigationManager then
      self.UINavigationTrackPoint = TrackPoint
      TrackPoint:SetUINavigationManager(UIManager.NavigationManager)
    else
      _SP.Logger.LogWarn("SM_Common_UIManager: UINavigationTrackPoint registration failed")
    end
  end
  self:InsertToWidgetQueueFilterList()
  self.InputRegisterTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_LuaSysRegistLogicKeyTable)
  if not self.InputRegisterTable then
    return
  end
  self.DevicesChangedEventID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnSPInputDevicesChanged, self, self.OnInputDeviceChanged)
  self.CPPInputHubSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPInputHubSystem.StaticClass())
  if self.CPPInputHubSystem then
    self:OnInputDeviceChanged()
  end
  self.SubModule_InputHubSystem = self:GetOtherSubModule("InputSystem")
  if self.SubModule_InputHubSystem ~= nil then
    self.Handle_InputStateChanged = self.SubModule_InputHubSystem:RegisterOnInputStateChanged(self, self.OnInputStateChanged)
  end
end

function SM_Common_UIManager:OnConstruct_SubModuleBase(MainModuleConfig, SubModulePath, MainModule, WaitingList)
  if MainModuleConfig.ModuleType == _SP.CommonDefine.ModuleType.VersionUpdate then
    self.SubModuleConfig.WidgetPanelList = {}
  else
    self.SubModuleConfig.WidgetPanelList = {
      {
        WidgetName = "GeneralTransition",
        WindowLayer = _SP.CommonDefine.UIWindowLayer.LayerLoading,
        WidgetPath = "/Game/UI/VX/VX_Common/UMG/UMG_GeneralTransitions.UMG_GeneralTransitions_C",
        ZOrder = 0,
        LuaFile = _SP.CommonDefine.LuaFilePath.SubModuleControllerBase
      },
      {
        WidgetName = "UINavigationTrackPoint",
        WindowLayer = _SP.CommonDefine.UIWindowLayer.LayerTop,
        WidgetPath = "/Game/StartUpDev/UI/UIBP_P/CommonUI/WBP_UINavigationTrackPoint.WBP_UINavigationTrackPoint_C",
        ZOrder = 0,
        LuaFile = _SP.CommonDefine.LuaFilePath.SubModuleControllerBase
      }
    }
  end
  SM_Common_UIManager.Super.OnConstruct_SubModuleBase(self, MainModuleConfig, SubModulePath, MainModule, WaitingList)
end

function SM_Common_UIManager:OnInputStateChanged()
end

function SM_Common_UIManager:OnUnInitialize()
  if self.MainModuleConfig.ModuleType ~= _SP.CommonDefine.ModuleType.VersionUpdate then
    _SP.UIManager.UITransitionController:SetDynamicTransitionScopeActive(false)
    if self.UINavigationTrackPoint and self.UINavigationTrackPoint:IsValid() then
      self.UINavigationTrackPoint:SetUINavigationManager(nil)
    end
    self.UINavigationTrackPoint = nil
    _SP.UIManager.UIManager.TransitionWidgetController:UnRegisterGeneralTransitionWidget()
    if _SP.UIManager.UITransitionController ~= nil then
      _SP.UIManager.UITransitionController:OnGeneralTransitionWidgetUnregistered()
    end
  end
  if self.DevicesChangedEventID then
    _SP.CppEventCenter:UnRegisterCppEvent(self.DevicesChangedEventID)
  end
  if nil ~= self.Handle_InputStateChanged and nil ~= self.SubModule_InputHubSystem then
    self.SubModule_InputHubSystem:UnRegisterOnInputStateChanged(self.Handle_InputStateChanged)
    self.Handle_InputStateChanged = nil
  end
  self.DevicesChangedEventID = nil
  self.CPPInputHubSystem = nil
  _SP.UIManager:DeactiveUINavigation("SM_Common_UIManager")
end

function SM_Common_UIManager:OnInputDeviceChanged()
  if not self.CPPInputHubSystem then
    _SP.Logger.LogError("SM_Common_UIManager:OnInputDeviceChanged CPPInputHubSystem IS NIL")
    return
  end
  local bActive = false
  local InputDeviceType = self.CPPInputHubSystem.CurrentDevicePrimaryType
  if 2 == InputDeviceType then
    _SP.UIManager:ActiveUINavigation("SM_Common_UIManager")
    bActive = true
  elseif 1 == InputDeviceType then
    _SP.UIManager:DeactiveUINavigation("SM_Common_UIManager")
  end
end

function SM_Common_UIManager:OnReceiveInputEvent()
end

function SM_Common_UIManager:NeedAutoTickSystem()
  return true
end

function SM_Common_UIManager:InsertToWidgetQueueFilterList()
  _SP.UIManager:InsertToWidgetQueueFilterList("UMG_Common_GMUI_C")
  _SP.UIManager:InsertToWidgetQueueFilterList("UMG_Common_GMEntrance_C")
  _SP.UIManager:InsertToWidgetQueueFilterList("UMG_Common_GMTestHighUI_C")
  _SP.UIManager:InsertToWidgetQueueFilterList("UMG_Common_DebugPanel_C")
  _SP.UIManager:InsertToWidgetQueueFilterList("UMG_Common_DebugText_C")
  _SP.UIManager:InsertToWidgetQueueFilterList("UMG_Preview_FeatureInfo_C")
  _SP.UIManager:InsertToWidgetQueueFilterList("UMG_Common_GMMultiLanguage_C")
  _SP.UIManager:InsertToWidgetQueueFilterList("UMG_VersionUpdate_LogoShower_C")
  _SP.UIManager:InsertToWidgetQueueFilterList("UMG_Common_ToastArea_C")
  _SP.UIManager:InsertToWidgetQueueFilterList("UMG_DungeonUI_Popup_C")
  _SP.UIManager:InsertToWidgetQueueFilterList("UMG_Mail_Toast_C")
  _SP.UIManager:InsertToWidgetQueueFilterList("UMG_Navigation_NPC_Title_C")
  _SP.UIManager:InsertToWidgetQueueFilterList("UMG_Navigation_NPC_State_C")
  _SP.UIManager:InsertToWidgetQueueFilterList("UMG_Navigation_NPC_C")
  _SP.UIManager:InsertToWidgetQueueFilterList("UMG_Navigation_C")
  _SP.UIManager:InsertToWidgetQueueFilterList("UMG_NavigationTrack_Default_C")
end

function SM_Common_UIManager:UpdateGMNavigationInfo()
end

function SM_Common_UIManager:GetGamepadAxisValueDirection(MoveVec)
  local X, Y = MoveVec.X, MoveVec.Y
  local absX, absY = math.abs(X), math.abs(Y)
  local th = self.SubModuleConfig.AxisThreshold_Right
  local dir
  if absX > absY and absX > th then
    dir = X > 0 and 3 or 2
  elseif absX <= absY and absY > th then
    dir = Y > 0 and 0 or 1
  end
  local direction = _SP.UIManager.UIManagerConfig.UINavigationEvent.None
  if 0 == dir then
    direction = _SP.UIManager.UIManagerConfig.UINavigationEvent.Up
  elseif 1 == dir then
    direction = _SP.UIManager.UIManagerConfig.UINavigationEvent.Down
  elseif 2 == dir then
    direction = _SP.UIManager.UIManagerConfig.UINavigationEvent.Left
  elseif 3 == dir then
    direction = _SP.UIManager.UIManagerConfig.UINavigationEvent.Right
  end
  return direction
end

return SM_Common_UIManager
