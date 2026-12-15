local c_UMG_Common_DebugPanel_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Common_DebugPanel_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    CanvasPanel_Others_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CanvasPanel_Others_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    CanvasPanel_Others_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    CanvasPanel_Others_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    FallView_MainTab_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    FallView_MainTab_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    FallView_MainTab_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    FallView_MainTab_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    FallView_MainTab_Simple_MyScrollBox_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    FallView_MainTab_Simple_MyScrollBox_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    FallView_MainTab_Simple_MyScrollBox_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    FallView_MainTab_Simple_MyScrollBox_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    FallView_MainTab_Simple_MyGridPanel_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    FallView_MainTab_Simple_MyGridPanel_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    FallView_MainTab_Simple_MyGridPanel_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    FallView_MainTab_Simple_MyGridPanel_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    FallView_MainTab_Simple_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    FallView_MainTab_Simple_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    FallView_MainTab_Simple_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    FallView_MainTab_Simple_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    CanvasPanel_Para1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CanvasPanel_Para1_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    CanvasPanel_Para1_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    CanvasPanel_Para1_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    TextBlock_para1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextBlock_para1_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    TextBlock_para1_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    TextBlock_para1_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    TextBlock_para1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    TextBlock_para1_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    TextBlock_para1_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    EditableText_Para1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    EditableText_Para1_HintText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    EditableText_Para1_IsReadOnly = _SP.CommonDefine.WidgetLuaBindingType.bool,
    EditableText_Para1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    EditableText_Para1_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    EditableText_Para1_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    EditableText_Para1_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    CanvasPanel_Para2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CanvasPanel_Para2_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    CanvasPanel_Para2_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    CanvasPanel_Para2_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    TextBlock_para2_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextBlock_para2_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    TextBlock_para2_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    TextBlock_para2_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    TextBlock_para2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    TextBlock_para2_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    TextBlock_para2_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    EditableText_Para2_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    EditableText_Para2_HintText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    EditableText_Para2_IsReadOnly = _SP.CommonDefine.WidgetLuaBindingType.bool,
    EditableText_Para2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    EditableText_Para2_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    EditableText_Para2_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    EditableText_Para2_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    CanvasPanel_Para3_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CanvasPanel_Para3_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    CanvasPanel_Para3_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    CanvasPanel_Para3_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    TextBlock_para3_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextBlock_para3_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    TextBlock_para3_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    TextBlock_para3_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    TextBlock_para3_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    TextBlock_para3_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    TextBlock_para3_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    EditableText_Para3_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    EditableText_Para3_HintText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    EditableText_Para3_IsReadOnly = _SP.CommonDefine.WidgetLuaBindingType.bool,
    EditableText_Para3_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    EditableText_Para3_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    EditableText_Para3_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    EditableText_Para3_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    CanvasPanel_Para4_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CanvasPanel_Para4_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    CanvasPanel_Para4_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    CanvasPanel_Para4_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    TextBlock_para4_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextBlock_para4_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    TextBlock_para4_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    TextBlock_para4_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    TextBlock_para4_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    TextBlock_para4_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    TextBlock_para4_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    EditableText_Para4_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    EditableText_Para4_HintText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    EditableText_Para4_IsReadOnly = _SP.CommonDefine.WidgetLuaBindingType.bool,
    EditableText_Para4_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    EditableText_Para4_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    EditableText_Para4_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    EditableText_Para4_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    CanvasPanel_Para5_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CanvasPanel_Para5_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    CanvasPanel_Para5_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    CanvasPanel_Para5_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    TextBlock_para5_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextBlock_para5_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    TextBlock_para5_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    TextBlock_para5_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    TextBlock_para5_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    TextBlock_para5_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    TextBlock_para5_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    EditableText_Para5_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    EditableText_Para5_HintText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    EditableText_Para5_IsReadOnly = _SP.CommonDefine.WidgetLuaBindingType.bool,
    EditableText_Para5_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    EditableText_Para5_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    EditableText_Para5_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    EditableText_Para5_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    CanvasPanel_Para6_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CanvasPanel_Para6_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    CanvasPanel_Para6_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    CanvasPanel_Para6_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    TextBlock_para6_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextBlock_para6_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    TextBlock_para6_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    TextBlock_para6_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    TextBlock_para6_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    TextBlock_para6_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    TextBlock_para6_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    EditableText_Para6_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    EditableText_Para6_HintText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    EditableText_Para6_IsReadOnly = _SP.CommonDefine.WidgetLuaBindingType.bool,
    EditableText_Para6_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    EditableText_Para6_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    EditableText_Para6_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    EditableText_Para6_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_Save_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_Save_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_Save_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Save_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_Save_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_Load_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_Load_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_Load_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Load_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_Load_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_Window_Out_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_Window_Out_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_Window_Out_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Window_Out_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_Window_Out_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_Close_Out_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_Close_Out_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_Close_Out_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Close_Out_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_Close_Out_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_MinimalSummary_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_MinimalSummary_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_MinimalSummary_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_MinimalSummary_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_MinimalSummary_Justification = _SP.CommonDefine.WidgetLuaBindingType.ETextJustifyType,
    Text_MinimalSummary_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_MinimalSummary_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_MinimalSummary_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_Window_Minimal_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_Window_Minimal_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_Window_Minimal_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Window_Minimal_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_Window_Minimal_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_Window_Minimal_Expand_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_Window_Minimal_Expand_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_Window_Minimal_Expand_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Window_Minimal_Expand_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_Window_Minimal_Expand_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Overlay_Content_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_Content_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Overlay_Content_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Overlay_Content_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    VerticalBox_All_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    VerticalBox_All_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    VerticalBox_All_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    VerticalBox_All_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    HorizontalBox_Border_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HorizontalBox_Border_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    HorizontalBox_Border_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    HorizontalBox_Border_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Border_Window_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Border_Window_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Border_Window_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Border_Window_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_Close_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_Close_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_Close_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Close_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_Close_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_Window_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_Window_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_Window_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Window_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_Window_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    ContentPanel_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ContentPanel_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    ContentPanel_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ContentPanel_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    ScaleBox_MinimalBar_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ScaleBox_MinimalBar_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    ScaleBox_MinimalBar_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ScaleBox_MinimalBar_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Border_MinimalBar_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Border_MinimalBar_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Border_MinimalBar_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Border_MinimalBar_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    HorizontalBox_MinimalBar_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HorizontalBox_MinimalBar_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    HorizontalBox_MinimalBar_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    HorizontalBox_MinimalBar_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    SizeBox_MinimalSummary_WidthOverride = _SP.CommonDefine.WidgetLuaBindingType.float,
    SizeBox_MinimalSummary_HeightOverride = _SP.CommonDefine.WidgetLuaBindingType.float,
    SizeBox_MinimalSummary_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SizeBox_MinimalSummary_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    SizeBox_MinimalSummary_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    SizeBox_MinimalSummary_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    DragSurface_MinimalBar_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    DragSurface_MinimalBar_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    DragSurface_MinimalBar_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    DragSurface_MinimalBar_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    SizeBox_MinimalRestore_WidthOverride = _SP.CommonDefine.WidgetLuaBindingType.float,
    SizeBox_MinimalRestore_HeightOverride = _SP.CommonDefine.WidgetLuaBindingType.float,
    SizeBox_MinimalRestore_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SizeBox_MinimalRestore_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    SizeBox_MinimalRestore_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    SizeBox_MinimalRestore_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    SizeBox_MinimalClose_WidthOverride = _SP.CommonDefine.WidgetLuaBindingType.float,
    SizeBox_MinimalClose_HeightOverride = _SP.CommonDefine.WidgetLuaBindingType.float,
    SizeBox_MinimalClose_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SizeBox_MinimalClose_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    SizeBox_MinimalClose_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    SizeBox_MinimalClose_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_Window_Minimal_Close_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Button_Window_Minimal_Close_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_Window_Minimal_Close_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Window_Minimal_Close_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_Window_Minimal_Close_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_Minimal_Close_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Minimal_Close_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_Minimal_Close_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Minimal_Close_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Minimal_Close_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Minimal_Close_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_Minimal_Close_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_MinimalSummary_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor
  }
  _SP.Logger.LogWarn("c_UMG_Common_DebugPanel_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Common_DebugPanel_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Common_DebugPanel_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Common_DebugPanel_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Common_DebugPanel_Base:OnShow Please override this function on Controller")
