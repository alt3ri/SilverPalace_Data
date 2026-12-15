local cw_HorseSkillTreeUI_StartNode = _SP.MakeClass("Module/CommonSubModule/SubModule_HorseSkillTreeUI/ChildWidget/cw_HorseSkillTreeUI_SmallNode")

function cw_HorseSkillTreeUI_StartNode:UpdateNodeUIInfo(bUnlock)
  local Widget = self.Widget
  local UIData = self.UIData
  if nil == Widget or nil == UIData then
    _SP.Logger.LogWarn("cw_HorseSkillTreeUI_StartNode:UpdateNodeUIInfo: Widget or UIData is nil")
    return
  end
  local NodeState = UIData.NodeState or 2
  local IsActivated = UIData.IsActivated or nil
  local NodeAnimState
  if not bUnlock then
    self:HideAllStateWidgetNode()
  end
  if IsActivated then
    NodeAnimState = 2
    self:ShowTargetPanel(Widget[self.Active])
  elseif 2 == NodeState then
    self:ShowTargetPanel(Widget[self.PendingActivate])
  elseif 3 == NodeState then
    NodeAnimState = 1
    self:ShowTargetPanel(Widget[self.Activable])
  end
  if bUnlock and type(self.NodeStateAnim) == "table" and NodeAnimState ~= self.NodeAnimState then
    local AnimationName = self.NodeStateAnim[NodeAnimState]
    if AnimationName and Widget[AnimationName] then
      Widget:PlayAnimation(Widget[AnimationName])
    end
  end
  self.NodeAnimState = NodeAnimState
end

return cw_HorseSkillTreeUI_StartNode
