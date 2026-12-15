local c_UMG_ClueBoardNew_ClueBase_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_ClueBoardNew_ClueBase_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_ClueBoardNew_SidePanel_Txt_SidePanelTitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_ClueBoardNew_SidePanel_Txt_SidePanelDes_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    AddButtonList_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    AddButtonList_Btn_Right_UMG_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    AddButtonList_Btn_Right_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_ClueBoardNew_DragPanel_Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_ClueBoardNew_DragPanel_Txt_DragHint_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    AddButtonList_Btn_Right_Switcher_Device_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    AddButtonList_Btn_Left_UMG_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    AddButtonList_Btn_Left_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_WBP_Common_Title_Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    AddButtonList_Btn_Left_Switcher_Device_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_ClueBoardNew_DragPanel_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    TextBlock_NoItemTips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Switcher_ListState_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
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
    UMG_Common_Top_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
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
    UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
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
    UMG_Common_Top_UMG_Common_TopInfo_Group_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_UMG_Common_TopInfo_Group_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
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
    Slot_DetailPanel_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_DetailPanel_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Slot_DetailPanel_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Slot_DetailPanel_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_ClueBoardNew_SidePanel_Txt_SidePanelTitle_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    UMG_ClueBoardNew_SidePanel_Txt_SidePanelTitle_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_SidePanel_Txt_SidePanelTitle_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ClueBoardNew_SidePanel_Txt_SidePanelTitle_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_SidePanel_Txt_SidePanelTitle_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_SidePanel_Txt_SidePanelTitle_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_ClueBoardNew_SidePanel_Txt_SidePanelDes_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    UMG_ClueBoardNew_SidePanel_Txt_SidePanelDes_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_SidePanel_Txt_SidePanelDes_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ClueBoardNew_SidePanel_Txt_SidePanelDes_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_SidePanel_Txt_SidePanelDes_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_SidePanel_Txt_SidePanelDes_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_ClueBoardNew_SidePanel_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_SidePanel_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_SidePanel_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_SidePanel_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_SidePanel_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ClueBoardNew_SidePanel_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_SidePanel_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_SidePanel_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Switcher_ListState_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Switcher_ListState_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Switcher_ListState_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Switcher_ListState_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UniFallView_Item_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UniFallView_Item_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UniFallView_Item_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UniFallView_Item_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    TextBlock_NoItemTips_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    TextBlock_NoItemTips_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    TextBlock_NoItemTips_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    TextBlock_NoItemTips_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    TextBlock_NoItemTips_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    TextBlock_NoItemTips_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Slot_DragArea_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Slot_DragArea_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Slot_DragArea_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Slot_DragArea_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_ClueBoardNew_DragPanel_CanvasPanel_Input_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ClueBoardNew_DragPanel_CanvasPanel_Input_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_DragPanel_CanvasPanel_Input_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_DragPanel_CanvasPanel_Input_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_ClueBoardNew_DragPanel_Img_HotSpot_Error_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_ClueBoardNew_DragPanel_Img_HotSpot_Error_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_ClueBoardNew_DragPanel_Img_HotSpot_Error_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ClueBoardNew_DragPanel_Img_HotSpot_Error_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_DragPanel_Img_HotSpot_Error_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_DragPanel_Img_HotSpot_Error_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_ClueBoardNew_DragPanel_Img_HotSpot_Normal_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_ClueBoardNew_DragPanel_Img_HotSpot_Normal_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_ClueBoardNew_DragPanel_Img_HotSpot_Normal_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ClueBoardNew_DragPanel_Img_HotSpot_Normal_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_DragPanel_Img_HotSpot_Normal_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_DragPanel_Img_HotSpot_Normal_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_ClueBoardNew_DragPanel_Hover_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_DragPanel_Hover_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_DragPanel_Hover_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_ClueBoardNew_DragPanel_Hover_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_ClueBoardNew_DragPanel_Hover_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ClueBoardNew_DragPanel_Hover_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_DragPanel_Hover_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_DragPanel_Hover_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_DragPanel_Hover_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_DragPanel_Hover_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    UMG_ClueBoardNew_DragPanel_Txt_Title_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_DragPanel_Txt_Title_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_DragPanel_Txt_Title_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_DragPanel_Txt_Title_ShrinkWrapWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_DragPanel_Txt_Title_Justification = _SP.CommonDefine.WidgetLuaBindingType.ETextJustifyType,
    UMG_ClueBoardNew_DragPanel_Txt_Title_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ClueBoardNew_DragPanel_Txt_Title_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_DragPanel_Txt_Title_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_ClueBoardNew_DragPanel_DragWidget_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ClueBoardNew_DragPanel_DragWidget_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_DragPanel_DragWidget_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_DragPanel_DragWidget_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_ClueBoardNew_DragPanel_Switcher_DragAreaBg_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ClueBoardNew_DragPanel_Switcher_DragAreaBg_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_DragPanel_Switcher_DragAreaBg_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_DragPanel_Switcher_DragAreaBg_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_ClueBoardNew_DragPanel_Switcher_DragAreaBg_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_ClueBoardNew_DragPanel_Txt_DragHint_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_DragPanel_Txt_DragHint_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_DragPanel_Txt_DragHint_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_DragPanel_Txt_DragHint_ShrinkWrapWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_DragPanel_Txt_DragHint_Justification = _SP.CommonDefine.WidgetLuaBindingType.ETextJustifyType,
    UMG_ClueBoardNew_DragPanel_Txt_DragHint_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ClueBoardNew_DragPanel_Txt_DragHint_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_DragPanel_Txt_DragHint_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_ClueBoardNew_DragPanel_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_DragPanel_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_DragPanel_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_DragPanel_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_DragPanel_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ClueBoardNew_DragPanel_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ClueBoardNew_DragPanel_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    AddButtonList_Panel_Scale_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    AddButtonList_Panel_Scale_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    AddButtonList_Panel_Scale_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    AddButtonList_Panel_Scale_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    AddButtonList_Btn_Left_Switcher_Device_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    AddButtonList_Btn_Left_Switcher_Device_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    AddButtonList_Btn_Left_Switcher_Device_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    AddButtonList_Btn_Left_Switcher_Device_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    AddButtonList_Btn_Left_Img_Icon_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    AddButtonList_Btn_Left_Img_Icon_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    AddButtonList_Btn_Left_Img_Icon_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    AddButtonList_Btn_Left_Img_Icon_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    AddButtonList_Btn_Left_Img_Icon_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    AddButtonList_Btn_Left_Img_Icon_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    AddButtonList_Btn_Left_Img_Hover_Right_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    AddButtonList_Btn_Left_Img_Hover_Right_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    AddButtonList_Btn_Left_Img_Hover_Right_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    AddButtonList_Btn_Left_Img_Hover_Right_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    AddButtonList_Btn_Left_Img_Hover_Right_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    AddButtonList_Btn_Left_Img_Hover_Right_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    AddButtonList_Btn_Left_Btn_ClickArea_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    AddButtonList_Btn_Left_Btn_ClickArea_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    AddButtonList_Btn_Left_Btn_ClickArea_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    AddButtonList_Btn_Left_Btn_ClickArea_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    AddButtonList_Btn_Left_Btn_ClickArea_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    AddButtonList_Btn_Left_UMG_InputPrompt_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    AddButtonList_Btn_Left_UMG_InputPrompt_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    AddButtonList_Btn_Left_UMG_InputPrompt_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    AddButtonList_Btn_Left_UMG_InputPrompt_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    AddButtonList_Btn_Left_UMG_InputPrompt_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    AddButtonList_Btn_Left_UMG_InputPrompt_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    AddButtonList_Btn_Left_UMG_InputPrompt_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    AddButtonList_Btn_Left_UMG_InputPrompt_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    AddButtonList_Btn_Left_UMG_InputPrompt_Panel_Progress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    AddButtonList_Btn_Left_UMG_InputPrompt_Panel_Progress_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    AddButtonList_Btn_Left_UMG_InputPrompt_Panel_Progress_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    AddButtonList_Btn_Left_UMG_InputPrompt_Img_Progress_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    AddButtonList_Btn_Left_UMG_InputPrompt_Img_Progress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    AddButtonList_Btn_Left_UMG_InputPrompt_Img_Progress_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    AddButtonList_Btn_Left_UMG_InputPrompt_Img_Progress_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    AddButtonList_Btn_Left_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    AddButtonList_Btn_Left_UMG_InputPrompt_Txt_Key_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    AddButtonList_Btn_Left_UMG_InputPrompt_Txt_Key_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    AddButtonList_Btn_Left_UMG_InputPrompt_Txt_Key_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    AddButtonList_Btn_Left_UMG_InputPrompt_Txt_Key_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    AddButtonList_Btn_Left_UMG_InputPrompt_Txt_Key_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    AddButtonList_Btn_Left_UMG_InputPrompt_Panel_Progress_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    AddButtonList_Btn_Left_UMG_InputPrompt_Img_Progress_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    AddButtonList_Btn_Left_UMG_InputPrompt_Img_Progress_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    AddButtonList_Btn_Left_UMG_InputPrompt_Txt_Key_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    AddButtonList_Btn_Left_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    AddButtonList_Btn_Left_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    AddButtonList_Btn_Left_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    AddButtonList_Btn_Left_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    AddButtonList_Btn_Left_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    AddButtonList_Btn_Left_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    AddButtonList_Btn_Left_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    AddButtonList_Btn_Left_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    AddButtonList_List_AddBtn_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    AddButtonList_List_AddBtn_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    AddButtonList_List_AddBtn_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    AddButtonList_List_AddBtn_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    AddButtonList_Btn_Right_Switcher_Device_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    AddButtonList_Btn_Right_Switcher_Device_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    AddButtonList_Btn_Right_Switcher_Device_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    AddButtonList_Btn_Right_Switcher_Device_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    AddButtonList_Btn_Right_Img_Icon_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    AddButtonList_Btn_Right_Img_Icon_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    AddButtonList_Btn_Right_Img_Icon_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    AddButtonList_Btn_Right_Img_Icon_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    AddButtonList_Btn_Right_Img_Icon_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    AddButtonList_Btn_Right_Img_Icon_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    AddButtonList_Btn_Right_Img_Hover_Right_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    AddButtonList_Btn_Right_Img_Hover_Right_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    AddButtonList_Btn_Right_Img_Hover_Right_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    AddButtonList_Btn_Right_Img_Hover_Right_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    AddButtonList_Btn_Right_Img_Hover_Right_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    AddButtonList_Btn_Right_Img_Hover_Right_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    AddButtonList_Btn_Right_Btn_ClickArea_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    AddButtonList_Btn_Right_Btn_ClickArea_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    AddButtonList_Btn_Right_Btn_ClickArea_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    AddButtonList_Btn_Right_Btn_ClickArea_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    AddButtonList_Btn_Right_Btn_ClickArea_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    AddButtonList_Btn_Right_UMG_InputPrompt_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    AddButtonList_Btn_Right_UMG_InputPrompt_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    AddButtonList_Btn_Right_UMG_InputPrompt_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    AddButtonList_Btn_Right_UMG_InputPrompt_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    AddButtonList_Btn_Right_UMG_InputPrompt_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    AddButtonList_Btn_Right_UMG_InputPrompt_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    AddButtonList_Btn_Right_UMG_InputPrompt_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    AddButtonList_Btn_Right_UMG_InputPrompt_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    AddButtonList_Btn_Right_UMG_InputPrompt_Panel_Progress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    AddButtonList_Btn_Right_UMG_InputPrompt_Panel_Progress_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    AddButtonList_Btn_Right_UMG_InputPrompt_Panel_Progress_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    AddButtonList_Btn_Right_UMG_InputPrompt_Img_Progress_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    AddButtonList_Btn_Right_UMG_InputPrompt_Img_Progress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    AddButtonList_Btn_Right_UMG_InputPrompt_Img_Progress_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    AddButtonList_Btn_Right_UMG_InputPrompt_Img_Progress_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    AddButtonList_Btn_Right_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    AddButtonList_Btn_Right_UMG_InputPrompt_Txt_Key_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    AddButtonList_Btn_Right_UMG_InputPrompt_Txt_Key_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    AddButtonList_Btn_Right_UMG_InputPrompt_Txt_Key_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    AddButtonList_Btn_Right_UMG_InputPrompt_Txt_Key_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    AddButtonList_Btn_Right_UMG_InputPrompt_Txt_Key_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    AddButtonList_Btn_Right_UMG_InputPrompt_Panel_Progress_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    AddButtonList_Btn_Right_UMG_InputPrompt_Img_Progress_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    AddButtonList_Btn_Right_UMG_InputPrompt_Img_Progress_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    AddButtonList_Btn_Right_UMG_InputPrompt_Txt_Key_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    AddButtonList_Btn_Right_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    AddButtonList_Btn_Right_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    AddButtonList_Btn_Right_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    AddButtonList_Btn_Right_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    AddButtonList_Btn_Right_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    AddButtonList_Btn_Right_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    AddButtonList_Btn_Right_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    AddButtonList_Btn_Right_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    AddButtonList_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    AddButtonList_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    AddButtonList_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    AddButtonList_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    AddButtonList_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    AddButtonList_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    AddButtonList_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Top_Btn_Home_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_Btn_Home_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_Btn_Home_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_Common_Top_Btn_Home_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_Btn_Home_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_Btn_Home_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_Btn_Home_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_Btn_Home_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_Btn_Home_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    Panel_DragArea_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Panel_DragArea_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Panel_DragArea_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Panel_DragArea_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Close_Left_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Close_Left_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Btn_Close_Left_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Close_Left_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Close_Left_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Close_Right_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Close_Right_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Btn_Close_Right_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Close_Right_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Close_Right_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Close_Top_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Close_Top_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Btn_Close_Top_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Close_Top_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Close_Top_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Close_Bottom_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Close_Bottom_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Btn_Close_Bottom_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Close_Bottom_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Close_Bottom_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle
  }
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_ClueBase_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_ClueBoardNew_ClueBase_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_ClueBase_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_ClueBoardNew_ClueBase_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_ClueBase_Base:OnShow Please override this function on Controller")
end

