local UINavigationActionBarManager = {}
local DEFAULT_WIDGET_PATH = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_UINavigationActionBar/UMG_ActionBar_Gamepad.UMG_ActionBar_Gamepad_C"
local POPUP_WIDGET_PATH = "/Game/UI/Common/UIBP_P/CommonSubModule/SubModule_UINavigationActionBar/UMG_ActionBar_Gamepad_Popup.UMG_ActionBar_Gamepad_Popup_C"
local DEFAULT_WIDGET_LAYER = UE.ESPGameUIWindowLayer.LayerTop
local DEFAULT_WIDGET_ZORDER = 999
local POPUP_POOL_INIT_COUNT = 1

function UINavigationActionBarManager:OnConstruct()
  self.ControllerIDToCustomActionBar = {}
  self.PopupPoolHandle = nil
  self.PopupOwnerWidgets = {}
  self.PendingPopupWidgetRequests = {}
  self.bCommonUICreated = false
  self.CustomActionBarConfig = {
    [UE.EUINavigationActionBarStyle.Default] = "Global/GlobalSystem/UIManager/ActionBar/lt_UMG_ActionBar_Gamepad",
    [UE.EUINavigationActionBarStyle.Popup] = "Global/GlobalSystem/UIManager/ActionBar/lt_UMG_ActionBar_Gamepad_Popup"
  }
  self.bShowActionBar = false
end

function UINavigationActionBarManager:OnInitialize()
  _SP.Logger.Log("UINavigationActionBarManager:OnInitialize")
  self.MultiLanguageHandler = _SP.MultiLanguageManager:RegisterLanguageChangedDelegate(self, self.OnLanguageChanged)
  self.DevicesChangedEventID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnSPInputDevicesChanged, self, self.OnInputDevicesChanged)
  self.CPPInputHubSystem = UE.USPGameSystemManager.Get(_SP.OwningGameInstance):GetGameSystem(UE.USPInputHubSystem.StaticClass())
  if self.CPPInputHubSystem then
    self:OnInputDevicesChanged()
  end
end

function UINavigationActionBarManager:OnCreateCommonUI()
  _SP.Logger.Log("UINavigationActionBarManager:OnCreateCommonUI")
  self.bCommonUICreated = true
  self:EnsureDefaultActionBar()
  if self.DefaultActionBar and not self.DefaultActionBar.ActionWidget then
    self.DefaultActionBar:OnInit()
  end
  if self.CurrentActionBar then
    self.CurrentActionBar:UpdateEntries()
    self.CurrentActionBar:UpdateVisibility()
  end
end

function UINavigationActionBarManager:OnUnInitialize()
  _SP.Logger.Log("UINavigationActionBarManager:OnUnInitialize")
  if self.DevicesChangedEventID then
    _SP.CppEventCenter:UnRegisterCppEvent(self.DevicesChangedEventID)
    self.DevicesChangedEventID = nil
  end
  if self.MultiLanguageHandler then
    _SP.MultiLanguageManager:UnRegisterLanguageChangedDelegate(self.MultiLanguageHandler)
    self.MultiLanguageHandler = nil
  end
  for ControllerID, CustomActionBar in pairs(self.ControllerIDToCustomActionBar) do
    CustomActionBar:OnUnInit_Base()
    self.ControllerIDToCustomActionBar[ControllerID] = nil
  end
  if self.DefaultActionBar then
    self.DefaultActionBar:OnUnInit_Base()
    self.DefaultActionBar = nil
  end
  self:ReleaseDefaultActionBarWidget()
  self:ReleaseAllPopupActionBarWidgets()
  self.CurrentActionBar = nil
  self.CPPInputHubSystem = nil
end

function UINavigationActionBarManager:OnUIPoolReleasedForLevelSwitch()
  self.CurrentActionBar = nil
  for ControllerID, CustomActionBar in pairs(self.ControllerIDToCustomActionBar) do
    CustomActionBar:OnUnInit_Base()
    self.ControllerIDToCustomActionBar[ControllerID] = nil
  end
  if self.DefaultActionBar then
    self.DefaultActionBar:OnUnInit_Base()
    self.DefaultActionBar = nil
  end
  self:ReleaseDefaultActionBarWidget()
  self.PopupPoolHandle = nil
  self.PopupOwnerWidgets = {}
  self.PendingPopupWidgetRequests = {}
