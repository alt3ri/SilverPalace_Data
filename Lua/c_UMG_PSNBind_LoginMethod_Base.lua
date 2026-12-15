local c_UMG_PSNBind_LoginMethod_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_PSNBind_LoginMethod_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    TextBlock_LoginMethodTitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextBlock_LoginMethodBody_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextBlock_LoginExist_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextBlock_LoginExist_Selected_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextBlock_CreateAccout_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextBlock_CreateAccout_Selected_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    HorizontalBox_Scroll_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    TextBlock_Scroll_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextBlock_Select_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextBlock_Close_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_PSNBind_LoginMethod_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_PSNBind_LoginMethod_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_PSNBind_LoginMethod_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_PSNBind_LoginMethod_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_PSNBind_LoginMethod_Base:OnShow Please override this function on Controller")
end

function c_UMG_PSNBind_LoginMethod_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_PSNBind_LoginMethod_Base:OnHidden Please override this function on Controller")
end

function c_UMG_PSNBind_LoginMethod_Base:BindEvent_ScrollBox_LoginMethod_OnUserScrolled()
  _SP.Logger.LogWarn("c_UMG_PSNBind_LoginMethod_Base:BindEvent_ScrollBox_LoginMethod_OnUserScrolled Please override this function on Controller")
end

function c_UMG_PSNBind_LoginMethod_Base:BindEvent_ScrollBox_LoginMethod_OnScrollBarVisibilityChanged()
  _SP.Logger.LogWarn("c_UMG_PSNBind_LoginMethod_Base:BindEvent_ScrollBox_LoginMethod_OnScrollBarVisibilityChanged Please override this function on Controller")
end

function c_UMG_PSNBind_LoginMethod_Base:BindEvent_SPButton_loginExist_OnClicked()
  _SP.Logger.LogWarn("c_UMG_PSNBind_LoginMethod_Base:BindEvent_SPButton_loginExist_OnClicked Please override this function on Controller")
end

function c_UMG_PSNBind_LoginMethod_Base:BindEvent_SPButton_CreateAccount_OnClicked()
  _SP.Logger.LogWarn("c_UMG_PSNBind_LoginMethod_Base:BindEvent_SPButton_CreateAccount_OnClicked Please override this function on Controller")
end

return c_UMG_PSNBind_LoginMethod_Base
