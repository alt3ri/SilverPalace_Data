local lc_B_ScoreCalculator = {}
local HandRecognizer = require("Module/CommonSubModule/SubModule_Balatro/Logics/PokerHands/lc_B_HandRecognizer")
local ScoreSteps = _SP.MakeClass("Module/CommonSubModule/SubModule_Balatro/Logics/lc_B_ScoreSteps")
local ST = require("Module/CommonSubModule/SubModule_Balatro/SMC_Common_Balatro").CalculateStepType

local function CardsToString(cards)
  if not cards or 0 == #cards then
    return "(\230\151\160)"
  end
  local parts = {}
  for _, c in ipairs(cards) do
    local name = c:GetFullName()
    if c.BuffType then
      name = name .. string.format("[Buff=%d]", c.BuffType)
    end
    table.insert(parts, name)
  end
  return table.concat(parts, " ")
end

local bEnableDebug = false

local function LogFormat(fmt, ...)
  if not bEnableDebug then
    return
  end
  _SP.Logger.LogFormat("[Balatro_Info] " .. fmt, ...)
end

function lc_B_ScoreCalculator:OnConstruct(LCGRandom, InBEnableDebug)
  self.LCGRandom = LCGRandom
  bEnableDebug = InBEnableDebug or false
end

function lc_B_ScoreCalculator:CalculateWithSteps(gameMgr, config, cards, jokers, handLevels, heldCards, heldCardOrigIndices)
  local scoreSteps = ScoreSteps.New()
  heldCards = heldCards or {}
  scoreSteps:SetCurrentPhase("Recognize")
  LogFormat("\226\148\128\226\148\128 Recognize: RecognizeHand")
  local handType, scoringCards, allHandTypes, scoringCardOrigIndices = HandRecognizer.RecognizeHand(config, cards, jokers)
  if not handType then
    LogFormat("    \230\156\170\232\175\134\229\136\171\229\136\176\230\156\137\230\149\136\231\137\140\229\158\139\239\188\140\232\191\148\229\155\158 0")
    return 0, {}, nil, scoreSteps:GetAll()
  end
  local handCfgs = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_BalatroHandsTable)
  local handConfig
  if not handCfgs then
    return 0, {}, nil, scoreSteps:GetAll()
  end
  for _, cfg in pairs(handCfgs) do
    if cfg.Type == handType then
      handConfig = cfg
      break
    end
  end
  if not handConfig then
    LogFormat("    \230\151\160\230\179\149\230\137\190\229\136\176\231\137\140\229\158\139\233\133\141\231\189\174 handType=%d\239\188\140\232\191\148\229\155\158 0", handType)
    return 0, {}, nil, scoreSteps:GetAll()
  end
  local ctx = gameMgr:BuildScoringContext(scoringCards, allHandTypes)
  ctx.config = config
  ctx.playCards = cards
  ctx.LCGRandom = self.LCGRandom
  ctx.handType = handType
  ctx.scoringCards = scoringCards
  scoreSteps:SetCurrentPhase("Setup")
  LogFormat("\226\148\128\226\148\128 Setup: EmitOnSetupSteps")
  for ji, joker in ipairs(jokers) do
    ctx.jokerIndex = ji
    joker:EmitOnSetupSteps(ctx, scoreSteps)
  end
  scoreSteps:SetCurrentPhase("BaseScore")
  local handLevel = gameMgr and gameMgr.HandLevels and gameMgr.HandLevels[handType] or handLevels and handLevels[handType] or 1
  local baseChips = handConfig.Score + handConfig.GrowthScore * (handLevel - 1)
  local baseMult = handConfig.Rate + handConfig.GrowthRate * (handLevel - 1)
  LogFormat("    \232\175\134\229\136\171\231\137\140\229\158\139: %s (Lv%d)  \232\174\161\229\136\134\231\137\140: %s", handConfig.TypeName, handLevel, CardsToString(scoringCards))
  LogFormat("    baseChips=%d  baseMult=%d", baseChips, baseMult)
  scoreSteps:Push({
    Type = ST.HandRecognized,
    HandType = handType,
    HandName = handConfig.TypeName,
    HandLevel = handLevel,
    ScoringCards = scoringCards,
    AllHandTypes = allHandTypes,
    ChipsDelta = baseChips,
    MultDelta = baseMult,
    MultFactor = 1.0,
    Label = string.format("%s Lv%d  \229\136\157\229\167\139 chips=+%d  mult=+%d", handConfig.TypeName, handLevel, baseChips, baseMult)
  })
  scoreSteps:SetCurrentPhase("CardModify")
  LogFormat("\226\148\128\226\148\128 CardModify: EmitOnBeforeScoreSteps")
  local modifiedCards = cards
  for ji, joker in ipairs(jokers) do
    ctx.jokerIndex = ji
    local before = CardsToString(modifiedCards)
    modifiedCards = joker:EmitOnBeforeScoreSteps(ctx, scoreSteps, modifiedCards) or modifiedCards
    LogFormat("    EmitOnBeforeScoreSteps \229\176\143\228\184\145[%d]%s: %s \226\134\146 %s", ji, tostring(joker:ToDebugName()), before, CardsToString(modifiedCards))
  end
  scoreSteps:SetCurrentPhase("PerCard")
  LogFormat("\226\148\128\226\148\128 PerCard: \233\128\144\229\188\160\232\174\161\229\136\134\231\137\140\231\187\147\231\174\151")
  local totalChips = baseChips
  local totalMult = baseMult
  local cardChips
  cardChips, totalMult = self:_RunPhaseC(ctx, jokers, totalMult, scoreSteps, scoringCardOrigIndices)
  totalChips = totalChips + cardChips
  LogFormat("    PerCard \231\187\147\230\157\159  totalChips=%d  totalMult=%.4g", totalChips, totalMult)
  scoreSteps:SetCurrentPhase("PerHeld")
  LogFormat("\226\148\128\226\148\128 PerHeld: \230\137\139\231\137\140\230\149\136\230\158\156\231\187\147\231\174\151 (%d \229\188\160\230\137\139\231\137\140)", #heldCards)
  totalChips, totalMult = self:_RunPhaseD(ctx, jokers, heldCards, totalChips, totalMult, scoreSteps, heldCardOrigIndices)
  LogFormat("    PerHeld \231\187\147\230\157\159  totalChips=%d  totalMult=%.4g", totalChips, totalMult)
  scoreSteps:SetCurrentPhase("PerJoker")
  LogFormat("\226\148\128\226\148\128 PerJoker: \229\176\143\228\184\145\231\137\140\230\160\143\231\187\147\231\174\151  totalChips=%d totalMult=%.4g", totalChips, totalMult)
  for ji, joker in ipairs(jokers) do
    ctx.jokerIndex = ji
    local before = totalChips
    local bonus = joker:EmitOnJokerChipsSteps(ctx, scoreSteps)
    if bonus and 0 ~= bonus then
      totalChips = totalChips + bonus
      LogFormat("    \229\176\143\228\184\145[%d]%s OnJokerChips: chips %d \226\134\146 %d (+%d)", ji, tostring(joker:ToDebugName()), before, totalChips, bonus)
    end
    before = totalMult
    local multBonus = joker:EmitOnJokerMultSteps(ctx, scoreSteps)
    if multBonus and 0 ~= multBonus then
      totalMult = totalMult + multBonus
      LogFormat("    \229\176\143\228\184\145[%d]%s OnJokerMult: mult %.4g \226\134\146 %.4g (+%.4g)", ji, tostring(joker:ToDebugName()), before, totalMult, multBonus)
    end
    before = totalMult
    local mulFactor = joker:EmitOnJokerMultMulSteps(ctx, scoreSteps)
    if mulFactor and 1.0 ~= mulFactor then
      totalMult = totalMult * mulFactor
      LogFormat("    \229\176\143\228\184\145[%d]%s OnJokerMultMul: mult %.4g \195\151 %.4g = %.4g", ji, tostring(joker:ToDebugName()), before, mulFactor, totalMult)
    end
    ctx.totalChips, ctx.totalMult = totalChips, totalMult
    local beforeChips, beforeMult = totalChips, totalMult
    totalChips, totalMult = joker:EmitEditionSteps(ctx, scoreSteps)
    if totalChips ~= beforeChips or totalMult ~= beforeMult then
      LogFormat("    \229\176\143\228\184\145[%d]%s Edition: chips %d \226\134\146 %d (+%d)  mult %.4g \226\134\146 %.4g", ji, tostring(joker:ToDebugName()), beforeChips, totalChips, totalChips - beforeChips, beforeMult, totalMult)
    end
  end
  LogFormat("    PerJoker \231\187\147\230\157\159  totalChips=%d totalMult=%.4g", totalChips, totalMult)
  scoreSteps:SetCurrentPhase("AfterScore")
  local scoreDetails = {
    handType = handType,
    handName = handConfig.TypeName,
    baseChips = baseChips,
    cardChips = cardChips,
    totalChips = totalChips,
    baseMult = baseMult,
    totalMult = totalMult,
    allHandTypes = allHandTypes,
    scoringCards = scoringCards
  }
  for ji, joker in ipairs(jokers) do
    ctx.jokerIndex = ji
    ctx.score = totalChips
    ctx.scoreDetails = scoreDetails
    local before = totalChips
    local newChips, newDetails = joker:EmitOnAfterScoreSteps(ctx, scoreSteps)
    totalChips = newChips or totalChips
    scoreDetails = newDetails or scoreDetails
    if totalChips ~= before then
      LogFormat("    \229\176\143\228\184\145[%d]%s OnAfterScore: chips %d \226\134\146 %d (+%d)", ji, tostring(joker:ToDebugName()), before, totalChips, totalChips - before)
    end
  end
  local finalScore = totalChips * totalMult
  LogFormat("\226\148\128\226\148\128 AfterScore \230\156\128\231\187\136\229\190\151\229\136\134 = %s \195\151 %s = %s", tostring(totalChips), tostring(totalMult), tostring(finalScore))
  scoreSteps:Push({
    Type = ST.FinalScore,
    ChipsDelta = 0,
    MultDelta = 0,
    MultFactor = 1.0,
    FinalScore = finalScore,
    FinalChips = totalChips,
    FinalMult = totalMult,
    Label = string.format("\230\156\128\231\187\136\229\190\151\229\136\134 %s x %s = %s", tostring(totalChips), tostring(totalMult), tostring(finalScore))
  })
  return finalScore, scoreDetails, nil, scoreSteps:GetAll()
end

function lc_B_ScoreCalculator:_RunPhaseC(ctx, jokers, startMult, scoreSteps, scoringCardOrigIndices)
  local totalCardChips = 0
  local totalMult = startMult or 1
  local cards = ctx.cards
  for ci, card in ipairs(cards) do
    local origIdx = scoringCardOrigIndices and scoringCardOrigIndices[ci] or ci
    scoreSteps:Push({
      Type = ST.CardPopUp,
      Card = self,
      CardIndex = origIdx,
      ChipsDelta = 0,
      MultDelta = 0,
      MultFactor = 1.0,
      Label = string.format("%s  CardPopUp", card:GetFullName())
    })
  end
  for ci, card in ipairs(cards) do
    local origIdx = scoringCardOrigIndices and scoringCardOrigIndices[ci] or ci
    local isStone = card.IsStoneCard and card:IsStoneCard()
    local retriggerCount = 0
    local triggerJokers = {}
    if not card.IsBroken and not isStone then
      for ji, joker in ipairs(jokers) do
        local count = joker:GetCardRetriggerCount(card, jokers) or 0
        if count >= 1 then
          table.insert(triggerJokers, ji)
          retriggerCount = retriggerCount + count
        end
      end
    end
    local totalTriggers = 1 + retriggerCount
    for trigger = 1, totalTriggers do
      if card.IsBroken then
        break
      end
      if trigger > 1 then
        LogFormat("    \226\150\184 %s \233\135\141\232\167\166\229\143\145 (%d/%d)", card:GetFullName(), trigger, totalTriggers)
        scoreSteps:Push({
          Type = ST.CardRetrigger,
          Card = card,
          CardIndex = origIdx,
          TriggerIndex = trigger,
          TotalTriggers = totalTriggers,
          TriggerJokerIndices = triggerJokers,
          ChipsDelta = 0,
          MultDelta = 0,
          MultFactor = 1.0,
          Label = string.format("%s \233\135\141\232\167\166\229\143\145 (%d/%d)", card:GetFullName(), trigger, totalTriggers)
        })
      end
      ctx.cardIndex = origIdx
      local cardChips, _chipContrib = card:EmitChipContributionSteps(ctx, scoreSteps)
      LogFormat("    \231\137\140 %s: \231\173\185\231\160\129=%d", card:GetFullName(), cardChips)
      ctx.totalMult = totalMult
      local newMult, _multDelta, _multFactor, multContrib, moneyBonus = card:EmitMultContributionSteps(ctx, scoreSteps)
      if moneyBonus and moneyBonus > 0 then
        ctx.gameManager:SetCurrentMoney(moneyBonus, "LuckyCard")
      end
      if multContrib then
        LogFormat("    \231\137\140\233\157\162\229\128\141\231\142\135 %s: mult %.4g \226\134\146 %.4g%s", card:GetFullName(), totalMult, newMult, card.IsBroken and " [\231\160\180\231\162\142]" or "")
        totalMult = newMult
      end
      ctx.currentChips = cardChips
      ctx.totalMult = totalMult
      local newChip, newMult = card:EmitEditionSteps(ctx, scoreSteps)
      if cardChips ~= newChip then
        LogFormat("    \231\137\140 %s: Edition: chips %d \226\134\146 %d (+%d)", card:GetFullName(), cardChips, newChip, newChip - cardChips)
        cardChips = newChip
      end
      if totalMult ~= newMult then
        LogFormat("    \231\137\140 %s: Edition:  mult %.4g \226\134\146 %.4g", card:GetFullName(), totalMult, newMult)
        totalMult = newMult
      end
      if not isStone then
        for ji, joker in ipairs(jokers) do
          ctx.card = card
          ctx.cardIndex = origIdx
          ctx.jokerIndex = ji
          ctx.currentChips = cardChips
          local newChips = joker:EmitOnCardChipsSteps(ctx, scoreSteps)
          if newChips ~= cardChips then
            LogFormat("      \229\176\143\228\184\145[%d]%s OnCardChips: %d \226\134\146 %d (+%d)", ji, tostring(joker:ToDebugName()), cardChips, newChips, newChips - cardChips)
            cardChips = newChips
          end
          local cardMultBonus = joker:EmitOnCardMultSteps(ctx, scoreSteps)
          if cardMultBonus and 0 ~= cardMultBonus then
            local before = totalMult
            totalMult = totalMult + cardMultBonus
            LogFormat("      \229\176\143\228\184\145[%d]%s OnCardMult: mult %.4g \226\134\146 %.4g (+%.4g)", ji, tostring(joker:ToDebugName()), before, totalMult, cardMultBonus)
          end
          local cardMultMul = joker:EmitOnCardMultMulSteps(ctx, scoreSteps)
          if cardMultMul and 1.0 ~= cardMultMul then
            local before = totalMult
            totalMult = totalMult * cardMultMul
            LogFormat("      \229\176\143\228\184\145[%d]%s OnCardMultMul: mult %.4g \195\151 %.4g = %.4g", ji, tostring(joker:ToDebugName()), before, cardMultMul, totalMult)
          end
        end
      end
      totalCardChips = totalCardChips + cardChips
    end
  end
  LogFormat("    _RunPhaseC \229\144\136\232\174\161 cardChips=%d  mult=%.4g", totalCardChips, totalMult)
  return totalCardChips, totalMult
end

function lc_B_ScoreCalculator:_RunPhaseD(ctx, jokers, heldCards, totalChips, totalMult, scoreSteps, heldCardOrigIndices)
  if not heldCards or 0 == #heldCards then
    return totalChips, totalMult
  end
  for ci, card in ipairs(heldCards) do
    ctx.cardIndex = ci
    local before = totalMult
    local factor = card:EmitHeldEffectSteps(ctx, scoreSteps) or 1.0
    if 1.0 ~= factor then
      totalMult = totalMult * factor
      LogFormat("    \230\137\139\231\137\140 %s \195\151%.4g \226\134\146 %.4g", card:GetFullName(), factor, totalMult)
    end
  end
  for ji, joker in ipairs(jokers) do
    ctx.heldCards = heldCards
    ctx.totalChips = totalChips
    ctx.totalMult = totalMult
    ctx.jokerIndex = ji
    local newChips, newMult = joker:EmitOnHeldCardEffectSteps(ctx, scoreSteps)
    if newChips ~= totalChips or newMult ~= totalMult then
      LogFormat("    \229\176\143\228\184\145[%d]%s OnHeldCardEffect: chips %d\226\134\146%d  mult %.4g\226\134\146%.4g", ji, tostring(joker:ToDebugName()), totalChips, newChips, totalMult, newMult)
      totalChips = newChips
      totalMult = newMult
    end
  end
  return totalChips, totalMult
end

return _SP.LuaClass(lc_B_ScoreCalculator)
