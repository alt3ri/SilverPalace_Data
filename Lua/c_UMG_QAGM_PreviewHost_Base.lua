local c_UMG_QAGM_PreviewHost_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_QAGM_PreviewHost_Base:OnInitialize()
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
  _SP.Logger.LogWarn("c_UMG_QAGM_PreviewHost_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_QAGM_PreviewHost_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_QAGM_PreviewHost_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_QAGM_PreviewHost_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_QAGM_PreviewHost_Base:OnShow Please override this function on Controller")
end

function c_UMG_QAGM_PreviewHost_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_QAGM_PreviewHost_Base:OnHidden Please override this function on Controller")
end

function c_UMG_QAGM_PreviewHost_Base:BindEvent_Button_OutsideMask_OnClicked()
  _SP.Logger.LogWarn("c_UMG_QAGM_PreviewHost_Base:BindEvent_Button_OutsideMask_OnClicked Please override this function on Controller")
end

function c_UMG_QAGM_PreviewHost_Base:BindEvent_QAGMCompactInstance_Text_CompactTitle_OnHyperLinkClicked()
  _SP.Logger.LogWarn("c_UMG_QAGM_PreviewHost_Base:BindEvent_QAGMCompactInstance_Text_CompactTitle_OnHyperLinkClicked Please override this function on Controller")
end

function c_UMG_QAGM_PreviewHost_Base:BindEvent_QAGMCompactInstance_Button_Expand_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_QAGM_PreviewHost_Base:BindEvent_QAGMCompactInstance_Button_Expand_OnUnhovered Please override this function on Controller")
end

function c_UMG_QAGM_PreviewHost_Base:BindEvent_QAGMCompactInstance_Button_Expand_OnHovered()
  _SP.Logger.LogWarn("c_UMG_QAGM_PreviewHost_Base:BindEvent_QAGMCompactInstance_Button_Expand_OnHovered Please override this function on Controller")
end

function c_UMG_QAGM_PreviewHost_Base:BindEvent_QAGMCompactInstance_Button_Expand_OnReleased()
  _SP.Logger.LogWarn("c_UMG_QAGM_PreviewHost_Base:BindEvent_QAGMCompactInstance_Button_Expand_OnReleased Please override this function on Controller")
end

function c_UMG_QAGM_PreviewHost_Base:BindEvent_QAGMCompactInstance_Button_Expand_OnPressed()
  _SP.Logger.LogWarn("c_UMG_QAGM_PreviewHost_Base:BindEvent_QAGMCompactInstance_Button_Expand_OnPressed Please override this function on Controller")
end

function c_UMG_QAGM_PreviewHost_Base:BindEvent_QAGMCompactInstance_Button_Expand_OnClicked()
  _SP.Logger.LogWarn("c_UMG_QAGM_PreviewHost_Base:BindEvent_QAGMCompactInstance_Button_Expand_OnClicked Please override this function on Controller")
end

function c_UMG_QAGM_PreviewHost_Base:BindEvent_QAGMCompactInstance_Text_Minimal_OnHyperLinkClicked()
  _SP.Logger.LogWarn("c_UMG_QAGM_PreviewHost_Base:BindEvent_QAGMCompactInstance_Text_Minimal_OnHyperLinkClicked Please override this function on Controller")
end

function c_UMG_QAGM_PreviewHost_Base:BindEvent_QAGMCompactInstance_Button_Minimal_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_QAGM_PreviewHost_Base:BindEvent_QAGMCompactInstance_Button_Minimal_OnUnhovered Please override this function on Controller")
end

function c_UMG_QAGM_PreviewHost_Base:BindEvent_QAGMCompactInstance_Button_Minimal_OnHovered()
  _SP.Logger.LogWarn("c_UMG_QAGM_PreviewHost_Base:BindEvent_QAGMCompactInstance_Button_Minimal_OnHovered Please override this function on Controller")
end

function c_UMG_QAGM_PreviewHost_Base:BindEvent_QAGMCompactInstance_Button_Minimal_OnReleased()
  _SP.Logger.LogWarn("c_UMG_QAGM_PreviewHost_Base:BindEvent_QAGMCompactInstance_Button_Minimal_OnReleased Please override this function on Controller")
end

function c_UMG_QAGM_PreviewHost_Base:BindEvent_QAGMCompactInstance_Button_Minimal_OnPressed()
  _SP.Logger.LogWarn("c_UMG_QAGM_PreviewHost_Base:BindEvent_QAGMCompactInstance_Button_Minimal_OnPressed Please override this function on Controller")
end

function c_UMG_QAGM_PreviewHost_Base:BindEvent_QAGMCompactInstance_Button_Minimal_OnClicked()
  _SP.Logger.LogWarn("c_UMG_QAGM_PreviewHost_Base:BindEvent_QAGMCompactInstance_Button_Minimal_OnClicked Please override this function on Controller")
