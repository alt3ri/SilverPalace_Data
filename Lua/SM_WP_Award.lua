local SM_WP_Award = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_WP_Award.SubModuleConfig = _SP.MakeClass("Module/MainModule_WantedPoster/SM_WP_Award/SMC_WP_Award"):New()
SM_WP_Award.SystemListConfig = _SP.MakeClass("Module/MainModule_WantedPoster/SM_WP_Award/SL_WP_Award"):New()

function SM_WP_Award:OnConstruct(MainModuleConfig)
  self.Delegate_Award_CloseAll = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.AwardDataSys = self:GetSubModuleSystem("AwardData")
end

function SM_WP_Award:OnInitialize(MainModuleConfig)
end

function SM_WP_Award:OnUnInitialize()
end

function SM_WP_Award:RefreshAward(awardUID, awardID)
  if self.AwardDataSys ~= nil then
    self.AwardDataSys:Req_WantedAwardRefresh(awardUID, awardID)
  end
end

function SM_WP_Award:RegisterBlessDataDelegate(luaObject, callback)
  return self.Delegate_Award_CloseAll:Register(luaObject, callback)
end

function SM_WP_Award:UnRegisterBlessDataDelegate(BindID)
  if self.Delegate_Award_CloseAll ~= nil and nil ~= BindID then
    self.Delegate_Award_CloseAll:UnRegister(BindID)
  end
end

return SM_WP_Award
