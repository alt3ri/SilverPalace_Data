local c_UMG_Scenario_Review_Item_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Scenario_Review_Item_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Deailt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Switcher_Bg_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Ol_Icon_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Switch_Icon_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Text_Deailt_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Option_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Name_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Option_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Play_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_Scenario_Review_Item_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Scenario_Review_Item_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Scenario_Review_Item_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Scenario_Review_Item_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Scenario_Review_Item_Base:OnShow Please override this function on Controller")
end

function c_UMG_Scenario_Review_Item_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Scenario_Review_Item_Base:OnHidden Please override this function on Controller")
end

function c_UMG_Scenario_Review_Item_Base:BindEvent_Btn_Play_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Scenario_Review_Item_Base:BindEvent_Btn_Play_OnClicked Please override this function on Controller")
end

return c_UMG_Scenario_Review_Item_Base
