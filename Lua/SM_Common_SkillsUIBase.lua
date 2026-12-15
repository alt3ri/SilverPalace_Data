local SM_Common_SkillsUIBase = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)

function SM_Common_SkillsUIBase:OnInitialize(MainModuleConfig)
  self.CreateWidgetHandleIDTab = {}
  self.LoadedWidgetHandleIDTab = {}
  self.ControllerIDs = {}
  self.ControllerList = {}
  self.LoadUMGWidget = {}
  self.UMG_NameType = {}
end

function SM_Common_SkillsUIBase:OnUnInitialize()
  for _, HandleIDList in pairs(self.LoadedWidgetHandleIDTab or {}) do
    for _, HandleID in pairs(HandleIDList) do
      _SP.UIManager.UILoader:ReleaseLoadedAsset(HandleID)
    end
  end
  self.LoadedWidgetHandleIDTab = {}
end

function SM_Common_SkillsUIBase:SetUIOpen(IsOpen)
  if self.IsOpen == nil then
    self.IsOpen = false
  end
  if self.IsOpen == IsOpen then
    return
  end
  self.IsOpen = IsOpen
  if not self:CheckWidgetLoaded() then
    return
  else
    self:OpenAllUI()
  end
end

function SM_Common_SkillsUIBase:OpenAllUI()
  if not self.IsOpen then
    self:CloseWidget(self.UMG_NameType.EnergyPercentUI)
    if self.UMG_NameType.CrosshairUI then
      self:CloseWidget(self.UMG_NameType.CrosshairUI)
    end
    if self.UMG_NameType.ExtraEffectUI then
      self:CloseWidget(self.UMG_NameType.ExtraEffectUI)
    end
  else
    self:OpenWidget(self.UMG_NameType.EnergyPercentUI)
    if self.UMG_NameType.CrosshairUI then
      self:OpenWidget(self.UMG_NameType.CrosshairUI)
    end
    if self.UMG_NameType.ExtraEffectUI then
      self:OpenWidget(self.UMG_NameType.ExtraEffectUI)
    end
  end
end

function SM_Common_SkillsUIBase:UpdateEnergyInfoByTick(CharacterInfo)
end

function SM_Common_SkillsUIBase:ShowCrosshair(bHas, bSame)
  if not self.UMG_NameType.CrosshairUI then
    return
  end
  local c_UMG_Crosshair = self:GetViewModel():GetWidgetLuaObject(self.UMG_NameType.CrosshairUI)
  if c_UMG_Crosshair then
    c_UMG_Crosshair:ShowCrosshair(bHas, bSame)
  end
end

function SM_Common_SkillsUIBase:UpdateCrosshairInfoByTick(CharacterInfo)
  if not self.UMG_NameType.CrosshairUI then
    return
  end
  local c_UMG_Crosshair = self:GetViewModel():GetWidgetLuaObject(self.UMG_NameType.CrosshairUI)
  if c_UMG_Crosshair then
    c_UMG_Crosshair:UpdateCrosshairInfoByTick(CharacterInfo)
  end
end

function SM_Common_SkillsUIBase:OnLoadSkillsWidget(SMName)
  _SP.Logger.Log("SM_Common_SkillsUIBase : OnLoadSkillsWidget SMName=%s  ", SMName)
  for k, v in pairs(self.SubModuleConfig.WidgetList) do
    _SP.Logger.Log("SM_Common_SkillsUIBase : before OnCreateWidget SMName=%s k=%s  ", SMName, k)
    self:OnCreateWidget(SMName, v.WidgetName, v)
  end
end

function SM_Common_SkillsUIBase:OnDestroySKillsWidget()
  _SP.Logger.Log("SM_Common_SkillsUIBase : OnDestroySKillsWidget ")
  for k, v in pairs(self.SubModuleConfig.WidgetList) do
    self:OnDestroyCreatedUserWidget(v.WidgetName)
  end
end

