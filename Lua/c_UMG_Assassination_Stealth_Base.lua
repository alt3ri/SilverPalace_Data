local c_UMG_Assassination_Stealth_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Assassination_Stealth_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    HandleKey_Execute_PC_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    HandleKey_Execute_PC_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Panel_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_Assassination_Stealth_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Assassination_Stealth_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Assassination_Stealth_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Assassination_Stealth_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Assassination_Stealth_Base:OnShow Please override this function on Controller")
end

function c_UMG_Assassination_Stealth_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Assassination_Stealth_Base:OnHidden Please override this function on Controller")
end

return c_UMG_Assassination_Stealth_Base
