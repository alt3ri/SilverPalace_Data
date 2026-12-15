local c_UMG_BigMonthCard_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_BigMonthCard_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Btn_Reward_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Reward_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Reward_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Buy_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Buy_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Buy_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Time_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Tab_Character_Mobile_UMG_Common_Btn_CircleL_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Time_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_WBP_Common_Title_Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Tab_Character_Mobile_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_BigMonthCard_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_BigMonthCard_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_BigMonthCard_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_BigMonthCard_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_BigMonthCard_Base:OnShow Please override this function on Controller")
end

function c_UMG_BigMonthCard_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_BigMonthCard_Base:OnHidden Please override this function on Controller")
end

function c_UMG_BigMonthCard_Base:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_BigMonthCard_Base:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_BigMonthCard_Base:BindEvent_Btn_Reward_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_BigMonthCard_Base:BindEvent_Btn_Reward_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_BigMonthCard_Base:BindEvent_Btn_Buy_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_BigMonthCard_Base:BindEvent_Btn_Buy_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_BigMonthCard_Base
