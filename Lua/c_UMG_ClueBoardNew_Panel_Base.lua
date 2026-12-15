local c_UMG_ClueBoardNew_Panel_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_ClueBoardNew_Panel_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Common_Top_WBP_Common_Title_Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_UMG_Common_TopInfo_Group_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_DeductionBack_Switcher_Icon_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Btn_DeductionBack_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_DeductionBack_UMG_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_DeductionBack_Txt_Content_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_DeductionBack_Btn_ClickArea_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_DeductionBack_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_ClueBase_Txt_ClueBaseTitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_ClueBase_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_ClueBase_UMG_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_ClueBase_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Panel_Review_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Review_Txt_Content_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Review_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Review_UMG_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Review_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_EndingProgress_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_EndingProgress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HorizontalBox_Reward_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ClueBoardNew_RewardBtn_Txt_Content_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_ClueBoardNew_RewardBtn_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_ClueBoardNew_RewardBtn_UMG_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Txt_Content_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ZoomBar_Panel_Slider_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ZoomBar_Progress_Settings_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    ZoomBar_Progress_Settings_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ZoomBar_SPSlider_Settings_Value = _SP.CommonDefine.WidgetLuaBindingType.float,
    ZoomBar_Btn_ZoomOut_Switcher_Platform_Left_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    ZoomBar_Btn_ZoomOut_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ZoomBar_Btn_ZoomOut_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ZoomBar_Btn_ZoomIn_Switcher_Platform_Left_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    ZoomBar_Btn_ZoomIn_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ZoomBar_Btn_ZoomIn_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ZoomBar_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CaseTitle_Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CaseTitle_UMG_ClueBoardNew_CaseTitleBtn_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CaseTitle_UMG_ClueBoardNew_CaseTitleBtn_UMG_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CaseTitle_Txt_Content_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Slot_RollBackShow_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    MoviePlayerPanel_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Panel_StagrClear_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Tips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_Img_Bg_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_Common_Top_Img_Bg_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Common_Top_Img_Bg_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_Img_Bg_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Top_Img_Bg_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_Img_Bg_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Top_Img_Bg_Line_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_Common_Top_Img_Bg_Line_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Common_Top_Img_Bg_Line_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_Img_Bg_Line_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Top_Img_Bg_Line_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_Img_Bg_Line_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Top_WBP_Common_Title_Img_Icon_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_Common_Top_WBP_Common_Title_Img_Icon_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Common_Top_WBP_Common_Title_Img_Icon_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_WBP_Common_Title_Img_Icon_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Top_WBP_Common_Title_Img_Icon_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_WBP_Common_Title_Img_Icon_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Top_WBP_Common_Title_Size_Title_WidthOverride = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Top_WBP_Common_Title_Size_Title_HeightOverride = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Top_WBP_Common_Title_Size_Title_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_WBP_Common_Title_Size_Title_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Top_WBP_Common_Title_Size_Title_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_WBP_Common_Title_Size_Title_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Top_WBP_Common_Title_Txt_Title_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    UMG_Common_Top_WBP_Common_Title_Txt_Title_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Top_WBP_Common_Title_Txt_Title_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_WBP_Common_Title_Txt_Title_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Top_WBP_Common_Title_Txt_Title_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_WBP_Common_Title_Txt_Title_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Top_WBP_Common_Title_Txt_System_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Top_WBP_Common_Title_Txt_System_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Top_WBP_Common_Title_Txt_System_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Top_WBP_Common_Title_Txt_System_ShrinkWrapWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Top_WBP_Common_Title_Txt_System_Justification = _SP.CommonDefine.WidgetLuaBindingType.ETextJustifyType,
    UMG_Common_Top_WBP_Common_Title_Txt_System_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_WBP_Common_Title_Txt_System_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_WBP_Common_Title_Txt_System_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Top_WBP_Common_Title_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_WBP_Common_Title_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_WBP_Common_Title_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_WBP_Common_Title_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_WBP_Common_Title_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_WBP_Common_Title_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Top_WBP_Common_Title_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_WBP_Common_Title_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Top_Slot_TabPC_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_Slot_TabPC_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Top_Slot_TabPC_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_Slot_TabPC_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_Panel_Progress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_Panel_Progress_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_Panel_Progress_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_Img_Progress_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_Img_Progress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_Img_Progress_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_Img_Progress_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_Txt_Key_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_Txt_Key_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_Txt_Key_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_Txt_Key_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_Txt_Key_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_Panel_Progress_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_Img_Progress_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_Img_Progress_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_Txt_Key_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Focus_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Focus_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Focus_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Focus_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Focus_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Focus_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Focus_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Focus_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Focus_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Focus_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Hover_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Hover_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Hover_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Hover_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Hover_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Hover_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Hover_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Hover_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Hover_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Hover_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Btn_ClickArea_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Btn_ClickArea_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Btn_ClickArea_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Btn_ClickArea_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Btn_ClickArea_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Focus_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Focus_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Focus_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Focus_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Focus_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Focus_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Focus_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Focus_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Focus_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Focus_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Text_Info_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Text_Info_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Text_Info_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Text_Info_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Text_Info_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Btn_Info_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Btn_Info_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Btn_Info_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Btn_Info_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Text_Info_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Btn_Info_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Top_UMG_Common_TopInfo_Group_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_Common_Top_UMG_Common_TopInfo_Group_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_UMG_Common_TopInfo_Group_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    UMG_Common_Top_Btn_Home_Btn_ClickArea_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_Btn_Home_Btn_ClickArea_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_Common_Top_Btn_Home_Btn_ClickArea_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_Btn_Home_Btn_ClickArea_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Top_Btn_Home_Btn_ClickArea_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Top_Btn_Home_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_Btn_Home_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Top_Btn_Home_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_Btn_Home_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_Wgs_Function_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_Wgs_Function_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_Wgs_Function_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_Wgs_Function_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_Img_Return_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_Img_Return_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_Img_Return_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_Img_Return_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_Img_Return_Hover_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_Img_Return_Hover_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_Img_Return_Hover_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_Img_Return_Hover_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_Btn_ClickArea_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_Btn_ClickArea_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_Btn_ClickArea_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_Btn_ClickArea_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_Wgs_Function_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_Img_Return_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_Img_Return_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_Img_Return_Hover_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_Img_Return_Hover_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_Btn_ClickArea_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Top_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Top_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Top_Btn_Home_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    UMG_Common_Top_Btn_Home_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_Btn_Home_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_Btn_Home_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_Btn_Home_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_Btn_Home_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_Btn_Home_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_Common_Top_Btn_Home_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_Btn_Home_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_Btn_Home_InputPrompt_Home_Txt_Key_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Top_Btn_Home_InputPrompt_Home_Img_Progress_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Top_Btn_Home_InputPrompt_Home_Img_Progress_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Common_Top_Btn_Home_InputPrompt_Home_Panel_Progress_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Top_Btn_Home_InputPrompt_Home_Txt_Key_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_Btn_Home_InputPrompt_Home_Txt_Key_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_Btn_Home_InputPrompt_Home_Txt_Key_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Top_Btn_Home_InputPrompt_Home_Txt_Key_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Top_Btn_Home_InputPrompt_Home_Txt_Key_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Top_Btn_Home_InputPrompt_Home_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_Btn_Home_InputPrompt_Home_Img_Progress_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_Btn_Home_InputPrompt_Home_Img_Progress_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Top_Btn_Home_InputPrompt_Home_Img_Progress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_Btn_Home_InputPrompt_Home_Img_Progress_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_Common_Top_Btn_Home_InputPrompt_Home_Panel_Progress_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_Btn_Home_InputPrompt_Home_Panel_Progress_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Top_Btn_Home_InputPrompt_Home_Panel_Progress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_Btn_Home_InputPrompt_Home_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    UMG_Common_Top_Btn_Home_InputPrompt_Home_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_Btn_Home_InputPrompt_Home_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_Btn_Home_InputPrompt_Home_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_Btn_Home_InputPrompt_Home_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_Btn_Home_InputPrompt_Home_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_Btn_Home_InputPrompt_Home_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_Btn_Home_InputPrompt_Home_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_Common_Top_Btn_Home_InputPrompt_Home_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_Btn_Home_InputPrompt_Home_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Img_Frame_Top_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Img_Frame_Top_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Img_Frame_Top_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Frame_Top_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Img_Frame_Top_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Img_Frame_Top_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Panel_StagrClear_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Panel_StagrClear_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Panel_StagrClear_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_Title_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_Title_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Title_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Title_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Title_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_Title_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_Tips_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_Tips_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Tips_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Tips_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Tips_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_Tips_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Img_Frame_Bottom_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Img_Frame_Bottom_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Img_Frame_Bottom_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Frame_Bottom_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Img_Frame_Bottom_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Img_Frame_Bottom_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_DeductionBack_Img_BG_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Btn_DeductionBack_Img_BG_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Btn_DeductionBack_Img_BG_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_DeductionBack_Img_BG_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_DeductionBack_Img_BG_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_DeductionBack_Img_BG_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_DeductionBack_Switcher_Icon_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_DeductionBack_Switcher_Icon_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_DeductionBack_Switcher_Icon_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_DeductionBack_Switcher_Icon_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_DeductionBack_Txt_Content_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Btn_DeductionBack_Txt_Content_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_DeductionBack_Txt_Content_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_DeductionBack_Txt_Content_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_DeductionBack_Txt_Content_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_DeductionBack_Txt_Content_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_DeductionBack_Btn_ClickArea_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Btn_DeductionBack_Btn_ClickArea_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_DeductionBack_Btn_ClickArea_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_DeductionBack_Btn_ClickArea_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_DeductionBack_UMG_Common_RedDot_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_DeductionBack_UMG_Common_RedDot_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_DeductionBack_UMG_Common_RedDot_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_DeductionBack_UMG_Common_RedDot_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_DeductionBack_UMG_InputPrompt_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_DeductionBack_UMG_InputPrompt_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_DeductionBack_UMG_InputPrompt_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Btn_DeductionBack_UMG_InputPrompt_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_DeductionBack_UMG_InputPrompt_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_DeductionBack_UMG_InputPrompt_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_DeductionBack_UMG_InputPrompt_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_DeductionBack_UMG_InputPrompt_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    Btn_DeductionBack_UMG_InputPrompt_Panel_Progress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_DeductionBack_UMG_InputPrompt_Panel_Progress_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_DeductionBack_UMG_InputPrompt_Panel_Progress_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_DeductionBack_UMG_InputPrompt_Img_Progress_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Btn_DeductionBack_UMG_InputPrompt_Img_Progress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_DeductionBack_UMG_InputPrompt_Img_Progress_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_DeductionBack_UMG_InputPrompt_Img_Progress_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_DeductionBack_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_DeductionBack_UMG_InputPrompt_Txt_Key_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_DeductionBack_UMG_InputPrompt_Txt_Key_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_DeductionBack_UMG_InputPrompt_Txt_Key_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_DeductionBack_UMG_InputPrompt_Txt_Key_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_DeductionBack_UMG_InputPrompt_Txt_Key_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_DeductionBack_UMG_InputPrompt_Panel_Progress_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_DeductionBack_UMG_InputPrompt_Img_Progress_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Btn_DeductionBack_UMG_InputPrompt_Img_Progress_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_DeductionBack_UMG_InputPrompt_Txt_Key_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_DeductionBack_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_DeductionBack_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_DeductionBack_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_DeductionBack_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_DeductionBack_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_DeductionBack_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_DeductionBack_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_ClueBase_Panel_Root_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_ClueBase_Panel_Root_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_ClueBase_Panel_Root_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_ClueBase_Panel_Root_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_ClueBase_Txt_ClueBaseTitle_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Btn_ClueBase_Txt_ClueBaseTitle_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_ClueBase_Txt_ClueBaseTitle_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_ClueBase_Txt_ClueBaseTitle_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_ClueBase_Txt_ClueBaseTitle_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_ClueBase_Txt_ClueBaseTitle_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_ClueBase_UMG_InputPrompt_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_ClueBase_UMG_InputPrompt_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_ClueBase_UMG_InputPrompt_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Btn_ClueBase_UMG_InputPrompt_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_ClueBase_UMG_InputPrompt_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_ClueBase_UMG_InputPrompt_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_ClueBase_UMG_InputPrompt_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_ClueBase_UMG_InputPrompt_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    Btn_ClueBase_UMG_InputPrompt_Panel_Progress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_ClueBase_UMG_InputPrompt_Panel_Progress_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_ClueBase_UMG_InputPrompt_Panel_Progress_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_ClueBase_UMG_InputPrompt_Img_Progress_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Btn_ClueBase_UMG_InputPrompt_Img_Progress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_ClueBase_UMG_InputPrompt_Img_Progress_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_ClueBase_UMG_InputPrompt_Img_Progress_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_ClueBase_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_ClueBase_UMG_InputPrompt_Txt_Key_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_ClueBase_UMG_InputPrompt_Txt_Key_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_ClueBase_UMG_InputPrompt_Txt_Key_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_ClueBase_UMG_InputPrompt_Txt_Key_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_ClueBase_UMG_InputPrompt_Txt_Key_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_ClueBase_UMG_InputPrompt_Panel_Progress_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_ClueBase_UMG_InputPrompt_Img_Progress_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Btn_ClueBase_UMG_InputPrompt_Img_Progress_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_ClueBase_UMG_InputPrompt_Txt_Key_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_ClueBase_Btn_ClickArea_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_ClueBase_Btn_ClickArea_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Btn_ClueBase_Btn_ClickArea_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_ClueBase_Btn_ClickArea_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_ClueBase_Btn_ClickArea_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_ClueBase_UMG_Common_RedDot_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_ClueBase_UMG_Common_RedDot_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_ClueBase_UMG_Common_RedDot_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_ClueBase_UMG_Common_RedDot_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_ClueBase_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_ClueBase_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_ClueBase_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_ClueBase_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_ClueBase_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_ClueBase_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_ClueBase_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Panel_Review_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Panel_Review_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Panel_Review_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Review_Img_BG_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Btn_Review_Img_BG_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Btn_Review_Img_BG_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Review_Img_BG_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Review_Img_BG_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Review_Img_BG_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Review_Img_Icon_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Btn_Review_Img_Icon_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Btn_Review_Img_Icon_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Review_Img_Icon_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Review_Img_Icon_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Review_Img_Icon_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Review_Txt_Content_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Btn_Review_Txt_Content_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Review_Txt_Content_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Review_Txt_Content_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Review_Txt_Content_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Review_Txt_Content_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Review_Btn_ClickArea_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Review_Btn_ClickArea_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Btn_Review_Btn_ClickArea_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Review_Btn_ClickArea_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Review_Btn_ClickArea_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Review_UMG_InputPrompt_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Review_UMG_InputPrompt_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Review_UMG_InputPrompt_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Btn_Review_UMG_InputPrompt_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Review_UMG_InputPrompt_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Review_UMG_InputPrompt_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Review_UMG_InputPrompt_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Review_UMG_InputPrompt_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    Btn_Review_UMG_InputPrompt_Panel_Progress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Review_UMG_InputPrompt_Panel_Progress_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Review_UMG_InputPrompt_Panel_Progress_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Review_UMG_InputPrompt_Img_Progress_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Btn_Review_UMG_InputPrompt_Img_Progress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Review_UMG_InputPrompt_Img_Progress_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Review_UMG_InputPrompt_Img_Progress_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Review_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Review_UMG_InputPrompt_Txt_Key_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Review_UMG_InputPrompt_Txt_Key_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Review_UMG_InputPrompt_Txt_Key_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Review_UMG_InputPrompt_Txt_Key_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Review_UMG_InputPrompt_Txt_Key_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Review_UMG_InputPrompt_Panel_Progress_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Review_UMG_InputPrompt_Img_Progress_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Btn_Review_UMG_InputPrompt_Img_Progress_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Review_UMG_InputPrompt_Txt_Key_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Review_UMG_Common_RedDot_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Review_UMG_Common_RedDot_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Review_UMG_Common_RedDot_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Review_UMG_Common_RedDot_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Review_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Review_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Review_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Review_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Review_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Review_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Review_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_EndingProgress_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_EndingProgress_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_EndingProgress_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_EndingProgress_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_EndingProgress_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    HorizontalBox_Reward_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    HorizontalBox_Reward_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    HorizontalBox_Reward_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_ClueBoardNew_RewardBtn_Txt_Content_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    UMG_ClueBoardNew_RewardBtn_Txt_Content_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_RewardBtn_Txt_Content_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ClueBoardNew_RewardBtn_Txt_Content_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_RewardBtn_Txt_Content_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_RewardBtn_Txt_Content_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_ClueBoardNew_RewardBtn_UMG_Common_RedDot_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ClueBoardNew_RewardBtn_UMG_Common_RedDot_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_RewardBtn_UMG_Common_RedDot_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_RewardBtn_UMG_Common_RedDot_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_ClueBoardNew_RewardBtn_UMG_InputPrompt_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_RewardBtn_UMG_InputPrompt_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_RewardBtn_UMG_InputPrompt_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_ClueBoardNew_RewardBtn_UMG_InputPrompt_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_RewardBtn_UMG_InputPrompt_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_RewardBtn_UMG_InputPrompt_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_RewardBtn_UMG_InputPrompt_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_RewardBtn_UMG_InputPrompt_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    UMG_ClueBoardNew_RewardBtn_UMG_InputPrompt_Panel_Progress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ClueBoardNew_RewardBtn_UMG_InputPrompt_Panel_Progress_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_RewardBtn_UMG_InputPrompt_Panel_Progress_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_RewardBtn_UMG_InputPrompt_Img_Progress_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_ClueBoardNew_RewardBtn_UMG_InputPrompt_Img_Progress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ClueBoardNew_RewardBtn_UMG_InputPrompt_Img_Progress_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_RewardBtn_UMG_InputPrompt_Img_Progress_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_RewardBtn_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_ClueBoardNew_RewardBtn_UMG_InputPrompt_Txt_Key_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_RewardBtn_UMG_InputPrompt_Txt_Key_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_RewardBtn_UMG_InputPrompt_Txt_Key_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_RewardBtn_UMG_InputPrompt_Txt_Key_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ClueBoardNew_RewardBtn_UMG_InputPrompt_Txt_Key_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_RewardBtn_UMG_InputPrompt_Panel_Progress_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_ClueBoardNew_RewardBtn_UMG_InputPrompt_Img_Progress_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_ClueBoardNew_RewardBtn_UMG_InputPrompt_Img_Progress_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_ClueBoardNew_RewardBtn_UMG_InputPrompt_Txt_Key_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_ClueBoardNew_RewardBtn_UMG_Common_Hover_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_RewardBtn_UMG_Common_Hover_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_RewardBtn_UMG_Common_Hover_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_ClueBoardNew_RewardBtn_UMG_Common_Hover_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_ClueBoardNew_RewardBtn_UMG_Common_Hover_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ClueBoardNew_RewardBtn_UMG_Common_Hover_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_RewardBtn_UMG_Common_Hover_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_RewardBtn_UMG_Common_Hover_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_RewardBtn_UMG_Common_Hover_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_RewardBtn_UMG_Common_Hover_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    UMG_ClueBoardNew_RewardBtn_Img_Press_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_ClueBoardNew_RewardBtn_Img_Press_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_ClueBoardNew_RewardBtn_Img_Press_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ClueBoardNew_RewardBtn_Img_Press_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_RewardBtn_Img_Press_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_RewardBtn_Img_Press_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_ClueBoardNew_RewardBtn_Btn_ClickArea_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_RewardBtn_Btn_ClickArea_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_ClueBoardNew_RewardBtn_Btn_ClickArea_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ClueBoardNew_RewardBtn_Btn_ClickArea_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_RewardBtn_Btn_ClickArea_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_ClueBoardNew_RewardBtn_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_RewardBtn_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_RewardBtn_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_RewardBtn_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_RewardBtn_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ClueBoardNew_RewardBtn_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_RewardBtn_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_RewardBtn_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Txt_Content_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Txt_Content_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Txt_Content_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Txt_Content_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Txt_Content_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Txt_Content_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    ZoomBar_Panel_Slider_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    ZoomBar_Panel_Slider_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ZoomBar_Panel_Slider_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    ZoomBar_Progress_Settings_FillColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    ZoomBar_Progress_Settings_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    ZoomBar_Progress_Settings_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ZoomBar_Progress_Settings_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    ZoomBar_SPSlider_Settings_MinValue = _SP.CommonDefine.WidgetLuaBindingType.float,
    ZoomBar_SPSlider_Settings_MaxValue = _SP.CommonDefine.WidgetLuaBindingType.float,
    ZoomBar_SPSlider_Settings_SliderBarColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    ZoomBar_SPSlider_Settings_SliderHandleColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    ZoomBar_SPSlider_Settings_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ZoomBar_SPSlider_Settings_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    ZoomBar_SPSlider_Settings_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ZoomBar_SPSlider_Settings_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    ZoomBar_Btn_ZoomOut_Switcher_Platform_Left_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ZoomBar_Btn_ZoomOut_Switcher_Platform_Left_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    ZoomBar_Btn_ZoomOut_Switcher_Platform_Left_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ZoomBar_Btn_ZoomOut_Switcher_Platform_Left_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    ZoomBar_Btn_ZoomOut_Img_Hover_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    ZoomBar_Btn_ZoomOut_Img_Hover_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    ZoomBar_Btn_ZoomOut_Img_Hover_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ZoomBar_Btn_ZoomOut_Img_Hover_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    ZoomBar_Btn_ZoomOut_Img_Hover_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ZoomBar_Btn_ZoomOut_Img_Hover_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    ZoomBar_Btn_ZoomOut_Btn_ClickArea_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ZoomBar_Btn_ZoomOut_Btn_ClickArea_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    ZoomBar_Btn_ZoomOut_Btn_ClickArea_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ZoomBar_Btn_ZoomOut_Btn_ClickArea_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    ZoomBar_Btn_ZoomOut_Btn_ClickArea_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    ZoomBar_Btn_ZoomOut_Switcher_ZoomIcon_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ZoomBar_Btn_ZoomOut_Switcher_ZoomIcon_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    ZoomBar_Btn_ZoomOut_Switcher_ZoomIcon_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ZoomBar_Btn_ZoomOut_Switcher_ZoomIcon_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    ZoomBar_Btn_ZoomOut_Switcher_ZoomIcon_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    ZoomBar_Btn_ZoomOut_Img_ZoomIn_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    ZoomBar_Btn_ZoomOut_Img_ZoomIn_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    ZoomBar_Btn_ZoomOut_Img_ZoomIn_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ZoomBar_Btn_ZoomOut_Img_ZoomIn_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    ZoomBar_Btn_ZoomOut_Img_ZoomIn_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ZoomBar_Btn_ZoomOut_Img_ZoomIn_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    ZoomBar_Btn_ZoomOut_Img_ZoomOut_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    ZoomBar_Btn_ZoomOut_Img_ZoomOut_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    ZoomBar_Btn_ZoomOut_Img_ZoomOut_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ZoomBar_Btn_ZoomOut_Img_ZoomOut_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    ZoomBar_Btn_ZoomOut_Img_ZoomOut_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ZoomBar_Btn_ZoomOut_Img_ZoomOut_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    ZoomBar_Btn_ZoomOut_UMG_InputPrompt_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ZoomBar_Btn_ZoomOut_UMG_InputPrompt_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ZoomBar_Btn_ZoomOut_UMG_InputPrompt_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    ZoomBar_Btn_ZoomOut_UMG_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ZoomBar_Btn_ZoomOut_UMG_InputPrompt_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ZoomBar_Btn_ZoomOut_UMG_InputPrompt_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ZoomBar_Btn_ZoomOut_UMG_InputPrompt_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ZoomBar_Btn_ZoomOut_UMG_InputPrompt_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ZoomBar_Btn_ZoomOut_UMG_InputPrompt_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    ZoomBar_Btn_ZoomOut_UMG_InputPrompt_Panel_Progress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ZoomBar_Btn_ZoomOut_UMG_InputPrompt_Panel_Progress_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    ZoomBar_Btn_ZoomOut_UMG_InputPrompt_Panel_Progress_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ZoomBar_Btn_ZoomOut_UMG_InputPrompt_Img_Progress_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    ZoomBar_Btn_ZoomOut_UMG_InputPrompt_Img_Progress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ZoomBar_Btn_ZoomOut_UMG_InputPrompt_Img_Progress_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    ZoomBar_Btn_ZoomOut_UMG_InputPrompt_Img_Progress_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ZoomBar_Btn_ZoomOut_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ZoomBar_Btn_ZoomOut_UMG_InputPrompt_Txt_Key_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    ZoomBar_Btn_ZoomOut_UMG_InputPrompt_Txt_Key_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    ZoomBar_Btn_ZoomOut_UMG_InputPrompt_Txt_Key_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    ZoomBar_Btn_ZoomOut_UMG_InputPrompt_Txt_Key_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ZoomBar_Btn_ZoomOut_UMG_InputPrompt_Txt_Key_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ZoomBar_Btn_ZoomOut_UMG_InputPrompt_Panel_Progress_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    ZoomBar_Btn_ZoomOut_UMG_InputPrompt_Img_Progress_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    ZoomBar_Btn_ZoomOut_UMG_InputPrompt_Img_Progress_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    ZoomBar_Btn_ZoomOut_UMG_InputPrompt_Txt_Key_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    ZoomBar_Btn_ZoomOut_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ZoomBar_Btn_ZoomOut_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ZoomBar_Btn_ZoomOut_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ZoomBar_Btn_ZoomOut_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ZoomBar_Btn_ZoomOut_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    ZoomBar_Btn_ZoomOut_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ZoomBar_Btn_ZoomOut_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    ZoomBar_Btn_ZoomIn_Switcher_Platform_Left_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ZoomBar_Btn_ZoomIn_Switcher_Platform_Left_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    ZoomBar_Btn_ZoomIn_Switcher_Platform_Left_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ZoomBar_Btn_ZoomIn_Switcher_Platform_Left_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    ZoomBar_Btn_ZoomIn_Img_Hover_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    ZoomBar_Btn_ZoomIn_Img_Hover_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    ZoomBar_Btn_ZoomIn_Img_Hover_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ZoomBar_Btn_ZoomIn_Img_Hover_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    ZoomBar_Btn_ZoomIn_Img_Hover_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ZoomBar_Btn_ZoomIn_Img_Hover_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    ZoomBar_Btn_ZoomIn_Btn_ClickArea_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ZoomBar_Btn_ZoomIn_Btn_ClickArea_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    ZoomBar_Btn_ZoomIn_Btn_ClickArea_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ZoomBar_Btn_ZoomIn_Btn_ClickArea_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    ZoomBar_Btn_ZoomIn_Btn_ClickArea_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    ZoomBar_Btn_ZoomIn_Switcher_ZoomIcon_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ZoomBar_Btn_ZoomIn_Switcher_ZoomIcon_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    ZoomBar_Btn_ZoomIn_Switcher_ZoomIcon_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ZoomBar_Btn_ZoomIn_Switcher_ZoomIcon_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    ZoomBar_Btn_ZoomIn_Switcher_ZoomIcon_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    ZoomBar_Btn_ZoomIn_Img_ZoomIn_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    ZoomBar_Btn_ZoomIn_Img_ZoomIn_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    ZoomBar_Btn_ZoomIn_Img_ZoomIn_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ZoomBar_Btn_ZoomIn_Img_ZoomIn_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    ZoomBar_Btn_ZoomIn_Img_ZoomIn_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ZoomBar_Btn_ZoomIn_Img_ZoomIn_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    ZoomBar_Btn_ZoomIn_Img_ZoomOut_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    ZoomBar_Btn_ZoomIn_Img_ZoomOut_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    ZoomBar_Btn_ZoomIn_Img_ZoomOut_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ZoomBar_Btn_ZoomIn_Img_ZoomOut_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    ZoomBar_Btn_ZoomIn_Img_ZoomOut_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ZoomBar_Btn_ZoomIn_Img_ZoomOut_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    ZoomBar_Btn_ZoomIn_UMG_InputPrompt_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ZoomBar_Btn_ZoomIn_UMG_InputPrompt_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ZoomBar_Btn_ZoomIn_UMG_InputPrompt_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    ZoomBar_Btn_ZoomIn_UMG_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ZoomBar_Btn_ZoomIn_UMG_InputPrompt_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ZoomBar_Btn_ZoomIn_UMG_InputPrompt_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ZoomBar_Btn_ZoomIn_UMG_InputPrompt_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ZoomBar_Btn_ZoomIn_UMG_InputPrompt_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ZoomBar_Btn_ZoomIn_UMG_InputPrompt_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    ZoomBar_Btn_ZoomIn_UMG_InputPrompt_Panel_Progress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ZoomBar_Btn_ZoomIn_UMG_InputPrompt_Panel_Progress_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    ZoomBar_Btn_ZoomIn_UMG_InputPrompt_Panel_Progress_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ZoomBar_Btn_ZoomIn_UMG_InputPrompt_Img_Progress_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    ZoomBar_Btn_ZoomIn_UMG_InputPrompt_Img_Progress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ZoomBar_Btn_ZoomIn_UMG_InputPrompt_Img_Progress_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    ZoomBar_Btn_ZoomIn_UMG_InputPrompt_Img_Progress_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ZoomBar_Btn_ZoomIn_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ZoomBar_Btn_ZoomIn_UMG_InputPrompt_Txt_Key_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    ZoomBar_Btn_ZoomIn_UMG_InputPrompt_Txt_Key_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    ZoomBar_Btn_ZoomIn_UMG_InputPrompt_Txt_Key_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    ZoomBar_Btn_ZoomIn_UMG_InputPrompt_Txt_Key_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ZoomBar_Btn_ZoomIn_UMG_InputPrompt_Txt_Key_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ZoomBar_Btn_ZoomIn_UMG_InputPrompt_Panel_Progress_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    ZoomBar_Btn_ZoomIn_UMG_InputPrompt_Img_Progress_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    ZoomBar_Btn_ZoomIn_UMG_InputPrompt_Img_Progress_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    ZoomBar_Btn_ZoomIn_UMG_InputPrompt_Txt_Key_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    ZoomBar_Btn_ZoomIn_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ZoomBar_Btn_ZoomIn_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ZoomBar_Btn_ZoomIn_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ZoomBar_Btn_ZoomIn_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ZoomBar_Btn_ZoomIn_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    ZoomBar_Btn_ZoomIn_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ZoomBar_Btn_ZoomIn_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    ZoomBar_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ZoomBar_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ZoomBar_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ZoomBar_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ZoomBar_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    ZoomBar_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ZoomBar_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    CaseTitle_Img_TitleIcon_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    CaseTitle_Img_TitleIcon_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    CaseTitle_Img_TitleIcon_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CaseTitle_Img_TitleIcon_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    CaseTitle_Img_TitleIcon_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    CaseTitle_Img_TitleIcon_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    CaseTitle_Vertical_Title_Txt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CaseTitle_Vertical_Title_Txt_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    CaseTitle_Vertical_Title_Txt_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    CaseTitle_Vertical_Title_Txt_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    CaseTitle_Txt_Title_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    CaseTitle_Txt_Title_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    CaseTitle_Txt_Title_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CaseTitle_Txt_Title_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    CaseTitle_Txt_Title_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    CaseTitle_Txt_Title_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    CaseTitle_UMG_ClueBoardNew_CaseTitleBtn_Img_Icon_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    CaseTitle_UMG_ClueBoardNew_CaseTitleBtn_Img_Icon_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    CaseTitle_UMG_ClueBoardNew_CaseTitleBtn_Img_Icon_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CaseTitle_UMG_ClueBoardNew_CaseTitleBtn_Img_Icon_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    CaseTitle_UMG_ClueBoardNew_CaseTitleBtn_Img_Icon_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    CaseTitle_UMG_ClueBoardNew_CaseTitleBtn_Img_Icon_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    CaseTitle_UMG_ClueBoardNew_CaseTitleBtn_Btn_ClickArea_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    CaseTitle_UMG_ClueBoardNew_CaseTitleBtn_Btn_ClickArea_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    CaseTitle_UMG_ClueBoardNew_CaseTitleBtn_Btn_ClickArea_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CaseTitle_UMG_ClueBoardNew_CaseTitleBtn_Btn_ClickArea_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    CaseTitle_UMG_ClueBoardNew_CaseTitleBtn_Btn_ClickArea_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    CaseTitle_UMG_ClueBoardNew_CaseTitleBtn_UMG_InputPrompt_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    CaseTitle_UMG_ClueBoardNew_CaseTitleBtn_UMG_InputPrompt_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    CaseTitle_UMG_ClueBoardNew_CaseTitleBtn_UMG_InputPrompt_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    CaseTitle_UMG_ClueBoardNew_CaseTitleBtn_UMG_InputPrompt_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    CaseTitle_UMG_ClueBoardNew_CaseTitleBtn_UMG_InputPrompt_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    CaseTitle_UMG_ClueBoardNew_CaseTitleBtn_UMG_InputPrompt_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    CaseTitle_UMG_ClueBoardNew_CaseTitleBtn_UMG_InputPrompt_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    CaseTitle_UMG_ClueBoardNew_CaseTitleBtn_UMG_InputPrompt_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    CaseTitle_UMG_ClueBoardNew_CaseTitleBtn_UMG_InputPrompt_Panel_Progress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CaseTitle_UMG_ClueBoardNew_CaseTitleBtn_UMG_InputPrompt_Panel_Progress_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    CaseTitle_UMG_ClueBoardNew_CaseTitleBtn_UMG_InputPrompt_Panel_Progress_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    CaseTitle_UMG_ClueBoardNew_CaseTitleBtn_UMG_InputPrompt_Img_Progress_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    CaseTitle_UMG_ClueBoardNew_CaseTitleBtn_UMG_InputPrompt_Img_Progress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CaseTitle_UMG_ClueBoardNew_CaseTitleBtn_UMG_InputPrompt_Img_Progress_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    CaseTitle_UMG_ClueBoardNew_CaseTitleBtn_UMG_InputPrompt_Img_Progress_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    CaseTitle_UMG_ClueBoardNew_CaseTitleBtn_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CaseTitle_UMG_ClueBoardNew_CaseTitleBtn_UMG_InputPrompt_Txt_Key_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    CaseTitle_UMG_ClueBoardNew_CaseTitleBtn_UMG_InputPrompt_Txt_Key_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    CaseTitle_UMG_ClueBoardNew_CaseTitleBtn_UMG_InputPrompt_Txt_Key_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    CaseTitle_UMG_ClueBoardNew_CaseTitleBtn_UMG_InputPrompt_Txt_Key_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CaseTitle_UMG_ClueBoardNew_CaseTitleBtn_UMG_InputPrompt_Txt_Key_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    CaseTitle_UMG_ClueBoardNew_CaseTitleBtn_UMG_InputPrompt_Panel_Progress_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    CaseTitle_UMG_ClueBoardNew_CaseTitleBtn_UMG_InputPrompt_Img_Progress_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    CaseTitle_UMG_ClueBoardNew_CaseTitleBtn_UMG_InputPrompt_Img_Progress_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    CaseTitle_UMG_ClueBoardNew_CaseTitleBtn_UMG_InputPrompt_Txt_Key_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    CaseTitle_UMG_ClueBoardNew_CaseTitleBtn_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    CaseTitle_UMG_ClueBoardNew_CaseTitleBtn_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    CaseTitle_UMG_ClueBoardNew_CaseTitleBtn_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    CaseTitle_UMG_ClueBoardNew_CaseTitleBtn_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    CaseTitle_UMG_ClueBoardNew_CaseTitleBtn_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CaseTitle_UMG_ClueBoardNew_CaseTitleBtn_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    CaseTitle_UMG_ClueBoardNew_CaseTitleBtn_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    CaseTitle_UMG_ClueBoardNew_CaseTitleBtn_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    CaseTitle_Txt_Content_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    CaseTitle_Txt_Content_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    CaseTitle_Txt_Content_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CaseTitle_Txt_Content_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    CaseTitle_Txt_Content_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    CaseTitle_Txt_Content_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    CaseTitle_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    CaseTitle_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    CaseTitle_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    CaseTitle_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    CaseTitle_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CaseTitle_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    CaseTitle_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    CaseTitle_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Slot_DetailRight_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_DetailRight_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Slot_DetailRight_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Slot_DetailRight_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Slot_Tips_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_Tips_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Slot_Tips_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Slot_Tips_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Locate_Hover_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Locate_Hover_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Locate_Hover_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Btn_Locate_Hover_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Locate_Hover_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Locate_Hover_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Locate_Hover_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Locate_Hover_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Locate_Hover_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Locate_Hover_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    Btn_Locate_Panel_Tag_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Locate_Panel_Tag_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Locate_Panel_Tag_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Locate_Panel_Tag_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Locate_Text_TagNum_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Locate_Text_TagNum_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Btn_Locate_Text_TagNum_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Locate_Text_TagNum_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Locate_Text_TagNum_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Locate_Text_TagNum_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Locate_Text_TagNum_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Locate_Btn_Click_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Locate_Btn_Click_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Btn_Locate_Btn_Click_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Locate_Btn_Click_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Locate_Btn_Click_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Locate_InputPrompt_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Locate_InputPrompt_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Locate_InputPrompt_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Btn_Locate_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Locate_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Locate_InputPrompt_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Locate_InputPrompt_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Locate_InputPrompt_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Locate_InputPrompt_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Locate_InputPrompt_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    Btn_Locate_InputPrompt_Panel_Progress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Locate_InputPrompt_Panel_Progress_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Locate_InputPrompt_Panel_Progress_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Locate_InputPrompt_Img_Progress_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Btn_Locate_InputPrompt_Img_Progress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Locate_InputPrompt_Img_Progress_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Locate_InputPrompt_Img_Progress_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Locate_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Locate_InputPrompt_Txt_Key_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Locate_InputPrompt_Txt_Key_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Locate_InputPrompt_Txt_Key_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Locate_InputPrompt_Txt_Key_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Locate_InputPrompt_Txt_Key_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Locate_InputPrompt_Panel_Progress_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Locate_InputPrompt_Img_Progress_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Btn_Locate_InputPrompt_Img_Progress_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Locate_InputPrompt_Txt_Key_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Locate_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Locate_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Locate_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Locate_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Locate_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Locate_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Locate_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Locate_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Img_CaseBg_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Img_CaseBg_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Img_CaseBg_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_CaseBg_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Img_CaseBg_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Img_CaseBg_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_CloseArea_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_CloseArea_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Btn_CloseArea_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_CloseArea_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_CloseArea_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Panel_ClueBoard_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Panel_ClueBoard_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Panel_ClueBoard_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Panel_ClueBoard_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Slot_RollBackShow_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Slot_RollBackShow_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Slot_RollBackShow_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Panel_StageClearBg_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Panel_StageClearBg_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Panel_StageClearBg_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Panel_StageClearBg_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Img_Frame_Left_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Img_Frame_Left_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Img_Frame_Left_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Frame_Left_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Img_Frame_Left_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Img_Frame_Left_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Img_Frame_Right_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Img_Frame_Right_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Img_Frame_Right_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Frame_Right_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Img_Frame_Right_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Img_Frame_Right_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Slot_TraceBackShow_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_TraceBackShow_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Slot_TraceBackShow_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Slot_TraceBackShow_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    MoviePlayerPanel_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    MoviePlayerPanel_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    MoviePlayerPanel_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Image_Mask_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Image_Mask_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Image_Mask_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Image_Mask_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Image_Mask_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Image_Mask_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle
  }
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_Panel_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_ClueBoardNew_Panel_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_Panel_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_ClueBoardNew_Panel_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_Panel_Base:OnShow Please override this function on Controller")
end

