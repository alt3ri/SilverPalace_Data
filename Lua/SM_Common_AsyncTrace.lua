local SM_Common_AsyncTrace = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_AsyncTrace.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_AsyncTrace/SMC_Common_AsyncTrace"):New()
SM_Common_AsyncTrace.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_AsyncTrace/SL_Common_AsyncTrace"):New()

function SM_Common_AsyncTrace:OnConstruct(MainModuleConfig)
end

function SM_Common_AsyncTrace:OnInitialize(MainModuleConfig)
end

function SM_Common_AsyncTrace:OnUnInitialize()
end

function SM_Common_AsyncTrace:AsyncLineTraceByChannel(HitTypes, SPAsyncTraceType, Start, End, Velocity)
  self.SubSystems.AsyncTraceManager:AsyncLineTraceByChannel(HitTypes, SPAsyncTraceType, Start, End, Velocity)
end

function SM_Common_AsyncTrace:AsyncSweepByChannel(HitTypes, SPAsyncTraceType, Start, End, Velocity, Rot, SweepShape, Extent)
  self.SubSystems.AsyncTraceManager:AsyncSweepByChannel(HitTypes, SPAsyncTraceType, Start, End, Velocity, Rot, SweepShape, Extent)
end

function SM_Common_AsyncTrace:SetChaosEnable(bEnable)
  self.SubSystems.AsyncTraceManager:SetChaosEnable(bEnable)
end

return SM_Common_AsyncTrace
