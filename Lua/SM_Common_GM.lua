local SM_Common_GM = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)

function SM_Common_GM:OnInitialize(MainModuleConfig)
  if self.GMEntranceButtonsVisible == nil then
    self.GMEntranceButtonsVisible = true
  end
end

function SM_Common_GM:OnUnInitialize()
end

function SM_Common_GM:OnMainLevelSwitchStateChange()
end

function SM_Common_GM:NeedAutoTickSystem()
  return true
end

function SM_Common_GM:ClearAllDebug()
  local controller = self:GetViewModel():GetWidgetLuaObject("UMG_Common_GMUI")
  if controller then
    controller:ClearAllDebug()
  end
end

function SM_Common_GM:ClearHistory()
  local controller = self:GetViewModel():GetWidgetLuaObject("UMG_Common_GMUI")
  if controller then
    controller:ClearHistory()
  end
end

function SM_Common_GM:HideGMButton()
  self.GMEntranceButtonsVisible = false
  local viewModel = self:GetViewModel()
  local controller = viewModel and type(viewModel.GetWidgetLuaObject) == "function" and viewModel:GetWidgetLuaObject("UMG_Common_GMEntrance") or nil
  if controller then
    local widget = controller.WidgetBP
    if widget and widget.Button_GM then
      widget.Button_GM:SetRenderOpacity(0)
      widget.Button_GM:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
    if widget and widget.Button_Debug then
      widget.Button_Debug:SetRenderOpacity(0)
      widget.Button_Debug:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  end
end

function SM_Common_GM:ShowGMButton()
  self.GMEntranceButtonsVisible = true
  local viewModel = self:GetViewModel()
  local controller = viewModel and type(viewModel.GetWidgetLuaObject) == "function" and viewModel:GetWidgetLuaObject("UMG_Common_GMEntrance") or nil
  if controller then
    local widget = controller.WidgetBP
    if widget and widget.Button_GM then
      widget.Button_GM:SetRenderOpacity(1)
      widget.Button_GM:SetVisibility(UE.ESlateVisibility.Visible)
    end
    if widget and widget.Button_Debug then
      widget.Button_Debug:SetRenderOpacity(1)
      widget.Button_Debug:SetVisibility(UE.ESlateVisibility.Visible)
    end
  end
end

function SM_Common_GM:SyncGMButtonVisible()
  if self.IsTearingDown == true then
    return
  end
  if self.GMEntranceButtonsVisible == false then
    self:HideGMButton()
  else
    self:ShowGMButton()
  end
end

local function SetQAGMButtonVisible(self, visible)
  local qagm = type(self.GetOtherSubModule) == "function" and self:GetOtherSubModule("QAGMSubModule") or nil
  if nil == qagm or qagm.IsTearingDown == true then
    return
  end
  if visible and "function" == type(qagm.SyncEntranceButtonVisible) then
    qagm:SyncEntranceButtonVisible()
    return
  end
  local method = visible and qagm.ShowQAGMButton or qagm.HideQAGMButton
  if type(method) == "function" then
    method(qagm)
  end
end

function SM_Common_GM:ShowQAGMButton()
  SetQAGMButtonVisible(self, true)
end

function SM_Common_GM:HideQAGMButton()
  SetQAGMButtonVisible(self, false)
end

function SM_Common_GM:IsConflictingQAGMPanelOpen()
  local qagm = type(self.GetOtherSubModule) == "function" and self:GetOtherSubModule("QAGMSubModule") or nil
  if nil == qagm or "function" ~= type(qagm.GetViewModel) then
    return false
  end
  local viewModel = qagm:GetViewModel()
  if nil == viewModel or "function" ~= type(viewModel.GetWidgetLuaObject) then
    return false
  end
  local panel = viewModel:GetWidgetLuaObject("UMG_Common_QAGMPanel")
  return nil ~= panel and panel.bIsShow == true
end

local function LogPanelError(widgetName, phase, errorMessage)
  if _SP.Logger and type(_SP.Logger.LogError) == "function" then
    _SP.Logger.LogError("[GM] panel " .. phase .. " failed: " .. tostring(widgetName) .. ": " .. tostring(errorMessage))
  end
