local c_UMG_ClueBoardNew_DetailPanel_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_ClueBoardNew_DetailPanel_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    SPTxt_Tag_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Title_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Panel_Icon_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Switcher_Bg_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    RichTxt_describe_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SPTxt_Tups_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_Key_Console_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_SPTxt_Content_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Switch_Content_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Panel_Tips_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_HypoTitle_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Undo_SPTxt_Content_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Undo_Btn_Click_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Undo_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_UMG_Common_Hover_73_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_UMG_Common_Hover_73_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_UMG_Common_Hover_73_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_UMG_Common_Hover_73_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_UMG_Common_Hover_73_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_UMG_Common_Hover_73_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_UMG_Common_Hover_73_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_UMG_Common_Hover_73_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_UMG_Common_Hover_73_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_UMG_Common_Hover_73_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_UMG_Common_RedDot_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_UMG_Common_RedDot_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_UMG_Common_RedDot_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_UMG_Common_RedDot_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_Btn_ClickArea_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_Btn_ClickArea_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_Btn_ClickArea_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_Btn_ClickArea_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_Btn_ClickArea_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_SPTxt_Content_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_SPTxt_Content_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_SPTxt_Content_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_SPTxt_Content_Justification = _SP.CommonDefine.WidgetLuaBindingType.ETextJustifyType,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_SPTxt_Content_ShrinkWrapWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_SPTxt_Content_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_SPTxt_Content_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_SPTxt_Content_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_Key_Console_Txt_Key_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_Key_Console_Img_Progress_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_Key_Console_Img_Progress_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_Key_Console_Panel_Progress_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_Key_Console_Txt_Key_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_Key_Console_Txt_Key_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_Key_Console_Txt_Key_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_Key_Console_Txt_Key_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_Key_Console_Txt_Key_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_Key_Console_Img_Progress_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_Key_Console_Img_Progress_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_Key_Console_Img_Progress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_Key_Console_Img_Progress_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_Key_Console_Panel_Progress_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_Key_Console_Panel_Progress_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_Key_Console_Panel_Progress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_Key_Console_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_Key_Console_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_Key_Console_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_Key_Console_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_Key_Console_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_Key_Console_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_Key_Console_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_DetailPanel_PublishBtn_Key_Console_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Undo_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Undo_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Undo_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Undo_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Undo_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Undo_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Undo_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Undo_Btn_Click_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Undo_Btn_Click_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Undo_Btn_Click_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Undo_Btn_Click_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Btn_Undo_Hover_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    Btn_Undo_Hover_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Undo_Hover_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Undo_Hover_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Undo_Hover_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Undo_Hover_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Undo_Hover_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Undo_Hover_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Btn_Undo_Hover_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Undo_Hover_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Undo_SPTxt_Content_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Undo_SPTxt_Content_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Undo_SPTxt_Content_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Undo_SPTxt_Content_Justification = _SP.CommonDefine.WidgetLuaBindingType.ETextJustifyType,
    Btn_Undo_SPTxt_Content_ShrinkWrapWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Undo_SPTxt_Content_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Undo_SPTxt_Content_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Undo_SPTxt_Content_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Undo_Key_Console_Txt_Key_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Undo_Key_Console_Img_Progress_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Undo_Key_Console_Img_Progress_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Btn_Undo_Key_Console_Panel_Progress_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Undo_Key_Console_Txt_Key_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Undo_Key_Console_Txt_Key_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Undo_Key_Console_Txt_Key_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Undo_Key_Console_Txt_Key_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Undo_Key_Console_Txt_Key_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Undo_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Undo_Key_Console_Img_Progress_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Undo_Key_Console_Img_Progress_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Undo_Key_Console_Img_Progress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Undo_Key_Console_Img_Progress_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Btn_Undo_Key_Console_Panel_Progress_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Undo_Key_Console_Panel_Progress_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Undo_Key_Console_Panel_Progress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Undo_Key_Console_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    Btn_Undo_Key_Console_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Undo_Key_Console_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Undo_Key_Console_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Undo_Key_Console_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Undo_Key_Console_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Undo_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Undo_Key_Console_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Btn_Undo_Key_Console_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Undo_Key_Console_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Switcher_Btn_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Switcher_Btn_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Switcher_Btn_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Switcher_Btn_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Switcher_Btn_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SPTxt_Tups_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    SPTxt_Tups_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    SPTxt_Tups_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SPTxt_Tups_Justification = _SP.CommonDefine.WidgetLuaBindingType.ETextJustifyType,
    SPTxt_Tups_ShrinkWrapWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    SPTxt_Tups_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    SPTxt_Tups_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    SPTxt_Tups_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Panel_Tips_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Panel_Tips_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Panel_Tips_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Panel_Button_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Panel_Button_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Panel_Button_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Panel_Button_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    TextBlock_NoItemTips_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    TextBlock_NoItemTips_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    TextBlock_NoItemTips_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    TextBlock_NoItemTips_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    TextBlock_NoItemTips_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    TextBlock_NoItemTips_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    TextBlock_NoItemTips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UniFallView_VideoList_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UniFallView_VideoList_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UniFallView_VideoList_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UniFallView_VideoList_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RichTxt_describe_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    RichTxt_describe_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RichTxt_describe_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RichTxt_describe_Justification = _SP.CommonDefine.WidgetLuaBindingType.ETextJustifyType,
    RichTxt_describe_ShrinkWrapWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    RichTxt_describe_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    RichTxt_describe_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    RichTxt_describe_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    SPScrollBox_Text_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    SPScrollBox_Text_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    SPScrollBox_Text_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    SPScrollBox_Text_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Switch_Content_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Switch_Content_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Switch_Content_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Switch_Content_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Panel_Bg_Region_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Panel_Bg_Region_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Panel_Bg_Region_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Panel_Bg_Region_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Panel_Bg_Region_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Panel_Bg_Region_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Img_DetailIcon_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Img_DetailIcon_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Img_DetailIcon_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Img_DetailIcon_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_DetailIcon_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Img_DetailIcon_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Img_Bg_Deduction_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Img_Bg_Deduction_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Img_Bg_Deduction_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Img_Bg_Deduction_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Bg_Deduction_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Img_Bg_Deduction_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Img_Bg_DecutionCommon_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Img_Bg_DecutionCommon_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Img_Bg_DecutionCommon_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Img_Bg_DecutionCommon_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Bg_DecutionCommon_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Img_Bg_DecutionCommon_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Panel_Bg_Deduction_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Panel_Bg_Deduction_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Panel_Bg_Deduction_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Panel_Bg_Deduction_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Bg_Side_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Img_Bg_Side_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Img_Bg_Side_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Img_Bg_Side_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Bg_Side_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Img_Bg_Side_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Img_Bg_Main_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Img_Bg_Main_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Img_Bg_Main_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Img_Bg_Main_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Bg_Main_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Img_Bg_Main_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Switcher_Bg_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Switcher_Bg_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Switcher_Bg_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Switcher_Bg_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Icon_BG_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Img_Icon_BG_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Img_Icon_BG_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Img_Icon_BG_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Icon_BG_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Img_Icon_BG_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Panel_Icon_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Panel_Icon_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Panel_Icon_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Img_HypoTitle_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Img_HypoTitle_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Img_HypoTitle_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Img_HypoTitle_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Img_HypoTitle_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Txt_Title_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Txt_Title_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Txt_Title_Justification = _SP.CommonDefine.WidgetLuaBindingType.ETextJustifyType,
    Txt_Title_ShrinkWrapWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    Txt_Title_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    Txt_Title_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Txt_Title_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_GamePad_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Button_GamePad_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Button_GamePad_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_GamePad_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Button_GamePad_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    SPTxt_Tag_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    SPTxt_Tag_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    SPTxt_Tag_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SPTxt_Tag_Justification = _SP.CommonDefine.WidgetLuaBindingType.ETextJustifyType,
    SPTxt_Tag_ShrinkWrapWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    SPTxt_Tag_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    SPTxt_Tag_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    SPTxt_Tag_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float
  }
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_DetailPanel_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_ClueBoardNew_DetailPanel_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_DetailPanel_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_ClueBoardNew_DetailPanel_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_DetailPanel_Base:OnShow Please override this function on Controller")
end

