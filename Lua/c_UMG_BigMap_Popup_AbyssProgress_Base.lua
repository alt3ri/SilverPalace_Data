local c_UMG_BigMap_Popup_AbyssProgress_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_BigMap_Popup_AbyssProgress_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    CurrentProgress_StarNum_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CurrentProgress_StarNum_WidgetSwitcher_Current_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    CurrentProgress_StarNum_Text_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CurrentProgress_Hierarchy_Text_Hierarchy_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CurrentProgress_Hierarchy_WidgetSwitcher_Current_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    CurrentProgress_Hierarchy_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    VerticalBox_0_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_BigMap_Popup_AbyssProgress_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_BigMap_Popup_AbyssProgress_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_BigMap_Popup_AbyssProgress_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_BigMap_Popup_AbyssProgress_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_BigMap_Popup_AbyssProgress_Base:OnShow Please override this function on Controller")
end

function c_UMG_BigMap_Popup_AbyssProgress_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_BigMap_Popup_AbyssProgress_Base:OnHidden Please override this function on Controller")
end

return c_UMG_BigMap_Popup_AbyssProgress_Base
