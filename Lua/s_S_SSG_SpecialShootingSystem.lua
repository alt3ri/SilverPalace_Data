local s_S_SSG_SpecialShootingSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_S_SSG_SpecialShootingSystem:OnConstruct(waitingList)
  self.GameplayID = 0
end

function s_S_SSG_SpecialShootingSystem:OnInitialize(waitingList)
end

function s_S_SSG_SpecialShootingSystem:OnInitializeNetworkData(waitingList)
end

function s_S_SSG_SpecialShootingSystem:OnActive()
end

function s_S_SSG_SpecialShootingSystem:OnClear(waitingList)
  local RoleManager = _SP.ModuleManager:GetSubModule("RoleManager")
  if RoleManager then
    RoleManager:RequestExtraPSMUnLoad("SM_NikkeShoot")
    RoleManager:RequestExtraPSMUnLoad("SM_ExtraStrafe")
  end
end

function s_S_SSG_SpecialShootingSystem:OnUnInitialize()
end

function s_S_SSG_SpecialShootingSystem:OnPostActive()
  local RoleManager = _SP.ModuleManager:GetSubModule("RoleManager")
  if RoleManager then
    RoleManager:RequestExtraPSMLoad("SM_NikkeShoot")
    RoleManager:RequestExtraPSMLoad("SM_ExtraStrafe")
  else
    _SP.Logger.LogError("s_S_SSG_SpecialShootingSystem:OnPostActive invalid RoleManager")
  end
end

return s_S_SSG_SpecialShootingSystem
