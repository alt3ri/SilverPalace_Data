local SM_Common_BigMonthCard = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_BigMonthCard.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_BigMonthCard/SMC_Common_BigMonthCard"):New()
SM_Common_BigMonthCard.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_BigMonthCard/SL_Common_BigMonthCard"):New()

function SM_Common_BigMonthCard:OnConstruct(MainModuleConfig)
  self.ReqBigMonthCardInfoCallBack = {}
  self.DataSystem = self:GetSubModuleSystem("Data")
  self.NetWorkSystem = self:GetSubModuleSystem("NetWork")
end

function SM_Common_BigMonthCard:OnInitialize(MainModuleConfig)
  _SP.SystemFunctionController:RegisterSystemParamCheckFunction(_SP.SystemFunctionController.Config.SystemFunctionType.BigMonthCardUI, self, self.CheckBigMonthCardUISystem)
end

function SM_Common_BigMonthCard:OnUnInitialize()
  _SP.SystemFunctionController:UnRegisterSystemParamCheckFunction(_SP.SystemFunctionController.Config.SystemFunctionType.BigMonthCardUI)
end

function SM_Common_BigMonthCard:NotifyBigMonthCardGradeFinished(SwitcherHandle)
  if not self.DataSystem then
    _SP.Logger.LogError("SM_Common_BigMonthCard:NotifyBigMonthCardGradeFinished DataSystem is nil !")
    return nil
  end
  self.DataSystem:NotifyBigMonthCardGradeFinished(SwitcherHandle)
end

function SM_Common_BigMonthCard:RegisterBigMonthCardDataDelegate(delegateName, luaObject, callback, ...)
  if not self.DataSystem then
    _SP.Logger.LogError("SM_Common_BigMonthCard:RegisterBigMonthCardDataDelegate DataSystem is nil !")
    return nil
  end
  local delegate = self.DataSystem[delegateName]
  if not delegate then
    _SP.Logger.LogError("SM_Common_BigMonthCard:RegisterBigMonthCardDataDelegate %s is nil !", tostring(delegateName))
    return nil
  end
  return delegate:Register(luaObject, callback, ...)
end

function SM_Common_BigMonthCard:UnRegisterBigMonthCardDataDelegate(delegateName, BindID)
  if not self.DataSystem then
    _SP.Logger.LogError("SM_Common_BigMonthCard:UnRegisterBigMonthCardDataDelegate DataSystem is nil !")
    return
  end
  local delegate = self.DataSystem[delegateName]
  if not delegate then
    return
  end
  delegate:UnRegister(BindID)
end

function SM_Common_BigMonthCard:RegisterBigMonthCardInfoChangeDelegate(luaObject, callback, ...)
  return self:RegisterBigMonthCardDataDelegate("OnBigMonthCardInfoChangeDelegate", luaObject, callback, ...)
end

function SM_Common_BigMonthCard:UnRegisterBigMonthCardInfoChangeDelegate(BindID)
  self:UnRegisterBigMonthCardDataDelegate("OnBigMonthCardInfoChangeDelegate", BindID)
end

function SM_Common_BigMonthCard:RegisterBigMonthCardPeriodChangeDelegate(luaObject, callback, ...)
  return self:RegisterBigMonthCardDataDelegate("OnBigMonthCardPeriodChangeDelegate", luaObject, callback, ...)
end

function SM_Common_BigMonthCard:UnRegisterBigMonthCardPeriodChangeDelegate(BindID)
  self:UnRegisterBigMonthCardDataDelegate("OnBigMonthCardPeriodChangeDelegate", BindID)
end

function SM_Common_BigMonthCard:RegisterBigMonthCardPeriodTimeChangeDelegate(luaObject, callback, ...)
  return self:RegisterBigMonthCardDataDelegate("OnBigMonthCardPeriodTimeChangeDelegate", luaObject, callback, ...)
end

function SM_Common_BigMonthCard:UnRegisterBigMonthCardPeriodTimeChangeDelegate(BindID)
  self:UnRegisterBigMonthCardDataDelegate("OnBigMonthCardPeriodTimeChangeDelegate", BindID)