end

function c_UMG_QAGM_PreviewHost_Base:BindEvent_QAGMCompactInstance_Text_MinimalSummary_OnHyperLinkClicked()
  _SP.Logger.LogWarn("c_UMG_QAGM_PreviewHost_Base:BindEvent_QAGMCompactInstance_Text_MinimalSummary_OnHyperLinkClicked Please override this function on Controller")
end

function c_UMG_QAGM_PreviewHost_Base:BindEvent_QAGMCompactInstance_Text_Close_OnHyperLinkClicked()
  _SP.Logger.LogWarn("c_UMG_QAGM_PreviewHost_Base:BindEvent_QAGMCompactInstance_Text_Close_OnHyperLinkClicked Please override this function on Controller")
end

function c_UMG_QAGM_PreviewHost_Base:BindEvent_QAGMCompactInstance_Button_Close_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_QAGM_PreviewHost_Base:BindEvent_QAGMCompactInstance_Button_Close_OnUnhovered Please override this function on Controller")
end

function c_UMG_QAGM_PreviewHost_Base:BindEvent_QAGMCompactInstance_Button_Close_OnHovered()
  _SP.Logger.LogWarn("c_UMG_QAGM_PreviewHost_Base:BindEvent_QAGMCompactInstance_Button_Close_OnHovered Please override this function on Controller")
end

function c_UMG_QAGM_PreviewHost_Base:BindEvent_QAGMCompactInstance_Button_Close_OnReleased()
  _SP.Logger.LogWarn("c_UMG_QAGM_PreviewHost_Base:BindEvent_QAGMCompactInstance_Button_Close_OnReleased Please override this function on Controller")
end

function c_UMG_QAGM_PreviewHost_Base:BindEvent_QAGMCompactInstance_Button_Close_OnPressed()
  _SP.Logger.LogWarn("c_UMG_QAGM_PreviewHost_Base:BindEvent_QAGMCompactInstance_Button_Close_OnPressed Please override this function on Controller")
end

function c_UMG_QAGM_PreviewHost_Base:BindEvent_QAGMCompactInstance_Button_Close_OnClicked()
  _SP.Logger.LogWarn("c_UMG_QAGM_PreviewHost_Base:BindEvent_QAGMCompactInstance_Button_Close_OnClicked Please override this function on Controller")
end

function c_UMG_QAGM_PreviewHost_Base:BindEvent_QAGMCompactInstance_Text_Restore_OnHyperLinkClicked()
  _SP.Logger.LogWarn("c_UMG_QAGM_PreviewHost_Base:BindEvent_QAGMCompactInstance_Text_Restore_OnHyperLinkClicked Please override this function on Controller")
end

function c_UMG_QAGM_PreviewHost_Base:BindEvent_QAGMCompactInstance_Button_Restore_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_QAGM_PreviewHost_Base:BindEvent_QAGMCompactInstance_Button_Restore_OnUnhovered Please override this function on Controller")
end

function c_UMG_QAGM_PreviewHost_Base:BindEvent_QAGMCompactInstance_Button_Restore_OnHovered()
  _SP.Logger.LogWarn("c_UMG_QAGM_PreviewHost_Base:BindEvent_QAGMCompactInstance_Button_Restore_OnHovered Please override this function on Controller")
end

function c_UMG_QAGM_PreviewHost_Base:BindEvent_QAGMCompactInstance_Button_Restore_OnReleased()
  _SP.Logger.LogWarn("c_UMG_QAGM_PreviewHost_Base:BindEvent_QAGMCompactInstance_Button_Restore_OnReleased Please override this function on Controller")
end

function c_UMG_QAGM_PreviewHost_Base:BindEvent_QAGMCompactInstance_Button_Restore_OnPressed()
  _SP.Logger.LogWarn("c_UMG_QAGM_PreviewHost_Base:BindEvent_QAGMCompactInstance_Button_Restore_OnPressed Please override this function on Controller")
end

function c_UMG_QAGM_PreviewHost_Base:BindEvent_QAGMCompactInstance_Button_Restore_OnClicked()
  _SP.Logger.LogWarn("c_UMG_QAGM_PreviewHost_Base:BindEvent_QAGMCompactInstance_Button_Restore_OnClicked Please override this function on Controller")
end

function c_UMG_QAGM_PreviewHost_Base:BindEvent_QAGMPanelInstance_ScrollBox_Header_OnScrollBarVisibilityChanged()
  _SP.Logger.LogWarn("c_UMG_QAGM_PreviewHost_Base:BindEvent_QAGMPanelInstance_ScrollBox_Header_OnScrollBarVisibilityChanged Please override this function on Controller")
