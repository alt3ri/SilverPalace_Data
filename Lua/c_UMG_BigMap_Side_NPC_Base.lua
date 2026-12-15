local c_UMG_BigMap_Side_NPC_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_BigMap_Side_NPC_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Overlay_UpperLeft_Info_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Overlay_UpperLeft_Info_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Overlay_UpperLeft_Info_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Overlay_UpperLeft_Info_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Time_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_Time_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_Time_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Time_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Time_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Time_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_Time_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    HorizontalBox_Time_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    HorizontalBox_Time_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    HorizontalBox_Time_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    HorizontalBox_Time_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    TextBlock_Name_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    TextBlock_Name_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    TextBlock_Name_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    TextBlock_Name_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    TextBlock_Name_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    TextBlock_Name_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    TextBlock_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Image_Icon_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Image_Icon_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Image_Icon_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Image_Icon_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Image_Icon_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    RichTxt_describe_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Image_Icon_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Btn_Close_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Close_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Close_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Close_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Close_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Close_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Close_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Close_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Close_Back_btn_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Close_Back_btn_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Close_Back_btn_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Close_Back_btn_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Btn_Close_Back_btn_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Close_Close_Btn_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Close_Close_Btn_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Overlay_Reward_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Close_Close_Btn_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Close_Close_Btn_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Btn_Close_Close_Btn_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Close_WidgetSwitcher_Btn_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Btn_Close_WidgetSwitcher_Btn_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Close_WidgetSwitcher_Btn_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Close_WidgetSwitcher_Btn_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Close_WidgetSwitcher_Btn_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Right_Btn_ClickArea_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Right_Text_Info_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Right_Img_BtnLine_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Right_Img_BtnLine_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Btn_Right_Img_BtnBg_HighLight_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Right_Img_BtnBg_HighLight_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Btn_Right_Img_BtnBg_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Right_Img_BtnBg_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Btn_Right_Panel_Btn_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Right_Size_Btn_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Right_Btn_ClickArea_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Right_Btn_ClickArea_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Right_Btn_ClickArea_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Btn_Right_Btn_ClickArea_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Right_Text_Info_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Right_Text_Info_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Right_Text_Info_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    Overlay_Tip_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Right_Text_Info_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Right_Text_Info_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Right_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Right_Img_BtnLine_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Right_Img_BtnLine_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Right_Img_BtnLine_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Right_Img_BtnLine_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Btn_Right_Img_BtnBg_HighLight_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Right_Img_BtnBg_HighLight_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Right_Img_BtnBg_HighLight_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Right_Img_BtnBg_HighLight_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Btn_Right_Img_BtnBg_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Right_Img_BtnBg_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Right_Img_BtnBg_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Right_Img_BtnBg_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Btn_Right_Panel_Btn_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Right_Panel_Btn_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Right_Panel_Btn_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Right_Size_Btn_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Right_Size_Btn_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Right_Size_Btn_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Right_Size_Btn_HeightOverride = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Right_Size_Btn_WidthOverride = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Right_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    Btn_Right_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Right_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Right_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Right_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Right_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Right_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Btn_Right_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Right_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Right_Hover_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    Btn_Right_Hover_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Right_Hover_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Right_Hover_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Right_Hover_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Right_Hover_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Right_Hover_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Right_Hover_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Btn_Right_Hover_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Right_Hover_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Right_Key_Console_Txt_Key_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Right_Key_Console_Img_Progress_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Right_Key_Console_Img_Progress_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Btn_Right_Key_Console_Panel_Progress_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Right_Key_Console_Txt_Key_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Right_Key_Console_Txt_Key_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Right_Key_Console_Txt_Key_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Right_Key_Console_Txt_Key_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Right_Key_Console_Txt_Key_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Right_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Right_Key_Console_Img_Progress_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Right_Key_Console_Img_Progress_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Right_Key_Console_Img_Progress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Right_Key_Console_Img_Progress_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Btn_Right_Key_Console_Panel_Progress_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Right_Key_Console_Panel_Progress_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Right_Key_Console_Panel_Progress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Right_Key_Console_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    Btn_Right_Key_Console_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Right_Key_Console_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Right_Key_Console_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Right_Key_Console_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Right_Key_Console_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Right_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Right_Key_Console_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Btn_Right_Key_Console_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Right_Key_Console_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Left_Btn_ClickArea_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Left_Text_Info_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Left_Img_BtnLine_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Left_Img_BtnLine_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Btn_Left_Img_BtnBg_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Left_Img_BtnBg_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Btn_Left_Panel_Btn_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Left_Size_Btn_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Left_Btn_ClickArea_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Left_Btn_ClickArea_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Left_Btn_ClickArea_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Btn_Left_Btn_ClickArea_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Left_Text_Info_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Left_Text_Info_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Left_Text_Info_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Left_Text_Info_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Left_Text_Info_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Left_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Left_Img_BtnLine_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Left_Img_BtnLine_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Left_Img_BtnLine_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Left_Img_BtnLine_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Btn_Left_Img_BtnBg_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Left_Img_BtnBg_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Left_Img_BtnBg_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Left_Img_BtnBg_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Btn_Left_Panel_Btn_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Left_Panel_Btn_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Left_Panel_Btn_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Left_Size_Btn_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Left_Size_Btn_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Left_Size_Btn_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Left_Size_Btn_HeightOverride = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Left_Size_Btn_WidthOverride = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Left_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    Btn_Left_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Left_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Left_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Left_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Left_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Left_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Left_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Btn_Left_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Left_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Left_Key_Console_Txt_Key_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Left_Key_Console_Img_Progress_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Left_Key_Console_Img_Progress_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Btn_Left_Key_Console_Panel_Progress_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Left_Key_Console_Txt_Key_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Left_Key_Console_Txt_Key_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Left_Key_Console_Txt_Key_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Left_Key_Console_Txt_Key_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Left_Key_Console_Txt_Key_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Left_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Left_Key_Console_Img_Progress_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Left_Key_Console_Img_Progress_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Left_Key_Console_Img_Progress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Left_Key_Console_Img_Progress_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Btn_Left_Key_Console_Panel_Progress_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Left_Key_Console_Panel_Progress_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Left_Key_Console_Panel_Progress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Left_Key_Console_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    Btn_Left_Key_Console_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Left_Key_Console_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Left_Key_Console_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Left_Key_Console_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Left_Key_Console_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Left_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Left_Key_Console_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Btn_Left_Key_Console_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Left_Key_Console_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Left_Hover_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    Btn_Left_Hover_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Left_Hover_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Left_Hover_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Left_Hover_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Right_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Left_Hover_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Left_Hover_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Left_Hover_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Btn_Left_Hover_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Left_Hover_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Overlay_Button_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Overlay_Button_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Overlay_Button_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Overlay_Button_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Txt_Tip_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Txt_Tip_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Txt_Tip_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Txt_Tip_Justification = _SP.CommonDefine.WidgetLuaBindingType.ETextJustifyType,
    Txt_Tip_ShrinkWrapWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    Txt_Tip_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    Txt_Tip_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Txt_Tip_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Txt_Tip_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Image_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Image_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Image_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Image_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Image_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Image_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Overlay_Tip_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Overlay_Tip_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Overlay_Tip_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Overlay_BottomInfo_1_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Overlay_BottomInfo_1_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Overlay_BottomInfo_1_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Overlay_BottomInfo_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    List_Reward_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    List_Reward_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    List_Reward_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    List_Reward_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Txt_RewardTitle_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Txt_RewardTitle_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Txt_RewardTitle_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Txt_RewardTitle_Justification = _SP.CommonDefine.WidgetLuaBindingType.ETextJustifyType,
    Txt_RewardTitle_ShrinkWrapWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    Txt_RewardTitle_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    Txt_RewardTitle_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Txt_RewardTitle_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Txt_RewardTitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    InputPrompt_LS_Txt_Key_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    InputPrompt_LS_Img_Progress_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    InputPrompt_LS_Img_Progress_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    InputPrompt_LS_Panel_Progress_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    InputPrompt_LS_Txt_Key_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    InputPrompt_LS_Txt_Key_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    InputPrompt_LS_Txt_Key_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    InputPrompt_LS_Txt_Key_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    InputPrompt_LS_Txt_Key_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    InputPrompt_LS_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    InputPrompt_LS_Img_Progress_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    InputPrompt_LS_Img_Progress_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    InputPrompt_LS_Img_Progress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    InputPrompt_LS_Img_Progress_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    InputPrompt_LS_Panel_Progress_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    InputPrompt_LS_Panel_Progress_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    InputPrompt_LS_Panel_Progress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    InputPrompt_LS_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    InputPrompt_LS_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    InputPrompt_LS_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    InputPrompt_LS_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    InputPrompt_LS_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    InputPrompt_LS_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    InputPrompt_LS_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    InputPrompt_LS_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    InputPrompt_LS_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    InputPrompt_LS_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Image_7_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Image_7_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Image_7_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Image_7_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Image_7_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Image_7_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Overlay_Reward_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Overlay_Reward_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Overlay_Reward_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Overlay_TopInfo_2_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Overlay_TopInfo_2_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Overlay_TopInfo_2_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Overlay_TopInfo_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Txt_Position_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Txt_Position_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Txt_Position_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Txt_Position_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Txt_Position_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Txt_Position_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Txt_Position_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Img_Position_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Img_Position_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Img_Position_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Img_Position_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Position_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Img_Position_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Overlay_Position_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Overlay_Position_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Overlay_Position_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Overlay_Position_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_TopInfo_1_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Overlay_TopInfo_1_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Overlay_TopInfo_1_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Overlay_TopInfo_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_MidInfo_2_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Overlay_MidInfo_2_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Overlay_MidInfo_2_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Overlay_MidInfo_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RichTxt_describe_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    RichTxt_describe_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RichTxt_describe_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RichTxt_describe_Justification = _SP.CommonDefine.WidgetLuaBindingType.ETextJustifyType,
    RichTxt_describe_ShrinkWrapWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    RichTxt_describe_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    RichTxt_describe_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    RichTxt_describe_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    SizeBox_Txt_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    SizeBox_Txt_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    SizeBox_Txt_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    SizeBox_Txt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SizeBox_Txt_HeightOverride = _SP.CommonDefine.WidgetLuaBindingType.float,
    SizeBox_Txt_WidthOverride = _SP.CommonDefine.WidgetLuaBindingType.float,
    Overlay_MidInfo_1_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Overlay_MidInfo_1_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Overlay_MidInfo_1_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Overlay_MidInfo_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_BigMap_Side_NPC_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_BigMap_Side_NPC_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_BigMap_Side_NPC_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_BigMap_Side_NPC_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_BigMap_Side_NPC_Base:OnShow Please override this function on Controller")
