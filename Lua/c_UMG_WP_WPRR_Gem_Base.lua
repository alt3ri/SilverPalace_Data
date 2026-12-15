local c_UMG_WP_WPRR_Gem_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_WP_WPRR_Gem_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Tips_WidgetSwitcher_Icon_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Text_Continue_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Continue_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Tips_Text_Tip_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Continue_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_WP_WPRR_Gem_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_WP_WPRR_Gem_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_WP_WPRR_Gem_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_WP_WPRR_Gem_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_WP_WPRR_Gem_Base:OnShow Please override this function on Controller")
end

function c_UMG_WP_WPRR_Gem_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_WP_WPRR_Gem_Base:OnHidden Please override this function on Controller")
end

function c_UMG_WP_WPRR_Gem_Base:BindEvent_Btn_Continue_OnClicked()
  _SP.Logger.LogWarn("c_UMG_WP_WPRR_Gem_Base:BindEvent_Btn_Continue_OnClicked Please override this function on Controller")
end

return c_UMG_WP_WPRR_Gem_Base
