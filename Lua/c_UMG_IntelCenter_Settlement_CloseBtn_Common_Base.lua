local c_UMG_IntelCenter_Settlement_CloseBtn_Common_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_IntelCenter_Settlement_CloseBtn_Common_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_Text_InputPrompt_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_Text_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_ClosePrompt_Text_Close_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_ClosePrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Close_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_IntelCenter_Settlement_CloseBtn_Common_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_IntelCenter_Settlement_CloseBtn_Common_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_IntelCenter_Settlement_CloseBtn_Common_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_IntelCenter_Settlement_CloseBtn_Common_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_IntelCenter_Settlement_CloseBtn_Common_Base:OnShow Please override this function on Controller")
end

function c_UMG_IntelCenter_Settlement_CloseBtn_Common_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_IntelCenter_Settlement_CloseBtn_Common_Base:OnHidden Please override this function on Controller")
end

function c_UMG_IntelCenter_Settlement_CloseBtn_Common_Base:BindEvent_Btn_Close_OnClicked()
  _SP.Logger.LogWarn("c_UMG_IntelCenter_Settlement_CloseBtn_Common_Base:BindEvent_Btn_Close_OnClicked Please override this function on Controller")
end

return c_UMG_IntelCenter_Settlement_CloseBtn_Common_Base