function c_UMG_ClueBoardNew_DetailPanel_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_DetailPanel_Base:OnHidden Please override this function on Controller")
end

function c_UMG_ClueBoardNew_DetailPanel_Base:BindEvent_UMG_ClueBoardNew_DetailPanel_PublishBtn_Btn_ClickArea_OnClicked()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_DetailPanel_Base:BindEvent_UMG_ClueBoardNew_DetailPanel_PublishBtn_Btn_ClickArea_OnClicked Please override this function on Controller")
end

function c_UMG_ClueBoardNew_DetailPanel_Base:BindEvent_Btn_Undo_Btn_Click_OnClicked()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_DetailPanel_Base:BindEvent_Btn_Undo_Btn_Click_OnClicked Please override this function on Controller")
end

function c_UMG_ClueBoardNew_DetailPanel_Base:BindEvent_UMG_ClueBoardNew_DetailPanel_PublishBtn_Btn_ClickArea_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_DetailPanel_Base:BindEvent_UMG_ClueBoardNew_DetailPanel_PublishBtn_Btn_ClickArea_OnUnhovered Please override this function on Controller")
end

function c_UMG_ClueBoardNew_DetailPanel_Base:BindEvent_UMG_ClueBoardNew_DetailPanel_PublishBtn_Btn_ClickArea_OnHovered()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_DetailPanel_Base:BindEvent_UMG_ClueBoardNew_DetailPanel_PublishBtn_Btn_ClickArea_OnHovered Please override this function on Controller")
end

