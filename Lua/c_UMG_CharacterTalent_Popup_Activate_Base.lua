local c_UMG_CharacterTalent_Popup_Activate_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_CharacterTalent_Popup_Activate_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    WidgetSwitcher_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    CharTal_SkillIcon_NotActivated_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharTal_SkillIcon_Activated_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharTal_SkillIcon_Icon_Skill_Activated_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    CharTal_AttrIcon_NotActivated_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharTal_AttrIcon_Activated_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharTal_AttrIcon_Icon_Skill_Activated_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Text_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Description_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_CharacterShow_Popup_CharShow_PopupBg_Text_Tips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_CharacterShow_Popup_CharShow_PopupBg_TextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_CharacterShow_Popup_CharShow_PopupBg_InputPrompt_Text_Text_InputPrompt_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_CharacterTalent_Popup_Activate_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_CharacterTalent_Popup_Activate_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_CharacterTalent_Popup_Activate_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_CharacterTalent_Popup_Activate_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_CharacterTalent_Popup_Activate_Base:OnShow Please override this function on Controller")
end

function c_UMG_CharacterTalent_Popup_Activate_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_CharacterTalent_Popup_Activate_Base:OnHidden Please override this function on Controller")
end

function c_UMG_CharacterTalent_Popup_Activate_Base:BindEvent_UMG_CharacterShow_Popup_Btn_Close_OnClicked()
  _SP.Logger.LogWarn("c_UMG_CharacterTalent_Popup_Activate_Base:BindEvent_UMG_CharacterShow_Popup_Btn_Close_OnClicked Please override this function on Controller")
end

return c_UMG_CharacterTalent_Popup_Activate_Base
