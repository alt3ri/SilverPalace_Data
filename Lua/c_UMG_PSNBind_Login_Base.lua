local c_UMG_PSNBind_Login_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_PSNBind_Login_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    EditableText_Email_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    EditableText_Email_HintText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    EditableText_Code_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    EditableText_Code_HintText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    WidgetSwitcher_SendState_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    TextBlock_SendCode_UnUsed_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextBlock_SendCode_Cooldown_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextBlock_SendCode_SendCode_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextBlock_SendCode_Resend_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextBlock_TermsService_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextBlock_PrivacyPolicy_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    WidgetSwitcher_AgreeState_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    TextBlock_ReadAndAgree_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextBlock_Login_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextBlock_QrTitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Image_QRCode_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    TextBlock_ScanCode_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextBlock_Select_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextBlock_Return_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_PSNBind_Login_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_PSNBind_Login_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_PSNBind_Login_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_PSNBind_Login_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_PSNBind_Login_Base:OnShow Please override this function on Controller")
end

function c_UMG_PSNBind_Login_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_PSNBind_Login_Base:OnHidden Please override this function on Controller")
end

function c_UMG_PSNBind_Login_Base:BindEvent_EditableText_Email_OnTextChanged()
  _SP.Logger.LogWarn("c_UMG_PSNBind_Login_Base:BindEvent_EditableText_Email_OnTextChanged Please override this function on Controller")
end

function c_UMG_PSNBind_Login_Base:BindEvent_EditableText_Email_OnTextCommitted()
  _SP.Logger.LogWarn("c_UMG_PSNBind_Login_Base:BindEvent_EditableText_Email_OnTextCommitted Please override this function on Controller")
end

function c_UMG_PSNBind_Login_Base:BindEvent_EditableText_Code_OnTextChanged()
  _SP.Logger.LogWarn("c_UMG_PSNBind_Login_Base:BindEvent_EditableText_Code_OnTextChanged Please override this function on Controller")
end

function c_UMG_PSNBind_Login_Base:BindEvent_EditableText_Code_OnTextCommitted()
  _SP.Logger.LogWarn("c_UMG_PSNBind_Login_Base:BindEvent_EditableText_Code_OnTextCommitted Please override this function on Controller")
end

function c_UMG_PSNBind_Login_Base:BindEvent_TextBlock_TermsService_OnHyperLinkClicked()
  _SP.Logger.LogWarn("c_UMG_PSNBind_Login_Base:BindEvent_TextBlock_TermsService_OnHyperLinkClicked Please override this function on Controller")
end

function c_UMG_PSNBind_Login_Base:BindEvent_TextBlock_PrivacyPolicy_OnHyperLinkClicked()
  _SP.Logger.LogWarn("c_UMG_PSNBind_Login_Base:BindEvent_TextBlock_PrivacyPolicy_OnHyperLinkClicked Please override this function on Controller")
end

return c_UMG_PSNBind_Login_Base
