local Roles = require("Module/CommonSubModule/SubModule_QAGM/QAGMControlRoles")
local c_UMG_QAGM_CompactPanel = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleDynamicControllerBase)

function c_UMG_QAGM_CompactPanel:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    ResizeHandle_Top_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ResizeHandle_Top_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    ResizeHandle_Top_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ResizeHandle_Left_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    ResizeHandle_Left_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ResizeHandle_Left_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    ResizeHandle_Left_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    QAGMCompactContentHost_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    QAGMCompactContentHost_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    QAGMCompactContentHost_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    QAGMCompactContentHost_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_CompactTitle_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_CompactTitle_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_CompactTitle_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_CompactTitle_Justification = _SP.CommonDefine.WidgetLuaBindingType.ETextJustifyType,
    Text_CompactTitle_ShrinkWrapWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_CompactTitle_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_CompactTitle_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_CompactTitle_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_CompactTitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Button_Expand_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_Expand_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_Expand_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Expand_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_Expand_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_Minimal_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_Minimal_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_Minimal_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Minimal_Justification = _SP.CommonDefine.WidgetLuaBindingType.ETextJustifyType,
    Text_Minimal_ShrinkWrapWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Minimal_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Minimal_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Minimal_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Minimal_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Button_Minimal_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_Minimal_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_Minimal_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Minimal_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_Minimal_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_MinimalSummary_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_MinimalSummary_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_MinimalSummary_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_MinimalSummary_Justification = _SP.CommonDefine.WidgetLuaBindingType.ETextJustifyType,
    Text_MinimalSummary_ShrinkWrapWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_MinimalSummary_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_MinimalSummary_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_MinimalSummary_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_MinimalSummary_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Close_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_Close_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_Close_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Close_Justification = _SP.CommonDefine.WidgetLuaBindingType.ETextJustifyType,
    Text_Close_ShrinkWrapWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Close_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Close_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Close_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Close_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Button_Close_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_Close_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_Close_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Close_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_Close_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_Restore_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_Restore_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_Restore_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Restore_Justification = _SP.CommonDefine.WidgetLuaBindingType.ETextJustifyType,
    Text_Restore_ShrinkWrapWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Restore_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Restore_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Restore_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Restore_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Button_Restore_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_Restore_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_Restore_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Restore_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_Restore_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    HorizontalBox_TitleBar_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    HorizontalBox_TitleBar_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    HorizontalBox_TitleBar_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    HorizontalBox_TitleBar_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    VerticalBox_Layout_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    VerticalBox_Layout_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    VerticalBox_Layout_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    VerticalBox_Layout_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Border_CompactSurface_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Border_CompactSurface_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Border_CompactSurface_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Border_CompactSurface_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ResizeHandle_Top_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    ResizeHandle_TopLeft_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ResizeHandle_TopLeft_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    ResizeHandle_TopLeft_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ResizeHandle_TopLeft_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    ResizeHandle_BottomLeft_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ResizeHandle_BottomLeft_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    ResizeHandle_BottomLeft_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ResizeHandle_BottomLeft_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    ResizeHandle_Right_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ResizeHandle_Right_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    ResizeHandle_Right_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ResizeHandle_Right_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    ResizeHandle_BottomRight_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ResizeHandle_BottomRight_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    ResizeHandle_BottomRight_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ResizeHandle_BottomRight_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    ResizeHandle_TopRight_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ResizeHandle_TopRight_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    ResizeHandle_TopRight_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ResizeHandle_TopRight_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    ScaleHandle_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ScaleHandle_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    ScaleHandle_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ScaleHandle_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    ResizeHandle_Bottom_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ResizeHandle_Bottom_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    ResizeHandle_Bottom_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ResizeHandle_Bottom_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    DragSurface_Title_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    DragSurface_Title_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    DragSurface_Title_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    DragSurface_Title_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle
  }
  self.WindowInteraction = nil
  self.MacroProjection = nil
  self.ListProjection = {}
  self.ItemControllers = {}
  Roles.ApplyText(self.WidgetBP and self.WidgetBP.Text_CompactTitle, "title", "normal")
  Roles.ApplyButton(self.WidgetBP and self.WidgetBP.Button_Restore, "action", "normal", true)
  Roles.ApplyButton(self.WidgetBP and self.WidgetBP.Button_Close, "action", "normal", true)
  Roles.ApplyCompactWindow(self.WidgetBP, true)
end

function c_UMG_QAGM_CompactPanel:SetWindowInteraction(controller)
  self.WindowInteraction = controller
end

function c_UMG_QAGM_CompactPanel:SetViewModel(viewModel)
  self.ViewModel = viewModel
end

function c_UMG_QAGM_CompactPanel:SetProjection(projection, list)
  self.MacroProjection = projection
  self.ListProjection = type(list) == "table" and list or {}
  for index, controller in ipairs(self.ItemControllers or {}) do
    local item = self.ListProjection[index]
    if nil ~= item and type(controller.SetProjection) == "function" then
      controller:SetProjection(item)
    end
  end
  return self.MacroProjection ~= nil
