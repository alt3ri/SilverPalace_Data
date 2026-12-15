local c_UMG_CharacterMotive_Popup_EmpathyLink_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_CharacterMotive_Popup_EmpathyLink_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    CharShow_Popup_CharShow_PopupBg_TextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharShow_Popup_CharShow_PopupBg_Text_Tips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Class_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Level_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Level_2_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Class_2_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Description_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharShow_Popup_CharShow_PopupBg_InputPrompt_Text_Text_InputPrompt_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_CharacterMotive_Popup_EmpathyLink_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_CharacterMotive_Popup_EmpathyLink_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_CharacterMotive_Popup_EmpathyLink_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_CharacterMotive_Popup_EmpathyLink_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_CharacterMotive_Popup_EmpathyLink_Base:OnShow Please override this function on Controller")
end

function c_UMG_CharacterMotive_Popup_EmpathyLink_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_CharacterMotive_Popup_EmpathyLink_Base:OnHidden Please override this function on Controller")
end

function c_UMG_CharacterMotive_Popup_EmpathyLink_Base:BindEvent_CharShow_Popup_Btn_Close_OnClicked()
  _SP.Logger.LogWarn("c_UMG_CharacterMotive_Popup_EmpathyLink_Base:BindEvent_CharShow_Popup_Btn_Close_OnClicked Please override this function on Controller")
end

return c_UMG_CharacterMotive_Popup_EmpathyLink_Base
