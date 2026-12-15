local c_UMG_CharacterMotive_Enhance_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_CharacterMotive_Enhance_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    CharShow_RadialBar_Text_LevelTip_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharShow_RadialBar_WidgetSwitcher_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    CharShow_PrimaryAttr_Image_AttributeIcon_SetBrushFromTexture = _SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture,
    CharShow_PrimaryAttr_Text_Attribute_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharShow_PrimaryAttr_WidgetSwitcher_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    CharShow_PrimaryAttr_Text_AttributeValue_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharShow_PrimaryAttr_Text_AttributeValue_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharShow_PrimaryAttr_Text_AttributeValue_2_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharShow_IntroductionTitle_Text_Introduction_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharShow_ItemFilter_Text_FilterConditions_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharShow_AutoInsert_Text_AutoInsertion_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharShow_ConsumeProp_CharShow_MaterialCost_Text_MaterialConsumption_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharShow_PrimaryAttr_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Deepen_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Deepen_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_LimitedText_WidgetSwitcher_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Btn_LimitedText_Text_Limited_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_LimitedText_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharShow_RadialBar_Text_Level_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharShow_RadialBar_Text_CurrentLevel_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharShow_RadialBar_Text_NextLevel_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharShow_RadialBar_Text_ExpGained_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharShow_RadialBar_Text_ExpGained_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CharShow_RadialBar_Text_Exp_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharShow_ItemFilter_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharShow_AutoInsert_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CharShow_IntroductionTitle_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Deepen_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_CharacterMotive_Enhance_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_CharacterMotive_Enhance_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_CharacterMotive_Enhance_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_CharacterMotive_Enhance_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_CharacterMotive_Enhance_Base:OnShow Please override this function on Controller")
end

function c_UMG_CharacterMotive_Enhance_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_CharacterMotive_Enhance_Base:OnHidden Please override this function on Controller")
end

function c_UMG_CharacterMotive_Enhance_Base:BindEvent_CharShow_ItemFilter_Btn_Filter_OnClicked()
  _SP.Logger.LogWarn("c_UMG_CharacterMotive_Enhance_Base:BindEvent_CharShow_ItemFilter_Btn_Filter_OnClicked Please override this function on Controller")
end

function c_UMG_CharacterMotive_Enhance_Base:BindEvent_CharShow_AutoInsert_Btn_Click_OnClicked()
  _SP.Logger.LogWarn("c_UMG_CharacterMotive_Enhance_Base:BindEvent_CharShow_AutoInsert_Btn_Click_OnClicked Please override this function on Controller")
end

function c_UMG_CharacterMotive_Enhance_Base:BindEvent_Btn_Deepen_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_CharacterMotive_Enhance_Base:BindEvent_Btn_Deepen_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_CharacterMotive_Enhance_Base
