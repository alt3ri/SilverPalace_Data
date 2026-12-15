local c_UMG_HuntDetailsUI_MonsterDetails_Popup_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_HuntDetailsUI_MonsterDetails_Popup_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    ItemInfo_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    ItemInfo_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ItemInfo_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    ItemInfo_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ItemInfo_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ItemInfo_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ItemInfo_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ItemInfo_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ItemInfo_Img_Line_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    ItemInfo_Img_Line_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ItemInfo_Img_Line_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    ItemInfo_Img_Line_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ItemInfo_Img_Line_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    ItemInfo_Img_Line_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    ItemInfo_Text_Description_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    ItemInfo_Text_Description_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ItemInfo_Text_Description_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    ItemInfo_Text_Description_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ItemInfo_Text_Description_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    ItemInfo_Text_Description_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    ItemInfo_Text_Description_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ScrollBox_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    ScrollBox_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ScrollBox_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    ScrollBox_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ScrollBox_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ScrollBox_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ScrollBox_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ScrollBox_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ScrollBox_Slot_ScrollBox_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    ScrollBox_Slot_ScrollBox_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ScrollBox_Slot_ScrollBox_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    ScrollBox_Slot_ScrollBox_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ScrollBox_SPScrollBox_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    ScrollBox_SPScrollBox_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ScrollBox_SPScrollBox_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    ScrollBox_SPScrollBox_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ScrollBox_FeatherMaskContainer_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    ScrollBox_FeatherMaskContainer_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ScrollBox_FeatherMaskContainer_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    ScrollBox_FeatherMaskContainer_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Name_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_Name_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_Name_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Name_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Name_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Name_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UniFallView_Item_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UniFallView_Item_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UniFallView_Item_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UniFallView_Item_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Tips_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_Tips_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_Tips_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Tips_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Tips_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Tips_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_Tips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Top_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Popup_Top_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Popup_Top_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Popup_Top_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Popup_Top_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Popup_Top_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Popup_Top_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Popup_Top_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Popup_Top_UMG_Common_Btn_CloseGroup_Btn_ClickArea_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Popup_Top_UMG_Common_Btn_CloseGroup_Img_Return_Hover_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Popup_Top_UMG_Common_Btn_CloseGroup_Img_Return_Hover_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Popup_Top_UMG_Common_Btn_CloseGroup_Img_Return_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Popup_Top_UMG_Common_Btn_CloseGroup_Img_Return_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Popup_Top_UMG_Common_Btn_CloseGroup_Wgs_Function_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Popup_Top_UMG_Common_Btn_CloseGroup_Btn_ClickArea_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Popup_Top_UMG_Common_Btn_CloseGroup_Btn_ClickArea_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Popup_Top_UMG_Common_Btn_CloseGroup_Btn_ClickArea_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_Popup_Top_UMG_Common_Btn_CloseGroup_Btn_ClickArea_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Popup_Top_UMG_Common_Btn_CloseGroup_Img_Return_Hover_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Popup_Top_UMG_Common_Btn_CloseGroup_Img_Return_Hover_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Popup_Top_UMG_Common_Btn_CloseGroup_Img_Return_Hover_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Popup_Top_UMG_Common_Btn_CloseGroup_Img_Return_Hover_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_Popup_Top_UMG_Common_Btn_CloseGroup_Img_Return_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Popup_Top_UMG_Common_Btn_CloseGroup_Img_Return_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Popup_Top_UMG_Common_Btn_CloseGroup_Img_Return_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Popup_Top_UMG_Common_Btn_CloseGroup_Img_Return_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_Popup_Top_UMG_Common_Btn_CloseGroup_Wgs_Function_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_Popup_Top_UMG_Common_Btn_CloseGroup_Wgs_Function_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Popup_Top_UMG_Common_Btn_CloseGroup_Wgs_Function_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Popup_Top_UMG_Common_Btn_CloseGroup_Wgs_Function_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Popup_Top_UMG_Common_Btn_CloseGroup_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    UMG_Popup_Top_UMG_Common_Btn_CloseGroup_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Popup_Top_UMG_Common_Btn_CloseGroup_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Popup_Top_UMG_Common_Btn_CloseGroup_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Popup_Top_UMG_Common_Btn_CloseGroup_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Popup_Top_UMG_Common_Btn_CloseGroup_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Popup_Top_UMG_Common_Btn_CloseGroup_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Top_UMG_Common_Btn_CloseGroup_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_Popup_Top_UMG_Common_Btn_CloseGroup_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Popup_Top_UMG_Common_Btn_CloseGroup_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Popup_Top_TextBlock_Title_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Popup_Top_TextBlock_Title_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Popup_Top_TextBlock_Title_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Popup_Top_TextBlock_Title_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Popup_Top_TextBlock_Title_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Popup_Top_TextBlock_Title_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    UMG_Popup_Top_TextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Top_Title_Root_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Popup_Top_Title_Root_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Popup_Top_Title_Root_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Popup_Top_Title_Root_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_ActionBar_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Overlay_ActionBar_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Overlay_ActionBar_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Overlay_ActionBar_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Frame_Popup_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Frame_Popup_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Frame_Popup_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Frame_Popup_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Frame_Popup_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Frame_Popup_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Frame_Popup_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Frame_Popup_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Frame_Popup_Spacer_XL_Bottom_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Frame_Popup_Spacer_XL_Bottom_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Frame_Popup_Spacer_XL_Bottom_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Frame_Popup_Spacer_XL_Bottom_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Frame_Popup_Slot_Bottom_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Frame_Popup_Slot_Bottom_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Frame_Popup_Slot_Bottom_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Frame_Popup_Slot_Bottom_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Frame_Popup_Slot_Content_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Frame_Popup_Slot_Content_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Frame_Popup_Slot_Content_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Frame_Popup_Slot_Content_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Frame_Popup_Slot_Top_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Frame_Popup_Slot_Top_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Frame_Popup_Slot_Top_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Frame_Popup_Slot_Top_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Frame_Popup_Slot_ActionBar_Gamepad_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Frame_Popup_Slot_ActionBar_Gamepad_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Frame_Popup_Slot_ActionBar_Gamepad_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Frame_Popup_Slot_ActionBar_Gamepad_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Frame_Popup_Size_Popup_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Frame_Popup_Size_Popup_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Frame_Popup_Size_Popup_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Frame_Popup_Size_Popup_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Frame_Popup_Size_Popup_HeightOverride = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Frame_Popup_Size_Popup_WidthOverride = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Btn_Info_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Text_Info_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Btn_Info_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Btn_Info_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Btn_Info_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Btn_Info_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Text_Info_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Text_Info_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Text_Info_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Text_Info_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Text_Info_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Focus_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Focus_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Focus_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Focus_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Focus_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Focus_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Focus_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Focus_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Focus_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Focus_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Btn_ClickArea_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Btn_ClickArea_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Btn_ClickArea_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Btn_ClickArea_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Btn_ClickArea_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Hover_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Hover_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Hover_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Hover_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Hover_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Hover_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Hover_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Hover_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Hover_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Hover_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Focus_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Focus_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Focus_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Focus_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Focus_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Focus_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Focus_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Focus_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Focus_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Focus_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_Key_Console_Txt_Key_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_Key_Console_Img_Progress_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_Key_Console_Img_Progress_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_Key_Console_Panel_Progress_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_Key_Console_Txt_Key_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_Key_Console_Txt_Key_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_Key_Console_Txt_Key_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_Key_Console_Txt_Key_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_Key_Console_Txt_Key_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_Key_Console_Img_Progress_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_Key_Console_Img_Progress_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_Key_Console_Img_Progress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_Key_Console_Img_Progress_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_Key_Console_Panel_Progress_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_Key_Console_Panel_Progress_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_Key_Console_Panel_Progress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_Key_Console_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_Key_Console_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_Key_Console_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_Key_Console_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_Key_Console_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_Key_Console_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_Key_Console_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_Key_Console_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_Key_Console_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Frame_Popup_Btn_Close_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Frame_Popup_Btn_Close_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Frame_Popup_Btn_Close_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Frame_Popup_Btn_Close_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_Common_Frame_Popup_Btn_Close_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool
  }
  _SP.Logger.LogWarn("c_UMG_HuntDetailsUI_MonsterDetails_Popup_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_HuntDetailsUI_MonsterDetails_Popup_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_HuntDetailsUI_MonsterDetails_Popup_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_HuntDetailsUI_MonsterDetails_Popup_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_HuntDetailsUI_MonsterDetails_Popup_Base:OnShow Please override this function on Controller")