function c_UMG_ClueBoardNew_Panel_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_Panel_Base:OnHidden Please override this function on Controller")
end

function c_UMG_ClueBoardNew_Panel_Base:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_Panel_Base:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_ClueBoardNew_Panel_Base:BindEvent_Btn_DeductionBack_Btn_ClickArea_OnClicked()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_Panel_Base:BindEvent_Btn_DeductionBack_Btn_ClickArea_OnClicked Please override this function on Controller")
end

function c_UMG_ClueBoardNew_Panel_Base:BindEvent_Btn_ClueBase_Btn_ClickArea_OnClicked()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_Panel_Base:BindEvent_Btn_ClueBase_Btn_ClickArea_OnClicked Please override this function on Controller")
end

function c_UMG_ClueBoardNew_Panel_Base:BindEvent_Btn_Review_Btn_ClickArea_OnClicked()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_Panel_Base:BindEvent_Btn_Review_Btn_ClickArea_OnClicked Please override this function on Controller")
end

function c_UMG_ClueBoardNew_Panel_Base:BindEvent_ZoomBar_SPSlider_Settings_OnMouseCaptureEnd()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_Panel_Base:BindEvent_ZoomBar_SPSlider_Settings_OnMouseCaptureEnd Please override this function on Controller")
end

function c_UMG_ClueBoardNew_Panel_Base:BindEvent_ZoomBar_SPSlider_Settings_OnMouseCaptureBegin()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_Panel_Base:BindEvent_ZoomBar_SPSlider_Settings_OnMouseCaptureBegin Please override this function on Controller")
end

