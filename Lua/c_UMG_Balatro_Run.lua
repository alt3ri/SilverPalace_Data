local c_UMG_Balatro_Run = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)
local CardTypes = {
  PokerCard = 1,
  JokerCard = 2,
  TarotCard = 3
}
local CardRankStr = {
  "A",
  "2",
  "3",
  "4",
  "5",
  "6",
  "7",
  "8",
  "9",
  "10",
  "J",
  "Q",
  "K"
}
local POPUP_DURATION = 0.5
local PAUSE_DURATION = 0.5
local PAUSE_DURATION_PHASE2 = 0.2
local TRANSFER_DURATION = 0.8

function c_UMG_Balatro_Run:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    InteractionArea_Text_Currency_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Portrait_Text_Score_Player_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Portrait_Text_Score_Opponent_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Portrait_Text_Round_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Portrait_Text_Currency_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Tarot_CardSlot_Text_Count_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Tarot_CardSlot_UniFallView_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Joker_CardSlot_Text_Count_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Joker_CardSlot_UniFallView_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    CP_Text_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Hand_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Score_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    HB_Btn_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Discard_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    CP_PlayedCards_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Sort_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_HandCount_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    ViewHand_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Deck_Text_Count_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Tarot_CardSlot_Ol_Hint_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Tarot_CardSlot_Text_Full_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Joker_CardSlot_Ol_Hint_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Joker_CardSlot_Text_Full_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Play_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Hand_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Calculation_Text_Mult_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Calculation_Text_Chips_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_Score_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Portrait_Currency_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Discard_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Btn_Play_bDisable = _SP.CommonDefine.WidgetLuaBindingType.bool,
    Calculation_Text_Chips_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    Calculation_Text_Mult_RenderOpacity = _SP.CommonDefine.WidgetLuaBindingType.float,
    CP_Score_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_ScoreTitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_PlayScore_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Calculation_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Btn_Suit_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Discard_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Play_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Sort_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Suit_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Suit_Text_Info_Disable_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Confirm_1_Text_Info_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Text_SelectHint_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Cancel_1_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Cancel_1_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Btn_Confirm_1_Key_Console_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText
  }
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.LogicDriver = self.ParentSubModule:GetLogicDriver()
  self.Popup = self:GetOtherSubModule("Popup")
  self.HandRecognizer = require("Module/CommonSubModule/SubModule_Balatro/Logics/PokerHands/lc_B_HandRecognizer")
  self.BindPokerClicked = {}
  self.BindPokerPressed = {}
  self.BindPokerReleased = {}
  self.Order = {}
  self.BindPlayCardsClicked = {}
  self.HandCardTable = {}
  self.ChooseCardList = {}
  self.CurJokerIndex = nil
  self.HandLvs = {}
  self.HandCardList = {}
  self.PlayCards = {}
  self.longPressBtns = {}
  self.CurTarotIndex = nil
  self.IsShowViewHand = false
  self.GameController = nil
  self.CurPressPokerIndex = nil
  self.DeltaScore = 0
  self.PlayCardRoundIndex = 0
  self._scoreLerpActive = false
  self._scoreLerpPhase = nil
  self._scoreLerpElapsed = 0
  self._scoreLerpDeltaScore = 0
  self._scoreLerpOldTotal = 0
  self._scoreLerpOnDone = nil
  self:InitAnimRefs()
  self:InitCalculationAnimRefs()
  self._lastFireLevel = 0
  self.BindGameStart = self.LogicDriver.OnGameStarted:Register(self, self.OnGameStart)
  self.BindGameEnd = self.LogicDriver.OnGameEnded:Register(self, self.OnGameEnd)
  self.OnBlindStart = self.LogicDriver.OnBlindStart:Register(self, self.OpenCurWidget)
  self:InitInputPrompt()
  self.bShowFinish = false
end

function c_UMG_Balatro_Run:InitAnimRefs()
  self.AnimRefs = {
    ["PokerCard.PopUp"] = function(w)
      return w and w.ClickAnim
    end,
    ["PokerCard.Shake"] = function(w)
      return w and w.TriggerAnim
    end,
    ["JokerCard.Shake"] = function(w)
      return w and w.TriggerAnim
    end,
    ["PokerCard.BuffAnim_In"] = function(w)
      return w and w.BuffAnim_In
    end,
    ["PokerCard.BuffAnim_Out"] = function(w)
      return w and w.BuffAnim_Out
    end,
    ["PokerCard.TarotChange"] = function(w)
      return w and w.FlipAnim
    end,
    ["PokerCard.Destruct"] = function(w)
      return w and w.TriggerAnim_Out
    end
  }
end

function c_UMG_Balatro_Run:_NumberFormat(inVal)
  if nil == inVal then
    _SP.Logger.LogWarn("c_UMG_Balatro_Run:_NumberFormat inVal is Invalid! inVal: %s", tostring(inVal))
    return "0"
  end
  if math.type(inVal) == "integer" or inVal == math.floor(inVal) then
    return string.format("%d", inVal)
  else
    return tostring(inVal)
  end
end

function c_UMG_Balatro_Run:InitCalculationAnimRefs()
  self.ScoreGoleAnimation = {}
  self.ScoreGoleAnimation_Name = {
    "Anim_LV1",
    "Anim_LV2",
    "Anim_LV3",
    "Anim_LV4"
  }
  local C_ConstTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_BalatroConstConfig)
  local HotScore = C_ConstTable and C_ConstTable.HotScore or ""
  local SocreRank = "" ~= HotScore and _SP.SPUtil.split(HotScore, "#") or nil
  if SocreRank and #SocreRank > 0 then
    for i, v in ipairs(SocreRank) do
      local rankVal = math.floor((tonumber(v) or 0) * 100 + 0.5)
      if rankVal > 0 then
        self.ScoreGoleAnimation[rankVal] = i
      end
    end
  else
    self.ScoreGoleAnimation = {
      [80] = 1,
      [160] = 2,
      [240] = 3,
      [320] = 4
    }
  end
end

function c_UMG_Balatro_Run:GetScoreFireAnimation(Rank, Widget)
  if self.ScoreGoleAnimation_Name[Rank] then
    return Widget[self.ScoreGoleAnimation_Name[Rank]]
  end
  return Widget[self.ScoreGoleAnimation_Name[#self.ScoreGoleAnimation_Name]]
end

function c_UMG_Balatro_Run:ResetScoreGoalLevels()
  self._lastFireLevel = 0
end

function c_UMG_Balatro_Run:CheckScoreGoalLevel(liveChips, liveMult)
  if not self.ScoreGoleAnimation then
    return
  end
  if not self.GameController then
    return
  end
  local target = self.GameController:GetTargetScore() or 0
  if target <= 0 then
    return
  end
  local current = (liveChips or 0) * (liveMult or 0)
  local ratio = current / target * 100
  local highest = 0
  for key, _ in pairs(self.ScoreGoleAnimation) do
    if key <= ratio and key > highest then
      highest = key
    end
  end
  if highest <= (self._lastFireLevel or 0) then
    return
  end
  self._lastFireLevel = highest
  self:PlayCalculationLevelAnim(highest)
end

function c_UMG_Balatro_Run:PlayCalculationLevelAnim(level)
  local rank = self.ScoreGoleAnimation and self.ScoreGoleAnimation[level]
  if not rank then
    return
  end
  local calcWidget = self.WidgetBP and self.WidgetBP.Calculation
  if not calcWidget then
    return
  end
  local anim = self:GetScoreFireAnimation(rank, calcWidget)
  if not anim then
    return
  end
  calcWidget:PlayAnimation(anim)
end

function c_UMG_Balatro_Run:StopAllCalculationLevelAnims()
  if not self.ScoreGoleAnimation then
    return
  end
  local calcWidget = self.WidgetBP and self.WidgetBP.Calculation
  if not calcWidget then
    return
  end
  if calcWidget.Anim_Stop then
    calcWidget:PlayAnimation(calcWidget.Anim_Stop)
  end
  if calcWidget.Img_Deco_Chips_Fx01 then
    calcWidget.Img_Deco_Chips_Fx01:SetRenderOpacity(0)
  end
end

function c_UMG_Balatro_Run:OnUnInitialize()
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  if self.LogicDriver then
    if self.BindGameStart then
      self.LogicDriver.OnGameStarted:UnRegister(self.BindGameStart)
      self.BindGameStart = nil
    end
    if self.OnBlindStart then
      self.LogicDriver.OnBlindStart:UnRegister(self.OnBlindStart)
      self.OnBlindStart = nil
    end
    if self.BindGameEnd then
      self.LogicDriver.OnGameEnded:UnRegister(self.BindGameEnd)
      self.BindGameEnd = nil
    end
  end
end

function c_UMG_Balatro_Run:OnShow()
  _SP.SPUtil.ShowMouseCursor(true, self.WidgetName)
  self.isUseNavigation = 2 == _SP.GameSettingSystem:GetCurrentInputDevice()
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
  end
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
  self.hasCardDrag = false
  self.isUseTarot = false
  if self.WidgetBP.Portrait.UMG_InputPrompt.ImageArrow then
    self.WidgetBP.Portrait.UMG_InputPrompt.ImageArrow:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  _SP.UIManager:AddSelfFocusObserverView(self.WidgetBP.CardPanel_Hand, self.WidgetBP.Btn_Confirm_1)
  self.WidgetBP.Tarot_CardSlot:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  self.WidgetBP.Portrait:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  self.WidgetBP.InteractionArea:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  self.WidgetBP.SW_Arrow:SetActiveWidgetIndex(0)
  self.UseCount = nil
  self.BindShowUpUMG = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.ShowNewHandLevelEvent, self, self.OnShowUpUMG)
  self.BindSetNewHand = _SP.DelegateEntry:RegisterMulticastCPPDelegate(self.WidgetBP.OnSetNewHandLevelEvent, self, self.OnSetNewHand)
  UE.USPUIFunctionLibrary.TriggerInvalidate()
  self.HandCardList = {}
  if not self.InteractionArea then
    self.InteractionArea = _SP.MakeClass(self.ParentSubModule.SubModuleConfig.InteractionAreaClass).New(self.ParentSubModule, self.WidgetBP.InteractionArea)
  end
  if not self.JokerCard then
    self.JokerCard = _SP.MakeClass(self.ParentSubModule.SubModuleConfig.JokerCardSlotClass).New(self.ParentSubModule, self.WidgetBP.Joker_CardSlot, self.WidgetBP)
  end
  if not self.TarotCard then
    self.TarotCard = _SP.MakeClass(self.ParentSubModule.SubModuleConfig.TarotCardSlotClass).New(self.ParentSubModule, self.WidgetBP.Tarot_CardSlot)
  end
  if not self.ViewHand then
    self.ViewHand = _SP.MakeClass(self.ParentSubModule.SubModuleConfig.ViewHandClass).New(self.ParentSubModule, self.WidgetBP.ViewHand)
  end
  self.WidgetBP.Btn_Play:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  self.WidgetBP.Btn_Confirm_1:SetVisibility(UE.ESlateVisibility.Collapsed)
  self.WidgetBP.Btn_Cancel_1:SetVisibility(UE.ESlateVisibility.Collapsed)
  self.WidgetBP.Btn_Confirm_1:WBPSetDisableNotHit(true)
  local InitialDiscards = self.ParentSubModule.SubModuleConfig.GameConstants.InitialDiscards or 4
  self:SetWidgetLuaBindingLocalizedText("Btn_Discard_Text_Info_Text", 1690000050, nil, InitialDiscards)
  local InitialHands = self.ParentSubModule.SubModuleConfig.GameConstants.InitialHands or 4
  self:SetWidgetLuaBindingLocalizedText("Btn_Play_Text_Info_Text", 1690000049, nil, InitialHands)
  self.WidgetBinding.Btn_Play_bDisable = true
  self.WidgetBinding.Btn_Discard_bDisable = true
  self.WidgetBinding.CP_Text_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.Text_Score_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.Calculation_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  self:SetWidgetLuaBindingLocalizedText("Calculation_Text_Chips_Text", 1690000027)
  self:SetWidgetLuaBindingLocalizedText("Calculation_Text_Mult_Text", 1690000028)
  self.WidgetBinding.Calculation_Text_Chips_RenderOpacity = 0.25
  self.WidgetBinding.Calculation_Text_Mult_RenderOpacity = 0.25
  self:SetWidgetLuaBindingLocalizedText("Text_ScoreTitle_Text", 1690000174)
  self.WidgetBinding.CP_PlayedCards_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.HB_Btn_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  self:SetWidgetLuaBindingLocalizedText("Portrait_Text_Score_Player_Text", 1690000048, nil, 0)
  self:SetWidgetLuaBindingLocalizedText("Tarot_CardSlot_Text_Full_Text", 1690000051)
  self:SetWidgetLuaBindingLocalizedText("Joker_CardSlot_Text_Full_Text", 1690000051)
  self:SetWidgetLuaBindingLocalizedText("Btn_Cancel_1_WBPText", 1690000091)
  self:SetWidgetLuaBindingLocalizedText("Btn_Confirm_1_Text_Info_Text", 1690000090)
  self.WidgetBinding.ViewHand_Visibility = UE.ESlateVisibility.Collapsed
  if self.WidgetBP.Portrait.Nightmare and self.WidgetBP.Portrait.Nightmare.Text_Nightmare then
    self.WidgetBP.Portrait.Nightmare.Text_Nightmare:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1690000159))
    local dataSystem = self.ParentSubModule.DataSystem
    local levelId = dataSystem:GetCurrentLevelId()
    local currentRound = dataSystem:GetCurrentRoundIndex() or 1
    local hellStart = 0
    if dataSystem.GetPVELevelRow then
      local levelRow = dataSystem:GetPVELevelRow(levelId)
      hellStart = levelRow and levelRow.HellStartRoundIndex or 0
    end
    if hellStart > 0 and currentRound >= hellStart then
      self.WidgetBP.Portrait.Nightmare:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    else
      self.WidgetBP.Portrait.Nightmare:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  end
  self.IsPressed = false
  self.handType = nil
  self.CurHandCardList = {}
  self.WidgetBP.Btn_Suit.SW_State:SetActiveWidgetIndex(1)
  self.WidgetBP.Btn_Sort.SW_Icon:SetActiveWidgetIndex(1)
  self:SetWidgetLuaBindingLocalizedText("Btn_Suit_Text_Info_Disable_Text", 1690000166)
  self:SetWidgetLuaBindingLocalizedText("Btn_Suit_Text_Info_Text", 1690000166)
  self.BindLanguageChanged = _SP.MultiLanguageManager:RegisterLanguageChangedDelegate(self, self.OnLanguageChanged)
  self.BindHandDragStart = _SP.DelegateEntry:RegisterCPPDelegate_IntParam(self.WidgetBP.CardPanel_Hand.OnCardDragStarted, self, self.OnCardDragStarted)
  self.BindHandDragOver = _SP.DelegateEntry:RegisterCPPDelegate_IntParam(self.WidgetBP.CardPanel_Hand.OnCardDragEnded, self, self.OnCardDragEnded)
  self.BindHideCardInfo = self.ParentSubModule:RegisterHideCardInfoDelegate(self, self.HideTips)
  self.WidgetBP.Joker_CardSlot.CardPanel_Joker.DragWidgetName = "Btn_Click"
  self.WidgetBP.Tarot_CardSlot.CardPanel_TarotCard.DragWidgetName = "None"
  self:ChooseHead()
  self.CurSortMode = self.GameController:GetSortMode()
  self.WidgetBP.CardPanel_Send:SetAutoSortMode(self.CurSortMode)
  self.WidgetBP.CardPanel_Hand:SetAutoSortMode(self.CurSortMode)
  local EndTime = self.WidgetBP.Play:GetEndTime()
  self:PlayAnimation("Play", EndTime, 1, UE.EUMGSequencePlayMode.Reverse)
  self:StopAllCalculationLevelAnims()
  self:OnShowCommonUI()
  self:_BindScoreAnimDirector()
  self:_BindBlindEndAnimDirector()
  self.PlayCardRoundIndex = 0
  self.bShowFinish = true
