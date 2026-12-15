local Logger = require("Global.Common.Logger")
local c_UMG_BigMap_Main = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_BigMap_Main:OnConstruct()
  self.bCtrlPressed = false
  self.bCloseLeaveIndoor = false
  self.bTagListSelectBoxVisible = false
  self.bTagSelected = false
  self.BigMapSys = self.ParentSubModule.SubSystems.BigMap
  self.BindID_BigMapActive = self.BigMapSys.BigMapActive:Register(self, self.OnBigMapActive)
  self.WhitelistTags = {}
end

function c_UMG_BigMap_Main:OnInitialize(WaitingList)
  self.GeneratedVMBindInfo_ReadOnly = {
    FrameFocusVisibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Oly_Exploration_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    IndoorNameVisibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    IndoorName = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Panel_Task_Slot_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Panel_Task_Slot_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Panel_Task_Slot_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Panel_Task_Slot_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Panel_Task_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Panel_Task_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Panel_Task_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Panel_Task_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Oly_Exploration_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Oly_Exploration_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Oly_Exploration_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Mobile_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Mobile_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Mobile_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Mobile_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    PC_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    PC_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    PC_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    PC_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    WidgetSwitcher_View_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    WidgetSwitcher_View_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    WidgetSwitcher_View_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    WidgetSwitcher_View_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    WidgetSwitcher_View_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CanvasPanel_LowLayer_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    CanvasPanel_LowLayer_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    CanvasPanel_LowLayer_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    CanvasPanel_LowLayer_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Txt_Floor_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Txt_Floor_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Txt_Floor_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Txt_Floor_Justification = _SP.CommonDefine.WidgetLuaBindingType.ETextJustifyType,
    Txt_Floor_ShrinkWrapWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    Txt_Floor_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    Txt_Floor_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Txt_Floor_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Panel_Floor_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Panel_Floor_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Panel_Floor_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Top_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Top_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Top_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_Btn_ClickArea_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_Img_Return_Hover_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_Img_Return_Hover_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_Img_Return_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_Img_Return_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_Wgs_Function_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_Btn_ClickArea_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_Btn_ClickArea_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_Btn_ClickArea_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_Btn_ClickArea_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_Img_Return_Hover_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_Img_Return_Hover_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_Img_Return_Hover_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_Img_Return_Hover_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_Img_Return_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_Img_Return_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_Img_Return_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_Img_Return_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_Wgs_Function_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_Wgs_Function_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_Wgs_Function_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_Wgs_Function_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_Btn_Home_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    UMG_Common_Top_Btn_Home_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_Btn_Home_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_Btn_Home_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_Btn_Home_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_Btn_Home_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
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
    UMG_Common_Top_UMG_Common_TopInfo_Group_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    UMG_Common_Top_UMG_Common_TopInfo_Group_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_UMG_Common_TopInfo_Group_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_UMG_Common_TopInfo_Group_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_Common_Top_UMG_Common_TopInfo_Group_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Btn_Info_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Text_Info_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Btn_Info_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Btn_Info_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Btn_Info_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Btn_Info_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Text_Info_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Text_Info_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Text_Info_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Text_Info_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Text_Info_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Focus_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Focus_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Focus_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Focus_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Focus_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Focus_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Focus_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Focus_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Focus_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_Focus_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Btn_ClickArea_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Btn_ClickArea_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Btn_ClickArea_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Btn_ClickArea_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Btn_ClickArea_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Hover_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Hover_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Hover_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Hover_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Hover_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Hover_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Hover_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Hover_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Hover_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Hover_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Focus_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Focus_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Focus_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Focus_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Focus_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Focus_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Focus_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Focus_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Focus_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_UMG_Common_Rule_Cell_WBP_Common_Btn_Information_Focus_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_Txt_Key_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_Img_Progress_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_Img_Progress_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_Panel_Progress_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_Txt_Key_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_Txt_Key_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_Txt_Key_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_Txt_Key_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_Txt_Key_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_Img_Progress_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_Img_Progress_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_Img_Progress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_Img_Progress_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_Panel_Progress_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_Panel_Progress_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_Panel_Progress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_Slot_TabPC_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Top_Slot_TabPC_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_Slot_TabPC_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Top_Slot_TabPC_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_WBP_Common_Title_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Top_WBP_Common_Title_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_WBP_Common_Title_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Top_WBP_Common_Title_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_WBP_Common_Title_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_WBP_Common_Title_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_WBP_Common_Title_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_WBP_Common_Title_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_WBP_Common_Title_Txt_System_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Top_WBP_Common_Title_Txt_System_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_WBP_Common_Title_Txt_System_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_WBP_Common_Title_Txt_System_Justification = _SP.CommonDefine.WidgetLuaBindingType.ETextJustifyType,
    UMG_Common_Top_WBP_Common_Title_Txt_System_ShrinkWrapWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Top_WBP_Common_Title_Txt_System_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Top_WBP_Common_Title_Txt_System_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Top_WBP_Common_Title_Txt_System_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Top_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_WBP_Common_Title_Txt_Title_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Top_WBP_Common_Title_Txt_Title_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_WBP_Common_Title_Txt_Title_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Top_WBP_Common_Title_Txt_Title_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_WBP_Common_Title_Txt_Title_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Top_WBP_Common_Title_Txt_Title_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    UMG_Common_Top_WBP_Common_Title_Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_WBP_Common_Title_Size_Title_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Top_WBP_Common_Title_Size_Title_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_WBP_Common_Title_Size_Title_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Top_WBP_Common_Title_Size_Title_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_WBP_Common_Title_Size_Title_HeightOverride = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Top_WBP_Common_Title_Size_Title_WidthOverride = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Top_WBP_Common_Title_Img_Icon_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Top_WBP_Common_Title_Img_Icon_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_WBP_Common_Title_Img_Icon_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Top_WBP_Common_Title_Img_Icon_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_WBP_Common_Title_Img_Icon_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Common_Top_WBP_Common_Title_Img_Icon_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_Common_Top_Img_Bg_Line_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Top_Img_Bg_Line_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_Img_Bg_Line_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Top_Img_Bg_Line_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_Img_Bg_Line_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Common_Top_Img_Bg_Line_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_Common_Top_Img_Bg_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Top_Img_Bg_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Top_Img_Bg_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Top_Img_Bg_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_Img_Bg_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Common_Top_Img_Bg_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    SafeZone_88_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    SafeZone_88_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    SafeZone_88_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    SafeZone_88_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Pointer_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Pointer_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Pointer_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Pointer_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Pointer_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Pointer_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Pointer_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Pointer_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Pointer_Button_Track_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Pointer_Button_Track_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Pointer_Button_Track_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Pointer_Button_Track_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Pointer_Button_Track_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Pointer_point_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Pointer_point_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Pointer_point_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Pointer_point_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Pointer_point_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Pointer_point_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Pointer_Radius_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Pointer_Radius_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Pointer_Radius_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Pointer_Radius_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Pointer_Radius_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Pointer_Radius_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Pointer_View_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Pointer_View_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Pointer_View_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Pointer_View_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Pointer_Pointer_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Pointer_Pointer_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Pointer_Pointer_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Pointer_Pointer_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Pointer_Img_Select_1_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Pointer_Img_Select_1_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Pointer_Img_Select_1_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Pointer_Img_Select_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Pointer_Img_Select_1_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Pointer_Img_Select_1_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Pointer_Img_Select_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Pointer_Img_Select_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Pointer_Img_Select_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Pointer_Img_Select_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Pointer_Img_Select_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Pointer_Img_Select_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Pointer_Img_Track_4_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Pointer_Img_Track_4_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Pointer_Img_Track_4_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Pointer_Img_Track_4_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Pointer_Img_Track_4_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Pointer_Img_Track_4_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Pointer_Img_Track_3_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Pointer_Img_Track_3_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Pointer_Img_Track_3_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Pointer_Img_Track_3_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Pointer_Img_Track_3_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Pointer_Img_Track_3_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Pointer_Img_Track_Arrow_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Pointer_Img_Track_Arrow_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Pointer_Img_Track_Arrow_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Pointer_Img_Track_Arrow_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Pointer_Img_Track_Arrow_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Pointer_Img_Track_Arrow_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Pointer_Img_Track_Arrow_1_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Pointer_Img_Track_Arrow_1_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Pointer_Img_Track_Arrow_1_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Pointer_Img_Track_Arrow_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Pointer_Img_Track_Arrow_1_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Pointer_Img_Track_Arrow_1_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Pointer_Panel_Arrow_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Pointer_Panel_Arrow_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Pointer_Panel_Arrow_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Pointer_Panel_Arrow_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Pointer_Img_Track_2_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Pointer_Img_Track_2_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Pointer_Img_Track_2_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Pointer_Img_Track_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Pointer_Img_Track_2_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Pointer_Img_Track_2_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Pointer_Img_Track_1_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Pointer_Img_Track_1_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Pointer_Img_Track_1_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Pointer_Img_Track_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Pointer_Img_Track_1_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Pointer_Img_Track_1_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Pointer_Img_Track_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Pointer_Img_Track_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Pointer_Img_Track_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Pointer_Img_Track_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Pointer_Img_Track_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Pointer_Img_Track_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Pointer_Panel_Track_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Pointer_Panel_Track_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Pointer_Panel_Track_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Pointer_Panel_Track_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    FrameFocus_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    FrameFocus_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    FrameFocus_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Multiple_Select_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Multiple_Select_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Multiple_Select_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Multiple_Select_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Multiple_Select_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Multiple_Select_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Multiple_Select_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Multiple_Select_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Multiple_Select_Img_Select_4_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Multiple_Select_Img_Select_4_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Multiple_Select_Img_Select_4_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Multiple_Select_Img_Select_4_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Multiple_Select_Img_Select_4_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Multiple_Select_Img_Select_4_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Multiple_Select_Img_Select_3_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Multiple_Select_Img_Select_3_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Multiple_Select_Img_Select_3_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Multiple_Select_Img_Select_3_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Multiple_Select_Img_Select_3_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Multiple_Select_Img_Select_3_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Multiple_Select_Img_Select_2_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Multiple_Select_Img_Select_2_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Multiple_Select_Img_Select_2_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Multiple_Select_Img_Select_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Multiple_Select_Img_Select_2_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Multiple_Select_Img_Select_2_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Multiple_Select_Img_Select_1_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Multiple_Select_Img_Select_1_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Multiple_Select_Img_Select_1_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Multiple_Select_Img_Select_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Multiple_Select_Img_Select_1_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Multiple_Select_Img_Select_1_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Multiple_Select_Img_Ring_1_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Multiple_Select_Img_Ring_1_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Multiple_Select_Img_Ring_1_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Multiple_Select_Img_Ring_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Multiple_Select_Img_Ring_1_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Multiple_Select_Img_Ring_1_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Multiple_Select_Img_Ring_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Multiple_Select_Img_Ring_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Multiple_Select_Img_Ring_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Multiple_Select_Img_Ring_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Multiple_Select_Img_Ring_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Multiple_Select_Img_Ring_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Multiple_Select_Img_Select_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Multiple_Select_Img_Select_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Multiple_Select_Img_Select_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Multiple_Select_Img_Select_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Multiple_Select_Img_Select_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Multiple_Select_Img_Select_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Multiple_Select_Panel_Multiple_Select_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Multiple_Select_Panel_Multiple_Select_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Multiple_Select_Panel_Multiple_Select_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Multiple_Select_Panel_Multiple_Select_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CanvasPanel_TrackTagPool_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    CanvasPanel_TrackTagPool_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    CanvasPanel_TrackTagPool_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    CanvasPanel_TrackTagPool_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_BG_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Img_BG_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Img_BG_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Img_BG_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_BG_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Img_BG_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    CanvasPanel_TagPool_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    CanvasPanel_TagPool_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    CanvasPanel_TagPool_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    CanvasPanel_TagPool_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CanvasPanel_RegionPool_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    CanvasPanel_RegionPool_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    CanvasPanel_RegionPool_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    CanvasPanel_RegionPool_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    TouchEventWidget_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    TouchEventWidget_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    TouchEventWidget_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    TouchEventWidget_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_MapView_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_MapView_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_MapView_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_MapView_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_MapView_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_MapView_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_MapView_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_MapView_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_MapView_DuctFrame_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_MapView_DuctFrame_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_MapView_DuctFrame_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_MapView_DuctFrame_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_MapView_SPMapView_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_MapView_SPMapView_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_MapView_SPMapView_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_MapView_SPMapView_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_MapView_MapFrame_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_MapView_MapFrame_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_MapView_MapFrame_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_MapView_MapFrame_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_MapView_Bg_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_MapView_Bg_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_MapView_Bg_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_MapView_Bg_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_MapView_Bg_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_MapView_Bg_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_MapView_Frame_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_MapView_Frame_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_MapView_Frame_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_MapView_Frame_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_IndoorMask_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Img_IndoorMask_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Img_IndoorMask_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Img_IndoorMask_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_IndoorMask_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Img_IndoorMask_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    CanvasPanel_Map_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    CanvasPanel_Map_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    CanvasPanel_Map_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    CanvasPanel_Map_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.BigMapSideMgr = self:GetSubModuleSystem("BigMapSideMgr")
  self.MapView = self.WidgetBP.UMG_MapView
  self.MapSubModule = self:GetOtherSubModule("MapSubModule")
  self.WorldRegion = self:GetOtherSubModule("WorldRegionModule")
  self.IndoorModule = self:GetOtherSubModule("IndoorModule")
  self.MapModule = self:GetOtherSubModule("MapSubModule")
  self.MapUIModule = self:GetOtherSubModule("MapUISubModule")
  self.MapUISys = self.MapUIModule:GetSubModuleSystem("MapUI")
  self.MapSystem = self.MapModule:GetSubModuleSystem("Map")
  self.roleManager = self:GetOtherSubModule("RoleManager")
  self.BindID_ShowIndoor = self.MapUIModule.Delegate_OnShowIndoor:Register(self, self.OnShowIndoor)
  self.BindID_HideIndoor = self.MapUIModule.Delegate_OnHideIndoor:Register(self, self.OnHideIndoor)
  if self.MapSubModule then
    self.MapSys = self.MapSubModule.SubSystems.Map
    self.WorldID = self.WorldRegion:GetCurrentWorldID()
    self.MapConfig = self.MapSys:GetMapConfigByMapID(self.WorldID)
    if self.MapConfig then
      self.MapViewMgr = self.MapUISys:CreateMapViewMgr(self.WorldID, _SP.DataManager.DataEnumTypeConfig.MapType.BigMap, self.MapView)
      self.MapViewMgr:SetTagParent(self.WidgetBP.CanvasPanel_TagPool)
      self.MapViewMgr:SetTrackTagParent(self.WidgetBP.CanvasPanel_TrackTagPool)
      self.MapViewMgr:SetIndoorMaskImage(self.WidgetBP.Img_IndoorMask)
      self.BigMapSys:SetMapViewMgr(self.MapViewMgr)
      self:UpdateViewSize()
    else
      self.ParentSubModule.bMapConfigException = true
    end
  end
  self.bNeedSetOffSet = true
  self.AddAlphaDelta = _SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_MapConfigTable, "AddAlphaDelta")
  self.SubAlphaDelta = _SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_MapConfigTable, "SubAlphaDelta")
  self.TouchEventBindID1 = _SP.DelegateEntry:RegisterCPPDelegate_TouchEvent(self.WidgetBP.TouchEventWidget.OnTouchedStart, self, self.OnTouchStarted)
  self.TouchEventBindID2 = _SP.DelegateEntry:RegisterCPPDelegate_TouchEvent(self.WidgetBP.TouchEventWidget.OnTouchedMove, self, self.OnTouchMoved)
  self.TouchEventBindID3 = _SP.DelegateEntry:RegisterCPPDelegate_TouchEvent(self.WidgetBP.TouchEventWidget.OnTouchedEnd, self, self.OnTouchEnded)
  self.MouseWheelBindID1 = _SP.DelegateEntry:RegisterCPPDelegate_MouseWheel(self.WidgetBP.TouchEventWidget.OnWheelEvent, self, self.OnMouseWheel)
  self.MouseWheelBindID2 = _SP.DelegateEntry:RegisterCPPDelegate_MouseWheel(self.WidgetBP.TouchEventWidget.OnGestureEvent, self, self.OnTouchGesture)
  self.PointerBindID = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.Pointer.Button_Track.OnClicked, self, self.PointerOnClick)
  self.BindPlayerClick = self.BigMapSys.PlayerClickEvent:Bind(self, self.PointerOnClick)
  self.BindID_TagInfoOpenEvent = self.BigMapSys.TagInfoOpenEvent:Register(self, self.OpenTagInfoPanel)
  self.BindID_TagInfoCloseEvent = self.BigMapSys.TagInfoCloseEvent:Register(self, self.CloseTagInfoPanel)
  self.BindID_SidePanelStateChanged = self.BigMapSideMgr.SidePanelStateChanged:Register(self, self.OnSidePanelStateChanged)
  self.BindID_TagListSelectBoxOpenEvent = self.BigMapSys.TagListSelectBoxOpenEvent:Register(self, self.OpenTagListSelectBox)
  self.BindID_TagListSelectBoxCloseEvent = self.BigMapSys.TagListSelectBoxCloseEvent:Register(self, self.CloseTagListSelectBox)
  self.BindID_GamepadTrackListShowChangedEvent = self.BigMapSys.GamepadTrackListShowChangedEvent:Register(self, self.OnGamepadTrackListShowChanged)
  self.ViewModel:SetWidgetLuaBindingValueNoControllerID("SelectFloorUpTip", "<img id=\"Gamepad_LeftTrigger\"/>")
  self.ViewModel:SetWidgetLuaBindingValueNoControllerID("SelectFloorDownTip", "<img id=\"Gamepad_RightTrigger\"/>")
  self.ViewModel:SetWidgetLuaBindingValueNoControllerID("GamepadZoomTip", "<img id=\"Gamepad_RightY\"/>")
  self.ViewModel:SetWidgetLuaBindingValueNoControllerID("IndoorNameVisibility", UE.ESlateVisibility.Collapsed)
  self.ViewModel:SetWidgetLuaBindingValueNoControllerID("IndoorName", "")
  self.ViewModel:SetWidgetLuaBindingValueNoControllerID("Main_Vis_Title", UE.ESlateVisibility.Collapsed)
  self.bInLoading = false
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.RegionalExploration = self.ViewModel:GetWidgetBlueprintObject("UMG_RegionalExploration_BigMap_Tittle")
  local UMG_RegionalExploration_BigMap_Tittle = self.ViewModel:GetWidgetLuaObject("UMG_RegionalExploration_BigMap_Tittle")
  _SP.UIUtil.AddChildToPanel(self.WidgetBP.Oly_Exploration, self.WidgetBP, self.ControllerID, self.RegionalExploration, UMG_RegionalExploration_BigMap_Tittle.ControllerID)
  self.UMG_BigMap_Panel = self.ViewModel:GetWidgetBlueprintObject("UMG_BigMap_Panel")
  local LuaObj_UMG_BigMap_Panel = self.ViewModel:GetWidgetLuaObject("UMG_BigMap_Panel")
  _SP.UIUtil.AddChildToPanel(self.WidgetBP.PC, self.WidgetBP, self.ControllerID, self.UMG_BigMap_Panel, LuaObj_UMG_BigMap_Panel.ControllerID)
