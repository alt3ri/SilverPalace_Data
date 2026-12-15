local c_UMG_Balatro_ChallengeVictory = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local CHALLENGE_VICTORY_ITEM_SLOT_MAX = 5

function c_UMG_Balatro_ChallengeVictory:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Text_ChallengeObjective_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Progress_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Gain_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ChallengeVictory_Item_1_Text_Reward_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ChallengeVictory_Item_2_Text_Reward_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ChallengeVictory_Item_3_Text_Reward_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Txt_GoldTotal_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ChallengeVictory_Item_1_Text_RewardTitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ChallengeVictory_Item_2_Text_RewardTitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ChallengeVictory_Item_3_Text_RewardTitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Nightmare_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ChallengeVictory_Item_1_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ChallengeVictory_Item_2_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ChallengeVictory_Item_3_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Settle_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Nightmare_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Close_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ChallengeVictory_Item_4_Text_RewardTitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ChallengeVictory_Item_4_Text_Reward_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ChallengeVictory_Item_4_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ChallengeVictory_Item_5_Text_RewardTitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ChallengeVictory_Item_5_Text_Reward_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ChallengeVictory_Item_5_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ClosePrompt_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    ClosePrompt_UMG_InputPrompt_Text_Text_InputPrompt_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ClosePrompt_Text_Close_Text = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
end

function c_UMG_Balatro_ChallengeVictory:OnUnInitialize()
end

function c_UMG_Balatro_ChallengeVictory:OnShow()
  self.WidgetBP.Btn_Settle.Key_Console:WBPSetText(_SP.MultiLanguageManager:GetLanguageTransData(1000001003))
  self.WidgetBP.Btn_Nightmare.Key_Console:WBPSetText(_SP.MultiLanguageManager:GetLanguageTransData(1000001004))
  self:SetWidgetLuaBindingLocalizedText("ClosePrompt_UMG_InputPrompt_Text_Text_InputPrompt_Text", 1690000185)
  self:SetWidgetLuaBindingLocalizedText("ClosePrompt_Text_Close_Text", self.ParentSubModule.SubModuleConfig.LocIDs.RoundStart_ClosePrompt)
  if self.WidgetBP.Nightmare and self.WidgetBP.Nightmare.Text_Nightmare then
    self.WidgetBP.Nightmare.Text_Nightmare:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1690000159))
  end
end

function c_UMG_Balatro_ChallengeVictory:OnHidden()
end

function c_UMG_Balatro_ChallengeVictory:RefreshUI(opts)
  if type(opts) == "boolean" then
    opts = {isWin = opts, isHellGateway = false}
  end
  opts = opts or {isWin = false, isHellGateway = false}
  local isWin = opts.isWin and true or false
  local isHellGateway = opts.isHellGateway and true or false
  self:_RefreshCommonReward(isWin, isHellGateway)
  self:_RefreshButtonGroup(isHellGateway)
  self:_RefreshNightmareTag()
end

function c_UMG_Balatro_ChallengeVictory:_RefreshCommonReward(isWin, isHellGateway)
  local dataSystem = self.ParentSubModule.DataSystem
  local segmentInfo = dataSystem:GetCurrentRoundSegmentInfo()
  local currentRound = segmentInfo.segmentRound
  local maxRound = segmentInfo.segmentTotal
  if isHellGateway and segmentInfo.hellStart and segmentInfo.hellStart > 0 then
    maxRound = currentRound
  else
    currentRound = math.max(currentRound - 1, 1)
  end
  local result = {
    goldDelta = 0,
    moneyProfit = 0,
    handsRemaining = 0,
    roundBonus = 0,
    breakdown = nil
  }
  local gc = dataSystem.GameController
  if gc and gc.GameManager then
    result = gc.GameManager:CalcBlindReward(isWin) or result
  else
    _SP.Logger.LogError("c_UMG_Balatro_ChallengeVictory:RefreshUI GameController/GameManager nil, use fallback 0")
  end
  local total = result.goldDelta or 0
  local moneyProfit = result.moneyProfit or 0
  local handsRemaining = result.handsRemaining or 0
  local roundBounus = result.roundBonus or 0
  local breakdown = result.breakdown
  local goldCardReward = result.goldCardReward or 0
  local IgnoreMoney = result.IgnoreMoney or 0
  total = total - goldCardReward - IgnoreMoney
  local locIDs = self.ParentSubModule.SubModuleConfig.LocIDs
  local mlm = _SP.MultiLanguageManager
  local titleId = isWin and locIDs.ChallengeVictory_TitleWin or locIDs.ChallengeVictory_TitleLose
  self.WidgetBinding.Text_ChallengeObjective_Text = mlm:GetLanguageTransData(titleId)
  self.WidgetBinding.Text_Progress_Text = _SP.LocalizeUtil.FormatText(mlm:GetLanguageTransData(self.ParentSubModule.SubModuleConfig.RichTextFormat.RoundProgress), currentRound, maxRound)
  self.WidgetBinding.Text_Gain_Text = mlm:GetLanguageTransData(locIDs.ChallengeVictory_GainText)
  self.WidgetBinding.Txt_GoldTotal_Text = tostring(math.floor(total or 0))
  self:_RenderBreakdownSlots(breakdown, moneyProfit, handsRemaining, roundBounus)
