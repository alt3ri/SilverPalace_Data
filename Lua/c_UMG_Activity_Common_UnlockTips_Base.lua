local c_UMG_Activity_Common_UnlockTips_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Activity_Common_UnlockTips_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Switch_BG_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Switch_Btn_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    RHSPtxt_Content_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_Activity_Common_UnlockTips_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Activity_Common_UnlockTips_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Activity_Common_UnlockTips_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Activity_Common_UnlockTips_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Activity_Common_UnlockTips_Base:OnShow Please override this function on Controller")
end

function c_UMG_Activity_Common_UnlockTips_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Activity_Common_UnlockTips_Base:OnHidden Please override this function on Controller")
end

return c_UMG_Activity_Common_UnlockTips_Base
