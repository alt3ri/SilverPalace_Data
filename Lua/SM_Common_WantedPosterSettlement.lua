local SM_Common_WantedPosterSettlement = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_WantedPosterSettlement.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_WantedPosterSettlement/SMC_Common_WantedPosterSettlement"):New()
SM_Common_WantedPosterSettlement.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_WantedPosterSettlement/SL_Common_WantedPosterSettlement"):New()

function SM_Common_WantedPosterSettlement:RequestOutsideWPSettlement(EntryID)
  return self:GetSettlementSystem():RequestOutsideWPSettlement(EntryID)
end

function SM_Common_WantedPosterSettlement:OpenWPSettlementUI(SettlementParam)
  return self:GetSettlementSystem():OpenWPSettlementUI(SettlementParam)
end

function SM_Common_WantedPosterSettlement:CloseWPSettlementUI()
  return self:GetSettlementSystem():CloseWPSettlementUI()
end

function SM_Common_WantedPosterSettlement:RegisterSettlementOver(luaobject, callback)
  return self:GetSettlementSystem().OnSettlementOverDelegate:Register(luaobject, callback)
end

function SM_Common_WantedPosterSettlement:UnregisterSettlementOver(bindID)
  if self:GetSettlementSystem().OnSettlementOverDelegate ~= nil then
    self:GetSettlementSystem().OnSettlementOverDelegate:UnRegister(bindID)
  end
end

function SM_Common_WantedPosterSettlement:RegisterSettlementUIClose(luaobject, callback, ...)
  return self:GetSettlementSystem().OnSettlementUICloseDelegate:Bind(luaobject, callback)
end

function SM_Common_WantedPosterSettlement:UnregisterSettlementUIClose()
  return self:GetSettlementSystem().OnSettlementUICloseDelegate:UnBind()
end

function SM_Common_WantedPosterSettlement:OpenWPSettlementConfirmPopup(EntryID, FinishStepCount, HistoryUnlimitedNum)
  return self:GetSettlementSystem():OpenWPSettlementConfirmPopup(EntryID, FinishStepCount, HistoryUnlimitedNum)
end

function SM_Common_WantedPosterSettlement:CloseWPSettlementConfirmPopup(ConfirmSettle)
  return self:GetSettlementSystem():CloseWPSettlementConfirmPopup(ConfirmSettle)
end

function SM_Common_WantedPosterSettlement:RegisterWPSettlementConfirmResult(luaobject, callback, ...)
  return self:GetSettlementSystem().OnSettlementConfirmResultDelegate:Bind(luaobject, callback)
end

function SM_Common_WantedPosterSettlement:UnregisterWPSettlementConfirmResult()
  return self:GetSettlementSystem().OnSettlementConfirmResultDelegate:UnBind()
end

function SM_Common_WantedPosterSettlement:GetWPFreeStaminaRemaining()
  local WPEnterModule = self:GetOtherSubModule("WantedPosterEnter")
  local WPCfg = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_WantedPosterConfig)
  if nil == WPCfg or nil == WPCfg.WantedStaminaWeekFreeCnt or nil == WPEnterModule then
    return 0, 0
  end
  local WPEnterSys = WPEnterModule:GetEnterSystem()
  if nil == WPEnterSys then
    return 0, 0
  end
  return WPEnterSys.FreeStaminaRemaining, WPCfg.WantedStaminaWeekFreeCnt
end

function SM_Common_WantedPosterSettlement:OpenWPStaminaExchangePopup(EntryID, RateNum, TransID)
  return self:GetSettlementSystem():OpenWPStaminaExchangePopup(EntryID, RateNum, TransID)
end

function SM_Common_WantedPosterSettlement:CloseWPStaminaExchangePopup(IsRewardGet)
  return self:GetSettlementSystem():CloseWPStaminaExchangePopup(IsRewardGet)
end

function SM_Common_WantedPosterSettlement:RequestWPStaminaExchange(EntryID, RateNum)
  return self:GetSettlementSystem():RequestWPStaminaExchange(EntryID, RateNum)
end

function SM_Common_WantedPosterSettlement:RegisterWPStaminaRewardResult(luaobject, callback, ...)
  return self:GetSettlementSystem().OnStaminaRewardResultDelegate:Bind(luaobject, callback)
end

function SM_Common_WantedPosterSettlement:UnregisterWPStaminaRewardResult()
  return self:GetSettlementSystem().OnStaminaRewardResultDelegate:UnBind()
end

function SM_Common_WantedPosterSettlement:ParseWPSettlementMsg(MsgInfo)
  return self:GetSettlementSystem():ParseWPSettlementMsg(MsgInfo)
end

function SM_Common_WantedPosterSettlement:GetSettlementSystem()
  return self:GetSubModuleSystem("WantedPosterSettlement")
end

function SM_Common_WantedPosterSettlement:ShowGemTips(gemWidget, gemID, gemLevel)
  self:GetSettlementSystem():ShowGemDescTips(gemWidget, gemID, gemLevel)
end

function SM_Common_WantedPosterSettlement:ShowBlessTips(blessWidget, blessID)
  self:GetSettlementSystem():ShowBlessDescTips(blessWidget, blessID)
end

function SM_Common_WantedPosterSettlement:ShowRelicsTips(relicsWidget, relicsID)
  self:GetSettlementSystem():ShowRelicsDescTips(relicsWidget, relicsID)
end

function SM_Common_WantedPosterSettlement:CloseAllTips()
  local tipsModule = self:GetOtherSubModule("GlobalFloatingPrompt")
  if nil ~= tipsModule then
    tipsModule:CloseFloatingWindow()
  end
end

return SM_Common_WantedPosterSettlement
