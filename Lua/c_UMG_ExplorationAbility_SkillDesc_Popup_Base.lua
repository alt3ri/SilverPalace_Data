local c_UMG_ExplorationAbility_SkillDesc_Popup_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_ExplorationAbility_SkillDesc_Popup_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Img_Icon_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    Img_Icon_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Description_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Tips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_ExplorationAbility_SkillDesc_Popup_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_ExplorationAbility_SkillDesc_Popup_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_ExplorationAbility_SkillDesc_Popup_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_ExplorationAbility_SkillDesc_Popup_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_ExplorationAbility_SkillDesc_Popup_Base:OnShow Please override this function on Controller")
end

function c_UMG_ExplorationAbility_SkillDesc_Popup_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_ExplorationAbility_SkillDesc_Popup_Base:OnHidden Please override this function on Controller")
end

function c_UMG_ExplorationAbility_SkillDesc_Popup_Base:BindEvent_Btn_Close_OnClicked()
  _SP.Logger.LogWarn("c_UMG_ExplorationAbility_SkillDesc_Popup_Base:BindEvent_Btn_Close_OnClicked Please override this function on Controller")
end

return c_UMG_ExplorationAbility_SkillDesc_Popup_Base
