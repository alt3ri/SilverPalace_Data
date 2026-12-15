local c_UMG_LevelReward_Main_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_LevelReward_Main_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_Experience_Txt_Level_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Experience_Progress_Experience_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_Experience_Txt_Experience_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Breakthrough_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Receive_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Breakthrough_Switcher_Breakthrough_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Switcher_Role_Light_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Switcher_Role_Drak_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_Common_Top_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Breakthrough_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Receive_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_WBP_Common_Title_Txt_Title_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Experience_Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_Title_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Breakthrough_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Receive_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Switcher_Tips_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Btn_Receive_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Receive_bDisableNotHit = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Txt_NotReached_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Breakthrough_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_LevelReward_Main_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_LevelReward_Main_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_LevelReward_Main_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_LevelReward_Main_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_LevelReward_Main_Base:OnShow Please override this function on Controller")
end

function c_UMG_LevelReward_Main_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_LevelReward_Main_Base:OnHidden Please override this function on Controller")
end

function c_UMG_LevelReward_Main_Base:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_LevelReward_Main_Base:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_LevelReward_Main_Base:BindEvent_Btn_Breakthrough_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_LevelReward_Main_Base:BindEvent_Btn_Breakthrough_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_LevelReward_Main_Base:BindEvent_Btn_Receive_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_LevelReward_Main_Base:BindEvent_Btn_Receive_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_LevelReward_Main_Base:BindEvent_Button_ViewReward_OnClicked()
  _SP.Logger.LogWarn("c_UMG_LevelReward_Main_Base:BindEvent_Button_ViewReward_OnClicked Please override this function on Controller")
end

return c_UMG_LevelReward_Main_Base
