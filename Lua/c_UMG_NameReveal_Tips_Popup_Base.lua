local c_UMG_NameReveal_Tips_Popup_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_NameReveal_Tips_Popup_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Popup_Top_TextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    RichText_Tips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Function_Tip_Text_Limit_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_2_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_2_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_1_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Bottom_Button_Btn_1_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_NameReveal_Tips_Popup_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_NameReveal_Tips_Popup_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_NameReveal_Tips_Popup_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_NameReveal_Tips_Popup_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_NameReveal_Tips_Popup_Base:OnShow Please override this function on Controller")
end

function c_UMG_NameReveal_Tips_Popup_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_NameReveal_Tips_Popup_Base:OnHidden Please override this function on Controller")
end

function c_UMG_NameReveal_Tips_Popup_Base:BindEvent_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_NameReveal_Tips_Popup_Base:BindEvent_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_NameReveal_Tips_Popup_Base:BindEvent_UMG_Popup_Bottom_Button_Btn_3_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_NameReveal_Tips_Popup_Base:BindEvent_UMG_Popup_Bottom_Button_Btn_3_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_NameReveal_Tips_Popup_Base:BindEvent_UMG_Popup_Bottom_Button_Btn_2_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_NameReveal_Tips_Popup_Base:BindEvent_UMG_Popup_Bottom_Button_Btn_2_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_NameReveal_Tips_Popup_Base:BindEvent_UMG_Popup_Bottom_Button_Btn_1_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_NameReveal_Tips_Popup_Base:BindEvent_UMG_Popup_Bottom_Button_Btn_1_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_NameReveal_Tips_Popup_Base
