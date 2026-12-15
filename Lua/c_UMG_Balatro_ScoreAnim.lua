local c_UMG_Balatro_ScoreAnim = {}
local _SMC = require("Module/CommonSubModule/SubModule_Balatro/SMC_Common_Balatro")
local _ST = _SMC.CalculateStepType
local POPUP_BLACKLIST = {
  [_ST.CardRetrigger] = true,
  [_ST.FinalScore] = true,
  [_ST.JokerSelfModify] = true,
  [_ST.JokerVampireDevour] = true,
  [_ST.CardLuckyMoney] = true
}
local POPUP_LOC_CHIPS = 1691000001
local POPUP_LOC_MULT = 1691000002
local POPUP_LOC_MONEY = 1691000003
local POPUP_LOC_LEVELUP = 1691000004
local HAND_RECOGNIZED_HOLD_TIME = 0.35

local function _NumberFormat(inVal)
  if math.type(inVal) == "integer" or inVal == math.floor(inVal) then
    return string.format("%d", inVal)
  else
    return tostring(inVal)
  end
end

function c_UMG_Balatro_ScoreAnim:OnConstruct(runController)
  self.RunController = runController
  self.ScoreAnimDirector = nil
end

function c_UMG_Balatro_ScoreAnim:_GetPlayedCardWidget(cardIndex)
  if not cardIndex then
    return nil
  end
  if not self.RunController then
    return nil
  end
  return self.RunController:GetPlayedCardWidget(cardIndex)
end

function c_UMG_Balatro_ScoreAnim:_GetHandCardWidget(cardIndex)
  if not cardIndex then
    return nil
  end
  if not self.RunController then
    return nil
  end
  return self.RunController:GetHandCardWidget(cardIndex)
end

function c_UMG_Balatro_ScoreAnim:_GetJokerWidget(jokerIndex)
  if not jokerIndex then
    return nil
  end
  if not self.RunController or not self.RunController.ParentSubModule then
    return nil
  end
  local GetCurJokerWidget = self.RunController.ParentSubModule:GetCurJokerWidget(jokerIndex)
  if not GetCurJokerWidget then
    return nil
  end
  return GetCurJokerWidget
end

function c_UMG_Balatro_ScoreAnim:_MaxDur(a, b)
  if not a then
    return b
  end
  if not b then
    return a
  end
  return b < a and a or b
end

function c_UMG_Balatro_ScoreAnim:_WriteNumbers(director, step)
  director:_WriteSlot("ChipsText", _NumberFormat(step.LiveChips or 0))
  director:_WriteSlot("MultText", _NumberFormat(step.LiveMult or 0))
  if self.RunController and self.RunController.CheckScoreGoalLevel then
    self.RunController:CheckScoreGoalLevel(step.LiveChips or 0, step.LiveMult or 0)
  end
end

function c_UMG_Balatro_ScoreAnim:_PlayStepPopup(step, cardWidget, jokerWidget)
  if not step or not step.Type then
    return
  end
  if POPUP_BLACKLIST[step.Type] then
    return
  end
  if not cardWidget and not jokerWidget then
    return
  end
  local items = {}
  if 0 ~= (step.ChipsDelta or 0) then
    table.insert(items, {
      typeId = POPUP_LOC_CHIPS,
      sign = "+",
      num = step.ChipsDelta,
      bgindex = 2
    })
  end
  if 0 ~= (step.MultDelta or 0) then
    table.insert(items, {
      typeId = POPUP_LOC_MULT,
      sign = "+",
      num = step.MultDelta,
      bgindex = 1
    })
  end
  if 1.0 ~= (step.MultFactor or 1.0) then
    table.insert(items, {
      typeId = POPUP_LOC_MULT,
      sign = "\195\151",
      num = step.MultFactor,
      bgindex = 1
    })
  end
  if 0 == #items then
    return
  end
  for _, item in ipairs(items) do
    if cardWidget then
      self:_ShowPopupOnWidget(cardWidget, item)
    end
    if jokerWidget then
      self:_ShowPopupOnWidget(jokerWidget, item)
    end
  end
end

