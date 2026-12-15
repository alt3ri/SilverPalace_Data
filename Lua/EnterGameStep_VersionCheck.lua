local EnterGameDefines = require("Module/MainModule_LoginV1/SM_LoginV1_LoginV1/ModuleSystem/EnterGame/EnterGameDefines")
local EnterGameStep_VersionCheck = {}
EnterGameStep_VersionCheck.__index = EnterGameStep_VersionCheck

function EnterGameStep_VersionCheck.New()
  local self = setmetatable({}, EnterGameStep_VersionCheck)
  self.Name = EnterGameDefines.StepName.VersionCheck
  self.waiting = false
  self.chain = nil
  return self
end

function EnterGameStep_VersionCheck.IsEnabled()
  return _SP.VersionUpdateManager.IsHotUpdate == true
end

function EnterGameStep_VersionCheck:TryPass(chain)
  if not EnterGameStep_VersionCheck.IsEnabled() then
    _SP.Logger.Log("[LoginProcedure] EnterGameStep_VersionCheck skipped (not hot-update package)")
    return true
  end
  if _SP.VersionUpdateManager.VersionQuery:IsPassed() then
    return true
  end
  if self.waiting then
    return false
  end
  _SP.Logger.Log("[LoginProcedure] EnterGameStep_VersionCheck:TryPass version not checked, forcing query")
  self.waiting = true
  self.chain = chain
  _SP.VersionUpdateManager.VersionQuery:Query(true)
  return false
end

function EnterGameStep_VersionCheck:Cancel()
  self.waiting = false
  self.chain = nil
end

function EnterGameStep_VersionCheck:OnVersionChecked(bPassed, textId)
  if not self.waiting then
    return
  end
  local chain = self.chain
  self.waiting = false
  self.chain = nil
  if bPassed then
    chain:OnStepPassed(self)
  else
    chain:OnStepFailed(self, textId)
  end
end

return EnterGameStep_VersionCheck
