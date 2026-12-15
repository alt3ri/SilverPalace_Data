local c_UMG_Team_Main_V2_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Team_Main_V2_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Btn_StartFight_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_StartFight_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_StartFight_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Enable_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Enable_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Enable_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_FastFormation_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_FastFormation_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_FastFormation_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_WBP_Common_Title_Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Close_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CheckLevel_Tips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Panel_CheckLevel_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_Team_Main_V2_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Team_Main_V2_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Team_Main_V2_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Team_Main_V2_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Team_Main_V2_Base:OnShow Please override this function on Controller")
end

function c_UMG_Team_Main_V2_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Team_Main_V2_Base:OnHidden Please override this function on Controller")
end

function c_UMG_Team_Main_V2_Base:BindEvent_Btn_StartFight_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Team_Main_V2_Base:BindEvent_Btn_StartFight_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_Team_Main_V2_Base:BindEvent_Btn_Enable_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Team_Main_V2_Base:BindEvent_Btn_Enable_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_Team_Main_V2_Base:BindEvent_Btn_FastFormation_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Team_Main_V2_Base:BindEvent_Btn_FastFormation_ButtonClickedEvent Please override this function on Controller")
end

function c_UMG_Team_Main_V2_Base:BindEvent_Btn_Close_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Team_Main_V2_Base:BindEvent_Btn_Close_OnClicked Please override this function on Controller")
end

function c_UMG_Team_Main_V2_Base:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Team_Main_V2_Base:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_Team_Main_V2_Base