function c_UMG_ClueBoardNew_Panel_Base:BindEvent_UMG_ClueBoardNew_RewardBtn_Btn_ClickArea_OnClicked()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_Panel_Base:BindEvent_UMG_ClueBoardNew_RewardBtn_Btn_ClickArea_OnClicked Please override this function on Controller")
end

function c_UMG_ClueBoardNew_Panel_Base:BindEvent_ZoomBar_SPSlider_Settings_OnValueChanged()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_Panel_Base:BindEvent_ZoomBar_SPSlider_Settings_OnValueChanged Please override this function on Controller")
end

function c_UMG_ClueBoardNew_Panel_Base:BindEvent_ZoomBar_Btn_ZoomOut_Btn_ClickArea_OnClicked()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_Panel_Base:BindEvent_ZoomBar_Btn_ZoomOut_Btn_ClickArea_OnClicked Please override this function on Controller")
end

function c_UMG_ClueBoardNew_Panel_Base:BindEvent_ZoomBar_Btn_ZoomOut_Btn_ClickArea_OnPressed()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_Panel_Base:BindEvent_ZoomBar_Btn_ZoomOut_Btn_ClickArea_OnPressed Please override this function on Controller")
end

function c_UMG_ClueBoardNew_Panel_Base:BindEvent_ZoomBar_Btn_ZoomOut_Btn_ClickArea_OnReleased()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_Panel_Base:BindEvent_ZoomBar_Btn_ZoomOut_Btn_ClickArea_OnReleased Please override this function on Controller")
end

