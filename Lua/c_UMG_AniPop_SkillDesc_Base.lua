local c_UMG_AniPop_SkillDesc_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_AniPop_SkillDesc_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Left_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Right_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Text_Content_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_AniPop_SkillDesc_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_AniPop_SkillDesc_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_AniPop_SkillDesc_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_AniPop_SkillDesc_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_AniPop_SkillDesc_Base:OnShow Please override this function on Controller")
end

function c_UMG_AniPop_SkillDesc_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_AniPop_SkillDesc_Base:OnHidden Please override this function on Controller")
end

return c_UMG_AniPop_SkillDesc_Base
