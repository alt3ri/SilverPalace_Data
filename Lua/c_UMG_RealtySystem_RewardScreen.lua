local c_UMG_RealtySystem_RewardScreen = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_RealtySystem_RewardScreen:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    UMG_BattleResults_Title_LevelUp_Text_Subtitle_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_ClosePrompt_UMG_InputPrompt_Text_Text_InputPrompt_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_Common_ClosePrompt_Text_Close_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    InputPrompt_Text_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    InputPrompt_Text_Text_InputPrompt_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_BattleResults_Title_LevelUp_Text_Title_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_BattleResults_Title_LevelUp_VX_Text_Title_Gow_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_BattleResults_Title_LevelUp_Text_Subtitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.OldGrade = 0
  self.CurrGrade = 0
  self.OldLimit = 0
  self.CurrLimit = 0
  self.RewardUniFallView = self.WidgetBP.UniFallView_Reward
  self:InitUniFallView()
end

function c_UMG_RealtySystem_RewardScreen:OnUnInitialize()
  self:UnInitFallView()
end

function c_UMG_RealtySystem_RewardScreen:OnShow()
  _SP.UIManager:SetNavigationContextId(self.WidgetBP.UMG_CommonBattleResults_Frame.UMG_Common_TopInfo_Group, 8)
  self:PlayResetAnimation()
  self:RefreshUI()
end

function c_UMG_RealtySystem_RewardScreen:OnHidden()
end

function c_UMG_RealtySystem_RewardScreen:PlayResetAnimation()
  if not self.WidgetBP then
    return
  end
  local ResetAnimation = self.WidgetBP.Reset
  if not ResetAnimation then
    return
  end
  self.WidgetBP:StopAllAnimations()
  self.WidgetBP:PlayAnimation(ResetAnimation)
end

function c_UMG_RealtySystem_RewardScreen:OnRewardUniFallViewInitialized(DelegateID, Index, Widget)
  local SMC = self.ParentSubModule.SubModuleConfig
  local RewardStr = string.format(SMC.RewardListItemFormat, self.OldLimit, self.CurrLimit)
  Widget.Text_Reward:SetText(RewardStr)
end

function c_UMG_RealtySystem_RewardScreen:OnRewardUniFallViewReleased(DelegateID, Index, Widget)
end

function c_UMG_RealtySystem_RewardScreen:InitUniFallView()
  self.RewardUniFallViewInitHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.RewardUniFallView.BP_OnEntryInitialized, self, self.OnRewardUniFallViewInitialized)
  self.RewardUniFallViewReleaseHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.RewardUniFallView.BP_OnEntryReleased, self, self.OnRewardUniFallViewReleased)
end

function c_UMG_RealtySystem_RewardScreen:UnInitFallView()
  if self.RewardUniFallViewInitHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.RewardUniFallViewInitHandle)
    self.RewardUniFallViewInitHandle = nil
  end
  if self.RewardUniFallViewReleaseHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.RewardUniFallViewReleaseHandle)
    self.RewardUniFallViewReleaseHandle = nil
  end
end

function c_UMG_RealtySystem_RewardScreen:SetLevelUpInfo(LevelUpInfo)
  if LevelUpInfo then
    self.OldGrade = LevelUpInfo.OldGrade or 0
    self.CurrGrade = LevelUpInfo.CurrGrade or 0
  end
end

function c_UMG_RealtySystem_RewardScreen:_GetDispatchLimitByGrade(Grade)
  local Row = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_HouseGradeTable, Grade)
  if not Row then
    _SP.Logger.LogError("c_UMG_RealtySystem_RewardScreen:_GetDispatchLimitByGrade: P_HouseGradeTable row is nil! Grade:%s", Grade)
    return 0
  end
  if Row.DispatchLimit == nil then
    _SP.Logger.LogError("c_UMG_RealtySystem_RewardScreen:_GetDispatchLimitByGrade: DispatchLimit is nil! Grade:%s", Grade)
    return 0
  end
  return Row.DispatchLimit
end

function c_UMG_RealtySystem_RewardScreen:RefreshUI()
  local SMC = self.ParentSubModule.SubModuleConfig
  self:SetWidgetLuaBindingLocalizedText("UMG_BattleResults_Title_LevelUp_Text_Title_Text", SMC.TextID_LevelUpTitle)
  self:SetWidgetLuaBindingLocalizedText("UMG_BattleResults_Title_LevelUp_VX_Text_Title_Gow_Text", SMC.TextID_LevelUpTitle)
  self:SetWidgetLuaBindingValue("UMG_BattleResults_Title_LevelUp_Text_Subtitle_Text", self.CurrGrade)
  self:SetWidgetLuaBindingValue("UMG_BattleResults_Title_LevelUp_Text_Subtitle_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_ClosePrompt_Text_Close_Text", SMC.TextID_PatrolReportClose)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_ClosePrompt_UMG_InputPrompt_Text_UMG_InputPrompt_WBPText", 1000001002)
  self:SetWidgetLuaBindingLocalizedText("UMG_Common_ClosePrompt_UMG_InputPrompt_Text_Text_InputPrompt_Text", SMC.TextID_PatrolReportCloseGamepad)
  self.OldLimit = self:_GetDispatchLimitByGrade(self.OldGrade)
  self.CurrLimit = self:_GetDispatchLimitByGrade(self.CurrGrade)
  if self.OldLimit == self.CurrLimit then
    self.RewardUniFallView:BP_ResetItems(0)
  else
    self.RewardUniFallView:BP_ResetItems(1)
  end
end

function c_UMG_RealtySystem_RewardScreen:BindEvent_Btn_Close_OnClicked()
  if self.ParentSubModule then
    self.ParentSubModule:ExitLevelUpRewardUI()
  end
end

return c_UMG_RealtySystem_RewardScreen
