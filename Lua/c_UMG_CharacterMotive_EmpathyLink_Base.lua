local c_UMG_CharacterMotive_EmpathyLink_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_CharacterMotive_EmpathyLink_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Effect_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Level_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_SkillDetail_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharShow_IntroTitle_Text_Introduction_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharShow_AutoInsertion_Text_AutoInsertion_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_EmpathyLink_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_EmpathyLink_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharShow_IntroTitle_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharShow_AutoInsertion_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_EmpathyLink_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_CharacterMotive_EmpathyLink_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_CharacterMotive_EmpathyLink_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_CharacterMotive_EmpathyLink_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_CharacterMotive_EmpathyLink_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_CharacterMotive_EmpathyLink_Base:OnShow Please override this function on Controller")
end

function c_UMG_CharacterMotive_EmpathyLink_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_CharacterMotive_EmpathyLink_Base:OnHidden Please override this function on Controller")
end

function c_UMG_CharacterMotive_EmpathyLink_Base:BindEvent_CharShow_AutoInsertion_Btn_Click_OnClicked()
  _SP.Logger.LogWarn("c_UMG_CharacterMotive_EmpathyLink_Base:BindEvent_CharShow_AutoInsertion_Btn_Click_OnClicked Please override this function on Controller")
end

function c_UMG_CharacterMotive_EmpathyLink_Base:BindEvent_Btn_EmpathyLink_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_CharacterMotive_EmpathyLink_Base:BindEvent_Btn_EmpathyLink_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_CharacterMotive_EmpathyLink_Base
