local c_UMG_QAGM_TextBlock_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_QAGM_TextBlock_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Description_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_Description_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_Description_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Description_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Description_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Description_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_Description_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Title_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_Title_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_Title_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Title_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Title_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Title_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_QAGM_TextBlock_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_QAGM_TextBlock_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_QAGM_TextBlock_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_QAGM_TextBlock_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_QAGM_TextBlock_Base:OnShow Please override this function on Controller")
end

function c_UMG_QAGM_TextBlock_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_QAGM_TextBlock_Base:OnHidden Please override this function on Controller")
end

return c_UMG_QAGM_TextBlock_Base
