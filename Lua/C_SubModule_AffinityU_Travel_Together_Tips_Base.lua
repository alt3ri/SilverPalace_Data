local C_SubModule_AffinityU_Travel_Together_Tips_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function C_SubModule_AffinityU_Travel_Together_Tips_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("C_SubModule_AffinityU_Travel_Together_Tips_Base:OnInitialize Please override this function on Controller")
end

function C_SubModule_AffinityU_Travel_Together_Tips_Base:OnUnInitialize()
  _SP.Logger.LogWarn("C_SubModule_AffinityU_Travel_Together_Tips_Base:OnUnInitialize Please override this function on Controller")
end

function C_SubModule_AffinityU_Travel_Together_Tips_Base:OnShow()
  _SP.Logger.LogWarn("C_SubModule_AffinityU_Travel_Together_Tips_Base:OnShow Please override this function on Controller")
end

function C_SubModule_AffinityU_Travel_Together_Tips_Base:OnHidden()
  _SP.Logger.LogWarn("C_SubModule_AffinityU_Travel_Together_Tips_Base:OnHidden Please override this function on Controller")
end

function C_SubModule_AffinityU_Travel_Together_Tips_Base:BindEvent_Btn_Exit_Btn_ClickArea_OnClicked()
  _SP.Logger.LogWarn("C_SubModule_AffinityU_Travel_Together_Tips_Base:BindEvent_Btn_Exit_Btn_ClickArea_OnClicked Please override this function on Controller")
end

return C_SubModule_AffinityU_Travel_Together_Tips_Base
