local c_UMG_BigMap_Side_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_BigMap_Side_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Overlay_TopInfo_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_TopInfo_2_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Overlay_TopInfo_2_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Overlay_TopInfo_2_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Overlay_Position_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_Position_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Overlay_Position_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Overlay_Position_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Img_Position_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Img_Position_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Img_Position_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Position_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Img_Position_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Img_Position_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Txt_Position_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Position_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Txt_Position_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Txt_Position_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Txt_Position_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Txt_Position_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Txt_Position_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    SizeBox_Txt_WidthOverride = _SP.CommonDefine.WidgetLuaBindingType.float,
    SizeBox_Txt_HeightOverride = _SP.CommonDefine.WidgetLuaBindingType.float,
    SizeBox_Txt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SizeBox_Txt_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    SizeBox_Txt_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    SizeBox_Txt_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    RichTxt_describe_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    RichTxt_describe_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    RichTxt_describe_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    RichTxt_describe_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    RichTxt_describe_ShrinkWrapWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    RichTxt_describe_Justification = _SP.CommonDefine.WidgetLuaBindingType.ETextJustifyType,
    RichTxt_describe_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RichTxt_describe_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RichTxt_describe_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Overlay_MidInfo_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_MidInfo_2_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Overlay_MidInfo_2_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Overlay_MidInfo_2_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Overlay_TopInfo_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_TopInfo_1_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Overlay_TopInfo_1_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Overlay_TopInfo_1_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Overlay_MidInfo_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_MidInfo_1_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Overlay_MidInfo_1_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Overlay_MidInfo_1_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Overlay_Reward_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_Reward_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Overlay_Reward_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Overlay_Reward_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Image_7_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Image_7_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Image_7_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Image_7_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Image_7_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Image_7_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Txt_RewardTitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_RewardTitle_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Txt_RewardTitle_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Txt_RewardTitle_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    Txt_RewardTitle_ShrinkWrapWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    Txt_RewardTitle_Justification = _SP.CommonDefine.WidgetLuaBindingType.ETextJustifyType,
    Txt_RewardTitle_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Txt_RewardTitle_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Txt_RewardTitle_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    List_Reward_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    List_Reward_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    List_Reward_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    List_Reward_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Overlay_BottomInfo_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_BottomInfo_1_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Overlay_BottomInfo_1_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Overlay_BottomInfo_1_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Overlay_Tip_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_Tip_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Overlay_Tip_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Overlay_Tip_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Image_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Image_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Image_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Image_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Image_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Image_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Txt_Tip_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Tip_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Txt_Tip_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Txt_Tip_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    Txt_Tip_ShrinkWrapWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    Txt_Tip_Justification = _SP.CommonDefine.WidgetLuaBindingType.ETextJustifyType,
    Txt_Tip_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Txt_Tip_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Txt_Tip_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Overlay_Button_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_Button_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Overlay_Button_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Overlay_Button_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Left_Hover_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Left_Hover_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Left_Hover_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Btn_Left_Hover_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Left_Hover_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Left_Hover_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Left_Hover_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Left_Hover_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Left_Hover_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Left_Hover_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    Btn_Left_Key_Console_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Left_Key_Console_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Left_Key_Console_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Btn_Left_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Left_Key_Console_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Left_Key_Console_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Left_Key_Console_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Left_Key_Console_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Left_Key_Console_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Left_Key_Console_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    Btn_Left_Key_Console_Panel_Progress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Left_Key_Console_Panel_Progress_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Left_Key_Console_Panel_Progress_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Left_Key_Console_Img_Progress_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Btn_Left_Key_Console_Img_Progress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Left_Key_Console_Img_Progress_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Left_Key_Console_Img_Progress_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Left_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Left_Key_Console_Txt_Key_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Left_Key_Console_Txt_Key_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Left_Key_Console_Txt_Key_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Left_Key_Console_Txt_Key_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Left_Key_Console_Txt_Key_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Left_Key_Console_Panel_Progress_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Left_Key_Console_Img_Progress_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Btn_Left_Key_Console_Img_Progress_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Left_Key_Console_Txt_Key_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Left_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Left_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Left_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Btn_Left_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Left_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Left_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Left_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Left_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Left_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Left_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    Btn_Left_Size_Btn_WidthOverride = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Left_Size_Btn_HeightOverride = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Left_Size_Btn_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Left_Size_Btn_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Left_Size_Btn_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Left_Panel_Btn_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Left_Panel_Btn_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Left_Panel_Btn_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Left_Img_BtnBg_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Btn_Left_Img_BtnBg_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Left_Img_BtnBg_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Left_Img_BtnBg_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Left_Img_BtnLine_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Btn_Left_Img_BtnLine_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Left_Img_BtnLine_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Left_Img_BtnLine_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Left_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Left_Text_Info_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Left_Text_Info_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Left_Text_Info_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Left_Text_Info_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Left_Text_Info_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Left_Btn_ClickArea_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Left_Btn_ClickArea_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Btn_Left_Btn_ClickArea_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Left_Btn_ClickArea_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Left_Size_Btn_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Left_Panel_Btn_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Left_Img_BtnBg_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Btn_Left_Img_BtnBg_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Left_Img_BtnLine_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Btn_Left_Img_BtnLine_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Left_Text_Info_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Left_Btn_ClickArea_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Right_Key_Console_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Right_Key_Console_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Right_Key_Console_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Btn_Right_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Right_Key_Console_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Right_Key_Console_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Right_Key_Console_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Right_Key_Console_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Right_Key_Console_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Right_Key_Console_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    Btn_Right_Key_Console_Panel_Progress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Right_Key_Console_Panel_Progress_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Right_Key_Console_Panel_Progress_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Right_Key_Console_Img_Progress_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Btn_Right_Key_Console_Img_Progress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Right_Key_Console_Img_Progress_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Right_Key_Console_Img_Progress_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Right_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Right_Key_Console_Txt_Key_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Right_Key_Console_Txt_Key_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Right_Key_Console_Txt_Key_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Right_Key_Console_Txt_Key_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Right_Key_Console_Txt_Key_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Right_Key_Console_Panel_Progress_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Right_Key_Console_Img_Progress_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Btn_Right_Key_Console_Img_Progress_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Right_Key_Console_Txt_Key_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Right_Hover_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Right_Hover_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Right_Hover_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Btn_Right_Hover_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Right_Hover_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Right_Hover_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Right_Hover_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Right_Hover_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Right_Hover_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Right_Hover_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    Btn_Right_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Right_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Right_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Btn_Right_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Right_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Right_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Right_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Right_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Right_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Right_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    Btn_Right_Size_Btn_WidthOverride = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Right_Size_Btn_HeightOverride = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Right_Size_Btn_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Right_Size_Btn_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Right_Size_Btn_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Right_Panel_Btn_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Right_Panel_Btn_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Right_Panel_Btn_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Right_Img_BtnBg_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Btn_Right_Img_BtnBg_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Right_Img_BtnBg_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Right_Img_BtnBg_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Right_Img_BtnBg_HighLight_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Btn_Right_Img_BtnBg_HighLight_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Right_Img_BtnBg_HighLight_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Right_Img_BtnBg_HighLight_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Right_Img_BtnLine_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Btn_Right_Img_BtnLine_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Right_Img_BtnLine_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Right_Img_BtnLine_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Right_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Right_Text_Info_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Right_Text_Info_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Right_Text_Info_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Right_Text_Info_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Right_Text_Info_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Right_Btn_ClickArea_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Right_Btn_ClickArea_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Btn_Right_Btn_ClickArea_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Right_Btn_ClickArea_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Right_Size_Btn_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Right_Panel_Btn_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Right_Img_BtnBg_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Btn_Right_Img_BtnBg_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Right_Img_BtnBg_HighLight_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Btn_Right_Img_BtnBg_HighLight_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Right_Img_BtnLine_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Btn_Right_Img_BtnLine_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Right_Text_Info_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Right_Btn_ClickArea_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Close_WidgetSwitcher_Btn_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Close_WidgetSwitcher_Btn_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Close_WidgetSwitcher_Btn_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Close_WidgetSwitcher_Btn_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Close_WidgetSwitcher_Btn_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Btn_Close_Close_Btn_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Close_Close_Btn_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Btn_Close_Close_Btn_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Close_Close_Btn_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Close_Close_Btn_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Close_Back_btn_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Close_Back_btn_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Btn_Close_Back_btn_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Close_Back_btn_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Close_Back_btn_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Close_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Close_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Close_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Close_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Close_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Close_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Close_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Close_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Image_Icon_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Image_Icon_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Image_Icon_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Image_Icon_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Image_Icon_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Image_Icon_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    TextBlock_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextBlock_Name_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    TextBlock_Name_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    TextBlock_Name_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    TextBlock_Name_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    TextBlock_Name_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    TextBlock_Name_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    HorizontalBox_Time_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HorizontalBox_Time_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    HorizontalBox_Time_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    HorizontalBox_Time_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_Time_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Time_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_Time_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Time_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Time_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Time_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_Time_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Overlay_UpperLeft_Info_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_UpperLeft_Info_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Overlay_UpperLeft_Info_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Overlay_UpperLeft_Info_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle
  }
  local InputBindingList = {
    {
      LogicKey = "LK_Gamepad_LS",
      TriggerType = UE.ESPUIInputTriggerType.Click
    },
    {
      LogicKey = "LK_Gamepad_B",
      TriggerType = UE.ESPUIInputTriggerType.Click
    },
    {
      LogicKey = "LK_Gamepad_Y",
      TriggerType = UE.ESPUIInputTriggerType.Click
    }
  }
  _SP.UIManager:RegisterUIInputBindingList(self.ControllerID, InputBindingList, false)
  self.bBaseInit = true
  self.BigMapUtils = self.ParentSubModule.SubSystems.BigMapUtils
  self.MapUIMod = _SP.ModuleManager.CurrentModule:GetSubModule("MapUISubModule")
  self.WorldRegionMod = self:GetOtherSubModule("WorldRegionModule")
  self.ComponentControllers = {}
  self:OnInitialize_SubClass()