end

function c_UMG_Common_DebugPanel_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Common_DebugPanel_Base:OnHidden Please override this function on Controller")
end

function c_UMG_Common_DebugPanel_Base:BindEvent_Button_Close_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Common_DebugPanel_Base:BindEvent_Button_Close_OnClicked Please override this function on Controller")
end

function c_UMG_Common_DebugPanel_Base:BindEvent_Button_Save_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Common_DebugPanel_Base:BindEvent_Button_Save_OnClicked Please override this function on Controller")
end

function c_UMG_Common_DebugPanel_Base:BindEvent_Button_Load_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Common_DebugPanel_Base:BindEvent_Button_Load_OnClicked Please override this function on Controller")
end

function c_UMG_Common_DebugPanel_Base:BindEvent_Button_Window_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Common_DebugPanel_Base:BindEvent_Button_Window_OnClicked Please override this function on Controller")
end

function c_UMG_Common_DebugPanel_Base:BindEvent_Button_Window_Out_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Common_DebugPanel_Base:BindEvent_Button_Window_Out_OnClicked Please override this function on Controller")
end

function c_UMG_Common_DebugPanel_Base:BindEvent_Button_Close_Out_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Common_DebugPanel_Base:BindEvent_Button_Close_Out_OnClicked Please override this function on Controller")
end

