local c_UMG_IntelCenter_Settlement_Btn_Common_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_IntelCenter_Settlement_Btn_Common_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Root_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Dark_1_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Dark_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Dark_1_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Dark_2_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Dark_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Dark_2_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    VB_Btn_Currency_Light_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CurrencyCost_Text_Cost_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CurrencyCost_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Currency_Light_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Currency_Light_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Currency_Light_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_IntelCenter_Settlement_Btn_Common_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_IntelCenter_Settlement_Btn_Common_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_IntelCenter_Settlement_Btn_Common_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_IntelCenter_Settlement_Btn_Common_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_IntelCenter_Settlement_Btn_Common_Base:OnShow Please override this function on Controller")
end

function c_UMG_IntelCenter_Settlement_Btn_Common_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_IntelCenter_Settlement_Btn_Common_Base:OnHidden Please override this function on Controller")
end

function c_UMG_IntelCenter_Settlement_Btn_Common_Base:BindEvent_Btn_Dark_1_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_IntelCenter_Settlement_Btn_Common_Base:BindEvent_Btn_Dark_1_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_IntelCenter_Settlement_Btn_Common_Base:BindEvent_CurrencyCost_Text_Cost_OnHyperLinkClicked()
  _SP.Logger.LogWarn("c_UMG_IntelCenter_Settlement_Btn_Common_Base:BindEvent_CurrencyCost_Text_Cost_OnHyperLinkClicked Please override this function on Controller")
end

function c_UMG_IntelCenter_Settlement_Btn_Common_Base:BindEvent_Btn_Dark_2_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_IntelCenter_Settlement_Btn_Common_Base:BindEvent_Btn_Dark_2_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_IntelCenter_Settlement_Btn_Common_Base:BindEvent_Btn_Currency_Light_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_IntelCenter_Settlement_Btn_Common_Base:BindEvent_Btn_Currency_Light_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_IntelCenter_Settlement_Btn_Common_Base