function c_UMG_ClueBoardNew_ClueBase_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_ClueBase_Base:OnHidden Please override this function on Controller")
end

function c_UMG_ClueBoardNew_ClueBase_Base:BindEvent_UMG_Common_Top_WBP_Common_Title_Txt_System_OnHyperLinkClicked()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_ClueBase_Base:BindEvent_UMG_Common_Top_WBP_Common_Title_Txt_System_OnHyperLinkClicked Please override this function on Controller")
end

function c_UMG_ClueBoardNew_ClueBase_Base:BindEvent_UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_ClueBase_Base:BindEvent_UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_ClueBoardNew_ClueBase_Base:BindEvent_UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_ClueBase_Base:BindEvent_UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_ClueBoardNew_ClueBase_Base:BindEvent_UMG_Common_Top_Btn_Home_Btn_ClickArea_OnClicked()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_ClueBase_Base:BindEvent_UMG_Common_Top_Btn_Home_Btn_ClickArea_OnClicked Please override this function on Controller")
end

function c_UMG_ClueBoardNew_ClueBase_Base:BindEvent_UMG_Common_Top_Btn_Home_Btn_ClickArea_OnPressed()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_ClueBase_Base:BindEvent_UMG_Common_Top_Btn_Home_Btn_ClickArea_OnPressed Please override this function on Controller")
end

