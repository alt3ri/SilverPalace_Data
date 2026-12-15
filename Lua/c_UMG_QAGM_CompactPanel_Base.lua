local c_UMG_QAGM_CompactPanel_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_QAGM_CompactPanel_Base:OnInitialize()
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
  _SP.Logger.LogWarn("c_UMG_QAGM_CompactPanel_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_QAGM_CompactPanel_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_QAGM_CompactPanel_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_QAGM_CompactPanel_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_QAGM_CompactPanel_Base:OnShow Please override this function on Controller")
end

function c_UMG_QAGM_CompactPanel_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_QAGM_CompactPanel_Base:OnHidden Please override this function on Controller")
end

function c_UMG_QAGM_CompactPanel_Base:BindEvent_Text_CompactTitle_OnHyperLinkClicked()
  _SP.Logger.LogWarn("c_UMG_QAGM_CompactPanel_Base:BindEvent_Text_CompactTitle_OnHyperLinkClicked Please override this function on Controller")
end

function c_UMG_QAGM_CompactPanel_Base:BindEvent_Button_Expand_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_QAGM_CompactPanel_Base:BindEvent_Button_Expand_OnUnhovered Please override this function on Controller")
end

function c_UMG_QAGM_CompactPanel_Base:BindEvent_Button_Expand_OnHovered()
  _SP.Logger.LogWarn("c_UMG_QAGM_CompactPanel_Base:BindEvent_Button_Expand_OnHovered Please override this function on Controller")
end

function c_UMG_QAGM_CompactPanel_Base:BindEvent_Button_Expand_OnReleased()
  _SP.Logger.LogWarn("c_UMG_QAGM_CompactPanel_Base:BindEvent_Button_Expand_OnReleased Please override this function on Controller")
end

function c_UMG_QAGM_CompactPanel_Base:BindEvent_Button_Expand_OnPressed()
  _SP.Logger.LogWarn("c_UMG_QAGM_CompactPanel_Base:BindEvent_Button_Expand_OnPressed Please override this function on Controller")
end

function c_UMG_QAGM_CompactPanel_Base:BindEvent_Text_Minimal_OnHyperLinkClicked()
  _SP.Logger.LogWarn("c_UMG_QAGM_CompactPanel_Base:BindEvent_Text_Minimal_OnHyperLinkClicked Please override this function on Controller")
end

function c_UMG_QAGM_CompactPanel_Base:BindEvent_Button_Restore_OnClicked()
  _SP.Logger.LogWarn("c_UMG_QAGM_CompactPanel_Base:BindEvent_Button_Restore_OnClicked Please override this function on Controller")
end

function c_UMG_QAGM_CompactPanel_Base:BindEvent_Button_Minimal_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_QAGM_CompactPanel_Base:BindEvent_Button_Minimal_OnUnhovered Please override this function on Controller")
end

function c_UMG_QAGM_CompactPanel_Base:BindEvent_Button_Minimal_OnHovered()
  _SP.Logger.LogWarn("c_UMG_QAGM_CompactPanel_Base:BindEvent_Button_Minimal_OnHovered Please override this function on Controller")
end

function c_UMG_QAGM_CompactPanel_Base:BindEvent_Button_Minimal_OnReleased()
  _SP.Logger.LogWarn("c_UMG_QAGM_CompactPanel_Base:BindEvent_Button_Minimal_OnReleased Please override this function on Controller")
end

function c_UMG_QAGM_CompactPanel_Base:BindEvent_Button_Minimal_OnPressed()
  _SP.Logger.LogWarn("c_UMG_QAGM_CompactPanel_Base:BindEvent_Button_Minimal_OnPressed Please override this function on Controller")
end

function c_UMG_QAGM_CompactPanel_Base:BindEvent_Button_Close_OnClicked()
  _SP.Logger.LogWarn("c_UMG_QAGM_CompactPanel_Base:BindEvent_Button_Close_OnClicked Please override this function on Controller")
end

function c_UMG_QAGM_CompactPanel_Base:BindEvent_Text_MinimalSummary_OnHyperLinkClicked()
  _SP.Logger.LogWarn("c_UMG_QAGM_CompactPanel_Base:BindEvent_Text_MinimalSummary_OnHyperLinkClicked Please override this function on Controller")
end

function c_UMG_QAGM_CompactPanel_Base:BindEvent_Text_Close_OnHyperLinkClicked()
  _SP.Logger.LogWarn("c_UMG_QAGM_CompactPanel_Base:BindEvent_Text_Close_OnHyperLinkClicked Please override this function on Controller")
end

function c_UMG_QAGM_CompactPanel_Base:BindEvent_Button_Close_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_QAGM_CompactPanel_Base:BindEvent_Button_Close_OnUnhovered Please override this function on Controller")
end

function c_UMG_QAGM_CompactPanel_Base:BindEvent_Button_Close_OnHovered()
  _SP.Logger.LogWarn("c_UMG_QAGM_CompactPanel_Base:BindEvent_Button_Close_OnHovered Please override this function on Controller")
end

function c_UMG_QAGM_CompactPanel_Base:BindEvent_Button_Close_OnReleased()
  _SP.Logger.LogWarn("c_UMG_QAGM_CompactPanel_Base:BindEvent_Button_Close_OnReleased Please override this function on Controller")
end

function c_UMG_QAGM_CompactPanel_Base:BindEvent_Button_Close_OnPressed()
  _SP.Logger.LogWarn("c_UMG_QAGM_CompactPanel_Base:BindEvent_Button_Close_OnPressed Please override this function on Controller")
end

function c_UMG_QAGM_CompactPanel_Base:BindEvent_Text_Restore_OnHyperLinkClicked()
  _SP.Logger.LogWarn("c_UMG_QAGM_CompactPanel_Base:BindEvent_Text_Restore_OnHyperLinkClicked Please override this function on Controller")
end

function c_UMG_QAGM_CompactPanel_Base:BindEvent_Button_Restore_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_QAGM_CompactPanel_Base:BindEvent_Button_Restore_OnUnhovered Please override this function on Controller")
end

function c_UMG_QAGM_CompactPanel_Base:BindEvent_Button_Restore_OnHovered()
  _SP.Logger.LogWarn("c_UMG_QAGM_CompactPanel_Base:BindEvent_Button_Restore_OnHovered Please override this function on Controller")
end

function c_UMG_QAGM_CompactPanel_Base:BindEvent_Button_Minimal_OnClicked()
  _SP.Logger.LogWarn("c_UMG_QAGM_CompactPanel_Base:BindEvent_Button_Minimal_OnClicked Please override this function on Controller")
end

function c_UMG_QAGM_CompactPanel_Base:BindEvent_Button_Restore_OnReleased()
  _SP.Logger.LogWarn("c_UMG_QAGM_CompactPanel_Base:BindEvent_Button_Restore_OnReleased Please override this function on Controller")
end

function c_UMG_QAGM_CompactPanel_Base:BindEvent_Button_Restore_OnPressed()
  _SP.Logger.LogWarn("c_UMG_QAGM_CompactPanel_Base:BindEvent_Button_Restore_OnPressed Please override this function on Controller")
end

function c_UMG_QAGM_CompactPanel_Base:BindEvent_Button_Expand_OnClicked()
  _SP.Logger.LogWarn("c_UMG_QAGM_CompactPanel_Base:BindEvent_Button_Expand_OnClicked Please override this function on Controller")
end

return c_UMG_QAGM_CompactPanel_Base
