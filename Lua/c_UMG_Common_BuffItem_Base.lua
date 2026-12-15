local c_UMG_Common_BuffItem_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Common_BuffItem_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    ProgressBar_Square_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    ProgressBar_Square_FillColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    ProgressBar_Square_BorderPadding = _SP.CommonDefine.WidgetLuaBindingType.FVector2D,
    ProgressBar_Square_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ProgressBar_Square_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    ProgressBar_Square_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    ProgressBar_Square_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Img_BuffIcon_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Img_BuffIcon_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Img_BuffIcon_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_BuffIcon_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Img_BuffIcon_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Img_BuffIcon_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Switcher_Arrow_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Switcher_Arrow_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Switcher_Arrow_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Switcher_Arrow_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Switcher_Arrow_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Text_level_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_level_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_level_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_level_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_level_ShrinkWrapWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_level_Justification = _SP.CommonDefine.WidgetLuaBindingType.ETextJustifyType,
    Text_level_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_level_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_level_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle
  }
  _SP.Logger.LogWarn("c_UMG_Common_BuffItem_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Common_BuffItem_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Common_BuffItem_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Common_BuffItem_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Common_BuffItem_Base:OnShow Please override this function on Controller")
end

function c_UMG_Common_BuffItem_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Common_BuffItem_Base:OnHidden Please override this function on Controller")
end

function c_UMG_Common_BuffItem_Base:BindEvent_Text_level_OnHyperLinkClicked()
  _SP.Logger.LogWarn("c_UMG_Common_BuffItem_Base:BindEvent_Text_level_OnHyperLinkClicked Please override this function on Controller")
end

return c_UMG_Common_BuffItem_Base