end

function c_UMG_BigMap_Side_Base:OnUnInitialize()
  self:OnUnInitialize_SubClass()
end

function c_UMG_BigMap_Side_Base:SetComponentController(ComponentType, Controller)
  self.ComponentControllers[ComponentType] = Controller
end

function c_UMG_BigMap_Side_Base:GetCompControllerByType(ComponentType)
  return self.ComponentControllers[ComponentType]
end

function c_UMG_BigMap_Side_Base:OnShow()
  if not self.bBaseInit then
    _SP.Logger.LogError("c_UMG_BigMap_Side_Base:OnShow SubClass must use c_UMG_XXX:OnInitialize_SubClass")
    return
  end
  self.MapViewMgr = self.ParentSubModule.SubSystems.BigMap.MapViewMgr
  if self.InputDeviceChangedHandle then
    _SP.Logger.LogWarn("c_UMG_BigMap_Side_Base:OnShow InputDeviceChangedHandle exist")
  end
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
  self:SetWidgetLuaBindingLocalizedText("Txt_Tip_Text", 1010500316)
  self:SetWidgetLuaBindingLocalizedText("Txt_RewardTitle_Text", 1019900103)
  self:SetWidgetLuaBindingLocalizedText("Btn_Left_Key_Console_WBPText", 1000001003)
  self:SetWidgetLuaBindingLocalizedText("Btn_Right_Key_Console_WBPText", 1000001004)
  self:SetWidgetLuaBindingLocalizedText("InputPrompt_LS_Txt_Key_Text", 1000001025)
  self:SetupTransmitNearButton_Default()
  self:OnShow_SubClass()
