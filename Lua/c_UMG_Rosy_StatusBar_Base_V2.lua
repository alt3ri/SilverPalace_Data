local c_UMG_Rosy_StatusBar_Base_V2 = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Rosy_StatusBar_Base_V2:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    PetalsBarVal = _SP.CommonDefine.WidgetLuaBindingType.float,
    PetalsBarVal_HighLight = _SP.CommonDefine.WidgetLuaBindingType.float,
    EnergyBarKeyTipsVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Key_StrafeSkill = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ThornsBarVal = _SP.CommonDefine.WidgetLuaBindingType.float,
    PetalsBarVal_Recovery = _SP.CommonDefine.WidgetLuaBindingType.float,
    HandleKey_Btn_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Overlay_Left_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_Rosy_StatusBar_Base_V2:OnInitialize Please override this function on Controller")
end

function c_UMG_Rosy_StatusBar_Base_V2:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Rosy_StatusBar_Base_V2:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Rosy_StatusBar_Base_V2:OnShow()
  _SP.Logger.LogWarn("c_UMG_Rosy_StatusBar_Base_V2:OnShow Please override this function on Controller")
end

function c_UMG_Rosy_StatusBar_Base_V2:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Rosy_StatusBar_Base_V2:OnHidden Please override this function on Controller")
end

return c_UMG_Rosy_StatusBar_Base_V2
