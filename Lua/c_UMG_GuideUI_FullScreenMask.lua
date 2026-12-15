local c_UMG_GuideUI_FullScreenMask = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_GuideUI_FullScreenMask:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Btn_HighLight_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_HighLight_BackgroundColor = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Btn_HighLight_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_HighLight_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_HighLight_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle
  }
end

function c_UMG_GuideUI_FullScreenMask:OnUnInitialize()
end

function c_UMG_GuideUI_FullScreenMask:OnShow()
end

function c_UMG_GuideUI_FullScreenMask:OnHidden()
end

function c_UMG_GuideUI_FullScreenMask:BindEvent_Btn_HighLight_OnClicked()
end

function c_UMG_GuideUI_FullScreenMask:BindEvent_Btn_HighLight_OnPressed()
end

function c_UMG_GuideUI_FullScreenMask:BindEvent_Btn_HighLight_OnReleased()
end

function c_UMG_GuideUI_FullScreenMask:BindEvent_Btn_HighLight_OnHovered()
end

function c_UMG_GuideUI_FullScreenMask:BindEvent_Btn_HighLight_OnUnhovered()
end

return c_UMG_GuideUI_FullScreenMask