end

function c_UMG_BigMap_Side_NPC_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_BigMap_Side_NPC_Base:OnHidden Please override this function on Controller")
end

function c_UMG_BigMap_Side_NPC_Base:BindEvent_Btn_Close_Back_btn_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_BigMap_Side_NPC_Base:BindEvent_Btn_Close_Back_btn_OnUnhovered Please override this function on Controller")
end

function c_UMG_BigMap_Side_NPC_Base:BindEvent_Btn_Close_Back_btn_OnHovered()
  _SP.Logger.LogWarn("c_UMG_BigMap_Side_NPC_Base:BindEvent_Btn_Close_Back_btn_OnHovered Please override this function on Controller")
end

function c_UMG_BigMap_Side_NPC_Base:BindEvent_Btn_Close_Back_btn_OnReleased()
  _SP.Logger.LogWarn("c_UMG_BigMap_Side_NPC_Base:BindEvent_Btn_Close_Back_btn_OnReleased Please override this function on Controller")
end

function c_UMG_BigMap_Side_NPC_Base:BindEvent_Btn_Close_Back_btn_OnPressed()
  _SP.Logger.LogWarn("c_UMG_BigMap_Side_NPC_Base:BindEvent_Btn_Close_Back_btn_OnPressed Please override this function on Controller")
