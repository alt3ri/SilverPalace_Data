local SM_Common_Newbie = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_Newbie.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_Newbie/SMC_Common_Newbie"):New()
SM_Common_Newbie.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_Newbie/SL_Common_Newbie"):New()

function SM_Common_Newbie:OnConstruct(MainModuleConfig)
end

function SM_Common_Newbie:OnInitialize(MainModuleConfig)
end

function SM_Common_Newbie:OnUnInitialize()
end

function SM_Common_Newbie:RegisterNewbieUpdate(LuaObject, Callback)
  return self:GetNewbieSystem().NewbieUpdateDelegate:Register(LuaObject, Callback)
end

function SM_Common_Newbie:UnRegisterNewbieUpdate(BindID)
  return self:GetNewbieSystem().NewbieUpdateDelegate:UnRegister(BindID)
end

function SM_Common_Newbie:RegisterNewbieStageUnlock(LuaObject, Callback)
  return self:GetNewbieSystem().NewbieStageUnlockDelegate:Register(LuaObject, Callback)
end

function SM_Common_Newbie:UnRegisterNewbieStageUnlock(BindID)
  return self:GetNewbieSystem().NewbieStageUnlockDelegate:UnRegister(BindID)
end

function SM_Common_Newbie:GetNewbieStageInfoByID(NewbieStageID)
  return self:GetNewbieSystem():GetNewbieStageInfoByID(NewbieStageID)
end

function SM_Common_Newbie:GetNewbieInfoByID(NewbieID)
  return self:GetNewbieSystem():GetNewbieInfoByID(NewbieID)
end

function SM_Common_Newbie:InitNewbieNetwork(WaitingList)
  return self:GetNewbieSystem():InitNewbieNetwork(WaitingList)
end

function SM_Common_Newbie:IsDataValid()
  return self:GetNewbieSystem():IsDataValid()
end

function SM_Common_Newbie:RequestClaimNewbieEventReward(NewbieID)
  return self:GetNewbieSystem():RequestClaimNewbieEventReward(NewbieID)
end

function SM_Common_Newbie:RequestClaimNewbieStageReward(NewbieStageID)
  return self:GetNewbieSystem():RequestClaimNewbieStageReward(NewbieStageID)
end

function SM_Common_Newbie:GetNewbieSystem()
  return self:GetSubModuleSystem("Newbie")
end

return SM_Common_Newbie
