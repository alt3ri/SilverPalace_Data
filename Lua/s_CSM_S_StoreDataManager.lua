local s_CSM_S_StoreDataManager = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_S_StoreDataManager:OnConstruct(waitingList)
  self.OnStoreActivateDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnStoreDeactivateDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnStoreDataUpdateDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnStoreDataChangeDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnStorePayResultDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnStoreShippedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.currentStoreType = nil
  self.InPaymentState = false
  self._RecommendRefChargeTypes = nil
  self._RefRedDotChangeId = nil
  self:RegisterDisConnected()
  _SP.Logger.Log("s_CSM_S_StoreDataManager:OnConstruct done")
end

function s_CSM_S_StoreDataManager:OnInitialize()
  _SP.Logger.Log("s_CSM_S_StoreDataManager:OnInitialize done")
end

function s_CSM_S_StoreDataManager:_SetupRecommendRedDotMirror()
  self.RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  if self.RedDotUIModule == nil then
    _SP.Logger.LogWarn("s_CSM_S_StoreDataManager:_SetupRecommendRedDotMirror RedDotUI is nil, skip mirror")
    return
  end
  local tableReader = self.ParentSubModule:GetSubModuleSystem("StoreTableReader")
  if nil == tableReader then
    _SP.Logger.LogWarn("s_CSM_S_StoreDataManager:_SetupRecommendRedDotMirror StoreTableReader is nil, skip mirror")
    return
  end
  local recommendChargeType = _SP.DataManager.DataEnumTypeConfig.ChargeType.Recommond
  local subIds = tableReader:GetSubStoreIdsByChargeType(recommendChargeType)
  self._RecommendRefChargeTypes = tableReader:GetChargeTypesBySubIds(subIds)
  if 0 == #self._RecommendRefChargeTypes then
    _SP.Logger.Log("s_CSM_S_StoreDataManager:_SetupRecommendRedDotMirror recommend refs empty, mirror idle")
  end
  self._RefRedDotChangeId = self.RedDotUIModule:RegisterRedDotNodeActiveChange(self, self._OnRefRedDotChange)
  self:_RefreshRecommendRedDot()
  _SP.Logger.LogFormat("s_CSM_S_StoreDataManager:_SetupRecommendRedDotMirror done refCount[%s] changeId[%s]", tostring(#self._RecommendRefChargeTypes), tostring(self._RefRedDotChangeId))
end

function s_CSM_S_StoreDataManager:_OnRefRedDotChange(RedDotConfigId, DynamicId)
  if RedDotConfigId ~= _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.ChargeGoodsTab then
    return
  end
  if self._RecommendRefChargeTypes == nil then
    return
  end
  local bHit = false
  for i = 1, #self._RecommendRefChargeTypes do
    if self._RecommendRefChargeTypes[i] == DynamicId then
      bHit = true
      break
    end
  end
  if not bHit then
    return
  end
  _SP.Logger.LogFormat("s_CSM_S_StoreDataManager:_OnRefRedDotChange hit DynamicId[%s], refresh recommend", tostring(DynamicId))
  self:_RefreshRecommendRedDot()
end

function s_CSM_S_StoreDataManager:_RefreshRecommendRedDot()
  if self.RedDotUIModule == nil or nil == self._RecommendRefChargeTypes then
    return
  end
  local chargeGoodsTab = _SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.ChargeGoodsTab
  local hasRed = false
  for i = 1, #self._RecommendRefChargeTypes do
    if self.RedDotUIModule:IsRedDotActive(chargeGoodsTab, self._RecommendRefChargeTypes[i]) then
      hasRed = true
      break
    end
  end
  local recommendChargeType = _SP.DataManager.DataEnumTypeConfig.ChargeType.Recommond
  _SP.Logger.LogFormat("s_CSM_S_StoreDataManager:_RefreshRecommendRedDot hasRed[%s]", tostring(hasRed))
  self.RedDotUIModule:SetRedDotActive(chargeGoodsTab, recommendChargeType, hasRed, "\230\142\168\232\141\144\233\149\156\229\131\143")
end

function s_CSM_S_StoreDataManager:OnUnInitialize()
  _SP.Logger.Log("s_CSM_S_StoreDataManager:OnUnInitialize begin")
  if self.currentStoreType ~= nil then
    self.OnStoreDeactivateDelegate:Broadcast(self.currentStoreType)
    self.currentStoreType = nil
  end
  self:_UnRegisterDisConnected()
  if nil ~= self.RedDotUIModule and nil ~= self._RefRedDotChangeId then
    self.RedDotUIModule:UnRegisterRedDotNodeActiveChange(self._RefRedDotChangeId)
  end
  self._RefRedDotChangeId = nil
  self._RecommendRefChargeTypes = nil
  self.RedDotUIModule = nil
  self.OnStoreActivateDelegate = nil
  self.OnStoreDeactivateDelegate = nil
  self.OnStoreDataUpdateDelegate = nil
  self.OnStoreDataChangeDelegate = nil
  self.OnStorePayResultDelegate = nil
  self.OnStoreShippedDelegate = nil
  self.currentStoreType = nil
  _SP.Logger.Log("s_CSM_S_StoreDataManager:OnUnInitialize done")
end

function s_CSM_S_StoreDataManager:RegisterDisConnected()
  self.IsDisConnected = false
  local TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")
  self.NetHandler_NetDisConnected = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.DisConnected, self, self.OnDisConnected)
  self.NetHandler_NetEstablished = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.OnEstablish, self, self.OnEstablished)
