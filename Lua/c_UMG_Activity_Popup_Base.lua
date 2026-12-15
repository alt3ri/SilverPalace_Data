local c_UMG_Activity_Popup_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Activity_Popup_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    RHSPtxt_Content_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SPTextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_Activity_Popup_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Activity_Popup_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Activity_Popup_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Activity_Popup_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Activity_Popup_Base:OnShow Please override this function on Controller")
end

function c_UMG_Activity_Popup_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Activity_Popup_Base:OnHidden Please override this function on Controller")
end

function c_UMG_Activity_Popup_Base:BindEvent_UMG_Common_Popup_2_Button_Close_Close_Btn_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Activity_Popup_Base:BindEvent_UMG_Common_Popup_2_Button_Close_Close_Btn_OnClicked Please override this function on Controller")
end

return c_UMG_Activity_Popup_Base
