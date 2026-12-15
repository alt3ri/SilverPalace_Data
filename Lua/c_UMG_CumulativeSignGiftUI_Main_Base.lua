local c_UMG_CumulativeSignGiftUI_Main_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_CumulativeSignGiftUI_Main_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_RemainTime_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Btn_Buy_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Countdown_Txt_Time_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Explain_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Btn_Buy_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Btn_Buy_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Btn_Buy_Btn_ClickArea_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Price_Text_CurrencyNumber_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Title_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_Title_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Title_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Title_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Title_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_Title_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_RemainTime_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_RemainTime_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_RemainTime_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_RemainTime_ShrinkWrapWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_RemainTime_Justification = _SP.CommonDefine.WidgetLuaBindingType.ETextJustifyType,
    Text_RemainTime_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_RemainTime_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_RemainTime_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Countdown_Img_Time_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_Common_Countdown_Img_Time_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Common_Countdown_Img_Time_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Countdown_Img_Time_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Countdown_Img_Time_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Countdown_Img_Time_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Countdown_Txt_Time_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Countdown_Txt_Time_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Countdown_Txt_Time_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Countdown_Txt_Time_ShrinkWrapWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Countdown_Txt_Time_Justification = _SP.CommonDefine.WidgetLuaBindingType.ETextJustifyType,
    UMG_Common_Countdown_Txt_Time_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Countdown_Txt_Time_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Countdown_Txt_Time_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Countdown_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Countdown_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Countdown_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Countdown_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Countdown_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Countdown_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Countdown_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Countdown_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_Explain_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Explain_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Explain_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Explain_ShrinkWrapWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Explain_Justification = _SP.CommonDefine.WidgetLuaBindingType.ETextJustifyType,
    Text_Explain_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Explain_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_Explain_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    List_GetProps_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    List_GetProps_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    List_GetProps_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    List_GetProps_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_ValueTag_Text_Greatvalue_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_ValueTag_Text_Greatvalue_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ValueTag_Text_Greatvalue_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ValueTag_Text_Greatvalue_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ValueTag_Text_Greatvalue_ShrinkWrapWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ValueTag_Text_Greatvalue_Justification = _SP.CommonDefine.WidgetLuaBindingType.ETextJustifyType,
    UMG_ValueTag_Text_Greatvalue_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ValueTag_Text_Greatvalue_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ValueTag_Text_Greatvalue_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_ValueTag_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_ValueTag_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_ValueTag_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_ValueTag_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    CustomView_Single_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CustomView_Single_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    CustomView_Single_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    CustomView_Single_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Price_Overlay_RecommendedText_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Price_Overlay_RecommendedText_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Price_Overlay_RecommendedText_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Price_Overlay_RecommendedText_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Price_Text_Greatvalue_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Price_Text_Greatvalue_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Price_Text_Greatvalue_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Price_Text_Greatvalue_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Price_Text_Greatvalue_ShrinkWrapWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Price_Text_Greatvalue_Justification = _SP.CommonDefine.WidgetLuaBindingType.ETextJustifyType,
    UMG_Price_Text_Greatvalue_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Price_Text_Greatvalue_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Price_Text_Greatvalue_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Price_Text_CurrencyNumber_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Price_Text_CurrencyNumber_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Price_Text_CurrencyNumber_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Price_Text_CurrencyNumber_ShrinkWrapWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Price_Text_CurrencyNumber_Justification = _SP.CommonDefine.WidgetLuaBindingType.ETextJustifyType,
    UMG_Price_Text_CurrencyNumber_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Price_Text_CurrencyNumber_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Price_Text_CurrencyNumber_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Price_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Price_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Price_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Price_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Btn_Buy_Key_Console_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Btn_Buy_Key_Console_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Btn_Buy_Key_Console_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_Common_Btn_Buy_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Btn_Buy_Key_Console_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Btn_Buy_Key_Console_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Btn_Buy_Key_Console_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Btn_Buy_Key_Console_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Btn_Buy_Key_Console_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Btn_Buy_Key_Console_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    UMG_Common_Btn_Buy_Key_Console_Panel_Progress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Btn_Buy_Key_Console_Panel_Progress_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Btn_Buy_Key_Console_Panel_Progress_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Btn_Buy_Key_Console_Img_Progress_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_Common_Btn_Buy_Key_Console_Img_Progress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Btn_Buy_Key_Console_Img_Progress_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Btn_Buy_Key_Console_Img_Progress_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Btn_Buy_Key_Console_Txt_Key_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Btn_Buy_Key_Console_Txt_Key_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Btn_Buy_Key_Console_Txt_Key_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Btn_Buy_Key_Console_Txt_Key_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Btn_Buy_Key_Console_Txt_Key_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Btn_Buy_Key_Console_Panel_Progress_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Btn_Buy_Key_Console_Img_Progress_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Common_Btn_Buy_Key_Console_Img_Progress_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Btn_Buy_Key_Console_Txt_Key_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Btn_Buy_Hover_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Btn_Buy_Hover_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Btn_Buy_Hover_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_Common_Btn_Buy_Hover_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Btn_Buy_Hover_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Btn_Buy_Hover_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Btn_Buy_Hover_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Btn_Buy_Hover_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Btn_Buy_Hover_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Btn_Buy_Hover_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    UMG_Common_Btn_Buy_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Btn_Buy_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Btn_Buy_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_Common_Btn_Buy_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Btn_Buy_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Btn_Buy_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Btn_Buy_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Btn_Buy_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Btn_Buy_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    UMG_Common_Btn_Buy_Size_Btn_WidthOverride = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Btn_Buy_Size_Btn_HeightOverride = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Btn_Buy_Size_Btn_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Btn_Buy_Size_Btn_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Btn_Buy_Size_Btn_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Btn_Buy_Panel_Btn_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Btn_Buy_Panel_Btn_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Btn_Buy_Panel_Btn_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Btn_Buy_Img_BtnBg_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_Common_Btn_Buy_Img_BtnBg_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Btn_Buy_Img_BtnBg_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Btn_Buy_Img_BtnBg_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Btn_Buy_Img_BtnBg_HighLight_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_Common_Btn_Buy_Img_BtnBg_HighLight_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Btn_Buy_Img_BtnBg_HighLight_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Btn_Buy_Img_BtnBg_HighLight_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Btn_Buy_Img_BtnLine_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_Common_Btn_Buy_Img_BtnLine_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Btn_Buy_Img_BtnLine_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Btn_Buy_Img_BtnLine_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Btn_Buy_Text_Info_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Btn_Buy_Text_Info_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Btn_Buy_Text_Info_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Btn_Buy_Text_Info_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Btn_Buy_Text_Info_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Btn_Buy_Btn_ClickArea_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Common_Btn_Buy_Btn_ClickArea_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_Common_Btn_Buy_Btn_ClickArea_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_Btn_Buy_Size_Btn_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Btn_Buy_Panel_Btn_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Btn_Buy_Img_BtnBg_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Common_Btn_Buy_Img_BtnBg_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Btn_Buy_Img_BtnBg_HighLight_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Common_Btn_Buy_Img_BtnBg_HighLight_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Btn_Buy_Img_BtnLine_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_Common_Btn_Buy_Img_BtnLine_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Btn_Buy_Text_Info_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    UMG_Common_Btn_Buy_Btn_ClickArea_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle
  }
  _SP.Logger.LogWarn("c_UMG_CumulativeSignGiftUI_Main_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_CumulativeSignGiftUI_Main_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_CumulativeSignGiftUI_Main_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_CumulativeSignGiftUI_Main_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_CumulativeSignGiftUI_Main_Base:OnShow Please override this function on Controller")