end

function c_UMG_Balatro_Run:ChooseHead()
  local PlayerInfo = _SP.NetWork:GetPlayerInfo()
  if PlayerInfo and PlayerInfo.gender then
    local index = PlayerInfo.gender == _SP.MsgEnum.EnmGender.ENM_GENDER_FEMALE and 0 or 1
    self.WidgetBP.Portrait.SW_Portrait:SetActiveWidgetIndex(index)
  end
end

function c_UMG_Balatro_Run:GetWidgetAnim(widget, key)
  if not widget or not key then
    return nil
  end
  local accessor = self.AnimRefs and self.AnimRefs[key]
  if not accessor then
    return nil
  end
  return accessor(widget)
end

function c_UMG_Balatro_Run:_BindScoreAnimDirector()
  if self._scoreAnim then
    return
  end
  local director = self.ParentSubModule and self.ParentSubModule.DataSystem and self.ParentSubModule.DataSystem.ScoreAnimDirector
  if not director then
    return
  end
  local ScoreAnimCls = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Controller/c_UMG_Balatro_ScoreAnim")
  local scoreAnim = ScoreAnimCls.New(self)
  scoreAnim:Bind(director)
  self._scoreAnim = scoreAnim
end

function c_UMG_Balatro_Run:_BindBlindEndAnimDirector()
  if self._blindEndAnim then
    return
  end
  local director = self.ParentSubModule and self.ParentSubModule.DataSystem and self.ParentSubModule.DataSystem.BlindEndAnimDirector
  if not director then
    return
  end
  local BlindEndAnimCls = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Controller/c_UMG_Balatro_BlindEndAnim")
  local blindEndAnim = BlindEndAnimCls.New(self)
  blindEndAnim:Bind(director)
  self._blindEndAnim = blindEndAnim
end

function c_UMG_Balatro_Run:OnCardDragStarted(DeleID, CardID)
  self.MoveCardIndex = 0
  if not CardID then
    return
  end
  self:HideTips()
  local CardData = self.WidgetBP.CardPanel_Hand:GetCardDataByID(CardID)
  if not CardData then
    return
  end
  self.MoveCardIndex = self.WidgetBP.CardPanel_Hand:GetIndexFromItem(CardData)
  if self.IsUseNavigation and CardData.EntryWidget and CardData.EntryWidget.Ol_Cursor then
    CardData.EntryWidget.Ol_Cursor:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
end

function c_UMG_Balatro_Run:OnCardDragEnded(DeleID, CardID)
  if not CardID then
    return
  end
  local CardData = self.WidgetBP.CardPanel_Hand:GetCardDataByID(CardID)
  if not CardData then
    return
  end
  if CardData.EntryWidget and CardData.EntryWidget.Ol_Cursor then
    CardData.EntryWidget.Ol_Cursor:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  local MoveCardIndex = self.WidgetBP.CardPanel_Hand:GetIndexFromItem(CardData)
  local index = self.Order[self.MoveCardIndex + 1]
  table.remove(self.Order, self.MoveCardIndex + 1)
  table.insert(self.Order, MoveCardIndex + 1, index)
  self.hasCardDrag = true
end

function c_UMG_Balatro_Run:OnHidden()
  _SP.SPUtil.ShowMouseCursor(false, self.WidgetName)
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
  end
  if self.BindLanguageChanged then
    _SP.MultiLanguageManager:UnRegisterLanguageChangedDelegate(self.BindLanguageChanged)
    self.BindLanguageChanged = nil
  end
  self.InputDeviceChangedHandle = nil
  if self._BindSendHandPhase then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._BindSendHandPhase)
    self._BindSendHandPhase = nil
  end
  self.WidgetBinding.ViewHand_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBP:StopAllAnimations()
  if self.BindShowUpUMG then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BindShowUpUMG)
    self.BindShowUpUMG = nil
  end
  if self.BindSetNewHand then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BindSetNewHand)
    self.BindSetNewHand = nil
  end
  if self.InteractionArea then
    self.InteractionArea:OnDestroy()
    self.InteractionArea = nil
  end
  if self.JokerCard then
    self.JokerCard:OnDestroy()
    self.JokerCard = nil
  end
  if self.TarotCard then
    self.TarotCard:OnDestroy()
    self.TarotCard = nil
  end
  if self.ViewHand then
    self.ViewHand:OnDestroy()
    self.ViewHand = nil
  end
  if self.BindHideCardInfo then
    self.ParentSubModule:UnRegisterHideCardInfoDelegate(self.BindHideCardInfo)
    self.BindHideCardInfo = nil
  end
  self.IsShowViewHand = false
  for _, v in pairs(self.BindPokerClicked) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.BindPokerClicked = {}
  for _, v in pairs(self.BindPokerPressed) do
    if v then
      _SP.DelegateEntry:UnRegisterCppDelegate(v)
    end
  end
  self.BindPokerPressed = {}
  for _, v in pairs(self.BindPokerReleased) do
    if v then
      _SP.DelegateEntry:UnRegisterCppDelegate(v)
    end
  end
  self.BindPokerReleased = {}
  for _, v in pairs(self.BindPlayCardsClicked) do
    _SP.DelegateEntry:UnRegisterCppDelegate(v)
  end
  self.BindPlayCardsClicked = {}
  if self.BindInitPoker then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindInitPoker)
    self.BindInitPoker = nil
  end
  if self.BindReleasePoker then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindReleasePoker)
    self.BindReleasePoker = nil
  end
  if self.BindInitPlayCards then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindInitPlayCards)
    self.BindInitPlayCards = nil
  end
  if self.BindInitSuit then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindInitSuit)
    self.BindInitSuit = nil
  end
  if self.BindInitNum then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindInitNum)
    self.BindInitNum = nil
  end
  if self.BindHandDragStart then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BindHandDragStart)
    self.BindHandDragStart = nil
  end
  if self.BindHandDragOver then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.BindHandDragOver)
    self.BindHandDragOver = nil
  end
  if self._BindFlyHandPhase then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._BindFlyHandPhase)
    self._BindFlyHandPhase = nil
  end
  self.hasGameStart = false
  self._PlayHandOnDone = nil
  self.WidgetBP.CardPanel_Hand:ClearItems()
  self.WidgetBP.CardPanel_Score:ClearItems()
  self.WidgetBP.CardPanel_ScoreDiscard:ClearItems()
  self.WidgetBP.CardPanel_HandDiscard:ClearItems()
  self.WidgetBP.Joker_CardSlot.CardPanel_Joker:ClearItems()
  self.WidgetBP.Tarot_CardSlot.CardPanel_TarotCard:ClearItems()
  self.HandCardTable = {}
  for _, btn in pairs(self.longPressBtns) do
    btn:Detach()
    btn:UnBindLongPressCallback()
    self.ParentSubModule:DestroyLongPressBtns(btn)
  end
  self.longPressBtns = {}
  self.JokerWidgets = {}
  if self._scoreAnim then
    self._scoreAnim:Destroy()
    self._scoreAnim = nil
  end
  if self._blindEndAnim then
    self._blindEndAnim:Destroy()
    self._blindEndAnim = nil
  end
  self._scoreLerpActive = false
  self._scoreLerpOnDone = nil
  self.bShowFinish = false
end

function c_UMG_Balatro_Run:OnGameStart(Controller)
  if not Controller then
    _SP.Logger.LogError("c_UMG_Balatro_Run:OnGameStart Controller is nil")
    return
  end
  self.hasGameStart = true
  self.GameController = Controller
  self.HandLvs = self.GameController:GetHandLevels() or {}
  self.AllDeckCardNum = self.GameController:GetDeckCardCount() or 0
  self.AllDeckCardNum = math.floor(self.AllDeckCardNum)
  self.BindMoneyChanged = self.GameController.OnMoneyChanged:Register(self, self.OnShowMoney)
  self.BindDiscardsRemainingChanged = self.GameController.OnDiscardsRemainingChanged:Register(self, self.OnShowDiscardsRemaining)
  self.BindJokerSlotsChanged = self.GameController.OnJokerSlotsChanged:Register(self, self.OnShowJokerCards)
  self.BindTarotSlotsChanged = self.GameController.OnConsumablesChanged:Register(self, self.OnShowTarotCards)
  self.BindDeckChanged = self.GameController.OnDeckChanged:Register(self, self.OnRefreshDeckCards)
end

function c_UMG_Balatro_Run:OnRefreshDeckCards()
  self.AllDeckCardNum = self.GameController:GetDeckCardCount() or 0
  self.AllDeckCardNum = math.floor(self.AllDeckCardNum)
  local HandCardNum = #self.HandCardList
  self.AllDeckCardNum = self.AllDeckCardNum + HandCardNum
end

function c_UMG_Balatro_Run:OnGameEnd()
  if self.GameController then
    if self.BindHandCardsChanged then
      self.GameController.OnHandCardsChanged:UnRegister(self.BindHandCardsChanged)
      self.BindHandCardsChanged = nil
    end
    if self.BindMoneyChanged then
      self.GameController.OnMoneyChanged:UnRegister(self.BindMoneyChanged)
      self.BindMoneyChanged = nil
    end
    if self.BindHandsRemainingChanged then
      self.GameController.OnHandsRemainingChanged:UnRegister(self.BindHandsRemainingChanged)
      self.BindHandsRemainingChanged = nil
    end
    if self.BindDiscardsRemainingChanged then
      self.GameController.OnDiscardsRemainingChanged:UnRegister(self.BindDiscardsRemainingChanged)
      self.BindDiscardsRemainingChanged = nil
    end
    if self.BindJokerSlotsChanged then
      self.GameController.OnJokerSlotsChanged:UnRegister(self.BindJokerSlotsChanged)
      self.BindJokerSlotsChanged = nil
    end
    if self.BindTarotSlotsChanged then
      self.GameController.OnConsumablesChanged:UnRegister(self.BindTarotSlotsChanged)
      self.BindTarotSlotsChanged = nil
    end
    if self.BindDeckChanged then
      self.GameController.OnDeckChanged:UnRegister(self.BindDeckChanged)
      self.BindDeckChanged = nil
    end
  end
  self.ViewModel:CloseWidget(self.WidgetName)
