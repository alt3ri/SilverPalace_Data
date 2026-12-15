local c_UMG_UIPollV2Test_Item_WithCtrl_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_UIPollV2Test_Item_WithCtrl_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    SPText_Desc_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SPText_Desc_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    SPText_Desc_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    SPText_Desc_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SPText_Desc_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    SPText_Desc_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    SPText_Desc_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle
  }
  _SP.Logger.LogWarn("c_UMG_UIPollV2Test_Item_WithCtrl_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_UIPollV2Test_Item_WithCtrl_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_UIPollV2Test_Item_WithCtrl_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_UIPollV2Test_Item_WithCtrl_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_UIPollV2Test_Item_WithCtrl_Base:OnShow Please override this function on Controller")
end

function c_UMG_UIPollV2Test_Item_WithCtrl_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_UIPollV2Test_Item_WithCtrl_Base:OnHidden Please override this function on Controller")
end

return c_UMG_UIPollV2Test_Item_WithCtrl_Base
