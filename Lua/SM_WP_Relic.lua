local SM_WP_Relic = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_WP_Relic.SubModuleConfig = _SP.MakeClass("Module/MainModule_WantedPoster/SM_WP_Relic/SMC_WP_Relic"):New()
SM_WP_Relic.SystemListConfig = _SP.MakeClass("Module/MainModule_WantedPoster/SM_WP_Relic/SL_WP_Relic"):New()

function SM_WP_Relic:OnConstruct(MainModuleConfig)
  self.Delegate_ChooseRelic = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_RelicDataUpdated = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_RelicSelectedSucceeded = _SP.DeclarationUtil.LuaMultiCastDelegate()
end

function SM_WP_Relic:OnInitialize(MainModuleConfig)
  self.RelicSys = self:GetSubModuleSystem("Relic")
end

function SM_WP_Relic:OnUnInitialize()
end

function SM_WP_Relic:GetRelicList()
  return _SP.SPUtil.MakeDeepConst(self.RelicSys:GetRelicList())
end

function SM_WP_Relic:GetCurRelicRewardInfo()
  return _SP.SPUtil.MakeDeepConst(self.RelicSys:GetCurRelicRewardInfo())
end

function SM_WP_Relic:ConfirmRelicSelect(AwardID, RelicID)
  if type(RelicID) ~= "number" or type(AwardID) ~= "number" then
    return false
  end
  self.RelicSys:SendRelicSelect_Req(AwardID, RelicID)
  return true
end

function SM_WP_Relic:GetRelicAffix(TargetList)
  if not TargetList or 0 == #TargetList or not self.RelicSys then
    return {}
  end
  return self.RelicSys:GetTargetRelicAffix(TargetList)
end

function SM_WP_Relic:DispatchNewRelicEvent(RelicInfo)
  if self.RelicSys then
    self.RelicSys:Event_NewRelic(RelicInfo)
  end
end

function SM_WP_Relic:RegisterChooseRelicDelegate(luaObject, callback)
  return self.Delegate_ChooseRelic:Register(luaObject, callback)
end

function SM_WP_Relic:UnRegisterChooseRelicDelegate(BindID)
  if self.Delegate_ChooseRelic then
    self.Delegate_ChooseRelic:UnRegister(BindID)
  end
end

function SM_WP_Relic:RegisterRelicDataDelegate(luaObject, callback)
  return self.Delegate_RelicDataUpdated:Register(luaObject, callback)
end

function SM_WP_Relic:UnRegisterRelicDataDelegate(BindID)
  if self.Delegate_RelicDataUpdated then
    self.Delegate_RelicDataUpdated:UnRegister(BindID)
  end
end

function SM_WP_Relic:RegisterRelicSelectedSucceededDelegate(luaObject, callback)
  self.Delegate_RelicSelectedSucceeded:Register(luaObject, callback)
end

function SM_WP_Relic:UnRegisterRelicSelectedSucceededDelegate(BindID)
  if self.Delegate_RelicSelectedSucceeded then
    self.Delegate_RelicSelectedSucceeded:UnRegister(BindID)
  end
end

return SM_WP_Relic
