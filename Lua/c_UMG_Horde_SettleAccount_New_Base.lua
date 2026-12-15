local c_UMG_Horde_SettleAccount_New_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Horde_SettleAccount_New_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Common_BattleResults_ClaimPrompt_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_BattleResults_ClaimPrompt_SPTxt_TitleItem_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ButtonExit_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_RecordTitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_RecordNum_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RedDot_New_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_BattleResults_Title_Victory_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_BattleResults_Title_Victory_VX_Text_Title_Gow_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RedDot_New_Txt_New_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_Horde_SettleAccount_New_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Horde_SettleAccount_New_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Horde_SettleAccount_New_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Horde_SettleAccount_New_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Horde_SettleAccount_New_Base:OnShow Please override this function on Controller")
end

function c_UMG_Horde_SettleAccount_New_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Horde_SettleAccount_New_Base:OnHidden Please override this function on Controller")
end

function c_UMG_Horde_SettleAccount_New_Base:BindEvent_ButtonExit_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Horde_SettleAccount_New_Base:BindEvent_ButtonExit_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_Horde_SettleAccount_New_Base:BindEvent_ButtonReChallenge_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Horde_SettleAccount_New_Base:BindEvent_ButtonReChallenge_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_Horde_SettleAccount_New_Base
