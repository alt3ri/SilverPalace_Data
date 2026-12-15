local c_UMG_IntelCenter_InterruptSettlement_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_IntelCenter_InterruptSettlement_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    SPNamedSlot_InGameInfo_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Dark_1_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Dark_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Dark_2_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Dark_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Currency_Light_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Currency_Light_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Currency_Light_SizeBox_Currency_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Currency_Light_Text_Currency_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ClosePrompt_UMG_InputPrompt_Text_Text_InputPrompt_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    RewardSettlement_ClaimPrompt_Settlement_SPTxt_TitleItem_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CliamReward_Refresh_ClaimPrompt_Refresh_SPTxt_TitleItem_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ClosePrompt_Text_Close_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_IntelCenter_InterruptSettlement_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_IntelCenter_InterruptSettlement_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_IntelCenter_InterruptSettlement_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_IntelCenter_InterruptSettlement_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_IntelCenter_InterruptSettlement_Base:OnShow Please override this function on Controller")
end

function c_UMG_IntelCenter_InterruptSettlement_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_IntelCenter_InterruptSettlement_Base:OnHidden Please override this function on Controller")
end

function c_UMG_IntelCenter_InterruptSettlement_Base:BindEvent_Btn_Dark_1_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_IntelCenter_InterruptSettlement_Base:BindEvent_Btn_Dark_1_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_IntelCenter_InterruptSettlement_Base:BindEvent_Btn_Dark_2_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_IntelCenter_InterruptSettlement_Base:BindEvent_Btn_Dark_2_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_IntelCenter_InterruptSettlement_Base:BindEvent_Btn_Currency_Light_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_IntelCenter_InterruptSettlement_Base:BindEvent_Btn_Currency_Light_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_IntelCenter_InterruptSettlement_Base:BindEvent_Btn_Close_OnClicked()
  _SP.Logger.LogWarn("c_UMG_IntelCenter_InterruptSettlement_Base:BindEvent_Btn_Close_OnClicked Please override this function on Controller")
end

return c_UMG_IntelCenter_InterruptSettlement_Base
