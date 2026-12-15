local c_UMG_Chat_Main_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Chat_Main_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Btn_InitiateEmpty_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Send_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Key_Expression_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    VerticalBox_Tab_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    EditableText_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Initiate_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Overlay_Normal_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_PlayerName_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Key_Action_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Overlay_Tips_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Tips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    EditableText_Text_Content_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    EditableText_Text_Content_HintText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Initiate_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Send_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    VerticalBox_Empty_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    EmptyPlaceHolder_TextBlock_NoItemTips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_InitiateEmpty_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Friend_OnlineID_Text_Online_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Friend_OnlineID_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_Chat_Main_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Chat_Main_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Chat_Main_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Chat_Main_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Chat_Main_Base:OnShow Please override this function on Controller")
end

function c_UMG_Chat_Main_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Chat_Main_Base:OnHidden Please override this function on Controller")
end

function c_UMG_Chat_Main_Base:BindEvent_Btn_InitiateEmpty_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Chat_Main_Base:BindEvent_Btn_InitiateEmpty_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_Chat_Main_Base:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Chat_Main_Base:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_Chat_Main_Base:BindEvent_Btn_Expression_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Chat_Main_Base:BindEvent_Btn_Expression_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_Chat_Main_Base:BindEvent_EditableText_Text_Content_OnTextCommitted()
  _SP.Logger.LogWarn("c_UMG_Chat_Main_Base:BindEvent_EditableText_Text_Content_OnTextCommitted Please override this function on Controller")
end

function c_UMG_Chat_Main_Base:BindEvent_EditableText_Text_Content_OnTextChanged()
  _SP.Logger.LogWarn("c_UMG_Chat_Main_Base:BindEvent_EditableText_Text_Content_OnTextChanged Please override this function on Controller")
end

function c_UMG_Chat_Main_Base:BindEvent_Btn_Initiate_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Chat_Main_Base:BindEvent_Btn_Initiate_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_Chat_Main_Base:BindEvent_UniFallView_Tab_BP_OnEntryReleased()
  _SP.Logger.LogWarn("c_UMG_Chat_Main_Base:BindEvent_UniFallView_Tab_BP_OnEntryReleased Please override this function on Controller")
end

function c_UMG_Chat_Main_Base:BindEvent_UniFallView_Tab_BP_OnEntryInitialized()
  _SP.Logger.LogWarn("c_UMG_Chat_Main_Base:BindEvent_UniFallView_Tab_BP_OnEntryInitialized Please override this function on Controller")
end

function c_UMG_Chat_Main_Base:BindEvent_Btn_Send_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Chat_Main_Base:BindEvent_Btn_Send_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_Chat_Main_Base:BindEvent_Btn_Action_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Chat_Main_Base:BindEvent_Btn_Action_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_Chat_Main_Base
