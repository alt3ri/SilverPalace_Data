local c_UMG_Mail_Main_Panel_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Mail_Main_Panel_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Btn_Receive_New_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Delete_Mail_New_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Switcher_Mail_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Txt_Describe_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Sender_Time_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Sender_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Panel_Mail_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    TextBlock_NoItemTips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Sender_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_Mail_Main_Panel_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Mail_Main_Panel_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Mail_Main_Panel_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Mail_Main_Panel_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Mail_Main_Panel_Base:OnShow Please override this function on Controller")
end

function c_UMG_Mail_Main_Panel_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Mail_Main_Panel_Base:OnHidden Please override this function on Controller")
end

function c_UMG_Mail_Main_Panel_Base:BindEvent_Btn_Receive_New_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Mail_Main_Panel_Base:BindEvent_Btn_Receive_New_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_Mail_Main_Panel_Base:BindEvent_Btn_Delete_Mail_New_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Mail_Main_Panel_Base:BindEvent_Btn_Delete_Mail_New_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_Mail_Main_Panel_Base:BindEvent_Btn_Delete_New_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Mail_Main_Panel_Base:BindEvent_Btn_Delete_New_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_Mail_Main_Panel_Base:BindEvent_Btn_All_Receive_New_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Mail_Main_Panel_Base:BindEvent_Btn_All_Receive_New_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_Mail_Main_Panel_Base:BindEvent_List_Mail_Attachment_Common_BP_OnEntryInitialized()
  _SP.Logger.LogWarn("c_UMG_Mail_Main_Panel_Base:BindEvent_List_Mail_Attachment_Common_BP_OnEntryInitialized Please override this function on Controller")
end

function c_UMG_Mail_Main_Panel_Base:BindEvent_List_Mail_Attachment_Common_BP_OnEntryReleased()
  _SP.Logger.LogWarn("c_UMG_Mail_Main_Panel_Base:BindEvent_List_Mail_Attachment_Common_BP_OnEntryReleased Please override this function on Controller")
end

function c_UMG_Mail_Main_Panel_Base:BindEvent_List_Mail_Attachment_Common_BP_OnListInitFinished()
  _SP.Logger.LogWarn("c_UMG_Mail_Main_Panel_Base:BindEvent_List_Mail_Attachment_Common_BP_OnListInitFinished Please override this function on Controller")
end

return c_UMG_Mail_Main_Panel_Base
