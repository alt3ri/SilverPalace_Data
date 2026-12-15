local c_UMG_Dungeon_Settlement_Victory_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Dungeon_Settlement_Victory_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Btn_Exit_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Title_SPTxt_TitleItem_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Title_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_BattleResults_Title_Victory_VX_Text_Title_Gow_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_ReChallenge_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Light_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Light_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Light_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CurrencyCost_Text_Cost_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    VB_Btn_Light_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Exit_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CountDown_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CountDown_Text_Cost_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_BattleResults_Title_Victory_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_Title_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    RewardBoxSwit_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    TextItem_Txt_Requirement_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    TextItem_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Function_Tip_State = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_Common_Function_Tip_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_Function_Tip_Text_Limit_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CurrencyCost_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  _SP.Logger.LogWarn("c_UMG_Dungeon_Settlement_Victory_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Dungeon_Settlement_Victory_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Dungeon_Settlement_Victory_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Dungeon_Settlement_Victory_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Dungeon_Settlement_Victory_Base:OnShow Please override this function on Controller")
end

function c_UMG_Dungeon_Settlement_Victory_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Dungeon_Settlement_Victory_Base:OnHidden Please override this function on Controller")
end

function c_UMG_Dungeon_Settlement_Victory_Base:BindEvent_List_Reward_BP_OnEntryInitialized()
  _SP.Logger.LogWarn("c_UMG_Dungeon_Settlement_Victory_Base:BindEvent_List_Reward_BP_OnEntryInitialized Please override this function on Controller")
end

function c_UMG_Dungeon_Settlement_Victory_Base:BindEvent_List_Reward_BP_OnEntryReleased()
  _SP.Logger.LogWarn("c_UMG_Dungeon_Settlement_Victory_Base:BindEvent_List_Reward_BP_OnEntryReleased Please override this function on Controller")
end

return c_UMG_Dungeon_Settlement_Victory_Base
