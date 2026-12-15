local c_UMG_RegionalReward_ProgressFeedback_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_RegionalReward_ProgressFeedback_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Description_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ProgressItem_3_SW_State_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    ProgressItem_2_SW_State_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    ProgressItem_1_SW_State_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Text_Progress_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    InputPrompt_Text_InputPrompt_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    InputPrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Discover_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_RegionalReward_ProgressFeedback_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_RegionalReward_ProgressFeedback_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_RegionalReward_ProgressFeedback_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_RegionalReward_ProgressFeedback_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_RegionalReward_ProgressFeedback_Base:OnShow Please override this function on Controller")
end

function c_UMG_RegionalReward_ProgressFeedback_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_RegionalReward_ProgressFeedback_Base:OnHidden Please override this function on Controller")
end

function c_UMG_RegionalReward_ProgressFeedback_Base:BindEvent_Btn_Click_OnClicked()
  _SP.Logger.LogWarn("c_UMG_RegionalReward_ProgressFeedback_Base:BindEvent_Btn_Click_OnClicked Please override this function on Controller")
end

return c_UMG_RegionalReward_ProgressFeedback_Base
