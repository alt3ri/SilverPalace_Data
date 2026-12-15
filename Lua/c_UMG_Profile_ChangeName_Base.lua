local c_UMG_Profile_ChangeName_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Profile_ChangeName_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Popup_Bottom_Button_Btn_1_Btn_ClickArea_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Popup_Bottom_Button_Btn_1_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_1_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Popup_Bottom_Button_Btn_2_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Time_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Tips_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Tips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    EditableText_Text_Number_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Top_Decision_TextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_TipsTime_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    HorizontalBox_Time_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Popup_Bottom_Button_Btn_1_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    EditableText_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_2_Btn_ClickArea_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Popup_Bottom_Button_Btn_2_Hover_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Popup_Bottom_Button_Btn_2_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Popup_Bottom_Button_Btn_1_Hover_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_Profile_ChangeName_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Profile_ChangeName_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Profile_ChangeName_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Profile_ChangeName_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Profile_ChangeName_Base:OnShow Please override this function on Controller")
end

function c_UMG_Profile_ChangeName_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Profile_ChangeName_Base:OnHidden Please override this function on Controller")
end

function c_UMG_Profile_ChangeName_Base:BindEvent_UMG_Popup_Bottom_Button_Btn_1_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Profile_ChangeName_Base:BindEvent_UMG_Popup_Bottom_Button_Btn_1_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_Profile_ChangeName_Base:BindEvent_UMG_Popup_Bottom_Button_Btn_2_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Profile_ChangeName_Base:BindEvent_UMG_Popup_Bottom_Button_Btn_2_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_Profile_ChangeName_Base:BindEvent_UMG_Popup_Bottom_Button_Btn_3_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Profile_ChangeName_Base:BindEvent_UMG_Popup_Bottom_Button_Btn_3_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_Profile_ChangeName_Base