function c_UMG_ClueBoardNew_Panel_Base:BindEvent_ZoomBar_Btn_ZoomIn_Btn_ClickArea_OnClicked()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_Panel_Base:BindEvent_ZoomBar_Btn_ZoomIn_Btn_ClickArea_OnClicked Please override this function on Controller")
end

function c_UMG_ClueBoardNew_Panel_Base:BindEvent_ZoomBar_Btn_ZoomIn_Btn_ClickArea_OnPressed()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_Panel_Base:BindEvent_ZoomBar_Btn_ZoomIn_Btn_ClickArea_OnPressed Please override this function on Controller")
end

function c_UMG_ClueBoardNew_Panel_Base:BindEvent_ZoomBar_Btn_ZoomIn_Btn_ClickArea_OnReleased()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_Panel_Base:BindEvent_ZoomBar_Btn_ZoomIn_Btn_ClickArea_OnReleased Please override this function on Controller")
end

function c_UMG_ClueBoardNew_Panel_Base:BindEvent_CaseTitle_UMG_ClueBoardNew_CaseTitleBtn_Btn_ClickArea_OnClicked()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_Panel_Base:BindEvent_CaseTitle_UMG_ClueBoardNew_CaseTitleBtn_Btn_ClickArea_OnClicked Please override this function on Controller")
end