end

function c_UMG_BigMap_Main:OnUnInitialize()
  if self.bCloseLeaveIndoor then
    if self.MapViewMgr then
      self.MapViewMgr.IndoorUIMgr:UpdateMaxAlpha(false)
    end
    self.MapView:SetAlpha(1)
  end
  if self.MapViewMgr then
    self.MapViewMgr:OnDestroy()
  end
  if self.BindID_BigMapActive then
    self.BigMapSys.BigMapActive:UnRegister(self.BindID_BigMapActive)
    self.BindID_BigMapActive = nil
  end
  if self.BindID_BigMapUpdate then
    self.BigMapSys.BigMapUpdate:UnRegister(self.BindID_BigMapUpdate)
    self.BindID_BigMapUpdate = nil
  end
  if self.BindID_ShowIndoor then
    self.MapUIModule.Delegate_OnShowIndoor:UnRegister(self.BindID_ShowIndoor)
    self.BindID_ShowIndoor = nil
  end
  if self.BindID_HideIndoor then
    self.MapUIModule.Delegate_OnHideIndoor:UnRegister(self.BindID_HideIndoor)
    self.BindID_HideIndoor = nil
  end
  if self.MapSubModule then
    self.MapSubModule:ReleaseBigMapSystemData()
  end
  _SP.DelegateEntry:UnRegisterCppDelegate(self.TouchEventBindID1)
  _SP.DelegateEntry:UnRegisterCppDelegate(self.TouchEventBindID2)
  _SP.DelegateEntry:UnRegisterCppDelegate(self.TouchEventBindID3)
  _SP.DelegateEntry:UnRegisterCppDelegate(self.PointerBindID)
  _SP.DelegateEntry:UnRegisterCppDelegate(self.MouseWheelBindID1)
  _SP.DelegateEntry:UnRegisterCppDelegate(self.MouseWheelBindID2)
  self.BigMapSys.PlayerClickEvent:UnBind()
  self.BigMapSys.TagInfoOpenEvent:UnRegister(self.BindID_TagInfoOpenEvent)
  self.BigMapSys.TagInfoCloseEvent:UnRegister(self.BindID_TagInfoCloseEvent)
  self.BigMapSideMgr.SidePanelStateChanged:UnRegister(self.BindID_SidePanelStateChanged)
  if self.BindID_TagListSelectBoxOpenEvent then
    self.BigMapSys.TagListSelectBoxOpenEvent:UnRegister(self.BindID_TagListSelectBoxOpenEvent)
    self.BindID_TagListSelectBoxOpenEvent = nil
  end
  if self.BindID_TagListSelectBoxCloseEvent then
    self.BigMapSys.TagListSelectBoxCloseEvent:UnRegister(self.BindID_TagListSelectBoxCloseEvent)
    self.BindID_TagListSelectBoxCloseEvent = nil
  end
  if self.BindID_GamepadTrackListShowChangedEvent then
    self.BigMapSys.GamepadTrackListShowChangedEvent:UnRegister(self.BindID_GamepadTrackListShowChangedEvent)
    self.BindID_GamepadTrackListShowChangedEvent = nil
  end
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  for _, TagRec in ipairs(self.WhitelistTags) do
    self.MapSubModule:RemoveTagLockWhitelist(TagRec.WorldID, TagRec.TagType, TagRec.TagID)
  end