end

function c_UMG_BigMap_Side_NPC_Base:BindEvent_Btn_Close_Back_btn_OnClicked()
  _SP.Logger.LogWarn("c_UMG_BigMap_Side_NPC_Base:BindEvent_Btn_Close_Back_btn_OnClicked Please override this function on Controller")
end

function c_UMG_BigMap_Side_NPC_Base:BindEvent_Btn_Close_Close_Btn_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_BigMap_Side_NPC_Base:BindEvent_Btn_Close_Close_Btn_OnUnhovered Please override this function on Controller")
end

function c_UMG_BigMap_Side_NPC_Base:BindEvent_Btn_Close_Close_Btn_OnHovered()
  _SP.Logger.LogWarn("c_UMG_BigMap_Side_NPC_Base:BindEvent_Btn_Close_Close_Btn_OnHovered Please override this function on Controller")
end

function c_UMG_BigMap_Side_NPC_Base:BindEvent_Btn_Close_Close_Btn_OnReleased()
  _SP.Logger.LogWarn("c_UMG_BigMap_Side_NPC_Base:BindEvent_Btn_Close_Close_Btn_OnReleased Please override this function on Controller")
end

function c_UMG_BigMap_Side_NPC_Base:BindEvent_Btn_Close_Close_Btn_OnPressed()
  _SP.Logger.LogWarn("c_UMG_BigMap_Side_NPC_Base:BindEvent_Btn_Close_Close_Btn_OnPressed Please override this function on Controller")
