local c_UMG_ActionBar_Gamepad = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_ActionBar_Gamepad:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    InputPrompt_List_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    InputPrompt_List_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    InputPrompt_List_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    InputPrompt_List_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle
  }
end

function c_UMG_ActionBar_Gamepad:OnUnInitialize()
end

function c_UMG_ActionBar_Gamepad:OnShow()
end

function c_UMG_ActionBar_Gamepad:OnHidden()
end

function c_UMG_ActionBar_Gamepad:UpdateEntries()
end

function c_UMG_ActionBar_Gamepad:Refresh()
end

return c_UMG_ActionBar_Gamepad
