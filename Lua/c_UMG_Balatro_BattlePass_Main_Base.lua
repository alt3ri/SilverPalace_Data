local c_UMG_Balatro_BattlePass_Main_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Balatro_BattlePass_Main_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Top_WBP_Common_Title_Txt_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Top_WBP_Common_Title_Txt_System_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Num_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_KnowledgeLevel_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ProgressBar_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    Text_Progress_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  _SP.Logger.LogWarn("c_UMG_Balatro_BattlePass_Main_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Balatro_BattlePass_Main_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Balatro_BattlePass_Main_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Balatro_BattlePass_Main_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Balatro_BattlePass_Main_Base:OnShow Please override this function on Controller")
end

function c_UMG_Balatro_BattlePass_Main_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Balatro_BattlePass_Main_Base:OnHidden Please override this function on Controller")
end

function c_UMG_Balatro_BattlePass_Main_Base:BindEvent_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent()
  _SP.Logger.LogWarn("c_UMG_Balatro_BattlePass_Main_Base:BindEvent_Top_WBP_Common_Btn_CloseGroup_ButtonClickedEvent Please override this function on Controller")
end

return c_UMG_Balatro_BattlePass_Main_Base