function c_UMG_Common_DebugPanel_Base:BindEvent_FallView_MainTab_BP_OnEntryInitialized()
  _SP.Logger.LogWarn("c_UMG_Common_DebugPanel_Base:BindEvent_FallView_MainTab_BP_OnEntryInitialized Please override this function on Controller")
end

function c_UMG_Common_DebugPanel_Base:BindEvent_FallView_MainTab_BP_OnEntryReleased()
  _SP.Logger.LogWarn("c_UMG_Common_DebugPanel_Base:BindEvent_FallView_MainTab_BP_OnEntryReleased Please override this function on Controller")
end

function c_UMG_Common_DebugPanel_Base:BindEvent_FallView_MainTab_BP_OnListInitFinished()
  _SP.Logger.LogWarn("c_UMG_Common_DebugPanel_Base:BindEvent_FallView_MainTab_BP_OnListInitFinished Please override this function on Controller")
end

function c_UMG_Common_DebugPanel_Base:BindEvent_EditableText_Para1_OnTextChanged()
  _SP.Logger.LogWarn("c_UMG_Common_DebugPanel_Base:BindEvent_EditableText_Para1_OnTextChanged Please override this function on Controller")
end

function c_UMG_Common_DebugPanel_Base:BindEvent_EditableText_Para1_OnTextCommitted()
  _SP.Logger.LogWarn("c_UMG_Common_DebugPanel_Base:BindEvent_EditableText_Para1_OnTextCommitted Please override this function on Controller")
end

function c_UMG_Common_DebugPanel_Base:BindEvent_EditableText_Para2_OnTextChanged()
  _SP.Logger.LogWarn("c_UMG_Common_DebugPanel_Base:BindEvent_EditableText_Para2_OnTextChanged Please override this function on Controller")
end

function c_UMG_Common_DebugPanel_Base:BindEvent_EditableText_Para2_OnTextCommitted()
  _SP.Logger.LogWarn("c_UMG_Common_DebugPanel_Base:BindEvent_EditableText_Para2_OnTextCommitted Please override this function on Controller")
end

function c_UMG_Common_DebugPanel_Base:BindEvent_EditableText_Para3_OnTextChanged()
  _SP.Logger.LogWarn("c_UMG_Common_DebugPanel_Base:BindEvent_EditableText_Para3_OnTextChanged Please override this function on Controller")