function c_UMG_ClueBoardNew_ClueBase_Base:BindEvent_UMG_Common_Top_Btn_Home_Btn_ClickArea_OnReleased()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_ClueBase_Base:BindEvent_UMG_Common_Top_Btn_Home_Btn_ClickArea_OnReleased Please override this function on Controller")
end

function c_UMG_ClueBoardNew_ClueBase_Base:BindEvent_UMG_Common_Top_Btn_Home_Btn_ClickArea_OnHovered()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_ClueBase_Base:BindEvent_UMG_Common_Top_Btn_Home_Btn_ClickArea_OnHovered Please override this function on Controller")
end

function c_UMG_ClueBoardNew_ClueBase_Base:BindEvent_UMG_Common_Top_Btn_Home_Btn_ClickArea_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_ClueBase_Base:BindEvent_UMG_Common_Top_Btn_Home_Btn_ClickArea_OnUnhovered Please override this function on Controller")
end

function c_UMG_ClueBoardNew_ClueBase_Base:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_ClueBase_Base:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_ClueBoardNew_ClueBase_Base:BindEvent_UniFallView_Item_BP_OnEntryInitialized()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_ClueBase_Base:BindEvent_UniFallView_Item_BP_OnEntryInitialized Please override this function on Controller")
end

function c_UMG_ClueBoardNew_ClueBase_Base:BindEvent_UniFallView_Item_BP_OnEntryReleased()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_ClueBase_Base:BindEvent_UniFallView_Item_BP_OnEntryReleased Please override this function on Controller")
end