end

function UINavigationActionBarManager:RequestActionBar(ControllerID, SelectedStyle, SlotWidget)
  _SP.Logger.Log("UINavigationActionBarManager:RequestActionBar ControllerID=%s SelectedStyle=%s SlotWidget=%s", tostring(ControllerID), tostring(SelectedStyle), tostring(SlotWidget))
  self:EnsureDefaultActionBar()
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

function UINavigationActionBarManager:ReleaseActionBar(ControllerID)
  _SP.Logger.Log("UINavigationActionBarManager:ReleaseActionBar ControllerID=%s", tostring(ControllerID))
  local CustomActionBar = self.ControllerIDToCustomActionBar[ControllerID]
  if not CustomActionBar then
    return
  end
  local bWasCurrent = self.CurrentActionBar == CustomActionBar
  if bWasCurrent then
    CustomActionBar:SetEntries_Base()
    CustomActionBar:UpdateEntries()
  end
  CustomActionBar:OnUnInit_Base()
  self.ControllerIDToCustomActionBar[ControllerID] = nil
  if bWasCurrent then
    self.CurrentActionBar = self.DefaultActionBar
    if self.CurrentActionBar then
      self.CurrentActionBar:SetShow_Base(self.bShowActionBar)
      self.CurrentActionBar:UpdateVisibility()
    end
  end
end

function UINavigationActionBarManager:UpdateActionBar(ControllerID, InEntryInfos)
  local EntryCount = 0
  if InEntryInfos then
    if InEntryInfos.Num then
      EntryCount = InEntryInfos:Num()
    elseif type(InEntryInfos) == "table" then
      EntryCount = #InEntryInfos
    end
  end
  _SP.Logger.Log("UINavigationActionBarManager:UpdateActionBar ControllerID=%s EntryCount=%s CurrentActionBar=%s", tostring(ControllerID), tostring(EntryCount), tostring(self.CurrentActionBar))
  self:EnsureDefaultActionBar()
  local CustomActionBar = -1 == ControllerID and self.CurrentActionBar or self.ControllerIDToCustomActionBar[ControllerID]
  local TargetActionBar = CustomActionBar or self.DefaultActionBar
  if self.CurrentActionBar and self.CurrentActionBar ~= TargetActionBar then
    self.CurrentActionBar:SetEntries_Base()
    self.CurrentActionBar:UpdateEntries()
  end
  if TargetActionBar then
    TargetActionBar:SetShow_Base(self.bShowActionBar)
    TargetActionBar:SetEntries_Base(InEntryInfos)
    TargetActionBar:UpdateEntries()
  end
  self.CurrentActionBar = TargetActionBar
end

function UINavigationActionBarManager:OnWidgetClosed(ControllerID)
  self:ReleaseActionBar(ControllerID)
end

function UINavigationActionBarManager:OnInputDevicesChanged()
  _SP.Logger.Log("UINavigationActionBarManager:OnInputDevicesChanged")
  if not self.CPPInputHubSystem then
    return
  end
  self.bShowActionBar = 2 == self.CPPInputHubSystem.CurrentDevicePrimaryType
  _SP.Logger.Log("UINavigationActionBarManager:OnInputDevicesChanged DeviceType=%s bShowActionBar=%s", tostring(self.CPPInputHubSystem.CurrentDevicePrimaryType), tostring(self.bShowActionBar))
  if self.DefaultActionBar then
    self.DefaultActionBar:SetShow_Base(self.bShowActionBar)
    self.DefaultActionBar:UpdateVisibility()
  end
  for _, CustomActionBar in pairs(self.ControllerIDToCustomActionBar) do
    if CustomActionBar then
      CustomActionBar:SetShow_Base(self.bShowActionBar)
      CustomActionBar:UpdateVisibility()
    end
  end
