local c_UMG_MiddleUpPop_ClusterNightmare_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_MiddleUpPop_ClusterNightmare_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_ClusterNightmare_TItle_Text_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_ClusterNightmare_TItle_Text_Name_Tips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_MiddleUpPop_ClusterNightmare_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_MiddleUpPop_ClusterNightmare_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_MiddleUpPop_ClusterNightmare_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_MiddleUpPop_ClusterNightmare_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_MiddleUpPop_ClusterNightmare_Base:OnShow Please override this function on Controller")
end

function c_UMG_MiddleUpPop_ClusterNightmare_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_MiddleUpPop_ClusterNightmare_Base:OnHidden Please override this function on Controller")
end

return c_UMG_MiddleUpPop_ClusterNightmare_Base
