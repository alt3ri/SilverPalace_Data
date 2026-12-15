local c_UMG_TaskMain_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_TaskMain_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    WidgetSwitcher_Content_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Btn_ClueBoard_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    WidgetSwitcher_TaskDetail_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Text_TaskName_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_AreaName_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Describe_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Overlay_Reward_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    TextBlock_AwardText_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Switcher_Task_Unlock_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Switcher_Task_Unlock_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Txt_Unlock_NPC_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Unlock_Level_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_StopTrack_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_StopTrack_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Track_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Track_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextBlock_SetTitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextBlock_SetTitle_ColorAndOpacity = _SP.CommonDefine.WidgetLuaBindingType.FSlateColor,
    TextBlock_SetName_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    RichText_SetDesc_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextBlock_Empty_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_ClueBoard_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_TaskMain_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_TaskMain_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_TaskMain_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_TaskMain_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_TaskMain_Base:OnShow Please override this function on Controller")
end

function c_UMG_TaskMain_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_TaskMain_Base:OnHidden Please override this function on Controller")
end

function c_UMG_TaskMain_Base:BindEvent_Btn_ClueBoard_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_TaskMain_Base:BindEvent_Btn_ClueBoard_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_TaskMain_Base:BindEvent_Btn_StopTrack_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_TaskMain_Base:BindEvent_Btn_StopTrack_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_TaskMain_Base:BindEvent_Btn_Track_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_TaskMain_Base:BindEvent_Btn_Track_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_TaskMain_Base