end

function SM_Common_BigMonthCard:RegisterBigMonthCardGradeChangeDelegate(luaObject, callback, ...)
  return self:RegisterBigMonthCardDataDelegate("OnBigMonthCardGradeChangeDelegate", luaObject, callback, ...)
end

function SM_Common_BigMonthCard:UnRegisterBigMonthCardGradeChangeDelegate(BindID)
  self:UnRegisterBigMonthCardDataDelegate("OnBigMonthCardGradeChangeDelegate", BindID)
end

function SM_Common_BigMonthCard:RegisterBigMonthCardLevelChangeDelegate(luaObject, callback, ...)
  return self:RegisterBigMonthCardDataDelegate("OnBigMonthCardLevelChangeDelegate", luaObject, callback, ...)
end

function SM_Common_BigMonthCard:UnRegisterBigMonthCardLevelChangeDelegate(BindID)
  self:UnRegisterBigMonthCardDataDelegate("OnBigMonthCardLevelChangeDelegate", BindID)
end

function SM_Common_BigMonthCard:RegisterBigMonthCardExpChangeDelegate(luaObject, callback, ...)
  return self:RegisterBigMonthCardDataDelegate("OnBigMonthCardExpChangeDelegate", luaObject, callback, ...)
end

function SM_Common_BigMonthCard:UnRegisterBigMonthCardExpChangeDelegate(BindID)
  self:UnRegisterBigMonthCardDataDelegate("OnBigMonthCardExpChangeDelegate", BindID)
end

function SM_Common_BigMonthCard:RegisterBigMonthCardOpenChargeUIDelegate(luaObject, callback, ...)
  return self:RegisterBigMonthCardDataDelegate("OnBigMonthCardOpenChargeUIDelegate", luaObject, callback, ...)
end

function SM_Common_BigMonthCard:UnRegisterBigMonthCardOpenChargeUIDelegate(BindID)
  self:UnRegisterBigMonthCardDataDelegate("OnBigMonthCardOpenChargeUIDelegate", BindID)
end

function SM_Common_BigMonthCard:RegisterBigMonthCardLevelAwardStatusChangeDelegate(luaObject, callback, ...)
  return self:RegisterBigMonthCardDataDelegate("OnBigMonthCardLevelAwardStatusChangeDelegate", luaObject, callback, ...)
end

function SM_Common_BigMonthCard:UnRegisterBigMonthCardLevelAwardStatusChangeDelegate(BindID)
  self:UnRegisterBigMonthCardDataDelegate("OnBigMonthCardLevelAwardStatusChangeDelegate", BindID)
end

function SM_Common_BigMonthCard:RegisterBigMonthCardEventExpAwardStatusChangeDelegate(luaObject, callback, ...)
  return self:RegisterBigMonthCardDataDelegate("OnBigMonthCardEventExpAwardStatusChangeDelegate", luaObject, callback, ...)
end

function SM_Common_BigMonthCard:UnRegisterBigMonthCardEventExpAwardStatusChangeDelegate(BindID)
  self:UnRegisterBigMonthCardDataDelegate("OnBigMonthCardEventExpAwardStatusChangeDelegate", BindID)
end

function SM_Common_BigMonthCard:ReqBuyBigMonthCard(grade)
  if self.DataSystem ~= nil then
    self.DataSystem:ClearPendingBigMonthCardItemUseGrade()
  end
  local paymentModule = self:GetOtherSubModule("Payment")
  if not paymentModule then
    _SP.Logger.LogError("SM_Common_BigMonthCard:ReqBuyBigMonthCard paymentModule is nil!")
    return
  end
  local chargeID = self:GetBigMonthCardChargeID(grade)
  if not chargeID or chargeID <= 0 then
    _SP.Logger.LogError("SM_Common_BigMonthCard:ReqBuyBigMonthCard chargeID is Invalid! chargeID: %s", tostring(chargeID))
    return
  end
  _SP.Logger.LogFormat("SM_Common_BigMonthCard:ReqBuyBigMonthCard paymentModule:Pay chargeID: %s ", tostring(chargeID))
  paymentModule:Pay(chargeID)