end

function c_UMG_Balatro_Run:OpenCurWidget()
  self.ViewModel:OpenWidget(self.WidgetName)
end

function c_UMG_Balatro_Run:OnShowCommonUI()
  self.WidgetBinding.Calculation_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  self.WidgetBinding.CP_Text_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.CP_Score_Visibility = UE.ESlateVisibility.Collapsed
  self:SetWidgetLuaBindingLocalizedText("Calculation_Text_Chips_Text", 1690000027)
  self:SetWidgetLuaBindingLocalizedText("Calculation_Text_Mult_Text", 1690000028)
  self.WidgetBinding.Calculation_Text_Chips_RenderOpacity = 0.25
  self.WidgetBinding.Calculation_Text_Mult_RenderOpacity = 0.25
  local JokerCardList = self.GameController:GetJokerSlots()
  local TarotCardList = self.GameController:GetConsumableSlots()
  local CurPlayerID = self.GameController:GetCurPlayerID() or 1
  local PlayerIconPath = self.ParentSubModule:GetCharacterIconByID(CurPlayerID)
  if PlayerIconPath then
    self.IconLoader:LoadIcon(PlayerIconPath, self, self.LoadPlayerIcon)
  end
  self.CardBackPath = self.ParentSubModule:GetCurCharacterCardBackByID(CurPlayerID)
  if self.CardBackPath then
    self.IconLoader:LoadIcon(self.CardBackPath, self, self.LoadCardBack)
  end
  self:OnShowPortrait()
  self:OnShowHandCards()
  self:OnShowJokerCards(JokerCardList)
  self:OnShowTarotCards(TarotCardList)
  self:StartActorAnimTimer()
end

function c_UMG_Balatro_Run:OnShowSendCards(HandCards)
  if #HandCards <= _SP.SPUtil.CountTableNum(self.CurHandCardList) then
    self:_OnPlaySendHandPhaseCompleted(_, _, HandCards, true)
    return
  end
  if self._BindSendHandPhase then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._BindSendHandPhase)
    self._BindSendHandPhase = nil
  end
  local SendTable = {}
  if _SP.SPUtil.CountTableNum(self.CurHandCardList) <= 0 then
    self._BindSendHandPhase = _SP.DelegateEntry:RegisterCPPDelegate_IntParam(self.WidgetBP.CardPanel_Send.OnPhaseCompleted, self, self._OnPlaySendHandPhaseCompleted, HandCards, false)
    for i = 1, #HandCards do
      local CardStruct = UE.FCardStruct()
      CardStruct.Suit = HandCards[i].Suit
      local Number = 1 == HandCards[i].Number and 14 or HandCards[i].Number
      CardStruct.Rank = Number
      CardStruct.BuffType = HandCards[i].BuffType or -1
      CardStruct.Edition = HandCards[i].Edition or -1
      SendTable[#SendTable + 1] = CardStruct
    end
    self.HandCardTable = self.WidgetBP.CardPanel_Send:SetListItems(SendTable):ToTable()
    for k, v in ipairs(self.HandCardTable) do
      if v.EntryWidget then
        self:OnShowCardInfo(k, v.EntryWidget, HandCards[k], v)
        v.EntryWidget.Card:SetRenderOpacity(0)
      end
    end
    local animScale = self:GetFlowAnimationScale()
    self.WidgetBP.CardPanel_Send:TransferItemsTo(self.HandCardTable, self.WidgetBP.CardPanel_Hand, UE.ECardPhase.Deal, animScale)
    self.ParentSubModule:DisableBalatroUIInput("Deal")
  else
    local AddCardList = {}
    local CurCardCounts = {}
    for _, card in pairs(self.CurHandCardList) do
      local key = card.Suit .. "|" .. tostring(card.Number) .. "|" .. tostring(card.BuffType)
      CurCardCounts[key] = (CurCardCounts[key] or 0) + 1
    end
    for k, card in ipairs(HandCards) do
      local key = card.Suit .. "|" .. tostring(card.Number) .. "|" .. tostring(card.BuffType)
      local remaining = CurCardCounts[key] or 0
      if remaining <= 0 then
        AddCardList[#AddCardList + 1] = k
        _SP.Logger.LogFormat("c_UMG_Balatro_Run:OnShowSendCards AddCard Suit:%s|Number:%s|k:%d", tostring(card.Suit), tostring(card.Number), k)
      else
        CurCardCounts[key] = remaining - 1
      end
    end
    for i = 1, #HandCards do
      local CardStruct = UE.FCardStruct()
      CardStruct.Suit = HandCards[i].Suit
      local Number = 1 == HandCards[i].Number and 14 or HandCards[i].Number
      CardStruct.Rank = Number
      CardStruct.BuffType = HandCards[i].BuffType or -1
      CardStruct.Edition = HandCards[i].Edition or -1
      SendTable[#SendTable + 1] = CardStruct
      _SP.Logger.Log("c_UMG_Balatro_Run:OnShowSendCards CardStruct Suit" .. CardStruct.Suit .. "|Number" .. CardStruct.Rank .. "|k" .. i)
    end
    local NewCardData = self.WidgetBP.CardPanel_Send:SetListItems(SendTable):ToTable()
    self._BindSendHandPhase = _SP.DelegateEntry:RegisterCPPDelegate_IntParam(self.WidgetBP.CardPanel_Send.OnPhaseCompleted, self, self._OnPlaySendHandPhaseCompleted, HandCards, false)
    for k, v in ipairs(NewCardData) do
      if v.EntryWidget then
        self:OnShowCardInfo(k, v.EntryWidget, HandCards[k], v)
        _SP.Logger.Log("c_UMG_Balatro_Run:OnShowSendCards ShowCard Suit" .. HandCards[k].Suit .. "|Number" .. HandCards[k].Number .. "|k" .. k)
        v.EntryWidget.Card:SetRenderOpacity(0)
      end
    end
    local SendCardTable = {}
    for k, v in ipairs(AddCardList) do
      SendCardTable[#SendCardTable + 1] = NewCardData[v]
      _SP.Logger.Log("c_UMG_Balatro_Run:OnShowSendCards AddCard Suit" .. HandCards[v].Suit .. "|Number" .. HandCards[v].Number .. "|k" .. v)
    end
    local animScale = self:GetFlowAnimationScale()
    self.WidgetBP.CardPanel_Send:TransferItemsTo(SendCardTable, self.WidgetBP.CardPanel_Hand, UE.ECardPhase.Deal, animScale)
    if self.hasCardDrag then
      self.hasCardDrag = false
      self.WidgetBP.CardPanel_Hand:SortCards(self.CurSortMode)
    end
    self.ParentSubModule:DisableBalatroUIInput("Deal")
  end
end

function c_UMG_Balatro_Run:_OnPlaySendHandPhaseCompleted(DeleID, CardPhase, HandCards, NeedRefresh)
  self.WidgetBP.CardPanel_Send:ClearItems()
  self.HandCardList = {}
  _SP.CopyTable(HandCards, self.HandCardList)
  self.CurHandCardList = {}
  _SP.DeepCopyTable(HandCards, self.CurHandCardList)
  self.ChooseCardList = {}
  local CardLen = #self.HandCardList
  for i = 1, CardLen do
    self.ChooseCardList[i] = false
  end
  self.Order = {}
  for i = 1, CardLen do
    self.Order[i] = i
  end
  local CardLenLimit = self.GameController:GetHandLimit() or 8
  CardLenLimit = math.floor(CardLenLimit)
  self.WidgetBinding.Text_HandCount_Text = CardLen .. "/" .. CardLenLimit
  self:OnCalculateScore()
  for _, v in pairs(self.BindPokerClicked) do
    if v then
      _SP.DelegateEntry:UnRegisterCppDelegate(v)
    end
  end
  self.BindPokerClicked = {}
  for _, v in pairs(self.BindPokerPressed) do
    if v then
      _SP.DelegateEntry:UnRegisterCppDelegate(v)
    end
  end
  self.BindPokerPressed = {}
  for _, v in pairs(self.BindPokerReleased) do
    if v then
      _SP.DelegateEntry:UnRegisterCppDelegate(v)
    end
  end
  self.BindPokerReleased = {}
  if NeedRefresh then
    local HandCardList = {}
    for i = 1, #self.HandCardList do
      local CardStruct = UE.FCardStruct()
      CardStruct.Suit = HandCards[i].Suit
      local Number = 1 == HandCards[i].Number and 14 or HandCards[i].Number
      CardStruct.Rank = Number
      CardStruct.BuffType = HandCards[i].BuffType or -1
      CardStruct.Edition = HandCards[i].Edition or -1
      HandCardList[#HandCardList + 1] = CardStruct
    end
    self.HandCardTable = self.WidgetBP.CardPanel_Hand:SetListItems(HandCardList):ToTable()
    for k, v in ipairs(self.HandCardTable) do
      if v.EntryWidget then
        self:OnShowCardInfo(k, v.EntryWidget, self.HandCardList[k], v)
        self:OnBindHandCard(k, v.EntryWidget, self.HandCardList[k], v)
      end
    end
  else
    self.HandCardTable = self.WidgetBP.CardPanel_Hand:GetListItems():ToTable()
    for k, v in ipairs(self.HandCardTable) do
      if v.EntryWidget then
        self:OnBindHandCard(k, v.EntryWidget, self.HandCardList[k], v)
      end
    end
    self.ParentSubModule:OnDiscardOver()
  end
  if self.isUseNavigation and self.HandCardTable and self.HandCardTable[1] then
    _SP.UIManager:SwitchFocus(self.HandCardTable[1].EntryWidget)
  end
  if CardPhase == UE.ECardPhase.Deal then
    _SP.Logger.LogFormat("c_UMG_Balatro_Run:_OnPlaySendHandPhaseCompleted EnableBalatroUIInput: CardPhase: %s", tostring(CardPhase))
    self.ParentSubModule:EnableBalatroUIInput("Deal")
  end
end

function c_UMG_Balatro_Run:OnShowHandCards(HandCardList)
  local HandCards = {}
  if not HandCardList or 0 == #HandCardList then
    HandCards = self.GameController:GetHandCards()
  else
    HandCards = HandCardList
  end
  if not HandCards or 0 == #HandCards then
    _SP.Logger.Log("c_UMG_Balatro_Run:OnShowHandCards HandCards is nil")
    return
  end
  self:OnShowDeckCards()
  self:OnShowCalculation()
  local SortText = 1 == self.CurSortMode and 1690000054 or 1690000055
  self:SetWidgetLuaBindingLocalizedText("Btn_Sort_Text_Info_Text", SortText)
  self:OnShowSendCards(HandCards)
end

function c_UMG_Balatro_Run:StartActorAnimTimer()
  local dataSystem = self.ParentSubModule and self.ParentSubModule.DataSystem
  local CountDown = _SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_BalatroConstConfig, "ActionCountdown")
  local ActionCount = _SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.C_BalatroConstConfig, "ActionCount")
  if dataSystem and dataSystem.StartDealCardTimer then
    dataSystem:StartDealCardTimer(tonumber(CountDown) or 10, tonumber(ActionCount) or 1)
  end
end

function c_UMG_Balatro_Run:OnShowCardInfo(Index, Widget, CardData_Lua, CardData_Cpp)
  local CardSuit = CardData_Lua.Suit or 1
  local CardRank = CardData_Lua.Number or 1
  local CardPath, CardIconName = self.ParentSubModule:OnGetConstCardPathBySuit(CardSuit)
  local CardIconPath = ""
  if CardPath and CardIconName then
    CardIconPath = CardPath .. CardIconName .. CardRankStr[CardRank] .. "." .. CardIconName .. CardRankStr[CardRank]
    self.IconLoader:SyncLoadIcon(CardIconPath, self, self.LoadCardIcon, Widget, true)
    self.IconLoader:SyncLoadIcon(self.CardBackPath, self, self.LoadCardBackIcon, Widget, true)
  end
  if Widget.FlyAnim_In then
    local FlyAnimEndTime = Widget.FlyAnim_In:GetEndTime()
    Widget:PlayAnimation(Widget.FlyAnim_In, FlyAnimEndTime)
  end
  if Widget.ClickAnimRe then
    Widget:PlayAnimation(Widget.ClickAnimRe)
  end
  if Widget.ResetCard then
    Widget:PlayAnimation(Widget.ResetCard)
  end
  local CardChipValue = CardData_Lua:GetCardChipValue()
  Widget.Bubble_Hand.Text_Basics_Num:SetText(_SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(1690000030), CardChipValue))
  Widget.Bubble_Hand.Text_Basics_Tips:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1690000027))
  Widget.Bubble_Hand:SetVisibility(UE.ESlateVisibility.Collapsed)
  Widget.Icon_Buff:SetVisibility(UE.ESlateVisibility.Collapsed)
  Widget.Icon_SilverLiquid:SetVisibility(UE.ESlateVisibility.Collapsed)
  Widget.Bubble_Hand.Buff:SetVisibility(UE.ESlateVisibility.Collapsed)
  Widget.Bubble_Hand.Foil:SetVisibility(UE.ESlateVisibility.Collapsed)
  Widget.Icon_Edition:SetVisibility(UE.ESlateVisibility.Collapsed)
  Widget.Bubble_Hand.Modifier_Sticker:SetVisibility(UE.ESlateVisibility.Collapsed)
  Widget.Bubble_Hand.Modifier_Foil:SetVisibility(UE.ESlateVisibility.Collapsed)
  Widget.Icon_Hand:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  Widget.Bubble_Hand.Img_Line:SetVisibility(UE.ESlateVisibility.Collapsed)
  local BuffType = CardData_Lua.BuffType
  local CardEdition = CardData_Lua.Edition or 0
  if CardEdition > 0 then
    Widget.Bubble_Hand.Img_Line:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    Widget.Icon_Edition:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    local EditionNameText = self.ParentSubModule:OnGetConstJokerEffectName(CardEdition - 1)
    Widget.Bubble_Hand.Foil:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    Widget.Bubble_Hand.Modifier_Foil.Text_Modifier:SetText(EditionNameText)
    Widget.Bubble_Hand.Modifier_Foil:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    local EditionValue, EditionText = self.ParentSubModule:GetCardTypeValue(CardEdition)
    if not EditionValue or not EditionText then
      _SP.Logger.LogError("c_UMG_Balatro_Run:OnShowCardInfo EditionValue or EditionText is nil JokerEdition:" .. CardEdition)
      return
    end
    Widget.Bubble_Hand.Text_Foil_Tips:SetText(_SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(EditionText), EditionValue))
    Widget.Bubble_Hand.Text_Foil_Num:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget.Bubble_Hand.Modifier_Foil.SW_Bg:SetActiveWidgetIndex(0)
    local BGMaterial = self.ParentSubModule:GetCardBGMaterial(CardEdition)
    if BGMaterial[2] then
      self.IconLoader:LoadIcon(BGMaterial[2], self, self.LoadBGMaterial, Widget, CardIconPath)
    end
  end
  if not BuffType and 0 == CardEdition then
    return
  end
  local BuffConfig = CardData_Lua:GetBuffConfig(BuffType)
  self:SetPokerBuff(BuffConfig, BuffType, Widget)
