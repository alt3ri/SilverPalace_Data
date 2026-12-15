local MainModule_BigWorld = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.MainModuleBase)
MainModule_BigWorld.MainModuleConfig = _SP.MakeClass("Module/MainModule_BigWorld/MainModuleConfig_BigWorld"):New()
MainModule_BigWorld.SubModuleListConfig = _SP.MakeClass("Module/MainModule_BigWorld/SubModuleList_BigWorld"):New()

function MainModule_BigWorld:OnConstruct()
end

function MainModule_BigWorld:OnInitialize()
  self.UnInitialized = false
end

function MainModule_BigWorld:OnUnInitialize()
  if self.UnInitialized == true then
    return
  end
  self.SwitcherHandle = nil
  self.UnInitialized = true
end

function MainModule_BigWorld:IsMainModuleInitializeBySelf()
  return false
end

function MainModule_BigWorld:GetDefaultInitializeSubModuleGroup(...)
  return {"CommonUI"}
end

return MainModule_BigWorld