end

function SM_Common_BigMonthCard:ReqBigMonthCardInfo(luaObject, callBack, actionID)
  if not self.NetWorkSystem then
    _SP.Logger.LogError("SM_Common_BigMonthCard:ReqBigMonthCardInfo NetWorkSystem is nil !")
    return false
  end
  if not _SP.NetWork:IsNetMode() and not self.SubModuleConfig.FakeNetWorkEnable then
    return false
  end
  if nil ~= luaObject then
    self.ReqBigMonthCardInfoCallBack = {luaObject = luaObject, callBack = callBack}
  end
  self.NetWorkSystem:ReqBigMonthCardInfo(actionID)
  return true
end

function SM_Common_BigMonthCard:ExeReqBigMonthCardInfoCallBack()
  if self.ReqBigMonthCardInfoCallBack and self.ReqBigMonthCardInfoCallBack.callBack then
    self.ReqBigMonthCardInfoCallBack.callBack(self.ReqBigMonthCardInfoCallBack.luaObject)
  end
  self.ReqBigMonthCardInfoCallBack = {}
end

function SM_Common_BigMonthCard:ReqBigMonthCardBuyLevel(level, original)
  if not self.NetWorkSystem then
    _SP.Logger.LogError("SM_Common_BigMonthCard:ReqBigMonthCardBuyLevel NetWorkSystem is nil !")
    return false
  end
  if not self.DataSystem then
    _SP.Logger.LogError("SM_Common_BigMonthCard:ReqBigMonthCardBuyLevel DataSystem is nil !")
    return false
  end
  local incrementLevel = self.DataSystem:GetBigMonthCardBuyLevelIncrement(level)
  if not incrementLevel or incrementLevel <= 0 then
    _SP.Logger.LogError("SM_Common_BigMonthCard:ReqBigMonthCardBuyLevel incrementLevel is INvalid incrementLevel: %s !", tostring(incrementLevel))
    return false
  end
  self.NetWorkSystem:ReqBigMonthCardBuyLevel(incrementLevel, level, original)
  _SP.Logger.LogFormat("SM_Common_BigMonthCard:ReqBigMonthCardBuyLevel level: %s , incrementLevel: %s", tostring(level), tostring(incrementLevel))
  return true
end

function SM_Common_BigMonthCard:ReqBigMonthCardReceiveAward(receiveLevel, bReceiveAll)
  if not self.NetWorkSystem then
    _SP.Logger.LogError("SM_Common_BigMonthCard:ReqBigMonthCardReceiveAward NetWorkSystem is nil !")
    return
  end
  self.NetWorkSystem:ReqBigMonthCardReceiveAward(receiveLevel, bReceiveAll)
  _SP.Logger.LogFormat("SM_Common_BigMonthCard:ReqBigMonthCardReceiveAward receiveLevel: %s, bReceiveAll: %s ", tostring(receiveLevel), tostring(bReceiveAll))
end

function SM_Common_BigMonthCard:ReqBigMonthCardReceiveEventExp(receiveEventID, bReceiveAll)
  if not self.NetWorkSystem then
    _SP.Logger.LogError("SM_Common_BigMonthCard:ReqBigMonthCardReceiveEventExp NetWorkSystem is nil !")
    return
  end
  self.NetWorkSystem:ReqBigMonthCardReceiveEventExp(receiveEventID, bReceiveAll)
  _SP.Logger.LogFormat("SM_Common_BigMonthCard:ReqBigMonthCardReceiveEventExp receiveEventID: %s, bReceiveAll: %s ", tostring(receiveEventID), tostring(bReceiveAll))
end

