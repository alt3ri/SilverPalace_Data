local c_UMG_Lisa_StatusBar_Base_V2 = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Lisa_StatusBar_Base_V2:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    ProgressBar_A01_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    ProgressBar_A02_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    ProgressBar1_B01_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    ProgressBar2_B01_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    ProgressBar1_B02_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    ProgressBar2_B02_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    ProgressBar1_B03_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    ProgressBar2_B03_Percent = _SP.CommonDefine.WidgetLuaBindingType.float
  }
  _SP.Logger.LogWarn("c_UMG_Lisa_StatusBar_Base_V2:OnInitialize Please override this function on Controller")
end

function c_UMG_Lisa_StatusBar_Base_V2:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Lisa_StatusBar_Base_V2:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Lisa_StatusBar_Base_V2:OnShow()
  _SP.Logger.LogWarn("c_UMG_Lisa_StatusBar_Base_V2:OnShow Please override this function on Controller")
end

function c_UMG_Lisa_StatusBar_Base_V2:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Lisa_StatusBar_Base_V2:OnHidden Please override this function on Controller")
end

return c_UMG_Lisa_StatusBar_Base_V2
