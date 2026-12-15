local c_UMG_MonthCard_Main_MallUI_V2_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_MonthCard_Main_MallUI_V2_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Store_TitleName = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Store_RuleDesc = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Store_ReceiveDesc = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Store_RemainingDays = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Store_RemainingDaysUnit = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Store_TotalGainsDesc = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Store_LabelSwitIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    SPTextBlock_Price_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Btn_Buy_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Btn_Buy_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    VerticalBox_Claim_Tips_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_ReceiveDesc_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    RemainDays_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_MonthCard_Main_MallUI_V2_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_MonthCard_Main_MallUI_V2_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_MonthCard_Main_MallUI_V2_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_MonthCard_Main_MallUI_V2_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_MonthCard_Main_MallUI_V2_Base:OnShow Please override this function on Controller")
end

function c_UMG_MonthCard_Main_MallUI_V2_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_MonthCard_Main_MallUI_V2_Base:OnHidden Please override this function on Controller")
end

function c_UMG_MonthCard_Main_MallUI_V2_Base:BindEvent_UMG_Common_Btn_Buy_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_MonthCard_Main_MallUI_V2_Base:BindEvent_UMG_Common_Btn_Buy_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_MonthCard_Main_MallUI_V2_Base
