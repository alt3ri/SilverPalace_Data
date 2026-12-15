local c_UMG_CharacterSkillButtonNewV2_Mobile_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_CharacterSkillButtonNewV2_Mobile_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Overlay_Skill_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Skill_Image_Disable_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_Ultimate_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Ultimate_Image_Ultimate01_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Ultimate_Image_UltimateCD_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Btn_Ultimate_Image_UltimateCD_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Ultimate_Image_UltimateLine_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Ultimate_Image_UltimateMark_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Ultimate_Image_Disable_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_Attack_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Attack_Image_Disable_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_Block_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_Dodge_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_Lock_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Overlay_Execution_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Execution_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Ultimate_CD_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Ultimate_CD_Time_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ExecutionBtn_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Skill_Image_NormalBg01_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Skill_Image_Icon_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Ultimate_Image_NormalBg01_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Ultimate_Image_Icon_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Attack_Image_NormalBg01_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Attack_Image_Icon_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Btn_Ultimate_Image_Ultimate_Color_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Btn_Attack_Image_EasyMode_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_CharacterSkillButtonNewV2_Mobile_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_CharacterSkillButtonNewV2_Mobile_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_CharacterSkillButtonNewV2_Mobile_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_CharacterSkillButtonNewV2_Mobile_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_CharacterSkillButtonNewV2_Mobile_Base:OnShow Please override this function on Controller")
end

function c_UMG_CharacterSkillButtonNewV2_Mobile_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_CharacterSkillButtonNewV2_Mobile_Base:OnHidden Please override this function on Controller")
end

return c_UMG_CharacterSkillButtonNewV2_Mobile_Base
