local c_UMG_Friend_ApplyPopup_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Friend_ApplyPopup_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Popup_Top_TextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Overlay_Limit_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Limit_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_ApplyNumber_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_EmptyPlaceHolder_TextBlock_NoItemTips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Overlay_Bottom_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Clear_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Clear_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_AllPassed_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_AllPassed_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_Friend_ApplyPopup_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Friend_ApplyPopup_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Friend_ApplyPopup_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Friend_ApplyPopup_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Friend_ApplyPopup_Base:OnShow Please override this function on Controller")
end

function c_UMG_Friend_ApplyPopup_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Friend_ApplyPopup_Base:OnHidden Please override this function on Controller")
end

function c_UMG_Friend_ApplyPopup_Base:BindEvent_UMG_Common_Frame_Popup_Btn_Close_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Friend_ApplyPopup_Base:BindEvent_UMG_Common_Frame_Popup_Btn_Close_OnClicked Please override this function on Controller")
end

function c_UMG_Friend_ApplyPopup_Base:BindEvent_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Friend_ApplyPopup_Base:BindEvent_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_Friend_ApplyPopup_Base:BindEvent_UniFallView_List_BP_OnEntryInitialized()
  _SP.Logger.LogWarn("c_UMG_Friend_ApplyPopup_Base:BindEvent_UniFallView_List_BP_OnEntryInitialized Please override this function on Controller")
end

function c_UMG_Friend_ApplyPopup_Base:BindEvent_UniFallView_List_BP_OnEntryReleased()
  _SP.Logger.LogWarn("c_UMG_Friend_ApplyPopup_Base:BindEvent_UniFallView_List_BP_OnEntryReleased Please override this function on Controller")
end

function c_UMG_Friend_ApplyPopup_Base:BindEvent_UniFallView_List_BP_OnListInitFinished()
  _SP.Logger.LogWarn("c_UMG_Friend_ApplyPopup_Base:BindEvent_UniFallView_List_BP_OnListInitFinished Please override this function on Controller")
end

function c_UMG_Friend_ApplyPopup_Base:BindEvent_Btn_Clear_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Friend_ApplyPopup_Base:BindEvent_Btn_Clear_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_Friend_ApplyPopup_Base:BindEvent_Btn_AllPassed_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Friend_ApplyPopup_Base:BindEvent_Btn_AllPassed_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_Friend_ApplyPopup_Base