end

function UINavigationActionBarManager:OnLanguageChanged()
  if self.CurrentActionBar then
    self.CurrentActionBar:UpdateEntries()
  end
end

function UINavigationActionBarManager:EnsureDefaultActionBar()
  _SP.Logger.Log("UINavigationActionBarManager:EnsureDefaultActionBar DefaultActionBar=%s", tostring(self.DefaultActionBar))
  if self.DefaultActionBar then
    return self.DefaultActionBar
  end
  local ActionBarClass = _SP.MakeClass(self.CustomActionBarConfig[UE.EUINavigationActionBarStyle.Default])
  if not ActionBarClass then
    return nil
  end
  self.DefaultActionBar = ActionBarClass:New()
  _SP.Logger.Log("UINavigationActionBarManager:EnsureDefaultActionBar Create DefaultActionBar ActionBarClass=%s", tostring(ActionBarClass))
  self.DefaultActionBar:OnInit_Base(self, nil, UE.EUINavigationActionBarStyle.Default, self.bShowActionBar)
  self.CurrentActionBar = self.CurrentActionBar or self.DefaultActionBar
  return self.DefaultActionBar
end

function UINavigationActionBarManager:GetDefaultActionBarWidget()
  _SP.Logger.Log("UINavigationActionBarManager:GetDefaultActionBarWidget DefaultActionBarWidget=%s bCommonUICreated=%s", tostring(self.DefaultActionBarWidget), tostring(self.bCommonUICreated))
  if self.DefaultActionBarWidget then
    return self.DefaultActionBarWidget
  end
  if not _SP.UIManager or not _SP.UIManager.UIManager then
    return nil
  end
  if not self.bCommonUICreated or not _SP.UIManager:GetMainWidget() then
    _SP.Logger.LogWarn("UINavigationActionBarManager:GetDefaultActionBarWidget CommonUI not ready bCommonUICreated=%s MainWidget=%s", tostring(self.bCommonUICreated), tostring(_SP.UIManager:GetMainWidget()))
    return nil
  end
  local WidgetClass = UE.LoadClass(DEFAULT_WIDGET_PATH)
  if not WidgetClass then
    _SP.Logger.LogWarn("UINavigationActionBarManager:GetDefaultActionBarWidget WidgetClass is nil")
    return nil
  end
  self.DefaultActionBarWidget = UE.UWidgetBlueprintLibrary.Create(_SP.GetWorld(), WidgetClass)
  if self.DefaultActionBarWidget then
    _SP.Logger.Log("UINavigationActionBarManager:GetDefaultActionBarWidget Create widget=%s layer=%s zorder=%s", tostring(self.DefaultActionBarWidget), tostring(DEFAULT_WIDGET_LAYER), tostring(DEFAULT_WIDGET_ZORDER))
    _SP.UIManager.UIManager:AddWidgetToLayer_FromManager(DEFAULT_WIDGET_LAYER, self.DefaultActionBarWidget, DEFAULT_WIDGET_ZORDER)
    self.DefaultActionBarWidget:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  return self.DefaultActionBarWidget
end

function UINavigationActionBarManager:ReleaseDefaultActionBarWidget()
  if self.DefaultActionBarWidget then
    self.DefaultActionBarWidget:RemoveFromParent()
    self.DefaultActionBarWidget = nil
  end
end

function UINavigationActionBarManager:CreatePopupActionBarWidget(PopupOwner)
  _SP.Logger.Log("UINavigationActionBarManager:CreatePopupActionBarWidget")
  if not _SP.UIManager then
    _SP.Logger.LogWarn("UINavigationActionBarManager:CreatePopupActionBarWidget UIManager is nil")
    return false
  end
  if type(PopupOwner) ~= "table" then
    _SP.Logger.LogWarn("UINavigationActionBarManager:CreatePopupActionBarWidget invalid PopupOwner")
    return false
  end
  if self.PendingPopupWidgetRequests[PopupOwner] or self.PopupOwnerWidgets[PopupOwner] then
    _SP.Logger.LogWarn("UINavigationActionBarManager:CreatePopupActionBarWidget duplicate PopupOwner=%s", tostring(PopupOwner))
    return false
  end
  self.PendingPopupWidgetRequests[PopupOwner] = true
  self:EnsurePopupPool()
  if not self.PopupPoolHandle then
    self.PendingPopupWidgetRequests[PopupOwner] = nil
    return false
  end
  self:TryFulfillPendingPopupRequests()
  return true
