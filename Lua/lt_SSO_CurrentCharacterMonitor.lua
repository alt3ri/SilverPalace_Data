local lt_SSO_CurrentCharacterMonitor = _SP.MakeClass("Module/CommonSubModule/SubModule_SystemStateObserver/Monitors/lt_SSO_MonitorBase")
local MonitorLogName = "lt_SSO_CurrentCharacterMonitor"

function lt_SSO_CurrentCharacterMonitor:OnConstruct_Derived()
  _SP.Logger.LogWithGFrameNumber("[%s] OnConstruct", MonitorLogName)
  self.CurrentTargetState = nil
  self.CharacterChangedHandle = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnRoleManagerCharacterChanged, self, self.OnRoleManagerCharacterChanged)
  if not self.CharacterChangedHandle then
    _SP.Logger.LogError("lt_SSO_CurrentCharacterMonitor:OnConstruct_Derived RegisterCppEvent OnRoleManagerCharacterChanged Failed")
  end
  self:RefreshCurrentCharacter()
end

function lt_SSO_CurrentCharacterMonitor:GetCurrentCharacterID()
  local RoleManagerModule = _SP.ModuleManager:GetSubModule("RoleManager")
  if not RoleManagerModule then
    return nil
  end
  return RoleManagerModule:GetCurrentCharacterID()
end

function lt_SSO_CurrentCharacterMonitor:RefreshCurrentCharacter()
  local CurrentCharacterID = self:GetCurrentCharacterID()
  if nil == CurrentCharacterID then
    return
  end
  self:OnStateChanged(CurrentCharacterID)
end

function lt_SSO_CurrentCharacterMonitor:OnRoleManagerCharacterChanged()
  self:RefreshCurrentCharacter()
end

function lt_SSO_CurrentCharacterMonitor:OnUnInitialize_Derived()
  _SP.Logger.LogWithGFrameNumber("[%s] OnUnInitialize", MonitorLogName)
  if self.CharacterChangedHandle then
    _SP.CppEventCenter:UnRegisterCppEvent(self.CharacterChangedHandle)
    self.CharacterChangedHandle = nil
  end
end

function lt_SSO_CurrentCharacterMonitor:GetName()
  return MonitorLogName
end

return _SP.LuaClass(lt_SSO_CurrentCharacterMonitor)
