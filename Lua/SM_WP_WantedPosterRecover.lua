local SM_WP_WantedPosterRecover = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_WP_WantedPosterRecover.SubModuleConfig = _SP.MakeClass("Module/MainModule_WantedPoster/SM_WP_WantedPosterRecover/SMC_WP_WantedPosterRecover"):New()
SM_WP_WantedPosterRecover.SystemListConfig = _SP.MakeClass("Module/MainModule_WantedPoster/SM_WP_WantedPosterRecover/SL_WP_WantedPosterRecover"):New()

function SM_WP_WantedPosterRecover:OnConstruct(MainModuleConfig)
end

function SM_WP_WantedPosterRecover:OnInitialize(MainModuleConfig)
end

function SM_WP_WantedPosterRecover:OnUnInitialize()
end

function SM_WP_WantedPosterRecover:RequestRecover()
  return self.SubSystems.Recover:RequestRecover()
end

function SM_WP_WantedPosterRecover:RegisterRecoverResult(Luaobject, Callback, ...)
  return self.SubSystems.Recover.OnRecoverResultCallback:Register(Luaobject, Callback, ...)
end

function SM_WP_WantedPosterRecover:UnregisterRecoverResult(BindID)
  return self.SubSystems.Recover.OnRecoverResultCallback:UnRegister(BindID)
end

return SM_WP_WantedPosterRecover
