local c_UMG_Scenario_DialogueB_BlackBorder = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Scenario_DialogueB_BlackBorder:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    RetainerBox_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RetainerBox_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    RetainerBox_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    RetainerBox_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle
  }
end

function c_UMG_Scenario_DialogueB_BlackBorder:OnUnInitialize()
end

function c_UMG_Scenario_DialogueB_BlackBorder:OnShow()
end

function c_UMG_Scenario_DialogueB_BlackBorder:OnHidden()
end

return c_UMG_Scenario_DialogueB_BlackBorder
