local c_UMG_Balatro_PhotoUI_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Balatro_PhotoUI_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    PhonePanel_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    PCPanel_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Button_Reset_PC_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Button_Reset_PC_UMG_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_Balatro_PhotoUI_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Balatro_PhotoUI_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Balatro_PhotoUI_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Balatro_PhotoUI_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Balatro_PhotoUI_Base:OnShow Please override this function on Controller")
end

function c_UMG_Balatro_PhotoUI_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Balatro_PhotoUI_Base:OnHidden Please override this function on Controller")
end

function c_UMG_Balatro_PhotoUI_Base:BindEvent_Button_Reset_Phone_Button_Click_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Balatro_PhotoUI_Base:BindEvent_Button_Reset_Phone_Button_Click_OnClicked Please override this function on Controller")
end

function c_UMG_Balatro_PhotoUI_Base:BindEvent_Button_Reset_PC_Button_Click_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Balatro_PhotoUI_Base:BindEvent_Button_Reset_PC_Button_Click_OnClicked Please override this function on Controller")
end

function c_UMG_Balatro_PhotoUI_Base:BindEvent_Btn_Click_Role_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Balatro_PhotoUI_Base:BindEvent_Btn_Click_Role_OnClicked Please override this function on Controller")
end

function c_UMG_Balatro_PhotoUI_Base:BindEvent_UMG_Common_Btn_CloseGroup_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Balatro_PhotoUI_Base:BindEvent_UMG_Common_Btn_CloseGroup_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_Balatro_PhotoUI_Base:BindEvent_Button_Zoom_OnReleased()
  _SP.Logger.LogWarn("c_UMG_Balatro_PhotoUI_Base:BindEvent_Button_Zoom_OnReleased Please override this function on Controller")
end

return c_UMG_Balatro_PhotoUI_Base
