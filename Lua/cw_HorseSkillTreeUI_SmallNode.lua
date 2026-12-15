local cw_HorseSkillTreeUI_SmallNode = {}
cw_HorseSkillTreeUI_SmallNode.PendingActivate = "PendingActivate"
cw_HorseSkillTreeUI_SmallNode.Activable = "Activable"
cw_HorseSkillTreeUI_SmallNode.Active = "Active"
cw_HorseSkillTreeUI_SmallNode.Inactive = "Inactive"
cw_HorseSkillTreeUI_SmallNode.Hint = "Hint"
cw_HorseSkillTreeUI_SmallNode.NodeStateAnim = {
  "ActivableAnim",
  "Unlock",
  "Up"
}
cw_HorseSkillTreeUI_SmallNode.MaxLevelPointNum = 5

function cw_HorseSkillTreeUI_SmallNode:OnConstruct(ParentController)
  self.ParentController = ParentController
  self.NodeAnimState = nil
end

function cw_HorseSkillTreeUI_SmallNode:SetNodeWidget(Widget)
  if nil == Widget then
    return false
  end
  self.Widget = Widget
  self.NodeAnimState = nil
  return true
end

function cw_HorseSkillTreeUI_SmallNode:GetNodeWidget()
  return self.Widget
end

function cw_HorseSkillTreeUI_SmallNode:ResetNodeWidget()
  self:PlaySelectAnim(false, nil, true)
  self.Widget = nil
end

function cw_HorseSkillTreeUI_SmallNode:SetNodeUIData(UIData)
  self.UIData = UIData
end

function cw_HorseSkillTreeUI_SmallNode:ShowTargetPanel(TargetPanel)
  if TargetPanel then
    TargetPanel:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    TargetPanel:SetRenderOpacity(1)
  end
end

function cw_HorseSkillTreeUI_SmallNode:HideAllStateWidgetNode()
  if self.Widget == nil then
    return
  end
  for _, WidgetName in ipairs({
    self.PendingActivate,
    self.Activable,
    self.Active,
    self.Inactive
  }) do
    local StateWidget = self.Widget[WidgetName]
    if StateWidget then
      StateWidget:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  end
end

function cw_HorseSkillTreeUI_SmallNode:InitNodeUIInfo()
  local Widget = self.Widget
  local UIData = self.UIData
  if nil == Widget or nil == UIData then
    _SP.Logger.LogWarn("cw_HorseSkillTreeUI_SmallNode:InitNodeUIInfo: Widget or UIData is nil")
    return
  end
  if self.ParentController and self.ParentController.LoadChildWidgetImage then
    self.ParentController:LoadChildWidgetImage(UIData.TalentNodeIcon_Inactive, Widget.Img_InactiveIcon)
    self.ParentController:LoadChildWidgetImage(UIData.TalentNodeIcon_Pending, Widget.Img_PendingIcon)
    self.ParentController:LoadChildWidgetImage(UIData.TalentNodeIcon_Pending, Widget.Img_ActivableIcon)
    self.ParentController:LoadChildWidgetImage(UIData.TalentNodeIcon_Active, Widget.Img_ActiveIcon)
  end
end

function cw_HorseSkillTreeUI_SmallNode:UpdateNodeUIInfo(bUnlock)
  local Widget = self.Widget
  local UIData = self.UIData
  if nil == Widget or nil == UIData then
    _SP.Logger.LogWarn("cw_HorseSkillTreeUI_SmallNode:UpdateNodeUIInfo: Widget or UIData is nil")
    return
  end
  local NodeState = UIData.NodeState or 1
  local IsActivated = UIData.IsActivated or nil
  local CurLevel = UIData.CurLevel or 0
  local MaxLevel = UIData.MaxLevel or 0
  local NodeAnimState
  local HintRenderOpacity = Widget.Hint:GetRenderOpacity()
  if not bUnlock then
    self:HideAllStateWidgetNode()
  end
  Widget.Hint:SetVisibility(UE.ESlateVisibility.Collapsed)
  if IsActivated then
    if 4 == NodeState then
      self:ShowTargetPanel(Widget[self.Hint])
      if HintRenderOpacity <= 0 then
        Widget:PlayAnimation(Widget.HintAnim)
      end
    elseif HintRenderOpacity > 0 then
      Widget:PlayAnimation(Widget.HintAnim, 0, 1, 1)
    end
    self:ShowTargetPanel(Widget[self.Active])
    if 1 == CurLevel then
      NodeAnimState = 2
    elseif CurLevel > 1 and self.LastLevel ~= CurLevel then
      self.NodeAnimState = nil
      NodeAnimState = 3
    end
  elseif 1 == NodeState then
    self:ShowTargetPanel(Widget[self.Inactive])
  elseif 2 == NodeState then
    self:ShowTargetPanel(Widget[self.PendingActivate])
  elseif 3 == NodeState or 4 == NodeState then
    NodeAnimState = 1
    self:ShowTargetPanel(Widget[self.Activable])
    self:ShowTargetPanel(Widget[self.Hint])
    if HintRenderOpacity <= 0 then
      Widget:PlayAnimation(Widget.HintAnim)
    end
  end
  self:_UpdateLevelPoints(CurLevel, MaxLevel, (3 == NodeAnimState or 2 == NodeAnimState) and bUnlock)
  if bUnlock and NodeAnimState and NodeAnimState ~= self.NodeAnimState then
    local AnimationName = self.NodeStateAnim[NodeAnimState]
    if AnimationName and Widget[AnimationName] then
      Widget:PlayAnimation(Widget[AnimationName])
    end
  end
  self.NodeAnimState = NodeAnimState
  self.LastLevel = CurLevel
end

function cw_HorseSkillTreeUI_SmallNode:_UpdateLevelPoints(CurLevel, MaxLevel, bPlayUp)
  local Widget = self.Widget
  if nil == Widget then
    return
  end
  for i = 1, self.MaxLevelPointNum do
    local PointWidget = Widget["LVPoint_" .. i]
    if PointWidget then
      if MaxLevel < i or MaxLevel <= 1 then
        PointWidget:SetVisibility(UE.ESlateVisibility.Collapsed)
      else
        PointWidget:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
        PointWidget.Img_Light:SetRenderOpacity(i <= CurLevel and 1 or 0)
        PointWidget.Img_Light:SetVisibility(i <= CurLevel and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed)
        if bPlayUp and PointWidget.CurLevel and PointWidget.CurLevel ~= CurLevel and CurLevel == i then
          PointWidget.Img_Light:SetVisibility(UE.ESlateVisibility.Hidden)
        end
        PointWidget.CurLevel = CurLevel
      end
    end
  end
end

function cw_HorseSkillTreeUI_SmallNode:PlaySelectAnim(NormalPlay, bPcClick, bReset)
  local Widget = self.Widget
  if nil == Widget then
    return
  end
  Widget:WBPSetSelect(NormalPlay)
  Widget.Plane_Selected:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  local SelectAnim = bPcClick and Widget.Select or Widget.Fcous
  if not SelectAnim or not Widget.UnSelect then
    return
  end
  Widget:StopAnimation(SelectAnim)
  Widget:StopAnimation(Widget.UnSelect)
  if NormalPlay then
    Widget:PlayAnimation(SelectAnim)
  elseif bReset then
    Widget.Plane_Selected:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget:PlayAnimation(Widget.UnSelect)
  else
    Widget:PlayAnimation(Widget.UnSelect)
  end
end

return cw_HorseSkillTreeUI_SmallNode
