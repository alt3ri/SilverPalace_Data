local c_UMG_HuntDetailsUI_Popup_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_HuntDetailsUI_Popup_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_HuntBillboardUI_Poster_SW_State_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_HuntBillboardUI_Poster_Text_Name_NotAccepted_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Introduction_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_HuntBillboardUI_Poster_Btn_Click_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Click_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Bottom_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    TitleReward_Text_Reward_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TitleReward_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_HuntBillboardUI_Poster_Img_Level_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FLinearColor,
    Btn_Click_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Previous_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Next_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_HuntDetailsUI_Popup_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_HuntDetailsUI_Popup_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_HuntDetailsUI_Popup_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_HuntDetailsUI_Popup_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_HuntDetailsUI_Popup_Base:OnShow Please override this function on Controller")
end

function c_UMG_HuntDetailsUI_Popup_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_HuntDetailsUI_Popup_Base:OnHidden Please override this function on Controller")
end

function c_UMG_HuntDetailsUI_Popup_Base:BindEvent_UMG_Common_Top_OnlyClose_UMG_Common_Btn_CloseGroup_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_HuntDetailsUI_Popup_Base:BindEvent_UMG_Common_Top_OnlyClose_UMG_Common_Btn_CloseGroup_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_HuntDetailsUI_Popup_Base:BindEvent_Btn_Click_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_HuntDetailsUI_Popup_Base:BindEvent_Btn_Click_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_HuntDetailsUI_Popup_Base:BindEvent_Btn_Previous_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_HuntDetailsUI_Popup_Base:BindEvent_Btn_Previous_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_HuntDetailsUI_Popup_Base:BindEvent_Btn_Next_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_HuntDetailsUI_Popup_Base:BindEvent_Btn_Next_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_HuntDetailsUI_Popup_Base
