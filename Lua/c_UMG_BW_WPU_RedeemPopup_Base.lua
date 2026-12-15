local c_UMG_BW_WPU_RedeemPopup_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_BW_WPU_RedeemPopup_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Description = _SP.CommonDefine.WidgetLuaBindingType.FText,
    GetTips = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Top_TextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Light_2_Text_Currency_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Light_2_SizeBox_Currency_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Light_2_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Light_2_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Light_1_Text_Currency_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Light_1_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Light_1_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Dark_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Dark_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Dark_SizeBox_Currency_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Light_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Function_Tip_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Function_Tip_Text_Limit_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_BW_WPU_RedeemPopup_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_BW_WPU_RedeemPopup_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_BW_WPU_RedeemPopup_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_BW_WPU_RedeemPopup_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_BW_WPU_RedeemPopup_Base:OnShow Please override this function on Controller")
end

function c_UMG_BW_WPU_RedeemPopup_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_BW_WPU_RedeemPopup_Base:OnHidden Please override this function on Controller")
end

function c_UMG_BW_WPU_RedeemPopup_Base:BindEvent_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_BW_WPU_RedeemPopup_Base:BindEvent_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_BW_WPU_RedeemPopup_Base:BindEvent_Btn_Light_2_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_BW_WPU_RedeemPopup_Base:BindEvent_Btn_Light_2_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_BW_WPU_RedeemPopup_Base:BindEvent_Btn_Light_1_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_BW_WPU_RedeemPopup_Base:BindEvent_Btn_Light_1_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_BW_WPU_RedeemPopup_Base:BindEvent_Btn_Dark_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_BW_WPU_RedeemPopup_Base:BindEvent_Btn_Dark_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_BW_WPU_RedeemPopup_Base