end

function c_UMG_BigMap_Side_Base:OnHidden()
  self:OnHidden_SubClass()
  _SP.UIManager:ResetCurrentNavigationView()
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
    self.InputDeviceChangedHandle = nil
  end
  self.RelateTransmitID = nil
end

function c_UMG_BigMap_Side_Base:OnInputDeviceChanged(DeviceType)
  if 2 ~= DeviceType then
    self:OnInputDeviceChanged_SubClass(DeviceType)
    _SP.UIManager:ResetCurrentNavigationView()
  end
end

function c_UMG_BigMap_Side_Base:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if bIsTrigger then
    if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_B then
      self:OnInput_Gamepad_B()
      return true
    elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_Y then
      self:OnInput_Gamepad_Y()
      return true
    elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_LS then
      self:OnInput_Gamepad_LS()
      return true
    end
  end
  return false
end

function c_UMG_BigMap_Side_Base:SetRewardVisibility(Visibility)
  self:SetWidgetLuaBindingValue("Overlay_Reward_Visibility", Visibility)
  self:SetWidgetLuaBindingValue("List_Reward_Visibility", Visibility)
end

function c_UMG_BigMap_Side_Base:SetTitleIcon(TagInfo)
  local MapUIModule = _SP.ModuleManager.CurrentModule:GetSubModule("MapUISubModule")
  if not MapUIModule or not TagInfo then
    return
  end
  local TopIconPath = MapUIModule:GetTopIconPathByTagInfo(TagInfo)
  if not self.MapViewMgr or not self.MapViewMgr.IconLoader then
    return
  end
  self.MapViewMgr.IconLoader:LoadIcon(TopIconPath, self, self.OnLoadIcon_Base)
end

