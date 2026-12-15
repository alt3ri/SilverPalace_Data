local c_UMG_Friend_Online_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Friend_Online_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Online_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Text_Online_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_Online_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Online_Justification = _SP.CommonDefine.WidgetLuaBindingType.ETextJustifyType,
    Text_Online_ShrinkWrapWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Online_MinDesiredWidth = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Online_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Online_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Online_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Img_Online_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle,
    Img_Online_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Img_Online_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Img_Online_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Img_Online_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Img_Online_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor
  }
  _SP.Logger.LogWarn("c_UMG_Friend_Online_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Friend_Online_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Friend_Online_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Friend_Online_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Friend_Online_Base:OnShow Please override this function on Controller")
end

function c_UMG_Friend_Online_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Friend_Online_Base:OnHidden Please override this function on Controller")
end

function c_UMG_Friend_Online_Base:BindEvent_Text_Online_OnHyperLinkClicked()
  _SP.Logger.LogWarn("c_UMG_Friend_Online_Base:BindEvent_Text_Online_OnHyperLinkClicked Please override this function on Controller")
end

return c_UMG_Friend_Online_Base