end

function UINavigationActionBarManager:EnsurePopupPool()
  if self.PopupPoolHandle then
    return
  end
  local PoolHandle = _SP.UIManager:CreateUIPool(POPUP_WIDGET_PATH, POPUP_POOL_INIT_COUNT, nil, nil, self, self._OnPopupPoolCreated)
  if not PoolHandle then
    _SP.Logger.LogWarn("UINavigationActionBarManager:EnsurePopupPool CreateUIPool failed")
    return
  end
  self.PopupPoolHandle = PoolHandle
end

function UINavigationActionBarManager:_OnPopupPoolCreated(UIPoolHandle)
  if not UIPoolHandle then
    _SP.Logger.LogWarn("UINavigationActionBarManager:_OnPopupPoolCreated UIPoolHandle is nil")
    return
  end
  self.PopupPoolHandle = UIPoolHandle
  self:TryFulfillPendingPopupRequests()
end

function UINavigationActionBarManager:_OnPopupPoolExpansion(handleID)
  self:TryFulfillPendingPopupRequests()
end

function UINavigationActionBarManager:TryFulfillPendingPopupRequests()
  local PoolHandle = self.PopupPoolHandle
  if not PoolHandle or not PoolHandle:IsCreateFinishedAndIdle() then
    return
  end
  local PendingOwners = {}
  for PopupOwner, _ in pairs(self.PendingPopupWidgetRequests) do
    PendingOwners[#PendingOwners + 1] = PopupOwner
  end
  for i = 1, #PendingOwners do
    local PopupOwner = PendingOwners[i]
    if self.PendingPopupWidgetRequests[PopupOwner] then
      local Widget = PoolHandle:Pick(nil, nil)
      if not Widget then
        _SP.UIManager:ExpandUIPoolAsync(PoolHandle, 1, self, self._OnPopupPoolExpansion)
        return
      end
      self.PendingPopupWidgetRequests[PopupOwner] = nil
      self.PopupOwnerWidgets[PopupOwner] = Widget
      Widget:SetVisibility(UE.ESlateVisibility.Collapsed)
      if PopupOwner.OnPopupWidgetCreated then
        PopupOwner:OnPopupWidgetCreated(Widget)
      end
    end
  end
end

function UINavigationActionBarManager:DestroyPopupActionBarWidget(PopupOwner)
  _SP.Logger.Log("UINavigationActionBarManager:DestroyPopupActionBarWidget PopupOwner=%s", tostring(PopupOwner))
  if type(PopupOwner) ~= "table" then
    return
  end
  if self.PendingPopupWidgetRequests[PopupOwner] then
    self.PendingPopupWidgetRequests[PopupOwner] = nil
    return
  end
  local Widget = self.PopupOwnerWidgets[PopupOwner]
  if not Widget then
    return
  end
  self.PopupOwnerWidgets[PopupOwner] = nil
  Widget:RemoveFromParent()
  if self.PopupPoolHandle then
    self.PopupPoolHandle:Push(Widget)
  end
end

function UINavigationActionBarManager:ReleaseAllPopupActionBarWidgets()
  self.PendingPopupWidgetRequests = {}
  if self.PopupPoolHandle then
    for _, Widget in pairs(self.PopupOwnerWidgets) do
      if Widget then
        Widget:RemoveFromParent()
      end
    end
    _SP.UIManager:DestroyUIPool(self.PopupPoolHandle)
    self.PopupPoolHandle = nil
  end
  self.PopupOwnerWidgets = {}
end

return UINavigationActionBarManager
