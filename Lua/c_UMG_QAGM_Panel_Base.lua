local c_UMG_QAGM_Panel_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_QAGM_Panel_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Title_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_Title_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_Title_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Title_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Title_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Title_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Button_Close_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_Close_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_Close_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Close_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_Close_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_Compact_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_Compact_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_Compact_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Compact_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_Compact_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    HorizontalBox_WindowOperations_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    HorizontalBox_WindowOperations_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    HorizontalBox_WindowOperations_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    HorizontalBox_WindowOperations_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_WindowOperations_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Overlay_WindowOperations_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Overlay_WindowOperations_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Overlay_WindowOperations_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    QAGMParserContentHost_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    QAGMParserContentHost_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    QAGMParserContentHost_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    QAGMParserContentHost_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Description_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_Description_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_Description_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Description_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Description_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Description_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_Description_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    HorizontalBox_Header_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    HorizontalBox_Header_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    HorizontalBox_Header_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    HorizontalBox_Header_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ScrollBox_Header_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    ScrollBox_Header_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ScrollBox_Header_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    ScrollBox_Header_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    VerticalBox_Content_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    VerticalBox_Content_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    VerticalBox_Content_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    VerticalBox_Content_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    VerticalBox_Sidebar_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    VerticalBox_Sidebar_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    VerticalBox_Sidebar_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    VerticalBox_Sidebar_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HorizontalBox_MainContent_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    HorizontalBox_MainContent_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    HorizontalBox_MainContent_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    HorizontalBox_MainContent_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Border_MainPanelSurface_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Border_MainPanelSurface_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Border_MainPanelSurface_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Border_MainPanelSurface_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_QAGM_Panel_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_QAGM_Panel_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_QAGM_Panel_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_QAGM_Panel_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_QAGM_Panel_Base:OnShow Please override this function on Controller")
end

function c_UMG_QAGM_Panel_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_QAGM_Panel_Base:OnHidden Please override this function on Controller")
end

function c_UMG_QAGM_Panel_Base:BindEvent_Button_Close_OnClicked()
  _SP.Logger.LogWarn("c_UMG_QAGM_Panel_Base:BindEvent_Button_Close_OnClicked Please override this function on Controller")
end

function c_UMG_QAGM_Panel_Base:BindEvent_Button_Close_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_QAGM_Panel_Base:BindEvent_Button_Close_OnUnhovered Please override this function on Controller")
end

function c_UMG_QAGM_Panel_Base:BindEvent_Button_Close_OnHovered()
  _SP.Logger.LogWarn("c_UMG_QAGM_Panel_Base:BindEvent_Button_Close_OnHovered Please override this function on Controller")
end

function c_UMG_QAGM_Panel_Base:BindEvent_Button_Close_OnReleased()
  _SP.Logger.LogWarn("c_UMG_QAGM_Panel_Base:BindEvent_Button_Close_OnReleased Please override this function on Controller")
end

function c_UMG_QAGM_Panel_Base:BindEvent_Button_Close_OnPressed()
  _SP.Logger.LogWarn("c_UMG_QAGM_Panel_Base:BindEvent_Button_Close_OnPressed Please override this function on Controller")
end

function c_UMG_QAGM_Panel_Base:BindEvent_Button_Compact_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_QAGM_Panel_Base:BindEvent_Button_Compact_OnUnhovered Please override this function on Controller")
end

function c_UMG_QAGM_Panel_Base:BindEvent_Button_Compact_OnHovered()
  _SP.Logger.LogWarn("c_UMG_QAGM_Panel_Base:BindEvent_Button_Compact_OnHovered Please override this function on Controller")
end

function c_UMG_QAGM_Panel_Base:BindEvent_Button_Compact_OnReleased()
  _SP.Logger.LogWarn("c_UMG_QAGM_Panel_Base:BindEvent_Button_Compact_OnReleased Please override this function on Controller")
end

function c_UMG_QAGM_Panel_Base:BindEvent_Button_Compact_OnPressed()
  _SP.Logger.LogWarn("c_UMG_QAGM_Panel_Base:BindEvent_Button_Compact_OnPressed Please override this function on Controller")
end

function c_UMG_QAGM_Panel_Base:BindEvent_Button_Compact_OnClicked()
  _SP.Logger.LogWarn("c_UMG_QAGM_Panel_Base:BindEvent_Button_Compact_OnClicked Please override this function on Controller")
end

function c_UMG_QAGM_Panel_Base:BindEvent_ScrollBox_Header_OnScrollBarVisibilityChanged()
  _SP.Logger.LogWarn("c_UMG_QAGM_Panel_Base:BindEvent_ScrollBox_Header_OnScrollBarVisibilityChanged Please override this function on Controller")
end

function c_UMG_QAGM_Panel_Base:BindEvent_ScrollBox_Header_OnUserScrolled()
  _SP.Logger.LogWarn("c_UMG_QAGM_Panel_Base:BindEvent_ScrollBox_Header_OnUserScrolled Please override this function on Controller")
end

return c_UMG_QAGM_Panel_Base
