local SM_Common_PlotActorManager = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_PlotActorManager.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_PlotActorManager/SMC_Common_PlotActorManager"):New()
SM_Common_PlotActorManager.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_PlotActorManager/SL_Common_PlotActorManager"):New()

function SM_Common_PlotActorManager:OnInitialize(MainModuleConfig)
end

function SM_Common_PlotActorManager:NeedAutoTickSystem()
  return true
end

function SM_Common_PlotActorManager:OnUnInitialize(MainModuleConfig)
end

function SM_Common_PlotActorManager:PreOrderAll(...)
  self.SubSystems.PlotActorManager:PreOrderAll()
end

function SM_Common_PlotActorManager:IsReady(...)
  return self.SubSystems.PlotActorManager:IsReady()
end

return SM_Common_PlotActorManager
