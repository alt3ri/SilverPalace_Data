local c_UMG_Balatro_OutsideTheGame_V2 = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local PANEL_ENTRY = "Entry"
local PANEL_DIFFICULTY = "DifficultySelect"
local PANEL_BATTLEPASS = "BattlePass"
local WIDGET_ENTRY = "UMG_Balatro_DifficultySelect_Main_V2"
local WIDGET_DIFFICULTY = "UMG_Balatro_DifficultySelect_V2"
local WIDGET_BATTLEPASS = "UMG_Balatro_BattlePass_Main"

function c_UMG_Balatro_OutsideTheGame_V2:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {}
  self._attached = {
    [WIDGET_ENTRY] = false,
    [WIDGET_DIFFICULTY] = false,
    [WIDGET_BATTLEPASS] = false
  }
  self._currentPanel = nil
  self._bExiting = false
end

function c_UMG_Balatro_OutsideTheGame_V2:OnUnInitialize()
  self._attached = nil
  self._currentPanel = nil
end

function c_UMG_Balatro_OutsideTheGame_V2:OnShow()
  self:_AttachChildren()
  self._bFirstEnter = true
  self:SwitchToPanel(PANEL_ENTRY)
  self._bFirstEnter = false
end

function c_UMG_Balatro_OutsideTheGame_V2:OnHidden()
  self:_HidePanel(WIDGET_ENTRY)
  self:_HidePanel(WIDGET_DIFFICULTY)
  self:_HidePanel(WIDGET_BATTLEPASS)
  self._currentPanel = nil
  self._bExiting = false
end

function c_UMG_Balatro_OutsideTheGame_V2:_ShowPanel(widgetName)
  self.ViewModel:OpenWidget(widgetName)
end

function c_UMG_Balatro_OutsideTheGame_V2:_HidePanel(widgetName)
  self.ViewModel:CloseWidget(widgetName)
end

function c_UMG_Balatro_OutsideTheGame_V2:_AttachChildren()
  if not self.WidgetBP or not self.WidgetBP.Slot_UI then
    _SP.Logger.LogError("c_UMG_Balatro_OutsideTheGame_V2:_AttachChildren Slot_UI not found on WidgetBP")
    return
  end
end

function c_UMG_Balatro_OutsideTheGame_V2:_TryAttachChild(widgetName)
  if self._attached and self._attached[widgetName] then
    return
  end
  local ctrl = self.ViewModel:GetWidgetLuaObject(widgetName)
  if not ctrl or not ctrl.WidgetBP then
    _SP.Logger.LogWarn(string.format("c_UMG_Balatro_OutsideTheGame_V2:_TryAttachChild %s controller / WidgetBP missing", widgetName))
    return
  end
  _SP.UIUtil.AddChildToPanel(self.WidgetBP.Slot_UI, self.WidgetBP, self.ControllerID, ctrl.WidgetBP, ctrl.ControllerID)
  self._attached[widgetName] = true
end

function c_UMG_Balatro_OutsideTheGame_V2:GetCurrentPanel()
  return self._currentPanel
end

function c_UMG_Balatro_OutsideTheGame_V2:SwitchToPanel(panelName)
  if self._currentPanel == panelName then
    return
  end
  local widgetMap = {
    [PANEL_ENTRY] = WIDGET_ENTRY,
    [PANEL_DIFFICULTY] = WIDGET_DIFFICULTY,
    [PANEL_BATTLEPASS] = WIDGET_BATTLEPASS
  }
  local target = widgetMap[panelName]
  if not target then
    _SP.Logger.LogError("c_UMG_Balatro_OutsideTheGame_V2:SwitchToPanel unknown panelName=" .. tostring(panelName))
    return
  end
  if self._currentPanel == PANEL_ENTRY and panelName ~= PANEL_ENTRY then
    local entryCtrl = self.ViewModel:GetWidgetLuaObject(WIDGET_ENTRY)
    if entryCtrl and entryCtrl.OnSwitchOut then
      entryCtrl:OnSwitchOut(nil)
      self:_HidePanel(WIDGET_ENTRY)
      self._currentPanel = panelName
      self:_OpenTargetKeepEntry(panelName, widgetMap)
      return
    end
  end
  if self._currentPanel ~= PANEL_ENTRY and panelName == PANEL_ENTRY then
    local prevPanel = self._currentPanel
    local prevWidget = widgetMap[prevPanel]
    local prevCtrl = prevWidget and self.ViewModel:GetWidgetLuaObject(prevWidget) or nil
    if prevCtrl and prevCtrl.OnSwitchOut then
      prevCtrl:OnSwitchOut(nil)
      self:_HidePanel(prevWidget)
      self._currentPanel = PANEL_ENTRY
      self:_ShowPanel(WIDGET_ENTRY)
      local entryCtrl = self.ViewModel:GetWidgetLuaObject(WIDGET_ENTRY)
      if entryCtrl and entryCtrl.OnSwitchIn then
        entryCtrl:OnSwitchIn()
      end
      for k, w in pairs(widgetMap) do
        if k ~= PANEL_ENTRY and k ~= prevPanel then
          self:_HidePanel(w)
        end
      end
      return
    end
  end
  self:_DoSwitchOpen(panelName, widgetMap)
