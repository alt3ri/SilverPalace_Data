local ExamplePreviewHost = require("Module/CommonSubModule/SubModule_QAGM/QAGMPreviewHost")
local Support = require("Module/CommonSubModule/SubModule_QAGM/QAGMSupport")
local Navigation = require("Module/CommonSubModule/SubModule_QAGM/Controller/QAGMPreviewNavigation")
local Content = require("Module/CommonSubModule/SubModule_QAGM/Controller/QAGMPreviewContent")
local State = require("Module/CommonSubModule/SubModule_QAGM/QAGMProductionState")
local Parameters = require("Module/CommonSubModule/SubModule_QAGM/Controller/QAGMParameterRegion")
local WindowBridge = require("Module/CommonSubModule/SubModule_QAGM/Controller/QAGMWindowBridge")
local ResultPresentation = require("Module/CommonSubModule/SubModule_QAGM/QAGMResultPresentation")
local ResultDetails = require("Module/CommonSubModule/SubModule_QAGM/Controller/QAGMResultDetails")
local Visuals = require("Module/CommonSubModule/SubModule_QAGM/QAGMVisuals")
local ResultView = require("Module/CommonSubModule/SubModule_QAGM/Controller/QAGMResultView")
local PanelPresentation = require("Module/CommonSubModule/SubModule_QAGM/Controller/QAGMPanelPresentation")
local c_UMG_QAGM_PreviewHost = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

