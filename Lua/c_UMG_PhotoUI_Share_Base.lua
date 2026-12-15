local c_UMG_PhotoUI_Share_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_PhotoUI_Share_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_PhotoUI_Share_Content_Image_Screenshot_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    UMG_PhotoUI_Share_Content_Image_Logo_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_PhotoUI_Share_Content_VerticalBox_PlayerInfo_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_PhotoUI_Share_Content_SPTextBlock_PlayerName_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_PhotoUI_Share_Content_SPTextBlock_UID_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Overlay_Tips_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Confirm_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Button_Confirm_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Button_Confirm_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_PhotoUI_Share_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_PhotoUI_Share_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_PhotoUI_Share_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_PhotoUI_Share_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_PhotoUI_Share_Base:OnShow Please override this function on Controller")
end

function c_UMG_PhotoUI_Share_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_PhotoUI_Share_Base:OnHidden Please override this function on Controller")
end

function c_UMG_PhotoUI_Share_Base:BindEvent_UMG_Common_Close_Btn_Close_Btn_OnClicked()
  _SP.Logger.LogWarn("c_UMG_PhotoUI_Share_Base:BindEvent_UMG_Common_Close_Btn_Close_Btn_OnClicked Please override this function on Controller")
end

function c_UMG_PhotoUI_Share_Base:BindEvent_Button_Confirm_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_PhotoUI_Share_Base:BindEvent_Button_Confirm_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_PhotoUI_Share_Base