end

function c_UMG_BigMap_Main:SetCommonTopAndExplorationVisibility(Visibility)
  if not self.WidgetBinding then
    return
  end
  self.WidgetBinding.UMG_Common_Top_Visibility = Visibility
  self.WidgetBinding.Oly_Exploration_Visibility = Visibility
end

function c_UMG_BigMap_Main:OnGamepadTrackListShowChanged(bIsShow)
  if bIsShow then
    self:SetCommonTopAndExplorationVisibility(UE.ESlateVisibility.Collapsed)
  else
    self:SetCommonTopAndExplorationVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
end

function c_UMG_BigMap_Main:OnBigMapActive(WaitingList)
  if self.MapViewMgr then
    local WaitHandle = WaitingList:RegisterWaitingList("BigMapActive")
    self.MapViewMgr:SetWaitingHandle(WaitHandle)
    self.MapSubModule:BuildBigMapSystemData()
    local JumpWorldID, JumpTagType, JumpTagID = self.ParentSubModule.JumpWorldID, self.ParentSubModule.JumpTagType, self.ParentSubModule.JumpTagID
    if JumpWorldID and JumpTagType and JumpTagID then
      if self:TryJumpToTag(JumpWorldID, JumpTagType, JumpTagID) then
        self.bNeedSetOffSet = false
      end
    elseif self.MapViewMgr.IndoorUIMgr:PreHandleIndoorMapStatus() then
      self.bNeedSetOffSet = false
    end
  end
  self.BindID_BigMapUpdate = self.BigMapSys.BigMapUpdate:Register(self, self.BigMapUpdate)
  self:BigMapUpdate(0.1)
