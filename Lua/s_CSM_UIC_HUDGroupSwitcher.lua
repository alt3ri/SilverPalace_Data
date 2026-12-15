local s_CSM_UIC_HUDGroupSwitcher = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_UIC_HUDGroupSwitcher:OnConstruct(waitingList)
  self.CurHUDGroup = nil
end

function s_CSM_UIC_HUDGroupSwitcher:OnInitialize(waitingList)
  self.ProxyHandle = self.ParentSubModule:InitializeSubSystemFunctionHandle(self, {
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.SwitchHUDGroup
  })
end

function s_CSM_UIC_HUDGroupSwitcher:OnUnInitialize()
end

function s_CSM_UIC_HUDGroupSwitcher:OnSystemFunctionEnable(Params, SystemFunctionType)
  local EnableParams = Params.EnableParams
  if not EnableParams then
    return
  end
  local AreaCheckerParams = EnableParams[_SP.DataManager.DataEnumTypeConfig.SystemDisableSource.AreaChecker]
  if AreaCheckerParams and AreaCheckerParams.SystemParam then
    local HUDGroup = AreaCheckerParams.SystemParam.SwitchHUDGroup
    if HUDGroup then
      self:TrySwitchHUD(HUDGroup)
    end
  end
end

function s_CSM_UIC_HUDGroupSwitcher:OnSystemFunctionDisable(Params, SystemFunctionType)
  self:ExitCurSwitcherHUD()
end

function s_CSM_UIC_HUDGroupSwitcher:TrySwitchHUD(HUDGroup)
  if not HUDGroup or type(HUDGroup) ~= "string" then
    _SP.Logger.LogWarn("s_CSM_UIC_HUDGroupSwitcher:TrySwitcherHUD - HUDGroup  %s is not Valid", tostring(HUDGroup))
    return
  end
  if self.CurHUDGroup ~= HUDGroup then
    self.CurHUDGroup = HUDGroup
    self.SwitchHandle = _SP.SystemFunctionController:SwitchBackgroundGroup(HUDGroup, _SP.DataManager.DataEnumTypeConfig.SystemFunctionGroupSwitchReason.SystemLogic)
    _SP.Logger.LogFormat("s_CSM_UIC_HUDGroupSwitcher:TrySwitcherHUD - Switch to %s", tostring(HUDGroup))
  else
    _SP.Logger.LogWarn("s_CSM_UIC_HUDGroupSwitcher:TrySwitcherHUD - Already in %s", tostring(HUDGroup))
  end
end

function s_CSM_UIC_HUDGroupSwitcher:ExitCurSwitcherHUD()
  if self.SwitchHandle then
    self.SwitchHandle:OnSystemExit()
    self.SwitchHandle = nil
    self.CurHUDGroup = nil
  end
end

return s_CSM_UIC_HUDGroupSwitcher
