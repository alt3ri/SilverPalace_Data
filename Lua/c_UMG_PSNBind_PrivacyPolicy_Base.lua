local c_UMG_PSNBind_PrivacyPolicy_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_PSNBind_PrivacyPolicy_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    TextBlock_NoticeTitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextBlock_NoticeBody_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextBlock_TermsService_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextBlock_PrivacyPolicy_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    HorizontalBox_Scroll_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    TextBlock_Scroll_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextBlock_Agree_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextBlock_Refuse_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_PSNBind_PrivacyPolicy_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_PSNBind_PrivacyPolicy_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_PSNBind_PrivacyPolicy_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_PSNBind_PrivacyPolicy_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_PSNBind_PrivacyPolicy_Base:OnShow Please override this function on Controller")
end

function c_UMG_PSNBind_PrivacyPolicy_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_PSNBind_PrivacyPolicy_Base:OnHidden Please override this function on Controller")
end

function c_UMG_PSNBind_PrivacyPolicy_Base:BindEvent_ScrollBox_Notice_OnUserScrolled()
  _SP.Logger.LogWarn("c_UMG_PSNBind_PrivacyPolicy_Base:BindEvent_ScrollBox_Notice_OnUserScrolled Please override this function on Controller")
end

function c_UMG_PSNBind_PrivacyPolicy_Base:BindEvent_ScrollBox_Notice_OnScrollBarVisibilityChanged()
  _SP.Logger.LogWarn("c_UMG_PSNBind_PrivacyPolicy_Base:BindEvent_ScrollBox_Notice_OnScrollBarVisibilityChanged Please override this function on Controller")
end

return c_UMG_PSNBind_PrivacyPolicy_Base
