local c_UMG_Decompose_QuickSelect_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Decompose_QuickSelect_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    ClearAll = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ButtonConfirm = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SeleText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SPTextBlock_Title_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SPTextBlock_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CommonPopup_Button_Confirm_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CommonPopup_Button_Confirm_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CommonPopup_Button_Cancel_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CommonPopup_Button_Cancel_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_Decompose_QuickSelect_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Decompose_QuickSelect_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Decompose_QuickSelect_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Decompose_QuickSelect_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Decompose_QuickSelect_Base:OnShow Please override this function on Controller")
end

function c_UMG_Decompose_QuickSelect_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Decompose_QuickSelect_Base:OnHidden Please override this function on Controller")
end

function c_UMG_Decompose_QuickSelect_Base:BindEvent_CommonPopup_Button_Cancel_Button_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Decompose_QuickSelect_Base:BindEvent_CommonPopup_Button_Cancel_Button_OnClicked Please override this function on Controller")
end

function c_UMG_Decompose_QuickSelect_Base:BindEvent_CommonPopup_Button_Confirm_Button_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Decompose_QuickSelect_Base:BindEvent_CommonPopup_Button_Confirm_Button_OnClicked Please override this function on Controller")
end

function c_UMG_Decompose_QuickSelect_Base:BindEvent_CommonPopup_Button_Close_Close_Btn_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Decompose_QuickSelect_Base:BindEvent_CommonPopup_Button_Close_Close_Btn_OnClicked Please override this function on Controller")
end

return c_UMG_Decompose_QuickSelect_Base