end

function SM_Common_GM:OpenGMPanel(widgetName, closeWidgetName, compactSize)
  if self.IsTearingDown == true or self.bIsActive == false or self:IsConflictingQAGMPanelOpen() then
    return false
  end
  local viewModel = self:GetViewModel()
  if nil == viewModel then
    return false
  end
  if nil ~= closeWidgetName then
    viewModel:CloseWidget(closeWidgetName)
  end
  local opened, openError = xpcall(viewModel.OpenWidget, debug.traceback, viewModel, widgetName)
  if not opened then
    LogPanelError(widgetName, "open", openError)
    local closed, closeError = xpcall(viewModel.CloseWidget, debug.traceback, viewModel, widgetName)
    if not closed then
      LogPanelError(widgetName, "cleanup", closeError)
      local failedPanel = viewModel:GetWidgetLuaObject(widgetName)
      if failedPanel and true ~= failedPanel.bIsShow and failedPanel.WidgetBP then
        local hidden, hideError = pcall(function()
          failedPanel.WidgetBP:SetVisibility(UE.ESlateVisibility.Collapsed)
        end)
        if not hidden then
          LogPanelError(widgetName, "hide", hideError)
        end
      end
    end
  end
  local panel = viewModel:GetWidgetLuaObject(widgetName)
  if not opened or nil == panel or true ~= panel.bIsShow then
    local gm = viewModel:GetWidgetLuaObject("UMG_Common_GMUI")
    local debugPanel = viewModel:GetWidgetLuaObject("UMG_Common_DebugPanel")
    local entrance = viewModel:GetWidgetLuaObject("UMG_Common_GMEntrance")
    if (not gm or true ~= gm.bIsShow) and (not debugPanel or true ~= debugPanel.bIsShow) and (not entrance or true ~= entrance.bIsShow) then
      viewModel:OpenWidget("UMG_Common_GMEntrance")
    end
    if not self:IsConflictingQAGMPanelOpen() then
      SetQAGMButtonVisible(self, true)
    end
    return false
  end
  if "UMG_Common_DebugPanel" == widgetName and nil ~= compactSize and (type(compactSize) ~= "table" or not panel:SetCompactWindowSize(compactSize.Width, compactSize.Height)) then
    LogPanelError(widgetName, "compact size", "Width and Height must be finite positive numbers")
  end
  viewModel:CloseWidget("UMG_Common_GMEntrance")
  SetQAGMButtonVisible(self, false)
  return true
end

function SM_Common_GM:CloseGMView()
  self:GetViewModel():CloseWidget("UMG_Common_GMUI")
  self:GetViewModel():OpenWidget("UMG_Common_GMEntrance")
  SetQAGMButtonVisible(self, true)
end

function SM_Common_GM:HideDebugText()
  self:GetViewModel():CloseWidget("UMG_Common_DebugText")
end

function SM_Common_GM:ShowDebugText()
  self:GetViewModel():OpenWidget("UMG_Common_DebugText")
end

function SM_Common_GM:OpenPreviewUI(UMGName)
  self:GetSubModuleSystem("GMPreviewSystem"):OpenPreviewPanel(UMGName)
end

function SM_Common_GM:OpenMultiLanguageTest()
  self:GetViewModel():OpenWidget("UMG_Common_GMMultiLanguage")
end

function SM_Common_GM:CloseMultiLanguageTest()
  self:GetViewModel():CloseWidget("UMG_Common_GMMultiLanguage")
end

function SM_Common_GM:GetDebugPanelMainTabName()
  local controller = self:GetViewModel():GetWidgetLuaObject("UMG_Common_DebugPanel")
  if controller then
    return controller:GetCurMainTabName()
  end
end

function SM_Common_GM:OpenErrorCodeDialogTest()
  self:GetViewModel():OpenWidget("UMG_Common_GMErrorCode")
end

function SM_Common_GM:CloseErrorCodeDialogTest()
  self:GetViewModel():CloseWidget("UMG_Common_GMErrorCode")
end

return SM_Common_GM
