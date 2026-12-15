local c_UMG_BigMap_Air_Duct_Panel_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_BigMap_Air_Duct_Panel_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Image_Icon_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Image_Icon_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Image_Icon_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Image_Icon_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Image_Icon_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Image_Icon_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    TextBlock_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextBlock_Name_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    TextBlock_Name_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    TextBlock_Name_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    TextBlock_Name_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    TextBlock_Name_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    TextBlock_Name_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Close_WidgetSwitcher_Btn_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Close_WidgetSwitcher_Btn_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Close_WidgetSwitcher_Btn_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Close_WidgetSwitcher_Btn_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Btn_Close_WidgetSwitcher_Btn_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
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
    Btn_Close_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Close_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Close_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Close_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Img_bg_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Img_bg_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_bg_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Img_bg_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Img_bg_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Img_bg_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    List_Tab_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    List_Tab_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    List_Tab_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    List_Tab_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    List_AirDuct_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    List_AirDuct_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    List_AirDuct_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    List_AirDuct_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    List_Tab_Key_L_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    List_Tab_Key_L_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    List_Tab_Key_L_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    List_Tab_Key_L_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    List_Tab_Key_L_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    List_Tab_Key_L_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    List_Tab_Key_L_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    List_Tab_Key_L_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    List_Tab_Key_L_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    List_Tab_Key_L_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    List_Tab_Key_L_Panel_Progress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    List_Tab_Key_L_Panel_Progress_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    List_Tab_Key_L_Panel_Progress_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    List_Tab_Key_L_Img_Progress_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    List_Tab_Key_L_Img_Progress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    List_Tab_Key_L_Img_Progress_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    List_Tab_Key_L_Img_Progress_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    List_Tab_Key_L_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    List_Tab_Key_L_Txt_Key_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    List_Tab_Key_L_Txt_Key_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    List_Tab_Key_L_Txt_Key_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    List_Tab_Key_L_Txt_Key_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    List_Tab_Key_L_Txt_Key_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    List_Tab_Key_L_Panel_Progress_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    List_Tab_Key_L_Img_Progress_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    List_Tab_Key_L_Img_Progress_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    List_Tab_Key_L_Txt_Key_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    List_Tab_List_Tab_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    List_Tab_List_Tab_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    List_Tab_List_Tab_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    List_Tab_List_Tab_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    List_Tab_Key_R_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    List_Tab_Key_R_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    List_Tab_Key_R_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    List_Tab_Key_R_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    List_Tab_Key_R_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    List_Tab_Key_R_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    List_Tab_Key_R_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    List_Tab_Key_R_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    List_Tab_Key_R_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    List_Tab_Key_R_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    List_Tab_Key_R_Panel_Progress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    List_Tab_Key_R_Panel_Progress_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    List_Tab_Key_R_Panel_Progress_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    List_Tab_Key_R_Img_Progress_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    List_Tab_Key_R_Img_Progress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    List_Tab_Key_R_Img_Progress_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    List_Tab_Key_R_Img_Progress_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    List_Tab_Key_R_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    List_Tab_Key_R_Txt_Key_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    List_Tab_Key_R_Txt_Key_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    List_Tab_Key_R_Txt_Key_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    List_Tab_Key_R_Txt_Key_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    List_Tab_Key_R_Txt_Key_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    List_Tab_Key_R_Panel_Progress_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    List_Tab_Key_R_Img_Progress_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    List_Tab_Key_R_Img_Progress_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    List_Tab_Key_R_Txt_Key_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_SidePopup_R_Top_1_TextBlock_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_SidePopup_R_Top_1_TextBlock_Name_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    UMG_SidePopup_R_Top_1_TextBlock_Name_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_SidePopup_R_Top_1_TextBlock_Name_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_SidePopup_R_Top_1_TextBlock_Name_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_SidePopup_R_Top_1_TextBlock_Name_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_SidePopup_R_Top_1_TextBlock_Name_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_SidePopup_R_Top_1_Btn_Close_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_SidePopup_R_Top_1_Btn_Close_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_SidePopup_R_Top_1_Btn_Close_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_SidePopup_R_Top_1_Btn_Close_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_SidePopup_R_Top_1_Btn_Close_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_SidePopup_R_Top_1_Btn_Close_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_SidePopup_R_Top_1_Btn_Close_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_SidePopup_R_Top_1_Btn_Close_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_SidePopup_R_Top_1_Btn_Close_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_SidePopup_R_Top_1_Btn_Close_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    UMG_SidePopup_R_Top_1_Btn_Close_Wgs_Function_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_SidePopup_R_Top_1_Btn_Close_Wgs_Function_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_SidePopup_R_Top_1_Btn_Close_Wgs_Function_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_SidePopup_R_Top_1_Btn_Close_Wgs_Function_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_SidePopup_R_Top_1_Btn_Close_Img_Return_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_SidePopup_R_Top_1_Btn_Close_Img_Return_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_SidePopup_R_Top_1_Btn_Close_Img_Return_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_SidePopup_R_Top_1_Btn_Close_Img_Return_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_SidePopup_R_Top_1_Btn_Close_Img_Return_Hover_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_SidePopup_R_Top_1_Btn_Close_Img_Return_Hover_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_SidePopup_R_Top_1_Btn_Close_Img_Return_Hover_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_SidePopup_R_Top_1_Btn_Close_Img_Return_Hover_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_SidePopup_R_Top_1_Btn_Close_Btn_ClickArea_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_SidePopup_R_Top_1_Btn_Close_Btn_ClickArea_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_SidePopup_R_Top_1_Btn_Close_Btn_ClickArea_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_SidePopup_R_Top_1_Btn_Close_Btn_ClickArea_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_SidePopup_R_Top_1_Btn_Close_Wgs_Function_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_SidePopup_R_Top_1_Btn_Close_Img_Return_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_SidePopup_R_Top_1_Btn_Close_Img_Return_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_SidePopup_R_Top_1_Btn_Close_Img_Return_Hover_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_SidePopup_R_Top_1_Btn_Close_Img_Return_Hover_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_SidePopup_R_Top_1_Btn_Close_Btn_ClickArea_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_SidePopup_R_Top_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_SidePopup_R_Top_1_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_SidePopup_R_Top_1_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_SidePopup_R_Top_1_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    List_Tab_11_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    List_Tab_11_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    List_Tab_11_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    List_Tab_11_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle
  }
  _SP.Logger.LogWarn("c_UMG_BigMap_Air_Duct_Panel_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_BigMap_Air_Duct_Panel_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_BigMap_Air_Duct_Panel_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_BigMap_Air_Duct_Panel_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_BigMap_Air_Duct_Panel_Base:OnShow Please override this function on Controller")
