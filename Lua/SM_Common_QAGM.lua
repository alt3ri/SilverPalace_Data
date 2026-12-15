local SM_Common_QAGM = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
local BaseClass = SM_Common_QAGM.Super
local GM_SUBMODULE_NAME = "GMSubModule"
local PANEL_WIDGET_NAME = "UMG_Common_QAGMPanel"
local CONFLICTING_GM_PANEL_NAMES = {
  "UMG_Common_GMUI",
  "UMG_Common_DebugPanel"
}

local function SetEntranceButtonVisible(self, visible)
  if self.IsTearingDown == true then
    return
  end
  self.QAGMEntranceVisible = true == visible
  local viewModel = self:GetViewModel()
  local entrance = viewModel and type(viewModel.GetWidgetLuaObject) == "function" and viewModel:GetWidgetLuaObject("UMG_Common_QAGMEntrance") or nil
  local button = entrance and entrance.WidgetBP and entrance.WidgetBP.Button_OpenQAGM
  if nil == button then
    return
  end
  button:SetRenderOpacity(visible and 1 or 0)
  button:SetVisibility(visible and UE.ESlateVisibility.Visible or UE.ESlateVisibility.Collapsed)
end

local function GetGMSubModule(self)
  if type(self.GetOtherSubModule) ~= "function" then
    return nil
  end
  return self:GetOtherSubModule(GM_SUBMODULE_NAME)
end

SM_Common_QAGM.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_QAGM/SMC_Common_QAGM"):New()
SM_Common_QAGM.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_QAGM/SL_Common_QAGM"):New()

function SM_Common_QAGM:OnInitialize()
  self.IsTearingDown = false
  if self.QAGMEntranceVisible == nil then
    self.QAGMEntranceVisible = true
  end
end

function SM_Common_QAGM:OnUnInitialize_SubModuleBase(MainModuleConfig)
  self.IsTearingDown = true
  self.bIsActive = false
  local viewModel = self:GetViewModel()
  local controller = viewModel and type(viewModel.GetWidgetLuaObject) == "function" and viewModel:GetWidgetLuaObject(PANEL_WIDGET_NAME)
  if controller and controller.WindowBridge and "function" == type(controller.DestroyExamplePreview) then
    controller:DestroyExamplePreview()
  end
  BaseClass.OnUnInitialize_SubModuleBase(self, MainModuleConfig)
end

function SM_Common_QAGM:OnUnInitialize()
  self.IsTearingDown = true
  self.bIsActive = false
end

local function IsAcceptedResult(result)
  if false == result then
    return false
  end
  if type(result) == "table" and false == result.Accepted then
    return false
  end
  return true
end

local function GetWidgetController(viewModel, widgetName)
  if nil == viewModel or type(viewModel.GetWidgetLuaObject) ~= "function" then
    return nil, false
  end
  local ok, controller = pcall(viewModel.GetWidgetLuaObject, viewModel, widgetName)
  return ok and controller or nil, true
end

local function IsWidgetShown(controller)
  if nil == controller then
    return false
  end
  if controller.bIsShow == false or false == controller.IsActive or controller.QAGMUninitialized == true then
    return false
  end
  local widget = controller.WidgetBP
  if nil == widget then
    return controller.bIsShow == true
  end
  if type(widget.GetVisibility) == "function" then
    local ok, visibility = pcall(widget.GetVisibility, widget)
    if ok and nil ~= visibility then
      local text = string.lower(tostring(visibility))
      if string.find(text, "collapsed", 1, true) or string.find(text, "hidden", 1, true) then
        return false
      end
    end
  end
  return controller.bIsShow ~= false
end

local function IsQAGMPanelReady(controller)
  if nil == controller then
    return false
  end
  local mountState = tostring(controller.MacroMountState or "")
  if "Failed" == mountState or "InvalidShell" == mountState or "CleanupPending" == mountState then
    return false
  end
  if controller.MacroLayoutReady == false and "" ~= mountState and "Idle" ~= mountState and "Validating" ~= mountState and "Mounting" ~= mountState and "Loading" ~= mountState then
    return false
  end
  if false == controller.VisibleFrameValid and "" ~= mountState and "Idle" ~= mountState and "Validating" ~= mountState and "Mounting" ~= mountState and "Loading" ~= mountState and "Mounted" ~= mountState and "LayoutPending" ~= mountState then
    return false
  end
  return true
end

local function OpenWidgetAndConfirm(viewModel, widgetName)
  local ok, result = pcall(viewModel.OpenWidget, viewModel, widgetName)
  if not ok or not IsAcceptedResult(result) then
    return false, tostring(result)
  end
  local controller, canConfirm = GetWidgetController(viewModel, widgetName)
  if not canConfirm then
    return true
  end
  if not IsWidgetShown(controller) then
    return false, "widget controller is missing or hidden: " .. widgetName
  end
  if widgetName == PANEL_WIDGET_NAME and not IsQAGMPanelReady(controller) then
    return false, controller.LastOpenError or controller.MacroMountState or "panel content is not ready"
  end
  return true
