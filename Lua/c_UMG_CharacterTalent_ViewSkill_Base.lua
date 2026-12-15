local c_UMG_CharacterTalent_ViewSkill_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_CharacterTalent_ViewSkill_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    CharTal_Info_CharTal_BasicInfo_Text_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharTal_Info_CharTal_BasicInfo_Text_Level_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharTal_Info_Preview_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharTal_Info_CharTal_BasicInfo_CharTal_EnhanceBadge_Text_Level_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharTal_Info_CharTal_BasicInfo_CharTal_EnhanceBadge_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharTal_Info_CharTal_BasicInfo_Text_Parts_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharTal_Info_CommonTab_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharTal_Info_WidgetSwitcher_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    CharTal_Info_UMG_CharTalent_SkillDesc_Text_SkillDesc_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_WBP_Common_Title_Size_Title_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Top_WBP_Common_Title_Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_UMG_Common_TopInfo_Group_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharTal_Info_Btn_LevelUp_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharTal_Info_HorizontalBox_Compare_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharT_SkillIcon_NotActivated_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharT_SkillIcon_Icon_Skill_NotActivated_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    CharT_SkillIcon_Activated_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharT_SkillIcon_Icon_Skill_Activated_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    CharT_SkillIcon_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_CharacterTalent_ViewSkill_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_CharacterTalent_ViewSkill_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_CharacterTalent_ViewSkill_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_CharacterTalent_ViewSkill_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_CharacterTalent_ViewSkill_Base:OnShow Please override this function on Controller")
end

function c_UMG_CharacterTalent_ViewSkill_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_CharacterTalent_ViewSkill_Base:OnHidden Please override this function on Controller")
end

function c_UMG_CharacterTalent_ViewSkill_Base:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_CharacterTalent_ViewSkill_Base:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_CharacterTalent_ViewSkill_Base
