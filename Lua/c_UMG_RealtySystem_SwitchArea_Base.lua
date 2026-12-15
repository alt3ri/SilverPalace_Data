local c_UMG_RealtySystem_SwitchArea_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_RealtySystem_SwitchArea_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Common_Top_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_Wgs_Function_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    InputPrompt_SW_1_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    InputPrompt_SW_2_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    InputPrompt_SW_3_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    InputPrompt_SW_4_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_RealtySystem_SwitchArea_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_RealtySystem_SwitchArea_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_SwitchArea_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_RealtySystem_SwitchArea_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_SwitchArea_Base:OnShow Please override this function on Controller")
end

function c_UMG_RealtySystem_SwitchArea_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_SwitchArea_Base:OnHidden Please override this function on Controller")
end

function c_UMG_RealtySystem_SwitchArea_Base:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_SwitchArea_Base:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_RealtySystem_SwitchArea_Base
