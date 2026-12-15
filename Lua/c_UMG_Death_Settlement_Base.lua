local c_UMG_Death_Settlement_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Death_Settlement_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    SettlementTitleText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    VX_SettlementTitleText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextFailedTipsTitle_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextFailedTips_Text_1 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextFailedTips_Text_2 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextFailedTips_Text_3 = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Panel_FailedTips_Visibility_3 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Panel_FailedTips_Visibility_2 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Panel_FailedTips_Visibility_1 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Exit_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Retry_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Exit_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Retry_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_Death_Settlement_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Death_Settlement_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Death_Settlement_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Death_Settlement_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Death_Settlement_Base:OnShow Please override this function on Controller")
end

function c_UMG_Death_Settlement_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Death_Settlement_Base:OnHidden Please override this function on Controller")
end

function c_UMG_Death_Settlement_Base:BindEvent_Btn_Exit_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Death_Settlement_Base:BindEvent_Btn_Exit_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_Death_Settlement_Base:BindEvent_Btn_Retry_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Death_Settlement_Base:BindEvent_Btn_Retry_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_Death_Settlement_Base