local function SetVisibility(widget, visible, visibleState)
  if nil ~= widget and type(widget.SetVisibility) == "function" then
    if visible then
    end
    widget:SetVisibility(visibleState or UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
  end
end

local function SetViewportMouseCapture(self, capture, force)
  local desired = true == capture
  if not force and self and self.ViewportMouseCaptureState == desired then
    return true
  end
  local getter = self and self.GetOtherSubModule
  if type(getter) ~= "function" then
    return false
  end
  local resolved, input = pcall(getter, self, "InputSystem")
  if not resolved or nil == input or "function" ~= type(input.SetViewportCaptureMouseMode) then
    return false
  end
  local ok, result = pcall(input.SetViewportCaptureMouseMode, input, desired)
  if ok and false ~= result then
    if desired and "function" == type(input.SetForbidPlayerLookInput) then
      pcall(input.SetForbidPlayerLookInput, input, false)
    end
    self.ViewportMouseCaptureState = desired
    return true
  end
  return false
end

local function HidePresentationShell(self)
  local widget = self and self.WidgetBP
  if nil == widget then
    return
  end
  SetVisibility(widget.QAGMPanelInstance, false)
  SetVisibility(widget.QAGMCompactInstance, false)
  SetVisibility(widget.ScaleBox_CompactPresentation, false)
end

local function IsWidgetValid(widget)
  if nil ~= Support and type(Support.IsWidgetValid) == "function" then
    return Support.IsWidgetValid(widget)
  end
  return nil ~= widget
end

local function ReadWidgetText(widget)
  if nil == widget or type(widget.GetText) ~= "function" then
    return nil
  end
  local ok, value = pcall(widget.GetText, widget)
  return ok and value or nil
end

local function WriteWidgetText(widget, value)
  if nil ~= widget and nil ~= value and type(widget.SetText) == "function" then
    pcall(widget.SetText, widget, value)
  end
end

local function ReadWidgetValue(widget, getter, fallback)
  if nil ~= widget and type(widget[getter]) == "function" then
    local ok, value = pcall(widget[getter], widget)
    if ok and nil ~= value then
      return value
    end
  end
  return fallback
end

local function LoadingWidgets(self)
  local widgets = self and self.WidgetBP
  local preview = self and self.ExamplePreview
  local mode = preview and string.lower(tostring(preview.MountedMode or "")) or "maximized"
  if ("compact" == mode or "minimal" == mode) and widgets and IsWidgetValid(widgets.QAGMCompactInstance) then
    local compact = widgets.QAGMCompactInstance
    local title = "minimal" == mode and compact.Text_MinimalSummary or compact.Text_CompactTitle
    return compact, title, nil
  end
  local panel = widgets and widgets.QAGMPanelInstance
  return panel, panel and panel.Text_Title, panel and panel.Text_Description
end

local function SetLoadingPresentation(self, state, detail)
  local panel, title, description = LoadingWidgets(self)
  if not IsWidgetValid(panel) then
    return false
  end
  local root = self and self.WidgetBP
  local snapshot = self.LoadingPresentation
  if nil == snapshot or snapshot.Panel ~= panel or snapshot.TitleWidget ~= title then
    snapshot = {
      Panel = panel,
      TitleWidget = title,
      DescriptionWidget = description,
      Title = ReadWidgetText(title),
      Description = ReadWidgetText(description),
      PanelOpacity = ReadWidgetValue(panel, "GetRenderOpacity", 1),
      PanelVisibility = ReadWidgetValue(panel, "GetVisibility", UE.ESlateVisibility.Visible),
      TitleVisibility = ReadWidgetValue(title, "GetVisibility", nil),
      DescriptionVisibility = ReadWidgetValue(description, "GetVisibility", nil),
      RootVisibility = ReadWidgetValue(root, "GetVisibility", nil)
    }
    self.LoadingPresentation = snapshot
  end
  local failed = "failed" == state
  WriteWidgetText(title, failed and "\229\145\189\228\187\164\229\138\160\232\189\189\229\164\177\232\180\165" or "\230\173\163\229\156\168\229\138\160\232\189\189\229\145\189\228\187\164\226\128\166")
  WriteWidgetText(description, detail or failed and "\229\145\189\228\187\164\229\184\131\229\177\128\230\154\130\230\151\182\228\184\141\229\143\175\231\148\168\239\188\140\232\175\183\229\133\179\233\151\173\229\144\142\233\135\141\232\175\149\227\128\130" or "\230\173\163\229\156\168\229\135\134\229\164\135\229\145\189\228\187\164\229\136\151\232\161\168\239\188\140\232\175\183\231\168\141\229\128\153\226\128\166")
  local initialLoading = "loading" == state and self.VisibleFrameValid ~= true
  local preview = self and self.ExamplePreview
  local mode = preview and string.lower(tostring(preview.MountedMode or "")) or "maximized"
  if initialLoading then
    if type(panel.SetRenderOpacity) == "function" then
      panel:SetRenderOpacity(0)
    end
    if "function" == type(panel.SetVisibility) then
      panel:SetVisibility(UE.ESlateVisibility.HitTestInvisible)
    end
  elseif "compact" ~= mode and "minimal" ~= mode then
    if nil ~= root and "function" == type(root.SetVisibility) then
      root:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    end
    if type(panel.SetRenderOpacity) == "function" then
      panel:SetRenderOpacity(1)
    end
    if "function" == type(panel.SetVisibility) then
      panel:SetVisibility(UE.ESlateVisibility.Visible)
    end
  end
  if not initialLoading and nil ~= title and "function" == type(title.SetVisibility) then
    title:SetVisibility(UE.ESlateVisibility.HitTestInvisible)
  end
  if not initialLoading and nil ~= description and "function" == type(description.SetVisibility) then
    description:SetVisibility(UE.ESlateVisibility.HitTestInvisible)
  end
  self.LoadingState = state or "loading"
  return true
end

local function ClearLoadingPresentation(self)
  local snapshot = self and self.LoadingPresentation
  if nil == snapshot then
    return
  end
  if nil ~= snapshot.Panel then
    WriteWidgetText(snapshot.TitleWidget, snapshot.Title)
    WriteWidgetText(snapshot.DescriptionWidget, snapshot.Description)
    if nil ~= snapshot.PanelOpacity and type(snapshot.Panel.SetRenderOpacity) == "function" then
      snapshot.Panel:SetRenderOpacity(snapshot.PanelOpacity)
    end
    if nil ~= snapshot.PanelVisibility and "function" == type(snapshot.Panel.SetVisibility) then
      snapshot.Panel:SetVisibility(snapshot.PanelVisibility)
    end
    if nil ~= snapshot.TitleVisibility and nil ~= snapshot.TitleWidget and "function" == type(snapshot.TitleWidget.SetVisibility) then
      snapshot.TitleWidget:SetVisibility(snapshot.TitleVisibility)
    end
    if nil ~= snapshot.DescriptionVisibility and nil ~= snapshot.DescriptionWidget and "function" == type(snapshot.DescriptionWidget.SetVisibility) then
      snapshot.DescriptionWidget:SetVisibility(snapshot.DescriptionVisibility)
    end
    if nil ~= snapshot.RootVisibility and nil ~= self.WidgetBP and "function" == type(self.WidgetBP.SetVisibility) then
      self.WidgetBP:SetVisibility(snapshot.RootVisibility)
    end
  end
  self.LoadingPresentation = nil
  self.LoadingState = nil
end

local function PrepareLayoutPresentation(widget)
  if not IsWidgetValid(widget) then
    return nil
  end
  local opacity, visibility = 1, UE.ESlateVisibility.Visible
  if type(widget.GetRenderOpacity) == "function" then
    local ok, value = pcall(widget.GetRenderOpacity, widget)
    if ok and nil ~= value then
      opacity = value
    end
  end
  if "function" == type(widget.GetVisibility) then
    local ok, value = pcall(widget.GetVisibility, widget)
    if ok and nil ~= value then
      visibility = value
    end
  end
  local pending = {
    Widget = widget,
    Opacity = opacity,
    Visibility = visibility
  }
  if "function" == type(widget.SetRenderOpacity) then
    widget:SetRenderOpacity(0)
  end
  if "function" == type(widget.SetVisibility) then
    widget:SetVisibility(UE.ESlateVisibility.HitTestInvisible)
  end
  return pending
end

local function RestoreLayoutPresentation(pending)
  if nil == pending or not IsWidgetValid(pending.Widget) then
    return
  end
  if type(pending.Widget.SetRenderOpacity) == "function" then
    pending.Widget:SetRenderOpacity(pending.Opacity)
  end
  if "function" == type(pending.Widget.SetVisibility) then
    pending.Widget:SetVisibility(pending.Visibility)
  end
end

local function FinishContentLayout(self)
  local pending = self.ContentLayoutPending
  self.ContentLayoutPending = nil
  RestoreLayoutPresentation(pending)
  local preview = self.ExamplePreview
  if pending and preview and preview.Window and preview.Window.Mode == "Minimal" and pending.Widget == self:GetModeHost("compact") and IsWidgetValid(pending.Widget) and type(pending.Widget.SetVisibility) == "function" then
    pending.Widget:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  ClearLoadingPresentation(self)
end

local function IsAccepted(result)
  return false ~= result and (type(result) ~= "table" or false ~= result.Accepted)
end

local RESULT_TTL_SECONDS = 3
local SEARCH_DEBOUNCE_SECONDS = 0.3

local function ResultWidget(self)
  local widgets = self and self.WidgetBP or nil
  return widgets and (widgets.Text_Result or widgets.Text_ExecutionResult) or nil
end

local function ResultSurface(self)
  return self.WidgetBP and self.WidgetBP.Border_ResultSurface or nil
end

local function ClearResult(self)
  self.ResultGeneration = (self.ResultGeneration or 0) + 1
  if not ResultDetails.Unbind(self) then
    return false
  end
  local handle = self.ResultTick
  if nil ~= handle then
    local ticker = _SP.LuaCoreTicker
    if nil == ticker or type(ticker.UnRegisterLuaCoreTick) ~= "function" then
      return false
    end
    local ok, result = pcall(function()
      local unregistered = ticker:UnRegisterLuaCoreTick(handle)
      return unregistered
    end)
    if not ok or false == result then
      return false
    end
    self.ResultTick = nil
  end
  self.ResultAge, self.ResultViewState = nil, nil
  SetVisibility(ResultWidget(self), false)
  SetVisibility(ResultSurface(self), false)
end

local function CancelSearchRefresh(self)
  local handle = self.SearchRefreshTick
  if nil ~= handle and nil ~= _SP.LuaCoreTicker and type(_SP.LuaCoreTicker.UnRegisterLuaCoreTick) == "function" then
    local ok, result = pcall(function()
      local unregistered = _SP.LuaCoreTicker:UnRegisterLuaCoreTick(handle)
      return unregistered
    end)
    if not ok or false == result then
      return false
    end
    self.SearchRefreshTick = nil
  elseif nil ~= handle then
    return false
  end
  self.SearchRefreshAge = nil
  return true
end

local function CancelPreviewBuild(self, expectedHandle, expectedPending)
  if nil ~= expectedPending and self.PendingPreviewBuild ~= expectedPending then
    return true
  end
  if nil ~= expectedHandle and self.PreviewBuildTick ~= expectedHandle then
    return true
  end
  self.PendingPreviewBuild = nil
  self.PreviewBuildTask = nil
  self.PreviewBuildTaskOptions = nil
  self.PreviewBuildInProgress = false
  self.BuildingProjection = false
  if nil ~= self.ExamplePreview then
    self.ExamplePreview.Building = false
  end
  local handle = self.PreviewBuildTick
  if nil == handle then
    return true
  end
  local ticker = _SP.LuaCoreTicker
  if nil == ticker or type(ticker.UnRegisterLuaCoreTick) ~= "function" then
    return false
  end
  local ok, result = pcall(function()
    local unregistered = ticker:UnRegisterLuaCoreTick(handle)
    return unregistered
  end)
  if ok and false ~= result then
    self.PreviewBuildTick = nil
  end
  return nil == self.PreviewBuildTick
end

local function CancelPreviewOpen(self, expectedHandle, expectedToken)
  if nil ~= expectedToken and self.PreviewOpenToken ~= expectedToken then
    return true
  end
  self.PreviewOpenToken = (self.PreviewOpenToken or 0) + 1
  if nil ~= expectedHandle and self.PreviewOpenTick ~= expectedHandle then
    return true
  end
  local handle = self.PreviewOpenTick
  self.PreviewOpenTick = nil
  if nil == handle then
    return true
  end
  local ticker = _SP.LuaCoreTicker
  if nil == ticker or type(ticker.UnRegisterLuaCoreTick) ~= "function" then
    self.PreviewOpenTick = handle
    return false
  end
  local ok, result = pcall(function()
    local unregistered = ticker:UnRegisterLuaCoreTick(handle)
    return unregistered
  end)
  if not ok or false == result then
    self.PreviewOpenTick = handle
    return false
  end
  return true
end

local function RefreshSearchNow(self, preview, state)
  local result = self:BuildExamplePreview({
    Snapshot = preview.Catalog,
    CategoryKey = state:GetNavigation(),
    TabKey = state:GetTab(),
    Mode = preview.MountedMode
  })
  PanelPresentation.Sync(self)
  return nil ~= result
end

local function ScheduleSearchRefresh(self)
  local preview, state = self.ExamplePreview, self.ProductionState
  if nil == preview or nil == state or state.Closed then
    return false
  end
  local ticker = _SP.LuaCoreTicker
  if nil == ticker or type(ticker.RegisterLuaCoreTick) ~= "function" then
    return RefreshSearchNow(self, preview, state)
  end
  self.SearchRefreshAge = 0
  if nil ~= self.SearchRefreshTick then
    return true
  end
  
  local function OnSearchRefreshTick(owner, deltaTime)
    local currentPreview, currentState = owner.ExamplePreview, owner.ProductionState
    if nil == currentPreview or nil == currentState or currentState.Closed then
      CancelSearchRefresh(owner)
      return
    end
    owner.SearchRefreshAge = (owner.SearchRefreshAge or 0) + math.max(tonumber(deltaTime) or 0, 0)
    if owner.SearchRefreshAge < SEARCH_DEBOUNCE_SECONDS then
      return
    end
    CancelSearchRefresh(owner)
    local result = owner:BuildExamplePreview({
      Snapshot = currentPreview.Catalog,
      CategoryKey = currentState:GetNavigation(),
      TabKey = currentState:GetTab(),
      Mode = currentPreview.MountedMode
    })
    PanelPresentation.Sync(owner)
    return result
  end
  
  local registered, handle = pcall(function()
    local handle = ticker:RegisterLuaCoreTick(self, OnSearchRefreshTick)
    return handle
  end)
  self.SearchRefreshTick = registered and handle or nil
  if nil == self.SearchRefreshTick then
    return RefreshSearchNow(self, preview, state)
  end
  return true
end

local function ScheduleResultClear(self, duration)
  if false == ClearResult(self) then
    return false
  end
  duration = tonumber(duration) or RESULT_TTL_SECONDS
  if duration <= 0 then
    return
  end
  local ticker = _SP.LuaCoreTicker
  if nil == ticker or type(ticker.RegisterLuaCoreTick) ~= "function" then
    return
  end
  local generation, state = self.ResultGeneration, self.ProductionState
  self.ResultAge = 0
  
  local function OnResultTick(owner, deltaTime)
    if owner.ResultGeneration ~= generation or owner.ProductionState ~= state or nil == state or state.Closed then
      return
    end
    local elapsed = tonumber(deltaTime) or 0
    if elapsed < 0 or elapsed ~= elapsed or elapsed == math.huge then
      elapsed = 0
    end
    owner.ResultAge = (owner.ResultAge or 0) + elapsed
    ResultView.Update(owner)
    if owner.ResultAge >= duration and ResultView.CanExpire(owner) then
      ClearResult(owner)
    end
  end
  
  local ok, handle = pcall(function()
    local registered = ticker:RegisterLuaCoreTick(self, OnResultTick)
    return registered
  end)
  if not ok or nil == handle then
    self.ResultAge = nil
    return false
  end
  self.ResultTick = handle
  return true
end

local function ValidTipText(value)
  if type(value) ~= "string" then
    return nil
  end
  local text = value:gsub("\r\n?", "\n"):gsub("%c", function(character)
    return "\n" == character and "\n" or " "
  end):gsub("[ \t]+", " "):gsub([[
^[ 	
]+]], ""):gsub([[
[ 	
]+$]], "")
  return "" ~= text and text or nil
end

local function ValidTipDuration(value)
  value = tonumber(value)
  if nil == value or value ~= value or value == math.huge or value == -math.huge or value < 0 then
    return nil
  end
  return value
end

function c_UMG_QAGM_PreviewHost:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    QAGMCompactInstance_ResizeHandle_Left_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    QAGMCompactInstance_QAGMCompactContentHost_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    QAGMCompactInstance_QAGMCompactContentHost_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    QAGMCompactInstance_QAGMCompactContentHost_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    QAGMCompactInstance_QAGMCompactContentHost_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    QAGMCompactInstance_Text_CompactTitle_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    QAGMCompactInstance_Text_CompactTitle_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    QAGMCompactInstance_Text_CompactTitle_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    QAGMCompactInstance_Text_CompactTitle_Justification = _SP.CommonDefine.WidgetLuaBindingType.ETextJustifyType,
    QAGMCompactInstance_Text_CompactTitle_ShrinkWrapWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    QAGMCompactInstance_Text_CompactTitle_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    QAGMCompactInstance_Text_CompactTitle_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    QAGMCompactInstance_Text_CompactTitle_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    QAGMCompactInstance_Text_CompactTitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    QAGMCompactInstance_Button_Expand_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    QAGMCompactInstance_Button_Expand_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    QAGMCompactInstance_Button_Expand_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    QAGMCompactInstance_Button_Expand_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    QAGMCompactInstance_Button_Expand_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    QAGMCompactInstance_Text_Minimal_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    QAGMCompactInstance_Text_Minimal_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    QAGMCompactInstance_Text_Minimal_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    QAGMCompactInstance_Text_Minimal_Justification = _SP.CommonDefine.WidgetLuaBindingType.ETextJustifyType,
    QAGMCompactInstance_Text_Minimal_ShrinkWrapWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    QAGMCompactInstance_Text_Minimal_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    QAGMCompactInstance_Text_Minimal_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    QAGMCompactInstance_Text_Minimal_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    QAGMCompactInstance_Text_Minimal_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    QAGMCompactInstance_Button_Minimal_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    QAGMCompactInstance_Button_Minimal_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    QAGMCompactInstance_Button_Minimal_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    QAGMCompactInstance_Button_Minimal_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    QAGMCompactInstance_Button_Minimal_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    QAGMCompactInstance_Text_MinimalSummary_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    QAGMCompactInstance_Text_MinimalSummary_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    QAGMCompactInstance_Text_MinimalSummary_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    QAGMCompactInstance_Text_MinimalSummary_Justification = _SP.CommonDefine.WidgetLuaBindingType.ETextJustifyType,
    QAGMCompactInstance_Text_MinimalSummary_ShrinkWrapWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    QAGMCompactInstance_Text_MinimalSummary_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    QAGMCompactInstance_Text_MinimalSummary_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    QAGMCompactInstance_Text_MinimalSummary_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    QAGMCompactInstance_Text_MinimalSummary_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    QAGMCompactInstance_Text_Close_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    QAGMCompactInstance_Text_Close_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    QAGMCompactInstance_Text_Close_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    QAGMCompactInstance_Text_Close_Justification = _SP.CommonDefine.WidgetLuaBindingType.ETextJustifyType,
    QAGMCompactInstance_Text_Close_ShrinkWrapWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    QAGMCompactInstance_Text_Close_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    QAGMCompactInstance_Text_Close_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    QAGMCompactInstance_Text_Close_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    QAGMCompactInstance_Text_Close_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    QAGMCompactInstance_Button_Close_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    QAGMCompactInstance_Button_Close_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    QAGMCompactInstance_Button_Close_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    QAGMCompactInstance_Button_Close_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    QAGMCompactInstance_Button_Close_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    QAGMCompactInstance_Text_Restore_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    QAGMCompactInstance_Text_Restore_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    QAGMCompactInstance_Text_Restore_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    QAGMCompactInstance_Text_Restore_Justification = _SP.CommonDefine.WidgetLuaBindingType.ETextJustifyType,
    QAGMCompactInstance_Text_Restore_ShrinkWrapWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    QAGMCompactInstance_Text_Restore_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    QAGMCompactInstance_Text_Restore_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    QAGMCompactInstance_Text_Restore_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    QAGMCompactInstance_Text_Restore_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    QAGMCompactInstance_Button_Restore_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    QAGMCompactInstance_Button_Restore_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    QAGMCompactInstance_Button_Restore_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    QAGMCompactInstance_Button_Restore_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    QAGMCompactInstance_Button_Restore_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    QAGMCompactInstance_HorizontalBox_TitleBar_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    QAGMCompactInstance_HorizontalBox_TitleBar_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    QAGMCompactInstance_HorizontalBox_TitleBar_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    QAGMCompactInstance_HorizontalBox_TitleBar_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    QAGMCompactInstance_VerticalBox_Layout_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    QAGMCompactInstance_VerticalBox_Layout_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    QAGMCompactInstance_VerticalBox_Layout_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    QAGMCompactInstance_VerticalBox_Layout_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    QAGMCompactInstance_Border_CompactSurface_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    QAGMCompactInstance_Border_CompactSurface_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    QAGMCompactInstance_Border_CompactSurface_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    QAGMCompactInstance_Border_CompactSurface_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    QAGMPanelInstance_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    QAGMPanelInstance_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    QAGMPanelInstance_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    QAGMPanelInstance_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    QAGMPanelInstance_Text_Title_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    QAGMPanelInstance_Text_Title_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    QAGMPanelInstance_Text_Title_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    QAGMPanelInstance_Text_Title_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    QAGMPanelInstance_Text_Title_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    QAGMPanelInstance_Text_Title_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    QAGMPanelInstance_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    QAGMPanelInstance_Border_TitleBar_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    QAGMPanelInstance_Border_TitleBar_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    QAGMPanelInstance_Border_TitleBar_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    QAGMPanelInstance_Border_TitleBar_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    QAGMPanelInstance_Text_Description_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    QAGMPanelInstance_Text_Description_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    QAGMPanelInstance_Text_Description_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    QAGMPanelInstance_Text_Description_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    QAGMPanelInstance_Text_Description_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    QAGMPanelInstance_Text_Description_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    QAGMPanelInstance_Text_Description_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    QAGMPanelInstance_HorizontalBox_Header_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    QAGMPanelInstance_HorizontalBox_Header_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    QAGMPanelInstance_HorizontalBox_Header_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    QAGMPanelInstance_HorizontalBox_Header_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    QAGMPanelInstance_ScrollBox_Header_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    QAGMPanelInstance_ScrollBox_Header_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    QAGMPanelInstance_ScrollBox_Header_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    QAGMPanelInstance_ScrollBox_Header_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    QAGMPanelInstance_Button_Close_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    QAGMPanelInstance_Button_Close_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    QAGMPanelInstance_Button_Close_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    QAGMPanelInstance_Button_Close_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    QAGMPanelInstance_Button_Close_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    QAGMPanelInstance_Button_Compact_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    QAGMPanelInstance_Button_Compact_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    QAGMPanelInstance_Button_Compact_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    QAGMPanelInstance_Button_Compact_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    QAGMPanelInstance_Button_Compact_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    QAGMPanelInstance_HorizontalBox_WindowOperations_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    QAGMPanelInstance_HorizontalBox_WindowOperations_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    QAGMPanelInstance_HorizontalBox_WindowOperations_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    QAGMPanelInstance_HorizontalBox_WindowOperations_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    QAGMPanelInstance_Overlay_WindowOperations_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    QAGMPanelInstance_Overlay_WindowOperations_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    QAGMPanelInstance_Overlay_WindowOperations_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    QAGMPanelInstance_Overlay_WindowOperations_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    QAGMPanelInstance_QAGMParserContentHost_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    QAGMPanelInstance_QAGMParserContentHost_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    QAGMPanelInstance_QAGMParserContentHost_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    QAGMPanelInstance_QAGMParserContentHost_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    QAGMPanelInstance_VerticalBox_Content_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    QAGMPanelInstance_VerticalBox_Content_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    QAGMPanelInstance_VerticalBox_Content_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    QAGMPanelInstance_VerticalBox_Content_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    QAGMPanelInstance_VerticalBox_Sidebar_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    QAGMPanelInstance_VerticalBox_Sidebar_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    QAGMPanelInstance_VerticalBox_Sidebar_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    QAGMPanelInstance_VerticalBox_Sidebar_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    QAGMPanelInstance_HorizontalBox_MainContent_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    QAGMPanelInstance_HorizontalBox_MainContent_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    QAGMPanelInstance_HorizontalBox_MainContent_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    QAGMPanelInstance_HorizontalBox_MainContent_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    QAGMPanelInstance_Border_MainPanelSurface_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    QAGMPanelInstance_Border_MainPanelSurface_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    QAGMPanelInstance_Border_MainPanelSurface_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    QAGMPanelInstance_Border_MainPanelSurface_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CanvasPanel_Root_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    CanvasPanel_Root_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    CanvasPanel_Root_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    CanvasPanel_Root_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    QAGMCompactInstance_ResizeHandle_Left_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    QAGMCompactInstance_ResizeHandle_Left_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    QAGMCompactInstance_ResizeHandle_Left_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    QAGMCompactInstance_ResizeHandle_Top_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    QAGMCompactInstance_ResizeHandle_Top_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    QAGMCompactInstance_ResizeHandle_Top_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    QAGMCompactInstance_ResizeHandle_Top_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    QAGMCompactInstance_ResizeHandle_TopLeft_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    QAGMCompactInstance_ResizeHandle_TopLeft_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    QAGMCompactInstance_ResizeHandle_TopLeft_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    QAGMCompactInstance_ResizeHandle_TopLeft_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    QAGMCompactInstance_ResizeHandle_BottomLeft_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    QAGMCompactInstance_ResizeHandle_BottomLeft_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    QAGMCompactInstance_ResizeHandle_BottomLeft_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    QAGMCompactInstance_ResizeHandle_BottomLeft_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    QAGMCompactInstance_ResizeHandle_Right_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    QAGMCompactInstance_ResizeHandle_Right_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    QAGMCompactInstance_ResizeHandle_Right_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    QAGMCompactInstance_ResizeHandle_Right_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    QAGMCompactInstance_ResizeHandle_BottomRight_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    QAGMCompactInstance_ResizeHandle_BottomRight_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    QAGMCompactInstance_ResizeHandle_BottomRight_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    QAGMCompactInstance_ResizeHandle_BottomRight_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    QAGMCompactInstance_ResizeHandle_TopRight_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    QAGMCompactInstance_ResizeHandle_TopRight_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    QAGMCompactInstance_ResizeHandle_TopRight_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    QAGMCompactInstance_ResizeHandle_TopRight_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    QAGMCompactInstance_ScaleHandle_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    QAGMCompactInstance_ScaleHandle_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    QAGMCompactInstance_ScaleHandle_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    QAGMCompactInstance_ScaleHandle_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    QAGMCompactInstance_ResizeHandle_Bottom_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    QAGMCompactInstance_ResizeHandle_Bottom_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    QAGMCompactInstance_ResizeHandle_Bottom_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    QAGMCompactInstance_ResizeHandle_Bottom_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    QAGMCompactInstance_DragSurface_Title_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    QAGMCompactInstance_DragSurface_Title_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    QAGMCompactInstance_DragSurface_Title_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    QAGMCompactInstance_DragSurface_Title_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    QAGMCompactInstance_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    QAGMCompactInstance_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    QAGMCompactInstance_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    QAGMCompactInstance_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_OutsideMask_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_OutsideMask_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_OutsideMask_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_OutsideMask_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_OutsideMask_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    QAGMParameterHost_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    QAGMParameterHost_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    QAGMParameterHost_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    QAGMParameterHost_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    DragSurface_Stage_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    DragSurface_Stage_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    DragSurface_Stage_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    DragSurface_Stage_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Border_ResultSurface_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Border_ResultSurface_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Border_ResultSurface_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Border_ResultSurface_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_Result_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Result_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_Result_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Result_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Result_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Result_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_Result_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle
  }
  self.ExamplePreview = nil
  self.QAGMSystem = _SP.QAGMSystem
  self.CatalogListenerRegistered = false
  self.DynamicCardControllerIds = {}
  self.DynamicNavigationControllerIds = {}
  self.DynamicTabControllerIds = {}
  self.DynamicNavigationWidgets = {}
  self.DynamicTabWidgets = {}
  self.LastBuildError = nil
  self.MacroLayoutReady = false
  self.VisibleFrameValid = false
  self.MacroMountState = "Idle"
  self.LoadingPresentation = nil
  self.LoadingState = nil
  self.PreviewOpenTick = nil
  self.PreviewOpenToken = 0
  HidePresentationShell(self)
  if nil ~= self.QAGMSystem and type(self.QAGMSystem.AddCatalogListener) == "function" then
    self.CatalogListenerRegistered = self.QAGMSystem:AddCatalogListener(self, function(owner, change)
      return owner:OnCatalogReloaded(change)
    end)
  end
