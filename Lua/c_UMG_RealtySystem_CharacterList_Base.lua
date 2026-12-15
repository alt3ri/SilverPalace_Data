local c_UMG_RealtySystem_CharacterList_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_RealtySystem_CharacterList_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Slot_Patrol_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RealtySystem_Details_Patrol_Text_Choose_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RealtySystem_Details_Patrol_UMG_RS_PatrolTeam_UMG_Common_Label_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RealtySystem_Details_Patrol_UMG_RS_PatrolTeam_Ol_Content_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_RealtySystem_Details_Patrol_UMG_RS_PatrolTeam_Ol_NotFinished_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RealtySystem_Details_Patrol_UMG_RS_PatrolTeam_Btn_Click_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RealtySystem_Details_Patrol_Btn_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_RealtySystem_Details_Patrol_Btn_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RealtySystem_Details_Patrol_Btn_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Slot_Stationed_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RealtySystem_Details_Stationed_Text_Choose_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RealtySystem_Details_Stationed_UMG_RS_StationedTeam_UMG_Common_Label_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RealtySystem_Details_Stationed_UMG_RS_StationedTeam_SW_State_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_RealtySystem_Details_Stationed_UMG_RS_StationedTeam_Text_NotStationed_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RealtySystem_Details_Stationed_UMG_RS_StationedTeam_Text_Profit_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RealtySystem_Details_Stationed_UMG_RS_StationedTeam_Text_ProfitFigure_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RealtySystem_Details_Stationed_UMG_RS_StationedTeam_UMG_RealtySystem_AvatarBtn_Badge_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RealtySystem_Details_Stationed_SW_Btn_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_RealtySystem_Details_Stationed_Btn_Stationed_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_RealtySystem_Details_Stationed_Btn_Stationed_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RealtySystem_Details_Stationed_Btn_Stationed_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RealtySystem_Details_Patrol_UMG_RS_PatrolTeam_Ol_Finished_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RealtySystem_Details_Stationed_Btn_Remove_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_RealtySystem_Details_Stationed_Btn_Remove_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RealtySystem_Details_Stationed_Btn_Remove_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_IntroductionTitle_Text_Introduction_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UniFallView_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Empty_TextBlock_NoItemTips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Empty_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_RealtySystem_Details_Patrol_UMG_RS_PatrolTeam_ProgressBar_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    UMG_RealtySystem_Details_Patrol_Btn_Btn_ClickArea_bIsEnabled = _SP.CommonDefine.WidgetLuaBindingType.bool,
    UMG_RealtySystem_Details_Patrol_Btn_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RealtySystem_Details_Stationed_Btn_Stationed_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RealtySystem_Details_Stationed_Btn_Remove_Key_Console_Txt_Key_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RealtySystem_Details_Patrol_UMG_RS_PatrolReward_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_RealtySystem_Details_Patrol_UMG_RS_PatrolReward_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_RealtySystem_CharacterList_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_RealtySystem_CharacterList_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_CharacterList_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_RealtySystem_CharacterList_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_CharacterList_Base:OnShow Please override this function on Controller")
end

function c_UMG_RealtySystem_CharacterList_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_CharacterList_Base:OnHidden Please override this function on Controller")
end

function c_UMG_RealtySystem_CharacterList_Base:BindEvent_Btn_Close_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_CharacterList_Base:BindEvent_Btn_Close_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_RealtySystem_CharacterList_Base:BindEvent_UMG_RealtySystem_Details_Patrol_Btn_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_CharacterList_Base:BindEvent_UMG_RealtySystem_Details_Patrol_Btn_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_RealtySystem_CharacterList_Base:BindEvent_UMG_RealtySystem_Details_Stationed_Btn_Stationed_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_CharacterList_Base:BindEvent_UMG_RealtySystem_Details_Stationed_Btn_Stationed_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_RealtySystem_CharacterList_Base:BindEvent_UMG_RealtySystem_Details_Stationed_Btn_Remove_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_RealtySystem_CharacterList_Base:BindEvent_UMG_RealtySystem_Details_Stationed_Btn_Remove_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_RealtySystem_CharacterList_Base