end

function c_UMG_BigMap_Main:_IsDuctTagType(TagType)
  local mapTagType = _SP.DataManager.DataEnumTypeConfig.MapTagType
  return TagType == mapTagType.Duct1 or TagType == mapTagType.Duct2 or TagType == mapTagType.Duct3 or TagType == mapTagType.DuctHor
end

function c_UMG_BigMap_Main:TryJumpToTag(WorldID, TagType, TagID)
  if not self.MapViewMgr then
    return false
  end
  local TagData = self.MapSystem:GetTagData(WorldID, TagType, TagID)
  if not TagData then
    _SP.Logger.LogWarn("c_UMG_BigMap_Main:TryJumpToTag, No TagData, WorldID: %q, TagType: %q, TagID: %q", WorldID, TagType, TagID)
    return false
  end
  if self:_IsDuctTagType(TagType) then
    self.MapSystem:SetUserMapLayerFilter(_SP.DataManager.DataEnumTypeConfig.MapFilterType.Duct)
  else
    self.MapSystem:ResetUserMapLayerFilter()
  end
  self.JumpWorldID, self.JumpTagType, self.JumpTagID = WorldID, TagType, TagID
  if not self.MapModule:IsTagInLockWhitelist(WorldID, TagType, TagID) then
    table.insert(self.WhitelistTags, {
      WorldID = WorldID,
      TagType = TagType,
      TagID = TagID
    })
    self.MapSubModule:SetTagLockWhitelist(WorldID, TagType, TagID)
  end
  local Scale = self.MapUISys:GetScaleByTagType(TagType)
  local Alpha = self.MapViewMgr.MapStatus:GetAlphaByScaleValue(Scale)
  self.MapView:SetAlpha(Alpha)
  self.OverlapList = nil
  self.MapViewMgr.MapTileMgr:MoveToCenterPos(TagData.LocationX, TagData.LocationY, self.ViewSize, self.ViewPos)
  self.MapViewMgr:Refresh(0.01, self.ViewPos, self.ViewSize)
  self.bJumping = true
  return true
end

function c_UMG_BigMap_Main:CheckWaitingJump()
  if not self.bJumping then
    return
  end
  if not self.MapViewMgr then
    return
  end
  if self.MapViewMgr.WaitHandle then
    return
  end
  if not (self.JumpWorldID and self.JumpTagType) or not self.JumpTagID then
    _SP.Logger.LogError("c_UMG_BigMap_Main:CheckWaitingJump, Param invalid, JumpWorldID: %q, JumpTagType: %q, JumpTagID: %q", self.JumpWorldID, self.JumpTagType, self.JumpTagID)
    self.bJumping = false
    return
  end
  local TagData = self.MapSystem:GetTagData(self.JumpWorldID, self.JumpTagType, self.JumpTagID)
  if not TagData then
    _SP.Logger.LogError("c_UMG_BigMap_Main:CheckWaitingJump, No TagData, WorldID: %q, TagType: %q, TagID: %q", self.JumpWorldID, self.JumpTagType, self.JumpTagID)
    self.bJumping = false
    return
  end
  local TagObj = self.MapViewMgr:GetTagIconObject(self.JumpTagType, self.JumpTagID)
  if not TagObj then
    _SP.Logger.LogFormat("c_UMG_BigMap_Main:CheckWaitingJump, No TagObj, TagType: %q, TagID: %q", self.JumpTagType, self.JumpTagID)
    return
  end
  if not TagObj.Widget then
    _SP.Logger.LogFormat("c_UMG_BigMap_Main:CheckWaitingJump, No TagObj.Widget, TagType: %q, TagID: %q", self.JumpTagType, self.JumpTagID)
    return
  end
  self.BigMapSys:OnClickTag(TagData)
  self.bJumping = false
end

function c_UMG_BigMap_Main:OnShow()
  self.bTagSelected = false
  self.OverlapList = nil
  self.BigMapSys:ResetModalListState()
  self:UpdateZoom()
  self:UpdateMapName()
  self.WidgetBP.Pointer:PlayAnimation(self.WidgetBP.Pointer.Map_Loop, 0, 0)
  self:UpdateCurrencyList()
  local Slot = UE.UWidgetLayoutLibrary.SlotAsOverlaySlot(self.UMG_BigMap_Panel)
  Slot:SetHorizontalAlignment(UE.EHorizontalAlignment.HAlign_Fill)
  Slot:SetVerticalAlignment(UE.EVerticalAlignment.VAlign_Fill)
  self.ViewModel:OpenWidget("UMG_BigMap_Panel")
  if self.MapSys then
    local HeroTagCfg = self.MapSys:GetTagTypeConfig(_SP.DataManager.DataEnumTypeConfig.MapTagType.Hero)
    local ScaleValue = HeroTagCfg.ScaleInMiniMap
    self.WidgetBP.Pointer:SetRenderScale(UE.FVector2D(ScaleValue, ScaleValue))
  end
  self.InputSystem = self:GetOtherSubModule("InputSystem")
  local MapIconPath = "/Game/UI/Common/Atlas/Icon/Title/icon_title_map.icon_title_map"
  self.IconLoader:LoadIcon(MapIconPath, self, self.LoadMapIcon, {}, "Map")
  self.WidgetBP.Pointer:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  self.Bind_ID_DebugCtrlKey = self.MapSubModule.Delegate_DebugCtrlClick:Register(self, self.TryRegDebugCtrlKey)
  self:TryRegDebugCtrlKey()
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
  self.bGamepadMove = false
  self:OnRegionalExplorationDetailSystemFunctionEnable()