function c_UMG_Balatro_ScoreAnim:_ShowPopupOnWidget(widget, item)
  if not widget or not item then
    return
  end
  if not widget.PopupText then
    return
  end
  if widget.PopupText.Text_PopupText then
    local text = _SP.MultiLanguageManager:GetLanguageTransData(item.typeId) or ""
    widget.PopupText.Text_PopupText:SetText(text)
  end
  if widget.PopupText.Text_PopupText_Type then
    widget.PopupText.Text_PopupText_Type:SetText(item.sign or "")
  end
  if widget.PopupText.Text_Num then
    widget.PopupText.Text_Num:SetText(_NumberFormat(item.num or 0))
  end
  if widget.PopupText.TriggerAnim then
    local animScale = self.ScoreAnimDirector and self.ScoreAnimDirector:GetFlowAnimationScale() or 1
    widget.PopupText:PlayAnimation(widget.PopupText.TriggerAnim, 0, 1, UE.EUMGSequencePlayMode.Forward, animScale)
  end
  if widget.PopupText.Img_Bg then
    local dynamicMaterial = widget.PopupText.Img_Bg:GetDynamicMaterial()
    local img_objs = widget.PopupText.BP_ImgBgArray:ToTable()
    if img_objs and img_objs[item.bgindex] then
      dynamicMaterial:SetTextureParameterValue("BaseColorTexture", img_objs[item.bgindex])
    end
  end
end

function c_UMG_Balatro_ScoreAnim:_ShowMoneyPopupOnWidget(widget, delta)
  if not (widget and delta) or 0 == delta then
    return
  end
  self:_ShowPopupOnWidget(widget, {
    typeId = POPUP_LOC_MONEY,
    sign = "+",
    num = delta,
    bgindex = 3
  })
end

function c_UMG_Balatro_ScoreAnim:_ShowLevelUpPopupOnWidget(widget)
  if not widget then
    return
  end
  if not widget.PopupText then
    return
  end
  if widget.PopupText.Text_PopupText then
    local text = _SP.MultiLanguageManager:GetLanguageTransData(POPUP_LOC_LEVELUP) or ""
    widget.PopupText.Text_PopupText:SetText(text)
  end
  if widget.PopupText.Text_PopupText_Type then
    widget.PopupText.Text_PopupText_Type:SetText("")
  end
  if widget.PopupText.Text_Num then
    widget.PopupText.Text_Num:SetText("")
  end
  if widget.PopupText.Img_Bg and widget.PopupText.BP_ImgBgArray then
    local dynamicMaterial = widget.PopupText.Img_Bg:GetDynamicMaterial()
    local img_objs = widget.PopupText.BP_ImgBgArray:ToTable()
    if dynamicMaterial and img_objs and img_objs[1] then
      dynamicMaterial:SetTextureParameterValue("BaseColorTexture", img_objs[1])
    end
  end
  if widget.PopupText.TriggerAnim then
    local animScale = self.ScoreAnimDirector and self.ScoreAnimDirector:GetFlowAnimationScale() or 1
    widget.PopupText:PlayAnimation(widget.PopupText.TriggerAnim, 0, 1, UE.EUMGSequencePlayMode.Forward, animScale)
  end
end

function c_UMG_Balatro_ScoreAnim:_PlayHUDMoneyBubble(delta, newMoney)
  if not delta or 0 == delta then
    return nil
  end
  local rc = self.RunController
  if not rc or not rc.WidgetBinding then
    return nil
  end
  rc.WidgetBinding.InteractionArea_Text_Currency_Text = math.floor(newMoney or 0)
  local interactionArea = rc.WidgetBP and rc.WidgetBP.InteractionArea
  if not interactionArea then
    return nil
  end
  local anim = interactionArea.InMoneyByX
  if not anim then
    return nil
  end
  local animScale = self.ScoreAnimDirector and self.ScoreAnimDirector:GetFlowAnimationScale() or 1
  interactionArea:PlayAnimation(anim, 0, 1, UE.EUMGSequencePlayMode.Forward, animScale)
  return anim:GetEndTime() / animScale
end

