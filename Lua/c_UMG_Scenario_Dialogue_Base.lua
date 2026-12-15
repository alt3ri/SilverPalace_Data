local c_UMG_Scenario_Dialogue_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Scenario_Dialogue_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    SpeakerName = _SP.CommonDefine.WidgetLuaBindingType.FText,
    NextLineSwitcherIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    TextViewVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    SpeakerNameSizeSupport = _SP.CommonDefine.WidgetLuaBindingType.FText,
    DialogueContentSizeSupport = _SP.CommonDefine.WidgetLuaBindingType.FText,
    DialogueContent = _SP.CommonDefine.WidgetLuaBindingType.FText,
    HandleVisiable1 = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Scenario_Skip_Btn_Skip_UMG_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Scenario_Skip_Btn_Skip_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Scenario_Skip_Btn_Skip_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Scenario_Skip_Btn_Photo_UMG_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Scenario_Skip_Btn_Photo_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Scenario_Skip_Btn_AutoPlay_UMG_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Scenario_Skip_Btn_AutoPlay_UMG_InputPrompt_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Scenario_Skip_Btn_AutoPlay_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Scenario_Skip_Btn_AutoPlay_WidgetSwitcher_State_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_Scenario_Skip_Btn_Photo_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Scenario_Skip_Btn_Review_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Scenario_Skip_Btn_Review_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Scenario_Skip_Btn_Review_UMG_InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_Scenario_Dialogue_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Scenario_Dialogue_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Scenario_Dialogue_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Scenario_Dialogue_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Scenario_Dialogue_Base:OnShow Please override this function on Controller")
end

function c_UMG_Scenario_Dialogue_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Scenario_Dialogue_Base:OnHidden Please override this function on Controller")
end

function c_UMG_Scenario_Dialogue_Base:BindEvent_Next_Button_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Scenario_Dialogue_Base:BindEvent_Next_Button_OnClicked Please override this function on Controller")
end

function c_UMG_Scenario_Dialogue_Base:BindEvent_Btn_FOVTouch_OnPressed()
  _SP.Logger.LogWarn("c_UMG_Scenario_Dialogue_Base:BindEvent_Btn_FOVTouch_OnPressed Please override this function on Controller")
end

function c_UMG_Scenario_Dialogue_Base:BindEvent_Btn_FOVTouch_OnReleased()
  _SP.Logger.LogWarn("c_UMG_Scenario_Dialogue_Base:BindEvent_Btn_FOVTouch_OnReleased Please override this function on Controller")
end

function c_UMG_Scenario_Dialogue_Base:BindEvent_UMG_Scenario_Skip_Btn_Skip_Btn_Skip_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Scenario_Dialogue_Base:BindEvent_UMG_Scenario_Skip_Btn_Skip_Btn_Skip_OnClicked Please override this function on Controller")
end

function c_UMG_Scenario_Dialogue_Base:BindEvent_UMG_Scenario_Skip_Btn_AutoPlay_Btn_Click_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Scenario_Dialogue_Base:BindEvent_UMG_Scenario_Skip_Btn_AutoPlay_Btn_Click_OnClicked Please override this function on Controller")
end

function c_UMG_Scenario_Dialogue_Base:BindEvent_UMG_Scenario_Skip_Btn_Photo_Btn_Click_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Scenario_Dialogue_Base:BindEvent_UMG_Scenario_Skip_Btn_Photo_Btn_Click_OnClicked Please override this function on Controller")
end

function c_UMG_Scenario_Dialogue_Base:BindEvent_UMG_Scenario_Skip_Btn_Review_Btn_Click_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Scenario_Dialogue_Base:BindEvent_UMG_Scenario_Skip_Btn_Review_Btn_Click_OnClicked Please override this function on Controller")
end

return c_UMG_Scenario_Dialogue_Base
