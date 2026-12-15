local c_UMG_Popup_Confirm_Text_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Popup_Confirm_Text_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Common_Btn_Primary_Light_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    TextBlock_Content_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Popup_Top_UMG_Common_Btn_CloseGroup_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Popup_Top_TextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_Popup_Confirm_Text_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Popup_Confirm_Text_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Popup_Confirm_Text_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Popup_Confirm_Text_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Popup_Confirm_Text_Base:OnShow Please override this function on Controller")
end

function c_UMG_Popup_Confirm_Text_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Popup_Confirm_Text_Base:OnHidden Please override this function on Controller")
end

function c_UMG_Popup_Confirm_Text_Base:BindEvent_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Popup_Confirm_Text_Base:BindEvent_UMG_Popup_Top_UMG_Common_Btn_CloseGroup_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_Popup_Confirm_Text_Base:BindEvent_UMG_Common_Btn_Primary_Light_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Popup_Confirm_Text_Base:BindEvent_UMG_Common_Btn_Primary_Light_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_Popup_Confirm_Text_Base
