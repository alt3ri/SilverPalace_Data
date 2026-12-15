local c_UMG_Scenario_Summary_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Scenario_Summary_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    TextSummaryTitle = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextSummaryContent = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Skip_New_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Continue_New_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_Scenario_Summary_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Scenario_Summary_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Scenario_Summary_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Scenario_Summary_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Scenario_Summary_Base:OnShow Please override this function on Controller")
end

function c_UMG_Scenario_Summary_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Scenario_Summary_Base:OnHidden Please override this function on Controller")
end

function c_UMG_Scenario_Summary_Base:BindEvent_Btn_Continue_New_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Scenario_Summary_Base:BindEvent_Btn_Continue_New_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_Scenario_Summary_Base:BindEvent_Btn_Skip_New_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Scenario_Summary_Base:BindEvent_Btn_Skip_New_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_Scenario_Summary_Base
