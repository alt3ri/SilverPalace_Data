local c_UMG_Common_ObtainItemsUI_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Common_ObtainItemsUI_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Common_ObtainItemsUI_Frame_Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_ObtainItemsUI_Frame_Txt_Title_AddLight_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_Text_InputPrompt_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_1_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_1_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_1_Text_InputPrompt_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_ClosePrompt_Text_Close_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_Common_ObtainItemsUI_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Common_ObtainItemsUI_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Common_ObtainItemsUI_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Common_ObtainItemsUI_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Common_ObtainItemsUI_Base:OnShow Please override this function on Controller")
end

function c_UMG_Common_ObtainItemsUI_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Common_ObtainItemsUI_Base:OnHidden Please override this function on Controller")
end

function c_UMG_Common_ObtainItemsUI_Base:BindEvent_UMG_Common_ObtainItemsUI_Frame_Btn_Exit_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Common_ObtainItemsUI_Base:BindEvent_UMG_Common_ObtainItemsUI_Frame_Btn_Exit_OnClicked Please override this function on Controller")
end

function c_UMG_Common_ObtainItemsUI_Base:BindEvent_Button_List_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Common_ObtainItemsUI_Base:BindEvent_Button_List_OnClicked Please override this function on Controller")
end

return c_UMG_Common_ObtainItemsUI_Base
