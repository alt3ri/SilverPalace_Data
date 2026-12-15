local s_CSM_UINAB_Manager = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_UINAB_Manager:OnConstruct()
  self.ControllerIDToCustomActionBar = {}
end

function s_CSM_UINAB_Manager:OnInitialize()
  self.bShowActionBar = false
  self.CustomActionBarConfig = self.ParentSubModule.SubModuleConfig.CustomActionBarConfig
  self.MultiLanguageHandler = _SP.MultiLanguageManager:RegisterLanguageChangedDelegate(self, self.OnLanguageChanged)
  self.DevicesChangedEventID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnSPInputDevicesChanged, self, self.OnInputDevicesChanged)
  self.CPPInputHubSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPInputHubSystem.StaticClass())
  if self.CPPInputHubSystem then
    self:OnInputDevicesChanged()
  end
  self:OnLanguageChanged()
  self:CreateDefaultActionBar()
end

function s_CSM_UINAB_Manager:OnUnInitialize()
  if self.DevicesChangedEventID then
    _SP.CppEventCenter:UnRegisterCppEvent(self.DevicesChangedEventID)
  end
  if self.MultiLanguageHandler then
    _SP.MultiLanguageManager:UnRegisterLanguageChangedDelegate(self.MultiLanguageHandler)
  end
  if self.DefaultActionBar then
    self.DefaultActionBar:OnUnInit_Base()
    self.DefaultActionBar = nil
  end
  for ControllerID, CustomActionBar in pairs(self.ControllerIDToCustomActionBar) do
    CustomActionBar:OnUnInit_Base()
  end
  self.ControllerIDToCustomActionBar = {}
end

function s_CSM_UINAB_Manager:RequestActionBar(ControllerID, SelectedStyle, SlotWidget)
  if SelectedStyle == UE.EUINavigationActionBarStyle.Default then
    return
  end
  local LuaPath = self.CustomActionBarConfig[SelectedStyle]
  if not LuaPath then
    return
  end
  local ActionBarClass = _SP.MakeClass(LuaPath)
  if not ActionBarClass then
    return
  end
  self:ReleaseActionBar(ControllerID)
  local NewActionBar = ActionBarClass:New()
  NewActionBar:OnInit_Base(self, ControllerID, SelectedStyle, self.bShowActionBar)
  if NewActionBar.SetSlotWidget then
    NewActionBar:SetSlotWidget(SlotWidget)
  end
  self.ControllerIDToCustomActionBar[ControllerID] = NewActionBar
end

function s_CSM_UINAB_Manager:ReleaseActionBar(ControllerID)
  local CustomActionBar = self.ControllerIDToCustomActionBar[ControllerID]
  if nil == CustomActionBar then
    return
  end
  CustomActionBar:OnUnInit_Base()
  self.ControllerIDToCustomActionBar[ControllerID] = nil
end

function s_CSM_UINAB_Manager:UpdateActionBar(ControllerID, InEntryInfos)
  local CustomActionBar = self.ControllerIDToCustomActionBar[ControllerID]
  local TargetActionBar = CustomActionBar or self.DefaultActionBar
  if self.CurrentActionBar and self.CurrentActionBar ~= TargetActionBar then
    self.CurrentActionBar:SetEntries_Base()
    self.CurrentActionBar:UpdateEntries()
  end
  if TargetActionBar then
    TargetActionBar:SetEntries_Base(InEntryInfos)
    TargetActionBar:UpdateEntries()
  end
  self.CurrentActionBar = TargetActionBar
end

function s_CSM_UINAB_Manager:CreateDefaultActionBar()
  local LuaPath = self.CustomActionBarConfig[UE.EUINavigationActionBarStyle.Default]
  if not LuaPath then
    return
  end
  local ActionBarClass = _SP.MakeClass(LuaPath)
  if ActionBarClass then
    self.DefaultActionBar = ActionBarClass:New()
    self.DefaultActionBar:OnInit_Base(self, nil, UE.EUINavigationActionBarStyle.Default, self.bShowActionBar)
  end
  self.CurrentActionBar = self.DefaultActionBar
end

function s_CSM_UINAB_Manager:OnInputDevicesChanged()
  if not self.CPPInputHubSystem then
    _SP.Logger.LogError("SM_Common_UIManager:OnInputDeviceChanged CPPInputHubSystem IS NIL")
    return
  end
  self.bShowActionBar = 2 == self.CPPInputHubSystem.CurrentDevicePrimaryType
  if self.CurrentActionBar then
    self.CurrentActionBar:SetShow_Base(self.bShowActionBar)
    self.CurrentActionBar:UpdateVisibility()
  end
end

function s_CSM_UINAB_Manager:OnLanguageChanged()
  if self.CurrentActionBar then
    self.CurrentActionBar:UpdateEntries()
  end
end

return s_CSM_UINAB_Manager
