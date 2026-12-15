local c_UMG_Common_Popup_ItemExchange_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Common_Popup_ItemExchange_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Popup_Top_TextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextBlock_Item01_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextBlock_Item02_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ChangeQuantity_Num_Text_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_2_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_2_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_1_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_1_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_Common_Popup_ItemExchange_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Common_Popup_ItemExchange_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Common_Popup_ItemExchange_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Common_Popup_ItemExchange_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Common_Popup_ItemExchange_Base:OnShow Please override this function on Controller")
end

function c_UMG_Common_Popup_ItemExchange_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Common_Popup_ItemExchange_Base:OnHidden Please override this function on Controller")
end

function c_UMG_Common_Popup_ItemExchange_Base:BindEvent_UMG_Common_Frame_Popup_Btn_Close_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Common_Popup_ItemExchange_Base:BindEvent_UMG_Common_Frame_Popup_Btn_Close_OnClicked Please override this function on Controller")
end

function c_UMG_Common_Popup_ItemExchange_Base:BindEvent_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Common_Popup_ItemExchange_Base:BindEvent_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_Common_Popup_ItemExchange_Base:BindEvent_UMG_Popup_Bottom_Button_Btn_3_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Common_Popup_ItemExchange_Base:BindEvent_UMG_Popup_Bottom_Button_Btn_3_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_Common_Popup_ItemExchange_Base:BindEvent_UMG_Popup_Bottom_Button_Btn_2_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Common_Popup_ItemExchange_Base:BindEvent_UMG_Popup_Bottom_Button_Btn_2_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_Common_Popup_ItemExchange_Base:BindEvent_UMG_Popup_Bottom_Button_Btn_1_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Common_Popup_ItemExchange_Base:BindEvent_UMG_Popup_Bottom_Button_Btn_1_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_Common_Popup_ItemExchange_Base
