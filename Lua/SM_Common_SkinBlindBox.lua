local SM_Common_SkinBlindBox = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_SkinBlindBox.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_SkinBlindBox/SMC_Common_SkinBlindBox"):New()
SM_Common_SkinBlindBox.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_SkinBlindBox/SL_Common_SkinBlindBox"):New()

function SM_Common_SkinBlindBox:OnConstruct(MainModuleConfig)
  _SP.Logger.Log("[SkinBlindBox] SM_Common_SkinBlindBox:OnConstruct")
end

function SM_Common_SkinBlindBox:OnInitialize(MainModuleConfig)
  _SP.Logger.Log("[SkinBlindBox] SM_Common_SkinBlindBox:OnInitialize")
end

function SM_Common_SkinBlindBox:OnUnInitialize()
  _SP.Logger.Log("[SkinBlindBox] SM_Common_SkinBlindBox:OnUnInitialize")
end

function SM_Common_SkinBlindBox:_GetSystem()
  return self:GetSubModuleSystem("SkinBlindBox")
end

function SM_Common_SkinBlindBox:RequestData(ActivityID)
  return self:_GetSystem():RequestData(ActivityID)
end

function SM_Common_SkinBlindBox:RequestDraw(ActivityID)
  return self:_GetSystem():RequestDraw(ActivityID)
end

function SM_Common_SkinBlindBox:IsDrawPending()
  return self:_GetSystem():IsDrawPending()
end

function SM_Common_SkinBlindBox:GetBlindBoxConfig(ActivityID)
  return self:_GetSystem():GetBlindBoxConfig(ActivityID)
end

function SM_Common_SkinBlindBox:GetDrawCost(ActivityID)
  return self:_GetSystem():GetDrawCost(ActivityID)
end

function SM_Common_SkinBlindBox:GetPityRemainCount(ActivityID)
  return self:_GetSystem():GetPityRemainCount(ActivityID)
end

function SM_Common_SkinBlindBox:GetCoinCosts(ActivityID)
  return self:_GetSystem():GetCoinCosts(ActivityID)
end

function SM_Common_SkinBlindBox:GetRewardPool(ActivityID)
  return self:_GetSystem():GetRewardPool(ActivityID)
end

function SM_Common_SkinBlindBox:GetDrawRecords(ActivityID)
  return self:_GetSystem():GetDrawRecords(ActivityID)
end

function SM_Common_SkinBlindBox:GetDropInfo(ActivityID, BlindBoxDropID)
  return self:_GetSystem():GetDropInfo(ActivityID, BlindBoxDropID)
end

function SM_Common_SkinBlindBox:GetGrandPrize(ActivityID)
  return self:_GetSystem():GetGrandPrize(ActivityID)
end

function SM_Common_SkinBlindBox:GetDropShowConfig(BlindBoxDropID)
  return self:_GetSystem():GetDropShowConfig(BlindBoxDropID)
end

function SM_Common_SkinBlindBox:GetRewardVideo(BlindBoxDropID)
  return self:_GetSystem():GetRewardVideo(BlindBoxDropID)
end

function SM_Common_SkinBlindBox:GetRewardAudios(BlindBoxDropID)
  return self:_GetSystem():GetRewardAudios(BlindBoxDropID)
end

function SM_Common_SkinBlindBox:GetShowCaseVideo(ActivityID)
  return self:_GetSystem():GetShowCaseVideo(ActivityID)
end

function SM_Common_SkinBlindBox:GetDrawProbability(ActivityID)
  return self:_GetSystem():GetDrawProbability(ActivityID)
end

function SM_Common_SkinBlindBox:ShowPendingObtainItems()
  return self:_GetSystem():ShowPendingObtainItems()
end

function SM_Common_SkinBlindBox:CheckDrawCoin(ActivityID)
  return self:_GetSystem():CheckDrawCoin(ActivityID)
end

function SM_Common_SkinBlindBox:GetCoinExchangeRemain(ActivityID)
  return self:_GetSystem():GetCoinExchangeRemain(ActivityID)
end

function SM_Common_SkinBlindBox:GetCoinExchangePlan(ActivityID)
  return self:_GetSystem():GetCoinExchangePlan(ActivityID)
end

function SM_Common_SkinBlindBox:GetCoinExchangeMax(ActivityID)
  return self:_GetSystem():GetCoinExchangeMax(ActivityID)
end

function SM_Common_SkinBlindBox:ShowCoinExchangePopup(ActivityID, LuaObject, OnExchangeFail)
  return self:_GetSystem():ShowCoinExchangePopup(ActivityID, LuaObject, OnExchangeFail)
end

function SM_Common_SkinBlindBox:RequestCoinExchange(ActivityID)
  return self:_GetSystem():RequestCoinExchange(ActivityID)
end

function SM_Common_SkinBlindBox:IsSkipAnimation()
  return self:_GetSystem():IsSkipAnimation()
end

function SM_Common_SkinBlindBox:SetSkipAnimation(bSkip)
  return self:_GetSystem():SetSkipAnimation(bSkip)
end

function SM_Common_SkinBlindBox:RegisterDataUpdateDelegate(LuaObject, Callback, ...)
  return self:_GetSystem():RegisterDataUpdateDelegate(LuaObject, Callback, ...)
end

function SM_Common_SkinBlindBox:UnRegisterDataUpdateDelegate(BindID)
  return self:_GetSystem():UnRegisterDataUpdateDelegate(BindID)
end

function SM_Common_SkinBlindBox:RegisterDrawResultDelegate(LuaObject, Callback, ...)
  return self:_GetSystem():RegisterDrawResultDelegate(LuaObject, Callback, ...)
end

function SM_Common_SkinBlindBox:UnRegisterDrawResultDelegate(BindID)
  return self:_GetSystem():UnRegisterDrawResultDelegate(BindID)
end

function SM_Common_SkinBlindBox:RegisterCoinExchangeDelegate(LuaObject, Callback, ...)
  return self:_GetSystem():RegisterCoinExchangeDelegate(LuaObject, Callback, ...)
end

function SM_Common_SkinBlindBox:UnRegisterCoinExchangeDelegate(BindID)
  return self:_GetSystem():UnRegisterCoinExchangeDelegate(BindID)
end

return SM_Common_SkinBlindBox
