local BaseNode = require("Module/MainModule_BigWorld/SM_BW_WantedPosterTalentUI/ChildWidget/cw_WantedPosterTalentUI_BaseNode")
local cw_WantedPosterTalentUI_BigNode = _SP.LuaClass(BaseNode)
cw_WantedPosterTalentUI_BigNode.StateAnimMap = {
  [2] = "Anim_UnlockedToActivable",
  [3] = "Anim_ActivableToAcceptable",
  [4] = "Anim_AcceptableToUnlock"
}
cw_WantedPosterTalentUI_BigNode.StatePanelList = {
  "CanvasPanel_Unlocked",
  "CanvasPanel_Activable",
  "CanvasPanel_Acceptable",
  "CanvasPanel_Unlock"
}
cw_WantedPosterTalentUI_BigNode.SelectIdleAnimEnabled = true
cw_WantedPosterTalentUI_BigNode.LogName = "cw_WantedPosterTalentUI_BigNode"

function cw_WantedPosterTalentUI_BigNode:GetStatePanelAndAnim(Widget, UIData)
  local NodeState = UIData.NodeState
  if NodeState == self.TalentNodeState.Lock then
    return Widget.CanvasPanel_Unlocked, 1
  elseif NodeState == self.TalentNodeState.UnLock then
    if UIData.MoneyEnough then
      return Widget.CanvasPanel_Acceptable, 3
    end
    return Widget.CanvasPanel_Activable, 2
  end
  return Widget.CanvasPanel_Unlock, 4
end

function cw_WantedPosterTalentUI_BigNode:UpdateExtraUI(Widget, UIData)
  if UIData.NodeState == self.TalentNodeState.Lock and UIData.UnlockType == self.TalentNodeUnlockType.NodeUnlock_And then
    Widget.CanvasPanel_Schedule:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    Widget.Text_CurNum:SetText(UIData.UnlockPreCount)
    Widget.Text_NeedNum:SetText(UIData.NeedPreCount)
  else
    Widget.CanvasPanel_Schedule:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

return cw_WantedPosterTalentUI_BigNode