function c_UMG_ClueBoardNew_ClueBase_Base:BindEvent_UniFallView_Item_BP_OnListInitFinished()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_ClueBase_Base:BindEvent_UniFallView_Item_BP_OnListInitFinished Please override this function on Controller")
end

function c_UMG_ClueBoardNew_ClueBase_Base:BindEvent_UMG_ClueBoardNew_DragPanel_Txt_Title_OnHyperLinkClicked()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_ClueBase_Base:BindEvent_UMG_ClueBoardNew_DragPanel_Txt_Title_OnHyperLinkClicked Please override this function on Controller")
end

function c_UMG_ClueBoardNew_ClueBase_Base:BindEvent_UMG_ClueBoardNew_DragPanel_Txt_DragHint_OnHyperLinkClicked()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_ClueBase_Base:BindEvent_UMG_ClueBoardNew_DragPanel_Txt_DragHint_OnHyperLinkClicked Please override this function on Controller")
end

function c_UMG_ClueBoardNew_ClueBase_Base:BindEvent_AddButtonList_Btn_Left_Btn_ClickArea_OnClicked()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_ClueBase_Base:BindEvent_AddButtonList_Btn_Left_Btn_ClickArea_OnClicked Please override this function on Controller")
end

function c_UMG_ClueBoardNew_ClueBase_Base:BindEvent_AddButtonList_Btn_Left_Btn_ClickArea_OnPressed()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_ClueBase_Base:BindEvent_AddButtonList_Btn_Left_Btn_ClickArea_OnPressed Please override this function on Controller")
end

