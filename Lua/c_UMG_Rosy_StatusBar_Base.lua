local c_UMG_Rosy_StatusBar_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Rosy_StatusBar_Base:OnInitialize()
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
  _SP.Logger.LogWarn("c_UMG_Rosy_StatusBar_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Rosy_StatusBar_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Rosy_StatusBar_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Rosy_StatusBar_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Rosy_StatusBar_Base:OnShow Please override this function on Controller")
end

function c_UMG_Rosy_StatusBar_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Rosy_StatusBar_Base:OnHidden Please override this function on Controller")
end

return c_UMG_Rosy_StatusBar_Base
