local cw_WantedPosterTalentUI_BaseNode = {}
cw_WantedPosterTalentUI_BaseNode.StateAnimMap = {}
cw_WantedPosterTalentUI_BaseNode.StatePanelList = {}
cw_WantedPosterTalentUI_BaseNode.StateAnimEnabled = true
cw_WantedPosterTalentUI_BaseNode.SelectIdleAnimEnabled = false
cw_WantedPosterTalentUI_BaseNode.LogName = "cw_WantedPosterTalentUI_BaseNode"

function cw_WantedPosterTalentUI_BaseNode:OnConstruct(ParentController)
  self.ParentController = ParentController
  self.WPTalentUISystem = ParentController.WPTalentUISystem
  self.TalentNodeState = self.WPTalentUISystem and self.WPTalentUISystem.TalentNodeState or {
    Lock = 1,
    UnLock = 2,
    Activated = 3
  }
  self.TalentNodeUnlockType = self.WPTalentUISystem and self.WPTalentUISystem.TalentNodeUnlockType or {NodeUnlock_And = 1}
  self.SelectState = false
  self.NodeAnimState = nil
end

function cw_WantedPosterTalentUI_BaseNode:SetNodeWidget(Widget)
  if nil == Widget then
    _SP.Logger.LogWarn(" [WPTalent] " .. self.LogName .. ":SetNodeWidget() Widget is nil")
    return false
  end
  self.Widget = Widget
  self.NodeAnimState = nil
  return true
end

function cw_WantedPosterTalentUI_BaseNode:GetNodeWidget()
  return self.Widget
end

function cw_WantedPosterTalentUI_BaseNode:ResetNodeWidget()
  self.Widget = nil
end

function cw_WantedPosterTalentUI_BaseNode:SetNodeUIData(UIData)
  self.UIData = UIData
end

function cw_WantedPosterTalentUI_BaseNode:ShowTargetPanel(Widget, TargetPanel)
  TargetPanel:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  TargetPanel:SetRenderOpacity(1)
end

function cw_WantedPosterTalentUI_BaseNode:HideAllStateWidgetNode()
  local Widget = self.Widget
  for _, PanelName in ipairs(self.StatePanelList) do
    local Panel = Widget[PanelName]
    if Panel then
      Panel:SetVisibility(UE.ESlateVisibility.Collapsed)
      Panel:SetRenderOpacity(0)
    end
  end
end

function cw_WantedPosterTalentUI_BaseNode:SetNodeIconColor(Widget, NodeState)
  Widget.Image_Icon:SetVisibility(UE.ESlateVisibility.Collapsed)
  Widget.Image_IconGray:SetVisibility(UE.ESlateVisibility.Collapsed)
  if NodeState == self.TalentNodeState.Activated then
    Widget.Image_Icon:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    Widget.Image_IconGray:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
end

function cw_WantedPosterTalentUI_BaseNode:PlayStateAnim(Widget, AnimState)
  local AnimName = self.StateAnimMap[AnimState]
  if AnimName and Widget[AnimName] then
    Widget:PlayAnimation(Widget[AnimName])
  end
end

function cw_WantedPosterTalentUI_BaseNode:GetStatePanelAndAnim(Widget, UIData)
  return nil, 1
end

function cw_WantedPosterTalentUI_BaseNode:UpdateExtraUI(Widget, UIData)
end

function cw_WantedPosterTalentUI_BaseNode:UpdateNodeUIInfo(IsFirstSet)
  local Widget = self.Widget
  local UIData = self.UIData
  if not Widget or not UIData then
    return
  end
  local CircleVis = UIData.ShowCircle and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  Widget.Image_SelectDecoration:SetVisibility(CircleVis)
  Widget.Image_SelectDecoration_1:SetVisibility(CircleVis)
  self.ParentController:LoadChildWidgetImage(UIData.TalentNodeIcon, Widget.Image_Icon)
  self.ParentController:LoadChildWidgetImage(UIData.TalentNodeIcon, Widget.Image_IconGray)
  local TargetPanel, AnimState = self:GetStatePanelAndAnim(Widget, UIData)
  if IsFirstSet or not self.StateAnimEnabled then
    self:HideAllStateWidgetNode()
    if TargetPanel then
      self:ShowTargetPanel(Widget, TargetPanel)
    end
  elseif not self.StateAnimMap[AnimState] then
    self:HideAllStateWidgetNode()
    if TargetPanel then
      self:ShowTargetPanel(Widget, TargetPanel)
    end
  elseif AnimState ~= self.NodeAnimState then
    self:PlayStateAnim(Widget, AnimState)
  end
  self:SetNodeIconColor(Widget, UIData.NodeState)
  self.NodeAnimState = AnimState
  self:UpdateExtraUI(Widget, UIData)
  if not self.SelectState and self.SelectIdleAnimEnabled then
    local AnimTime = Widget.Anim_Select:GetEndTime() - 0.01
    Widget:PlayAnimation(Widget.Anim_Select, AnimTime, 1, 1, 1)
  end
end

function cw_WantedPosterTalentUI_BaseNode:RefreshNodeState()
  local Widget = self.Widget
  local UIData = self.UIData
  if not Widget or not UIData then
    return
  end
  Widget:StopAllAnimations()
  local TargetPanel, AnimState = self:GetStatePanelAndAnim(Widget, UIData)
  self:HideAllStateWidgetNode()
  if TargetPanel then
    self:ShowTargetPanel(Widget, TargetPanel)
  end
  self:SetNodeIconColor(Widget, UIData.NodeState)
  self.NodeAnimState = AnimState
  self:UpdateExtraUI(Widget, UIData)
  self:PlayStateAnim(Widget, AnimState)
end

function cw_WantedPosterTalentUI_BaseNode:GetStateAnimDuration()
  local Widget = self.Widget
  local UIData = self.UIData
  if not Widget or not UIData then
    return 0
  end
  local _, AnimState = self:GetStatePanelAndAnim(Widget, UIData)
  local AnimName = self.StateAnimMap[AnimState]
  if AnimName and Widget[AnimName] then
    return Widget[AnimName]:GetEndTime()
  end
  return 0
end

function cw_WantedPosterTalentUI_BaseNode:OnLoadIcon(Texture)
  if not Texture then
    return
  end
  self.Widget.Image_Icon:SetBrushFromTexture(Texture)
end

function cw_WantedPosterTalentUI_BaseNode:PlaySelectAnim(NormalPlay)
  if not self.Widget then
    return
  end
  if NormalPlay then
    self.Widget:PlayAnimation(self.Widget.Anim_Select)
    self.SelectState = true
  else
    self.Widget:PlayAnimation(self.Widget.Anim_Select, 0, 1, 1)
    self.SelectState = false
  end
end

return cw_WantedPosterTalentUI_BaseNode