end

function c_UMG_BigMap_Air_Duct_Panel_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_BigMap_Air_Duct_Panel_Base:OnHidden Please override this function on Controller")
end

function c_UMG_BigMap_Air_Duct_Panel_Base:BindEvent_Btn_Close_Close_Btn_OnClicked()
  _SP.Logger.LogWarn("c_UMG_BigMap_Air_Duct_Panel_Base:BindEvent_Btn_Close_Close_Btn_OnClicked Please override this function on Controller")
end

function c_UMG_BigMap_Air_Duct_Panel_Base:BindEvent_Btn_Close_Close_Btn_OnPressed()
  _SP.Logger.LogWarn("c_UMG_BigMap_Air_Duct_Panel_Base:BindEvent_Btn_Close_Close_Btn_OnPressed Please override this function on Controller")
end

function c_UMG_BigMap_Air_Duct_Panel_Base:BindEvent_Btn_Close_Close_Btn_OnReleased()
  _SP.Logger.LogWarn("c_UMG_BigMap_Air_Duct_Panel_Base:BindEvent_Btn_Close_Close_Btn_OnReleased Please override this function on Controller")
end

function c_UMG_BigMap_Air_Duct_Panel_Base:BindEvent_Btn_Close_Close_Btn_OnHovered()
  _SP.Logger.LogWarn("c_UMG_BigMap_Air_Duct_Panel_Base:BindEvent_Btn_Close_Close_Btn_OnHovered Please override this function on Controller")
end

function c_UMG_BigMap_Air_Duct_Panel_Base:BindEvent_Btn_Close_Close_Btn_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_BigMap_Air_Duct_Panel_Base:BindEvent_Btn_Close_Close_Btn_OnUnhovered Please override this function on Controller")
end

function c_UMG_BigMap_Air_Duct_Panel_Base:BindEvent_Btn_Close_Back_btn_OnClicked()
  _SP.Logger.LogWarn("c_UMG_BigMap_Air_Duct_Panel_Base:BindEvent_Btn_Close_Back_btn_OnClicked Please override this function on Controller")
end

function c_UMG_BigMap_Air_Duct_Panel_Base:BindEvent_Btn_Close_Back_btn_OnPressed()
  _SP.Logger.LogWarn("c_UMG_BigMap_Air_Duct_Panel_Base:BindEvent_Btn_Close_Back_btn_OnPressed Please override this function on Controller")
end

function c_UMG_BigMap_Air_Duct_Panel_Base:BindEvent_Btn_Close_Back_btn_OnReleased()
  _SP.Logger.LogWarn("c_UMG_BigMap_Air_Duct_Panel_Base:BindEvent_Btn_Close_Back_btn_OnReleased Please override this function on Controller")
end

function c_UMG_BigMap_Air_Duct_Panel_Base:BindEvent_Btn_Close_Back_btn_OnHovered()
  _SP.Logger.LogWarn("c_UMG_BigMap_Air_Duct_Panel_Base:BindEvent_Btn_Close_Back_btn_OnHovered Please override this function on Controller")
end

function c_UMG_BigMap_Air_Duct_Panel_Base:BindEvent_Btn_Close_Back_btn_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_BigMap_Air_Duct_Panel_Base:BindEvent_Btn_Close_Back_btn_OnUnhovered Please override this function on Controller")
end

function c_UMG_BigMap_Air_Duct_Panel_Base:BindEvent_UMG_SidePopup_R_Top_1_Btn_Close_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_BigMap_Air_Duct_Panel_Base:BindEvent_UMG_SidePopup_R_Top_1_Btn_Close_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_BigMap_Air_Duct_Panel_Base:BindEvent_List_Tab_11_BP_OnEntryInitialized()
  _SP.Logger.LogWarn("c_UMG_BigMap_Air_Duct_Panel_Base:BindEvent_List_Tab_11_BP_OnEntryInitialized Please override this function on Controller")
end

function c_UMG_BigMap_Air_Duct_Panel_Base:BindEvent_List_Tab_11_BP_OnEntryReleased()
  _SP.Logger.LogWarn("c_UMG_BigMap_Air_Duct_Panel_Base:BindEvent_List_Tab_11_BP_OnEntryReleased Please override this function on Controller")
end

function c_UMG_BigMap_Air_Duct_Panel_Base:BindEvent_List_Tab_11_BP_OnListInitFinished()
  _SP.Logger.LogWarn("c_UMG_BigMap_Air_Duct_Panel_Base:BindEvent_List_Tab_11_BP_OnListInitFinished Please override this function on Controller")
end

return c_UMG_BigMap_Air_Duct_Panel_Base