function c_UMG_ClueBoardNew_Panel_Base:BindEvent_Btn_CloseArea_OnClicked()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_Panel_Base:BindEvent_Btn_CloseArea_OnClicked Please override this function on Controller")
end

function c_UMG_ClueBoardNew_Panel_Base:BindEvent_UMG_Common_Top_WBP_Common_Title_Txt_System_OnHyperLinkClicked()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_Panel_Base:BindEvent_UMG_Common_Top_WBP_Common_Title_Txt_System_OnHyperLinkClicked Please override this function on Controller")
end

function c_UMG_ClueBoardNew_Panel_Base:BindEvent_UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_Panel_Base:BindEvent_UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_ClueBoardNew_Panel_Base:BindEvent_UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_Panel_Base:BindEvent_UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_ClueBoardNew_Panel_Base:BindEvent_UMG_Common_Top_Btn_Home_Btn_ClickArea_OnClicked()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_Panel_Base:BindEvent_UMG_Common_Top_Btn_Home_Btn_ClickArea_OnClicked Please override this function on Controller")
end

function c_UMG_ClueBoardNew_Panel_Base:BindEvent_UMG_Common_Top_Btn_Home_Btn_ClickArea_OnPressed()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_Panel_Base:BindEvent_UMG_Common_Top_Btn_Home_Btn_ClickArea_OnPressed Please override this function on Controller")
end

