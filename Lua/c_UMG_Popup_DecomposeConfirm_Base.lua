local c_UMG_Popup_DecomposeConfirm_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Popup_DecomposeConfirm_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Common_Button_Cancel_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Button_Confirm_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Overlay_Tips_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SPTextBlock_DecomposeTips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SPTextBlock_ReturnTips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SPRich_Tips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Overlay_Return_Content_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_EmptyPlaceHolder_TextBlock_NoItemTips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_EmptyPlaceHolder_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Button_Cancel_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Button_Confirm_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_Popup_DecomposeConfirm_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Popup_DecomposeConfirm_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Popup_DecomposeConfirm_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Popup_DecomposeConfirm_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Popup_DecomposeConfirm_Base:OnShow Please override this function on Controller")
end

function c_UMG_Popup_DecomposeConfirm_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Popup_DecomposeConfirm_Base:OnHidden Please override this function on Controller")
end

function c_UMG_Popup_DecomposeConfirm_Base:BindEvent_UMG_Common_Button_Cancel_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Popup_DecomposeConfirm_Base:BindEvent_UMG_Common_Button_Cancel_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_Popup_DecomposeConfirm_Base:BindEvent_UMG_Common_Button_Confirm_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Popup_DecomposeConfirm_Base:BindEvent_UMG_Common_Button_Confirm_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_Popup_DecomposeConfirm_Base:BindEvent_Button_Decompose_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Popup_DecomposeConfirm_Base:BindEvent_Button_Decompose_OnClicked Please override this function on Controller")
end

function c_UMG_Popup_DecomposeConfirm_Base:BindEvent_Button_Return_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Popup_DecomposeConfirm_Base:BindEvent_Button_Return_OnClicked Please override this function on Controller")
end

return c_UMG_Popup_DecomposeConfirm_Base
