local c_UMG_Balatro_Shop_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Balatro_Shop_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    InteractionArea_Text_Currency_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Tarot_CardSlot_Text_Count_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Tarot_CardSlot_UniFallView_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Tarot_CardSlot_Ol_Hint_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Tarot_CardSlot_Text_Full_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Joker_CardSlot_Text_Count_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Joker_CardSlot_UniFallView_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Joker_CardSlot_Ol_Hint_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_1_Text_Currency_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_1_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_2_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Deck_Text_Count_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_1_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_1_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    InteractionArea_Btn_ViewHand_Btn_ViewHand_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ViewHand_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    InteractionArea_Btn_Quit_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_1_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_2_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Deck_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Joker_CardSlot_Text_Full_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Click_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_Balatro_Shop_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Balatro_Shop_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Balatro_Shop_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Balatro_Shop_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Balatro_Shop_Base:OnShow Please override this function on Controller")
end

function c_UMG_Balatro_Shop_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Balatro_Shop_Base:OnHidden Please override this function on Controller")
end

function c_UMG_Balatro_Shop_Base:BindEvent_InteractionArea_Btn_Quit_Btn_Pause_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Balatro_Shop_Base:BindEvent_InteractionArea_Btn_Quit_Btn_Pause_OnClicked Please override this function on Controller")
end

function c_UMG_Balatro_Shop_Base:BindEvent_InteractionArea_Btn_ViewHand_Btn_ViewHand_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Balatro_Shop_Base:BindEvent_InteractionArea_Btn_ViewHand_Btn_ViewHand_OnClicked Please override this function on Controller")
end

function c_UMG_Balatro_Shop_Base:BindEvent_Btn_1_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Balatro_Shop_Base:BindEvent_Btn_1_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_Balatro_Shop_Base:BindEvent_Btn_2_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Balatro_Shop_Base:BindEvent_Btn_2_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_Balatro_Shop_Base:BindEvent_Deck_Btn_View_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Balatro_Shop_Base:BindEvent_Deck_Btn_View_OnClicked Please override this function on Controller")
end

function c_UMG_Balatro_Shop_Base:BindEvent_Btn_Click_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Balatro_Shop_Base:BindEvent_Btn_Click_OnClicked Please override this function on Controller")
end

function c_UMG_Balatro_Shop_Base:BindEvent_Btn_Click_1_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Balatro_Shop_Base:BindEvent_Btn_Click_1_OnClicked Please override this function on Controller")
end

return c_UMG_Balatro_Shop_Base