function c_UMG_ClueBoardNew_Panel_Base:BindEvent_UMG_Common_Top_Btn_Home_Btn_ClickArea_OnReleased()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_Panel_Base:BindEvent_UMG_Common_Top_Btn_Home_Btn_ClickArea_OnReleased Please override this function on Controller")
end

function c_UMG_ClueBoardNew_Panel_Base:BindEvent_UMG_Common_Top_Btn_Home_Btn_ClickArea_OnHovered()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_Panel_Base:BindEvent_UMG_Common_Top_Btn_Home_Btn_ClickArea_OnHovered Please override this function on Controller")
end

function c_UMG_ClueBoardNew_Panel_Base:BindEvent_UMG_Common_Top_Btn_Home_Btn_ClickArea_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_Panel_Base:BindEvent_UMG_Common_Top_Btn_Home_Btn_ClickArea_OnUnhovered Please override this function on Controller")
end

function c_UMG_ClueBoardNew_Panel_Base:BindEvent_Btn_DeductionBack_Btn_ClickArea_OnPressed()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_Panel_Base:BindEvent_Btn_DeductionBack_Btn_ClickArea_OnPressed Please override this function on Controller")
end

function c_UMG_ClueBoardNew_Panel_Base:BindEvent_Btn_DeductionBack_Btn_ClickArea_OnReleased()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_Panel_Base:BindEvent_Btn_DeductionBack_Btn_ClickArea_OnReleased Please override this function on Controller")
end

