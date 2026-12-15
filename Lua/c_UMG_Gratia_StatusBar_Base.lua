local c_UMG_Gratia_StatusBar_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Gratia_StatusBar_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Fx_Img_HighLight_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ProgressBar_Add_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    Energy_Bar_Percent = _SP.CommonDefine.WidgetLuaBindingType.float
  }
  _SP.Logger.LogWarn("c_UMG_Gratia_StatusBar_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Gratia_StatusBar_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Gratia_StatusBar_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Gratia_StatusBar_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Gratia_StatusBar_Base:OnShow Please override this function on Controller")
end

function c_UMG_Gratia_StatusBar_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Gratia_StatusBar_Base:OnHidden Please override this function on Controller")
end

return c_UMG_Gratia_StatusBar_Base
