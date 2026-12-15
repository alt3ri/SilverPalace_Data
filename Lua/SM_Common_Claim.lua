local SM_Common_Claim = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_Claim.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_Claim/SMC_Common_Claim"):New()
SM_Common_Claim.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_Claim/SL_Common_Claim"):New()

function SM_Common_Claim:OnConstruct(MainModuleConfig)
end

function SM_Common_Claim:OnInitialize(MainModuleConfig)
end

function SM_Common_Claim:OnUnInitialize()
end

function SM_Common_Claim:IsPauseTypeEnabled(PauseType)
  local PauseTypes = self.SubModuleConfig.PauseTypes
  return nil ~= PauseTypes and true == PauseTypes[PauseType]
end

function SM_Common_Claim:ApplyGlobalPauseToSubSystems(bIsPause)
  for _, SubSystem in pairs(self.SubSystems) do
    if SubSystem.SetGlobalPause ~= nil then
      SubSystem:SetGlobalPause(bIsPause)
    end
  end
end

function SM_Common_Claim:EnterPause(PauseType)
  if self.bGlobalPaused == true or not self:IsPauseTypeEnabled(PauseType) then
    return
  end
  self.bGlobalPaused = true
  self:ApplyGlobalPauseToSubSystems(true)
end

function SM_Common_Claim:ExitPause(PauseType)
  if self.bGlobalPaused ~= true or not self:IsPauseTypeEnabled(PauseType) then
    return
  end
  for Type in pairs(self.SubModuleConfig.PauseTypes) do
    if self:IsGlobalSystemPauseActive(Type) then
      return
    end
  end
  self.bGlobalPaused = nil
  self:ApplyGlobalPauseToSubSystems(false)
end

function SM_Common_Claim:DebugDraw()
  self.SubSystems.ClaimSystem:DebugDraw()
end

function SM_Common_Claim:SetClaimTypeEnabled(ClaimType, bEnabled)
  self.SubSystems.ClaimSystem:SetClaimTypeEnabled(ClaimType, bEnabled)
end

function SM_Common_Claim:LeaveChair()
  self.SubSystems.ClaimSystem:LeaveChair()
end

return SM_Common_Claim