end

function c_UMG_BigMap_Main:OnRegionalExplorationDetailSystemFunctionEnable()
  if _SP.SystemFunctionController:IsSystemFunctionUnlock(_SP.SystemFunctionController.Config.SystemFunctionType.RegionalExplorationDetail) then
    self.ViewModel:OpenWidget("UMG_RegionalExploration_BigMap_Tittle")
  else
    self.ViewModel:CloseWidget("UMG_RegionalExploration_BigMap_Tittle")
  end
end

function c_UMG_BigMap_Main:OnSidePanelStateChanged(bIsOpen)
  if bIsOpen then
    self.bTagSelected = true
  elseif not self.BigMapSideMgr:HasPendingSidePanel() then
    self.bTagSelected = false
  end
  self:RefreshFrameFocusVisibility()
  if not _SP.SystemFunctionController:IsSystemFunctionUnlock(_SP.SystemFunctionController.Config.SystemFunctionType.RegionalExplorationDetail) then
    return
  end
  if bIsOpen then
    self.ViewModel:CloseWidget("UMG_RegionalExploration_BigMap_Tittle")
  else
    self.ViewModel:OpenWidget("UMG_RegionalExploration_BigMap_Tittle")
  end
end

function c_UMG_BigMap_Main:LoadMapIcon(Icon)
  self.WidgetBP.UMG_Common_Top.WBP_Common_Title:WBPSetIcon(Icon)
end

function c_UMG_BigMap_Main:UpdateCurrencyList()
  local TopInfoController = self.ViewModel:GetWidgetLuaObjectByUserWidget(self.WidgetBP.UMG_Common_Top.UMG_Common_TopInfo_Group)
  if not TopInfoController then
    return
  end
  local CurrencyInfoList = {}
  local StaminaExchangeModule = self:GetOtherSubModule("StaminaExchange")
  if StaminaExchangeModule then
    local proxy = StaminaExchangeModule:GetStaminaProxy(_SP.DataManager.DataEnumTypeConfig.StaminaType.Common, true)
    if proxy then
      CurrencyInfoList[#CurrencyInfoList + 1] = {
        ItemID = proxy:GetItemID(),
        bShowAddButton = true
      }
    end
  end
  TopInfoController:SetCurrencyInfoList(CurrencyInfoList)
end

function c_UMG_BigMap_Main:OnCtrlKeyPressed()
  self.bCtrlPressed = true
  _SP.Logger.Log("c_UMG_BigMap_Main:OnCtrlKeyPressed")
end

function c_UMG_BigMap_Main:OnCtrlKeyReleased()
  self.bCtrlPressed = false
  _SP.Logger.Log("c_UMG_BigMap_Main:OnCtrlKeyReleased")
end

function c_UMG_BigMap_Main:UpdateMapName()
  self.MapID = self.WorldRegion:GetCurrentMapID()
  local Cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_SubRegionData, self.MapID)
  if Cfg then
    local NameID = Cfg.NameID
    local str = _SP.MultiLanguageManager:GetLanguageTransData(NameID)
    self.WidgetBP.UMG_Common_Top.WBP_Common_Title:WBPSetText_Title(str)
  end
end

