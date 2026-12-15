local c_UMG_Scenario_DialogueB_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Scenario_DialogueB_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    TextViewVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HorizontalBox_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    HorizontalBox_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SPRichTextBlock_Hypertext_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Name_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Name_2_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    SPRichTextBlock_Hypertext_2_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Scenario_Skip_Btn_AutoPlay_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Scenario_Skip_Btn_Skip_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Scenario_Skip_Btn_Skip_Btn_Skip_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_Scenario_Skip_Btn_Skip_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Scenario_Skip_Btn_Skip_UMG_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_Scenario_DialogueB_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Scenario_DialogueB_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Scenario_DialogueB_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Scenario_DialogueB_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Scenario_DialogueB_Base:OnShow Please override this function on Controller")
end

function c_UMG_Scenario_DialogueB_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Scenario_DialogueB_Base:OnHidden Please override this function on Controller")
end

function c_UMG_Scenario_DialogueB_Base:BindEvent_VisibilitySkip_Button_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Scenario_DialogueB_Base:BindEvent_VisibilitySkip_Button_OnClicked Please override this function on Controller")
end

function c_UMG_Scenario_DialogueB_Base:BindEvent_UMG_Scenario_Skip_Btn_Skip_Btn_Skip_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Scenario_DialogueB_Base:BindEvent_UMG_Scenario_Skip_Btn_Skip_Btn_Skip_OnClicked Please override this function on Controller")
end

return c_UMG_Scenario_DialogueB_Base
