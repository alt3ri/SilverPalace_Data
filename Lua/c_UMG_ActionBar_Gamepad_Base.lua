local c_UMG_ActionBar_Gamepad_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_ActionBar_Gamepad_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    InputPrompt_List_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    InputPrompt_List_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    InputPrompt_List_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    InputPrompt_List_SetRenderTransformAngle = _SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle
  }
  _SP.Logger.LogWarn("c_UMG_ActionBar_Gamepad_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_ActionBar_Gamepad_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_ActionBar_Gamepad_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_ActionBar_Gamepad_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_ActionBar_Gamepad_Base:OnShow Please override this function on Controller")
end

function c_UMG_ActionBar_Gamepad_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_ActionBar_Gamepad_Base:OnHidden Please override this function on Controller")
end

return c_UMG_ActionBar_Gamepad_Base