end

function c_UMG_Common_DebugPanel_Base:BindEvent_EditableText_Para3_OnTextCommitted()
  _SP.Logger.LogWarn("c_UMG_Common_DebugPanel_Base:BindEvent_EditableText_Para3_OnTextCommitted Please override this function on Controller")
end

function c_UMG_Common_DebugPanel_Base:BindEvent_EditableText_Para4_OnTextChanged()
  _SP.Logger.LogWarn("c_UMG_Common_DebugPanel_Base:BindEvent_EditableText_Para4_OnTextChanged Please override this function on Controller")
end

function c_UMG_Common_DebugPanel_Base:BindEvent_EditableText_Para4_OnTextCommitted()
  _SP.Logger.LogWarn("c_UMG_Common_DebugPanel_Base:BindEvent_EditableText_Para4_OnTextCommitted Please override this function on Controller")
end

function c_UMG_Common_DebugPanel_Base:BindEvent_EditableText_Para5_OnTextChanged()
  _SP.Logger.LogWarn("c_UMG_Common_DebugPanel_Base:BindEvent_EditableText_Para5_OnTextChanged Please override this function on Controller")
end

function c_UMG_Common_DebugPanel_Base:BindEvent_EditableText_Para5_OnTextCommitted()
  _SP.Logger.LogWarn("c_UMG_Common_DebugPanel_Base:BindEvent_EditableText_Para5_OnTextCommitted Please override this function on Controller")
end

function c_UMG_Common_DebugPanel_Base:BindEvent_EditableText_Para6_OnTextChanged()
  _SP.Logger.LogWarn("c_UMG_Common_DebugPanel_Base:BindEvent_EditableText_Para6_OnTextChanged Please override this function on Controller")
end

function c_UMG_Common_DebugPanel_Base:BindEvent_EditableText_Para6_OnTextCommitted()
  _SP.Logger.LogWarn("c_UMG_Common_DebugPanel_Base:BindEvent_EditableText_Para6_OnTextCommitted Please override this function on Controller")
end

function c_UMG_Common_DebugPanel_Base:BindEvent_Button_Save_OnPressed()
  _SP.Logger.LogWarn("c_UMG_Common_DebugPanel_Base:BindEvent_Button_Save_OnPressed Please override this function on Controller")
end

function c_UMG_Common_DebugPanel_Base:BindEvent_Button_Save_OnReleased()
  _SP.Logger.LogWarn("c_UMG_Common_DebugPanel_Base:BindEvent_Button_Save_OnReleased Please override this function on Controller")
end

function c_UMG_Common_DebugPanel_Base:BindEvent_Button_Save_OnHovered()
  _SP.Logger.LogWarn("c_UMG_Common_DebugPanel_Base:BindEvent_Button_Save_OnHovered Please override this function on Controller")
end

function c_UMG_Common_DebugPanel_Base:BindEvent_Button_Save_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_Common_DebugPanel_Base:BindEvent_Button_Save_OnUnhovered Please override this function on Controller")
end

function c_UMG_Common_DebugPanel_Base:BindEvent_Button_Load_OnPressed()
  _SP.Logger.LogWarn("c_UMG_Common_DebugPanel_Base:BindEvent_Button_Load_OnPressed Please override this function on Controller")
end

function c_UMG_Common_DebugPanel_Base:BindEvent_Button_Load_OnReleased()
  _SP.Logger.LogWarn("c_UMG_Common_DebugPanel_Base:BindEvent_Button_Load_OnReleased Please override this function on Controller")
end

function c_UMG_Common_DebugPanel_Base:BindEvent_Button_Load_OnHovered()
  _SP.Logger.LogWarn("c_UMG_Common_DebugPanel_Base:BindEvent_Button_Load_OnHovered Please override this function on Controller")
end

function c_UMG_Common_DebugPanel_Base:BindEvent_Button_Load_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_Common_DebugPanel_Base:BindEvent_Button_Load_OnUnhovered Please override this function on Controller")
end

