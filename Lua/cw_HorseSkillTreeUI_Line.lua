local cw_HorseSkillTreeUI_Line = {}
local NotActivated = "NotActivated"
local BothActivated = "BothActivated"
local LineStateAnim = {
  [1] = "Anim_0to1",
  [2] = "Anim_1to2"
}

function cw_HorseSkillTreeUI_Line:OnConstruct(ParentController)
  self.ParentController = ParentController
  self.LineAnimState = nil
end

function cw_HorseSkillTreeUI_Line:SetLineWidget(Widget)
  if nil == Widget then
    return false
  end
  self.Widget = Widget
  self.LineAnimState = nil
  return true
end

function cw_HorseSkillTreeUI_Line:GetLineWidget()
  return self.Widget
end

function cw_HorseSkillTreeUI_Line:ResetLineWidget()
  self.Widget = nil
end

function cw_HorseSkillTreeUI_Line:SetLineUIData(UIData)
  self.UIData = UIData
end

function cw_HorseSkillTreeUI_Line:ResetLineState()
  if self.Widget == nil then
    return
  end
  for _, WidgetName in ipairs({NotActivated, BothActivated}) do
    local StateWidget = self.Widget[WidgetName]
    if StateWidget then
      StateWidget:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  end
end

function cw_HorseSkillTreeUI_Line:UpdateLineUIInfo(bUnlock)
  local Widget = self.Widget
  local UIData = self.UIData
  if nil == Widget or nil == UIData then
    _SP.Logger.LogWarn("cw_HorseSkillTreeUI_Line:UpdateLineUIInfo: Widget or UIData is nil")
    return
  end
  local UnlockState = UIData.UnLockState or nil
  self:ResetLineState()
  if not UnlockState then
    if Widget[NotActivated] then
      Widget[NotActivated]:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    end
  elseif bUnlock and UnlockState ~= self.LineAnimState then
    local AnimationName = Widget.Unlock
    if AnimationName then
      Widget:PlayAnimation(AnimationName)
    end
    if Widget[BothActivated] then
      Widget[BothActivated]:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    end
  elseif Widget[BothActivated] then
    Widget[BothActivated]:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
  self.LineAnimState = UnlockState
end

return cw_HorseSkillTreeUI_Line
