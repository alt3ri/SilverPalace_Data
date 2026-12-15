local SM_WP_WantedPosterRevive = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_WP_WantedPosterRevive.SubModuleConfig = _SP.MakeClass("Module/MainModule_WantedPoster/SM_WP_WantedPosterRevive/SMC_WP_WantedPosterRevive"):New()
SM_WP_WantedPosterRevive.SystemListConfig = _SP.MakeClass("Module/MainModule_WantedPoster/SM_WP_WantedPosterRevive/SL_WP_WantedPosterRevive"):New()

function SM_WP_WantedPosterRevive:OnConstruct(MainModuleConfig)
end

function SM_WP_WantedPosterRevive:OnInitialize(MainModuleConfig)
end

function SM_WP_WantedPosterRevive:OnUnInitialize()
end

function SM_WP_WantedPosterRevive:OpenRevivePopup()
  return self:GetReviveSystem():OpenRevivePopup()
end

function SM_WP_WantedPosterRevive:CloseRevivePopup(CloseReason)
  return self:GetReviveSystem():CloseRevivePopup(CloseReason)
end

function SM_WP_WantedPosterRevive:RequestRevive(CharacterIDs)
  return self:GetReviveSystem():RequestRevive(CharacterIDs)
end

function SM_WP_WantedPosterRevive:RegisterRevivePopupClose(Luaobject, Callback, ...)
  return self:GetReviveSystem().OnRevivePopupClose:Register(Luaobject, Callback, ...)
end

function SM_WP_WantedPosterRevive:UnregisterRevivePopupClose(BindID)
  return self:GetReviveSystem().OnRevivePopupClose:UnRegister(BindID)
end

function SM_WP_WantedPosterRevive:UpdateReviveCount(ReviveCount)
  return self:GetReviveSystem():UpdateReviveCount(ReviveCount)
end

function SM_WP_WantedPosterRevive:GetReviveCount()
  return self:GetReviveSystem():GetReviveCount()
end

function SM_WP_WantedPosterRevive:GetRevivableCharacterIDList()
  return self:GetReviveSystem():GetRevivableCharacterIDList()
end

function SM_WP_WantedPosterRevive:GetReviveSystem()
  return self:GetSubModuleSystem("Revive")
end

return SM_WP_WantedPosterRevive
