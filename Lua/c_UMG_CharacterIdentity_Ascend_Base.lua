local c_UMG_CharacterIdentity_Ascend_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_CharacterIdentity_Ascend_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    CharShow_Ascend_Text_Level_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharShow_Ascend_Text_PreUpgrade_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharShow_IntroTitle_Text_Introduction_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharShow_ConsumeProp_CharShow_MaterialCost_Text_MaterialConsumption_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Breakthrough_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_LimitedText_WidgetSwitcher_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Btn_LimitedText_Text_Limited_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_LimitedText_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Breakthrough_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharShow_IntroTitle_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Breakthrough_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_CharacterIdentity_Ascend_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_CharacterIdentity_Ascend_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_CharacterIdentity_Ascend_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_CharacterIdentity_Ascend_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_CharacterIdentity_Ascend_Base:OnShow Please override this function on Controller")
end

function c_UMG_CharacterIdentity_Ascend_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_CharacterIdentity_Ascend_Base:OnHidden Please override this function on Controller")
end

function c_UMG_CharacterIdentity_Ascend_Base:BindEvent_Btn_Breakthrough_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_CharacterIdentity_Ascend_Base:BindEvent_Btn_Breakthrough_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_CharacterIdentity_Ascend_Base
