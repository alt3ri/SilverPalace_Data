local s_CSM_FRUI_FollowRewardUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_FRUI_FollowRewardUI:OnInitialize()
  self.HandleProxy = self.ParentSubModule:InitializeSubSystemFunctionHandle(self, {
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.FollowRewardUI,
    WidgetName = "UMG_FollowReward_Main"
  })
  self:_ApplyOfficialPackageGate()
end

function s_CSM_FRUI_FollowRewardUI:OnUnInitialize()
  self.HandleProxy = nil
end

function s_CSM_FRUI_FollowRewardUI:OnSystemFunctionActive(Params, SystemFunctionType)
  if self:_ApplyOfficialPackageGate() then
    return
  end
  local FollowRewardModule = self:GetOtherSubModule("FollowReward")
  if FollowRewardModule then
    FollowRewardModule:RequestFollowRewardState()
  end
  local Proxy = self.ParentSubModule:GetSystemFunctionHandleProxy(SystemFunctionType)
  if nil == Proxy then
    return
  end
  Proxy:OpenWidget(self.ParentSubModule, Proxy.FunctionHandleParam)
end

function s_CSM_FRUI_FollowRewardUI:OnSystemFunctionDeActive(Params, SystemFunctionType)
  if self.ViewModel then
    self.ViewModel:CloseWidget("UMG_FollowReward_QRCode")
  end
  local Proxy = self.ParentSubModule:GetSystemFunctionHandleProxy(SystemFunctionType)
  if nil == Proxy then
    return
  end
  Proxy:CloseWidget(self.ParentSubModule, Proxy.FunctionHandleParam)
end

function s_CSM_FRUI_FollowRewardUI:_ApplyOfficialPackageGate()
  if not _SP.CPPUtil.IsCNRegion() then
    return false
  end
  if _SP.CPPUtil.IsOfficialPackage() then
    return false
  end
  _SP.SystemFunctionController:SetSystemFunctionUnlockState(_SP.SystemFunctionController.Config.SystemFunctionType.FollowRewardUI, 0, "FollowReward")
  if self.HandleProxy then
    self.HandleProxy:TryExitSystem()
  end
  return true
end

function s_CSM_FRUI_FollowRewardUI:TryExitSystem()
  if self.HandleProxy then
    self.HandleProxy:TryExitSystem()
  end
end

return s_CSM_FRUI_FollowRewardUI
