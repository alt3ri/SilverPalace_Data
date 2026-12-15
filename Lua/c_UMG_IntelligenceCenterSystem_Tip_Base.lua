local c_UMG_IntelligenceCenterSystem_Tip_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_IntelligenceCenterSystem_Tip_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Tip_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    WidgetSwitcher_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32
  }
  _SP.Logger.LogWarn("c_UMG_IntelligenceCenterSystem_Tip_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_IntelligenceCenterSystem_Tip_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_IntelligenceCenterSystem_Tip_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_IntelligenceCenterSystem_Tip_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_IntelligenceCenterSystem_Tip_Base:OnShow Please override this function on Controller")
end

function c_UMG_IntelligenceCenterSystem_Tip_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_IntelligenceCenterSystem_Tip_Base:OnHidden Please override this function on Controller")
end

return c_UMG_IntelligenceCenterSystem_Tip_Base
