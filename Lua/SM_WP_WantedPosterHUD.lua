local SM_WP_WantedPosterHUD = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_WP_WantedPosterHUD.SubModuleConfig = _SP.MakeClass("Module/MainModule_WantedPoster/SM_WP_WantedPosterHUD/SMC_WP_WantedPosterHUD"):New()
SM_WP_WantedPosterHUD.SystemListConfig = _SP.MakeClass("Module/MainModule_WantedPoster/SM_WP_WantedPosterHUD/SL_WP_WantedPosterHUD"):New()

function SM_WP_WantedPosterHUD:OnInitialize(MainModuleConfig)
end

function SM_WP_WantedPosterHUD:OnUnInitialize()
end

function SM_WP_WantedPosterHUD:NeedAutoTickSystem()
  return true
end

function SM_WP_WantedPosterHUD:RegisterOnBattleEndPopupEnd(LuaObject, Callback)
  local MainSystem = self:GetSubModuleSystem("Main")
  if MainSystem then
    return MainSystem.MulticastDelegate_OnBattleEndPopupEnd:Register(LuaObject, Callback)
  end
end

function SM_WP_WantedPosterHUD:UnRegisterOnBattleEndPopupEnd(Handle)
  local MainSystem = self:GetSubModuleSystem("Main")
  if MainSystem then
    MainSystem.MulticastDelegate_OnBattleEndPopupEnd:UnRegister(Handle)
  end
end

return SM_WP_WantedPosterHUD