function c_UMG_ClueBoardNew_ClueBase_Base:BindEvent_AddButtonList_Btn_Left_Btn_ClickArea_OnReleased()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_ClueBase_Base:BindEvent_AddButtonList_Btn_Left_Btn_ClickArea_OnReleased Please override this function on Controller")
end

function c_UMG_ClueBoardNew_ClueBase_Base:BindEvent_AddButtonList_Btn_Left_Btn_ClickArea_OnHovered()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_ClueBase_Base:BindEvent_AddButtonList_Btn_Left_Btn_ClickArea_OnHovered Please override this function on Controller")
end

function c_UMG_ClueBoardNew_ClueBase_Base:BindEvent_AddButtonList_Btn_Left_Btn_ClickArea_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_ClueBase_Base:BindEvent_AddButtonList_Btn_Left_Btn_ClickArea_OnUnhovered Please override this function on Controller")
end

function c_UMG_ClueBoardNew_ClueBase_Base:BindEvent_AddButtonList_List_AddBtn_BP_OnEntryInitialized()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_ClueBase_Base:BindEvent_AddButtonList_List_AddBtn_BP_OnEntryInitialized Please override this function on Controller")
end

function c_UMG_ClueBoardNew_ClueBase_Base:BindEvent_AddButtonList_List_AddBtn_BP_OnEntryReleased()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_ClueBase_Base:BindEvent_AddButtonList_List_AddBtn_BP_OnEntryReleased Please override this function on Controller")
end

function c_UMG_ClueBoardNew_ClueBase_Base:BindEvent_AddButtonList_List_AddBtn_BP_OnListInitFinished()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_ClueBase_Base:BindEvent_AddButtonList_List_AddBtn_BP_OnListInitFinished Please override this function on Controller")
end

function c_UMG_ClueBoardNew_ClueBase_Base:BindEvent_AddButtonList_Btn_Right_Btn_ClickArea_OnClicked()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_ClueBase_Base:BindEvent_AddButtonList_Btn_Right_Btn_ClickArea_OnClicked Please override this function on Controller")
end

function c_UMG_ClueBoardNew_ClueBase_Base:BindEvent_AddButtonList_Btn_Right_Btn_ClickArea_OnPressed()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_ClueBase_Base:BindEvent_AddButtonList_Btn_Right_Btn_ClickArea_OnPressed Please override this function on Controller")
end

function c_UMG_ClueBoardNew_ClueBase_Base:BindEvent_AddButtonList_Btn_Right_Btn_ClickArea_OnReleased()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_ClueBase_Base:BindEvent_AddButtonList_Btn_Right_Btn_ClickArea_OnReleased Please override this function on Controller")
end

function c_UMG_ClueBoardNew_ClueBase_Base:BindEvent_AddButtonList_Btn_Right_Btn_ClickArea_OnHovered()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_ClueBase_Base:BindEvent_AddButtonList_Btn_Right_Btn_ClickArea_OnHovered Please override this function on Controller")
end

function c_UMG_ClueBoardNew_ClueBase_Base:BindEvent_AddButtonList_Btn_Right_Btn_ClickArea_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_ClueBase_Base:BindEvent_AddButtonList_Btn_Right_Btn_ClickArea_OnUnhovered Please override this function on Controller")
end

function c_UMG_ClueBoardNew_ClueBase_Base:BindEvent_Btn_Close_Left_OnClicked()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_ClueBase_Base:BindEvent_Btn_Close_Left_OnClicked Please override this function on Controller")
end

