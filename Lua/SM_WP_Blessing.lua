local SM_WP_Blessing = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_WP_Blessing.SubModuleConfig = _SP.MakeClass("Module/MainModule_WantedPoster/SM_WP_Blessing/SMC_WP_Blessing"):New()
SM_WP_Blessing.SystemListConfig = _SP.MakeClass("Module/MainModule_WantedPoster/SM_WP_Blessing/SL_WP_Blessing"):New()

function SM_WP_Blessing:OnConstruct(MainModuleConfig)
  self.Delegate_ChooseBlessing = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_BlessDataUpdated = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_BondLevelUp = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_BlessSelectedSuccessed = _SP.DeclarationUtil.LuaMultiCastDelegate()
end

function SM_WP_Blessing:OnInitialize(MainModuleConfig)
  self.BlessSys = self:GetSubModuleSystem("Blessing")
end

function SM_WP_Blessing:OnUnInitialize()
end

function SM_WP_Blessing:GetWPBlessInfo()
  return _SP.SPUtil.MakeDeepConst(self.BlessSys:GetBlessInfo())
end

function SM_WP_Blessing:GetWPBondInfo()
  return _SP.SPUtil.MakeDeepConst(self.BlessSys:GetBondInfo())
end

function SM_WP_Blessing:ConfirmBlessingSelect(awardID, blessID)
  if type(blessID) ~= "number" or type(awardID) ~= "number" then
    return false
  end
  self.BlessSys:Req_ConfirmBlessingSelect(awardID, blessID)
  return true
end

function SM_WP_Blessing:DispatchNewBlessEvent(BlessInfo)
  if self.BlessSys then
    self.BlessSys:Event_NewBlessing(BlessInfo)
  end
end

function SM_WP_Blessing:GetCurBlessRewardInfo()
  return _SP.SPUtil.MakeDeepConst(self.BlessSys:GetCurBlessRewardInfo())
end

function SM_WP_Blessing:RegisterChooseBlessingDelegate(luaObject, callback)
  return self.Delegate_ChooseBlessing:Register(luaObject, callback)
end

function SM_WP_Blessing:UnRegisterChooseBlessingDelegate(BindID)
  if self.Delegate_ChooseBlessing ~= nil and nil ~= BindID then
    self.Delegate_ChooseBlessing:UnRegister(BindID)
  end
end

function SM_WP_Blessing:RegisterBlessDataDelegate(luaObject, callback)
  return self.Delegate_BlessDataUpdated:Register(luaObject, callback)
end

function SM_WP_Blessing:UnRegisterBlessDataDelegate(BindID)
  if self.Delegate_BlessDataUpdated ~= nil and nil ~= BindID then
    self.Delegate_BlessDataUpdated:UnRegister(BindID)
  end
end

function SM_WP_Blessing:RegisterBondLevelUpDelegate(luaObject, callback)
  return self.Delegate_BondLevelUp:Register(luaObject, callback)
end

function SM_WP_Blessing:UnRegisterBondLevelUpDelegate(BindID)
  if self.Delegate_BondLevelUp ~= nil and nil ~= BindID then
    self.Delegate_BondLevelUp:UnRegister(BindID)
  end
end

function SM_WP_Blessing:RegisterBlessSelectedSuccessedDelegate(luaObject, callback)
  return self.Delegate_BlessSelectedSuccessed:Register(luaObject, callback)
end

function SM_WP_Blessing:UnRegisterBlessSelectedSuccessedDelegate(BindID)
  if self.Delegate_BlessSelectedSuccessed ~= nil and nil ~= BindID then
    self.Delegate_BlessSelectedSuccessed:UnRegister(BindID)
  end
end

function SM_WP_Blessing:GetBlessBattleEffect()
  local ret = _SP.SPUtil.MakeConst(self.BlessSys.BattleEffect)
  return ret
end

return SM_WP_Blessing
