local c_UMG_Intelligence_Center_Game_Main_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Intelligence_Center_Game_Main_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Game_Info_UMG_Collection_Switcher_Collection_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    Game_Info_Btn_To_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Game_Info_Txt_Game_Describe_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Game_Info_Txt_Reward_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_WBP_Common_Title_Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Game_Info_Txt_Avatar_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Game_Info_Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Game_Info_Btn_To_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Game_Info_Btn_To_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_Intelligence_Center_Game_Main_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Intelligence_Center_Game_Main_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Intelligence_Center_Game_Main_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Intelligence_Center_Game_Main_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Intelligence_Center_Game_Main_Base:OnShow Please override this function on Controller")
end

function c_UMG_Intelligence_Center_Game_Main_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Intelligence_Center_Game_Main_Base:OnHidden Please override this function on Controller")
end

function c_UMG_Intelligence_Center_Game_Main_Base:BindEvent_Game_Info_UMG_Collection_Btn_Collection_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Intelligence_Center_Game_Main_Base:BindEvent_Game_Info_UMG_Collection_Btn_Collection_OnClicked Please override this function on Controller")
end

function c_UMG_Intelligence_Center_Game_Main_Base:BindEvent_Game_Info_Btn_To_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Intelligence_Center_Game_Main_Base:BindEvent_Game_Info_Btn_To_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_Intelligence_Center_Game_Main_Base:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Intelligence_Center_Game_Main_Base:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_Intelligence_Center_Game_Main_Base
