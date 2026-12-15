local c_UMG_WP_WPRT_Bless_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_WP_WPRT_Bless_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Tips_Text_Tip_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Tips_WidgetSwitcher_Icon_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Text_Continue_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_WP_WPRT_Bless_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_WP_WPRT_Bless_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_WP_WPRT_Bless_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_WP_WPRT_Bless_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_WP_WPRT_Bless_Base:OnShow Please override this function on Controller")
end

function c_UMG_WP_WPRT_Bless_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_WP_WPRT_Bless_Base:OnHidden Please override this function on Controller")
end

function c_UMG_WP_WPRT_Bless_Base:BindEvent_Btn_Continue_OnClicked()
  _SP.Logger.LogWarn("c_UMG_WP_WPRT_Bless_Base:BindEvent_Btn_Continue_OnClicked Please override this function on Controller")
end

return c_UMG_WP_WPRT_Bless_Base
