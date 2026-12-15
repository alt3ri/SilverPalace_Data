local c_UMG_Friend_NotePopup_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Friend_NotePopup_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    EditableText_Text_Number_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Tips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Tips_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Popup_Bottom_Button_Btn_3_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Popup_Bottom_Button_Btn_2_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_1_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Top_Decision_TextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    EditableText_Text_Number_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    EditableText_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_2_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_1_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    EditableText_EditableText_Name_HintText = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_Friend_NotePopup_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Friend_NotePopup_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Friend_NotePopup_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Friend_NotePopup_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Friend_NotePopup_Base:OnShow Please override this function on Controller")
end

function c_UMG_Friend_NotePopup_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Friend_NotePopup_Base:OnHidden Please override this function on Controller")
end

function c_UMG_Friend_NotePopup_Base:BindEvent_UMG_Common_Frame_Popup_Btn_Close_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Friend_NotePopup_Base:BindEvent_UMG_Common_Frame_Popup_Btn_Close_OnClicked Please override this function on Controller")
end

function c_UMG_Friend_NotePopup_Base:BindEvent_UMG_Popup_Bottom_Button_Btn_3_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Friend_NotePopup_Base:BindEvent_UMG_Popup_Bottom_Button_Btn_3_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_Friend_NotePopup_Base:BindEvent_UMG_Popup_Bottom_Button_Btn_2_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Friend_NotePopup_Base:BindEvent_UMG_Popup_Bottom_Button_Btn_2_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_Friend_NotePopup_Base:BindEvent_UMG_Popup_Bottom_Button_Btn_1_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Friend_NotePopup_Base:BindEvent_UMG_Popup_Bottom_Button_Btn_1_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_Friend_NotePopup_Base
