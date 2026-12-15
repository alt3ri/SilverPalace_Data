local c_UMG_CharacterTalent_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_CharacterTalent_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {}
  _SP.Logger.LogWarn("c_UMG_CharacterTalent_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_CharacterTalent_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_CharacterTalent_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_CharacterTalent_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_CharacterTalent_Base:OnShow Please override this function on Controller")
end

function c_UMG_CharacterTalent_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_CharacterTalent_Base:OnHidden Please override this function on Controller")
end

function c_UMG_CharacterTalent_Base:BindEvent_Button_IntoUpgradeUI_OnClicked()
  _SP.Logger.LogWarn("c_UMG_CharacterTalent_Base:BindEvent_Button_IntoUpgradeUI_OnClicked Please override this function on Controller")
end

return c_UMG_CharacterTalent_Base
