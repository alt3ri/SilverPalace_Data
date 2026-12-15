local c_UMG_MonthCard_ClaimPopup_MallUI_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_MonthCard_ClaimPopup_MallUI_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    RemainingDays = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_1_Text_InputPrompt_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_1_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_Text_InputPrompt_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_ClosePrompt_Text_Close_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_MonthCard_Popup_BG_Panel_TimeLine_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SPRichTextBlock_Tips_Days_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_MonthCard_Popup_BG_Panel_Vx_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Panel_Reward_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Panel_Reward_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_ClosePrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HorizontalBox_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_MonthCard_ClaimPopup_MallUI_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_MonthCard_ClaimPopup_MallUI_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_MonthCard_ClaimPopup_MallUI_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_MonthCard_ClaimPopup_MallUI_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_MonthCard_ClaimPopup_MallUI_Base:OnShow Please override this function on Controller")
end

function c_UMG_MonthCard_ClaimPopup_MallUI_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_MonthCard_ClaimPopup_MallUI_Base:OnHidden Please override this function on Controller")
end

function c_UMG_MonthCard_ClaimPopup_MallUI_Base:BindEvent_UMG_MonthCard_Popup_BG_Button_Click_OnClicked()
  _SP.Logger.LogWarn("c_UMG_MonthCard_ClaimPopup_MallUI_Base:BindEvent_UMG_MonthCard_Popup_BG_Button_Click_OnClicked Please override this function on Controller")
end

return c_UMG_MonthCard_ClaimPopup_MallUI_Base