end

function c_UMG_QAGM_PreviewHost:OnCatalogReloaded(_)
  local operator = self:GetQAGMSystem("QAGMOperator")
  if nil ~= operator and type(operator.ReloadProfiles) == "function" then
    local result = operator:ReloadProfiles()
    if type(result) == "table" and result.Accepted == false then
      return false
    end
  end
  local preview, state = self.ExamplePreview, self.ProductionState
  if nil == preview or nil == state then
    return true
  end
  self:CancelParameterSession()
  local result = self:BuildExamplePreview({
    CategoryKey = state:GetNavigation(),
    TabKey = state:GetTab(),
    Mode = preview.MountedMode
  })
  return nil ~= result
end

function c_UMG_QAGM_PreviewHost:CreateExamplePreview(options)
  options = options or {}
  options.ViewModel = options.ViewModel or self.ViewModel
  options.QAGMSystem = options.QAGMSystem or self.QAGMSystem
  if self.ExamplePreview ~= nil and self:DestroyExamplePreview() == false then
    return nil
  end
  self.ExamplePreview = ExamplePreviewHost.New(options)
  return self.ExamplePreview
end

function c_UMG_QAGM_PreviewHost:BuildExamplePreview(options)
  options = options or {}
  if self.PreviewBuildTick ~= nil and self.PreviewBuildInProgress ~= true and not CancelPreviewBuild(self) then
    return nil, "QAGM preview build cleanup is pending"
  end
  if false == CancelSearchRefresh(self) then
    return nil, "QAGM search refresh cleanup is pending"
  end
  if nil == self.ExamplePreview then
    return nil, "example preview has not been created"
  end
  local preview = self.ExamplePreview
  local tabTransition = true == self.MacroLayoutReady and true == preview.Mounted and nil ~= options.CategoryKey and nil ~= options.TabKey and (preview.CurrentCategoryKey ~= options.CategoryKey or preview.CurrentTabKey ~= options.TabKey)
  if tabTransition and nil == self.ContentLayoutPending then
    if true ~= preview.Mounted then
      self.ContentLayoutPending = PrepareLayoutPresentation(self:GetModeHost(preview.MountedMode))
    end
    SetLoadingPresentation(self, "loading")
  end
  self.BuildingProjection = true
  local ok, result, detail = xpcall(self.ExamplePreview.Build, debug.traceback, self.ExamplePreview, options)
  self.BuildingProjection = false
  if not ok then
    self.ExamplePreview.Building = false
    detail, result = result, nil
  end
  if nil == result then
    FinishContentLayout(self)
    self.LastBuildError = tostring(detail or "unknown preview build error")
    SetLoadingPresentation(self, "failed", "\229\145\189\228\187\164\229\184\131\229\177\128\229\138\160\232\189\189\229\164\177\232\180\165\239\188\140\232\175\183\229\133\179\233\151\173\229\144\142\233\135\141\232\175\149\227\128\130")
    if nil ~= _SP.Logger and type(_SP.Logger.LogError) == "function" then
      _SP.Logger.LogError("[QAGM] preview build failed: %s", self.LastBuildError)
    end
    return nil, detail
  end
  self.LastBuildError = nil
  if self.ExamplePreview.LastBuildNoop then
    FinishContentLayout(self)
    return result, detail
  end
  if self.ExamplePreview.LastBuildCached and true ~= self.ExamplePreview.LastBuildRebound and ("function" ~= type(self.ExamplePreview.NeedsStateRefresh) or self.ExamplePreview:NeedsStateRefresh()) then
    Content.UpdateState(self)
  end
  Navigation.ApplyCatalog(self)
  if not self:SyncAuthoredNavigation() then
    self.LastBuildError = "QAGM navigation controllers could not be initialized"
    FinishContentLayout(self)
    SetLoadingPresentation(self, "failed", "\229\145\189\228\187\164\229\184\131\229\177\128\229\138\160\232\189\189\229\164\177\232\180\165\239\188\140\232\175\183\229\133\179\233\151\173\229\144\142\233\135\141\232\175\149\227\128\130")
    self:DestroyExamplePreview()
    self.MacroLayoutReady = false
    self.MacroMountState = "Failed"
    return nil, self.LastBuildError
  end
  PanelPresentation.Sync(self)
  Parameters.Sync(self)
  if true ~= self.MacroLayoutReady then
    self.MacroLayoutReady = true
    self.MacroMountState = "Mounted"
  end
  if false == self:ScheduleCardLayout() and self.ContentLayoutPending then
    FinishContentLayout(self)
  end
  return result, detail
