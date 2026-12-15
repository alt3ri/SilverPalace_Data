local c_UMG_Cynthia_StatusBar_V2_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Cynthia_StatusBar_V2_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    HorizontalBox_AddEffect_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Fx_Highlight_01_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_Cynthia_StatusBar_V2_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Cynthia_StatusBar_V2_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Cynthia_StatusBar_V2_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Cynthia_StatusBar_V2_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Cynthia_StatusBar_V2_Base:OnShow Please override this function on Controller")
end

function c_UMG_Cynthia_StatusBar_V2_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Cynthia_StatusBar_V2_Base:OnHidden Please override this function on Controller")
end

return c_UMG_Cynthia_StatusBar_V2_Base