function c_UMG_ClueBoardNew_DetailPanel_Base:BindEvent_UMG_ClueBoardNew_DetailPanel_PublishBtn_Btn_ClickArea_OnReleased()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_DetailPanel_Base:BindEvent_UMG_ClueBoardNew_DetailPanel_PublishBtn_Btn_ClickArea_OnReleased Please override this function on Controller")
end

function c_UMG_ClueBoardNew_DetailPanel_Base:BindEvent_UMG_ClueBoardNew_DetailPanel_PublishBtn_Btn_ClickArea_OnPressed()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_DetailPanel_Base:BindEvent_UMG_ClueBoardNew_DetailPanel_PublishBtn_Btn_ClickArea_OnPressed Please override this function on Controller")
end

function c_UMG_ClueBoardNew_DetailPanel_Base:BindEvent_UMG_ClueBoardNew_DetailPanel_PublishBtn_SPTxt_Content_OnHyperLinkClicked()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_DetailPanel_Base:BindEvent_UMG_ClueBoardNew_DetailPanel_PublishBtn_SPTxt_Content_OnHyperLinkClicked Please override this function on Controller")
end

function c_UMG_ClueBoardNew_DetailPanel_Base:BindEvent_Btn_Undo_Btn_Click_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_DetailPanel_Base:BindEvent_Btn_Undo_Btn_Click_OnUnhovered Please override this function on Controller")
end

function c_UMG_ClueBoardNew_DetailPanel_Base:BindEvent_Btn_Undo_Btn_Click_OnHovered()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_DetailPanel_Base:BindEvent_Btn_Undo_Btn_Click_OnHovered Please override this function on Controller")
end

function c_UMG_ClueBoardNew_DetailPanel_Base:BindEvent_Btn_Undo_Btn_Click_OnReleased()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_DetailPanel_Base:BindEvent_Btn_Undo_Btn_Click_OnReleased Please override this function on Controller")
end

function c_UMG_ClueBoardNew_DetailPanel_Base:BindEvent_Btn_Undo_Btn_Click_OnPressed()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_DetailPanel_Base:BindEvent_Btn_Undo_Btn_Click_OnPressed Please override this function on Controller")
end