function c_UMG_Common_DebugPanel_Base:BindEvent_Button_Window_Out_OnPressed()
  _SP.Logger.LogWarn("c_UMG_Common_DebugPanel_Base:BindEvent_Button_Window_Out_OnPressed Please override this function on Controller")
end

function c_UMG_Common_DebugPanel_Base:BindEvent_Button_Window_Out_OnReleased()
  _SP.Logger.LogWarn("c_UMG_Common_DebugPanel_Base:BindEvent_Button_Window_Out_OnReleased Please override this function on Controller")
end

function c_UMG_Common_DebugPanel_Base:BindEvent_Button_Window_Out_OnHovered()
  _SP.Logger.LogWarn("c_UMG_Common_DebugPanel_Base:BindEvent_Button_Window_Out_OnHovered Please override this function on Controller")
end

function c_UMG_Common_DebugPanel_Base:BindEvent_Button_Window_Out_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_Common_DebugPanel_Base:BindEvent_Button_Window_Out_OnUnhovered Please override this function on Controller")
end

function c_UMG_Common_DebugPanel_Base:BindEvent_Button_Close_Out_OnPressed()
  _SP.Logger.LogWarn("c_UMG_Common_DebugPanel_Base:BindEvent_Button_Close_Out_OnPressed Please override this function on Controller")
end

function c_UMG_Common_DebugPanel_Base:BindEvent_Button_Close_Out_OnReleased()
  _SP.Logger.LogWarn("c_UMG_Common_DebugPanel_Base:BindEvent_Button_Close_Out_OnReleased Please override this function on Controller")
end

function c_UMG_Common_DebugPanel_Base:BindEvent_Button_Close_Out_OnHovered()
  _SP.Logger.LogWarn("c_UMG_Common_DebugPanel_Base:BindEvent_Button_Close_Out_OnHovered Please override this function on Controller")
end

function c_UMG_Common_DebugPanel_Base:BindEvent_Button_Close_Out_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_Common_DebugPanel_Base:BindEvent_Button_Close_Out_OnUnhovered Please override this function on Controller")
end

function c_UMG_Common_DebugPanel_Base:BindEvent_Button_Window_Minimal_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Common_DebugPanel_Base:BindEvent_Button_Window_Minimal_OnClicked Please override this function on Controller")
end

function c_UMG_Common_DebugPanel_Base:BindEvent_Button_Window_Minimal_OnPressed()
  _SP.Logger.LogWarn("c_UMG_Common_DebugPanel_Base:BindEvent_Button_Window_Minimal_OnPressed Please override this function on Controller")
end

function c_UMG_Common_DebugPanel_Base:BindEvent_Button_Window_Minimal_OnReleased()
  _SP.Logger.LogWarn("c_UMG_Common_DebugPanel_Base:BindEvent_Button_Window_Minimal_OnReleased Please override this function on Controller")
end

function c_UMG_Common_DebugPanel_Base:BindEvent_Button_Window_Minimal_OnHovered()
  _SP.Logger.LogWarn("c_UMG_Common_DebugPanel_Base:BindEvent_Button_Window_Minimal_OnHovered Please override this function on Controller")
end

function c_UMG_Common_DebugPanel_Base:BindEvent_Button_Window_Minimal_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_Common_DebugPanel_Base:BindEvent_Button_Window_Minimal_OnUnhovered Please override this function on Controller")
end

function c_UMG_Common_DebugPanel_Base:BindEvent_Button_Window_Minimal_Expand_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Common_DebugPanel_Base:BindEvent_Button_Window_Minimal_Expand_OnClicked Please override this function on Controller")
end

function c_UMG_Common_DebugPanel_Base:BindEvent_Button_Window_Minimal_Expand_OnPressed()
  _SP.Logger.LogWarn("c_UMG_Common_DebugPanel_Base:BindEvent_Button_Window_Minimal_Expand_OnPressed Please override this function on Controller")
end

function c_UMG_Common_DebugPanel_Base:BindEvent_Button_Window_Minimal_Expand_OnReleased()
  _SP.Logger.LogWarn("c_UMG_Common_DebugPanel_Base:BindEvent_Button_Window_Minimal_Expand_OnReleased Please override this function on Controller")
