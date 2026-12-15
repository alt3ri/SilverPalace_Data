local c_UMG_RealtySystem_InteriorEstate_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_RealtySystem_InteriorEstate_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    WidgetSwitcher_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Text_Name_NP_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Name_Purchased_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Focus_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Name_Purchased_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Activate_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_SkillNum_Purchase_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Activate_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_SkillNum_Purchase_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_RealtySystem_InteriorEstate_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_RealtySystem_InteriorEstate_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_InteriorEstate_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_RealtySystem_InteriorEstate_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_InteriorEstate_Base:OnShow Please override this function on Controller")
end

function c_UMG_RealtySystem_InteriorEstate_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_InteriorEstate_Base:OnHidden Please override this function on Controller")
end

function c_UMG_RealtySystem_InteriorEstate_Base:BindEvent_Btn_Click_OnClicked()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_InteriorEstate_Base:BindEvent_Btn_Click_OnClicked Please override this function on Controller")
end

return c_UMG_RealtySystem_InteriorEstate_Base
