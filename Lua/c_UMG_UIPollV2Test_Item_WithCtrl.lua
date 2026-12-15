local c_UMG_UIPollV2Test_Item_WithCtrl = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleDynamicControllerBase)

function c_UMG_UIPollV2Test_Item_WithCtrl:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    SPText_Desc_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SPText_Desc_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    SPText_Desc_WrapTextAt = _SP.CommonDefine.WidgetLuaBindingType.float,
    SPText_Desc_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SPText_Desc_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    SPText_Desc_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    SPText_Desc_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle
  }
end

function c_UMG_UIPollV2Test_Item_WithCtrl:FormatView(Params)
  Params = Params or {}
  local serial = Params.WithCtrlSerial or 0
  local text = tostring(serial)
  self.WidgetBinding.SPText_Desc_Text = text
end

function c_UMG_UIPollV2Test_Item_WithCtrl:OnUnInitialize()
end

function c_UMG_UIPollV2Test_Item_WithCtrl:OnShow()
end

function c_UMG_UIPollV2Test_Item_WithCtrl:OnHidden()
end

return c_UMG_UIPollV2Test_Item_WithCtrl