end

function c_UMG_Balatro_Run:SetPokerBuff(BuffConfig, BuffType, Widget)
  if not BuffConfig or 0 == _SP.SPUtil.CountTableNum(BuffConfig) then
    return
  end
  Widget.Bubble_Hand.Buff:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  Widget.Bubble_Hand.Gold:SetVisibility(UE.ESlateVisibility.Collapsed)
  Widget.Bubble_Hand.Others:SetVisibility(UE.ESlateVisibility.Collapsed)
  Widget.Bubble_Hand.Text_Desc_Tips:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  if BuffType == _SP.DataManager.DataEnumTypeConfig.EBalatroPorkerBuff.LuckyCard then
    local MultiChance = "2000=20"
    local MoneyChance = "700=20"
    if BuffConfig and BuffConfig.Param then
      MultiChance = BuffConfig.Param[1] or MultiChance
      MoneyChance = BuffConfig.Param[2] or MoneyChance
    end
    local multChance = tonumber(MultiChance:match("^(%d+)")) or 2000
    local multBonus = tonumber(MultiChance:match("=(%d+)")) or 20
    local moneyChance = tonumber(MoneyChance:match("^(%d+)")) or 700
    local moneyBonus = tonumber(MoneyChance:match("=(%d+)")) or 20
    local BuffDesc1 = _SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(BuffConfig.DescID[1]), multChance / 100, multBonus, moneyChance / 100, moneyBonus)
    Widget.Bubble_Hand.Text_Desc_Tips:SetText(BuffDesc1)
  else
    local BuffDesc = ""
    if BuffConfig.Param and BuffConfig.Param[1] then
      local packed = table.pack(table.unpack(BuffConfig.Param))
      local rounded = {}
      local index = 1
      for i = 1, packed.n do
        if not tonumber(packed[i]) then
          local result = _SP.SPUtil.split(packed[i], "=")
          for i, v in ipairs(result) do
            rounded[index] = self:_NumberFormat(tonumber(v))
            index = index + 1
          end
        else
          rounded[index] = self:_NumberFormat(tonumber(packed[i]))
          index = index + 1
        end
      end
      BuffDesc = _SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(BuffConfig.DescID[1]), table.unpack(rounded))
    else
      BuffDesc = _SP.MultiLanguageManager:GetLanguageTransData(BuffConfig.DescID[1])
    end
    Widget.Bubble_Hand.Text_Desc_Tips:SetText(BuffDesc)
  end
  local isStone = BuffType == _SP.DataManager.DataEnumTypeConfig.EBalatroPorkerBuff.StoneCard
  if not isStone then
    Widget.Bubble_Hand.Text_Basics_Tips:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    Widget.Bubble_Hand.Text_Basics_Num:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    Widget.Bubble_Hand.Text_Basics_Tips:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget.Bubble_Hand.Text_Basics_Num:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget.Bubble_Hand.Img_Line:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  local BuffName = BuffConfig.CaseName
  Widget.Bubble_Hand.Modifier_Sticker:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  Widget.Bubble_Hand.Modifier_Sticker.SW_Bg:SetActiveWidgetIndex(2)
  Widget.Bubble_Hand.Modifier_Sticker.Text_Modifier:SetText(_SP.MultiLanguageManager:GetLanguageTransData(BuffName))
  local BuffIcon = isStone and BuffConfig.MaterialPath or BuffConfig.BuffImgPath
  if isStone then
    Widget.Bubble_Hand.Img_Line:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget.Icon_SilverLiquid:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    local ImgWidgetM = Widget.Icon_SilverLiquid:GetDynamicMaterial()
    if ImgWidgetM then
      ImgWidgetM:SetScalarParameterValue("DissolveProgress", 1)
    end
  elseif BuffIcon then
    Widget.Bubble_Hand.Img_Line:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.IconLoader:LoadIcon(BuffIcon, self, self.LoadBuffIcon, Widget, isStone)
  end
end

function c_UMG_Balatro_Run:LoadBGMaterial(Image, Widget, CardIconPath)
  if not Image or not Widget then
    _SP.Logger.LogError("c_UMG_Balatro_Run:LoadBGMaterial Image is nil")
    return
  end
  Widget.Icon_Edition:SetBrushFromMaterial(Image)
  self.IconLoader:SyncLoadIcon(CardIconPath, self, self.LoadEditionCardIcon, Widget)
end

function c_UMG_Balatro_Run:OnBindHandCard(Index, Widget, CardData_Lua, CardData_Cpp)
  if self.BindPokerClicked[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindPokerClicked[Index])
    self.BindPokerClicked[Index] = nil
  end
  if self.BindPokerPressed[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindPokerPressed[Index])
    self.BindPokerPressed[Index] = nil
  end
  if self.BindPokerReleased[Index] then
    _SP.DelegateEntry:UnRegisterCppDelegate(self.BindPokerReleased[Index])
    self.BindPokerReleased[Index] = nil
  end
  self.BindPokerClicked[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Click.OnClicked, self, self.OnPokerClicked, Index, Widget, CardData_Cpp)
  self.BindPokerPressed[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Click.OnPressed, self, self.OnPokerPressed, Index, Widget, CardData_Cpp)
  self.BindPokerReleased[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Btn_Click.OnReleased, self, self.OnPokerReleased, Index, Widget, CardData_Cpp)
  local longPressBtn = self.longPressBtns[Index]
  if nil == longPressBtn then
    longPressBtn = self.ParentSubModule:CreateLongPressBtns(self)
    longPressBtn:Attach(Widget.Btn_Click)
    longPressBtn:BindLongPressCallback(self, self.OnItemLongPress, Index, Widget)
    self.longPressBtns[Index] = longPressBtn
  elseif longPressBtn:GetWidget() ~= Widget.Btn_Click then
    longPressBtn:Detach()
    longPressBtn:Attach(Widget.Btn_Click)
    longPressBtn:BindLongPressCallback(self, self.OnItemLongPress, Index, Widget)
  end
end

function c_UMG_Balatro_Run:LoadPlayerIcon(Image)
  if not Image then
    _SP.Logger.LogError("c_UMG_Balatro_Run:LoadPlayerIcon Image is nil")
    return
  end
  self.WidgetBP.Portrait.Icon_Opponent:SetBrushFromTexture(Image)
end

function c_UMG_Balatro_Run:LoadCardBack(Image)
  if not Image then
    _SP.Logger.LogError("c_UMG_Balatro_Run:LoadCardBack Image is nil")
    return
  end
  self.WidgetBP.Deck.Img_CardBack_Fx:SetBrushFromTexture(Image)
  self.WidgetBP.Deck.Img_CardBack_Fx_1:SetBrushFromTexture(Image)
  self.WidgetBP.Deck.Img_CardBack:SetBrushFromTexture(Image)
  self.WidgetBP.Deck.Img_Deck:SetBrushFromTexture(Image)
end

function c_UMG_Balatro_Run:LoadCardIcon(Image, Widget)
  if not Image or not Widget then
    _SP.Logger.LogError("c_UMG_Balatro_Run:LoadCardIcon Image is nil")
    return
  end
  local Mat = Widget.Icon_Hand:GetDynamicMaterial()
  if Mat then
    Mat:SetTextureParameterValue("BaseColorTexture", Image)
  end
end

function c_UMG_Balatro_Run:LoadCardBackIcon(Image, Widget)
  if not Image or not Widget then
    _SP.Logger.LogError("c_UMG_Balatro_Run:LoadCardBackIcon Image is nil")
    return
  end
  Widget.Icon_Hand_Back:SetBrushFromTexture(Image)
end

function c_UMG_Balatro_Run:LoadBuffIcon(Image, Widget, isStone)
  if not Image or not Widget then
    _SP.Logger.LogError("c_UMG_Balatro_Run:LoadBuffIcon Image is nil")
    return
  end
  Widget.Icon_Buff:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  if isStone then
  else
    local ImgWidgetM = Widget.Icon_Buff:GetDynamicMaterial()
    if ImgWidgetM then
      ImgWidgetM:SetTextureParameterValue("BaseColorTexture", Image)
      ImgWidgetM:SetScalarParameterValue("DissolveProgress", 1)
    end
  end
end

function c_UMG_Balatro_Run:LoadEditionCardIcon(Image, Widget)
  if not Image or not Widget then
    _SP.Logger.LogError("c_UMG_Balatro_Run:LoadEditionCardIcon Image is nil")
    return
  end
  local Mat = Widget.Icon_Edition:GetDynamicMaterial()
  if Mat then
    Mat:SetTextureParameterValue("BalatroTex", Image)
  end
end

function c_UMG_Balatro_Run:OnPokerPressed(DeleID, Index, Widget, CardData)
  if not Widget then
    _SP.Logger.LogError("c_UMG_Balatro_Run:OnPokerPressed Widget is nil")
    return
  end
  self.IsPressed = false
end

function c_UMG_Balatro_Run:OnPokerReleased(DeleID, Index, Widget, CardData)
  if not Widget then
    _SP.Logger.LogError("c_UMG_Balatro_Run:OnPokerReleased Widget is nil")
    return
  end
  if Widget.Bubble_Hand then
    Widget.Bubble_Hand:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  self.WidgetBP.CardPanel_Hand:ResetCardLayer(self.HandCardTable[Index])
end

function c_UMG_Balatro_Run:OnItemLongPress(Index, Widget)
  if self:IsGuideGuiding() then
    return
  end
  if not Widget then
    _SP.Logger.LogError("c_UMG_Balatro_Run:OnItemLongPress Widget is nil")
    return
  end
  self.IsPressed = true
  if Widget.Bubble_Hand then
    Widget.Bubble_Hand:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
  self.WidgetBP.CardPanel_Hand:SetCardTopLayer(self.HandCardTable[Index])
  if self.CurPressPokerIndex ~= Index then
    if self.CurPressPokerIndex then
      local LastWidget = self.HandCardTable[self.CurPressPokerIndex].EntryWidget
      if LastWidget and LastWidget.Bubble_Hand then
        self.WidgetBP.CardPanel_Hand:ResetCardLayer(self.HandCardTable[self.CurPressPokerIndex])
        LastWidget.Bubble_Hand:SetVisibility(UE.ESlateVisibility.Collapsed)
      end
    end
    self.CurPressPokerIndex = Index
  end
end