function c_UMG_BigMap_Side_Base:SetTitleText(TagInfo)
  local BigMapSys = self.ParentSubModule.SubSystems.BigMap
  local Text = BigMapSys:GetTagName(TagInfo.TagType, TagInfo.TagID)
  self:SetWidgetLuaBindingValue("TextBlock_Name_Text", Text or "")
end

function c_UMG_BigMap_Side_Base:SetPositionText(SubRegionID)
  local WorldRegionModule = self:GetOtherSubModule("WorldRegionModule")
  local RegionID = WorldRegionModule:GetRegionID(SubRegionID)
  local WorldID = WorldRegionModule:GetZoneID(SubRegionID)
  local Cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_SubRegionData, SubRegionID)
  local RegionCfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_RegionData, RegionID)
  local ZoneCfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_ZoneData, WorldID)
  if not (ZoneCfg and RegionCfg) or not Cfg then
    self:SetWidgetLuaBindingValue("Overlay_Position_Visibility", UE.ESlateVisibility.Collapsed)
  else
    self:SetWidgetLuaBindingValue("Overlay_Position_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
    local PositionStr = table.concat({
      "<Address ",
      ZoneCfg.NameID,
      "|",
      RegionCfg.NameID,
      "|",
      Cfg.NameID,
      "></Address>"
    })
    PositionStr = _SP.RichTextUtil.TryRichTextConversation(PositionStr)
    self:SetWidgetLuaBindingValue("Txt_Position_Text", PositionStr)
  end
end

function c_UMG_BigMap_Side_Base:CloseSidePanel()
  local BigMapSys = self.ParentSubModule and self.ParentSubModule.SubSystems and self.ParentSubModule.SubSystems.BigMap
  if BigMapSys and BigMapSys.ClearCurrentSelectTags then
    BigMapSys:ClearCurrentSelectTags()
  end
  local SideMgr = self:GetSubModuleSystem("BigMapSideMgr")
  if SideMgr then
    SideMgr:CloseSidePanel(self.ControllerID)
  end
  if BigMapSys and BigMapSys.LowLayerOpenEvent then
    BigMapSys.LowLayerOpenEvent:ExecuteIfBind()
  end
end

function c_UMG_BigMap_Side_Base:BindEvent_Btn_Close_Close_Btn_OnClicked()
  self:CloseSidePanel()
end

function c_UMG_BigMap_Side_Base:BindEvent_Btn_Left_Button_OnClicked()
  if self.RelateTransmitID then
    self:TeleportToTransmitID()
  else
    self:OpenTransmitConfirmDialog()
  end
end

function c_UMG_BigMap_Side_Base:DoTrackAfterTransmit()
end

function c_UMG_BigMap_Side_Base:SetupTransmitNearButton_Default()
  self:SetWidgetLuaBindingValue("Btn_Left_Visibility", UE.ESlateVisibility.Visible)
  self:SetWidgetLuaBindingLocalizedText("Btn_Left_Text_Info_Text", 1010500018)
end

function c_UMG_BigMap_Side_Base:GetNPCTransmitID(NPCID)
  if not NPCID then
    _SP.Logger.LogError("c_UMG_BigMap_Side_Base:GetNPCTransmitID NPCID is nil")
    return
  end
  local FuncNPCModule = self:GetOtherSubModule("FunctionalNPCModule")
  if not FuncNPCModule then
    _SP.Logger.LogError("c_UMG_BigMap_Side_Base:GetNPCTransmitID no FuncNPCModule found")
    return
  end
  local NPCInfo = FuncNPCModule:GetFunctionalNPCIconInfoByNPCInstanceID(NPCID)
  if not NPCInfo then
    _SP.Logger.LogError("c_UMG_BigMap_Side_Base:GetNPCTransmitID no NPCInfo found, NPCID: %q", NPCID)
    return
  end
  return NPCInfo.TransmitID
end

function c_UMG_BigMap_Side_Base:SetupTransmitButton_Default(TransmitID)
  if not TransmitID then
    return
  end
  self.RelateTransmitID = TransmitID
  self:SetWidgetLuaBindingLocalizedText("Btn_Left_Text_Info_Text", 1010500017)
  self:SetWidgetLuaBindingValue("Btn_Left_Visibility", UE.ESlateVisibility.Visible)
  self:SetWidgetLuaBindingValue("Btn_Right_Visibility", UE.ESlateVisibility.Collapsed)
end

function c_UMG_BigMap_Side_Base:OpenTransmitConfirmDialog()
  if not self.MapUIMod then
    return
  end
  local Popup = self:GetOtherSubModule("Popup")
  if not Popup then
    return
  end
  local PopupSystem = Popup:GetSubModuleSystem("PopupSystem")
  if not PopupSystem then
    return
  end
  local args = {}
  args.title = _SP.MultiLanguageManager:GetLanguageTransData(1010600008)
  args.content = _SP.MultiLanguageManager:GetLanguageTransData(1010500009)
  args.confirmCallBack = self.OnConfirm_QueryNearTeleport
  
  function args.cancelCallBack()
  end
  
  args.luaObject = self
  PopupSystem:OnOpenDialog(args)
end

function c_UMG_BigMap_Side_Base:OnConfirm_QueryNearTeleport()
  local TransmitID, Distance = self.MapUIMod:GetNearTeleport(self.TagInfo)
  if not TransmitID then
    local PopupModule = self:GetOtherSubModule("Popup")
    if PopupModule then
      PopupModule:ShowToastWidgetByID(self.MapUIMod.SubModuleConfig.TextID_TeleportNotFound)
    end
    return
  end
  _SP.Logger.LogFormat("c_UMG_BigMap_Side_Base:OnConfirm_QueryNearTeleport, TransmitID: %q, Distance: %f", TransmitID, Distance)
  self.NearTransmitID = TransmitID
  if self.WorldRegionMod:GetCurrentWorldID() == self.TagInfo.MapID then
    local bFar = self.MapUIMod:IsDistanceFarThanPlayer(self.TagInfo, Distance)
    if bFar then
      self:OpenFarThanPlayerDialog()
      return
    end
    self:OnConfirm_TransmitToNearTeleport()
  else
    self:OnConfirm_TransmitToNearTeleport()
  end
end

function c_UMG_BigMap_Side_Base:OpenFarThanPlayerDialog()
  local Popup = self:GetOtherSubModule("Popup")
  if not Popup then
    return
  end
  local PopupSystem = Popup:GetSubModuleSystem("PopupSystem")
  if not PopupSystem then
    return
  end
  local args = {}
  args.title = _SP.MultiLanguageManager:GetLanguageTransData(1010600008)
  args.content = _SP.MultiLanguageManager:GetLanguageTransData(1010500020)
  args.confirmCallBack = self.OnConfirm_TransmitToNearTeleport
  
  function args.cancelCallBack()
  end
  
  args.luaObject = self
  PopupSystem:OnOpenDialog(args)
end

function c_UMG_BigMap_Side_Base:TeleportToTransmitID()
  local TransmitSystemModule = self:GetOtherSubModule("TransmitSystem")
  if not TransmitSystemModule then
    _SP.Logger.LogError("c_UMG_BigMap_Side_Base:TeleportToTransmitID no TransmitSystem found")
    return
  end
  TransmitSystemModule:TransmitByID(self.RelateTransmitID)
end

function c_UMG_BigMap_Side_Base:OnConfirm_TransmitToNearTeleport()
  local TransmitSystemModule = self:GetOtherSubModule("TransmitSystem")
  if not TransmitSystemModule then
    _SP.Logger.LogError("c_UMG_BigMap_Side_Base:OnConfirm_TransmitToNearTeleport no TransmitSystem found")
    return
  end
  TransmitSystemModule:TransmitByID(self.NearTransmitID)
  self:DoTrackAfterTransmit()
end

function c_UMG_BigMap_Side_Base:OnLoadIcon_Base(IconObject)
  self:SetWidgetLuaBindingValue("Image_Icon_SetBrushFromTexture", IconObject)
end

function c_UMG_BigMap_Side_Base:OnInitialize_SubClass()
end

function c_UMG_BigMap_Side_Base:OnUnInitialize_SubClass()
end

function c_UMG_BigMap_Side_Base:OnLoadData(TagInfo, WaitingList)
  self.TagInfo = TagInfo
end

function c_UMG_BigMap_Side_Base:OnShow_SubClass()
end

function c_UMG_BigMap_Side_Base:OnHidden_SubClass()
end

function c_UMG_BigMap_Side_Base:OnInput_Gamepad_B()
  _SP.AudioUtil.PlayAudioAt2DSync(14012)
  self:CloseSidePanel()
end

function c_UMG_BigMap_Side_Base:OnInput_Gamepad_Y()
end

function c_UMG_BigMap_Side_Base:OnInput_Gamepad_LS()
end

function c_UMG_BigMap_Side_Base:OnInputDeviceChanged_SubClass(DeviceType)
end

return c_UMG_BigMap_Side_Base
