local c_UMG_CharacterMotive_Ascend_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_CharacterMotive_Ascend_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Btn_LimitedText_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharShow_Ascend_Text_Level_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharShow_Ascend_Text_PreUpgrade_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharShow_PrimaryAttr_Image_AttributeIcon_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    CharShow_PrimaryAttr_Text_Attribute_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharShow_PrimaryAttr_WidgetSwitcher_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    CharShow_PrimaryAttr_Text_AttributeValue_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharShow_PrimaryAttr_Text_AttributeValue_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharShow_PrimaryAttr_Text_AttributeValue_2_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Ascend_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharShow_IntroTitle_Text_Introduction_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharShow_ConsumeProp_CharShow_MaterialCost_Text_MaterialConsumption_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharShow_PrimaryAttr_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Ascend_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_LimitedText_WidgetSwitcher_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Btn_LimitedText_Text_Limited_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Ascend_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    CharShow_IntroTitle_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Ascend_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_CharacterMotive_Ascend_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_CharacterMotive_Ascend_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_CharacterMotive_Ascend_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_CharacterMotive_Ascend_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_CharacterMotive_Ascend_Base:OnShow Please override this function on Controller")
end

function c_UMG_CharacterMotive_Ascend_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_CharacterMotive_Ascend_Base:OnHidden Please override this function on Controller")
end

function c_UMG_CharacterMotive_Ascend_Base:BindEvent_Btn_Ascend_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_CharacterMotive_Ascend_Base:BindEvent_Btn_Ascend_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_CharacterMotive_Ascend_Base