function SM_Common_BigMonthCard:GetHasBigMonthCard()
  if not self.DataSystem then
    _SP.Logger.LogError("SM_Common_BigMonthCard:GetBigMonthCardChargeID self.DataSystem is nil !")
    return false
  end
  if not self.DataSystem.BigMonthCardPeriodInfo then
    _SP.Logger.LogError("SM_Common_BigMonthCard:GetBigMonthCardChargeID self.DataSystem.BigMonthCardPeriodInfo is nil !")
    return false
  end
  local gradeNone = self.SubModuleConfig.EnmBigMonthCardGrade.ENM_BIG_MONTH_CARD_GRADE_NONE
  local infoGrade = self.DataSystem.BigMonthCardInfo and self.DataSystem.BigMonthCardInfo.grade
  if nil ~= infoGrade and gradeNone < infoGrade then
    return true
  end
  local periodGrade = self.DataSystem.BigMonthCardPeriodInfo.grade
  return nil ~= periodGrade and gradeNone < periodGrade
end

function SM_Common_BigMonthCard:GetBigMonthCardChargeID(grade)
  if not self.NetWorkSystem then
    _SP.Logger.LogError("SM_Common_BigMonthCard:GetBigMonthCardChargeID NetWorkSystem is nil !")
    return 0
  end
  if not self.DataSystem.BigMonthCardPeriodInfo then
    _SP.Logger.LogError("SM_Common_BigMonthCard:GetBigMonthCardChargeID self.DataSystem.BigMonthCardPeriodInfo is nil !")
    return 0
  end
  local cardID = 0
  local gradeData = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_BigMonthCardPeriodTable)
  if not gradeData then
    _SP.Logger.LogError("SM_Common_BigMonthCard:GetBigMonthCardChargeID gradeData is nil !")
    return 0
  end
  local period = self.DataSystem.BigMonthCardPeriodInfo.period_id or 1
  local gradePeriodData = gradeData[period]
  if not gradePeriodData then
    _SP.Logger.LogError("SM_Common_BigMonthCard:GetBigMonthCardChargeID gradePeriodData is nil ! period: %s", tostring(period))
    return 0
  end
  if grade == _SP.DataManager.DataEnumTypeConfig.BigMonthCardBuyGrade.Low then
    cardID = gradePeriodData.LowChargeID
  elseif grade == _SP.DataManager.DataEnumTypeConfig.BigMonthCardBuyGrade.High then
    cardID = gradePeriodData.HighChargeID
  elseif grade == _SP.DataManager.DataEnumTypeConfig.BigMonthCardBuyGrade.Upgrade then
    cardID = gradePeriodData.UpgradeChargeID
  end
  if not cardID or cardID <= 0 then
    _SP.Logger.LogError("SM_Common_BigMonthCard:GetBigMonthCardChargeID cardID is nil ! cardID: %s", tostring(cardID))
    return 0
  end
  _SP.Logger.LogFormat("SM_Common_BigMonthCard:GetBigMonthCardChargeID buy Grade is %s, chargeID: %s ", tostring(grade), tostring(cardID))
  local paymentModule = self:GetOtherSubModule("Payment")
  if not paymentModule then
    _SP.Logger.LogError("SM_Common_BigMonthCard:GetBigMonthCardChargeID paymentModule is nil!")
    return 0
  end
  local chargeID = paymentModule:GetGoodsID(_SP.DataManager.DataEnumTypeConfig.ChargeType.BigMonthCard, cardID)
  if not chargeID or chargeID <= 0 then
    _SP.Logger.LogError("SM_Common_BigMonthCard:GetBigMonthCardChargeID goodsID is Invalid! goodsID: %s", tostring(chargeID))
    return 0
  end
  return chargeID
end