function c_UMG_Balatro_Run:OnPokerClicked(DeleID, Index, Widget, CardData)
  if not Widget then
    _SP.Logger.LogError("c_UMG_Balatro_Run:OnPokerClicked Widget is nil")
    return
  end
  if self.IsPressed then
    return
  end
  self:HideTips("PokerCard")
  local chooseNum = 0
  for i = 1, #self.ChooseCardList do
    if self.ChooseCardList[i] then
      chooseNum = chooseNum + 1
    end
  end
  if not self.ChooseCardList[Index] and chooseNum >= 5 then
    return
  end
  self.ChooseCardList[Index] = not self.ChooseCardList[Index]
  chooseNum = self.ChooseCardList[Index] and chooseNum + 1 or chooseNum - 1
  if self.isUseTarot then
    if self.UseCount and chooseNum > self.UseCount then
      self.WidgetBP.SW_Arrow:SetActiveWidgetIndex(1)
      self:PlayAnimation("ArrowHintAnim")
      self.WidgetBP.Btn_Confirm_1:WBPSetDisableNotHit(true)
    elseif self.UseCount and chooseNum <= self.UseCount and chooseNum > 0 then
      self.WidgetBP.Btn_Confirm_1:WBPSetDisableNotHit(false)
      self.WidgetBP.SW_Arrow:SetActiveWidgetIndex(0)
    else
      self.WidgetBP.Btn_Confirm_1:WBPSetDisableNotHit(true)
      self.WidgetBP.SW_Arrow:SetActiveWidgetIndex(0)
    end
    if chooseNum > 0 then
      self.WidgetBP.Btn_Suit.SW_State:SetActiveWidgetIndex(0)
    else
      self.WidgetBP.Btn_Suit.SW_State:SetActiveWidgetIndex(1)
    end
  end
  local isShowSpace = self.ChooseCardList[Index]
  if Widget.ClickAnim then
    if isShowSpace then
      Widget:PlayAnimation(Widget.ClickAnim)
    else
      Widget:PlayAnimationReverse(Widget.ClickAnim)
    end
  end
  if chooseNum > 0 then
    self.WidgetBinding.Btn_Play_bDisable = false
    if self.GameController:GetDiscardsRemaining() > 0 then
      self.WidgetBinding.Btn_Discard_bDisable = false
    else
      self.WidgetBinding.Btn_Discard_bDisable = true
    end
  else
    self.WidgetBinding.Btn_Play_bDisable = true
    self.WidgetBinding.Btn_Discard_bDisable = true
  end
  if not self.isUseTarot then
    self:OnCalculateScore()
  end
end

function c_UMG_Balatro_Run:OnCalculateScore()
  local chooseNum = 0
  for i = 1, #self.ChooseCardList do
    if self.ChooseCardList[i] then
      chooseNum = chooseNum + 1
    end
  end
  if 0 == chooseNum then
    self:SetWidgetLuaBindingLocalizedText("Calculation_Text_Chips_Text", 1690000027)
    self:SetWidgetLuaBindingLocalizedText("Calculation_Text_Mult_Text", 1690000028)
    self.WidgetBP.Btn_Suit.SW_State:SetActiveWidgetIndex(1)
    self:PlayAnimation("TypeAnim", 0, 1, UE.EUMGSequencePlayMode.Reverse)
    self.WidgetBinding.Text_Score_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.Calculation_Text_Chips_RenderOpacity = 0.25
    self.WidgetBinding.Calculation_Text_Mult_RenderOpacity = 0.25
    self.handType = nil
    return
  end
  self.WidgetBP.Btn_Suit.SW_State:SetActiveWidgetIndex(0)
  self.WidgetBinding.CP_Text_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  self.WidgetBinding.Text_Score_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  local ChooseCardList = {}
  for k, v in ipairs(self.ChooseCardList) do
    if v then
      table.insert(ChooseCardList, self.HandCardList[k])
    end
  end
  local handType, scoringCards, allHandTypes = self.HandRecognizer.RecognizeHand(self.ParentSubModule.SubModuleConfig, ChooseCardList, self.GameController:GetJokerSlots())
  if self.handType == handType then
    return
  end
  self.handType = handType
  self:PlayAnimation("TypeAnim")
  local handConfig = self.ParentSubModule:GetHandCfgs(handType)
  if handConfig then
    local handName = _SP.MultiLanguageManager:GetLanguageTransData(handConfig.CaseName)
    local handLv = self.HandLvs[handType] or 1
    local handLvText = _SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(1690000031), handLv)
    self.WidgetBinding.Text_Hand_Text = handName .. " " .. handLvText
    local baseChips = handConfig.Score + handConfig.GrowthScore * (handLv - 1)
    local baseMult = handConfig.Rate + handConfig.GrowthRate * (handLv - 1)
    self.WidgetBinding.Calculation_Text_Chips_Text = baseChips
    self.WidgetBinding.Calculation_Text_Mult_Text = baseMult
    self.WidgetBinding.Calculation_Text_Chips_RenderOpacity = 1
    self.WidgetBinding.Calculation_Text_Mult_RenderOpacity = 1
    self.WidgetBinding.Text_Score_Text = ""
  end
end

function c_UMG_Balatro_Run:OnShowPortrait()
  local TargetScore = self.GameController:GetTargetScore()
  local TotalScore = self.GameController:GetTotalScore() or 0
  self:OnShowDiscardsRemaining()
  self:OnShowHandsRemaining()
  self:OnShowMoney()
  self:OnShowRoundReward()
  local segmentInfo = self.ParentSubModule.DataSystem:GetCurrentRoundSegmentInfo()
  TargetScore = tostring(math.floor(TargetScore))
  TotalScore = tostring(math.floor(TotalScore))
  self:SetWidgetLuaBindingLocalizedText("Portrait_Text_Round_Text", 1690000105, nil, segmentInfo.segmentRound, segmentInfo.segmentTotal)
  self:SetWidgetLuaBindingLocalizedText("Portrait_Text_Score_Opponent_Text", 1690000047, nil, TargetScore)
  self:SetWidgetLuaBindingLocalizedText("Portrait_Text_Score_Player_Text", 1690000048, nil, TotalScore)
  self.WidgetBinding.Text_Score_Visibility = UE.ESlateVisibility.Collapsed
end

function c_UMG_Balatro_Run:OnShowScore(ScoreData)
  if not ScoreData or 0 == _SP.SPUtil.CountTableNum(ScoreData) then
    _SP.Logger.LogError("c_UMG_Balatro_Run:OnShowScore ScoreData is nil")
    return
  end
  self:ResetScoreGoalLevels()
  self.WidgetBinding.HB_Btn_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  local TotalScore = ScoreData.totalScore or 0
  self.DeltaScore = ScoreData.deltaScore or 0
  local TargetScore = ScoreData.targetScore or 0
  TargetScore = tostring(math.floor(TargetScore))
  TotalScore = tostring(math.floor(TotalScore))
  self:SetWidgetLuaBindingLocalizedText("Portrait_Text_Score_Opponent_Text", 1690000047, nil, TargetScore)
  self:SetWidgetLuaBindingLocalizedText("Portrait_Text_Score_Player_Text", 1690000048, nil, TotalScore)
  self:SetWidgetLuaBindingLocalizedText("Calculation_Text_Chips_Text", 1690000027)
  self:SetWidgetLuaBindingLocalizedText("Calculation_Text_Mult_Text", 1690000028)
  self.WidgetBinding.Text_Score_Visibility = UE.ESlateVisibility.Collapsed
end

function c_UMG_Balatro_Run:GetPlayedCardWidget(ItemIndex)
  local ScoreCardTable = self.WidgetBP.CardPanel_Score:GetListItems():ToTable()
  return self.WidgetBP.CardPanel_Score:GetEntryWidgetFromItem(ScoreCardTable[ItemIndex])
end

function c_UMG_Balatro_Run:GetHandCardWidget(ItemIndex)
  local HandCardTable = self.WidgetBP.CardPanel_Hand:GetListItems():ToTable()
  return self.WidgetBP.CardPanel_Hand:GetEntryWidgetFromItem(HandCardTable[ItemIndex])
end

function c_UMG_Balatro_Run:DiscardPlayedCards()
  local ScoreCardTable = self.WidgetBP.CardPanel_Score:GetListItems():ToTable()
  self:PlayAnimation("Play", 0, 1, UE.EUMGSequencePlayMode.Reverse)
  local animScale = self:GetFlowAnimationScale()
  self.WidgetBP.CardPanel_Score:TransferItemsTo(ScoreCardTable, self.WidgetBP.CardPanel_ScoreDiscard, UE.ECardPhase.Discard, animScale)
end

function c_UMG_Balatro_Run:CleanUpScoredList()
  self.WidgetBP.CardPanel_Score:ClearItems()
  self.WidgetBP.CardPanel_ScoreDiscard:ClearItems()
end

function c_UMG_Balatro_Run:OnShowMoney(MoneyData)
  if not self.InteractionArea then
    _SP.Logger.Log("c_UMG_Balatro_Run:OnShowMoney InteractionArea is nil")
    return
  end
  local CurMoneyData = {}
  if not MoneyData then
    CurMoneyData.currentMoney = self.GameController:GetMoney() or 0
    CurMoneyData.delta = 0
  else
    CurMoneyData.currentMoney = MoneyData.currentMoney or 0
    CurMoneyData.delta = MoneyData.delta or 0
  end
  self.InteractionArea:OnShowMoney(CurMoneyData)
end

function c_UMG_Balatro_Run:OnShowRoundReward()
  local CurRoundMoney = self.GameController:GetRoundReward()
  if CurRoundMoney > 0 then
    self.WidgetBinding.Portrait_Text_Currency_Text = CurRoundMoney
    self.WidgetBinding.Portrait_Currency_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  else
    self.WidgetBinding.Portrait_Currency_Visibility = UE.ESlateVisibility.Collapsed
  end
end

function c_UMG_Balatro_Run:OnShowHandsRemaining(HandsRemaining)
  local HandsRemaining = HandsRemaining
  HandsRemaining = HandsRemaining or self.GameController:GetHandsRemaining()
  HandsRemaining = math.floor(HandsRemaining)
  self.WidgetBinding.Btn_Play_Text_Info_Text = _SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(1690000049), HandsRemaining)
  local chooseNum = 0
  for i = 1, #self.ChooseCardList do
    if self.ChooseCardList[i] then
      chooseNum = chooseNum + 1
    end
  end
  if HandsRemaining > 0 and chooseNum > 0 then
    self.WidgetBinding.Btn_Play_bDisable = false
  else
    self.WidgetBinding.Btn_Play_bDisable = true
  end
end

function c_UMG_Balatro_Run:OnShowDiscardsRemaining(DiscardsRemaining)
  local DiscardsRemaining = DiscardsRemaining
  DiscardsRemaining = DiscardsRemaining or self.GameController:GetDiscardsRemaining()
  DiscardsRemaining = math.floor(DiscardsRemaining)
  if DiscardsRemaining > 0 then
    self:SetWidgetLuaBindingLocalizedText("Btn_Discard_Text_Info_Text", 1690000050, nil, DiscardsRemaining)
  else
    self:SetWidgetLuaBindingLocalizedText("Btn_Discard_Text_Info_Text", 1690000175, nil, 0)
  end
  local chooseNum = 0
  for i = 1, #self.ChooseCardList do
    if self.ChooseCardList[i] then
      chooseNum = chooseNum + 1
    end
  end
  if DiscardsRemaining > 0 and chooseNum > 0 then
    self.WidgetBinding.Btn_Discard_bDisable = false
  else
    self.WidgetBinding.Btn_Discard_bDisable = true
  end
end

function c_UMG_Balatro_Run:OnShowJokerCards(JokerCardList)
  if not self.JokerCard then
    _SP.Logger.Log("c_UMG_Balatro_Run:OnShowJokerCards JokerCard is nil")
    return
  end
  self.JokerCard:OnShowJokerCards(JokerCardList)
end

function c_UMG_Balatro_Run:OnShowTarotCards(TarotCardList)
  if not self.TarotCard then
    _SP.Logger.Log("c_UMG_Balatro_Run:OnShowTarotCards TarotCard is nil")
    return
  end
  self.TarotCard:OnShowTarotCards(TarotCardList)
end

function c_UMG_Balatro_Run:OnPlayHandCards(HandCards, ChooseCards, TarotType)
  if not HandCards or 0 == #HandCards then
    _SP.Logger.LogWarn("c_UMG_Balatro_Run:OnPlayHandCards HandCards is nil")
    return
  end
  if not ChooseCards or 0 == #ChooseCards then
    _SP.Logger.LogWarn("c_UMG_Balatro_Run:OnPlayHandCards ChooseCards is nil")
    return
  end
  self.WidgetBP.UMG_Balatro_TarotCard:PlayAnimation(self.WidgetBP.UMG_Balatro_TarotCard.TriggerAnim_Out)
  local OrigIndexToVisual = {}
  for visualIdx, origIdx in ipairs(self.Order) do
    OrigIndexToVisual[origIdx] = visualIdx
  end
  local isDestruct = false
  local animKey = "PokerCard.TarotChange"
  if TarotType and TarotType > 0 and TarotType == _SP.DataManager.DataEnumTypeConfig.EBalatroTarotType.TheDestruct then
    animKey = "PokerCard.Destruct"
    isDestruct = true
  end
  local HandCardTable = self.WidgetBP.CardPanel_Hand:GetListItems():ToTable()
  local Played = {}
  for _, origIdx in ipairs(ChooseCards) do
    if not Played[origIdx] then
      Played[origIdx] = true
      local visualIdx = OrigIndexToVisual[origIdx] or origIdx
      local Item = HandCardTable[visualIdx]
      if Item then
        local Widget = self.WidgetBP.CardPanel_Hand:GetEntryWidgetFromItem(Item)
        if Widget then
          local NewCardData = HandCards[origIdx]
          if not isDestruct and NewCardData then
            self:OnShowCardInfo(visualIdx, Widget, NewCardData, Item)
          end
          local anim = self:GetWidgetAnim(Widget, animKey)
          if anim then
            Widget:PlayAnimation(anim)
          end
        end
      end
    end
  end