end

function c_UMG_Balatro_ChallengeVictory:_RenderBreakdownSlots(breakdown, moneyProfit, handsRemaining, roundBounus)
  local locIDs = self.ParentSubModule.SubModuleConfig.LocIDs
  local mlm = _SP.MultiLanguageManager
  local rendered = 0
  if type(breakdown) == "table" then
    local count = math.min(#breakdown, CHALLENGE_VICTORY_ITEM_SLOT_MAX)
    for i = 1, count do
      local row = breakdown[i] or {}
      if not row.value or 0 == row.value then
      else
        rendered = rendered + 1
        self.WidgetBinding["ChallengeVictory_Item_" .. rendered .. "_Text_RewardTitle_Text"] = self:_RenderBreakdownTitle(row, locIDs)
        self.WidgetBinding["ChallengeVictory_Item_" .. rendered .. "_Text_Reward_Text"] = tostring(math.floor(row.value or 0))
        self.WidgetBinding["ChallengeVictory_Item_" .. rendered .. "_Visibility"] = UE.ESlateVisibility.SelfHitTestInvisible
      end
    end
  else
    local leftHandsReward = self.ParentSubModule.SubModuleConfig.GameConstants and self.ParentSubModule.SubModuleConfig.GameConstants.LeftHandsReward or 0
    local handsRewardValue = (handsRemaining or 0) * leftHandsReward
    self.WidgetBinding.ChallengeVictory_Item_1_Text_RewardTitle_Text = mlm:GetLanguageTransData(locIDs.ChallengeVictory_RewardTitle)
    self.WidgetBinding.ChallengeVictory_Item_1_Text_Reward_Text = tostring(math.floor(roundBounus or 0))
    self.WidgetBinding.ChallengeVictory_Item_1_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBinding.ChallengeVictory_Item_2_Text_RewardTitle_Text = mlm:GetLanguageTransData(locIDs.ChallengeVictory_HandsRemainingTitle)
    self.WidgetBinding.ChallengeVictory_Item_2_Text_Reward_Text = tostring(math.floor(handsRewardValue))
    self.WidgetBinding.ChallengeVictory_Item_2_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBinding.ChallengeVictory_Item_3_Text_RewardTitle_Text = self:_RenderBreakdownTitle({
      type = "Interest",
      cap = self:_GetInterestCap()
    }, locIDs)
    self.WidgetBinding.ChallengeVictory_Item_3_Text_Reward_Text = tostring(math.floor(moneyProfit or 0))
    self.WidgetBinding.ChallengeVictory_Item_3_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    rendered = 3
  end
  for i = rendered + 1, CHALLENGE_VICTORY_ITEM_SLOT_MAX do
    self.WidgetBinding["ChallengeVictory_Item_" .. i .. "_Text_RewardTitle_Text"] = ""
    self.WidgetBinding["ChallengeVictory_Item_" .. i .. "_Text_Reward_Text"] = ""
    self.WidgetBinding["ChallengeVictory_Item_" .. i .. "_Visibility"] = UE.ESlateVisibility.Collapsed
  end
end

function c_UMG_Balatro_ChallengeVictory:_GetInterestCap()
  local consts = self.ParentSubModule.SubModuleConfig.GameConstants
  return consts and consts.MoneyPointMax or 0
end

function c_UMG_Balatro_ChallengeVictory:_RenderBreakdownTitle(row, locIDs)
  local mlm = _SP.MultiLanguageManager
  local breakdownType = row and row.type
  if "WinReward" == breakdownType then
    return mlm:GetLanguageTransData(locIDs.ChallengeVictory_RewardTitle)
  elseif "HandsRemaining" == breakdownType then
    return mlm:GetLanguageTransData(locIDs.ChallengeVictory_HandsRemainingTitle)
  elseif "Interest" == breakdownType then
    local cap = row and row.cap or self:_GetInterestCap()
    local fmt = mlm:GetLanguageTransData(locIDs.ChallengeVictory_InterestTitle)
    return _SP.LocalizeUtil.FormatText(fmt, tostring(math.floor(cap)))
  elseif "Joker" == breakdownType then
    return mlm:GetLanguageTransData(row.jokerName)
  elseif "CharacterAbility" == breakdownType then
    local dataSystem = self.ParentSubModule.DataSystem
    local CurPlayerID = dataSystem.GameController:GetCurPlayerID() or 1
    local characterEffectName = dataSystem:GetCharacterEffectNameByID(CurPlayerID) or ""
    return mlm:GetLanguageTransData(characterEffectName)
  end
  return mlm:GetLanguageTransData(locIDs.ChallengeVictory_RewardTitle)
end

function c_UMG_Balatro_ChallengeVictory:_RefreshButtonGroup(isHellGateway)
  local locIDs = self.ParentSubModule.SubModuleConfig.LocIDs
  local mlm = _SP.MultiLanguageManager
  if isHellGateway then
    self.WidgetBinding.Btn_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBinding.Btn_Close_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.ClosePrompt_Visibility = UE.ESlateVisibility.Collapsed
  else
    self.WidgetBinding.Btn_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.Btn_Close_Visibility = UE.ESlateVisibility.Visible
    self.WidgetBinding.ClosePrompt_Visibility = UE.ESlateVisibility.HitTestInvisible
  end
  self.WidgetBinding.Btn_Settle_WBPText = mlm:GetLanguageTransData(locIDs.HellGateway_BtnSkip)
  self.WidgetBinding.Btn_Nightmare_WBPText = mlm:GetLanguageTransData(locIDs.HellGateway_BtnContinue)
end

function c_UMG_Balatro_ChallengeVictory:_RefreshNightmareTag()
  local dataSystem = self.ParentSubModule.DataSystem
  local levelId = dataSystem:GetCurrentLevelId()
  local currentRound = dataSystem:GetCurrentRoundIndex() or 1
  local hellStart = 0
  if dataSystem.GetPVELevelRow then
    local levelRow = dataSystem:GetPVELevelRow(levelId)
    hellStart = levelRow and levelRow.HellStartRoundIndex or 0
  end
  if hellStart > 0 and currentRound > hellStart then
    self.WidgetBinding.Nightmare_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  else
    self.WidgetBinding.Nightmare_Visibility = UE.ESlateVisibility.Collapsed
  end
end

function c_UMG_Balatro_ChallengeVictory:BindEvent_Btn_Close_OnClicked()
  local dataSystem = self.ParentSubModule and self.ParentSubModule.DataSystem
  if dataSystem then
    dataSystem:CloseChallengeVictory()
  end
end

function c_UMG_Balatro_ChallengeVictory:BindEvent_Btn_Nightmare_ButtonClickedEvent()
  local dataSystem = self.ParentSubModule and self.ParentSubModule.DataSystem
  if dataSystem then
    dataSystem:OnHellGatewayContinue()
  end
end

function c_UMG_Balatro_ChallengeVictory:BindEvent_Btn_Settle_ButtonClickedEvent()
  local dataSystem = self.ParentSubModule and self.ParentSubModule.DataSystem
  if dataSystem then
    dataSystem:OnHellGatewaySkip()
  end
end

return c_UMG_Balatro_ChallengeVictory