function SM_Common_BigMonthCard:GetBigMonthCardPrice(grade)
  local paymentModule = self:GetOtherSubModule("Payment")
  if not paymentModule then
    _SP.Logger.LogError("SM_Common_BigMonthCard:GetBigMonthCardPrice paymentModule is nil!")
    return "", ""
  end
  local chargeID = self:GetBigMonthCardChargeID(grade)
  if not chargeID or chargeID <= 0 then
    _SP.Logger.LogError("SM_Common_BigMonthCard:GetBigMonthCardPrice chargeID is Invalid! chargeID: %s", tostring(chargeID))
    return "", ""
  end
  _SP.Logger.LogFormat("SM_Common_BigMonthCard:GetBigMonthCardPrice paymentModule:Pay chargeID: %s ", tostring(chargeID))
  local originalPrice = paymentModule:GetGoodsPrice(chargeID) or ""
  local fakeOriginalPrice = ""
  if grade == _SP.DataManager.DataEnumTypeConfig.BigMonthCardBuyGrade.High then
    local lowChargeID = self:GetBigMonthCardChargeID(_SP.DataManager.DataEnumTypeConfig.BigMonthCardBuyGrade.Low)
    local upGradeChargeID = self:GetBigMonthCardChargeID(_SP.DataManager.DataEnumTypeConfig.BigMonthCardBuyGrade.Upgrade)
    local fakePriceStr = paymentModule:GetFormattedPrice(lowChargeID, upGradeChargeID)
    if nil ~= fakePriceStr then
      fakeOriginalPrice = fakePriceStr
    end
  end
  return originalPrice, fakeOriginalPrice
end

function SM_Common_BigMonthCard:GetBigMonthCardPeriodInfo()
  if not self.DataSystem then
    _SP.Logger.LogError("SM_Common_BigMonthCard:GetBigMonthCardPeriodInfo DataSystem is nil !")
    return nil
  end
  local info = {}
  _SP.CopyTable(self.DataSystem.BigMonthCardPeriodInfo, info)
  return info
end

function SM_Common_BigMonthCard:GetBigMonthCardBuyDisable()
  if not self.DataSystem then
    _SP.Logger.LogWarn("SM_Common_BigMonthCard:GetBigMonthCardBuyDisable DataSystem is nil !")
    return false
  end
  return self.DataSystem:GetBigMonthCardBuyDisable()
end

function SM_Common_BigMonthCard:GetBigMonthCardBuyOpen()
  if not self.DataSystem then
    _SP.Logger.LogWarn("SM_Common_BigMonthCard:GetBigMonthCardBuyOpen DataSystem is nil !")
    return false
  end
  return self.DataSystem:GetBigMonthCardBuyOpen()
end

function SM_Common_BigMonthCard:GetBigMonthCardPeriodHighChargeAward()
  if not self.DataSystem then
    _SP.Logger.LogError("SM_Common_BigMonthCard:GetBigMonthCardPeriodHighChargeAward DataSystem is nil !")
    return nil
  end
  return self.DataSystem:GetBigMonthCardPeriodHighChargeAward()
end

function SM_Common_BigMonthCard:GetBigMonthCardInfo()
  if not self.DataSystem then
    _SP.Logger.LogError("SM_Common_BigMonthCard:GetBigMonthCardInfo DataSystem is nil !")
    return nil
  end
  local info = {}
  _SP.DeepCopyTable(self.DataSystem.BigMonthCardInfo, info)
  return info
end

function SM_Common_BigMonthCard:GetBigMonthCardEventInfo(eventPeriod)
  if not self.DataSystem then
    _SP.Logger.LogError("SM_Common_BigMonthCard:GetBigMonthCardEventInfo DataSystem is nil !")
    return nil
  end
  return self.DataSystem:GetBigMonthCardEventInfo(eventPeriod)
end

function SM_Common_BigMonthCard:GetBigMonthCardEventStatus(eventID)
  if not self.DataSystem then
    _SP.Logger.LogError("SM_Common_BigMonthCard:GetBigMonthCardEventStatus DataSystem is nil !")
    return 0
  end
  return self.DataSystem:GetBigMonthCardEventStatus(eventID)
end

function SM_Common_BigMonthCard:GetBigMonthCardLevelData()
  if not self.DataSystem then
    _SP.Logger.LogError("SM_Common_BigMonthCard:GetBigMonthCardLevelData DataSystem is nil !")
    return nil
  end
  return _SP.CopyTable(self.DataSystem.BigMonthCardLevelData, {})
end

