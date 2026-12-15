local c_UMG_Rosy_StatusBar_New_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Rosy_StatusBar_New_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    ProgressBar_Rosy_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    CanvasPanel_Ultimate_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Fx_ProgressBar_Rosy_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    Bullet_Bar_HighLight_Percent = _SP.CommonDefine.WidgetLuaBindingType.float
  }
  _SP.Logger.LogWarn("c_UMG_Rosy_StatusBar_New_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Rosy_StatusBar_New_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Rosy_StatusBar_New_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Rosy_StatusBar_New_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Rosy_StatusBar_New_Base:OnShow Please override this function on Controller")
end

function c_UMG_Rosy_StatusBar_New_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Rosy_StatusBar_New_Base:OnHidden Please override this function on Controller")
end

return c_UMG_Rosy_StatusBar_New_Base
