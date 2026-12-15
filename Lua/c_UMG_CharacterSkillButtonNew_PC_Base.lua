local c_UMG_CharacterSkillButtonNew_PC_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_CharacterSkillButtonNew_PC_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Key_Lock_SPTextBlock_Tips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Key_Lock_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Key_Block_SPTextBlock_Tips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Key_Block_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Key_Dodge_SPTextBlock_Tips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Key_Dodge_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_SKill_Image_Disable_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_SKill_UMG_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_SKill_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Ultimate_Image_Ultimate01_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Ultimate_Image_UltimateCD_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Btn_Ultimate_Image_UltimateCD_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Ultimate_Image_UltimateLine_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Ultimate_Image_UltimateMark_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Ultimate_CD_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Ultimate_CD_Time_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Ultimate_Image_Disable_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Ultimate_UMG_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Ultimate_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_CharacterSkillButtonNew_PC_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_CharacterSkillButtonNew_PC_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_CharacterSkillButtonNew_PC_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_CharacterSkillButtonNew_PC_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_CharacterSkillButtonNew_PC_Base:OnShow Please override this function on Controller")
end

function c_UMG_CharacterSkillButtonNew_PC_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_CharacterSkillButtonNew_PC_Base:OnHidden Please override this function on Controller")
end

return c_UMG_CharacterSkillButtonNew_PC_Base