end

function c_UMG_BigMap_Side_NPC_Base:BindEvent_Btn_Close_Close_Btn_OnClicked()
  _SP.Logger.LogWarn("c_UMG_BigMap_Side_NPC_Base:BindEvent_Btn_Close_Close_Btn_OnClicked Please override this function on Controller")
end

function c_UMG_BigMap_Side_NPC_Base:BindEvent_Btn_Left_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_BigMap_Side_NPC_Base:BindEvent_Btn_Left_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_BigMap_Side_NPC_Base:BindEvent_Txt_Tip_OnHyperLinkClicked()
  _SP.Logger.LogWarn("c_UMG_BigMap_Side_NPC_Base:BindEvent_Txt_Tip_OnHyperLinkClicked Please override this function on Controller")
end

function c_UMG_BigMap_Side_NPC_Base:BindEvent_Btn_Right_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_BigMap_Side_NPC_Base:BindEvent_Btn_Right_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_BigMap_Side_NPC_Base:BindEvent_List_Reward_BP_OnListInitFinished()
  _SP.Logger.LogWarn("c_UMG_BigMap_Side_NPC_Base:BindEvent_List_Reward_BP_OnListInitFinished Please override this function on Controller")
end

function c_UMG_BigMap_Side_NPC_Base:BindEvent_List_Reward_BP_OnEntryReleased()
  _SP.Logger.LogWarn("c_UMG_BigMap_Side_NPC_Base:BindEvent_List_Reward_BP_OnEntryReleased Please override this function on Controller")
end

function c_UMG_BigMap_Side_NPC_Base:BindEvent_List_Reward_BP_OnEntryInitialized()
  _SP.Logger.LogWarn("c_UMG_BigMap_Side_NPC_Base:BindEvent_List_Reward_BP_OnEntryInitialized Please override this function on Controller")
end

function c_UMG_BigMap_Side_NPC_Base:BindEvent_Txt_RewardTitle_OnHyperLinkClicked()
  _SP.Logger.LogWarn("c_UMG_BigMap_Side_NPC_Base:BindEvent_Txt_RewardTitle_OnHyperLinkClicked Please override this function on Controller")
end

function c_UMG_BigMap_Side_NPC_Base:BindEvent_RichTxt_describe_OnHyperLinkClicked()
  _SP.Logger.LogWarn("c_UMG_BigMap_Side_NPC_Base:BindEvent_RichTxt_describe_OnHyperLinkClicked Please override this function on Controller")
end

return c_UMG_BigMap_Side_NPC_Base
