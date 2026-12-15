local c_UMG_BigMap_CustomMark_UpperLimit_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_BigMap_CustomMark_UpperLimit_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Txt_Custom_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Custom_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Txt_Custom_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Txt_Custom_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Txt_Custom_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Txt_Custom_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Txt_Custom_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Txt_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Num_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Txt_Num_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Txt_Num_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    Txt_Num_ShrinkWrapWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    Txt_Num_Justification = _SP.CommonDefine.WidgetLuaBindingType.ETextJustifyType,
    Txt_Num_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Txt_Num_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Txt_Num_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Delete_Focus_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Delete_Focus_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Delete_Focus_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Btn_Delete_Focus_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Delete_Focus_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Delete_Focus_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Delete_Focus_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Delete_Focus_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Delete_Focus_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Delete_Focus_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    Btn_Delete_Hover_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Delete_Hover_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Delete_Hover_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Btn_Delete_Hover_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Delete_Hover_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Delete_Hover_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Delete_Hover_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Delete_Hover_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Delete_Hover_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Delete_Hover_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    Btn_Delete_bActive = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Delete_bLock = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Delete_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Btn_Delete_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Delete_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Delete_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Delete_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Delete_bSelect = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Delete_bPlayAnimation = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Delete_NativeSetIcon = _SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon,
    Btn_Delete_Img_Bg_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Btn_Delete_Img_Bg_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Delete_Img_Bg_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Delete_Img_Bg_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Delete_Img_Icon_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Btn_Delete_Img_Icon_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Delete_Img_Icon_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Delete_Img_Icon_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Delete_Btn_ClickArea_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Delete_Btn_ClickArea_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Btn_Delete_Btn_ClickArea_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Delete_Btn_ClickArea_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Delete_Img_Bg_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Btn_Delete_Img_Bg_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Delete_Img_Icon_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Btn_Delete_Img_Icon_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Btn_Delete_Btn_ClickArea_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Img_BG_2_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Img_BG_2_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Img_BG_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_BG_2_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Img_BG_2_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Img_BG_2_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Img_BG_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Img_BG_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Img_BG_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_BG_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Img_BG_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Img_BG_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle
  }
  _SP.Logger.LogWarn("c_UMG_BigMap_CustomMark_UpperLimit_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_BigMap_CustomMark_UpperLimit_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_BigMap_CustomMark_UpperLimit_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_BigMap_CustomMark_UpperLimit_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_BigMap_CustomMark_UpperLimit_Base:OnShow Please override this function on Controller")
end

function c_UMG_BigMap_CustomMark_UpperLimit_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_BigMap_CustomMark_UpperLimit_Base:OnHidden Please override this function on Controller")
end

function c_UMG_BigMap_CustomMark_UpperLimit_Base:BindEvent_Txt_Num_OnHyperLinkClicked()
  _SP.Logger.LogWarn("c_UMG_BigMap_CustomMark_UpperLimit_Base:BindEvent_Txt_Num_OnHyperLinkClicked Please override this function on Controller")
end

function c_UMG_BigMap_CustomMark_UpperLimit_Base:BindEvent_Btn_Delete_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_BigMap_CustomMark_UpperLimit_Base:BindEvent_Btn_Delete_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_BigMap_CustomMark_UpperLimit_Base:BindEvent_Btn_Delete_ButtonPressedEvent()
  _SP.Logger.LogWarn("c_UMG_BigMap_CustomMark_UpperLimit_Base:BindEvent_Btn_Delete_ButtonPressedEvent Please override this function on Controller")
end

function c_UMG_BigMap_CustomMark_UpperLimit_Base:BindEvent_Btn_Delete_ButtonReleasedEvent()
  _SP.Logger.LogWarn("c_UMG_BigMap_CustomMark_UpperLimit_Base:BindEvent_Btn_Delete_ButtonReleasedEvent Please override this function on Controller")
end

return c_UMG_BigMap_CustomMark_UpperLimit_Base