function c_UMG_ClueBoardNew_DetailPanel_Base:BindEvent_Btn_Undo_SPTxt_Content_OnHyperLinkClicked()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_DetailPanel_Base:BindEvent_Btn_Undo_SPTxt_Content_OnHyperLinkClicked Please override this function on Controller")
end

function c_UMG_ClueBoardNew_DetailPanel_Base:BindEvent_SPTxt_Tups_OnHyperLinkClicked()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_DetailPanel_Base:BindEvent_SPTxt_Tups_OnHyperLinkClicked Please override this function on Controller")
end

function c_UMG_ClueBoardNew_DetailPanel_Base:BindEvent_UniFallView_VideoList_BP_OnListInitFinished()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_DetailPanel_Base:BindEvent_UniFallView_VideoList_BP_OnListInitFinished Please override this function on Controller")
end

function c_UMG_ClueBoardNew_DetailPanel_Base:BindEvent_UniFallView_VideoList_BP_OnEntryReleased()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_DetailPanel_Base:BindEvent_UniFallView_VideoList_BP_OnEntryReleased Please override this function on Controller")
end

function c_UMG_ClueBoardNew_DetailPanel_Base:BindEvent_UniFallView_VideoList_BP_OnEntryInitialized()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_DetailPanel_Base:BindEvent_UniFallView_VideoList_BP_OnEntryInitialized Please override this function on Controller")
end

function c_UMG_ClueBoardNew_DetailPanel_Base:BindEvent_RichTxt_describe_OnHyperLinkClicked()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_DetailPanel_Base:BindEvent_RichTxt_describe_OnHyperLinkClicked Please override this function on Controller")
end

function c_UMG_ClueBoardNew_DetailPanel_Base:BindEvent_SPScrollBox_Text_OnScrollBarVisibilityChanged()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_DetailPanel_Base:BindEvent_SPScrollBox_Text_OnScrollBarVisibilityChanged Please override this function on Controller")
end

function c_UMG_ClueBoardNew_DetailPanel_Base:BindEvent_SPScrollBox_Text_OnUserScrolled()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_DetailPanel_Base:BindEvent_SPScrollBox_Text_OnUserScrolled Please override this function on Controller")
end

function c_UMG_ClueBoardNew_DetailPanel_Base:BindEvent_Txt_Title_OnHyperLinkClicked()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_DetailPanel_Base:BindEvent_Txt_Title_OnHyperLinkClicked Please override this function on Controller")
end

function c_UMG_ClueBoardNew_DetailPanel_Base:BindEvent_Button_GamePad_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_DetailPanel_Base:BindEvent_Button_GamePad_OnUnhovered Please override this function on Controller")
end

function c_UMG_ClueBoardNew_DetailPanel_Base:BindEvent_Button_GamePad_OnHovered()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_DetailPanel_Base:BindEvent_Button_GamePad_OnHovered Please override this function on Controller")
end

function c_UMG_ClueBoardNew_DetailPanel_Base:BindEvent_Button_GamePad_OnReleased()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_DetailPanel_Base:BindEvent_Button_GamePad_OnReleased Please override this function on Controller")
end

function c_UMG_ClueBoardNew_DetailPanel_Base:BindEvent_Button_GamePad_OnPressed()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_DetailPanel_Base:BindEvent_Button_GamePad_OnPressed Please override this function on Controller")
end

function c_UMG_ClueBoardNew_DetailPanel_Base:BindEvent_Button_GamePad_OnClicked()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_DetailPanel_Base:BindEvent_Button_GamePad_OnClicked Please override this function on Controller")
end

function c_UMG_ClueBoardNew_DetailPanel_Base:BindEvent_SPTxt_Tag_OnHyperLinkClicked()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_DetailPanel_Base:BindEvent_SPTxt_Tag_OnHyperLinkClicked Please override this function on Controller")
end

return c_UMG_ClueBoardNew_DetailPanel_Base
