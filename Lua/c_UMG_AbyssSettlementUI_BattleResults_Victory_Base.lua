local c_UMG_AbyssSettlementUI_BattleResults_Victory_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_AbyssSettlementUI_BattleResults_Victory_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Btn_Leave_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Continue_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Retry_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Retry_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Continue_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Leave_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Continue_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    StarRequirement_1_Txt_Requirement_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    StarRequirement_2_Txt_Requirement_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    StarRequirement_3_Txt_Requirement_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Overlay_Start_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_BattleResults_Title_Victory_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_BattleResults_Title_Victory_VX_Text_Title_Gow_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_AbyssSettlementUI_BattleResults_Victory_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_AbyssSettlementUI_BattleResults_Victory_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_AbyssSettlementUI_BattleResults_Victory_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_AbyssSettlementUI_BattleResults_Victory_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_AbyssSettlementUI_BattleResults_Victory_Base:OnShow Please override this function on Controller")
end

function c_UMG_AbyssSettlementUI_BattleResults_Victory_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_AbyssSettlementUI_BattleResults_Victory_Base:OnHidden Please override this function on Controller")
end

function c_UMG_AbyssSettlementUI_BattleResults_Victory_Base:BindEvent_Btn_Leave_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_AbyssSettlementUI_BattleResults_Victory_Base:BindEvent_Btn_Leave_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_AbyssSettlementUI_BattleResults_Victory_Base:BindEvent_Btn_Retry_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_AbyssSettlementUI_BattleResults_Victory_Base:BindEvent_Btn_Retry_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_AbyssSettlementUI_BattleResults_Victory_Base:BindEvent_Btn_Continue_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_AbyssSettlementUI_BattleResults_Victory_Base:BindEvent_Btn_Continue_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_AbyssSettlementUI_BattleResults_Victory_Base
