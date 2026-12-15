local c_UMG_Balatro_OpponentScore = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_Balatro_OpponentScore:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_ChallengeObjective_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Progress_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Nightmare_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_OpponentName_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Score_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Reward_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_ScoreTitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_RewardTitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ClosePrompt_UMG_InputPrompt_Text_Text_InputPrompt_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ClosePrompt_Text_Close_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
end

function c_UMG_Balatro_OpponentScore:OnUnInitialize()
end

function c_UMG_Balatro_OpponentScore:OnShow()
  self:_RefreshUI()
end

function c_UMG_Balatro_OpponentScore:OnHidden()
end

function c_UMG_Balatro_OpponentScore:_RefreshUI()
  local dataSystem = self.ParentSubModule.DataSystem
  local levelId = dataSystem:GetCurrentLevelId()
  local currentRound = dataSystem:GetCurrentRoundIndex() or 1
  local segmentInfo = dataSystem:GetCurrentRoundSegmentInfo()
  local locIDs = self.ParentSubModule.SubModuleConfig.LocIDs
  local mlm = _SP.MultiLanguageManager
  self.WidgetBinding.Text_ChallengeObjective_Text = mlm:GetLanguageTransData(locIDs.RoundStart_ChallengeObjective)
  self.WidgetBinding.Text_Progress_Text = _SP.LocalizeUtil.FormatText(mlm:GetLanguageTransData(self.ParentSubModule.SubModuleConfig.RichTextFormat.RoundProgress), segmentInfo.segmentRound, segmentInfo.segmentTotal)
  self.WidgetBinding.Text_OpponentName_Text = dataSystem:GetRoundUICharacterName()
  self.WidgetBinding.Text_ScoreTitle_Text = mlm:GetLanguageTransData(locIDs.RoundStart_ScoreLabel)
  self.WidgetBinding.Text_RewardTitle_Text = mlm:GetLanguageTransData(locIDs.RoundStart_RewardTitle)
  self:SetWidgetLuaBindingLocalizedText("ClosePrompt_UMG_InputPrompt_Text_Text_InputPrompt_Text", 1690000185)
  self:SetWidgetLuaBindingLocalizedText("ClosePrompt_Text_Close_Text", self.ParentSubModule.SubModuleConfig.LocIDs.RoundStart_ClosePrompt)
  if self.WidgetBP.Nightmare and self.WidgetBP.Nightmare.Text_Nightmare then
    self.WidgetBP.Nightmare.Text_Nightmare:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1690000159))
  end
  local targetScore = 0
  local gc = dataSystem.GameController
  if gc and gc.GetTargetScore then
    targetScore = gc:GetTargetScore() or 0
  end
  self.WidgetBinding.Text_Score_Text = tostring(math.floor(targetScore))
  local rewardNum = 0
  if levelId and currentRound then
    local fieldRow = dataSystem:GetPVEFieldRow(levelId, currentRound)
    if fieldRow and fieldRow.RewardID then
      rewardNum = fieldRow.RewardID
    end
  end
  self.WidgetBinding.Text_Reward_Text = tostring(math.floor(rewardNum))
  local hellStart = 0
  if dataSystem.GetPVELevelRow then
    local levelRow = dataSystem:GetPVELevelRow(levelId)
    hellStart = levelRow and levelRow.HellStartRoundIndex or 0
  end
  if hellStart > 0 and currentRound >= hellStart then
    self.WidgetBinding.Nightmare_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  else
    self.WidgetBinding.Nightmare_Visibility = UE.ESlateVisibility.Collapsed
  end
end

function c_UMG_Balatro_OpponentScore:BindEvent_Btn_Close_OnClicked()
  local dataSystem = self.ParentSubModule and self.ParentSubModule.DataSystem
  if dataSystem then
    dataSystem:OnOpponentScoreContinue()
  end
end

return c_UMG_Balatro_OpponentScore
