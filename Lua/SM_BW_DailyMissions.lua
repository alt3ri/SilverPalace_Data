local SM_BW_DailyMissions = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_BW_DailyMissions.SubModuleConfig = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_DailyMissions/SMC_BW_DailyMissions"):New()
SM_BW_DailyMissions.SystemListConfig = _SP.MakeClass("Module/MainModule_BigWorld/SM_BW_DailyMissions/SL_BW_DailyMissions"):New()

function SM_BW_DailyMissions:OnConstruct(MainModuleConfig)
  self.Delegate_DailyMissionInfo = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_DailyMissionActivePoint = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_DailyMissionReward = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.Delegate_DailyMissionRefresh = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.DailyMissionsSys = self:GetSubModuleSystem("DailyMissions")
end

function SM_BW_DailyMissions:OnInitialize(MainModuleConfig)
  _SP.SystemFunctionController:RegisterSystemParamCheckFunction(_SP.SystemFunctionController.Config.SystemFunctionType.DetectiveGuide, self, self.CheckJumpParamValid)
end

function SM_BW_DailyMissions:OnUnInitialize()
  _SP.SystemFunctionController:UnRegisterSystemParamCheckFunction(_SP.SystemFunctionController.Config.SystemFunctionType.DetectiveGuide)
  if self.Delegate_DailyMissionInfo then
    self.Delegate_DailyMissionInfo = nil
  end
  if self.Delegate_DailyMissionActivePoint then
    self.Delegate_DailyMissionActivePoint = nil
  end
  if self.Delegate_DailyMissionReward then
    self.Delegate_DailyMissionReward = nil
  end
  if self.Delegate_DailyMissionRefresh then
    self.Delegate_DailyMissionRefresh = nil
  end
  self.DailyMissionsSys = nil
end

function SM_BW_DailyMissions:GetDailyMissionsInfo()
  return _SP.SPUtil.MakeDeepConst(self.DailyMissionsSys:GetDailyMissionsInfo())
end

function SM_BW_DailyMissions:GetDailyMissionsReward()
  return _SP.SPUtil.MakeDeepConst(self.DailyMissionsSys:GetDailyMissionReward())
end

function SM_BW_DailyMissions:Req_DailyMissionsInfo()
  self.DailyMissionsSys:Req_DailyMissionsInfo()
end

function SM_BW_DailyMissions:Req_DailyMissionReward()
  self.DailyMissionsSys:Req_DailyMissionsReward()
end

function SM_BW_DailyMissions:Req_DailyMissionActivePoint(questID)
  self.DailyMissionsSys:Req_DailyActivityPoint(questID)
end

function SM_BW_DailyMissions:RegisterDailyMissionInfoDelegate(luaObject, callback)
  return self.Delegate_DailyMissionInfo:Register(luaObject, callback)
end

function SM_BW_DailyMissions:UnRegisterDailyMissionInfoDelegate(BindID)
  if self.Delegate_DailyMissionInfo and BindID then
    self.Delegate_DailyMissionInfo:UnRegister(BindID)
  end
end

function SM_BW_DailyMissions:RegisterDailyRewardDelegate(luaObject, callback)
  return self.Delegate_DailyMissionReward:Register(luaObject, callback)
end

function SM_BW_DailyMissions:UnRegisterDailyRewardDelegate(BindID)
  if self.Delegate_DailyMissionReward and BindID then
    self.Delegate_DailyMissionReward:UnRegister(BindID)
  end
end

function SM_BW_DailyMissions:RegisterDailyMissionActivePointDelegate(luaObject, callback)
  return self.Delegate_DailyMissionActivePoint:Register(luaObject, callback)
end

function SM_BW_DailyMissions:UnRegisterDailyMissionActivePointDelegate(BindID)
  if self.Delegate_DailyMissionActivePoint and BindID then
    self.Delegate_DailyMissionActivePoint:UnRegister(BindID)
  end
end

function SM_BW_DailyMissions:RegisterDailyMissionRefreshDelegate(luaObject, callback)
  return self.Delegate_DailyMissionRefresh:Register(luaObject, callback)
end

function SM_BW_DailyMissions:UnRegisterDailyMissionRefreshDelegate(BindID)
  if self.Delegate_DailyMissionRefresh and BindID then
    self.Delegate_DailyMissionRefresh:UnRegister(BindID)
  end
end

function SM_BW_DailyMissions:CheckJumpParamValid(Params)
  local ActiveParams = Params.ActiveParams
  if ActiveParams and ActiveParams.SystemJump then
    if 0 == _SP.SPUtil.CountTableNum(ActiveParams.SystemJump) then
      return true
    end
    local SystemJump = ActiveParams.SystemJump
    if SystemJump.StrArgs and #SystemJump.StrArgs > 0 then
      return true
    end
    local SystemFunctionType
    if SystemJump.IntArgs and #SystemJump.IntArgs > 0 then
      SystemFunctionType = SystemJump.IntArgs[1]
    end
    if not SystemFunctionType then
      return true
    end
    return _SP.SystemFunctionController:IsSystemFunctionUnlock(SystemFunctionType), nil, SystemFunctionType
  end
  return true
end

return SM_BW_DailyMissions
