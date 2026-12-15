local c_UMG_CharacterGuideBook_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_CharacterGuideBook_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    BtnCancel_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    BtnOk_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    RichText_BtnTips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_SwitchBtn_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Deatil_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_NoTips_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_NoTips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Panel_NoTips_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Tab_Switch_Scroll_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_RoleAttribute_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_RoleName_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CustomView_Left_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    BtnOk_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    BtnCancel_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    BtnCancel_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    BtnCancel_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    BtnOk_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    BtnOk_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_InputPrompt_2_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_InputPrompt_2_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_InputPrompt_1_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_InputPrompt_1_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_CharacterGuideBook_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_CharacterGuideBook_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_CharacterGuideBook_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_CharacterGuideBook_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_CharacterGuideBook_Base:OnShow Please override this function on Controller")
end

function c_UMG_CharacterGuideBook_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_CharacterGuideBook_Base:OnHidden Please override this function on Controller")
end

function c_UMG_CharacterGuideBook_Base:BindEvent_BtnCancel_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_CharacterGuideBook_Base:BindEvent_BtnCancel_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_CharacterGuideBook_Base:BindEvent_BtnOk_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_CharacterGuideBook_Base:BindEvent_BtnOk_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_CharacterGuideBook_Base:BindEvent_UniFallView_Right_BP_OnEntryInitialized()
  _SP.Logger.LogWarn("c_UMG_CharacterGuideBook_Base:BindEvent_UniFallView_Right_BP_OnEntryInitialized Please override this function on Controller")
end

function c_UMG_CharacterGuideBook_Base:BindEvent_UMG_Common_Btn_Switch_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_CharacterGuideBook_Base:BindEvent_UMG_Common_Btn_Switch_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_CharacterGuideBook_Base:BindEvent_UMG_Common_Btn_Information_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_CharacterGuideBook_Base:BindEvent_UMG_Common_Btn_Information_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_CharacterGuideBook_Base
