local MainModule_PlotActorUnitTest = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.MainModuleBase)
MainModule_PlotActorUnitTest.MainModuleConfig = _SP.MakeClass("Module/MainModule_PlotActorUnitTest/MainModuleConfig_PlotActorUnitTest"):New()
MainModule_PlotActorUnitTest.SubModuleListConfig = _SP.MakeClass("Module/MainModule_PlotActorUnitTest/SubModuleList_PlotActorUnitTest"):New()
MainModule_PlotActorUnitTest.PlotActorManagerSystemReady = false
MainModule_PlotActorUnitTest.BWNPCMgrSystemReadySystemReady = false

function MainModule_PlotActorUnitTest:OnConstruct(FromModule, ToModule)
end

function MainModule_PlotActorUnitTest:OnInitialize(MainModuleConfig)
  self.PlotActorManagerSystemReady = false
  self.BWNPCMgrSystemReadySystemReady = false
end

function MainModule_PlotActorUnitTest:OnUnInitialize(FromModule, ToModule)
end

function MainModule_PlotActorUnitTest:OnCoreTick(DeltaTime)
  if self.PlotActorManagerSystemReady == false and self:GetSubModule("SM_Common_PlotActorManager"):IsReady() then
    self:GetSubModule("SM_Common_PlotActorManager"):PreOrderAll()
    self.PlotActorManagerSystemReady = true
  end
  if true == self.BWNPCMgrSystemReadySystemReady then
    local showingSocket = self:GetSubModule("SM_Common_NPCAvatar"):UnitTestActorGetShowSocketLocation()
  end
end

function MainModule_PlotActorUnitTest:NeedAutoTickMainModule()
  return true
end

return MainModule_PlotActorUnitTest