function c_UMG_Balatro_ScoreAnim:_PlayWidgetAnim(widget, key)
  if not widget or not self.RunController then
    return nil
  end
  local anim = self.RunController:GetWidgetAnim(widget, key)
  if not anim then
    return nil
  end
  local animScale = self.ScoreAnimDirector and self.ScoreAnimDirector:GetFlowAnimationScale() or 1
  widget:PlayAnimation(anim, 0, 1, UE.EUMGSequencePlayMode.Forward, animScale)
  return anim:GetEndTime() / animScale
end

function c_UMG_Balatro_ScoreAnim:RendererChipsShake(director, step)
  local w = self:_GetPlayedCardWidget(step.CardIndex)
  local dur
  dur = self:_MaxDur(dur, self:_PlayWidgetAnim(w, "PokerCard.Shake"))
  self:_WriteNumbers(director, step)
  self:_PlayStepPopup(step, w, nil)
  return dur
end

function c_UMG_Balatro_ScoreAnim:RendererCardShake(director, step)
  local w = self:_GetPlayedCardWidget(step.CardIndex)
  local dur = self:_PlayWidgetAnim(w, "PokerCard.Shake")
  self:_WriteNumbers(director, step)
  self:_PlayStepPopup(step, w, nil)
  return dur
end

function c_UMG_Balatro_ScoreAnim:RendererCardDestruct(director, step)
  local w = self:_GetPlayedCardWidget(step.CardIndex)
  local dur = 0
  dur = self:_MaxDur(dur, self:_PlayWidgetAnim(w, "PokerCard.Destruct"))
  return dur
end

function c_UMG_Balatro_ScoreAnim:RendererDualShake(director, step)
  local cw = self:_GetPlayedCardWidget(step.CardIndex)
  local jw = self:_GetJokerWidget(step.JokerIndex)
  local dur
  dur = self:_MaxDur(dur, self:_PlayWidgetAnim(cw, "PokerCard.Shake"))
  dur = self:_MaxDur(dur, self:_PlayWidgetAnim(jw, "JokerCard.Shake"))
  self:_WriteNumbers(director, step)
  self:_PlayStepPopup(step, nil, jw)
  return dur
end

function c_UMG_Balatro_ScoreAnim:RendererCardRetrigger(director, step)
  local cw = self:_GetPlayedCardWidget(step.CardIndex)
  local dur = self:_PlayWidgetAnim(cw, "PokerCard.Shake")
  if step.TriggerJokerIndices then
    for _, ji in ipairs(step.TriggerJokerIndices) do
      local jw = self:_GetJokerWidget(ji)
      dur = self:_MaxDur(dur, self:_PlayWidgetAnim(jw, "JokerCard.Shake"))
    end
  end
  self:_WriteNumbers(director, step)
  return dur
end

function c_UMG_Balatro_ScoreAnim:RendererJokerShake(director, step)
  local jw = self:_GetJokerWidget(step.JokerIndex)
  local dur = self:_PlayWidgetAnim(jw, "JokerCard.Shake")
  self:_WriteNumbers(director, step)
  self:_PlayStepPopup(step, nil, jw)
  return dur
end

function c_UMG_Balatro_ScoreAnim:RendererHandRecognized(director, step)
  self:_WriteNumbers(director, step)
  return HAND_RECOGNIZED_HOLD_TIME
end

function c_UMG_Balatro_ScoreAnim:RendererCardPopUp(director, step)
  local w = self:_GetPlayedCardWidget(step.CardIndex)
  local dur = 0
  dur = self:_MaxDur(dur, self:_PlayWidgetAnim(w, "PokerCard.PopUp"))
  return dur
end

function c_UMG_Balatro_ScoreAnim:RendererHandLevelUp(director, step)
  if not step then
    return nil
  end
  local handType = step.HandType
  local newLevel = step.NewLevel
  local rc = self.RunController
  if rc and handType and newLevel then
    if rc.HandLvs then
      rc.HandLvs[handType] = newLevel
    end
    local handConfig = rc.ParentSubModule and rc.ParentSubModule:GetHandCfgs(handType) or nil
    if handConfig and rc.WidgetBinding then
      local handName = _SP.MultiLanguageManager:GetLanguageTransData(handConfig.CaseName)
      local handLvText = _SP.LocalizeUtil.FormatText(_SP.MultiLanguageManager:GetLanguageTransData(1690000031), newLevel)
      rc.WidgetBinding.Text_Hand_Text = handName .. " " .. handLvText
    end
  end
  local dur = 2
  local animScale = self.ScoreAnimDirector and self.ScoreAnimDirector:GetFlowAnimationScale() or 1
  rc:OnHandLevelUp(step.HandType, step.NewLevel, animScale)
  local anim = rc:GetHandLevelUpAnim()
  if anim then
    dur = anim:GetEndTime() / animScale
  end
  return dur