end

function c_UMG_Balatro_Run:ChangeCardOver()
  self:PlayAnimation("ChangeAnim_Out")
  self.WidgetBP.UMG_Balatro_TarotCard:PlayAnimation(self.WidgetBP.UMG_Balatro_TarotCard.ResetAnim)
end

function c_UMG_Balatro_Run:PlayCardsUI(ChooseCardList, onDone)
  self.WidgetBinding.Btn_Discard_bDisable = true
  self.WidgetBinding.Btn_Play_bDisable = true
  local NeedToScore = {}
  for _, i in ipairs(ChooseCardList) do
    if self.HandCardTable[i] then
      self.HandCardTable[i].EntryWidget:PlayAnimation(self.HandCardTable[i].EntryWidget.ClickAnimRe)
      NeedToScore[#NeedToScore + 1] = self.HandCardTable[i]
      self.HandCardTable[i] = nil
    end
  end
  if self._BindFlyHandPhase then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._BindFlyHandPhase)
    self._BindFlyHandPhase = nil
  end
  self._PlayHandOnDone = onDone
  self._BindFlyHandPhase = _SP.DelegateEntry:RegisterCPPDelegate_IntParam(self.WidgetBP.CardPanel_Hand.OnPhaseCompleted, self, self._OnPlayHandPhaseCompleted)
  local animScale = self:GetFlowAnimationScale()
  self.WidgetBP.CardPanel_Hand:TransferItemsTo(NeedToScore, self.WidgetBP.CardPanel_Score, UE.ECardPhase.Play, animScale)
  self:PlayAnimation("Play")
  self.WidgetBinding.CP_PlayedCards_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  self.WidgetBinding.HB_Btn_Visibility = UE.ESlateVisibility.Collapsed
  self.handType = nil
  self.WidgetBP.Btn_Suit.SW_State:SetActiveWidgetIndex(1)
end

function c_UMG_Balatro_Run:_OnPlayHandPhaseCompleted(DelID, CardPhase, ChooseCardList, flowTable)
  if self._BindFlyHandPhase then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._BindFlyHandPhase)
    self._BindFlyHandPhase = nil
  end
  if CardPhase == UE.ECardPhase.Play then
    local onDone = self._PlayHandOnDone
    self._PlayHandOnDone = nil
    if onDone then
      onDone()
    end
  elseif CardPhase == UE.ECardPhase.Discard then
    if not flowTable then
      self.PlayCardRoundIndex = self.PlayCardRoundIndex + 1
    else
      flowTable.flow:OnStepFinish(flowTable.step_name)
    end
  end
  self.WidgetBP.CardPanel_HandDiscard:ClearItems()
end

function c_UMG_Balatro_Run:OnPlayResetDeck(flow, step_name)
  local animScale = self:GetFlowAnimationScale()
  self.WidgetBP.Deck:PlayAnimation(self.WidgetBP.Deck.ReplenishAnim, 0, 1, UE.EUMGSequencePlayMode.Forward, animScale)
end

function c_UMG_Balatro_Run:GetFlowAnimationScale()
  local dataSystem = self.ParentSubModule and self.ParentSubModule.DataSystem
  if not dataSystem then
    return 1
  end
  return dataSystem:GetFlowAnimationScale()
end

function c_UMG_Balatro_Run:OnShowPlayCards()
  if not self.PlayCards or 0 == #self.PlayCards then
    _SP.Logger.LogWarn("c_UMG_Balatro_Run:OnShowPlayCards PlayCards is nil")
    return
  end
  self.WidgetBinding.CP_PlayedCards_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  self.WidgetBinding.HB_Btn_Visibility = UE.ESlateVisibility.Collapsed
  self:PlayAnimation("Play")
end

local function _FormatPortraitScoreText(totalValue)
  return _SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(1690000048), totalValue)
end

local function _Lerp(a, b, t)
  return a + (b - a) * t
end

function c_UMG_Balatro_Run:PlayScoreAnimation(onDone)
  self:PlayAnimation("TypeAnim", 0, 1, UE.EUMGSequencePlayMode.Reverse)
  self.WidgetBinding.Calculation_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.CP_Score_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  self.WidgetBinding.Text_PlayScore_Text = "0"
  local StartWidget = self.WidgetBP.Text_PlayScore
  self.WidgetBP.SplineWidgetContaine:SetSplineStartAndEndPosition(StartWidget, 0.5, 0.5, 0, 0, self.WidgetBP.Portrait.Text_Score_Player, 0.5, 0.5, 0, 0)
  self:PlayAnimation("ScoreAnim_In")
  local ScoreData = self.GameController and self.GameController:GetRoundScoreData() or {}
  local deltaScore = ScoreData.deltaScore or 0
  local totalNow = self.GameController and self.GameController.GetTotalScore and self.GameController:GetTotalScore() or 0
  local oldTotal = totalNow - deltaScore
  if deltaScore <= 0 then
    if onDone then
      onDone()
    end
    return
  end
  self._scoreLerpDeltaScore = deltaScore
  self._scoreLerpOldTotal = oldTotal
  self._scoreLerpOnDone = onDone
  self._scoreLerpPhase = "Popup"
  self._scoreLerpElapsed = 0
  self._scoreLerpActive = true
end

function c_UMG_Balatro_Run:OnScoreLerpTick(dt)
  if not self._scoreLerpActive then
    return
  end
  local phase = self._scoreLerpPhase
  local delta = self._scoreLerpDeltaScore
  local oldTotal = self._scoreLerpOldTotal
  if "Popup" == phase then
    self._scoreLerpElapsed = self._scoreLerpElapsed + (dt or 0)
    local t = self._scoreLerpElapsed / POPUP_DURATION
    if t >= 1 then
      self.WidgetBinding.Text_PlayScore_Text = tostring(delta)
      self._scoreLerpPhase = "Pause"
      self._scoreLerpElapsed = 0
    else
      self.WidgetBinding.Text_PlayScore_Text = tostring(math.floor(_Lerp(0, delta, t)))
    end
  elseif "Pause" == phase then
    self._scoreLerpElapsed = self._scoreLerpElapsed + (dt or 0)
    if self._scoreLerpElapsed >= PAUSE_DURATION then
      if self.WidgetBP and self.WidgetBP.Portrait and self.WidgetBP.Portrait.ScoreAnim_Add then
        self._scoreLerpPhase = "Pause_Phase2"
        self.WidgetBP.Portrait:PlayAnimation(self.WidgetBP.Portrait.ScoreAnim_Add)
      else
        self._scoreLerpPhase = "Transfer"
      end
      self._scoreLerpElapsed = 0
    end
  elseif "Pause_Phase2" == phase then
    self._scoreLerpElapsed = self._scoreLerpElapsed + (dt or 0)
    if self._scoreLerpElapsed >= PAUSE_DURATION_PHASE2 then
      self._scoreLerpPhase = "Transfer"
      self._scoreLerpElapsed = 0
    end
  elseif "Transfer" == phase then
    self._scoreLerpElapsed = self._scoreLerpElapsed + (dt or 0)
    local t = self._scoreLerpElapsed / TRANSFER_DURATION
    if t >= 1 then
      self.WidgetBinding.Text_PlayScore_Text = "0"
      self.WidgetBinding.Portrait_Text_Score_Player_Text = _FormatPortraitScoreText(oldTotal + delta)
      self._scoreLerpPhase = "Done"
      self._scoreLerpElapsed = 0
    else
      local remaining = math.floor(_Lerp(delta, 0, t))
      local gained = delta - remaining
      self.WidgetBinding.Text_PlayScore_Text = tostring(remaining)
      self.WidgetBinding.Portrait_Text_Score_Player_Text = _FormatPortraitScoreText(oldTotal + gained)
    end
  elseif "Done" == phase then
    local cb = self._scoreLerpOnDone
    self._scoreLerpActive = false
    self._scoreLerpOnDone = nil
    if cb then
      cb()
    end
  end
end

function c_UMG_Balatro_Run:OnShowCalculation()
  self.WidgetBinding.Calculation_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  self.WidgetBinding.CP_Text_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.Calculation_Text_Chips_RenderOpacity = 0.25
  self.WidgetBinding.Calculation_Text_Mult_RenderOpacity = 0.25
end

function c_UMG_Balatro_Run:CleanupPlayedTable()
  self.WidgetBinding.CP_PlayedCards_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.Calculation_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.CP_Text_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.CP_Score_Visibility = UE.ESlateVisibility.Collapsed
end

function c_UMG_Balatro_Run:PlayCleanupTableAnim(onDone)
  _SP.Logger.LogFormat("[Balatro_BlindEnd] PlayCleanupTableAnim")
  self:CleanupPlayedTable()
  if onDone then
    onDone()
  end
end

function c_UMG_Balatro_Run:PlayBlindRewardAnim(goldDelta, onDone)
  _SP.Logger.LogFormat("[Balatro_BlindEnd] PlayBlindRewardAnim goldDelta=%s", tostring(goldDelta))
  if onDone then
    onDone()
  end
end

function c_UMG_Balatro_Run:DiscardUI(ChooseCardList)
  self.WidgetBinding.Btn_Discard_bDisable = true
  self.WidgetBinding.Btn_Play_bDisable = true
  local CardIndexList = {}
  for i = 1, #ChooseCardList do
    self.ChooseCardList[ChooseCardList[i]] = true
  end
  local ChooseCardTable = {}
  for k, v in ipairs(self.HandCardTable) do
    if self.ChooseCardList[k] and v and v.EntryWidget then
      local Widget = v.EntryWidget
      if Widget and Widget.ClickAnimRe then
        Widget:PlayAnimation(Widget.ClickAnimRe)
        ChooseCardTable[#ChooseCardTable + 1] = v
      end
    end
  end
  for i, v in ipairs(self.ChooseCardList) do
    self.ChooseCardList[i] = false
  end
  if self._BindFlyHandPhase then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._BindFlyHandPhase)
    self._BindFlyHandPhase = nil
  end
  self._BindFlyHandPhase = _SP.DelegateEntry:RegisterCPPDelegate_IntParam(self.WidgetBP.CardPanel_Hand.OnPhaseCompleted, self, self._OnPlayHandPhaseCompleted, ChooseCardList)
  local animScale = self:GetFlowAnimationScale()
  self.WidgetBP.CardPanel_Hand:TransferItemsTo(ChooseCardTable, self.WidgetBP.CardPanel_HandDiscard, UE.ECardPhase.Discard, animScale)
end

function c_UMG_Balatro_Run:OnShowDeckCards()
  local DeckNum = self.GameController:GetDeckCardCount()
  if not DeckNum then
    _SP.Logger.LogWarn("c_UMG_Balatro_Run:OnShowDeckCards DeckList is nil")
    return
  end
  local AllDeckCardNum = self.GameController:GetAllDeckCardsCount()
  AllDeckCardNum = AllDeckCardNum or DeckNum + #self.HandCardList
  DeckNum = math.floor(DeckNum)
  self.WidgetBinding.Deck_Text_Count_Text = _SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(1690000079), DeckNum, AllDeckCardNum)
  self.DeckCards = self.GameController:GetDeckCards()
  self.ViewHand:OnShowViewHandCards()
end

function c_UMG_Balatro_Run:OnInitSuit(DelegateID, Index, Widget)
  if not Widget then
    _SP.Logger.LogError("c_UMG_Balatro_Run:OnInitSuit Widget is nil")
    return
  end
  Index = Index + 1
  local CardSuit = self.ParentSubModule:OnGetConstPokerIconName(Index)
  Widget.Text_Type:SetText(tostring(CardSuit))
  local Count = self.GameController:GetDeckSuitCount(Index)
  Widget.Text_Count:SetText(Count)
end

function c_UMG_Balatro_Run:OnInitNum(DelegateID, Index, Widget)
  if not Widget then
    _SP.Logger.LogError("c_UMG_Balatro_Run:OnInitNum Widget is nil")
    return
  end
  Index = Index + 1
  Widget.Text_Rank:SetText(CardRankStr[Index])
  local Count = self.GameController:GetDeckNumberCount(Index)
  Widget.Text_Count:SetText(Count)
end