end

function c_UMG_QAGM_PreviewHost:SchedulePreviewBuild(options)
  options = options or {}
  local preview, state = self.ExamplePreview, self.ProductionState
  if nil == preview or nil == state or state.Closed then
    return false
  end
  local pending = self.PendingPreviewBuild
  if nil ~= pending and pending.Preview == preview and pending.State == state then
    pending.Options = options
    return true
  end
  if nil ~= self.PreviewBuildTick and not CancelPreviewBuild(self) then
    return false
  end
  pending = {
    Preview = preview,
    State = state,
    Options = options,
    Generation = preview.Generation
  }
  self.PendingPreviewBuild = pending
  if nil == self.ContentLayoutPending then
    if preview.Mounted ~= true then
      self.ContentLayoutPending = PrepareLayoutPresentation(self:GetModeHost(preview.MountedMode))
    end
    SetLoadingPresentation(self, "loading")
  end
  local ticker = _SP.LuaCoreTicker
  if nil == ticker or type(ticker.RegisterLuaCoreTick) ~= "function" then
    self.PendingPreviewBuild = nil
    local result = self:BuildExamplePreview(options)
    return nil ~= result
  end
  local phase = 0
  local buildHandle, taskOptions
  local yieldCount = 0
  
  local function StartBuildTask(owner, buildOptions)
    taskOptions = buildOptions
    yieldCount = 0
    
    function buildOptions.Yield()
      if coroutine.running() ~= owner.PreviewBuildTask then
        return
      end
      yieldCount = yieldCount + 1
      if 0 == yieldCount % 4 then
        coroutine.yield()
      end
    end
    
    local task = coroutine.create(function()
      return owner:BuildExamplePreview(buildOptions)
    end)
    owner.PreviewBuildTask = task
    owner.PreviewBuildTaskOptions = buildOptions
    owner.PreviewBuildInProgress = true
    return task
  end
  
  local function OnBuildTick(owner)
    local current = owner.PendingPreviewBuild
    if current ~= pending or owner.ExamplePreview ~= preview or owner.ProductionState ~= state or owner.PreviewBuildInProgress ~= true and preview.Generation ~= pending.Generation or state.Closed then
      CancelPreviewBuild(owner, buildHandle, pending)
      return
    end
    if 0 == phase then
      phase = 1
      return
    end
    local task = owner.PreviewBuildTask
    if nil == task then
      task = StartBuildTask(owner, current.Options)
    end
    local ok, result, detail = coroutine.resume(task)
    if not ok then
      if nil ~= taskOptions then
        taskOptions.Yield = nil
      end
      owner.PendingPreviewBuild = nil
      owner.PreviewBuildTask = nil
      owner.PreviewBuildTaskOptions = nil
      owner.PreviewBuildInProgress = false
      owner.BuildingProjection = false
      if owner.ExamplePreview ~= nil then
        owner.ExamplePreview.Building = false
      end
      local handle = owner.PreviewBuildTick
      owner.PreviewBuildTick = nil
      if nil ~= handle then
        pcall(function()
          ticker:UnRegisterLuaCoreTick(handle)
        end)
      end
      owner.MacroLayoutReady = false
      owner.MacroMountState = "Failed"
      owner.VisibleFrameValid = true
      FinishContentLayout(owner)
      SetLoadingPresentation(owner, "failed", "\229\145\189\228\187\164\229\184\131\229\177\128\229\138\160\232\189\189\229\164\177\232\180\165\239\188\140\232\175\183\229\133\179\233\151\173\229\144\142\233\135\141\232\175\149\227\128\130")
      if nil ~= _SP.Logger and type(_SP.Logger.LogError) == "function" then
        _SP.Logger.LogError("[QAGM] preview build coroutine failed: %s", tostring(result))
      end
      return
    end
    if coroutine.status(task) ~= "dead" then
      return
    end
    if nil ~= taskOptions then
      taskOptions.Yield = nil
    end
    owner.PreviewBuildTask = nil
    owner.PreviewBuildTaskOptions = nil
    owner.PreviewBuildInProgress = false
    owner.BuildingProjection = false
    if owner.ExamplePreview ~= nil then
      owner.ExamplePreview.Building = false
    end
    local latest = owner.PendingPreviewBuild
    if nil ~= latest and latest.Options ~= taskOptions then
      StartBuildTask(owner, latest.Options)
      return
    end
    owner.PendingPreviewBuild = nil
    local handle = owner.PreviewBuildTick
    owner.PreviewBuildTick = nil
    if nil ~= handle then
      pcall(function()
        ticker:UnRegisterLuaCoreTick(handle)
      end)
    end
    if nil == result then
      owner.MacroLayoutReady = false
      owner.MacroMountState = "Failed"
      owner.VisibleFrameValid = true
      FinishContentLayout(owner)
      SetLoadingPresentation(owner, "failed", "\229\145\189\228\187\164\229\184\131\229\177\128\229\138\160\232\189\189\229\164\177\232\180\165\239\188\140\232\175\183\229\133\179\233\151\173\229\144\142\233\135\141\232\175\149\227\128\130")
    end
  end
  
  local ok, handle = pcall(function()
    local registered = ticker:RegisterLuaCoreTick(self, OnBuildTick)
    return registered
  end)
  if not ok or nil == handle then
    self.PendingPreviewBuild = nil
    FinishContentLayout(self)
    return false
  end
  buildHandle = handle
  self.PreviewBuildTick = handle
  return true