end

function c_UMG_CumulativeSignGiftUI_Main_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_CumulativeSignGiftUI_Main_Base:OnHidden Please override this function on Controller")
end

function c_UMG_CumulativeSignGiftUI_Main_Base:BindEvent_UMG_Common_Btn_Buy_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_CumulativeSignGiftUI_Main_Base:BindEvent_UMG_Common_Btn_Buy_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_CumulativeSignGiftUI_Main_Base:BindEvent_Text_RemainTime_OnHyperLinkClicked()
  _SP.Logger.LogWarn("c_UMG_CumulativeSignGiftUI_Main_Base:BindEvent_Text_RemainTime_OnHyperLinkClicked Please override this function on Controller")
end

function c_UMG_CumulativeSignGiftUI_Main_Base:BindEvent_UMG_Common_Countdown_Txt_Time_OnHyperLinkClicked()
  _SP.Logger.LogWarn("c_UMG_CumulativeSignGiftUI_Main_Base:BindEvent_UMG_Common_Countdown_Txt_Time_OnHyperLinkClicked Please override this function on Controller")
end

function c_UMG_CumulativeSignGiftUI_Main_Base:BindEvent_Text_Explain_OnHyperLinkClicked()
  _SP.Logger.LogWarn("c_UMG_CumulativeSignGiftUI_Main_Base:BindEvent_Text_Explain_OnHyperLinkClicked Please override this function on Controller")
end

function c_UMG_CumulativeSignGiftUI_Main_Base:BindEvent_UMG_ValueTag_Text_Greatvalue_OnHyperLinkClicked()
  _SP.Logger.LogWarn("c_UMG_CumulativeSignGiftUI_Main_Base:BindEvent_UMG_ValueTag_Text_Greatvalue_OnHyperLinkClicked Please override this function on Controller")
end

function c_UMG_CumulativeSignGiftUI_Main_Base:BindEvent_UMG_Price_Text_Greatvalue_OnHyperLinkClicked()
  _SP.Logger.LogWarn("c_UMG_CumulativeSignGiftUI_Main_Base:BindEvent_UMG_Price_Text_Greatvalue_OnHyperLinkClicked Please override this function on Controller")
end

function c_UMG_CumulativeSignGiftUI_Main_Base:BindEvent_UMG_Price_Text_CurrencyNumber_OnHyperLinkClicked()
  _SP.Logger.LogWarn("c_UMG_CumulativeSignGiftUI_Main_Base:BindEvent_UMG_Price_Text_CurrencyNumber_OnHyperLinkClicked Please override this function on Controller")
end

return c_UMG_CumulativeSignGiftUI_Main_Base