function c_UMG_Balatro_Run:HideTips(CardType)
  if not CardType then
    self:HideJokerTips()
    self:HideTarotTips()
    self:HideHandTips()
  elseif CardTypes[CardType] == CardTypes.JokerCard then
    self:HideTarotTips()
    self:HideHandTips()
  elseif CardTypes[CardType] == CardTypes.TarotCard then
    self:HideJokerTips()
    self:HideHandTips()
  elseif CardTypes[CardType] == CardTypes.PokerCard then
    self:HideJokerTips()
    self:HideTarotTips()
  end
  if self.ViewHand then
    self.ViewHand:SwitchVisibility(false)
    self.IsShowViewHand = false
  end
end

function c_UMG_Balatro_Run:HideJokerTips()
  if not self.JokerCard then
    _SP.Logger.LogWarn("c_UMG_Balatro_Run:HideJokerTips JokerCard is nil")
    return
  end
  self.JokerCard:OnHideJoker()
end

function c_UMG_Balatro_Run:HideTarotTips()
  if not self.TarotCard then
    _SP.Logger.LogWarn("c_UMG_Balatro_Run:HideTarotTips TarotCard is nil")
    return
  end
  self.TarotCard:OnHideTarot()
end

function c_UMG_Balatro_Run:HideHandTips()
  if not self.HandCardTable then
    _SP.Logger.LogWarn("c_UMG_Balatro_Run:HideHandTips HandCardTable is nil")
    return
  end
  for _, v in ipairs(self.HandCardTable) do
    if v and v.EntryWidget then
      local Widget = v.EntryWidget
      Widget.Bubble_Hand:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  end
end

function c_UMG_Balatro_Run:OnCardFlyOut(flow, step_name)
  local HandCardList = self.WidgetBP.CardPanel_Hand:GetListItems():ToTable()
  if 0 == #HandCardList then
    flow:OnStepFinish(step_name)
    return
  end
  if self._BindFlyHandPhase then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self._BindFlyHandPhase)
    self._BindFlyHandPhase = nil
  end
  local flowTable = {flow = flow, step_name = step_name}
  self._BindFlyHandPhase = _SP.DelegateEntry:RegisterCPPDelegate_IntParam(self.WidgetBP.CardPanel_Hand.OnPhaseCompleted, self, self._OnPlayHandPhaseCompleted, {}, flowTable)
  local animScale = self:GetFlowAnimationScale()
  self.WidgetBP.CardPanel_Hand:TransferItemsTo(HandCardList, self.WidgetBP.CardPanel_HandDiscard, UE.ECardPhase.Discard, animScale)
end

function c_UMG_Balatro_Run:OnHandLevelUp(handTypeEnum, addLevel, _PlaybackSpeed)
  self.HandTypeEnum = handTypeEnum
  self:PlayAnimation("LevelUpAnim", 0, 1, UE.EUMGSequencePlayMode.Forward, _PlaybackSpeed, false)
end

function c_UMG_Balatro_Run:GetHandLevelUpAnim()
  return self.WidgetBP.LevelUpAnim
end

function c_UMG_Balatro_Run:OnShowUpUMG()
  self.WidgetBP.UMG_Upgrade:PlayAnimation("LevelUp_In")
end

function c_UMG_Balatro_Run:OnSetNewHand()
  if not self.HandTypeEnum then
    _SP.Logger.LogWarn("c_UMG_Balatro_Run:OnSetNewHand HandTypeEnum is nil")
    return
  end
  local handConfig = self.ParentSubModule:GetHandCfgs(self.HandTypeEnum)
  if handConfig then
    local handName = _SP.MultiLanguageManager:GetLanguageTransData(handConfig.CaseName)
    local handLv = self.ParentSubModule:GetHandLevel(self.HandTypeEnum)
    local handLvText = _SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(1690000031), handLv)
    self.WidgetBinding.Text_Hand_Text = handName .. " " .. handLvText
    local baseChips = handConfig.Score + handConfig.GrowthScore * (handLv - 1)
    local baseMult = handConfig.Rate + handConfig.GrowthRate * (handLv - 1)
    self.WidgetBinding.Calculation_Text_Chips_Text = baseChips
    self.WidgetBinding.Calculation_Text_Mult_Text = baseMult
    self.WidgetBinding.Text_Level_Text = handName .. " " .. handLvText
  end
end

function c_UMG_Balatro_Run:UseTarot(TarotConfig)
  if TarotConfig and TarotConfig.DescID ~= nil then
    local chooseNum = 0
    for i = 1, #self.ChooseCardList do
      if self.ChooseCardList[i] then
        chooseNum = chooseNum + 1
      end
    end
    if 0 ~= chooseNum then
      for k, v in ipairs(self.HandCardTable) do
        if self.ChooseCardList[k] and v and v.EntryWidget then
          local Widget = v.EntryWidget
          if Widget and Widget.ClickAnim then
            Widget:PlayAnimationReverse(Widget.ClickAnim)
          end
        end
      end
      for i = 1, #self.ChooseCardList do
        self.ChooseCardList[i] = false
      end
    end
    self:SetWidgetLuaBindingLocalizedText("Calculation_Text_Chips_Text", 1690000027)
    self:SetWidgetLuaBindingLocalizedText("Calculation_Text_Mult_Text", 1690000028)
    self.WidgetBinding.Text_Score_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBinding.Calculation_Text_Chips_RenderOpacity = 0.25
    self.WidgetBinding.Calculation_Text_Mult_RenderOpacity = 0.25
    self.WidgetBinding.CP_Text_Visibility = UE.ESlateVisibility.Collapsed
    self.WidgetBP.Btn_Suit.SW_State:SetActiveWidgetIndex(1)
    self.WidgetBP.UMG_Balatro_TarotCard.Bubble_Card:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.UseCount = TarotConfig.UseCount or 1
    if TarotConfig.DescImgPath and TarotConfig.DescImgPath ~= "" then
      self.IconLoader:LoadIcon(TarotConfig.DescImgPath, self, self.LoadTarotIcon)
    end
    self:SetWidgetLuaBindingLocalizedText("Text_SelectHint_Text", TarotConfig.DescID, nil, self.UseCount)
    self.WidgetBP.SW_Arrow:SetActiveWidgetIndex(0)
    self:PlayAnimation("ChangeAnim_In")
    self.isUseTarot = true
    self.WidgetBP.Btn_Play:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.WidgetBP.Btn_Confirm_1:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBP.Btn_Cancel_1:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBP.Btn_Confirm_1:WBPSetDisableNotHit(true)
    self:OnCancelJokerClick(true)
    if self.IsUseNavigation then
      _SP.UIManager:AddSelfFocusObserverView(self.WidgetBP.CardPanel_Hand, self.WidgetBP.Btn_Play, self.WidgetBP.Tarot_CardSlot, self.WidgetBP.InteractionArea, self.WidgetBP.Tarot_CardSlot, self.WidgetBP.Portrait)
      _SP.UIManager:RemoveSelfFocusObserverView(self.WidgetBP.CardPanel_Hand, self.WidgetBP.Btn_Confirm_1)
      self.WidgetBP.Tarot_CardSlot:SetVisibility(UE.ESlateVisibility.Collapsed)
      self.WidgetBP.Portrait:SetVisibility(UE.ESlateVisibility.Collapsed)
      self.WidgetBP.InteractionArea:SetVisibility(UE.ESlateVisibility.Collapsed)
      _SP.UIManager:SwitchFocus(self.WidgetBP.CardPanel_Hand)
    end
  end
end

function c_UMG_Balatro_Run:LoadTarotIcon(Image)
  if Image then
    local IconWidget = self.WidgetBP.UMG_Balatro_TarotCard.Icon_Tarot:GetDynamicMaterial()
    if IconWidget then
      IconWidget:SetTextureParameterValue("BaseColorTexture", Image)
    end
  end
end

function c_UMG_Balatro_Run:BindEvent_Portrait_Btn_View_OnClicked()
  local isShowPause = self.ParentSubModule and self.ParentSubModule:GetIsShowPauseUI()
  if isShowPause then
    return
  end
  self.ViewModel:CloseWidget(self.WidgetName)
  self.ViewModel:OpenWidget("UMG_Balatro_PhotoUI")
  if self.LogicDriver then
    self.LogicDriver:Dealer_EnterObserve()
  end
end

function c_UMG_Balatro_Run:BindEvent_Btn_Discard_ButtonClickedEvent()
  if not self.ChooseCardList or 0 == #self.ChooseCardList or self.GameController:GetDiscardsRemaining() <= 0 then
    _SP.Logger.LogWarn("c_UMG_Balatro_Run:BindEvent_Btn_Discard_ButtonClickedEvent ChooseCardList is nil or DiscardsRemaining is less than or equal to zero")
    return
  end
  self:HideTips()
  local chooseNum = 0
  for i = 1, #self.ChooseCardList do
    if self.ChooseCardList[i] then
      chooseNum = chooseNum + 1
    end
  end
  if 0 == chooseNum then
    return
  end
  local ChooseCardList = {}
  for i = 1, #self.ChooseCardList do
    if self.ChooseCardList[i] then
      table.insert(ChooseCardList, i)
      self.ChooseCardList[i] = false
      self.CurHandCardList[i] = nil
    end
  end
  self.ParentSubModule:DiscardCards(ChooseCardList)
end

function c_UMG_Balatro_Run:BindEvent_Btn_Sort_Btn_ClickArea_OnClicked()
  local isShowPause = self.ParentSubModule and self.ParentSubModule:GetIsShowPauseUI()
  if isShowPause then
    return
  end
  self:HideTips()
  _SP.Logger.LogFormat("c_UMG_Balatro_Run:BindEvent_Btn_Sort_Btn_ClickArea_OnClicked")
  if not self.ParentSubModule:GetEnableBalatroUIInput() then
    _SP.Logger.LogFormat("c_UMG_Balatro_Run:BindEvent_Btn_Sort_Btn_ClickArea_OnClicked GetEnableBalatroUIInput is disabled")
    return
  end
  self.CurSortMode = self.CurSortMode % 2 + 1
  local HandCards = self.GameController:SortHandCards(self.CurSortMode)
  self.WidgetBP.CardPanel_Send:SetAutoSortMode(self.CurSortMode)
  self.WidgetBP.CardPanel_Hand:SetAutoSortMode(self.CurSortMode)
  self:OnShowHandCards(HandCards)
  _SP.AudioUtil.PlayAudioAt2DSync(250558)
end

function c_UMG_Balatro_Run:BindEvent_Btn_Suit_Btn_ClickArea_OnClicked()
  self:HideTips()
  if not self.ChooseCardList or 0 == #self.ChooseCardList then
    return
  end
  local chooseNum = 0
  for i = 1, #self.ChooseCardList do
    if self.ChooseCardList[i] then
      chooseNum = chooseNum + 1
    end
  end
  if 0 == chooseNum then
    return
  end
  for k, v in ipairs(self.HandCardTable) do
    if self.ChooseCardList[k] and v and v.EntryWidget then
      local Widget = v.EntryWidget
      if Widget and Widget.ClickAnim then
        Widget:PlayAnimationReverse(Widget.ClickAnim)
      end
    end
  end
  for i = 1, #self.ChooseCardList do
    self.ChooseCardList[i] = false
  end
  self.WidgetBinding.Btn_Play_bDisable = true
  self.WidgetBinding.Btn_Discard_bDisable = true
  self:OnCalculateScore()
end

function c_UMG_Balatro_Run:BindEvent_Deck_Btn_View_OnClicked()
  local isShowPause = self.ParentSubModule and self.ParentSubModule:GetIsShowPauseUI()
  if isShowPause then
    return
  end
  self:HideJokerTips()
  self:HideTarotTips()
  self:HideHandTips()
  self.IsShowViewHand = not self.IsShowViewHand
  if self.IsShowViewHand then
    self.WidgetBinding.ViewHand_Visibility = UE.ESlateVisibility.HitTestInvisible
  end
  if self.ViewHand then
    self.ViewHand:SwitchVisibility()
  end
end

function c_UMG_Balatro_Run:BindEvent_Btn_Click_HideTips_OnClicked()
  self:HideTips()
end

function c_UMG_Balatro_Run:BindEvent_Btn_Play_ButtonClickedEvent()
  local isShowPause = self.ParentSubModule and self.ParentSubModule:GetIsShowPauseUI()
  if isShowPause then
    return
  end
  if not self.ChooseCardList or 0 == #self.ChooseCardList then
    _SP.Logger.LogWarn("c_UMG_Balatro_Run:BindEvent_Btn_Play_ButtonClickedEvent ChooseCardList is nil")
    return
  end
  self:HideTips()
  local ChooseCardList = {}
  for i = 1, #self.ChooseCardList do
    if self.ChooseCardList[i] then
      table.insert(ChooseCardList, i)
      self.ChooseCardList[i] = false
      self.CurHandCardList[i] = nil
    end
  end
  local CardIndexList = {}
  for i = 1, #self.Order do
    for j = 1, #ChooseCardList do
      if ChooseCardList[j] == self.Order[i] then
        table.insert(CardIndexList, self.Order[i])
      end
    end
  end
  self.PlayCardRoundIndex = self.PlayCardRoundIndex + 1
  self.ParentSubModule:PlayCards(CardIndexList)
