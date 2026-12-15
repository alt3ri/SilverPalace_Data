local c_UMG_RealtySystem_IntelEstate_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_RealtySystem_IntelEstate_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    WidgetSwitcher_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Text_Progress_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Name_NP_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Name_Purchased_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    List_NotPurchased_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_RealtySystem_IntelEstate_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_RealtySystem_IntelEstate_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_IntelEstate_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_RealtySystem_IntelEstate_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_IntelEstate_Base:OnShow Please override this function on Controller")
end

function c_UMG_RealtySystem_IntelEstate_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_IntelEstate_Base:OnHidden Please override this function on Controller")
end

function c_UMG_RealtySystem_IntelEstate_Base:BindEvent_Btn_Click_OnClicked()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_IntelEstate_Base:BindEvent_Btn_Click_OnClicked Please override this function on Controller")
end

return c_UMG_RealtySystem_IntelEstate_Base
