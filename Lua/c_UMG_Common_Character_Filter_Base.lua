local c_UMG_Common_Character_Filter_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Common_Character_Filter_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    CharFilter_CloseBtnVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharFilter_BtnConfirm = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharFilter_BtnReset = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharFilter_Title = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_Common_Character_Filter_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Common_Character_Filter_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Common_Character_Filter_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Common_Character_Filter_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Common_Character_Filter_Base:OnShow Please override this function on Controller")
end

function c_UMG_Common_Character_Filter_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Common_Character_Filter_Base:OnHidden Please override this function on Controller")
end

function c_UMG_Common_Character_Filter_Base:BindEvent_UMG_Common_Popup_Button_Confirm_Button_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Common_Character_Filter_Base:BindEvent_UMG_Common_Popup_Button_Confirm_Button_OnClicked Please override this function on Controller")
end

function c_UMG_Common_Character_Filter_Base:BindEvent_UMG_Common_Popup_Button_Cancel_Button_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Common_Character_Filter_Base:BindEvent_UMG_Common_Popup_Button_Cancel_Button_OnClicked Please override this function on Controller")
end

function c_UMG_Common_Character_Filter_Base:BindEvent_UMG_Common_Popup_Button_Close_Close_Btn_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Common_Character_Filter_Base:BindEvent_UMG_Common_Popup_Button_Close_Close_Btn_OnClicked Please override this function on Controller")
end

return c_UMG_Common_Character_Filter_Base
