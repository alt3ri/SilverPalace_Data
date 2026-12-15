local cw_WantedPosterTalentUI_Line = {}
local LineStateAnim = {
  [1] = "Anim_0to1",
  [2] = "Anim_1to2"
}

function cw_WantedPosterTalentUI_Line:OnConstruct(ParentController)
  self.ParentController = ParentController
  self.LineAnimState = nil
end

function cw_WantedPosterTalentUI_Line:SetLineWidget(Widget)
  if nil == Widget then
    _SP.Logger.LogWarn(" [WPTalent] cw_WantedPosterTalentUI_Line:SetLineWidget() Widget is nil")
    return false
  end
  self.Widget = Widget
  self.LineAnimState = nil
  return true
end

function cw_WantedPosterTalentUI_Line:GetLineWidget()
  return self.Widget
end

function cw_WantedPosterTalentUI_Line:ResetLineWidget()
  self.Widget = nil
end

function cw_WantedPosterTalentUI_Line:SetLineUIData(UIData)
  self.UIData = UIData
end

function cw_WantedPosterTalentUI_Line:UpdateLineUIInfo(IsFirstSet)
  if self.Widget == nil then
    return
  end
  if nil == self.UIData then
    return
  end
  local UnLockState = self.UIData.UnLockState
  local LineAnimState = 0
  if IsFirstSet then
    self:ResetLineState()
    if 0 == UnLockState then
      self.Widget.NotActivated:SetRenderOpacity(1)
    elseif 1 == UnLockState then
      LineAnimState = UnLockState
      self.Widget.SingleActivated:SetRenderOpacity(1)
    elseif 2 == UnLockState then
      LineAnimState = UnLockState
      self.Widget.BothActivated:SetRenderOpacity(1)
    end
  else
    if 0 == UnLockState then
      self:ResetLineState()
      self.Widget.NotActivated:SetRenderOpacity(1)
    elseif 1 == UnLockState then
      LineAnimState = UnLockState
    elseif 2 == UnLockState then
      LineAnimState = UnLockState
    end
    if LineAnimState ~= self.LineAnimState and LineStateAnim[LineAnimState] and self.Widget[LineStateAnim[LineAnimState]] then
      self.Widget:PlayAnimation(self.Widget[LineStateAnim[LineAnimState]])
    end
  end
  self.LineAnimState = LineAnimState
end

function cw_WantedPosterTalentUI_Line:ResetLineState()
  self.Widget.NotActivated:SetRenderOpacity(0)
  self.Widget.SingleActivated:SetRenderOpacity(0)
  self.Widget.BothActivated:SetRenderOpacity(0)
end

return cw_WantedPosterTalentUI_Line
