local c_UMG_WP_WPRT_UsefulPanel_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_WP_WPRT_UsefulPanel_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    StaticText_Title = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Panel_Vis_CloseTip = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Panel_Vis_CloseBtn = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SwitcherIndex_PanelIcon = _SP.CommonDefine.WidgetLuaBindingType.int32,
    StaticText_Tip = _SP.CommonDefine.WidgetLuaBindingType.FText,
    WidgetSwitcher_IconType_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_WP_WPRT_UsefulPanel_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_WP_WPRT_UsefulPanel_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_WP_WPRT_UsefulPanel_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_WP_WPRT_UsefulPanel_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_WP_WPRT_UsefulPanel_Base:OnShow Please override this function on Controller")
end

function c_UMG_WP_WPRT_UsefulPanel_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_WP_WPRT_UsefulPanel_Base:OnHidden Please override this function on Controller")
end

function c_UMG_WP_WPRT_UsefulPanel_Base:BindEvent_Btn_Close_OnClicked()
  _SP.Logger.LogWarn("c_UMG_WP_WPRT_UsefulPanel_Base:BindEvent_Btn_Close_OnClicked Please override this function on Controller")
end

return c_UMG_WP_WPRT_UsefulPanel_Base
