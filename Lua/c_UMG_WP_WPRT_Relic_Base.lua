local c_UMG_WP_WPRT_Relic_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_WP_WPRT_Relic_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Continue_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Tips_Text_Tip_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_WP_WPRT_Relic_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_WP_WPRT_Relic_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_WP_WPRT_Relic_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_WP_WPRT_Relic_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_WP_WPRT_Relic_Base:OnShow Please override this function on Controller")
end

function c_UMG_WP_WPRT_Relic_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_WP_WPRT_Relic_Base:OnHidden Please override this function on Controller")
end

function c_UMG_WP_WPRT_Relic_Base:BindEvent_Btn_Close_OnClicked()
  _SP.Logger.LogWarn("c_UMG_WP_WPRT_Relic_Base:BindEvent_Btn_Close_OnClicked Please override this function on Controller")
end

return c_UMG_WP_WPRT_Relic_Base
