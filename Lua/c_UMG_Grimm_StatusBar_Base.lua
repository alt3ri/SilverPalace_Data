local c_UMG_Grimm_StatusBar_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Grimm_StatusBar_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Img_Warining_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Grimm_EnergyBar_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Energy_RecoveryBar_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    Energy_RecoveryBar_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ShortcutKey_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    NS_UIFX_Buff_Glow_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_Grimm_StatusBar_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Grimm_StatusBar_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Grimm_StatusBar_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Grimm_StatusBar_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Grimm_StatusBar_Base:OnShow Please override this function on Controller")
end

function c_UMG_Grimm_StatusBar_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Grimm_StatusBar_Base:OnHidden Please override this function on Controller")
end

return c_UMG_Grimm_StatusBar_Base
