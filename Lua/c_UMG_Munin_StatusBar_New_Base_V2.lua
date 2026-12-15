local c_UMG_Munin_StatusBar_New_Base_V2 = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Munin_StatusBar_New_Base_V2:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    HorizontalBox_Effect_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_Munin_StatusBar_New_Base_V2:OnInitialize Please override this function on Controller")
end

function c_UMG_Munin_StatusBar_New_Base_V2:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Munin_StatusBar_New_Base_V2:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Munin_StatusBar_New_Base_V2:OnShow()
  _SP.Logger.LogWarn("c_UMG_Munin_StatusBar_New_Base_V2:OnShow Please override this function on Controller")
end

function c_UMG_Munin_StatusBar_New_Base_V2:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Munin_StatusBar_New_Base_V2:OnHidden Please override this function on Controller")
end

return c_UMG_Munin_StatusBar_New_Base_V2