function SM_Common_BigMonthCard:GetBigMonthCardCirclePeriod()
  if not self.DataSystem then
    _SP.Logger.LogError("SM_Common_BigMonthCard:GetBigMonthCardCirclePeriod DataSystem is nil !")
    return 0
  end
  if not self.DataSystem.BigMonthCardPeriodInfo then
    _SP.Logger.LogError("SM_Common_BigMonthCard:GetBigMonthCardCirclePeriod self.DataSystem.BigMonthCardPeriodInfo is nil !")
    return 1
  end
  local period = self.DataSystem.BigMonthCardPeriodInfo.period_id or 1
  local constConfig = _SP.DataManager:GetTablePairValue(_SP.DataManager.DBConfig.TableType.P_BigMonthCardConstConfig, self.SubModuleConfig.GameConstantsConfig.CirclePeriod)
  if not constConfig then
    _SP.Logger.LogError("SM_Common_BigMonthCard:GetBigMonthCardCirclePeriod constConfig is nil !")
    return 1
  end
  local circlePeriodConfig = tonumber(constConfig) or 3
  local circlePeriod = (period - 1) % circlePeriodConfig + 1
  return circlePeriod
end

function SM_Common_BigMonthCard:GetPeriodFirstIn()
  if not self.DataSystem then
    _SP.Logger.LogError("SM_Common_BigMonthCard:GetPeriodFirstIn DataSystem is nil !")
    return false
  end
  local result = self.DataSystem:GetPeriodFirstIn()
  return result
end

function SM_Common_BigMonthCard:GetBigMonthCardMaxLevel()
  if not self.DataSystem then
    _SP.Logger.LogError("SM_Common_BigMonthCard:GetBigMonthCardMaxLevel DataSystem is nil !")
    return 0
  end
  return self.DataSystem:GetBigMonthCardMaxLevel()
end

function SM_Common_BigMonthCard:GetBigMonthCardIsMaxLevel()
  if not self.DataSystem then
    _SP.Logger.LogError("SM_Common_BigMonthCard:GetBigMonthCardIsMaxLevel DataSystem is nil !")
    return false
  end
  return self.DataSystem:GetBigMonthCardIsMaxLevel()
end

function SM_Common_BigMonthCard:CheckBigMonthCardUISystem(params)
  if not self.DataSystem then
    _SP.Logger.LogError("SM_Common_BigMonthCard:CheckBigMonthCardUISystem DataSystem is nil !")
    return false
  end
  local periodInfo = self:GetBigMonthCardPeriodInfo()
  if periodInfo and periodInfo.period_id and periodInfo.period_id > 0 then
    return true
  end
  return false
end