end

function c_UMG_Balatro_ScoreAnim:RendererJokerGrowUp(director, step)
  local jw = self:_GetJokerWidget(step.JokerIndex)
  local dur = self:_PlayWidgetAnim(jw, "JokerCard.Shake")
  if jw then
    self:_ShowLevelUpPopupOnWidget(jw)
  end
  return dur
end

function c_UMG_Balatro_ScoreAnim:RendererJokerChipsAccum(director, step)
  if not step then
    return nil
  end
  local jw = self:_GetJokerWidget(step.JokerIndex)
  local dur = self:_PlayWidgetAnim(jw, "JokerCard.Shake")
  if jw and 0 ~= (step.Delta or 0) then
    self:_ShowPopupOnWidget(jw, {
      typeId = POPUP_LOC_CHIPS,
      sign = "+",
      num = step.Delta,
      bgindex = 2
    })
  end
  return dur
end

function c_UMG_Balatro_ScoreAnim:RendererSameHandMoney(director, step)
  if not step then
    return nil
  end
  local delta = step.MoneyBonus or 0
  if 0 == delta then
    return nil
  end
  local jw = self:_GetJokerWidget(step.JokerIndex)
  local dur = self:_PlayWidgetAnim(jw, "JokerCard.Shake")
  self:_ShowMoneyPopupOnWidget(jw, delta)
  dur = self:_MaxDur(dur, self:_PlayHUDMoneyBubble(delta, step.NewMoney))
  return dur
end

function c_UMG_Balatro_ScoreAnim:RendererJokerPureShake(director, step)
  local jw = self:_GetJokerWidget(step.JokerIndex)
  local dur = self:_PlayWidgetAnim(jw, "JokerCard.Shake")
  return dur
end

function c_UMG_Balatro_ScoreAnim:RendererAddBuff(director, step)
  local dur = 0
  if step.CardIndices then
    for index, ci in ipairs(step.CardIndices) do
      local cw = self:_GetPlayedCardWidget(ci)
      local card = step.Cards and step.Cards[index] or nil
      if card then
        local buffType = card:GetBuff()
        self.RunController:SetPokerBuff(card:GetBuffConfig(buffType), buffType, cw)
        dur = self:_MaxDur(dur, self:_PlayWidgetAnim(cw, "PokerCard.BuffAnim_In"))
      end
    end
  end
  return dur
end

function c_UMG_Balatro_ScoreAnim:RendererHandCardShake(director, step)
  local cw = self:_GetHandCardWidget(step.CardIndex)
  local dur = self:_PlayWidgetAnim(cw, "PokerCard.Shake")
  self:_WriteNumbers(director, step)
  self:_PlayStepPopup(step, cw, nil)
  return dur
end

function c_UMG_Balatro_ScoreAnim:RendererVampireDevourAnim(director, step)
  local jw = self:_GetJokerWidget(step.JokerIndex)
  local dur = 0
  if step.CardIndices then
    for _, ci in ipairs(step.CardIndices) do
      local cw = self:_GetPlayedCardWidget(ci)
      dur = self:_MaxDur(dur, self:_PlayWidgetAnim(cw, "PokerCard.BuffAnim_Out"))
    end
  end
  return dur
end

function c_UMG_Balatro_ScoreAnim:RendererVampireGainMult(director, step)
  local jw = self:_GetJokerWidget(step.JokerIndex)
  local dur = self:_PlayWidgetAnim(jw, "JokerCard.Shake")
  self:_WriteNumbers(director, step)
  if jw then
    self:_ShowLevelUpPopupOnWidget(jw)
  end
  return dur
end

