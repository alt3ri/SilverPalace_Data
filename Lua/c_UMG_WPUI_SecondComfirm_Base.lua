local c_UMG_WPUI_SecondComfirm_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_WPUI_SecondComfirm_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_SecondTitle = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_SecondCancel = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_SecondComfirm = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_SecondTip = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_WPUI_SecondComfirm_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_WPUI_SecondComfirm_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_WPUI_SecondComfirm_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_WPUI_SecondComfirm_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_WPUI_SecondComfirm_Base:OnShow Please override this function on Controller")
end

function c_UMG_WPUI_SecondComfirm_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_WPUI_SecondComfirm_Base:OnHidden Please override this function on Controller")
end

function c_UMG_WPUI_SecondComfirm_Base:BindEvent_UMG_Common_Popup_Button_Cancel_Button_OnClicked()
  _SP.Logger.LogWarn("c_UMG_WPUI_SecondComfirm_Base:BindEvent_UMG_Common_Popup_Button_Cancel_Button_OnClicked Please override this function on Controller")
end

function c_UMG_WPUI_SecondComfirm_Base:BindEvent_UMG_Common_Popup_Button_Confirm_Button_OnClicked()
  _SP.Logger.LogWarn("c_UMG_WPUI_SecondComfirm_Base:BindEvent_UMG_Common_Popup_Button_Confirm_Button_OnClicked Please override this function on Controller")
end

function c_UMG_WPUI_SecondComfirm_Base:BindEvent_UMG_Common_Popup_Button_Close_Close_Btn_OnClicked()
  _SP.Logger.LogWarn("c_UMG_WPUI_SecondComfirm_Base:BindEvent_UMG_Common_Popup_Button_Close_Close_Btn_OnClicked Please override this function on Controller")
end

return c_UMG_WPUI_SecondComfirm_Base
