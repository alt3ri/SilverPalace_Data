local c_UMG_Balatro_BlindEndAnim = {}
local _SMC = require("Module/CommonSubModule/SubModule_Balatro/SMC_Common_Balatro")
local _LET = _SMC.LiveEventType
local _LSK = _SMC.LiveEventSourceKind
local _AttrNameToLocId = {Gold = 1691000003}

local function _NumberFormat(inVal)
  if math.type(inVal) == "integer" or inVal == math.floor(inVal) then
    return string.format("%d", inVal)
  else
    return tostring(inVal)
  end
end

local function _GetAttrLocId(attrName)
  return _AttrNameToLocId[attrName] or 1691000004
end

function c_UMG_Balatro_BlindEndAnim:OnConstruct(runController)
  self.RunController = runController
  self.BlindEndAnimDirector = nil
end

function c_UMG_Balatro_BlindEndAnim:_GetJokerWidget(jokerIndex)
  if not jokerIndex then
    return nil
  end
  if not self.RunController or not self.RunController.JokerWidgets then
    return nil
  end
  return self.RunController.JokerWidgets[jokerIndex]
end

function c_UMG_Balatro_BlindEndAnim:_GetHandCardWidget(cardIndex)
  if not cardIndex then
    return nil
  end
  if not self.RunController then
    return nil
  end
  return self.RunController:GetHandCardWidget(cardIndex)
end

function c_UMG_Balatro_BlindEndAnim:_PlayWidgetAnim(widget, key)
  if not widget or not self.RunController then
    return nil
  end
  local anim = self.RunController:GetWidgetAnim(widget, key)
  if not anim then
    return nil
  end
  widget:PlayAnimation(anim)
  return anim:GetEndTime()
end

function c_UMG_Balatro_BlindEndAnim:_ShowPopupOnWidget(widget, attrName, delta)
  if not widget or not widget.PopupText then
    return
  end
  if nil == delta or 0 == delta then
    return
  end
  local locId = _GetAttrLocId(attrName)
  if widget.PopupText.Text_PopupText then
    local text = _SP.MultiLanguageManager:GetLanguageTransData(locId) or ""
    widget.PopupText.Text_PopupText:SetText(text)
  end
  if _AttrNameToLocId[attrName] then
    if widget.PopupText.Text_PopupText_Type then
      widget.PopupText.Text_PopupText_Type:SetText(delta > 0 and "+" or "-")
    end
    if widget.PopupText.Text_Num then
      widget.PopupText.Text_Num:SetText(_NumberFormat(math.abs(delta)))
    end
  else
    if widget.PopupText.Text_PopupText_Type then
      widget.PopupText.Text_PopupText_Type:SetText("")
    end
    if widget.PopupText.Text_Num then
      widget.PopupText.Text_Num:SetText("")
    end
  end
  if widget.PopupText.TriggerAnim then
    widget.PopupText:PlayAnimation(widget.PopupText.TriggerAnim)
  end
  if widget.PopupText.Img_Bg then
    local dynamicMaterial = widget.PopupText.Img_Bg:GetDynamicMaterial()
    local img_objs = widget.PopupText.BP_ImgBgArray:ToTable()
    if img_objs and img_objs[3] then
      dynamicMaterial:SetTextureParameterValue("BaseColorTexture", img_objs[3])
    elseif img_objs and img_objs[1] then
      dynamicMaterial:SetTextureParameterValue("BaseColorTexture", img_objs[1])
    end
  end
end

function c_UMG_Balatro_BlindEndAnim:RendererJokerEndRound(director, step)
  if not step then
    return nil
  end
  local widget = self:_GetJokerWidget(not step.JokerIndex and step.Source and step.Source.JokerIndex)
  if not widget then
    return nil
  end
  local dur = self:_PlayWidgetAnim(widget, "JokerCard.Shake")
  self:_ShowPopupOnWidget(widget, step.AttributeName, step.Delta)
  return dur
end

function c_UMG_Balatro_BlindEndAnim:RendererGoldSettlement(director, step)
  if not step then
    return nil
  end
  local delta = step.Delta or 0
  if delta <= 0 then
    return nil
  end
  local rc = self.RunController
  if not rc or not rc.WidgetBinding then
    return nil
  end
  rc.WidgetBinding.InteractionArea_Text_Currency_Text = math.floor(step.NewValue or 0)
  local src = step.Source
  if src then
    if src.Kind == _LSK.Buff and step.CardIndex then
      local cw = self:_GetHandCardWidget(step.CardIndex)
      self:_PlayWidgetAnim(cw, "PokerCard.Shake")
      self:_ShowPopupOnWidget(cw, "Gold", step.Delta)
    elseif src.Kind == _LSK.Joker and step.JokerIndex then
      local jw = self:_GetJokerWidget(step.JokerIndex)
      self:_PlayWidgetAnim(jw, "JokerCard.Shake")
      self:_ShowPopupOnWidget(jw, "Gold", step.Delta)
    end
  end
  local interactionArea = rc.WidgetBP and rc.WidgetBP.InteractionArea
  if not interactionArea then
    return nil
  end
  local anim = interactionArea.InMoneyByX
  if not anim then
    return nil
  end
  interactionArea:PlayAnimation(anim)
  return anim:GetEndTime()
end

function c_UMG_Balatro_BlindEndAnim:Bind(director)
  if not director then
    return
  end
  director:BindWidgetBinding(self.RunController.WidgetBinding, {})
  director:RegisterStepRenderer(_LET.JokerAttrChanged, self, self.RendererJokerEndRound)
  director:RegisterStepRenderer(_LET.MoneyChanged, self, self.RendererGoldSettlement)
  self.BlindEndAnimDirector = director
end

function c_UMG_Balatro_BlindEndAnim:Destroy()
  if self.BlindEndAnimDirector then
    self.BlindEndAnimDirector:Unbind()
    self.BlindEndAnimDirector = nil
  end
  self.RunController = nil
end

return _SP.LuaClass(c_UMG_Balatro_BlindEndAnim)
