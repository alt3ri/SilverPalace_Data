local SM_WP_Adventure = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_WP_Adventure.SubModuleConfig = _SP.MakeClass("Module/MainModule_WantedPoster/SM_WP_Adventure/SMC_WP_Adventure"):New()
SM_WP_Adventure.SystemListConfig = _SP.MakeClass("Module/MainModule_WantedPoster/SM_WP_Adventure/SL_WP_Adventure"):New()

function SM_WP_Adventure:OnConstruct(MainModuleConfig)
end

function SM_WP_Adventure:OnInitialize(MainModuleConfig)
  self.AdvSys = self:GetSubModuleSystem("Adventure")
  self.Delegate_NextAdvContent = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_AdventureEnd = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_AdventureStart = _SP.DeclarationUtil.LuaMultiCastDelegate()
end

function SM_WP_Adventure:OnUnInitialize()
  self.AdvSys = nil
end

function SM_WP_Adventure:ShowAdventure(adventureID)
  if self.AdvSys then
    self.AdvSys:ShowAdventure(adventureID)
  end
end

function SM_WP_Adventure:GetCurAdvFirstAndLastID()
  if self.AdvSys then
    local firstDialogID = self.AdvSys:GetFirstDialogID()
    return firstDialogID, self.AdvSys.CurDialogID
  end
  return 0, 0
end

function SM_WP_Adventure:GetCurAdvDialog(dialogID)
  if self.AdvSys then
    return self.AdvSys:GetAdvDialogInfo(dialogID)
  end
  return {}
end

function SM_WP_Adventure:MarkAsRead(optionID)
  if self.AdvSys then
    return self.AdvSys:MarkAsReadDialog(optionID)
  end
  return 0
end

function SM_WP_Adventure:GetAdventureRecord()
  if self.AdvSys then
    return self.AdvSys:GetAdventureRecord()
  end
end

function SM_WP_Adventure:GetNextContent(curDialogID)
  if self.AdvSys then
    return self.AdvSys:GetNextContent(curDialogID)
  end
end

function SM_WP_Adventure:RegisterNextAdvContentDelegate(luaObject, callback)
  return self.Delegate_NextAdvContent:Register(luaObject, callback)
end

function SM_WP_Adventure:UnRegisterNextAdvContentDelegate(BindID)
  if self.Delegate_NextAdvContent then
    self.Delegate_NextAdvContent:UnRegister(BindID)
  end
end

function SM_WP_Adventure:RegisterAdventureEndDelegate(luaObject, callback)
  return self.Delegate_AdventureEnd:Register(luaObject, callback)
end

function SM_WP_Adventure:UnRegisterAdventureEndDelegate(BindID)
  if self.Delegate_AdventureEnd then
    self.Delegate_AdventureEnd:UnRegister(BindID)
  end
end

function SM_WP_Adventure:RegisterAdventureStartDelegate(luaObject, callback)
  return self.Delegate_AdventureStart:Register(luaObject, callback)
end

function SM_WP_Adventure:UnRegisterAdventureStartDelegate(BindID)
  if self.Delegate_AdventureStart then
    self.Delegate_AdventureStart:UnRegister(BindID)
  end
end

return SM_WP_Adventure
