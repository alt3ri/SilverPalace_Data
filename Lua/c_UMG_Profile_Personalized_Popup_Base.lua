local c_UMG_Profile_Personalized_Popup_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Profile_Personalized_Popup_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Btn_Confirm_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Confirm_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Top_TextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Time_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Number_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    WidgetSwitcher_State_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Name_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Overlay_Preview_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    PlayerHead_Text_Level_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    GetMethod_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    PlayerHead_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_Profile_Personalized_Popup_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Profile_Personalized_Popup_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Profile_Personalized_Popup_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Profile_Personalized_Popup_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Profile_Personalized_Popup_Base:OnShow Please override this function on Controller")
end

function c_UMG_Profile_Personalized_Popup_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Profile_Personalized_Popup_Base:OnHidden Please override this function on Controller")
end

function c_UMG_Profile_Personalized_Popup_Base:BindEvent_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Profile_Personalized_Popup_Base:BindEvent_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_Profile_Personalized_Popup_Base:BindEvent_Btn_Preview_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Profile_Personalized_Popup_Base:BindEvent_Btn_Preview_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_Profile_Personalized_Popup_Base:BindEvent_Btn_Confirm_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Profile_Personalized_Popup_Base:BindEvent_Btn_Confirm_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_Profile_Personalized_Popup_Base