end

local function CloseWidget(viewModel, widgetName)
  local ok, result = pcall(viewModel.CloseWidget, viewModel, widgetName)
  if not ok or not IsAcceptedResult(result) then
    return false
  end
  local controller, canConfirm = GetWidgetController(viewModel, widgetName)
  if canConfirm and IsWidgetShown(controller) then
    return false
  end
  return true
end

function SM_Common_QAGM:OpenEntrance()
  if self.IsTearingDown == true or self.bIsActive == false then
    return false
  end
  local viewModel = self:GetViewModel()
  if nil == viewModel or type(viewModel.OpenWidget) ~= "function" then
    return false
  end
  local opened = OpenWidgetAndConfirm(viewModel, "UMG_Common_QAGMEntrance")
  if opened and not self:IsConflictingGMPanelOpen() then
    self:ShowQAGMButton()
  end
  return opened
end

function SM_Common_QAGM:HideQAGMButton()
  SetEntranceButtonVisible(self, false)
end

function SM_Common_QAGM:ShowQAGMButton()
  SetEntranceButtonVisible(self, true)
end

function SM_Common_QAGM:SyncEntranceButtonVisible()
  local viewModel = self:GetViewModel()
  local panel = viewModel and type(viewModel.GetWidgetLuaObject) == "function" and viewModel:GetWidgetLuaObject(PANEL_WIDGET_NAME) or nil
  SetEntranceButtonVisible(self, not self:IsConflictingGMPanelOpen() and (not panel or panel.bIsShow ~= true))
end

function SM_Common_QAGM:IsConflictingGMPanelOpen()
  local gmSubModule = GetGMSubModule(self)
  if nil == gmSubModule or type(gmSubModule.GetViewModel) ~= "function" then
    return false
  end
  local gmViewModel = gmSubModule:GetViewModel()
  if nil == gmViewModel or "function" ~= type(gmViewModel.GetWidgetLuaObject) then
    return false
  end
  for i = 1, #CONFLICTING_GM_PANEL_NAMES do
    local panel = gmViewModel:GetWidgetLuaObject(CONFLICTING_GM_PANEL_NAMES[i])
    if nil ~= panel and panel.bIsShow == true then
      return true
    end
  end
  return false
end

function SM_Common_QAGM:OpenPanel()
  if self.IsTearingDown == true or self.bIsActive == false or self:IsConflictingGMPanelOpen() then
    return false
  end
  local viewModel = self:GetViewModel()
  if nil == viewModel then
    return false
  end
  if type(viewModel.CloseWidget) ~= "function" or "function" ~= type(viewModel.OpenWidget) then
    return false
  end
  local gmSubModule = GetGMSubModule(self)
  local opened, reason = OpenWidgetAndConfirm(viewModel, PANEL_WIDGET_NAME)
  if not opened then
    if gmSubModule and "function" == type(gmSubModule.ShowGMButton) then
      gmSubModule:ShowGMButton()
    end
    self:ShowQAGMButton()
    self.LastPanelOpenError = reason
    if _SP.Logger and _SP.Logger.LogError then
      _SP.Logger.LogError("[QAGM] OpenPanel failed: %s", tostring(reason))
    end
    CloseWidget(viewModel, PANEL_WIDGET_NAME)
    self:OpenEntrance()
    return false
  end
  if gmSubModule and "function" == type(gmSubModule.HideGMButton) then
    gmSubModule:HideGMButton()
  end
  self:HideQAGMButton()
  self.LastPanelOpenError = nil
  if not CloseWidget(viewModel, "UMG_Common_QAGMEntrance") then
    CloseWidget(viewModel, PANEL_WIDGET_NAME)
    if gmSubModule and "function" == type(gmSubModule.ShowGMButton) then
      gmSubModule:ShowGMButton()
    end
    self:ShowQAGMButton()
    self:OpenEntrance()
    return false
  end
  return true
end

function SM_Common_QAGM:ClosePanel()
  local viewModel = self:GetViewModel()
  if nil == viewModel or type(viewModel.CloseWidget) ~= "function" then
    return false
  end
  if not CloseWidget(viewModel, PANEL_WIDGET_NAME) then
    return false
  end
  local gmSubModule = GetGMSubModule(self)
  if gmSubModule and "function" == type(gmSubModule.ShowGMButton) then
    gmSubModule:ShowGMButton()
  end
  self:ShowQAGMButton()
  if not self.IsTearingDown and self.bIsActive ~= false then
    return self:OpenEntrance()
  end
  return true
end

return SM_Common_QAGM
