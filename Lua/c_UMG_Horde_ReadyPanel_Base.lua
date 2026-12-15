local c_UMG_Horde_ReadyPanel_Base = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Horde_ReadyPanel_Base:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Ready_Name = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Ready_InfoTitle = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Ready_InfoPropertyTitle = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Ready_InfoDesc = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Ready_EntryTitle = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Ready_EnemyTitle = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Ready_RewardPreviewTitle = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Ready_SRichTextHighestScore = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Ready_FirstRewardsTitle = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Ready_RepeatRewardsTitle = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Ready_BtnChallengeText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Ready_BoxPropertyVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Ready_BoxEntryVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Ready_BoxEnemyVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Ready_BoxFirstRewardVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Ready_BoxRepeatRewardVisi = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_StarIcon3_Text_FinishNum_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_StarIcon3_StateSwitch_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_StarIcon3_Text_UndoneNum_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_StarIcon2_Text_FinishNum_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_StarIcon2_StateSwitch_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_StarIcon2_Text_UndoneNum_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_StarIcon1_Text_FinishNum_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_StarIcon1_StateSwitch_ActiveWidgetIndex = _SP.CommonDefine.WidgetLuaBindingType.int32,
    UMG_StarIcon1_Text_UndoneNum_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    StarProgress3_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    StarProgress2_Percent = _SP.CommonDefine.WidgetLuaBindingType.float,
    StarProgress1_Percent = _SP.CommonDefine.WidgetLuaBindingType.float
  }
  _SP.Logger.LogWarn("c_UMG_Horde_ReadyPanel_Base:OnInitialize Please override this function on Controller")
end

function c_UMG_Horde_ReadyPanel_Base:OnUnInitialize()
  _SP.Logger.LogWarn("c_UMG_Horde_ReadyPanel_Base:OnUnInitialize Please override this function on Controller")
end

function c_UMG_Horde_ReadyPanel_Base:OnShow()
  _SP.Logger.LogWarn("c_UMG_Horde_ReadyPanel_Base:OnShow Please override this function on Controller")
end

function c_UMG_Horde_ReadyPanel_Base:OnHidden()
  _SP.Logger.LogWarn("c_UMG_Horde_ReadyPanel_Base:OnHidden Please override this function on Controller")
end

function c_UMG_Horde_ReadyPanel_Base:BindEvent_Common_Top_UMG_Common_Close_Btn_Close_Btn_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Horde_ReadyPanel_Base:BindEvent_Common_Top_UMG_Common_Close_Btn_Close_Btn_OnClicked Please override this function on Controller")
end

function c_UMG_Horde_ReadyPanel_Base:BindEvent_UMG_BtnChallenge_Button_OnClicked()
  _SP.Logger.LogWarn("c_UMG_Horde_ReadyPanel_Base:BindEvent_UMG_BtnChallenge_Button_OnClicked Please override this function on Controller")
end

return c_UMG_Horde_ReadyPanel_Base
