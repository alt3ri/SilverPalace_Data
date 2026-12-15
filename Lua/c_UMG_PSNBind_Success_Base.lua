local c_UMG_PSNBind_Success_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_PSNBind_Success_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    TextBlock_BindSuccessTitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextBlock_BindSuccessText_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextBlock_BindPlatformText_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextBlock_Close_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_PSNBind_Success_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_PSNBind_Success_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_PSNBind_Success_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_PSNBind_Success_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_PSNBind_Success_Base:OnShow Please override this function on Controller")
end

function c_UMG_PSNBind_Success_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_PSNBind_Success_Base:OnHidden Please override this function on Controller")
end

return c_UMG_PSNBind_Success_Base
