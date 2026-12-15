local SM_WP_WantedMap = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_WP_WantedMap.SubModuleConfig = _SP.MakeClass("Module/MainModule_WantedPoster/SM_WP_WantedMap/SMC_WP_WantedMap"):New()
SM_WP_WantedMap.SystemListConfig = _SP.MakeClass("Module/MainModule_WantedPoster/SM_WP_WantedMap/SL_WP_WantedMap"):New()

function SM_WP_WantedMap:OnConstruct(MainModuleConfig)
  self.EventStatusUpdateDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
end

function SM_WP_WantedMap:OnInitialize(MainModuleConfig)
end

function SM_WP_WantedMap:OnUnInitialize()
end

function SM_WP_WantedMap:GetFlowData()
  local System = self.SubSystems.WantedMap
  return System:GetFlowData()
end

function SM_WP_WantedMap:GetEventStatus(EventID)
  local System = self.SubSystems.WantedMap
  return System:GetEventStatus(EventID)
end

function SM_WP_WantedMap:RegisterEventStatusUpdateDelegate(LuaObject, Callback)
  return self.EventStatusUpdateDelegate:Register(LuaObject, Callback)
end

function SM_WP_WantedMap:UnRegisterEventStatusUpdateDelegate(BindID)
  self.EventStatusUpdateDelegate:UnRegister(BindID)
end

function SM_WP_WantedMap:GetStartPointMapPosAndAngle(MapStatus)
  local System = self.SubSystems.WantedMap
  return System:GetStartPointMapPosAndAngle(MapStatus)
end

return SM_WP_WantedMap