end

function c_UMG_QAGM_PreviewHost:RefreshExamplePreview()
  if self.ExamplePreview == nil then
    return nil, "example preview is not created"
  end
  return self:BuildExamplePreview(self.ExamplePreview.CurrentOptions)
end

function c_UMG_QAGM_PreviewHost:SelectExampleNavigation(key)
  return Navigation.SelectNavigation(self, key)
end

function c_UMG_QAGM_PreviewHost:SelectExampleTab(key)
  return Navigation.SelectTab(self, key)
end

function c_UMG_QAGM_PreviewHost:GetQAGMSystem(name)
  if "QAGMSystem" == name and self.QAGMSystem ~= nil then
    return self.QAGMSystem
  end
  local parent = self.ParentSubModule
  if nil == parent or type(parent.GetSubModuleSystem) ~= "function" then
    return nil
  end
  local ok, system = Support.GuardedCall(parent.GetSubModuleSystem, parent, name)
  return ok and system or nil
end

local function GetController(viewModel, names)
  if nil == viewModel or type(viewModel.GetWidgetLuaObject) ~= "function" then
    return nil
  end
  for i = 1, #names do
    local controller = viewModel:GetWidgetLuaObject(names[i])
    if nil ~= controller then
      return controller
    end
  end
end

local function GetControllerByUserWidget(viewModel, widget)
  if nil == viewModel or nil == widget or type(viewModel.GetWidgetLuaObjectByUserWidget) ~= "function" then
    return nil
  end
  local ok, controller = Support.GuardedCall(viewModel.GetWidgetLuaObjectByUserWidget, viewModel, widget)
  return ok and controller or nil
end

local function WindowCallback(owner, binding, callback)
  return function(_, ...)
    if owner.WindowControllerBinding ~= binding then
      return false
    end
    return callback(owner, ...)
  end
end

function c_UMG_QAGM_PreviewHost:BindWindowControllers()
  self.WindowControllerBinding = nil
  local viewModel = self.ViewModel
  local authored = self.WidgetBP or {}
  local panel = GetControllerByUserWidget(viewModel, authored.QAGMPanelInstance) or GetController(viewModel, {
    "QAGMPanelInstance",
    "UMG_QAGM_Panel"
  })
  local compact = GetControllerByUserWidget(viewModel, authored.QAGMCompactInstance) or GetController(viewModel, {
    "QAGMCompactInstance",
    "UMG_QAGM_CompactPanel"
  })
  for _, entry in ipairs(self.ParentSubModule.SubModuleConfig.DynamicWidgetList) do
    local name = entry.WidgetNameInWidgetTree
    if nil ~= name and nil ~= authored[name] and nil == GetControllerByUserWidget(viewModel, authored[name]) then
      self:CreateWidgetController(authored[name], entry.ControllerName, entry.WidgetPath, self.ControllerID, name)
    end
  end
  panel = GetControllerByUserWidget(viewModel, authored.QAGMPanelInstance) or panel
  compact = GetControllerByUserWidget(viewModel, authored.QAGMCompactInstance) or compact
  self.PanelController = panel
  self.CompactController = compact
  if nil == panel or nil == compact then
    return false
  end
  local binding = {}
  self.WindowControllerBinding = binding
  panel.ViewModel = viewModel
  panel.OnClose = WindowCallback(self, binding, self.CloseProductionPreview)
  panel.OnCompact = WindowCallback(self, binding, self.MinimizeProductionPreview)
  panel.OnMinimal = WindowCallback(self, binding, self.MinimizeToMinimalPreview)
  panel.OnSelectionChanged = WindowCallback(self, binding, function(owner, categoryKey, tabKey)
    if owner.SuppressSelectionRefresh == true then
      return true
    end
    local preview = owner.ExamplePreview
    if nil ~= preview and preview.CurrentCategoryKey == categoryKey and preview.CurrentTabKey == tabKey then
      return true
    end
    if nil ~= preview and nil ~= owner.ProductionState and nil ~= owner.PendingPreviewBuild and owner.PendingPreviewBuild.Preview == preview and owner.PendingPreviewBuild.State == owner.ProductionState then
      owner.PendingPreviewBuild.Options = {
        Snapshot = preview.Catalog,
        CategoryKey = owner.ProductionState:GetNavigation(),
        TabKey = owner.ProductionState:GetTab(),
        Mode = preview.MountedMode
      }
      return true
    end
    if nil ~= owner.PreviewBuildTick then
      if nil ~= preview and nil ~= owner.ProductionState then
        owner.PendingPreviewBuild = owner.PendingPreviewBuild or {
          Preview = preview,
          State = owner.ProductionState,
          Generation = preview.Generation
        }
        owner.PendingPreviewBuild.Options = {
          Snapshot = preview.Catalog,
          CategoryKey = categoryKey,
          TabKey = tabKey,
          Mode = preview.MountedMode
        }
      end
      return true
    end
    if nil == preview or type(owner.SchedulePreviewBuild) ~= "function" then
      return nil ~= owner:BuildExamplePreview({
        Snapshot = preview and preview.Catalog,
        CategoryKey = categoryKey,
        TabKey = tabKey
      })
    end
    return true == owner:SchedulePreviewBuild({
      Snapshot = preview and preview.Catalog,
      CategoryKey = categoryKey,
      TabKey = tabKey
    })
  end)
  compact.ViewModel = viewModel
  compact.OnClose = WindowCallback(self, binding, self.CloseProductionPreview)
  compact.OnRestore = WindowCallback(self, binding, self.RestoreProductionPreview)
  compact.OnMinimal = WindowCallback(self, binding, self.MinimizeToMinimalPreview)
  compact.OnExpand = WindowCallback(self, binding, self.RestoreFromMinimalPreview)
  return true
end

function c_UMG_QAGM_PreviewHost:CreateWidgetController(widget, name, path, parentId, widgetName)
  local viewModel = self.ViewModel
  local controllerId = viewModel.CPPViewModel:CreateLuaControllerFromCPP(name, widget, parentId, widgetName or name, path, -1)
  local controller = controllerId and viewModel:GetWidgetLuaObjectByID(controllerId)
  if nil == controller then
    error("QAGM controller creation failed: " .. name)
  end
  local ok, reason = Support.GuardedCall(controller.OnInitialize_ControllerBase, controller)
  if not ok then
    _SP.UIManager.UILoader:DestroyCreatedDynamicController(controllerId)
    error(reason)
  end
  return controllerId
end

function c_UMG_QAGM_PreviewHost:ReleaseDynamicControllers(ids)
  for _, controllerId in pairs(ids or {}) do
    if nil ~= controllerId and nil ~= _SP.UIManager and nil ~= _SP.UIManager.UILoader and type(_SP.UIManager.UILoader.DestroyCreatedDynamicController) == "function" then
      _SP.UIManager.UILoader:DestroyCreatedDynamicController(controllerId)
    end
  end
end

function c_UMG_QAGM_PreviewHost:ReleaseDynamicNavigation()
  self:ReleaseDynamicControllers(self.DynamicNavigationControllerIds)
  self:ReleaseDynamicControllers(self.DynamicTabControllerIds)
  self.DynamicNavigationControllerIds = {}
  self.DynamicTabControllerIds = {}
  self.DynamicNavigationWidgets = {}
  self.DynamicTabWidgets = {}
end

function c_UMG_QAGM_PreviewHost:ReleaseDynamicCards()
  self:ReleaseDynamicControllers(self.DynamicCardControllerIds)
  self.DynamicCardControllerIds = {}
  self.DynamicCardBounds = {}
end

function c_UMG_QAGM_PreviewHost:CreateChildWidget(path, controllerName, parentController, parentWidget, parentId, index)
  if nil == parentWidget or type(parentWidget.AddChild) ~= "function" or nil == UE or nil == UE.UWidgetBlueprintLibrary then
    return nil, nil
  end
  local class = UE.LoadClass(path)
  if nil == class then
    return nil, nil
  end
  local widget = UE.UWidgetBlueprintLibrary.Create(_SP.GetWorld(), class)
  if nil == widget then
    return nil, nil
  end
  parentWidget:AddChild(widget)
  local controllerId = self:CreateWidgetController(widget, controllerName, path, parentId)
  return widget, controllerId
end

function c_UMG_QAGM_PreviewHost:SyncAuthoredNavigation()
  return Navigation.Sync(self)
end

function c_UMG_QAGM_PreviewHost:GetModeHost(mode)
  local widget = self.WidgetBP
  if nil == widget then
    return nil
  end
  if "compact" == mode then
    local compact = widget.QAGMCompactInstance
    return compact and compact.QAGMCompactContentHost or nil
  end
  local panel = widget.QAGMPanelInstance
  return panel and panel.QAGMParserContentHost or nil
end

function c_UMG_QAGM_PreviewHost:ValidateAuthoredShell()
  local widget = self.WidgetBP
  local panel = widget and widget.QAGMPanelInstance or nil
  local compact = widget and widget.QAGMCompactInstance or nil
  local panelHost = panel and panel.QAGMParserContentHost or nil
  local compactItems = compact and compact.QAGMCompactContentHost or nil
  if nil == panel or nil == compact or nil == panelHost or nil == compactItems then
    self.VisibleFrameValid = false
    self.MacroLayoutReady = false
    self.MacroMountState = "InvalidShell"
    return false, "example authored shell is incomplete"
  end
  return true
end

function c_UMG_QAGM_PreviewHost:FindRegistration(mode)
  return Content.Find(self, mode)
end

