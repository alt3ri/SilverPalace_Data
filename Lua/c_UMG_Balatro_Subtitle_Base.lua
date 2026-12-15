local c_UMG_Balatro_Subtitle_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Balatro_Subtitle_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Subtitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Subtitle_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Subtitle_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Subtitle_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Subtitle_ShrinkWrapWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Subtitle_Justification = _SP.CommonDefine.WidgetLuaBindingType.ETextJustifyType,
    Text_Subtitle_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Subtitle_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_Subtitle_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Nightmare_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Nightmare_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Nightmare_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Nightmare_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle
  }
  _SP.Logger.LogWarn("c_UMG_Balatro_Subtitle_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Balatro_Subtitle_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Balatro_Subtitle_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Balatro_Subtitle_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Balatro_Subtitle_Base:OnShow Please override this function on Controller")
end

function c_UMG_Balatro_Subtitle_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Balatro_Subtitle_Base:OnHidden Please override this function on Controller")
end

function c_UMG_Balatro_Subtitle_Base:BindEvent_Text_Subtitle_OnHyperLinkClicked()
  _SP.Logger.LogWarn("c_UMG_Balatro_Subtitle_Base:BindEvent_Text_Subtitle_OnHyperLinkClicked Please override this function on Controller")
end

return c_UMG_Balatro_Subtitle_Base
