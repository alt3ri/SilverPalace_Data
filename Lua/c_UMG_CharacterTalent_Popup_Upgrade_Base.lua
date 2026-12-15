local c_UMG_CharacterTalent_Popup_Upgrade_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_CharacterTalent_Popup_Upgrade_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    CharShow_Popup_CharShow_PopupBg_TextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharShow_Popup_CharShow_PopupBg_Text_Tips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Reinforcement_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Reinforcement_2_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharShow_Popup_CharShow_PopupBg_InputPrompt_Text_1_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharShow_Popup_CharShow_PopupBg_InputPrompt_Text_1_Text_InputPrompt_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharShow_Popup_CharShow_PopupBg_InputPrompt_Text_Text_InputPrompt_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_CharacterTalent_Popup_Upgrade_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_CharacterTalent_Popup_Upgrade_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_CharacterTalent_Popup_Upgrade_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_CharacterTalent_Popup_Upgrade_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_CharacterTalent_Popup_Upgrade_Base:OnShow Please override this function on Controller")
end

function c_UMG_CharacterTalent_Popup_Upgrade_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_CharacterTalent_Popup_Upgrade_Base:OnHidden Please override this function on Controller")
end

function c_UMG_CharacterTalent_Popup_Upgrade_Base:BindEvent_CharShow_Popup_Btn_Close_OnClicked()
  _SP.Logger.LogWarn("c_UMG_CharacterTalent_Popup_Upgrade_Base:BindEvent_CharShow_Popup_Btn_Close_OnClicked Please override this function on Controller")
end

return c_UMG_CharacterTalent_Popup_Upgrade_Base