end

function c_UMG_HuntDetailsUI_MonsterDetails_Popup_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_HuntDetailsUI_MonsterDetails_Popup_Base:OnHidden Please override this function on Controller")
end

function c_UMG_HuntDetailsUI_MonsterDetails_Popup_Base:BindEvent_ScrollBox_SPScrollBox_OnScrollBarVisibilityChanged()
  _SP.Logger.LogWarn("c_UMG_HuntDetailsUI_MonsterDetails_Popup_Base:BindEvent_ScrollBox_SPScrollBox_OnScrollBarVisibilityChanged Please override this function on Controller")
end

function c_UMG_HuntDetailsUI_MonsterDetails_Popup_Base:BindEvent_ScrollBox_SPScrollBox_OnUserScrolled()
  _SP.Logger.LogWarn("c_UMG_HuntDetailsUI_MonsterDetails_Popup_Base:BindEvent_ScrollBox_SPScrollBox_OnUserScrolled Please override this function on Controller")
end

function c_UMG_HuntDetailsUI_MonsterDetails_Popup_Base:BindEvent_UniFallView_Item_BP_OnListInitFinished()
  _SP.Logger.LogWarn("c_UMG_HuntDetailsUI_MonsterDetails_Popup_Base:BindEvent_UniFallView_Item_BP_OnListInitFinished Please override this function on Controller")
