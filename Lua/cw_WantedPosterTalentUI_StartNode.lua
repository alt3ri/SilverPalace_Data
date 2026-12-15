local BaseNode = require("Module/MainModule_BigWorld/SM_BW_WantedPosterTalentUI/ChildWidget/cw_WantedPosterTalentUI_BaseNode")
local cw_WantedPosterTalentUI_StartNode = _SP.LuaClass(BaseNode)
cw_WantedPosterTalentUI_StartNode.StateAnimMap = {
  [2] = "Anim_UnlockedToNormal",
  [3] = "Anim_NormalToUnlock"
}
cw_WantedPosterTalentUI_StartNode.StatePanelList = {
  "CanvasPanel_Unlocked",
  "CanvasPanel_Normal",
  "CanvasPanel_Unlock"
}
cw_WantedPosterTalentUI_StartNode.SelectIdleAnimEnabled = false
cw_WantedPosterTalentUI_StartNode.LogName = "cw_WantedPosterTalentUI_StartNode"

function cw_WantedPosterTalentUI_StartNode:GetStatePanelAndAnim(Widget, UIData)
  local NodeState = UIData.NodeState
  if NodeState == self.TalentNodeState.UnLock then
    if UIData.MoneyEnough then
      return Widget.CanvasPanel_Normal, 2
    end
    return Widget.CanvasPanel_Unlocked, 1
  elseif NodeState == self.TalentNodeState.Activated then
    return Widget.CanvasPanel_Unlock, 3
  end
  return nil, 1
end

return cw_WantedPosterTalentUI_StartNode
