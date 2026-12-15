local function GetGMTaskActionSystem()
  local CurrentModule = _SP.ModuleManager.CurrentModule
  
  local GMModule = CurrentModule and CurrentModule.SubModules and CurrentModule.SubModules.GMSubModule
  local GMSys = GMModule and GMModule.SubSystems and GMModule.SubSystems.GMSys
  if nil == GMSys then
    _SP.Logger.LogError("GM_TaskActionHandlers: GMSubModule.GMSys is nil")
  end
  return GMSys
end

return function(GMSystem)
  function GMSystem:GM_TaskAction_Run(Param1)
    local GMSys = GetGMTaskActionSystem()
    
    if nil == GMSys then
      return
    end
    GMSys:RunGMTaskAction(Param1 and Param1[1], Param1 and Param1[2], Param1 and Param1[3], Param1 and Param1[4])
  end
  
  function GMSystem:GM_TaskAction_Stop(Param1)
    local GMSys = GetGMTaskActionSystem()
    if nil ~= GMSys then
      GMSys:StopGMTaskAction(Param1 and Param1[1])
    end
  end
  
  function GMSystem:GM_TaskAction_StopAll()
    local GMSys = GetGMTaskActionSystem()
    if nil ~= GMSys then
      GMSys:StopAllGMTaskActions()
    end
  end
end