function c_UMG_ClueBoardNew_ClueBase_Base:BindEvent_Btn_Close_Left_OnPressed()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_ClueBase_Base:BindEvent_Btn_Close_Left_OnPressed Please override this function on Controller")
end

function c_UMG_ClueBoardNew_ClueBase_Base:BindEvent_Btn_Close_Left_OnReleased()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_ClueBase_Base:BindEvent_Btn_Close_Left_OnReleased Please override this function on Controller")
end

function c_UMG_ClueBoardNew_ClueBase_Base:BindEvent_Btn_Close_Left_OnHovered()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_ClueBase_Base:BindEvent_Btn_Close_Left_OnHovered Please override this function on Controller")
end

function c_UMG_ClueBoardNew_ClueBase_Base:BindEvent_Btn_Close_Left_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_ClueBase_Base:BindEvent_Btn_Close_Left_OnUnhovered Please override this function on Controller")
end

function c_UMG_ClueBoardNew_ClueBase_Base:BindEvent_Btn_Close_Right_OnClicked()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_ClueBase_Base:BindEvent_Btn_Close_Right_OnClicked Please override this function on Controller")
end

function c_UMG_ClueBoardNew_ClueBase_Base:BindEvent_Btn_Close_Right_OnPressed()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_ClueBase_Base:BindEvent_Btn_Close_Right_OnPressed Please override this function on Controller")
end

function c_UMG_ClueBoardNew_ClueBase_Base:BindEvent_Btn_Close_Right_OnReleased()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_ClueBase_Base:BindEvent_Btn_Close_Right_OnReleased Please override this function on Controller")
end

function c_UMG_ClueBoardNew_ClueBase_Base:BindEvent_Btn_Close_Right_OnHovered()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_ClueBase_Base:BindEvent_Btn_Close_Right_OnHovered Please override this function on Controller")
end

function c_UMG_ClueBoardNew_ClueBase_Base:BindEvent_Btn_Close_Right_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_ClueBase_Base:BindEvent_Btn_Close_Right_OnUnhovered Please override this function on Controller")
end

function c_UMG_ClueBoardNew_ClueBase_Base:BindEvent_Btn_Close_Top_OnClicked()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_ClueBase_Base:BindEvent_Btn_Close_Top_OnClicked Please override this function on Controller")
end

function c_UMG_ClueBoardNew_ClueBase_Base:BindEvent_Btn_Close_Top_OnPressed()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_ClueBase_Base:BindEvent_Btn_Close_Top_OnPressed Please override this function on Controller")
end

function c_UMG_ClueBoardNew_ClueBase_Base:BindEvent_Btn_Close_Top_OnReleased()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_ClueBase_Base:BindEvent_Btn_Close_Top_OnReleased Please override this function on Controller")
end

function c_UMG_ClueBoardNew_ClueBase_Base:BindEvent_Btn_Close_Top_OnHovered()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_ClueBase_Base:BindEvent_Btn_Close_Top_OnHovered Please override this function on Controller")
end

function c_UMG_ClueBoardNew_ClueBase_Base:BindEvent_Btn_Close_Top_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_ClueBase_Base:BindEvent_Btn_Close_Top_OnUnhovered Please override this function on Controller")
end

function c_UMG_ClueBoardNew_ClueBase_Base:BindEvent_Btn_Close_Bottom_OnClicked()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_ClueBase_Base:BindEvent_Btn_Close_Bottom_OnClicked Please override this function on Controller")
end

function c_UMG_ClueBoardNew_ClueBase_Base:BindEvent_Btn_Close_Bottom_OnPressed()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_ClueBase_Base:BindEvent_Btn_Close_Bottom_OnPressed Please override this function on Controller")
end

function c_UMG_ClueBoardNew_ClueBase_Base:BindEvent_Btn_Close_Bottom_OnReleased()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_ClueBase_Base:BindEvent_Btn_Close_Bottom_OnReleased Please override this function on Controller")
end

function c_UMG_ClueBoardNew_ClueBase_Base:BindEvent_Btn_Close_Bottom_OnHovered()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_ClueBase_Base:BindEvent_Btn_Close_Bottom_OnHovered Please override this function on Controller")
end

function c_UMG_ClueBoardNew_ClueBase_Base:BindEvent_Btn_Close_Bottom_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_ClueBoardNew_ClueBase_Base:BindEvent_Btn_Close_Bottom_OnUnhovered Please override this function on Controller")
end

return c_UMG_ClueBoardNew_ClueBase_Base