function SM_Common_SkillsUIBase:OnCreateWidget(SMName, Tag, WidgetInfo, ...)
  if not self.CreateWidgetHandleIDTab[Tag] then
    _SP.Logger.Log("SM_Common_SkillsUIBase : after OnCreateWidget SMName=%s Tag=%s  ", SMName, Tag)
    self.CreateWidgetHandleIDTab[Tag] = _SP.UIManager.UILoader:LoadUserWidget_Dynamic(self:GetOtherSubModule(SMName), {WidgetInfo}, WidgetInfo.WidgetName, self, self.OnLoadOverCurrencyWidget, SMName, Tag)
  end
end

function SM_Common_SkillsUIBase:OnLoadOverCurrencyWidget(HandleID, LoadedWidget, SMName, Tag)
  _SP.Logger.Log("SM_Common_SkillsUIBase : OnLoadOverCurrencyWidget SMName=%s Tag=%s  ", SMName, Tag)
  local CurPopSubModule = self:GetOtherSubModule(SMName)
  self.ControllerIDs[Tag] = _SP.UIManager.UILoader:CreateUserWidget_Dynamic({HandleID}, true, CurPopSubModule, CurPopSubModule:GetViewModel().ViewModelID, self, self.OnShowCurrencyWidget, SMName, Tag)
  self.LoadedWidgetHandleIDTab[Tag] = self.CreateWidgetHandleIDTab[Tag] or {HandleID}
  self.CreateWidgetHandleIDTab[Tag] = nil
end

function SM_Common_SkillsUIBase:OnShowCurrencyWidget(HandleID, SMName, Tag)
  _SP.Logger.Log("SM_Common_SkillsUIBase : OnShowCurrencyWidget SMName=%s Tag=%s  ", SMName, Tag)
  local CurPopSubModule = self:GetOtherSubModule(SMName)
  self.ControllerList[Tag] = CurPopSubModule:GetViewModel():GetWidgetLuaObjectByID(self.ControllerIDs[Tag][1])
  if string.find(Tag, "UMG_SkillP") then
    self:InitSkillStatusBar(Tag)
  end
  if self.IsOpen and self:CheckWidgetLoaded() then
    self:OpenAllUI()
  end
end

function SM_Common_SkillsUIBase:OnDestroyCreatedUserWidget(Tag)
  if self.ControllerIDs[Tag] ~= nil then
    _SP.UIManager.UILoader:DestroyCreatedUserWidget(self.ControllerIDs[Tag][1])
    self.ControllerList[Tag] = nil
    self.ControllerIDs[Tag] = nil
    if nil ~= self.LoadedWidgetHandleIDTab[Tag] then
      for _, HandleID in pairs(self.LoadedWidgetHandleIDTab[Tag]) do
        _SP.UIManager.UILoader:ReleaseLoadedAsset(HandleID)
      end
      self.LoadedWidgetHandleIDTab[Tag] = nil
    end
    _SP.Logger.Log("SM_Common_SkillsUIBase : OnDestroyCreatedUserWidget Tag=%s  ", Tag)
  end
end

function SM_Common_SkillsUIBase:InitSkillStatusBar(Tag)
  local BarWidgetName = self.SubModuleConfig.WidgetList.UMG_SkillBar.WidgetName
  local StatusBar = self:GetOtherSubModule("CommonUISubModule"):GetViewModel():GetWidgetLuaObject("UMG_StatusBar")
  local Widget = self:GetViewModel():GetWidgetBlueprintObject(BarWidgetName)
  if Widget then
    StatusBar:AddBarWidget(Widget)
    self:GetViewModel():CloseWidget(BarWidgetName)
  else
    _SP.Logger.LogWarn("SM_Common_SkillsUIBase:InitAllSkillStatusBar Widget is nil, BarWidgetName: %s", BarWidgetName)
  end
end

function SM_Common_SkillsUIBase:CheckWidgetLoaded()
  for k, v in pairs(self.SubModuleConfig.WidgetList) do
    _SP.Logger.Log("SM_Common_SkillsUIBase : CheckWidgetLoaded Tag=%s  ", v.WidgetName)
    if not self.ControllerList[v.WidgetName] then
      return false
    end
  end
  return true
end

return SM_Common_SkillsUIBase