end

function s_CSM_S_StoreDataManager:InFiatPayment(chargeType, bInPayment)
  if self.currentStoreType == nil then
    _SP.Logger.Log("s_CSM_S_StoreDataManager:InFiatPayment no active store, skip")
    return
  end
  if self.currentStoreType == chargeType then
    self.InPaymentState = bInPayment
    _SP.Logger.LogFormat("s_CSM_S_StoreDataManager:InFiatPayment chargeType[%s] bInPayment[%s]", tostring(chargeType), tostring(bInPayment))
  end
end

function s_CSM_S_StoreDataManager:OpenStore(storeType)
  _SP.Logger.LogFormat("s_CSM_S_StoreDataManager:OpenStore storeType[%s] prevStoreType[%s]", tostring(storeType), tostring(self.currentStoreType))
  if self.currentStoreType ~= nil and self.currentStoreType ~= storeType then
    _SP.Logger.LogFormat("s_CSM_S_StoreDataManager:OpenStore single-active close prev storeType[%s]", tostring(self.currentStoreType))
    self:CloseStore()
  end
  self.currentStoreType = storeType
  self:_NotifySystems("OnStoreActivate", storeType)
  self.OnStoreActivateDelegate:Broadcast(storeType)
end

function s_CSM_S_StoreDataManager:CloseStore()
  _SP.Logger.LogFormat("s_CSM_S_StoreDataManager:CloseStore storeType[%s]", tostring(self.currentStoreType))
  if self.currentStoreType == nil then
    _SP.Logger.Log("s_CSM_S_StoreDataManager:CloseStore no active store, skip")
    return
  end
  local closingStoreType = self.currentStoreType
  self.currentStoreType = nil
  self:_NotifySystems("OnStoreDeactivate", closingStoreType)
  self.OnStoreDeactivateDelegate:Broadcast(closingStoreType)
end

function s_CSM_S_StoreDataManager:RegisterOnStoreActivate(luaobject, callback, ...)
  if self.OnStoreActivateDelegate then
    local bindID = self.OnStoreActivateDelegate:Register(luaobject, callback, ...)
    _SP.Logger.LogFormat("s_CSM_S_StoreDataManager:RegisterOnStoreActivate bindID[%s]", tostring(bindID))
    return bindID
  end
  _SP.Logger.LogWarn("s_CSM_S_StoreDataManager:RegisterOnStoreActivate delegate is nil")
  return nil
end

function s_CSM_S_StoreDataManager:UnRegisterOnStoreActivate(bindID)
  if self.OnStoreActivateDelegate then
    _SP.Logger.LogFormat("s_CSM_S_StoreDataManager:UnRegisterOnStoreActivate bindID[%s]", tostring(bindID))
    self.OnStoreActivateDelegate:UnRegister(bindID)
  end