end

function c_UMG_Balatro_OutsideTheGame_V2:_OpenTargetKeepEntry(panelName, widgetMap)
  for k, w in pairs(widgetMap) do
    if k == panelName then
      self:_ShowPanel(w)
    elseif k ~= PANEL_ENTRY then
      self:_HidePanel(w)
    end
  end
  if panelName == PANEL_BATTLEPASS then
    local battlePassSystem = self.ParentSubModule:GetSubModuleSystem("BattlePassSystem")
    if battlePassSystem and battlePassSystem.OnSwitchToBattlePass then
      battlePassSystem:OnSwitchToBattlePass(nil)
    end
  end
  local targetCtrl = self.ViewModel:GetWidgetLuaObject(widgetMap[panelName])
  if targetCtrl and targetCtrl.OnSwitchIn then
    targetCtrl:OnSwitchIn()
  end
end

function c_UMG_Balatro_OutsideTheGame_V2:_DoSwitchOpen(panelName, widgetMap)
  for k, w in pairs(widgetMap) do
    if k == panelName then
      self:_ShowPanel(w)
    else
      self:_HidePanel(w)
    end
  end
  if panelName == PANEL_ENTRY then
    local entryCtrl = self.ViewModel:GetWidgetLuaObject(WIDGET_ENTRY)
    if entryCtrl then
      if self._bFirstEnter and entryCtrl.OnEnterFromOutside then
        entryCtrl:OnEnterFromOutside()
      elseif not self._bFirstEnter and entryCtrl.OnSwitchIn then
        entryCtrl:OnSwitchIn()
      end
    end
  end
  if panelName == PANEL_BATTLEPASS then
    local battlePassSystem = self.ParentSubModule:GetSubModuleSystem("BattlePassSystem")
    if battlePassSystem and battlePassSystem.OnSwitchToBattlePass then
      battlePassSystem:OnSwitchToBattlePass(nil)
    end
  end
  if panelName ~= PANEL_ENTRY then
    local targetCtrl = self.ViewModel:GetWidgetLuaObject(widgetMap[panelName])
    if targetCtrl and targetCtrl.OnSwitchIn then
      targetCtrl:OnSwitchIn()
    end
  end
  self._currentPanel = panelName
end

function c_UMG_Balatro_OutsideTheGame_V2:RequestExitOutside()
  if self._bExiting then
    return
  end
  self._bExiting = true
  if self._currentPanel == PANEL_ENTRY then
    local entryCtrl = self.ViewModel:GetWidgetLuaObject(WIDGET_ENTRY)
    if entryCtrl and entryCtrl.OnLeaveToOutside then
      entryCtrl:OnLeaveToOutside()
    end
  end
  local entranceSystem = self.ParentSubModule and self.ParentSubModule:GetSubModuleSystem("BalatroEntranceUI")
  if entranceSystem and entranceSystem.TryExitSystem then
    entranceSystem:TryExitSystem()
  else
    _SP.Logger.LogError("[c_UMG_Balatro_OutsideTheGame_V2] RequestExitOutside: BalatroEntranceUI System missing")
  end
end

return c_UMG_Balatro_OutsideTheGame_V2
