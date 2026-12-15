local SM_Common_StreamingSourceLoad = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_StreamingSourceLoad.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_StreamingSourceLoad/SMC_Common_StreamingSourceLoad"):New()
SM_Common_StreamingSourceLoad.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_StreamingSourceLoad/SL_Common_StreamingSourceLoad"):New()

function SM_Common_StreamingSourceLoad:OnInitialize(MainModuleConfig)
end

function SM_Common_StreamingSourceLoad:OnUnInitialize()
end

function SM_Common_StreamingSourceLoad:NeedAutoTickSystem()
  return false
end

function SM_Common_StreamingSourceLoad:RequestStreamingSource(RequestSystem, Location, Radius, bAutoDestroyOnComplete, MaxWaitingTime, bRegisterToLESystem, bOnlyBuildings)
  return self.SubSystems.NewStreamingSourceSystem:RequestStreamingSource(RequestSystem, Location, Radius, bAutoDestroyOnComplete, MaxWaitingTime, bRegisterToLESystem, bOnlyBuildings)
end

function SM_Common_StreamingSourceLoad:QuitStreamingSource(Handle)
  self.SubSystems.NewStreamingSourceSystem:QuitStreamingSource(Handle)
end

function SM_Common_StreamingSourceLoad:RequestGlobalStreamingSource(RequestSystem, Location, Radius, bAutoDestroyOnComplete, MaxWaitingTime, bRegisterToLESystem, bOnlyBuildings)
  return self.SubSystems.NewStreamingSourceSystem:RequestGlobalStreamingSource(RequestSystem, Location, Radius, bAutoDestroyOnComplete, MaxWaitingTime, bRegisterToLESystem, bOnlyBuildings)
end

function SM_Common_StreamingSourceLoad:UpdateStreamingSourceLocation(Handle, NewLocation)
  self.SubSystems.NewStreamingSourceSystem:UpdateStreamingSourceLocation(Handle, NewLocation)
end

function SM_Common_StreamingSourceLoad:GetLoadingState(Handle)
  return self.SubSystems.NewStreamingSourceSystem:GetLoadingState(Handle)
end

function SM_Common_StreamingSourceLoad:IsStreamingCompleted(Handle)
  return self.SubSystems.NewStreamingSourceSystem:IsStreamingCompleted(Handle)
end

function SM_Common_StreamingSourceLoad:EnablePlayerFollowStreamingSource(Radius)
  self.SubSystems.NewStreamingSourceSystem:EnablePlayerFollowStreamingSource(Radius)
end

function SM_Common_StreamingSourceLoad:DisablePlayerFollowStreamingSource()
  self.SubSystems.NewStreamingSourceSystem:DisablePlayerFollowStreamingSource()
end

function SM_Common_StreamingSourceLoad:Register_Delegate_StreamingLoad_StateChange(luaObject, callback)
  return self.SubSystems.NewStreamingSourceSystem:Register_Delegate_NewStreamingSource_StateChange(luaObject, callback)
end

function SM_Common_StreamingSourceLoad:Unregister_Delegate_StreamingLoad_StateChange(BindID)
  self.SubSystems.NewStreamingSourceSystem:Unregister_Delegate_NewStreamingSource_StateChange(BindID)
end

return SM_Common_StreamingSourceLoad