end

function c_UMG_HuntDetailsUI_MonsterDetails_Popup_Base:BindEvent_UniFallView_Item_BP_OnEntryReleased()
  _SP.Logger.LogWarn("c_UMG_HuntDetailsUI_MonsterDetails_Popup_Base:BindEvent_UniFallView_Item_BP_OnEntryReleased Please override this function on Controller")
end

function c_UMG_HuntDetailsUI_MonsterDetails_Popup_Base:BindEvent_UniFallView_Item_BP_OnEntryInitialized()
  _SP.Logger.LogWarn("c_UMG_HuntDetailsUI_MonsterDetails_Popup_Base:BindEvent_UniFallView_Item_BP_OnEntryInitialized Please override this function on Controller")
end

function c_UMG_HuntDetailsUI_MonsterDetails_Popup_Base:BindEvent_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_HuntDetailsUI_MonsterDetails_Popup_Base:BindEvent_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_HuntDetailsUI_MonsterDetails_Popup_Base:BindEvent_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_HuntDetailsUI_MonsterDetails_Popup_Base:BindEvent_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_HuntDetailsUI_MonsterDetails_Popup_Base:BindEvent_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_HuntDetailsUI_MonsterDetails_Popup_Base:BindEvent_UMG_Common_Frame_Popup_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_HuntDetailsUI_MonsterDetails_Popup_Base:BindEvent_UMG_Common_Frame_Popup_Btn_Close_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_HuntDetailsUI_MonsterDetails_Popup_Base:BindEvent_UMG_Common_Frame_Popup_Btn_Close_OnUnhovered Please override this function on Controller")
end

function c_UMG_HuntDetailsUI_MonsterDetails_Popup_Base:BindEvent_UMG_Common_Frame_Popup_Btn_Close_OnHovered()
  _SP.Logger.LogWarn("c_UMG_HuntDetailsUI_MonsterDetails_Popup_Base:BindEvent_UMG_Common_Frame_Popup_Btn_Close_OnHovered Please override this function on Controller")
end

function c_UMG_HuntDetailsUI_MonsterDetails_Popup_Base:BindEvent_UMG_Common_Frame_Popup_Btn_Close_OnReleased()
  _SP.Logger.LogWarn("c_UMG_HuntDetailsUI_MonsterDetails_Popup_Base:BindEvent_UMG_Common_Frame_Popup_Btn_Close_OnReleased Please override this function on Controller")
end

function c_UMG_HuntDetailsUI_MonsterDetails_Popup_Base:BindEvent_UMG_Common_Frame_Popup_Btn_Close_OnPressed()
  _SP.Logger.LogWarn("c_UMG_HuntDetailsUI_MonsterDetails_Popup_Base:BindEvent_UMG_Common_Frame_Popup_Btn_Close_OnPressed Please override this function on Controller")
end

function c_UMG_HuntDetailsUI_MonsterDetails_Popup_Base:BindEvent_UMG_Common_Frame_Popup_Btn_Close_OnClicked()
  _SP.Logger.LogWarn("c_UMG_HuntDetailsUI_MonsterDetails_Popup_Base:BindEvent_UMG_Common_Frame_Popup_Btn_Close_OnClicked Please override this function on Controller")
end

return c_UMG_HuntDetailsUI_MonsterDetails_Popup_Base