end

function c_UMG_QAGM_PreviewHost_Base:BindEvent_QAGMPanelInstance_ScrollBox_Header_OnUserScrolled()
  _SP.Logger.LogWarn("c_UMG_QAGM_PreviewHost_Base:BindEvent_QAGMPanelInstance_ScrollBox_Header_OnUserScrolled Please override this function on Controller")
end

function c_UMG_QAGM_PreviewHost_Base:BindEvent_QAGMPanelInstance_Button_Close_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_QAGM_PreviewHost_Base:BindEvent_QAGMPanelInstance_Button_Close_OnUnhovered Please override this function on Controller")
end

function c_UMG_QAGM_PreviewHost_Base:BindEvent_QAGMPanelInstance_Button_Close_OnHovered()
  _SP.Logger.LogWarn("c_UMG_QAGM_PreviewHost_Base:BindEvent_QAGMPanelInstance_Button_Close_OnHovered Please override this function on Controller")
end

function c_UMG_QAGM_PreviewHost_Base:BindEvent_QAGMPanelInstance_Button_Close_OnReleased()
  _SP.Logger.LogWarn("c_UMG_QAGM_PreviewHost_Base:BindEvent_QAGMPanelInstance_Button_Close_OnReleased Please override this function on Controller")
end

function c_UMG_QAGM_PreviewHost_Base:BindEvent_QAGMPanelInstance_Button_Close_OnPressed()
  _SP.Logger.LogWarn("c_UMG_QAGM_PreviewHost_Base:BindEvent_QAGMPanelInstance_Button_Close_OnPressed Please override this function on Controller")
end

function c_UMG_QAGM_PreviewHost_Base:BindEvent_QAGMPanelInstance_Button_Close_OnClicked()
  _SP.Logger.LogWarn("c_UMG_QAGM_PreviewHost_Base:BindEvent_QAGMPanelInstance_Button_Close_OnClicked Please override this function on Controller")
end

function c_UMG_QAGM_PreviewHost_Base:BindEvent_QAGMPanelInstance_Button_Compact_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_QAGM_PreviewHost_Base:BindEvent_QAGMPanelInstance_Button_Compact_OnUnhovered Please override this function on Controller")
end

function c_UMG_QAGM_PreviewHost_Base:BindEvent_QAGMPanelInstance_Button_Compact_OnHovered()
  _SP.Logger.LogWarn("c_UMG_QAGM_PreviewHost_Base:BindEvent_QAGMPanelInstance_Button_Compact_OnHovered Please override this function on Controller")
end

function c_UMG_QAGM_PreviewHost_Base:BindEvent_QAGMPanelInstance_Button_Compact_OnReleased()
  _SP.Logger.LogWarn("c_UMG_QAGM_PreviewHost_Base:BindEvent_QAGMPanelInstance_Button_Compact_OnReleased Please override this function on Controller")
end

function c_UMG_QAGM_PreviewHost_Base:BindEvent_QAGMPanelInstance_Button_Compact_OnPressed()
  _SP.Logger.LogWarn("c_UMG_QAGM_PreviewHost_Base:BindEvent_QAGMPanelInstance_Button_Compact_OnPressed Please override this function on Controller")
end

function c_UMG_QAGM_PreviewHost_Base:BindEvent_QAGMPanelInstance_Button_Compact_OnClicked()
  _SP.Logger.LogWarn("c_UMG_QAGM_PreviewHost_Base:BindEvent_QAGMPanelInstance_Button_Compact_OnClicked Please override this function on Controller")
end

function c_UMG_QAGM_PreviewHost_Base:BindEvent_Button_OutsideMask_OnPressed()
  _SP.Logger.LogWarn("c_UMG_QAGM_PreviewHost_Base:BindEvent_Button_OutsideMask_OnPressed Please override this function on Controller")
end

function c_UMG_QAGM_PreviewHost_Base:BindEvent_Button_OutsideMask_OnReleased()
  _SP.Logger.LogWarn("c_UMG_QAGM_PreviewHost_Base:BindEvent_Button_OutsideMask_OnReleased Please override this function on Controller")
end

function c_UMG_QAGM_PreviewHost_Base:BindEvent_Button_OutsideMask_OnHovered()
  _SP.Logger.LogWarn("c_UMG_QAGM_PreviewHost_Base:BindEvent_Button_OutsideMask_OnHovered Please override this function on Controller")
end

function c_UMG_QAGM_PreviewHost_Base:BindEvent_Button_OutsideMask_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_QAGM_PreviewHost_Base:BindEvent_Button_OutsideMask_OnUnhovered Please override this function on Controller")
end

return c_UMG_QAGM_PreviewHost_Base