function c_UMG_ClueBoardNew_Panel_Base:BindEvent_Btn_DeductionBack_Btn_ClickArea_OnHovered()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_Panel_Base:BindEvent_Btn_DeductionBack_Btn_ClickArea_OnHovered Please override this function on Controller")
end

function c_UMG_ClueBoardNew_Panel_Base:BindEvent_Btn_DeductionBack_Btn_ClickArea_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_Panel_Base:BindEvent_Btn_DeductionBack_Btn_ClickArea_OnUnhovered Please override this function on Controller")
end

function c_UMG_ClueBoardNew_Panel_Base:BindEvent_Btn_ClueBase_Btn_ClickArea_OnPressed()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_Panel_Base:BindEvent_Btn_ClueBase_Btn_ClickArea_OnPressed Please override this function on Controller")
end

function c_UMG_ClueBoardNew_Panel_Base:BindEvent_Btn_ClueBase_Btn_ClickArea_OnReleased()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_Panel_Base:BindEvent_Btn_ClueBase_Btn_ClickArea_OnReleased Please override this function on Controller")
end

function c_UMG_ClueBoardNew_Panel_Base:BindEvent_Btn_ClueBase_Btn_ClickArea_OnHovered()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_Panel_Base:BindEvent_Btn_ClueBase_Btn_ClickArea_OnHovered Please override this function on Controller")
end

function c_UMG_ClueBoardNew_Panel_Base:BindEvent_Btn_ClueBase_Btn_ClickArea_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_Panel_Base:BindEvent_Btn_ClueBase_Btn_ClickArea_OnUnhovered Please override this function on Controller")
end

function c_UMG_ClueBoardNew_Panel_Base:BindEvent_Btn_Review_Btn_ClickArea_OnPressed()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_Panel_Base:BindEvent_Btn_Review_Btn_ClickArea_OnPressed Please override this function on Controller")
end

function c_UMG_ClueBoardNew_Panel_Base:BindEvent_Btn_Review_Btn_ClickArea_OnReleased()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_Panel_Base:BindEvent_Btn_Review_Btn_ClickArea_OnReleased Please override this function on Controller")
end

