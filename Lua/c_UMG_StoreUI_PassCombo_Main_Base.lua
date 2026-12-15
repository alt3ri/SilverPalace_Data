local c_UMG_StoreUI_PassCombo_Main_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_StoreUI_PassCombo_Main_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_NormalTitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_ResidualTime_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Time_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Describe_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Content_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Get_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Get_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Condition_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Condition_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Get_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Input_Prompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_StoreUI_PassCombo_Main_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_StoreUI_PassCombo_Main_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_StoreUI_PassCombo_Main_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_StoreUI_PassCombo_Main_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_StoreUI_PassCombo_Main_Base:OnShow Please override this function on Controller")
end

function c_UMG_StoreUI_PassCombo_Main_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_StoreUI_PassCombo_Main_Base:OnHidden Please override this function on Controller")
end

function c_UMG_StoreUI_PassCombo_Main_Base:BindEvent_Btn_Get_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_StoreUI_PassCombo_Main_Base:BindEvent_Btn_Get_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_StoreUI_PassCombo_Main_Base:BindEvent_UniFallView_Single_BP_OnEntryInitialized()
  _SP.Logger.LogWarn("c_UMG_StoreUI_PassCombo_Main_Base:BindEvent_UniFallView_Single_BP_OnEntryInitialized Please override this function on Controller")
end

function c_UMG_StoreUI_PassCombo_Main_Base:BindEvent_UniFallView_Single_BP_OnEntryReleased()
  _SP.Logger.LogWarn("c_UMG_StoreUI_PassCombo_Main_Base:BindEvent_UniFallView_Single_BP_OnEntryReleased Please override this function on Controller")
end

function c_UMG_StoreUI_PassCombo_Main_Base:BindEvent_Btn_ClickBattlePass_OnClicked()
  _SP.Logger.LogWarn("c_UMG_StoreUI_PassCombo_Main_Base:BindEvent_Btn_ClickBattlePass_OnClicked Please override this function on Controller")
end

function c_UMG_StoreUI_PassCombo_Main_Base:BindEvent_Btn_ClickMonthCard_OnClicked()
  _SP.Logger.LogWarn("c_UMG_StoreUI_PassCombo_Main_Base:BindEvent_Btn_ClickMonthCard_OnClicked Please override this function on Controller")
end

return c_UMG_StoreUI_PassCombo_Main_Base
