local c_UMG_StoreUI_Main_V2_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_StoreUI_Main_V2_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_InputPrompt_Left_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_InputPrompt_Right_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_CustomerService_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CustomerSupport_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Tips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_CustomerService_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    EmptyPlaceHolder_TextBlock_NoItemTips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_StoreUI_Main_V2_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_StoreUI_Main_V2_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_StoreUI_Main_V2_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_StoreUI_Main_V2_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_StoreUI_Main_V2_Base:OnShow Please override this function on Controller")
end

function c_UMG_StoreUI_Main_V2_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_StoreUI_Main_V2_Base:OnHidden Please override this function on Controller")
end

function c_UMG_StoreUI_Main_V2_Base:BindEvent_Btn_CustomerService_Btn_Click_OnClicked()
  _SP.Logger.LogWarn("c_UMG_StoreUI_Main_V2_Base:BindEvent_Btn_CustomerService_Btn_Click_OnClicked Please override this function on Controller")
end

function c_UMG_StoreUI_Main_V2_Base:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_StoreUI_Main_V2_Base:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_StoreUI_Main_V2_Base:BindEvent_UniFallView_TabLeft_BP_OnListInitFinished()
  _SP.Logger.LogWarn("c_UMG_StoreUI_Main_V2_Base:BindEvent_UniFallView_TabLeft_BP_OnListInitFinished Please override this function on Controller")
end

return c_UMG_StoreUI_Main_V2_Base