end

function s_CSM_S_StoreDataManager:RegisterOnStoreDeactivate(luaobject, callback, ...)
  if self.OnStoreDeactivateDelegate then
    local bindID = self.OnStoreDeactivateDelegate:Register(luaobject, callback, ...)
    _SP.Logger.LogFormat("s_CSM_S_StoreDataManager:RegisterOnStoreDeactivate bindID[%s]", tostring(bindID))
    return bindID
  end
  _SP.Logger.LogWarn("s_CSM_S_StoreDataManager:RegisterOnStoreDeactivate delegate is nil")
  return nil
end

function s_CSM_S_StoreDataManager:UnRegisterOnStoreDeactivate(bindID)
  if self.OnStoreDeactivateDelegate then
    _SP.Logger.LogFormat("s_CSM_S_StoreDataManager:UnRegisterOnStoreDeactivate bindID[%s]", tostring(bindID))
    self.OnStoreDeactivateDelegate:UnRegister(bindID)
  end
end

function s_CSM_S_StoreDataManager:RegisterOnStoreDataUpdate(luaobject, callback, ...)
  if not self.OnStoreDataUpdateDelegate then
    _SP.Logger.LogWarn("s_CSM_S_StoreDataManager:RegisterOnStoreDataUpdate delegate is nil")
    return nil
  end
  local bindID = self.OnStoreDataUpdateDelegate:Register(luaobject, callback, ...)
  _SP.Logger.LogFormat("s_CSM_S_StoreDataManager:RegisterOnStoreDataUpdate bindID[%s]", tostring(bindID))
  return bindID
end

function s_CSM_S_StoreDataManager:UnRegisterOnStoreDataUpdate(bindID)
  if self.OnStoreDataUpdateDelegate then
    _SP.Logger.LogFormat("s_CSM_S_StoreDataManager:UnRegisterOnStoreDataUpdate bindID[%s]", tostring(bindID))
    self.OnStoreDataUpdateDelegate:UnRegister(bindID)
  end
end

function s_CSM_S_StoreDataManager:RegisterOnStoreDataChange(luaobject, callback, ...)
  if not self.OnStoreDataChangeDelegate then
    _SP.Logger.LogWarn("s_CSM_S_StoreDataManager:RegisterOnStoreDataChange delegate is nil")
    return nil
  end
  local bindID = self.OnStoreDataChangeDelegate:Register(luaobject, callback, ...)
  _SP.Logger.LogFormat("s_CSM_S_StoreDataManager:RegisterOnStoreDataChange bindID[%s]", tostring(bindID))
  return bindID
end

function s_CSM_S_StoreDataManager:UnRegisterOnStoreDataChange(bindID)
  if self.OnStoreDataChangeDelegate then
    _SP.Logger.LogFormat("s_CSM_S_StoreDataManager:UnRegisterOnStoreDataChange bindID[%s]", tostring(bindID))
    self.OnStoreDataChangeDelegate:UnRegister(bindID)
  end
end

function s_CSM_S_StoreDataManager:BroadcastStoreDataUpdate(chargeType)
  if self.OnStoreDataUpdateDelegate then
    _SP.Logger.LogFormat("s_CSM_S_StoreDataManager:BroadcastStoreDataUpdate chargeType[%s]", tostring(chargeType))
    self.OnStoreDataUpdateDelegate:Broadcast(chargeType)
  end
end

function s_CSM_S_StoreDataManager:BroadcastStoreDataChange(chargeType)
  if self.OnStoreDataChangeDelegate then
    _SP.Logger.LogFormat("s_CSM_S_StoreDataManager:BroadcastStoreDataChange chargeType[%s]", tostring(chargeType))
    self.OnStoreDataChangeDelegate:Broadcast(chargeType)
  end
end

function s_CSM_S_StoreDataManager:RegisterOnStorePayResult(luaobject, callback, ...)
  if not self.OnStorePayResultDelegate then
    _SP.Logger.LogWarn("s_CSM_S_StoreDataManager:RegisterOnStorePayResult delegate is nil")
    return nil
  end
  local bindID = self.OnStorePayResultDelegate:Register(luaobject, callback, ...)
  _SP.Logger.LogFormat("s_CSM_S_StoreDataManager:RegisterOnStorePayResult bindID[%s]", tostring(bindID))
  return bindID
