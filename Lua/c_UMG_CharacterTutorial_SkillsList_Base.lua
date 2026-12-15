local c_UMG_CharacterTutorial_SkillsList_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_CharacterTutorial_SkillsList_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    CanvasPanel_Root_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SPScrollBox_Skills_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_CharacterTutorial_SkillsList_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_CharacterTutorial_SkillsList_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_CharacterTutorial_SkillsList_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_CharacterTutorial_SkillsList_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_CharacterTutorial_SkillsList_Base:OnShow Please override this function on Controller")
end

function c_UMG_CharacterTutorial_SkillsList_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_CharacterTutorial_SkillsList_Base:OnHidden Please override this function on Controller")
end

return c_UMG_CharacterTutorial_SkillsList_Base
