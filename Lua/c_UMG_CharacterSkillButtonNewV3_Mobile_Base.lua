local c_UMG_CharacterSkillButtonNewV3_Mobile_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_CharacterSkillButtonNewV3_Mobile_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Overlay_Skill_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_Ultimate_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_Attack_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_Block_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_Dodge_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_Lock_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_Execution_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Execution_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Ultimate_CD_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Ultimate_CD_Time_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ExecutionBtn_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Ultimate_Image_Ultimate_Color_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Btn_Attack_Image_EasyMode_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Ultimate_Button_HeadItem_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Ultimate_Panel_CD_PC_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Ultimate_Img_CD_Progress_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Btn_Skill_Image_Icon_Disable_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Ultimate_Image_Icon_Disable_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Attack_Image_Icon_Disable_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Skill_Image_Icon_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Ultimate_Image_Icon_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Attack_Image_Icon_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Execution_Skills_Combo_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Execution_Panel_Release_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Execution_Panel_LongPress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Ultimate_Image_Ultimate_Color_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Ultimate_VXF_Loop_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Ultimate_Panel_VX_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Dodge_Skills_Combo_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Dodge_Panel_Release_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Dodge_Panel_LongPress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Block_Skills_Combo_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Block_Panel_Release_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Block_Panel_LongPress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Attack_Skills_Combo_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Attack_Panel_Release_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Attack_Panel_LongPress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Ultimate_Skills_Combo_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Ultimate_Panel_Release_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Ultimate_Panel_LongPress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Skill_Skills_Combo_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Execution_Panel_CD_PC_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Skill_Panel_Release_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Skill_Panel_LongPress_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Skill_Panel_CD_PC_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Attack_Panel_CD_PC_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Block_Panel_CD_PC_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Dodge_Panel_CD_PC_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Execution_Handle_Dot_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Btn_Execution_Handle_Glow_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Btn_Execution_VX_Handle_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Execution_Img_CD_Progress_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Btn_Execution_Image_Ultimate_Color_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Btn_Ultimate_VX_Handle_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Ultimate_Handle_Dot_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Btn_Ultimate_VX_Handle_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Ultimate_Handle_Glow_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    UMG_SkillButton_EasyMode_Text_EasyMode_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_SkillButton_EasyMode_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Ultimate_Image_Icon_Disable_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Ultimate_Image_Icon_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Skill_Image_Icon_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Skill_Image_Icon_Disable_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float
  }
  _SP.Logger.LogWarn("c_UMG_CharacterSkillButtonNewV3_Mobile_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_CharacterSkillButtonNewV3_Mobile_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_CharacterSkillButtonNewV3_Mobile_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_CharacterSkillButtonNewV3_Mobile_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_CharacterSkillButtonNewV3_Mobile_Base:OnShow Please override this function on Controller")
end

function c_UMG_CharacterSkillButtonNewV3_Mobile_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_CharacterSkillButtonNewV3_Mobile_Base:OnHidden Please override this function on Controller")
end

return c_UMG_CharacterSkillButtonNewV3_Mobile_Base
