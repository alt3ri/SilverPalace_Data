local c_UMG_RealtySystem_NearbyEstate_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_RealtySystem_NearbyEstate_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    WidgetSwitcher_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Text_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    List_NotPurchased_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_RealtySystem_NearbyEstate_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_RealtySystem_NearbyEstate_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_NearbyEstate_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_RealtySystem_NearbyEstate_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_NearbyEstate_Base:OnShow Please override this function on Controller")
end

function c_UMG_RealtySystem_NearbyEstate_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_NearbyEstate_Base:OnHidden Please override this function on Controller")
end

function c_UMG_RealtySystem_NearbyEstate_Base:BindEvent_Btn_Click_OnClicked()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_NearbyEstate_Base:BindEvent_Btn_Click_OnClicked Please override this function on Controller")
end

function c_UMG_RealtySystem_NearbyEstate_Base:BindEvent_Btn_Click_OnHovered()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_NearbyEstate_Base:BindEvent_Btn_Click_OnHovered Please override this function on Controller")
end

function c_UMG_RealtySystem_NearbyEstate_Base:BindEvent_Btn_Click_OnUnhovered()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_NearbyEstate_Base:BindEvent_Btn_Click_OnUnhovered Please override this function on Controller")
end

return c_UMG_RealtySystem_NearbyEstate_Base
