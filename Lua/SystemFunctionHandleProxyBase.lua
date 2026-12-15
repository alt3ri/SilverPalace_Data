local SystemFunctionHandleProxyBase = {}

function SystemFunctionHandleProxyBase:OpenWidget(SubModuleBase, Params)
  if Params.AudioID and Params.AudioID > 0 then
    _SP.AudioUtil.PlayAudioAt2DSync(Params.AudioID)
  end
  if Params.WidgetName and #Params.WidgetName > 0 and type(SubModuleBase.OpenWidget) == "function" then
    SubModuleBase:OpenWidget(Params.WidgetName)
  end
end

function SystemFunctionHandleProxyBase:CloseWidget(SubModuleBase, Params)
  if _SP.SPUtil.IsNullOrEmpty(Params.WidgetName) then
    return
  end
  local view_model = SubModuleBase:GetViewModel()
  if nil == view_model then
    _SP.Logger.LogError("SystemFunctionHandleProxyBase:CloseWidget: View model not found !")
    return
  end
  local controller = view_model:GetWidgetLuaObject(Params.WidgetName)
  if nil == controller then
    _SP.Logger.LogError("SystemFunctionHandleProxyBase:CloseWidget: Controller not found by name = %s !", Params.WidgetName)
    return
  end
  if controller.bIsShow then
    view_model:CloseWidget(Params.WidgetName)
  else
    self:OnSystemFunctionDeActiveFinish()
  end
end

function SystemFunctionHandleProxyBase:OnSystemFunctionActiveFinish()
  if self.SystemFunctionHandle then
    self.SystemFunctionHandle:OnSystemFunctionActiveFinish()
  end
end

function SystemFunctionHandleProxyBase:OnSystemFunctionDeActiveFinish()
  if self.SystemFunctionHandle then
    self.SystemFunctionHandle:OnSystemFunctionDeActiveFinish()
  end
end

function SystemFunctionHandleProxyBase:IsSwitcherParamsValuable()
  return self.SwitchHandle ~= nil and self.SwitchHandle:IsSwitcherParamsValuable()
end

function SystemFunctionHandleProxyBase:SetSwitcherParams(SystemFunctionType, Params)
  if self.SwitchHandle then
    self.SwitchHandle:SetSwitcherParams(SystemFunctionType, Params)
  end
end

function SystemFunctionHandleProxyBase:SetSystemFunctionActive(SystemFunctionTypeList, Params)
  if self.SwitchHandle then
    self.SwitchHandle:SetSystemFunctionActive(SystemFunctionTypeList, Params)
  end
end

function SystemFunctionHandleProxyBase:GetTrackActionID()
  return self.SwitchHandle and self.SwitchHandle:GetTrackActionID() or nil
end

function SystemFunctionHandleProxyBase:SetTrackActiveParams(track_active_params)
  if self.SwitchHandle then
    self.SwitchHandle:SetTrackActiveParams(track_active_params)
  end
end

function SystemFunctionHandleProxyBase:AppendTrackActiveParams(SystemFunctionGroup, key, value)
  if self.SwitchHandle then
    self.SwitchHandle:AppendTrackActiveParams(SystemFunctionGroup, key, value)
  end
end

function SystemFunctionHandleProxyBase:SetTrackDeActiveParams(track_deactive_params)
  if self.SwitchHandle then
    self.SwitchHandle:SetTrackDeActiveParams(track_deactive_params)
  end
end

function SystemFunctionHandleProxyBase:AppendTrackDeActiveParams(SystemFunctionGroup, key, value)
  if self.SwitchHandle then
    self.SwitchHandle:AppendTrackDeActiveParams(SystemFunctionGroup, key, value)
  end
end

function SystemFunctionHandleProxyBase:TryExitSystem(DeActiveReason, DeActiveParams)
  if self.SwitchHandle then
    return self.SwitchHandle:OnSystemExit(DeActiveReason, DeActiveParams)
  end
  return false
end

function SystemFunctionHandleProxyBase:TryExitSystemToHUD(DeActiveReason, DeActiveParams)
  if self.SwitchHandle then
    self.SwitchHandle:OnSystemExitToHUD(DeActiveReason, DeActiveParams)
  end
end

function SystemFunctionHandleProxyBase:TryExitSystemToCriticalGroup(DeActiveReason, DeActiveParams)
  if self.SwitchHandle then
    self.SwitchHandle:OnSystemExitToCriticalGroup(DeActiveReason, DeActiveParams)
  end
end

return SystemFunctionHandleProxyBase
