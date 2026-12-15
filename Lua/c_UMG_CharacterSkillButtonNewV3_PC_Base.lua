local c_UMG_CharacterSkillButtonNewV3_PC_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_CharacterSkillButtonNewV3_PC_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Key_Lock_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Key_Block_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Key_Dodge_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Skill_UMG_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Skill_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Ultimate_CD_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Ultimate_CD_Time_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Ultimate_UMG_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Ultimate_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Key_Dodge_SPRichTextBlock_Content_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Key_Block_SPRichTextBlock_Content_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Key_Lock_SPRichTextBlock_Content_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Ultimate_Image_Ultimate_Color_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_EasyMode_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_EasyMode_SPRichTextBlock_Content_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Ultimate_Panel_CD_PC_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Ultimate_Img_CD_Progress_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Btn_Skill_Image_Icon_Disable_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Ultimate_Image_Icon_Disable_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Skill_Image_Icon_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Ultimate_Image_Icon_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Ultimate_Skills_Combo_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Ultimate_Panel_VX_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Ultimate_Panel_Release_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Ultimate_Panel_LongPress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Ultimate_VXF_Loop_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Ultimate_Image_Ultimate_Color_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Skill_Skills_Combo_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Skill_Panel_Release_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Skill_Panel_LongPress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Bentham_Skills_Combo_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Bentham_Panel_Release_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Bentham_Panel_LongPress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Bentham_Attack_Skills_Combo_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Bentham_Attack_Panel_Release_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Bentham_Attack_Panel_LongPress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Key_Support_UMG_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Key_Lock_UMG_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Key_Block_UMG_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Key_Dodge_UMG_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Bentham_Attack_Panel_CD_PC_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Bentham_Attack_UMG_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Bentham_Attack_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Bentham_Panel_CD_PC_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Bentham_UMG_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Bentham_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Skill_Panel_CD_PC_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Ultimate_VX_Handle_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Ultimate_VX_Handle_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Ultimate_Handle_Glow_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Btn_Ultimate_Handle_Dot_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Btn_Ultimate_Image_Icon_Disable_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Ultimate_Image_Icon_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Skill_Image_Icon_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Skill_Image_Icon_Disable_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float
  }
  _SP.Logger.LogWarn("c_UMG_CharacterSkillButtonNewV3_PC_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_CharacterSkillButtonNewV3_PC_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_CharacterSkillButtonNewV3_PC_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_CharacterSkillButtonNewV3_PC_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_CharacterSkillButtonNewV3_PC_Base:OnShow Please override this function on Controller")
end

function c_UMG_CharacterSkillButtonNewV3_PC_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_CharacterSkillButtonNewV3_PC_Base:OnHidden Please override this function on Controller")
end

return c_UMG_CharacterSkillButtonNewV3_PC_Base