end

function c_UMG_Common_DebugPanel_Base:BindEvent_Button_Window_Minimal_Expand_OnHovered()
  _SP.Logger.LogWarn("c_UMG_Common_DebugPanel_Base:BindEvent_Button_Window_Minimal_Expand_OnHovered Please override this function on Controller")
end

function c_UMG_Common_DebugPanel_Base:BindEvent_Button_Window_Minimal_Expand_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_Common_DebugPanel_Base:BindEvent_Button_Window_Minimal_Expand_OnUnhovered Please override this function on Controller")
end

function c_UMG_Common_DebugPanel_Base:BindEvent_Button_Close_OnPressed()
  _SP.Logger.LogWarn("c_UMG_Common_DebugPanel_Base:BindEvent_Button_Close_OnPressed Please override this function on Controller")
end

function c_UMG_Common_DebugPanel_Base:BindEvent_Button_Close_OnReleased()
  _SP.Logger.LogWarn("c_UMG_Common_DebugPanel_Base:BindEvent_Button_Close_OnReleased Please override this function on Controller")
end

function c_UMG_Common_DebugPanel_Base:BindEvent_Button_Close_OnHovered()
  _SP.Logger.LogWarn("c_UMG_Common_DebugPanel_Base:BindEvent_Button_Close_OnHovered Please override this function on Controller")
end

function c_UMG_Common_DebugPanel_Base:BindEvent_Button_Close_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_Common_DebugPanel_Base:BindEvent_Button_Close_OnUnhovered Please override this function on Controller")
end

function c_UMG_Common_DebugPanel_Base:BindEvent_Button_Window_OnPressed()
  _SP.Logger.LogWarn("c_UMG_Common_DebugPanel_Base:BindEvent_Button_Window_OnPressed Please override this function on Controller")
end

function c_UMG_Common_DebugPanel_Base:BindEvent_Button_Window_OnReleased()
  _SP.Logger.LogWarn("c_UMG_Common_DebugPanel_Base:BindEvent_Button_Window_OnReleased Please override this function on Controller")
end

function c_UMG_Common_DebugPanel_Base:BindEvent_Button_Window_OnHovered()
  _SP.Logger.LogWarn("c_UMG_Common_DebugPanel_Base:BindEvent_Button_Window_OnHovered Please override this function on Controller")
end

function c_UMG_Common_DebugPanel_Base:BindEvent_Button_Window_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_Common_DebugPanel_Base:BindEvent_Button_Window_OnUnhovered Please override this function on Controller")
end

function c_UMG_Common_DebugPanel_Base:BindEvent_Button_Window_Minimal_Close_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Common_DebugPanel_Base:BindEvent_Button_Window_Minimal_Close_OnClicked Please override this function on Controller")
end

function c_UMG_Common_DebugPanel_Base:BindEvent_Button_Window_Minimal_Close_OnPressed()
  _SP.Logger.LogWarn("c_UMG_Common_DebugPanel_Base:BindEvent_Button_Window_Minimal_Close_OnPressed Please override this function on Controller")
end

function c_UMG_Common_DebugPanel_Base:BindEvent_Button_Window_Minimal_Close_OnReleased()
  _SP.Logger.LogWarn("c_UMG_Common_DebugPanel_Base:BindEvent_Button_Window_Minimal_Close_OnReleased Please override this function on Controller")
end

function c_UMG_Common_DebugPanel_Base:BindEvent_Button_Window_Minimal_Close_OnHovered()
  _SP.Logger.LogWarn("c_UMG_Common_DebugPanel_Base:BindEvent_Button_Window_Minimal_Close_OnHovered Please override this function on Controller")
end

function c_UMG_Common_DebugPanel_Base:BindEvent_Button_Window_Minimal_Close_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_Common_DebugPanel_Base:BindEvent_Button_Window_Minimal_Close_OnUnhovered Please override this function on Controller")
end

return c_UMG_Common_DebugPanel_Base