end

function s_CSM_S_StoreDataManager:UnRegisterOnStorePayResult(bindID)
  if self.OnStorePayResultDelegate then
    _SP.Logger.LogFormat("s_CSM_S_StoreDataManager:UnRegisterOnStorePayResult bindID[%s]", tostring(bindID))
    self.OnStorePayResultDelegate:UnRegister(bindID)
  end
end

function s_CSM_S_StoreDataManager:BroadcastStorePayResult(chargeType, payRet)
  if self.OnStorePayResultDelegate then
    _SP.Logger.LogFormat("s_CSM_S_StoreDataManager:BroadcastStorePayResult chargeType[%s]", tostring(chargeType))
    self.OnStorePayResultDelegate:Broadcast(chargeType, payRet)
  end
end

function s_CSM_S_StoreDataManager:RegisterOnStoreShipped(luaobject, callback, ...)
  if not self.OnStoreShippedDelegate then
    _SP.Logger.LogWarn("s_CSM_S_StoreDataManager:RegisterOnStoreShipped delegate is nil")
    return nil
  end
  local bindID = self.OnStoreShippedDelegate:Register(luaobject, callback, ...)
  _SP.Logger.LogFormat("s_CSM_S_StoreDataManager:RegisterOnStoreShipped bindID[%s]", tostring(bindID))
  return bindID
end

function s_CSM_S_StoreDataManager:UnRegisterOnStoreShipped(bindID)
  if self.OnStoreShippedDelegate then
    _SP.Logger.LogFormat("s_CSM_S_StoreDataManager:UnRegisterOnStoreShipped bindID[%s]", tostring(bindID))
    self.OnStoreShippedDelegate:UnRegister(bindID)
  end
end

function s_CSM_S_StoreDataManager:BroadcastStoreShipped(ret)
  if self.OnStoreShippedDelegate then
    _SP.Logger.LogFormat("s_CSM_S_StoreDataManager:BroadcastStoreShipped chargeType[%s]", tostring(ret and ret.chargeType))
    self.OnStoreShippedDelegate:Broadcast(ret)
  end
end

function s_CSM_S_StoreDataManager:_UnRegisterDisConnected()
  if self.NetHandler_NetDisConnected then
    _SP.NetWork:UnRegisterNetHandler(self.NetHandler_NetDisConnected)
    self.NetHandler_NetDisConnected = nil
  end
  if self.NetHandler_NetEstablished then
    _SP.NetWork:UnRegisterNetHandler(self.NetHandler_NetEstablished)
    self.NetHandler_NetEstablished = nil
  end
  self.IsDisConnected = false
end

function s_CSM_S_StoreDataManager:OnDisConnected()
  self.IsDisConnected = true
  _SP.Logger.Log("s_CSM_S_StoreDataManager:OnDisConnected: IsDisConnected = true.")
end

function s_CSM_S_StoreDataManager:OnEstablished()
  if not self.IsDisConnected then
    return
  end
  self.IsDisConnected = false
  _SP.Logger.LogFormat("s_CSM_S_StoreDataManager:OnEstablished reconnect currentStoreType[%s]", tostring(self.currentStoreType))
  self:_NotifySystems("OnStoreReconnect", self.currentStoreType)
end

function s_CSM_S_StoreDataManager:_NotifySystems(methodName, storeType)
  local subSystems = self.ParentSubModule and self.ParentSubModule.SubSystems
  if nil == subSystems then
    _SP.Logger.LogWarn("s_CSM_S_StoreDataManager:_NotifySystems SubSystems is nil, method[%s]", methodName)
    return
  end
  _SP.Logger.LogFormat("s_CSM_S_StoreDataManager:_NotifySystems method[%s] storeType[%s]", methodName, tostring(storeType))
  for _, system in pairs(subSystems) do
    local method = system ~= self and system[methodName] or nil
    if type(method) == "function" then
      method(system, storeType)
    end
  end
end

return s_CSM_S_StoreDataManager
