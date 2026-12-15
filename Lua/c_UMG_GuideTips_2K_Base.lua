local c_UMG_GuideTips_2K_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_GuideTips_2K_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    ButtonConfirm = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Right_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Left_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Confirm_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Content_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Switch_UniFallView_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_InputPrompt_Q_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_InputPrompt_E_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Confirm_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Left_FlipPage_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Right_FlipPage_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Right_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Left_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Left_Key_Console_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Right_Key_Console_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Confirm_Key_Console_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_GuideTips_2K_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_GuideTips_2K_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_GuideTips_2K_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_GuideTips_2K_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_GuideTips_2K_Base:OnShow Please override this function on Controller")
end

function c_UMG_GuideTips_2K_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_GuideTips_2K_Base:OnHidden Please override this function on Controller")
end

function c_UMG_GuideTips_2K_Base:BindEvent_Btn_Confirm_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_GuideTips_2K_Base:BindEvent_Btn_Confirm_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_GuideTips_2K_Base:BindEvent_Btn_Left_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_GuideTips_2K_Base:BindEvent_Btn_Left_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_GuideTips_2K_Base:BindEvent_Btn_Right_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_GuideTips_2K_Base:BindEvent_Btn_Right_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_GuideTips_2K_Base