function c_UMG_BigMap_Main:OnShowIndoor(IndoorID, FloorID)
  local IndoorName = ""
  local FloorName = ""
  local IndoorCfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_IndoorTable, IndoorID)
  if IndoorCfg and IndoorCfg.NameID then
    IndoorName = _SP.MultiLanguageManager:GetLanguageTransData(IndoorCfg.NameID) or ""
  end
  local FloorCfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_FloorTable, FloorID or 0)
  if FloorCfg and FloorCfg.NameID then
    FloorName = _SP.MultiLanguageManager:GetLanguageTransData(FloorCfg.NameID) or ""
  end
  self.ViewModel:SetWidgetLuaBindingValueNoControllerID("IndoorNameVisibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self.ViewModel:SetWidgetLuaBindingValueNoControllerID("IndoorName", IndoorName .. "-" .. FloorName)
end

function c_UMG_BigMap_Main:OnHideIndoor()
  if self.MapViewMgr.IndoorUIMgr:GetCurrentShowFloorID() then
    return
  end
  self.ViewModel:SetWidgetLuaBindingValueNoControllerID("IndoorNameVisibility", UE.ESlateVisibility.Collapsed)
  self.ViewModel:SetWidgetLuaBindingValueNoControllerID("IndoorName", "")
end

function c_UMG_BigMap_Main:OpenTagInfoPanel(OpenWidgetName, OpenTagInfo)
  if self.IsClosingTagInfoPanel then
    self.NextOpenWidgetName = OpenWidgetName
    self.NextOpenTagInfo = OpenTagInfo
    return
  end
  if self.BigMapSys and self.BigMapSys.LowLayerCloseEvent then
    self.BigMapSys.LowLayerCloseEvent:ExecuteIfBind()
  end
  self.BigMapSideMgr:CreateSideWidgetByTag(OpenTagInfo, self, self.OnCreatedTagInfoPanel, OpenTagInfo)
end

function c_UMG_BigMap_Main:OnCreatedTagInfoPanel(ControllerID, TipsType, OpenTagInfo)
  self.BigMapSideMgr:OpenSidePanel(OpenTagInfo)
end

function c_UMG_BigMap_Main:CloseTagList()
  self.BigMapSys:CloseTagList()
end

function c_UMG_BigMap_Main:OpenTagListSelectBox(MapPosX, MapPosY)
  local SelectBox = self.WidgetBP and self.WidgetBP.Multiple_Select
  if not SelectBox then
    return
  end
  self.bTagListSelectBoxVisible = true
  self:RefreshFrameFocusVisibility()
  if SelectBox.Select_In then
    SelectBox:StopAnimation(SelectBox.Select_In)
  end
  if SelectBox.Select_Out then
    SelectBox:StopAnimation(SelectBox.Select_Out)
  end
  UE.USPUIFunctionLibrary.SetCanvasSlotPosition(SelectBox, MapPosX, MapPosY)
  UE.USPUIFunctionLibrary.SetWidgetVisibility(SelectBox, UE.ESlateVisibility.SelfHitTestInvisible)
  UE.USPUIFunctionLibrary.SetCanvasSlotZOrder(SelectBox, 21)
  if SelectBox.Select_In then
    SelectBox:PlayAnimation(SelectBox.Select_In)
  end
end

function c_UMG_BigMap_Main:CloseTagListSelectBox(isFast)
  if not self.bTagListSelectBoxVisible then
    return
  end
  self.bTagListSelectBoxVisible = false
  self:RefreshFrameFocusVisibility()
  local SelectBox = self.WidgetBP.Multiple_Select
  if SelectBox.Select_In then
    SelectBox:StopAnimation(SelectBox.Select_In)
  end
  if SelectBox.Select_Out then
    SelectBox:StopAnimation(SelectBox.Select_Out)
    SelectBox:PlayAnimation(SelectBox.Select_Out)
  else
    UE.USPUIFunctionLibrary.SetWidgetVisibility(SelectBox, UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_BigMap_Main:Select_Out_OnAnimationEnd()
  local SelectBox = self.WidgetBP.Multiple_Select
  self.bTagListSelectBoxVisible = false
  self:RefreshFrameFocusVisibility()
  UE.USPUIFunctionLibrary.SetWidgetVisibility(SelectBox, UE.ESlateVisibility.Collapsed)
end

function c_UMG_BigMap_Main:CloseTagInfoPanel(NextOpenWidgetName, NextOpenTagInfo)
  self.BigMapSys:ClearCurrentSelectTags()
  if NextOpenTagInfo then
    self.BigMapSideMgr:CreateSideWidgetByTag(NextOpenTagInfo, self, self.OnCreatedTagInfoPanel, NextOpenTagInfo)
  else
    self.BigMapSideMgr:CloseCurrentSidePanel()
    if self.BigMapSys and self.BigMapSys.LowLayerOpenEvent then
      self.BigMapSys.LowLayerOpenEvent:ExecuteIfBind()
    end
  end
end

function c_UMG_BigMap_Main:Pop_In_OnAnimationEnd()
end

function c_UMG_BigMap_Main:Pop_Out_OnAnimationEnd()
  self.IsClosingTagInfoPanel = false
  if self.CloseWidgetName then
    self.ViewModel:CloseWidget(self.CloseWidgetName)
    self.CloseWidgetName = nil
  end
  if self.NextOpenWidgetName and self.NextOpenTagInfo then
    self.BigMapSys:OpenTagInfoPanel(self.NextOpenWidgetName, self.NextOpenTagInfo)
  else
    self.BigMapSys.LowLayerOpenEvent:ExecuteIfBind()
  end
  self.NextOpenWidgetName = nil
  self.NextOpenTagInfo = nil
end

function c_UMG_BigMap_Main:BigMapUpdate(DeltaTime)
  if not self.roleManager or not self.MapConfig then
    return
  end
  self:CheckGamepadTagAdsorb()
  self:UpdateViewSize()
  local Transform = self.roleManager:GetCharacterTransform()
  self.RolePosition = Transform.translation
  if self.bNeedSetOffSet then
    self.MapView:SetOffsetByCenterPos(self.RolePosition, self.ViewSize, self.ViewPos)
    self.bNeedSetOffSet = false
  end
  if self.MapViewMgr then
    self.MapViewMgr:RefreshMapView(DeltaTime)
    self.MapViewMgr:Refresh(DeltaTime, self.ViewPos, self.ViewSize)
    self:UpdatePointer(self.RolePosition)
  end
  local RoleRotator = Transform.Rotation:ToRotator()
  self.WidgetBP.Pointer.Pointer:SetRenderTransformAngle(RoleRotator.Yaw + 90)
  if self.bIsShow then
    self:CheckWaitingJump()
  end
end

function c_UMG_BigMap_Main:UpdateViewSize()
  local ViewportSize = UE.UWidgetLayoutLibrary.GetViewportSize(_SP.GetWorld())
  local ViewportScale = UE.UWidgetLayoutLibrary.GetViewportScale(_SP.GetWorld())
  self.ViewSize = ViewportSize / ViewportScale
  self.ViewPos = self.ViewSize / 2
  if self.MapViewMgr then
    self.MapViewMgr.ViewSize = self.ViewSize
    self.MapView:SetSpecifyMapWidgetSize(self.ViewSize)
  end
end

function c_UMG_BigMap_Main:UpdatePointer(Position)
  if self.MapViewMgr then
    local tagWidget = self.WidgetBP.Pointer
    local InEllipse, OffsetX, OffsetY, TargetAngle = self.MapView:CalcRectIndicator(Position.X, Position.Y)
    if InEllipse then
      tagWidget.Panel_Arrow:SetVisibility(UE.ESlateVisibility.Collapsed)
      tagWidget.Panel_Track:SetVisibility(UE.ESlateVisibility.Collapsed)
      tagWidget.Button_Track:SetVisibility(UE.ESlateVisibility.Collapsed)
    else
      tagWidget.Panel_Arrow:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      tagWidget.Panel_Track:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      tagWidget.Button_Track:SetVisibility(UE.ESlateVisibility.Visible)
    end
    UE.USPUIFunctionLibrary.SetCanvasSlotPosition(tagWidget, OffsetX, OffsetY)
    UE.USPUIFunctionLibrary.SetRenderTransformAngle(tagWidget.Panel_Track, TargetAngle - 90)
  end
end

function c_UMG_BigMap_Main:PointerOnClick()
  self.MapViewMgr.IndoorUIMgr:FocusPlayerIndoorFloor()
  self.OverlapList = nil
  self.MapViewMgr.MapTileMgr:MoveToCenterPos(self.RolePosition.X, self.RolePosition.Y, self.ViewSize, self.ViewPos, true)
end

function c_UMG_BigMap_Main:OnHidden()
  self.MapSubModule.Delegate_DebugCtrlClick:UnRegister(self.Bind_ID_DebugCtrlKey)
  if self.DebugCtrlPressedHandle then
    self.InputSystem:UnBindLogicKeyEvent(self.DebugCtrlPressedHandle)
    self.DebugCtrlPressedHandle = nil
  end
  if self.DebugCtrlReleasedHandle then
    self.InputSystem:UnBindLogicKeyEvent(self.DebugCtrlReleasedHandle)
    self.DebugCtrlReleasedHandle = nil
  end
  if self.MapViewMgr.IndoorUIMgr:HasIndoorTab() or self.MapViewMgr.IndoorUIMgr:GetCurrentShowFloorID() then
    self.bCloseLeaveIndoor = true
  end
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
    self.InputDeviceChangedHandle = nil
  end
  self:RemoveOperation()
end

function c_UMG_BigMap_Main:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  self:CloseWidget()
end

function c_UMG_BigMap_Main:CloseBigMap()
  self:CloseWidget()
end

function c_UMG_BigMap_Main:CloseWidget()
  self.ParentSubModule:CloseBigMap()
end

function c_UMG_BigMap_Main:Map_Out_OnAnimationEnd()
  self.ParentSubModule:CloseBigMap()
end

function c_UMG_BigMap_Main:UpdateZoom(TargetAlpha)
  local Alpha = TargetAlpha or self.MapView and self.MapView.GetAlpha and self.MapView:GetAlpha()
  if nil == Alpha then
    return
  end
  self.BigMapSys.Delegate_UpdateZoom:Broadcast(Alpha)
end

function c_UMG_BigMap_Main:CloseAirDuctPanel()
  if self.ViewModel and self.ViewModel.CloseWidget then
    self.ViewModel:CloseWidget("UMG_BigMap_Air_Duct_Panel")
  end
end

function c_UMG_BigMap_Main:OnTouchStarted(DelegateID, TouchInfo, TouchPos)
  self:CloseTagInfoPanel()
  self:CloseTagList()
  self:CloseAirDuctPanel()
  if self.MapView:IsInTween() then
    return
  end
  local Geometry = self.MapView.Frame:GetTickSpaceGeometry()
  if not UE.USlateBlueprintLibrary.IsUnderLocation(Geometry, TouchPos) then
    return
  end
  self.MapView.CanDrag = true
  self.bDragHappened = false
end

function c_UMG_BigMap_Main:OnTouchMoved(DelegateID, TouchInfo, TouchPos)
  if not self.MapView.CanDrag then
    return
  end
  local Geometry = self.MapView.Frame:GetTickSpaceGeometry()
  local LocalPos = UE.USlateBlueprintLibrary.AbsoluteToLocal(Geometry, TouchInfo.CurrentStayPos)
  local LocalLastPos = UE.USlateBlueprintLibrary.AbsoluteToLocal(Geometry, TouchInfo.LastStayPos)
  local MouseOffset = LocalPos - LocalLastPos
  local LocalSize = self.MapView.MapImageOriginSize
  local Delta = MouseOffset / LocalSize
  self.MapView:DoMove(Delta)
  if not _SP.BaseTypeUtil.UEVector2DIsNearlyZero(Delta) then
    self.bDragHappened = true
  end
end

function c_UMG_BigMap_Main:OnTouchEnded(DelegateID, TouchInfo, TouchPos)
  if self.bCtrlPressed then
    self:DebugCheckNeedTeleport(TouchPos)
  end
  if self.MapView:IsInTween() then
    return
  end
  if not self.MapView.CanDrag then
    return
  end
  self.MapView.CanDrag = false
  if not self.bDragHappened then
    local Geometry = self.MapView.Frame:GetTickSpaceGeometry()
    local LocalPos = UE.USlateBlueprintLibrary.AbsoluteToLocal(Geometry, TouchInfo.CurrentStayPos)
    local MapLocation = LocalPos / self.MapView.MapImageOriginSize
    self.BigMapSys:CheckMultiSelect(MapLocation.X, MapLocation.Y)
  end
  self.bDragHappened = false
end

function c_UMG_BigMap_Main:OnMouseWheel(DelegateID, KeyName, WheelValue, MousePosition)
  self:CloseTagInfoPanel()
  self:CloseTagList()
  if self.MapView:IsInTween() then
    return
  end
  local Geometry = self.MapView.Frame:GetTickSpaceGeometry()
  local IsUnder = UE.USlateBlueprintLibrary.IsUnderLocation(Geometry, MousePosition)
  if not IsUnder then
    return
  end
  local LocalSize = self.MapView.MapImageOriginSize
  local LocalMousePos = UE.USlateBlueprintLibrary.AbsoluteToLocal(Geometry, MousePosition)
  local Location = LocalMousePos / LocalSize
  self.MapView:DoZoomInOut(WheelValue, Location)
  self:UpdateZoom()
end

function c_UMG_BigMap_Main:OnTouchGesture(DelegateID, KeyName, Value)
  if "Gesture_Pinch" == KeyName then
    local PanelController = self.ParentSubModule:GetViewModel():GetWidgetLuaObject("UMG_BigMap_Panel")
    if not PanelController then
      return
    end
    if not self.MapSys then
      return
    end
    local Delta = self.MapSys.PinchZoomDelta
    if Value > 1.0 then
      PanelController:DoAddAlphaDelta(Delta)
    else
      PanelController:DoMinusAlphaDelta(Delta)
    end
  end
end

function c_UMG_BigMap_Main:DebugCheckNeedTeleport(TouchPos)
  if not self.MapSubModule or not self.MapSubModule.bDebugCtrlClick then
    return
  end
  if not self.bCtrlPressed then
    return
  end
  local RoleManagerModule = _SP.ModuleManager:GetSubModule("RoleManager")
  if not RoleManagerModule then
    _SP.Logger.LogError("c_UMG_BigMap_Main:DebugCheckNeedTeleport RoleManagerModule is nil")
    return
  end
  local Geometry = self.MapView.Frame:GetTickSpaceGeometry()
  local LocalPos = UE.USlateBlueprintLibrary.AbsoluteToLocal(Geometry, TouchPos)
  local X, Y = self.MapViewMgr.MapStatus:PosMapToWorld(LocalPos.X, LocalPos.Y)
  local WorldPos = UE.FVector(X, Y, 0)
  local Start = UE.FVector(X, Y, 10000000)
  local End = UE.FVector(X, Y, -10000000)
  local OK, HitRes = UE.UKismetSystemLibrary.LineTraceSingle(_SP.GetWorld(), Start, End, UE.ECollisionChannel.ECC_WorldStatic, false)
  if OK then
    WorldPos.Z = HitRes.Location.Z
  end
  local CurTransform = RoleManagerModule:GetCharacterTransform()
  local Transform = _SP.TypeConversion.NewTransform(_SP.TypeConversion.toLuaVector(WorldPos), _SP.TypeConversion.toLuaRotator(CurTransform.Rotation:ToRotator()))
  local TransmitSystem = self.WorldRegion:GetSubModuleSystem("TransmitSystem")
  if TransmitSystem then
    TransmitSystem:DebugTransmit(Transform)
  end
  _SP.Logger.LogFormat("c_UMG_BigMap_Main:DebugCheckNeedTeleport TargetPos: %s", tostring(WorldPos))
end

function c_UMG_BigMap_Main:TryRegDebugCtrlKey()
  if not self.MapSubModule or not self.MapSubModule.bDebugCtrlClick then
    return
  end
  if not self.DebugCtrlPressedHandle then
    self.DebugCtrlPressedHandle = self.InputSystem:BindLogicKeyClickEvent(_SP.DataManager.DataEnumTypeConfig.InputState.UISystem, _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_LeftCtrl, UE.ESPInputTriggerType.Pressed, self, self.OnCtrlKeyPressed)
  end
  if not self.DebugCtrlReleasedHandle then
    self.DebugCtrlReleasedHandle = self.InputSystem:BindLogicKeyClickEvent(_SP.DataManager.DataEnumTypeConfig.InputState.UISystem, _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_LeftCtrl, UE.ESPInputTriggerType.Released, self, self.OnCtrlKeyReleased)
  end
end

function c_UMG_BigMap_Main:OnInputDeviceChanged(DeviceType)
  if 2 == DeviceType then
    self:OnEnterGamepadOperation()
  else
    if self.BigMapSys.IsOpenGamepadTrackList then
      self:OnCloseTrackList()
    end
    self:OnRemoveGamepadOperation()
    if self.WidgetBP.SetTouchEventPanelFocus then
      self.WidgetBP:SetTouchEventPanelFocus()
    end
  end
end

function c_UMG_BigMap_Main:OnEnterGamepadOperation()
  self:RefreshFrameFocusVisibility()
  self.ViewModel:SetWidgetLuaBindingValueNoControllerID("GamepadZoomVisibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self.ViewModel:SetWidgetLuaBindingValueNoControllerID("SelectFloorVisibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self:InitFrameFocus()
  self.GamepadMoveValue = UE.FVector2D(0, 0)
end

function c_UMG_BigMap_Main:OnRemoveGamepadOperation()
  self:RefreshFrameFocusVisibility()
  self.ViewModel:SetWidgetLuaBindingValueNoControllerID("GamepadZoomVisibility", UE.ESlateVisibility.Collapsed)
  self.ViewModel:SetWidgetLuaBindingValueNoControllerID("SelectFloorVisibility", UE.ESlateVisibility.Collapsed)
end

function c_UMG_BigMap_Main:RefreshFrameFocusVisibility()
  local bIsGamepad = 2 == _SP.GameSettingSystem:GetCurrentInputDevice()
  local bIsBlocked = self.bTagListSelectBoxVisible or self.bTagSelected
  local visibility = not (not bIsGamepad or bIsBlocked) and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  self:SetWidgetLuaBindingValue("FrameFocusVisibility", visibility)
end

function c_UMG_BigMap_Main:AddOperation()
  local PlatformUIModule = self:GetOtherSubModule("PlatformUIModule")
  if PlatformUIModule then
    PlatformUIModule:RequestOperationUIController("FullScreenDefault", self, self.OnOperationLoaded)
  end
end

function c_UMG_BigMap_Main:OnOperationLoaded(Controller)
  self.OperationController = Controller
  local CanvasSlot = self.WidgetBP.CanvasPanel_Map:AddChildToCanvas(Controller.WidgetBP)
  local Anchors = CanvasSlot:GetAnchors()
  Anchors.Maximum = UE.FVector2D(1, 1)
  CanvasSlot:SetAnchors(Anchors)
  local Offset = CanvasSlot:GetOffsets()
  Offset.Right = 0
  Offset.Bottom = 0
  CanvasSlot:SetOffsets(Offset)
  CanvasSlot:SetZOrder(5)
  local OperationListGamepad = {
    {DescID = 1010500157},
    {DescID = 1080100013},
    {DescID = 1080100011}
  }
  Controller:SetOperationOnGamepad(OperationListGamepad)
end

function c_UMG_BigMap_Main:RemoveOperation()
  if self.OperationController then
    self.OperationController:Release()
    self.OperationController = nil
  end
end

function c_UMG_BigMap_Main:InitFrameFocus()
  local initPos = UE.FVector2D(0, 0)
  local slot = UE.UWidgetLayoutLibrary.SlotAsCanvasSlot(self.WidgetBP.FrameFocus)
  slot:SetPosition(initPos)
end

function c_UMG_BigMap_Main:UpdateFrameFocus(MoveValue)
  self.GamepadMoveValue = UE.FVector2D(MoveValue.X, MoveValue.Y)
  self.MapView:DoMove(UE.FVector2D(-MoveValue.X, MoveValue.Y) * self.MapSys.FocusSpeed / self.MapView.MapImageOriginSize)
end

function c_UMG_BigMap_Main:UpdateZoomByGamepad(MoveValue)
  if self.MapView:IsInTween() then
    return
  end
  if self.MapView:IsInTween() or MoveValue.Y > 0 then
  else
  end
  local Delta = MoveValue.Y * 0.2
  local Location = self.MapView:WidgetPosToMapLocation(self.ViewPos)
  self.MapView:DoZoomInOut(Delta, Location)
  self:UpdateZoom()
end

function c_UMG_BigMap_Main:OnExitOperation()
  if self.MapViewMgr.IndoorUIMgr:GetCurrentShowFloorID() then
    self.MapViewMgr.IndoorUIMgr:CloseIndoor(true)
  else
    self:CloseWidget()
  end
end

function c_UMG_BigMap_Main:OnGamepadSure()
  if self.CloseWidgetName then
    return
  end
  if self.BigMapSys.IsOpenGamepadTrackList then
    return
  end
  if not self.OverlapList and not self.bTagSelected and not self:_IsModalListOpen() then
    self:GetOverlapList()
  end
  if not self.OverlapList then
    return
  end
  local overlapNum = #self.OverlapList
  if 0 == overlapNum then
    return
  end
  local selectOverlapWidget = self.OverlapList[1]
  self.MapViewMgr:TagOnClick(selectOverlapWidget.TagInfoWrap.TagInfo.ID, selectOverlapWidget.Widget, selectOverlapWidget.TagInfoWrap.TagInfo.TagType, selectOverlapWidget.TagInfoWrap.TagInfo.TagID)
end

function c_UMG_BigMap_Main:OnOpenTrackList()
  if self.BigMapSys.IsOpenTagList then
    return
  end
  self.ParentSubModule.SubSystems.BigMap:OpenTaskGamePadList()
end

function c_UMG_BigMap_Main:OnCloseTrackList()
  self.ParentSubModule.SubSystems.BigMap:CloseTaskGamePadList()
end

function c_UMG_BigMap_Main:SelectFloor(bUp)
  local UMG_BigMap_Panel = self.ViewModel:GetWidgetLuaObject("UMG_BigMap_Panel")
  if not UMG_BigMap_Panel then
    return
  end
  UMG_BigMap_Panel:SelectFloor(bUp)
end

function c_UMG_BigMap_Main:OnGamepadMenu()
  local UMG_BigMap_Panel = self.ViewModel:GetWidgetLuaObject("UMG_BigMap_Panel")
  if not UMG_BigMap_Panel or not UMG_BigMap_Panel.OnGamepadMenu then
    return
  end
  UMG_BigMap_Panel:OnGamepadMenu()
end

function c_UMG_BigMap_Main:CheckGamepadTagAdsorb()
  if 2 ~= _SP.GameSettingSystem:GetCurrentInputDevice() then
    return
  end
  if self.bTagListSelectBoxVisible then
    self.bGamepadMove = false
    self.GamepadMoveValue = UE.FVector2D(0, 0)
    return
  end
  local bStop = UE.UKismetMathLibrary.EqualExactly_Vector2DVector2D(self.GamepadMoveValue, UE.FVector2D(0, 0))
  if bStop and self.bGamepadMove then
    self:GetOverlapList()
    self.bGamepadMove = false
  elseif not bStop and self.bGamepadMove == false then
    self.bGamepadMove = true
    self.OverlapList = nil
  end
  self.GamepadMoveValue = UE.FVector2D(0, 0)
end

function c_UMG_BigMap_Main:_IsModalListOpen()
  local bTagListOpen = self.BigMapSys.IsOpenTagList == true
  local bTrackListOpen = true == self.BigMapSys.IsOpenGamepadTrackList
  return bTagListOpen or bTrackListOpen or true == self.bTagListSelectBoxVisible
end

function c_UMG_BigMap_Main:GetOverlapList()
  local overlapList = self.MapViewMgr:GetOverlapTagOfCenter()
  table.sort(overlapList, function(infoA, infoB)
    return UE.UKismetMathLibrary.Distance2D(infoA.TagInfoWrap.MapPos, self.ViewSize / 2) < UE.UKismetMathLibrary.Distance2D(infoB.TagInfoWrap.MapPos, self.ViewSize / 2)
  end)
  local overlapNum = #overlapList
  if overlapNum > 0 then
    self.OverlapList = overlapList
    local selectOverlapWidget = overlapList[1]
    local TagInfo = selectOverlapWidget.TagInfoWrap.TagInfo
    self.MapViewMgr.MapTileMgr:MoveToCenterPos(TagInfo.LocationX, TagInfo.LocationY, self.ViewSize, self.ViewPos, true)
  end
end

function c_UMG_BigMap_Main:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if self.BigMapSideMgr.OpeningControllerID then
    return false
  end
  if bIsTrigger then
    if UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_A then
      self:OnGamepadSure()
      return true
    elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_LS then
      self:OnOpenTrackList()
      return true
    elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_LT then
      self:SelectFloor(true)
      return true
    elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Gamepad_RT then
      self:SelectFloor(false)
      return true
    elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Move then
      if 2 ~= _SP.GameSettingSystem:GetCurrentInputDevice() then
        return false
      end
      if self:_IsModalListOpen() then
        return false
      end
      self:UpdateFrameFocus(UIInputEvent.AxisValue)
      return true
    elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Look then
      if 2 ~= _SP.GameSettingSystem:GetCurrentInputDevice() then
        return false
      end
      if self:_IsModalListOpen() then
        return true
      end
      self:UpdateZoomByGamepad(UIInputEvent.AxisValue)
      return true
    elseif UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_M then
      self:CloseBigMap()
      return true
    end
  end
  return false
end

function c_UMG_BigMap_Main:OnExitKeyExecute()
  self.bExitFromKey = true
  self:OnExitOperation()
  return true
end

return c_UMG_BigMap_Main