function c_UMG_ClueBoardNew_Panel_Base:BindEvent_Btn_Review_Btn_ClickArea_OnHovered()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_Panel_Base:BindEvent_Btn_Review_Btn_ClickArea_OnHovered Please override this function on Controller")
end

function c_UMG_ClueBoardNew_Panel_Base:BindEvent_Btn_Review_Btn_ClickArea_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_Panel_Base:BindEvent_Btn_Review_Btn_ClickArea_OnUnhovered Please override this function on Controller")
end

function c_UMG_ClueBoardNew_Panel_Base:BindEvent_UMG_ClueBoardNew_RewardBtn_Btn_ClickArea_OnPressed()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_Panel_Base:BindEvent_UMG_ClueBoardNew_RewardBtn_Btn_ClickArea_OnPressed Please override this function on Controller")
end

function c_UMG_ClueBoardNew_Panel_Base:BindEvent_UMG_ClueBoardNew_RewardBtn_Btn_ClickArea_OnReleased()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_Panel_Base:BindEvent_UMG_ClueBoardNew_RewardBtn_Btn_ClickArea_OnReleased Please override this function on Controller")
end

function c_UMG_ClueBoardNew_Panel_Base:BindEvent_UMG_ClueBoardNew_RewardBtn_Btn_ClickArea_OnHovered()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_Panel_Base:BindEvent_UMG_ClueBoardNew_RewardBtn_Btn_ClickArea_OnHovered Please override this function on Controller")
end

function c_UMG_ClueBoardNew_Panel_Base:BindEvent_UMG_ClueBoardNew_RewardBtn_Btn_ClickArea_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_Panel_Base:BindEvent_UMG_ClueBoardNew_RewardBtn_Btn_ClickArea_OnUnhovered Please override this function on Controller")
end

function c_UMG_ClueBoardNew_Panel_Base:BindEvent_ZoomBar_SPSlider_Settings_OnControllerCaptureBegin()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_Panel_Base:BindEvent_ZoomBar_SPSlider_Settings_OnControllerCaptureBegin Please override this function on Controller")
end

function c_UMG_ClueBoardNew_Panel_Base:BindEvent_ZoomBar_SPSlider_Settings_OnControllerCaptureEnd()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_Panel_Base:BindEvent_ZoomBar_SPSlider_Settings_OnControllerCaptureEnd Please override this function on Controller")
end

function c_UMG_ClueBoardNew_Panel_Base:BindEvent_ZoomBar_Btn_ZoomOut_Btn_ClickArea_OnHovered()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_Panel_Base:BindEvent_ZoomBar_Btn_ZoomOut_Btn_ClickArea_OnHovered Please override this function on Controller")
end

function c_UMG_ClueBoardNew_Panel_Base:BindEvent_ZoomBar_Btn_ZoomOut_Btn_ClickArea_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_Panel_Base:BindEvent_ZoomBar_Btn_ZoomOut_Btn_ClickArea_OnUnhovered Please override this function on Controller")
end

function c_UMG_ClueBoardNew_Panel_Base:BindEvent_ZoomBar_Btn_ZoomIn_Btn_ClickArea_OnHovered()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_Panel_Base:BindEvent_ZoomBar_Btn_ZoomIn_Btn_ClickArea_OnHovered Please override this function on Controller")
end

function c_UMG_ClueBoardNew_Panel_Base:BindEvent_ZoomBar_Btn_ZoomIn_Btn_ClickArea_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_Panel_Base:BindEvent_ZoomBar_Btn_ZoomIn_Btn_ClickArea_OnUnhovered Please override this function on Controller")
end

function c_UMG_ClueBoardNew_Panel_Base:BindEvent_CaseTitle_UMG_ClueBoardNew_CaseTitleBtn_Btn_ClickArea_OnPressed()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_Panel_Base:BindEvent_CaseTitle_UMG_ClueBoardNew_CaseTitleBtn_Btn_ClickArea_OnPressed Please override this function on Controller")
end

function c_UMG_ClueBoardNew_Panel_Base:BindEvent_CaseTitle_UMG_ClueBoardNew_CaseTitleBtn_Btn_ClickArea_OnReleased()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_Panel_Base:BindEvent_CaseTitle_UMG_ClueBoardNew_CaseTitleBtn_Btn_ClickArea_OnReleased Please override this function on Controller")
end

function c_UMG_ClueBoardNew_Panel_Base:BindEvent_CaseTitle_UMG_ClueBoardNew_CaseTitleBtn_Btn_ClickArea_OnHovered()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_Panel_Base:BindEvent_CaseTitle_UMG_ClueBoardNew_CaseTitleBtn_Btn_ClickArea_OnHovered Please override this function on Controller")
end

function c_UMG_ClueBoardNew_Panel_Base:BindEvent_CaseTitle_UMG_ClueBoardNew_CaseTitleBtn_Btn_ClickArea_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_Panel_Base:BindEvent_CaseTitle_UMG_ClueBoardNew_CaseTitleBtn_Btn_ClickArea_OnUnhovered Please override this function on Controller")
end

function c_UMG_ClueBoardNew_Panel_Base:BindEvent_Btn_Locate_Btn_Click_OnClicked()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_Panel_Base:BindEvent_Btn_Locate_Btn_Click_OnClicked Please override this function on Controller")
end

function c_UMG_ClueBoardNew_Panel_Base:BindEvent_Btn_Locate_Btn_Click_OnPressed()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_Panel_Base:BindEvent_Btn_Locate_Btn_Click_OnPressed Please override this function on Controller")
end

function c_UMG_ClueBoardNew_Panel_Base:BindEvent_Btn_Locate_Btn_Click_OnReleased()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_Panel_Base:BindEvent_Btn_Locate_Btn_Click_OnReleased Please override this function on Controller")
end

function c_UMG_ClueBoardNew_Panel_Base:BindEvent_Btn_Locate_Btn_Click_OnHovered()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_Panel_Base:BindEvent_Btn_Locate_Btn_Click_OnHovered Please override this function on Controller")
end

function c_UMG_ClueBoardNew_Panel_Base:BindEvent_Btn_Locate_Btn_Click_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_Panel_Base:BindEvent_Btn_Locate_Btn_Click_OnUnhovered Please override this function on Controller")
end

function c_UMG_ClueBoardNew_Panel_Base:BindEvent_Btn_CloseArea_OnPressed()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_Panel_Base:BindEvent_Btn_CloseArea_OnPressed Please override this function on Controller")
end

function c_UMG_ClueBoardNew_Panel_Base:BindEvent_Btn_CloseArea_OnReleased()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_Panel_Base:BindEvent_Btn_CloseArea_OnReleased Please override this function on Controller")
end

function c_UMG_ClueBoardNew_Panel_Base:BindEvent_Btn_CloseArea_OnHovered()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_Panel_Base:BindEvent_Btn_CloseArea_OnHovered Please override this function on Controller")
end

function c_UMG_ClueBoardNew_Panel_Base:BindEvent_Btn_CloseArea_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_Panel_Base:BindEvent_Btn_CloseArea_OnUnhovered Please override this function on Controller")
end

return c_UMG_ClueBoardNew_Panel_Base
