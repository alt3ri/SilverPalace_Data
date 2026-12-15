local c_UMG_Popup_CountSelect_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Popup_CountSelect_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Sweep_Count_Text_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_ChangeQuantity_ProgressBar_ChangeCount_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Common_ChangeQuantity_TextBlock_MaxNum_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Function_Tip_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Function_Tip_Text_Limit_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Top_Decision_TextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextBlock_Content_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_2_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Popup_Bottom_Button_Btn_2_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_1_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Popup_Bottom_Button_Btn_1_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_ChangeQuantity_TextNum1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_Popup_CountSelect_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Popup_CountSelect_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Popup_CountSelect_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Popup_CountSelect_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Popup_CountSelect_Base:OnShow Please override this function on Controller")
end

function c_UMG_Popup_CountSelect_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Popup_CountSelect_Base:OnHidden Please override this function on Controller")
end

function c_UMG_Popup_CountSelect_Base:BindEvent_UMG_Popup_Top_Decision_UMG_Common_Btn_CloseGroup_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Popup_CountSelect_Base:BindEvent_UMG_Popup_Top_Decision_UMG_Common_Btn_CloseGroup_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_Popup_CountSelect_Base:BindEvent_UMG_Common_ChangeQuantity_Button_Reduce_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Popup_CountSelect_Base:BindEvent_UMG_Common_ChangeQuantity_Button_Reduce_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_Popup_CountSelect_Base:BindEvent_UMG_Common_ChangeQuantity_Slider_ChangeCount_OnValueChanged()
  _SP.Logger.LogWarn("c_UMG_Popup_CountSelect_Base:BindEvent_UMG_Common_ChangeQuantity_Slider_ChangeCount_OnValueChanged Please override this function on Controller")
end

function c_UMG_Popup_CountSelect_Base:BindEvent_UMG_Common_ChangeQuantity_Button_Add_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Popup_CountSelect_Base:BindEvent_UMG_Common_ChangeQuantity_Button_Add_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_Popup_CountSelect_Base:BindEvent_UMG_Common_ChangeQuantity_Button_Max_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Popup_CountSelect_Base:BindEvent_UMG_Common_ChangeQuantity_Button_Max_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_Popup_CountSelect_Base:BindEvent_UMG_Popup_Bottom_Button_Btn_3_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Popup_CountSelect_Base:BindEvent_UMG_Popup_Bottom_Button_Btn_3_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_Popup_CountSelect_Base:BindEvent_UMG_Popup_Bottom_Button_Btn_2_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Popup_CountSelect_Base:BindEvent_UMG_Popup_Bottom_Button_Btn_2_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_Popup_CountSelect_Base:BindEvent_UMG_Popup_Bottom_Button_Btn_1_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Popup_CountSelect_Base:BindEvent_UMG_Popup_Bottom_Button_Btn_1_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_Popup_CountSelect_Base
