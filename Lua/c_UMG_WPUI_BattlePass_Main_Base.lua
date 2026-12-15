local c_UMG_WPUI_BattlePass_Main_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_WPUI_BattlePass_Main_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Float_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Exp = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Level = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Level_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Hotel_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Top_WBP_Common_Btn_CloseGroup_Wgs_Function_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    VerticalBox_Time_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_WPUI_BattlePass_Main_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_WPUI_BattlePass_Main_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_WPUI_BattlePass_Main_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_WPUI_BattlePass_Main_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_WPUI_BattlePass_Main_Base:OnShow Please override this function on Controller")
end

function c_UMG_WPUI_BattlePass_Main_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_WPUI_BattlePass_Main_Base:OnHidden Please override this function on Controller")
end

function c_UMG_WPUI_BattlePass_Main_Base:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_WPUI_BattlePass_Main_Base:BindEvent_UMG_Common_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_WPUI_BattlePass_Main_Base
