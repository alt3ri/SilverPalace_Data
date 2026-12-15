local c_UMG_Skills_StaminaBar_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Skills_StaminaBar_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    ProgressBar_Delay_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    ProgressBar_White_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    ProgressBar_Fill_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    ProgressBar_Fill_FillColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor
  }
  _SP.Logger.LogWarn("c_UMG_Skills_StaminaBar_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Skills_StaminaBar_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Skills_StaminaBar_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Skills_StaminaBar_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Skills_StaminaBar_Base:OnShow Please override this function on Controller")
end

function c_UMG_Skills_StaminaBar_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Skills_StaminaBar_Base:OnHidden Please override this function on Controller")
end

return c_UMG_Skills_StaminaBar_Base