function c_UMG_QAGM_PreviewHost:MountProjection(host, _, mode, context)
  local registry = self.Registry
  if nil == registry then
    return false, "QAGM Registry is unavailable"
  end
  context = context or {}
  Content.SaveScroll(self)
  if context.Unmount then
    return IsAccepted(registry:UnmountHost(host))
  end
  local result
  if context.ProjectionOptions and nil ~= context.ProjectionOptions.CachedGroup and type(registry.MountCachedGroup) == "function" then
    result = registry:MountCachedGroup(context.ProjectionOptions.CachedGroup, self.PanelBaseData, host, context.ProjectionOptions)
  elseif context.ProjectionOptions and context.ProjectionOptions.Cached == true and nil ~= context.Entry then
    result = registry:MountCachedEntry(context.Entry, self.PanelBaseData, host, context.ProjectionOptions)
  elseif #(context.Declarations or {}) > 0 then
    local declarations = {}
    if context.Registration then
      declarations[#declarations + 1] = context.Registration
    end
    for _, declaration in ipairs(context.Declarations) do
      declarations[#declarations + 1] = declaration
    end
    local panelData = {}
    for key, value in pairs(self.PanelBaseData) do
      panelData[key] = value
    end
    panelData.QAGMProjection = context.ProjectionOptions
    result = registry:MountDeclarations(declarations, panelData, host, context.ProjectionOptions)
  elseif context.Entry then
    result = registry:MountEntry(context.Entry, self.PanelBaseData, host, context.ProjectionOptions)
  else
    local registration = context.Registration or self:FindRegistration(mode)
    if nil == registration then
      return false, "QAGM registration is unavailable"
    end
    local ownerId = registration.OwnerId or self.ExamplePreview.OwnerId
    local entry = registry:Get(ownerId, registration.GmKey)
    if nil == entry then
      return false, "QAGM registration entry is unavailable"
    end
    result = registry:Mount(ownerId, entry.gmId, entry.generation, self.PanelBaseData, host)
  end
  if not IsAccepted(result) then
    local message = type(result) == "table" and result.Message or tostring(result or "QAGM projection mount failed")
    self.LastBuildError = message
    return false, message
  end
  return true, type(result) == "table" and result.Message or nil, type(result) == "table" and result.Mount or nil
end

function c_UMG_QAGM_PreviewHost:UpdateCardLayout()
  Parameters.Resize(self)
  return Content.UpdateLayout(self)
end

function c_UMG_QAGM_PreviewHost:ScheduleCardLayout()
  if self.ExamplePreview == nil then
    return false
  end
  if nil ~= self.LayoutTick then
    return true
  end
  local ticker = _SP.LuaCoreTicker
  if nil == ticker or type(ticker.RegisterLuaCoreTick) ~= "function" then
    return false
  end
  local preview, attempts = self.ExamplePreview, 0
  local lastGeneration, lastMode, readyGeneration, readyMode
  
  local function OnLayoutTick(owner)
    if owner.ExamplePreview ~= preview or owner.MacroLayoutReady ~= true then
      return
    end
    if lastGeneration ~= preview.Generation or lastMode ~= preview.MountedMode then
      attempts = 0
      lastGeneration, lastMode = preview.Generation, preview.MountedMode
      readyGeneration, readyMode = nil, nil
    end
    attempts = attempts + 1
    Parameters.Resize(owner)
    local ready = Content.UpdateLayout(owner)
    if ready and (owner.ContentLayoutPending or owner.DisplayLayoutPending) then
      if readyGeneration ~= preview.Generation or readyMode ~= preview.MountedMode then
        readyGeneration, readyMode = preview.Generation, preview.MountedMode
        ready = false
      end
    elseif not ready then
      readyGeneration, readyMode = nil, nil
    end
    local presentationReady = owner.WindowBridge and owner.WindowBridge.Initialized
    local mode = preview.Window and preview.Window.Mode == "Minimal" and "minimal" or preview.MountedMode or "maximized"
    if ready then
      FinishContentLayout(owner)
      RestoreLayoutPresentation(owner.DisplayLayoutPending)
      owner.DisplayLayoutPending = nil
    end
    if ready and presentationReady then
      owner.VisibleFrameValid = true
      if owner.LastLayoutMode ~= mode then
        owner:SetMode(mode)
      end
    end
    if ready and presentationReady or attempts >= 8 then
      local handle = owner.LayoutTick
      if handle then
        local unregistered, result = pcall(function()
          local removed = ticker:UnRegisterLuaCoreTick(handle)
          return removed
        end)
        if unregistered and false ~= result then
          owner.LayoutTick = nil
        end
      end
      if not ready or not presentationReady then
        owner.LastBuildError = "QAGM content geometry unavailable after bounded layout retry"
        FinishContentLayout(owner)
        RestoreLayoutPresentation(owner.DisplayLayoutPending)
        owner.DisplayLayoutPending = nil
        owner.VisibleFrameValid = true
        owner:SetMode(mode)
        SetLoadingPresentation(owner, "failed", "\229\145\189\228\187\164\229\184\131\229\177\128\230\154\130\230\151\182\228\184\141\229\143\175\231\148\168\239\188\140\232\175\183\229\133\179\233\151\173\229\144\142\233\135\141\232\175\149\227\128\130")
        if nil ~= _SP.Logger and type(_SP.Logger.LogError) == "function" then
          _SP.Logger.LogError("[QAGM] %s", owner.LastBuildError)
        end
      end
    end
  end
  
  local ok, handle = pcall(function()
    local registered = ticker:RegisterLuaCoreTick(self, OnLayoutTick)
    return registered
  end)
  self.LayoutTick = ok and handle or nil
  return self.LayoutTick ~= nil
end

function c_UMG_QAGM_PreviewHost:ShowResult(result, source)
  if type(result) ~= "table" then
    return
  end
  local state = self.ProductionState
  if nil == state or state.Closed or nil ~= result.UIOwnerToken and result.UIOwnerToken ~= state.UIOwnerToken or nil ~= result.StateGeneration and result.StateGeneration ~= state.Generation then
    return
  end
  self.LastProductionResult = result
  local presentation = ResultPresentation.Build(result, state.Catalog, source)
  self.ExecutionFeedback = {
    RawResult = result,
    Source = source,
    Presentation = presentation
  }
end

function c_UMG_QAGM_PreviewHost:ShowTip(text, duration, tone, ownerToken, generation)
  local state = self.ProductionState
  if nil == state or state.Closed or nil ~= ownerToken and ownerToken ~= state.UIOwnerToken or nil ~= generation and generation ~= state.Generation then
    return false
  end
  text, duration = ValidTipText(text), ValidTipDuration(duration)
  if nil == text or nil == duration then
    return false
  end
  local widget = ResultWidget(self)
  if nil == widget then
    return false
  end
  if false == ScheduleResultClear(self, duration) then
    return false
  end
  widget:SetText(text)
  if type(widget.SetToolTipText) == "function" then
    widget:SetToolTipText("")
  end
  widget:SetVisibility(UE.ESlateVisibility.HitTestInvisible)
  local surface = ResultSurface(self)
  if surface then
    surface:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
  ResultView.Apply(self, {
    Text = text,
    Tone = tone or "info",
    DetailsOpened = false
  })
  return true
end

function c_UMG_QAGM_PreviewHost:OnProductionChanged(change)
  if self.ExamplePreview == nil then
    return
  end
  if self.BuildingProjection then
    local pending = self.PendingPreviewBuild
    local state, preview = self.ProductionState, self.ExamplePreview
    if nil ~= pending and pending.Preview == preview and pending.State == state and nil ~= state and not state.Closed then
      pending.Options = {
        Snapshot = preview.Catalog,
        CategoryKey = state:GetNavigation(),
        TabKey = state:GetTab(),
        Mode = preview.MountedMode
      }
    end
    return true
  end
  if change.Kind ~= "search" then
    CancelSearchRefresh(self)
  end
  if change.Kind == "parameters" then
    if self.WindowBridge then
      self.WindowBridge:Cancel(false)
    end
    if nil ~= self.ProductionState:GetParameterSession() then
      self:SetPCMouseCursor(true)
    end
    return Parameters.Sync(self)
  elseif change.Kind == "command" or change.Kind == "trigger" then
    return Content.UpdateState(self, change)
  elseif change.Kind == "search" then
    return ScheduleSearchRefresh(self)
  end
  local preview = self.ExamplePreview
  return self:SchedulePreviewBuild({
    Snapshot = preview.Catalog,
    CategoryKey = self.ProductionState:GetNavigation(),
    TabKey = self.ProductionState:GetTab(),
    Mode = preview.MountedMode
  })
end

function c_UMG_QAGM_PreviewHost:CancelParameterSession()
  local state = self.ProductionState
  local session = state and state:GetParameterSession()
  if session then
    state:CancelParameters(session.Id)
    return true
  end
  return false
end

function c_UMG_QAGM_PreviewHost:BindEvent_Button_OutsideMask_OnClicked()
  local cancelledParameters = self:CancelParameterSession()
  if self.LastLayoutMode == "compact" or self.LastLayoutMode == "minimal" then
    self:SetPCMouseCursor(false)
    return true
  end
  if cancelledParameters then
    return true
  end
  return self:CloseProductionPreview()
end

function c_UMG_QAGM_PreviewHost:ExecuteCommand(command, values)
  return Content.Execute(self, command, values)
end

function c_UMG_QAGM_PreviewHost:SetTrigger(command, checked)
  return Content.SetChecked(self, command, checked)
end

c_UMG_QAGM_PreviewHost.SetContinuous = c_UMG_QAGM_PreviewHost.SetTrigger

function c_UMG_QAGM_PreviewHost:GetMinimalSummary()
  local name = self.ExamplePreview and self.ExamplePreview.CurrentTabName or "QAGM"
  local title = self.WidgetBP and self.WidgetBP.QAGMCompactInstance and self.WidgetBP.QAGMCompactInstance.Text_CompactTitle
  if title then
    local text = tostring(title:GetText())
    if "" ~= text then
      name = text
    end
  end
  local result = self.LastProductionResult
  local status = result and (result.Message or result.Code or "\229\174\140\230\136\144") or "\229\176\177\231\187\170"
  return tostring(name) .. "  \194\183  " .. tostring(status)
end

function c_UMG_QAGM_PreviewHost:IsFullScreen()
  return self.WindowBridge ~= nil and self.WindowBridge.FullScreen == true
end

function c_UMG_QAGM_PreviewHost:ToggleFullScreen()
  if self.WindowBridge == nil or nil == self.ExamplePreview or nil == self.ExamplePreview.Window or self.ExamplePreview.Window.Mode ~= "Maximized" or type(self.WindowBridge.SetFullScreen) ~= "function" then
    return false
  end
  return self.WindowBridge:SetFullScreen(not self:IsFullScreen())
end

function c_UMG_QAGM_PreviewHost:SetMode(mode)
  if self.VisibleFrameValid ~= true or true ~= self.MacroLayoutReady then
    return false
  end
  mode = string.lower(tostring(mode or "maximized"))
  local minimal = "minimal" == mode
  local compact = "compact" == mode or minimal
  local modeChanged = self.LastLayoutMode ~= mode
  local widget = self.WidgetBP
  if self.WindowBridge and type(self.WindowBridge.SetPresentationMode) == "function" then
    self.WindowBridge:SetPresentationMode(minimal and "Minimal" or compact and "Compact" or "Maximized")
  end
  local presentation = self.QAGMPanelPresentation
  if presentation and presentation.FullScreenLabel ~= nil then
    presentation.FullScreenLabel:SetText(self:IsFullScreen() and "\226\150\163" or "\226\150\161")
  end
  widget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  SetVisibility(widget and widget.QAGMPanelInstance, not compact, UE.ESlateVisibility.Visible)
  SetVisibility(widget and widget.QAGMCompactInstance, compact)
  SetVisibility(self.WindowBridge and self.WindowBridge.CompactPresentation, compact)
  local compactContent = widget and widget.QAGMCompactInstance and widget.QAGMCompactInstance.QAGMCompactContentHost
  SetVisibility(compactContent, not minimal)
  local outsideMask = widget and widget.Button_OutsideMask
  if outsideMask and "function" == type(outsideMask.SetVisibility) then
    local showOutsideMask = not compact
    if not compact then
      self:SetPCMouseCursor(true)
    end
    showOutsideMask = nil ~= self.MouseCursorInstigator
    outsideMask:SetVisibility(showOutsideMask and UE.ESlateVisibility.Visible or UE.ESlateVisibility.Collapsed)
  end
  SetViewportMouseCapture(self, compact, modeChanged)
  self.LastLayoutMode = mode
  return true
end

function c_UMG_QAGM_PreviewHost:SetPCMouseCursor(visible)
  SetVisibility(self.WidgetBP and self.WidgetBP.Button_OutsideMask, visible, UE.ESlateVisibility.Visible)
  if visible then
    if self.MouseCursorInstigator then
      return
    end
    local instigator = "QAGM/" .. tostring(self.WidgetName or "production")
    _SP.SPUtil.ShowMouseCursor(true, instigator)
    self.MouseCursorInstigator = instigator
  elseif self.MouseCursorInstigator then
    _SP.SPUtil.ShowMouseCursor(false, self.MouseCursorInstigator)
    self.MouseCursorInstigator = nil
  end
end

function c_UMG_QAGM_PreviewHost:InitializeProductionPreview(contentHost)
  if not self:BindWindowControllers() then
    return false, "QAGM window controllers are unavailable"
  end
  self.WindowBridge = WindowBridge.New(self)
  self.WindowBridge.Window.Mode = "Maximized"
  self.WindowBridge.Window.PreviousMode = nil
  self.LastLayoutMode = nil
  local preview = self:CreateExamplePreview({
    Registry = self.Registry,
    ParserHost = function(...)
      return self:MountProjection(...)
    end,
    ContentHost = contentHost,
    OwnerId = "production",
    State = self.ProductionState,
    Window = self.WindowBridge.Window,
    EventRouter = function(event, payload, context)
      return self.ProductionState:DispatchEvent(event, payload, context)
    end,
    OnDeclarationsChanged = function()
      if not self.BuildingProjection and self.ExamplePreview then
        self:CancelParameterSession()
        self:BuildExamplePreview({
          Mode = self.ExamplePreview.MountedMode
        })
      end
    end
  })
  if nil == preview then
    return false, "QAGM previous preview cleanup is pending"
  end
  if nil ~= self.CompactController and type(self.CompactController.SetWindowInteraction) == "function" then
    self.CompactController:SetWindowInteraction(self.ExamplePreview.Window)
  end
  self:ReleaseDynamicCards()
  self.PanelBaseData = {
    ButtonFuncObject = self,
    GetParamsFunc = function()
      return {}
    end,
    LayoutVersion = 1,
    Resources = {
      Widgets = {},
      Handlers = {}
    }
  }
  self.MacroMountState = "Mounting"
  local mounted, mountError = xpcall(function()
    local accepted, detail = PanelPresentation.Mount(self)
    return {Accepted = accepted, Message = detail}
  end, debug.traceback)
  if not mounted or type(mountError) == "table" and mountError.Accepted == false then
    return false, "QAGM presentation mount failed: " .. tostring(type(mountError) == "table" and mountError.Message or mountError)
  end
  if nil == self.DisplayLayoutPending then
    self.DisplayLayoutPending = PrepareLayoutPresentation(contentHost)
  end
  self:SetPCMouseCursor(true)
  self.VisibleFrameValid = self.WindowBridge.Initialized
  Parameters.Sync(self)
  self.MacroMountState = "Loading"
  local scheduled = self:SchedulePreviewBuild({Mode = "maximized", Initial = true})
  if false == scheduled and true ~= self.MacroLayoutReady then
    self.MacroMountState = "Failed"
    self.VisibleFrameValid = true
    SetLoadingPresentation(self, "failed", "\229\145\189\228\187\164\229\184\131\229\177\128\230\156\141\229\138\161\228\184\141\229\143\175\231\148\168\239\188\140\232\175\183\229\133\179\233\151\173\229\144\142\233\135\141\232\175\149\227\128\130")
    RestoreLayoutPresentation(self.DisplayLayoutPending)
    self.DisplayLayoutPending = nil
    if nil ~= _SP.Logger and "function" == type(_SP.Logger.LogError) then
      _SP.Logger.LogError("[QAGM] content layout ticker unavailable; showing authored fallback")
    end
  end
  return true
end

function c_UMG_QAGM_PreviewHost:SchedulePreviewInitialization(contentHost)
  local ticker = _SP.LuaCoreTicker
  if nil == ticker or type(ticker.RegisterLuaCoreTick) ~= "function" then
    local ok, result, detail = xpcall(function()
      return self:InitializeProductionPreview(contentHost)
    end, debug.traceback)
    if not ok then
      return false, result
    end
    return false ~= result, detail
  end
  if nil ~= self.PreviewOpenTick then
    return true
  end
  local token = (self.PreviewOpenToken or 0) + 1
  self.PreviewOpenToken = token
  local phase, handle = 0
  
  local function OnOpenTick(owner)
    if owner.PreviewOpenToken ~= token or owner.PreviewOpenTick ~= handle or owner.MacroMountState ~= "Loading" or owner.ProductionState == nil or owner.ProductionState.Closed then
      CancelPreviewOpen(owner, handle, token)
      return
    end
    if 0 == phase then
      phase = 1
      return
    end
    owner.PreviewOpenTick = nil
    if nil ~= handle then
      pcall(function()
        ticker:UnRegisterLuaCoreTick(handle)
      end)
    end
    local ok, result, detail = xpcall(function()
      return owner:InitializeProductionPreview(contentHost)
    end, debug.traceback)
    if not ok or false == result then
      owner:DestroyExamplePreview()
      owner.MacroMountState = "Failed"
      owner.VisibleFrameValid = true
      SetLoadingPresentation(owner, "failed", tostring(detail or result or "\229\145\189\228\187\164\231\149\140\233\157\162\229\136\157\229\167\139\229\140\150\229\164\177\232\180\165\239\188\140\232\175\183\229\133\179\233\151\173\229\144\142\233\135\141\232\175\149\227\128\130"))
      if nil ~= _SP.Logger and type(_SP.Logger.LogError) == "function" then
        _SP.Logger.LogError("[QAGM] deferred preview initialization failed: %s", tostring(detail or result))
      end
    end
  end
  
  local ok, registered = pcall(function()
    local registered = ticker:RegisterLuaCoreTick(self, OnOpenTick)
    return registered
  end)
  if not ok or nil == registered then
    return false
  end
  handle = registered
  self.PreviewOpenTick = handle
  return true
end

function c_UMG_QAGM_PreviewHost:OpenProductionPreview()
  if self.PreviewOpenTick ~= nil then
    return true
  end
  if self:DestroyExamplePreview() == false then
    self.MacroMountState = "CleanupPending"
    return false, "QAGM previous preview cleanup is pending"
  end
  HidePresentationShell(self)
  self.VisibleFrameValid = false
  self.MacroLayoutReady = false
  self.MacroMountState = "Validating"
  local shellReady, shellError = self:ValidateAuthoredShell()
  if not shellReady then
    return false, shellError
  end
  Visuals.ApplyFonts(self.WidgetBP)
  self.Registry = self:GetQAGMSystem("QAGMMacroRegistry")
  local contentHost = self:GetModeHost("maximized")
  if nil == self.Registry or nil == contentHost then
    self.MacroMountState = "InvalidShell"
    return false, "example parser host is unavailable"
  end
  self.DisplayLayoutPending = PrepareLayoutPresentation(contentHost)
  SetLoadingPresentation(self, "loading")
  self.ProductionState = State.New({
    Operator = self:GetQAGMSystem("QAGMOperator"),
    ProfileSystem = self:GetQAGMSystem("QAGMProfileSystem"),
    QAGMSystem = self.QAGMSystem,
    ContextProvider = function()
      local role = self:GetOtherSubModule("RoleManager")
      local system = role and role:GetSubModuleSystem("CharacterOperatorSystem")
      return {
        CharacterId = system and system:GetCurrentCharacterID() or nil
      }
    end,
    OnChanged = function(change)
      return self:OnProductionChanged(change)
    end,
    OnResult = function(result, source)
      return self:ShowResult(result, source)
    end,
    ShowTip = function(text, duration, tone, ownerToken, generation)
      return self:ShowTip(text, duration, tone, ownerToken, generation)
    end
  })
  local role = self:GetOtherSubModule("RoleManager")
  local characterSystem = role and role:GetSubModuleSystem("CharacterOperatorSystem")
  if characterSystem and characterSystem.onCurrentCharacterChangedEvent then
    self.RoleChangedEvent = characterSystem.onCurrentCharacterChangedEvent
    self.RoleChangedHandle = self.RoleChangedEvent:Register(self, function(owner)
      if owner.ProductionState then
        Content.UpdateState(owner)
      end
    end)
  end
  self.MacroMountState = "Loading"
  local scheduled, detail = self:SchedulePreviewInitialization(contentHost)
  if false == scheduled then
    self.MacroMountState = "Failed"
    self.VisibleFrameValid = true
    SetLoadingPresentation(self, "failed", tostring(detail or "\229\145\189\228\187\164\231\149\140\233\157\162\229\136\157\229\167\139\229\140\150\229\164\177\232\180\165\239\188\140\232\175\183\229\133\179\233\151\173\229\144\142\233\135\141\232\175\149\227\128\130"))
    RestoreLayoutPresentation(self.DisplayLayoutPending)
    self.DisplayLayoutPending = nil
    if nil ~= _SP.Logger and type(_SP.Logger.LogError) == "function" then
      _SP.Logger.LogError("[QAGM] preview initialization failed: %s", tostring(detail))
    end
  end
  return true
end

function c_UMG_QAGM_PreviewHost:MinimizeProductionPreview()
  self:CancelParameterSession()
  FinishContentLayout(self)
  local preview = self.ExamplePreview
  local host = self:GetModeHost("compact")
  if nil == preview or nil == host then
    return false
  end
  local accepted = preview:Minimize(host)
  if accepted then
    self:SetMode("compact")
    self:ScheduleCardLayout()
  end
  return accepted
end

function c_UMG_QAGM_PreviewHost:RestoreProductionPreview()
  self:CancelParameterSession()
  FinishContentLayout(self)
  local preview = self.ExamplePreview
  local host = self:GetModeHost("maximized")
  if nil == preview or nil == host then
    return false
  end
  local accepted = preview:Restore(host)
  if accepted then
    self:SetMode("maximized")
    self:ScheduleCardLayout()
  end
  return accepted
end

function c_UMG_QAGM_PreviewHost:MinimizeToMinimalPreview()
  self:CancelParameterSession()
  FinishContentLayout(self)
  local preview = self.ExamplePreview
  if nil == preview or nil == self.WindowBridge then
    return false
  end
  if preview.Window and preview.Window.Mode == "Minimal" then
    return true
  end
  if false == ClearResult(self) then
    return false
  end
  local restoreMode = preview.Window and preview.Window.Mode or "Maximized"
  if preview.MountedMode ~= "compact" then
    local host = self:GetModeHost("compact")
    if nil == host or not preview:Minimize(host) then
      return false
    end
  end
  if preview.Window and type(preview.Window.EnterMinimal) == "function" then
    preview.Window:EnterMinimal()
    preview.Window.PreviousMode = "Compact" == restoreMode and "Compact" or "Maximized"
  end
  return self:SetMode("minimal")
end

function c_UMG_QAGM_PreviewHost:RestoreFromMinimalPreview()
  local preview = self.ExamplePreview
  if nil == preview or nil == preview.Window or preview.Window.Mode ~= "Minimal" then
    return false
  end
  local previous = preview.Window.PreviousMode or "Maximized"
  if "Compact" == previous then
    preview.Window:RestoreFromMinimal()
    return self:SetMode("compact")
  end
  local host = self:GetModeHost("maximized")
  if nil == host or not preview:Restore(host) then
    return false
  end
  return self:SetMode("maximized")
end

function c_UMG_QAGM_PreviewHost:CloseProductionPreview()
  self.MacroLayoutReady = false
  self.VisibleFrameValid = false
  local parent = self.ParentSubModule
  local closed = nil ~= parent and type(parent.ClosePanel) == "function" and parent:ClosePanel() or false
  if self.MacroMountState == "CleanupPending" and _SP.Logger and "function" == type(_SP.Logger.LogError) then
    _SP.Logger.LogError("[QAGM] preview cleanup incomplete; retained resources will be retried before reopening")
  end
  return closed
end

function c_UMG_QAGM_PreviewHost:BindEvent_QAGMPanelInstance_Button_Close_OnClicked()
  return false
end

function c_UMG_QAGM_PreviewHost:BindEvent_QAGMCompactInstance_Button_Close_OnClicked()
  return false
end

function c_UMG_QAGM_PreviewHost:BindEvent_QAGMPanelInstance_Button_Compact_OnClicked()
  return false
end

function c_UMG_QAGM_PreviewHost:BindEvent_QAGMPanelInstance_Button_Minimal_OnClicked()
  return false
end

function c_UMG_QAGM_PreviewHost:BindEvent_QAGMCompactInstance_Button_Minimal_OnClicked()
  return false
end

function c_UMG_QAGM_PreviewHost:BindEvent_QAGMCompactInstance_Button_Expand_OnClicked()
  return false
end

function c_UMG_QAGM_PreviewHost:BindEvent_QAGMCompactInstance_Button_Restore_OnClicked()
  return false
end

function c_UMG_QAGM_PreviewHost:DestroyExamplePreview()
  local cleanupOk = true
  if not CancelPreviewOpen(self) then
    cleanupOk = false
  end
  if not CancelPreviewBuild(self) then
    cleanupOk = false
  end
  self.MacroLayoutReady = false
  FinishContentLayout(self)
  RestoreLayoutPresentation(self.DisplayLayoutPending)
  self.DisplayLayoutPending = nil
  self.WindowControllerBinding = nil
  if self.WindowBridge then
    local ok = pcall(self.WindowBridge.Deactivate, self.WindowBridge)
    if not ok then
      cleanupOk = false
    end
  end
  if self.ProductionState then
    self.ProductionState:Close()
  end
  if false == PanelPresentation.Destroy(self) then
    cleanupOk = false
  end
  self.LastProductionResult, self.ExecutionFeedback = nil, nil
  self:SetPCMouseCursor(false)
  SetViewportMouseCapture(self, false)
  if self.GameMapCapture then
    local ok, result = pcall(self.GameMapCapture.Destroy, self.GameMapCapture)
    if not ok or false == result then
      cleanupOk = false
    end
  end
  if self.RoleChangedEvent and self.RoleChangedHandle then
    local ok, result = pcall(self.RoleChangedEvent.UnRegister, self.RoleChangedEvent, self.RoleChangedHandle)
    if ok and false ~= result then
      self.RoleChangedHandle = nil
    else
      cleanupOk = false
    end
  end
  if nil == self.RoleChangedHandle then
    self.RoleChangedEvent = nil
  end
  if self.LayoutTick then
    local ticker = _SP.LuaCoreTicker
    local ok, result = false
    if nil ~= ticker and type(ticker.UnRegisterLuaCoreTick) == "function" then
      ok, result = pcall(function()
        local unregistered = ticker:UnRegisterLuaCoreTick(self.LayoutTick)
        return unregistered
      end)
    end
    if ok and false ~= result then
      self.LayoutTick = nil
    else
      cleanupOk = false
    end
  end
  if not CancelSearchRefresh(self) then
    cleanupOk = false
  end
  if false == ClearResult(self) then
    cleanupOk = false
  end
  if false == ResultDetails.Destroy(self) then
    cleanupOk = false
  end
  if self.WindowBridge then
    local ok, destroyed = pcall(self.WindowBridge.Destroy, self.WindowBridge)
    if ok and false ~= destroyed then
      self.WindowBridge = nil
    else
      cleanupOk = false
    end
  end
  if self.ProductionState then
    self.ProductionState:Destroy()
    self.ProductionState = nil
  end
  if self.ParameterRegion then
    local ok, result = pcall(self.ParameterRegion.Destroy, self.ParameterRegion)
    if ok and false ~= result then
      self.ParameterRegion = nil
    else
      cleanupOk = false
    end
  end
  local remainingRegions = {}
  for key, region in pairs(self.Regions or {}) do
    local ok, result = pcall(region.Destroy, region)
    if not ok or false == result then
      remainingRegions[key] = region
      cleanupOk = false
    end
  end
  self.Regions = nil ~= next(remainingRegions) and remainingRegions or nil
  if nil == self.Regions then
    self.ParameterErrors, self.ParameterSessionId = nil, nil
  end
  Content.Destroy(self)
  if nil ~= self.ExamplePreview then
    local ok, result = pcall(self.ExamplePreview.Destroy, self.ExamplePreview)
    if ok and false ~= result then
      self.ExamplePreview = nil
    else
      cleanupOk = false
    end
  end
  self:ReleaseDynamicCards()
  self:ReleaseDynamicNavigation()
  self.PanelBaseData = nil
  self.PendingParameterCommand = nil
  HidePresentationShell(self)
  SetVisibility(self.WidgetBP and self.WidgetBP.QAGMParameterHost, false)
  SetVisibility(ResultWidget(self), false)
  return cleanupOk and nil == self.WindowBridge and nil == self.RoleChangedHandle and nil == self.LayoutTick and nil == self.SearchRefreshTick and nil == self.ExamplePreview and nil == self.GameMapCapture and nil == self.ParameterRegion and nil == self.Regions
end

function c_UMG_QAGM_PreviewHost:OnUnInitialize()
  if self:DestroyExamplePreview() == false then
    return false
  end
  if self.CatalogListenerRegistered and self.QAGMSystem ~= nil and type(self.QAGMSystem.RemoveCatalogListener) == "function" then
    self.QAGMSystem:RemoveCatalogListener(self)
  end
  self.CatalogListenerRegistered = false
  self.Registry = nil
  self.CommandCardClass = nil
  self.QAGMSystem = nil
  self.PanelController = nil
  self.CompactController = nil
end

function c_UMG_QAGM_PreviewHost:OnShow()
  local opened, reason = self:OpenProductionPreview()
  self.LastOpenError = not opened and reason or nil
  if opened and self.PreviewBuildTick == nil and self.MacroLayoutReady then
    self:ScheduleCardLayout()
  end
  return opened
end

function c_UMG_QAGM_PreviewHost:OnHidden()
  if self:DestroyExamplePreview() == false then
    self.MacroMountState = "CleanupPending"
    return false
  end
  HidePresentationShell(self)
  self.MacroLayoutReady = false
  self.VisibleFrameValid = false
  self.MacroMountState = "Idle"
end

return c_UMG_QAGM_PreviewHost
