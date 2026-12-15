local BaseNode = require("Module/MainModule_BigWorld/SM_BW_WantedPosterTalentUI/ChildWidget/cw_WantedPosterTalentUI_BaseNode")
local cw_WantedPosterTalentUI_SmallNode = _SP.LuaClass(BaseNode)
cw_WantedPosterTalentUI_SmallNode.StateAnimMap = {
  [2] = "Anim_UnlockedToActivable",
  [3] = "Anim_ActivableToAcceptable",
  [4] = "Anim_AcceptableToUnlock"
}
cw_WantedPosterTalentUI_SmallNode.StatePanelList = {
  "CanvasPanel_Unlocked",
  "CanvasPanel_Activable",
  "CanvasPanel_Acceptable",
  "CanvasPanel_Unlock"
}
cw_WantedPosterTalentUI_SmallNode.SelectIdleAnimEnabled = true
cw_WantedPosterTalentUI_SmallNode.LogName = "cw_WantedPosterTalentUI_SmallNode"

function cw_WantedPosterTalentUI_SmallNode:GetStatePanelAndAnim(Widget, UIData)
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

return cw_WantedPosterTalentUI_SmallNode
