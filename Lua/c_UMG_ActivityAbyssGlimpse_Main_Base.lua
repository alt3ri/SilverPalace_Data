local c_UMG_ActivityAbyssGlimpse_Main_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_ActivityAbyssGlimpse_Main_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_Subtitle_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Switch_1_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Text_Num_CP_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Num_INC_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Subtitle_2_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Switch_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Text_Num_CP_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Num_INC_1_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Time_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Reward_UMG_Common_IntroductionTitle_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Widget_Rewards_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Panel_Brainstorm_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_ActivityAbyssGlimpse_Main_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_ActivityAbyssGlimpse_Main_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_ActivityAbyssGlimpse_Main_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_ActivityAbyssGlimpse_Main_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_ActivityAbyssGlimpse_Main_Base:OnShow Please override this function on Controller")
end

function c_UMG_ActivityAbyssGlimpse_Main_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_ActivityAbyssGlimpse_Main_Base:OnHidden Please override this function on Controller")
end

function c_UMG_ActivityAbyssGlimpse_Main_Base:BindEvent_UMG_Common_Btn_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_ActivityAbyssGlimpse_Main_Base:BindEvent_UMG_Common_Btn_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_ActivityAbyssGlimpse_Main_Base
