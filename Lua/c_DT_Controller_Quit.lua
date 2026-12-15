local c_DT_Controller_Quit = _SP.MakeClass("Module/CommonSubModule/SubModule_UIController/Controller/c_UMG_Controller_Quit")

function c_DT_Controller_Quit:Button_Quit_OnButtonClicked()
  local flow_controller = self:GetOtherSubModule("FlowController")
  if nil == flow_controller then
    _SP.Logger.LogError("[DungeonTestHUDQuit] HUD pause request failed: FlowController is missing.")
    return false
  end
  local result = flow_controller:RequestPause()
  _SP.Logger.LogWithGFrameNumber("[DungeonTestHUDQuit] HUD pause request finished, Result=%s.", tostring(result))
  return result
end

return c_DT_Controller_Quit