function SM_Common_BigMonthCard:CheckBuyBigMonthCard(grade)
  if not self.DataSystem then
    _SP.Logger.LogWarn("SM_Common_BigMonthCard:CheckBuyBigMonthCard DataSystem is nil !")
    return false
  end
  local bigMonthCardUISystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.BigMonthCardUI
  local bBigMonthCardUIEnable = _SP.SystemFunctionController:IsSystemFunctionEnable(bigMonthCardUISystemFunctionType)
  local bBigMonthCardUIUnlock = _SP.SystemFunctionController:IsSystemFunctionUnlock(bigMonthCardUISystemFunctionType)
  if not bBigMonthCardUIEnable or not bBigMonthCardUIUnlock then
    _SP.Logger.LogWarn("SM_Common_BigMonthCard:CheckBuyBigMonthCard bBigMonthCardUIEnable: %s, bBigMonthCardUIUnlock: %s", tostring(bBigMonthCardUIEnable), tostring(bBigMonthCardUIUnlock))
    return false
  end
  local bigMonthCardBuyUISystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.BigMonthCardBuyUI
  local bBigMonthCardBuyUIEnable = _SP.SystemFunctionController:IsSystemFunctionEnable(bigMonthCardBuyUISystemFunctionType)
  local bBigMonthCardBuyUIUnlock = _SP.SystemFunctionController:IsSystemFunctionUnlock(bigMonthCardBuyUISystemFunctionType)
  if not bBigMonthCardBuyUIEnable or not bBigMonthCardBuyUIUnlock then
    _SP.Logger.LogWarn("SM_Common_BigMonthCard:CheckBuyBigMonthCard bBigMonthCardBuyUIEnable: %s, bBigMonthCardBuyUIUnlock: %s", tostring(bBigMonthCardBuyUIEnable), tostring(bBigMonthCardBuyUIUnlock))
    return false
  end
  local periodInfo = self:GetBigMonthCardPeriodInfo()
  if not (periodInfo and periodInfo.period_id) or periodInfo.period_id <= 0 then
    _SP.Logger.LogWarn("SM_Common_BigMonthCard:CheckBuyBigMonthCard periodInfo is nil !")
    return false
  end
  if not self.DataSystem.BigMonthCardInfo then
    return false
  end
  local currentGrade = self.DataSystem.BigMonthCardInfo.grade
  if currentGrade == self.SubModuleConfig.EnmBigMonthCardGrade.ENM_BIG_MONTH_CARD_GRADE_PRIME then
    _SP.Logger.LogWarn("SM_Common_BigMonthCard:CheckBuyBigMonthCard currentGrade is High Grade !")
    return false
  end
  if currentGrade == self.SubModuleConfig.EnmBigMonthCardGrade.ENM_BIG_MONTH_CARD_GRADE_PAID and grade ~= _SP.DataManager.DataEnumTypeConfig.BigMonthCardBuyGrade.Upgrade then
    _SP.Logger.LogWarn("SM_Common_BigMonthCard:CheckBuyBigMonthCard currentGrade is Low Grade and Buy Grade is %s, not Buy Upgrade !", tostring(grade))
    return false
  end
  if currentGrade == self.SubModuleConfig.EnmBigMonthCardGrade.ENM_BIG_MONTH_CARD_GRADE_NONE and grade == _SP.DataManager.DataEnumTypeConfig.BigMonthCardBuyGrade.Upgrade then
    _SP.Logger.LogWarn("SM_Common_BigMonthCard:CheckBuyBigMonthCard currentGrade is None and Buy Grade is Upgrade !")
    return false
  end
  return true
end

function SM_Common_BigMonthCard:CheckBigMonthCardBuyLevel(level)
  if not self.DataSystem then
    _SP.Logger.LogError("SM_Common_BigMonthCard:CheckBigMonthCardBuyLevel DataSystem is nil !")
    return false
  end
  local bCanBuy = self.DataSystem:CheckBigMonthCardBuyLevel(level)
  return bCanBuy
end

function SM_Common_BigMonthCard:CheckBigMonthCardReceiveAward(receiveLevel, bReceiveAll)
  if not self.DataSystem then
    _SP.Logger.LogError("SM_Common_BigMonthCard:CheckBigMonthCardReceiveAward DataSystem is nil !")
    return false
  end
  local bCanReceive = self.DataSystem:CheckBigMonthCardReceiveAward(receiveLevel, bReceiveAll)
  return bCanReceive
end

function SM_Common_BigMonthCard:CheckBigMonthCardReceiveEventExp(receiveEventID, bReceiveAll)
  if not self.DataSystem then
    _SP.Logger.LogError("SM_Common_BigMonthCard:CheckBigMonthCardReceiveEventExp DataSystem is nil !")
    return false
  end
  local bCanReceive = self.DataSystem:CheckBigMonthCardReceiveEventExp(receiveEventID, bReceiveAll)
  return bCanReceive
end

function SM_Common_BigMonthCard:MarkBigMonthCardItemUse(cardID)
  if not self.DataSystem then
    _SP.Logger.LogError("SM_Common_BigMonthCard:MarkBigMonthCardItemUse DataSystem is nil !")
    return
  end
  self.DataSystem:MarkBigMonthCardItemUse(cardID)
end

function SM_Common_BigMonthCard:CancelBigMonthCardItemUse(cardID)
  if not self.DataSystem then
    _SP.Logger.LogError("SM_Common_BigMonthCard:CancelBigMonthCardItemUse DataSystem is nil !")
    return
  end
  self.DataSystem:CancelBigMonthCardItemUse(cardID)
end

function SM_Common_BigMonthCard:CheckBigMonthCardLevelRedDot()
  if not self.DataSystem then
    _SP.Logger.LogError("SM_Common_BigMonthCard:CheckBigMonthCardLevelRedDot DataSystem is nil !")
    return false
  end
  local bCanReceive = self.DataSystem:CheckBigMonthCardLevelRedDot()
  return bCanReceive