end

function c_UMG_QAGM_CompactPanel:SetItemControllers(controllers)
  self.ItemControllers = type(controllers) == "table" and controllers or {}
  return self:SetProjection(self.MacroProjection, self.ListProjection)
end

function c_UMG_QAGM_CompactPanel:SetListProjection(list)
  return self:SetProjection(self.MacroProjection, list)
end

function c_UMG_QAGM_CompactPanel:HandlePointerDown(region, event, target)
  local normalized = string.lower(tostring(region or ""))
  if "checkbox" == normalized or "parameter" == normalized or "action" == normalized or "close" == normalized or "restore" == normalized or "minimal" == normalized or "expand" == normalized then
    return self.WindowInteraction ~= nil and self.WindowInteraction:RoutePointerDown(normalized, event, target) or {
      Handled = true,
      Reason = "ChildControl"
    }
  end
  if "list" == normalized or "scrollbox" == normalized then
    return {Handled = true, Reason = "ListScroll"}
  end
  if self.WindowInteraction ~= nil and type(self.WindowInteraction.RoutePointerDown) == "function" then
    return self.WindowInteraction:RoutePointerDown(region, event, target)
  end
  return {
    Handled = false,
    Reason = "NoWindowController"
  }
end

function c_UMG_QAGM_CompactPanel:HandleDragStart(event)
  return self.WindowInteraction ~= nil and self.WindowInteraction:BeginDrag(event, self.WidgetBP and self.WidgetBP.DragSurface_Title) or false
end

function c_UMG_QAGM_CompactPanel:HandleDragMove(event)
  return self.WindowInteraction ~= nil and self.WindowInteraction:UpdateDrag(event) or false
end

function c_UMG_QAGM_CompactPanel:HandleDragEnd(event)
  return self.WindowInteraction ~= nil and self.WindowInteraction:EndInteraction() or false
end

function c_UMG_QAGM_CompactPanel:HandleResizeStart(direction, event)
  local handle = self.WidgetBP and self.WidgetBP["ResizeHandle_" .. tostring(direction)]
  return self.WindowInteraction ~= nil and self.WindowInteraction:BeginResize(direction, event, handle) or false
end

function c_UMG_QAGM_CompactPanel:HandleResizeMove(event)
  return self.WindowInteraction ~= nil and self.WindowInteraction:UpdateResize(event) or false
end

function c_UMG_QAGM_CompactPanel:HandleResizeEnd(event)
  return self.WindowInteraction ~= nil and self.WindowInteraction:EndInteraction() or false
end

function c_UMG_QAGM_CompactPanel:HandleScaleStart(event)
  return self.WindowInteraction ~= nil and self.WindowInteraction:BeginScale(event, self.WidgetBP and self.WidgetBP.ScaleHandle) or false
end

function c_UMG_QAGM_CompactPanel:HandleScaleMove(event)
  return self.WindowInteraction ~= nil and self.WindowInteraction:UpdateScale(event) or false
end

function c_UMG_QAGM_CompactPanel:HandleScaleEnd(event)
  return self.WindowInteraction ~= nil and self.WindowInteraction:EndInteraction() or false
end

local function Invoke(self, name, ...)
  local callback = self[name]
  if type(callback) == "function" then
    return callback(self, ...)
  end
end

function c_UMG_QAGM_CompactPanel:BindEvent_Button_Restore_OnClicked()
  local callbackResult = Invoke(self, "OnRestore")
  if nil ~= callbackResult then
    return callbackResult
  end
  if nil ~= self.WindowInteraction then
    return self.WindowInteraction:Restore()
  end
  return false
end

function c_UMG_QAGM_CompactPanel:BindEvent_Button_Minimal_OnClicked()
  local callbackResult = Invoke(self, "OnMinimal")
  if nil ~= callbackResult then
    return callbackResult
  end
  return false
end

function c_UMG_QAGM_CompactPanel:BindEvent_Button_Expand_OnClicked()
  local callbackResult = Invoke(self, "OnExpand")
  if nil ~= callbackResult then
    return callbackResult
  end
  return self:BindEvent_Button_Restore_OnClicked()
end

function c_UMG_QAGM_CompactPanel:BindEvent_Button_Close_OnClicked()
  return Invoke(self, "OnClose")
end

function c_UMG_QAGM_CompactPanel:OnUnInitialize()
  if self.WindowInteraction ~= nil and type(self.WindowInteraction.EndInteraction) == "function" then
    self.WindowInteraction:EndInteraction(false)
  end
  self.WindowInteraction = nil
  self.MacroProjection = nil
  self.ListProjection = {}
  self.ItemControllers = {}
end

function c_UMG_QAGM_CompactPanel:OnShow()
end

function c_UMG_QAGM_CompactPanel:OnHidden()
end

return c_UMG_QAGM_CompactPanel