function c_UMG_Balatro_ScoreAnim:Bind(director)
  local ST = require("Module/CommonSubModule/SubModule_Balatro/SMC_Common_Balatro").CalculateStepType
  director:BindWidgetBinding(self.RunController.WidgetBinding, {
    ChipsText = "Calculation_Text_Chips_Text",
    MultText = "Calculation_Text_Mult_Text"
  })
  director:RegisterStepRenderer(ST.CardChips, self, self.RendererChipsShake)
  director:RegisterStepRenderer(ST.CardBonusBuff, self, self.RendererChipsShake)
  director:RegisterStepRenderer(ST.CardStoneBuff, self, self.RendererChipsShake)
  director:RegisterStepRenderer(ST.CardEditionChips, self, self.RendererChipsShake)
  director:RegisterStepRenderer(ST.CardEditionMult, self, self.RendererChipsShake)
  director:RegisterStepRenderer(ST.CardEditionMultMul, self, self.RendererChipsShake)
  director:RegisterStepRenderer(ST.CardMultBuff, self, self.RendererCardShake)
  director:RegisterStepRenderer(ST.CardGlassMult, self, self.RendererCardShake)
  director:RegisterStepRenderer(ST.CardGlassShatter, self, self.RendererCardDestruct)
  director:RegisterStepRenderer(ST.CardSteelMult, self, self.RendererCardShake)
  director:RegisterStepRenderer(ST.CardLuckyMult, self, self.RendererCardShake)
  director:RegisterStepRenderer(ST.CardLuckyMoney, self, self.RendererCardShake)
  director:RegisterStepRenderer(ST.JokerCardChips, self, self.RendererDualShake)
  director:RegisterStepRenderer(ST.JokerCardMult, self, self.RendererDualShake)
  director:RegisterStepRenderer(ST.JokerCardMultMul, self, self.RendererDualShake)
  director:RegisterStepRenderer(ST.CardRetrigger, self, self.RendererCardRetrigger)
  director:RegisterStepRenderer(ST.JokerChips, self, self.RendererJokerShake)
  director:RegisterStepRenderer(ST.JokerMult, self, self.RendererJokerShake)
  director:RegisterStepRenderer(ST.JokerMultMul, self, self.RendererJokerShake)
  director:RegisterStepRenderer(ST.JokerEditionChips, self, self.RendererJokerShake)
  director:RegisterStepRenderer(ST.JokerEditionMult, self, self.RendererJokerShake)
  director:RegisterStepRenderer(ST.JokerEditionMultMul, self, self.RendererJokerShake)
  director:RegisterStepRenderer(ST.JokerSelfModify, self, self.RendererJokerShake)
  director:RegisterStepRenderer(ST.JokerHeldEffect, self, self.RendererJokerShake)
  director:RegisterStepRenderer(ST.JokerAfterScore, self, self.RendererJokerShake)
  director:RegisterStepRenderer(ST.HeldCardEffect, self, self.RendererHandCardShake)
  director:RegisterStepRenderer(ST.JokerVampireDevourAnim, self, self.RendererVampireDevourAnim)
  director:RegisterStepRenderer(ST.JokerVampireGainMult, self, self.RendererVampireGainMult)
  director:RegisterStepRenderer(ST.HandRecognized, self, self.RendererHandRecognized)
  director:RegisterStepRenderer(ST.CardPopUp, self, self.RendererCardPopUp)
  director:RegisterStepRenderer(ST.HandLevelUp, self, self.RendererHandLevelUp)
  director:RegisterStepRenderer(ST.JokerGrowUP, self, self.RendererJokerGrowUp)
  director:RegisterStepRenderer(ST.JokerChipsAccum, self, self.RendererJokerChipsAccum)
  director:RegisterStepRenderer(ST.SameHandMoney, self, self.RendererSameHandMoney)
  director:RegisterStepRenderer(ST.JokerShake, self, self.RendererJokerPureShake)
  director:RegisterStepRenderer(ST.CardAddBuff, self, self.RendererAddBuff)
  self.ScoreAnimDirector = director
end

function c_UMG_Balatro_ScoreAnim:Destroy()
  if self.ScoreAnimDirector then
    self.ScoreAnimDirector:Unbind()
    self.ScoreAnimDirector = nil
  end
  self.RunController = nil
end

return _SP.LuaClass(c_UMG_Balatro_ScoreAnim)