end

function SM_Common_BigMonthCard:CheckBigMonthCardEventRedDot(eventPeriod)
  if not self.DataSystem then
    _SP.Logger.LogError("SM_Common_BigMonthCard:CheckRedDotEvent DataSystem is nil !")
    return nil
  end
  local receiveEventIDs, unreceiveEventIDs = self.DataSystem:CheckBigMonthCardEventRedDot(eventPeriod)
  return receiveEventIDs, unreceiveEventIDs
end

function SM_Common_BigMonthCard:OnPrintBigMonthCardPeriodInfo(desc, data)
  _SP.Logger.LogFormat("SM_Common_BigMonthCard:OnPrintBigMonthCardPeriodInfo from: %s", tostring(desc))
  _SP.Logger.Log("SM_Common_BigMonthCard:OnPrintBigMonthCardPeriodInfo ------BigMonthCardPeriodInfo------")
  if not data then
    return
  end
  local format_start_time = data.start_time and _SP.GameTimeClockSystem:GetFormattedTimeData(data.start_time) or ""
  local format_end_time = data.end_time and _SP.GameTimeClockSystem:GetFormattedTimeData(data.end_time) or ""
  local format_buy_end_time = data.buy_end_time and _SP.GameTimeClockSystem:GetFormattedTimeData(data.buy_end_time) or ""
  _SP.Logger.LogFormat("PeriodInfo period_id: %s, start_time: %s, end_time: %s, buy_end_time: %s", tostring(data.period_id), tostring(format_start_time), tostring(format_end_time), tostring(format_buy_end_time))
end

function SM_Common_BigMonthCard:OnPrintBigMonthCardFullInfo(desc, data)
  _SP.Logger.LogFormat("SM_Common_BigMonthCard:OnPrintBigMonthCardFullInfo from: %s", tostring(desc))
  _SP.Logger.Log("SM_Common_BigMonthCard:OnPrintBigMonthCardFullInfo ------BigMonthCardInfo------")
  if not data then
    return
  end
  _SP.Logger.LogFormat("grade: %s", tostring(data.grade))
  _SP.Logger.LogFormat("level: %s", tostring(data.level))
  _SP.Logger.LogFormat("exp: %s", tostring(data.exp))
  _SP.Logger.LogFormat("total_daily_exp: %s", tostring(data.total_daily_exp))
  _SP.Logger.LogFormat("total_weekly_exp: %s", tostring(data.total_weekly_exp))
  local freeReceive = {}
  local chargeReceive = {}
  if data.rewards ~= nil then
    for i, reward in ipairs(data.rewards) do
      if nil ~= reward.slots then
        for j, slot in ipairs(reward.slots) do
          if slot.reward_grade == self.SubModuleConfig.EnmBigMonthCardGrade.ENM_BIG_MONTH_CARD_GRADE_NONE then
            local bReceive = slot.claimed
            if bReceive then
              table.insert(freeReceive, tostring(reward.level))
            end
          elseif slot.reward_grade == self.SubModuleConfig.EnmBigMonthCardGrade.ENM_BIG_MONTH_CARD_GRADE_PAID then
            local bReceive = slot.claimed
            if bReceive then
              table.insert(chargeReceive, tostring(reward.level))
            end
          end
        end
      end
    end
  end
  local freeReceiveStr = table.concat(freeReceive, ",")
  local chargeReceiveStr = table.concat(chargeReceive, ",")
  _SP.Logger.LogFormat("rewards receive free: %s", tostring(freeReceiveStr))
  _SP.Logger.LogFormat("rewards receive charge: %s", tostring(chargeReceiveStr))
  if nil ~= data.events then
    for i, event in ipairs(data.events) do
      if nil ~= event and nil ~= event.cfg then
        _SP.Logger.LogFormat("event info eventID: %s, progress: %s, bReceive: %s", tostring(event.cfg.id), tostring(event.progress), tostring(event.claimed))
      end
    end
  end
end

return SM_Common_BigMonthCard