end

function c_UMG_Balatro_Run:OnCancelJokerClick(isUseTarot)
  self.JokerCard:OnCancelJokerClick(isUseTarot)
end

function c_UMG_Balatro_Run:BindEvent_Btn_Confirm_1_ButtonClickedEvent()
  self:HideTips()
  local ChooseNum = 0
  local ChooseCardList = {}
  for i = 1, #self.ChooseCardList do
    if self.ChooseCardList[i] then
      ChooseNum = ChooseNum + 1
      table.insert(ChooseCardList, i)
    end
  end
  if 0 == ChooseNum then
    _SP.Logger.LogWarn("c_UMG_Balatro_Run:BindEvent_Btn_Confirm_1_ButtonClickedEvent ChooseCardList is nil")
    return
  end
  if self.UseCount and ChooseNum > self.UseCount then
    _SP.Logger.Log("c_UMG_Balatro_UsageSelection:BindEvent_Btn_Confirm_ButtonClickedEvent ChooseCardList count is more than UseCount")
    return
  end
  local CardIndexList = {}
  for i = 1, #self.Order do
    for j = 1, #ChooseCardList do
      if ChooseCardList[j] == self.Order[i] then
        table.insert(CardIndexList, self.Order[i])
      end
    end
  end
  self.UseCount = nil
  self.ParentSubModule:BalatroUseItem(CardIndexList)
  if self.IsUseNavigation then
    _SP.UIManager:SetCurrentNavigationChild(self.WidgetBP, self.WidgetBP.Content, false)
    _SP.UIManager:RemoveSelfFocusObserverView(self.WidgetBP.CardPanel_Hand, self.WidgetBP.Btn_Play, self.WidgetBP.Tarot_CardSlot, self.WidgetBP.InteractionArea, self.WidgetBP.Tarot_CardSlot, self.WidgetBP.Portrait)
    _SP.UIManager:AddSelfFocusObserverView(self.WidgetBP.CardPanel_Hand, self.WidgetBP.Btn_Confirm_1)
    self.WidgetBP.Tarot_CardSlot:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBP.Portrait:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBP.InteractionArea:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
  self.isUseTarot = false
  self.WidgetBP.Btn_Play:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  self.WidgetBP.Btn_Confirm_1:SetVisibility(UE.ESlateVisibility.Collapsed)
  self.WidgetBP.Btn_Cancel_1:SetVisibility(UE.ESlateVisibility.Collapsed)
  self:OnCancelJokerClick(false)
end

function c_UMG_Balatro_Run:BindEvent_Btn_Cancel_1_ButtonClickedEvent()
  if self.isClosed then
    return
  end
  for i = 1, #self.ChooseCardList do
    if self.ChooseCardList[i] then
      self.HandCardTable[i].EntryWidget:PlayAnimationReverse(self.HandCardTable[i].EntryWidget.ClickAnim)
      self.ChooseCardList[i] = false
    end
  end
  self:PlayAnimation("ChangeAnim_Out")
  self.isClosed = true
  if self.IsUseNavigation then
    _SP.UIManager:RemoveSelfFocusObserverView(self.WidgetBP.CardPanel_Hand, self.WidgetBP.Btn_Play, self.WidgetBP.Tarot_CardSlot, self.WidgetBP.InteractionArea, self.WidgetBP.Tarot_CardSlot, self.WidgetBP.Portrait)
    _SP.UIManager:AddSelfFocusObserverView(self.WidgetBP.CardPanel_Hand, self.WidgetBP.Btn_Confirm_1)
    self.WidgetBP.Tarot_CardSlot:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBP.Portrait:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBP.InteractionArea:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
  self.WidgetBP.Btn_Play:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  self.WidgetBP.Btn_Confirm_1:SetVisibility(UE.ESlateVisibility.Collapsed)
  self.WidgetBP.Btn_Cancel_1:SetVisibility(UE.ESlateVisibility.Collapsed)
  self.WidgetBP.Btn_Suit.SW_State:SetActiveWidgetIndex(1)
  self:OnCancelJokerClick(false)
  self.WidgetBP.Btn_Confirm_1:WBPSetDisableNotHit(true)
  self.TarotCard:NotUseTarot()
end

function c_UMG_Balatro_Run:ChangeAnim_Out_OnAnimationEnd()
  self.isUseTarot = false
  self.isClosed = false
end

function c_UMG_Balatro_Run:BindEvent_Btn_Click_Role_OnClicked()
  local DataSystem = self.ParentSubModule and self.ParentSubModule.DataSystem
  if not DataSystem then
    _SP.Logger.LogError("c_UMG_Balatro_Run:BindEvent_Btn_Click_Role_OnClicked DataSystem is nil")
    return
  end
  DataSystem:TryDealerInteractCard()
end

function c_UMG_Balatro_Run:InitInputPrompt()
  self:SetWidgetLuaBindingValue("Btn_Sort_UMG_InputPrompt_WBPText", _SP.MultiLanguageManager:GetLanguageTransData(1000001007))
  self:SetWidgetLuaBindingValue("Btn_Suit_UMG_InputPrompt_WBPText", _SP.MultiLanguageManager:GetLanguageTransData(1000001005))
  self:SetWidgetLuaBindingValue("Btn_Play_Key_Console_WBPText", _SP.MultiLanguageManager:GetLanguageTransData(1000001004))
  self:SetWidgetLuaBindingValue("Btn_Discard_Key_Console_WBPText", _SP.MultiLanguageManager:GetLanguageTransData(1000001003))
  self:SetWidgetLuaBindingValue("Btn_Confirm_1_Key_Console_WBPText", _SP.MultiLanguageManager:GetLanguageTransData(1000001004))
  self:SetWidgetLuaBindingValue("Btn_Cancel_1_Key_Console_WBPText", _SP.MultiLanguageManager:GetLanguageTransData(1000001002))
end

function c_UMG_Balatro_Run:OnInputDeviceChanged(InputDeviceType)
  if 2 == InputDeviceType then
    self.IsUseNavigation = true
    _SP.UIManager:SetCurrentNavigationChild(self.WidgetBP, self.WidgetBP.Content, false)
    if self.isUseTarot then
      _SP.UIManager:AddSelfFocusObserverView(self.WidgetBP.CardPanel_Hand, self.WidgetBP.Btn_Play, self.WidgetBP.Tarot_CardSlot, self.WidgetBP.InteractionArea, self.WidgetBP.Tarot_CardSlot, self.WidgetBP.Portrait)
      _SP.UIManager:RemoveSelfFocusObserverView(self.WidgetBP.CardPanel_Hand, self.WidgetBP.Btn_Confirm_1)
      self.WidgetBP.Tarot_CardSlot:SetVisibility(UE.ESlateVisibility.Collapsed)
      self.WidgetBP.Portrait:SetVisibility(UE.ESlateVisibility.Collapsed)
      self.WidgetBP.InteractionArea:SetVisibility(UE.ESlateVisibility.Collapsed)
    else
      _SP.UIManager:RemoveSelfFocusObserverView(self.WidgetBP.CardPanel_Hand, self.WidgetBP.Btn_Play, self.WidgetBP.Tarot_CardSlot, self.WidgetBP.InteractionArea, self.WidgetBP.Tarot_CardSlot, self.WidgetBP.Portrait)
      _SP.UIManager:AddSelfFocusObserverView(self.WidgetBP.CardPanel_Hand, self.WidgetBP.Btn_Confirm_1)
      self.WidgetBP.Tarot_CardSlot:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      self.WidgetBP.Portrait:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      self.WidgetBP.InteractionArea:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    end
  elseif 1 == InputDeviceType then
    self.IsUseNavigation = false
    self.WidgetBP.Tarot_CardSlot:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBP.Portrait:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBP.InteractionArea:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self.IsUseNavigation = false
  end
  self:HideTips()
end

function c_UMG_Balatro_Run:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  if bIsTrigger and UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_Escape then
    if self.isUseTarot then
      self:BindEvent_Btn_Cancel_1_ButtonClickedEvent()
      return true
    end
    self.ViewModel:CloseWidget(self.WidgetName)
    local BalatroCommon = self.ParentSubModule:GetOtherSubModule("BalatroCommon")
    if BalatroCommon then
      self.ParentSubModule:SetIsShowPauseUI(true)
      BalatroCommon:ShowPauseUI(self.WidgetName)
    end
    return true
  end
  return false
end

function c_UMG_Balatro_Run:IsGuideGuiding()
  local GuideModule = self.ParentSubModule:GetOtherSubModule("Guide")
  if not GuideModule then
    _SP.Logger.LogWarn("s_CSM_CTUI_CharacterTutorialUIDispatchSystem:IsUIGuideGuiding - UIGuideModule is nil")
    return false
  end
  return GuideModule:IsGuiding()
end

function c_UMG_Balatro_Run:OnBalatroGuideActiveCondition(roundID, playIndex)
  if not self.LogicDriver then
    return _SP.DataManager.DataEnumTypeConfig.EUIQueryResult.Discard
  end
  if not roundID or roundID <= 0 then
    _SP.Logger.LogWarn("c_UMG_Balatro_Run:OnGuideActiveCondition roundID is Invalid roundID: %s", tostring(roundID))
    return _SP.DataManager.DataEnumTypeConfig.EUIQueryResult.Discard
  end
  local bCurrentRound = roundID == self.LogicDriver:GetCurrentRoundID()
  if not bCurrentRound then
    return _SP.DataManager.DataEnumTypeConfig.EUIQueryResult.Discard
  end
  if not self.bShowFinish then
    return _SP.DataManager.DataEnumTypeConfig.EUIQueryResult.Pending
  end
  local bCurrentPlayRound = playIndex == self.PlayCardRoundIndex
  if not bCurrentPlayRound then
    return _SP.DataManager.DataEnumTypeConfig.EUIQueryResult.Pending
  end
  local bEnableInput = self.ParentSubModule:GetEnableBalatroUIInput()
  if not bEnableInput then
    return _SP.DataManager.DataEnumTypeConfig.EUIQueryResult.Pending
  end
  return _SP.DataManager.DataEnumTypeConfig.EUIQueryResult.Trigger
end

function c_UMG_Balatro_Run:FindBalatroDeckCardItemByIndex(index)
  local bEnableInput = self.ParentSubModule:GetEnableBalatroUIInput()
  if not bEnableInput then
    return nil
  end
  local realIndex = index
  for i, v in ipairs(self.Order) do
    if v == index then
      realIndex = i
    end
  end
  local itemWidget = self:GetHandCardWidget(realIndex)
  if not itemWidget then
    return nil
  end
  return itemWidget.Btn_Click
end

function c_UMG_Balatro_Run:FindBalatroDeckCardItem(customID)
  local cardPanelList = self.WidgetBP and self.WidgetBP.CardPanel_Hand or nil
  if not cardPanelList then
    return nil
  end
  local bEnableInput = self.ParentSubModule:GetEnableBalatroUIInput()
  if not bEnableInput then
    return nil
  end
  local customConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_BalatroDeckTable, customID)
  if not customConfig then
    return nil
  end
  local suit = customConfig.PokerSuit
  local point = customConfig.PokerPoint
  local resultIndex = -1
  for i, data in ipairs(self.HandCardList) do
    if data and data.Suit == suit and data.Number == point then
      resultIndex = i
      break
    end
  end
  if resultIndex <= 0 then
    return nil
  end
  local realIndex = resultIndex
  for i, v in ipairs(self.Order) do
    if v == resultIndex then
      realIndex = i
    end
  end
  local itemWidget = self:GetHandCardWidget(realIndex)
  if not itemWidget then
    return nil
  end
  return itemWidget.Btn_Click
end

function c_UMG_Balatro_Run:FindBalatroTarotCardItem(index)
  local tarotCardSlot = self.WidgetBP and self.WidgetBP.Tarot_CardSlot or nil
  if not tarotCardSlot then
    return nil
  end
  local cardPanelList = self.WidgetBP.Tarot_CardSlot.CardPanel_TarotCard
  if not cardPanelList then
    return nil
  end
  local bEnableInput = self.ParentSubModule:GetEnableBalatroUIInput()
  if not bEnableInput then
    return nil
  end
  if not self.TarotCard then
    return nil
  end
  return self.TarotCard:FindTarotCardBtnWidget(index)
end

function c_UMG_Balatro_Run:FindBalatroTarotCardItemUse(index)
  local tarotCardSlot = self.WidgetBP and self.WidgetBP.Tarot_CardSlot or nil
  if not tarotCardSlot then
    return nil
  end
  local bEnableInput = self.ParentSubModule:GetEnableBalatroUIInput()
  if not bEnableInput then
    return nil
  end
  if not self.TarotCard then
    return nil
  end
  return self.TarotCard:FindTarotUseBtnWidget(index)
end

return c_UMG_Balatro_Run
