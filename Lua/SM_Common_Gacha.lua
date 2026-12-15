local SM_Common_Gacha = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_Gacha.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_Gacha/SMC_Common_Gacha"):New()
SM_Common_Gacha.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_Gacha/SL_Common_Gacha"):New()

function SM_Common_Gacha:OnConstruct(MainModuleConfig)
  self.GachaSystem = self:GetGachaSystem()
  self.GachaRedDotSystem = self:GetSubModuleSystem("GachaRedDot")
end

function SM_Common_Gacha:OnInitialize(MainModuleConfig)
end

function SM_Common_Gacha:OnUnInitialize()
end

function SM_Common_Gacha:RegisterOnRecvPoolListDelegate(LuaObject, Callback, ...)
  return self.GachaSystem:RegisterOnRecvPoolListDelegate(LuaObject, Callback, ...)
end

function SM_Common_Gacha:UnRegisterOnRecvPoolListDelegate(BindID)
  self.GachaSystem:UnRegisterOnRecvPoolListDelegate(BindID)
end

function SM_Common_Gacha:RegisterOnRecvDoGachaResultDelegate(LuaObject, Callback, ...)
  return self.GachaSystem:RegisterOnRecvDoGachaResultDelegate(LuaObject, Callback, ...)
end

function SM_Common_Gacha:UnRegisterOnRecvDoGachaResultDelegate(BindID)
  self.GachaSystem:UnRegisterOnRecvDoGachaResultDelegate(BindID)
end

function SM_Common_Gacha:RegisterOnPoolDataUpdateDelegate(LuaObject, Callback, ...)
  return self.GachaSystem:RegisterOnPoolDataUpdateDelegate(LuaObject, Callback, ...)
end

function SM_Common_Gacha:UnRegisterOnPoolDataUpdateDelegate(BindID)
  self.GachaSystem:UnRegisterOnPoolDataUpdateDelegate(BindID)
end

function SM_Common_Gacha:RegisterOnGachaInterruptedDelegate(LuaObject, Callback, ...)
  return self.GachaSystem:RegisterOnGachaInterruptedDelegate(LuaObject, Callback, ...)
end

function SM_Common_Gacha:UnRegisterOnGachaInterruptedDelegate(BindID)
  self.GachaSystem:UnRegisterOnGachaInterruptedDelegate(BindID)
end

function SM_Common_Gacha:RegisterOnGachaRebateClaimDelegate(LuaObject, Callback, ...)
  return self.GachaSystem:RegisterOnGachaRebateClaimDelegate(LuaObject, Callback, ...)
end

function SM_Common_Gacha:UnRegisterOnGachaRebateClaimDelegate(BindID)
  self.GachaSystem:UnRegisterOnGachaRebateClaimDelegate(BindID)
end

function SM_Common_Gacha:RegisterOnGachaSelfSelectClaimDelegate(LuaObject, Callback, ...)
  return self.GachaSystem:RegisterOnGachaSelfSelectClaimDelegate(LuaObject, Callback, ...)
end

function SM_Common_Gacha:UnRegisterOnGachaSelfSelectClaimDelegate(BindID)
  self.GachaSystem:UnRegisterOnGachaSelfSelectClaimDelegate(BindID)
end

function SM_Common_Gacha:GetGachaSystem()
  return self:GetSubModuleSystem("Gacha")
end

function SM_Common_Gacha:TryReqPoollist()
  return self.GachaSystem:TryReqPoollist()
end

function SM_Common_Gacha:TryReqDoGacha(PoolID, DrawCount)
  return self.GachaSystem:TryReqDoGacha(PoolID, DrawCount)
end

function SM_Common_Gacha:CanDoGacha(PoolID, DrawCount)
  return self.GachaSystem:CanDoGacha(PoolID, DrawCount)
end

function SM_Common_Gacha:GetPoolList()
  return self.GachaSystem:GetPoolList()
end

function SM_Common_Gacha:IsFirstGacha()
  return self.GachaSystem:IsFirstGacha()
end

function SM_Common_Gacha:IsFirstMultiGacha()
  return self.GachaSystem:IsFirstMultiGacha()
end

function SM_Common_Gacha:GetGachaPoolData(PoolID)
  return self.GachaSystem:GetGachaPoolData(PoolID)
end

function SM_Common_Gacha:TryReqRebateClaim(PoolID, CountTrigger)
  return self.GachaSystem:TryReqRebateClaim(PoolID, CountTrigger)
end

function SM_Common_Gacha:TryReqSelfSelectClaim(PoolID, SelectedItemID)
  return self.GachaSystem:TryReqSelfSelectClaim(PoolID, SelectedItemID)
end

function SM_Common_Gacha:GetRebateTierList(PoolID)
  local PoolData = self.GachaSystem:GetGachaPoolData(PoolID)
  if not PoolData then
    return {}
  end
  return PoolData:GetRebateTierList()
end

function SM_Common_Gacha:GetMaxClaimableRebateCount(PoolID)
  local PoolData = self.GachaSystem:GetGachaPoolData(PoolID)
  if not PoolData then
    return 0
  end
  return PoolData:GetMaxClaimableRebateCount()
end

function SM_Common_Gacha:GetMaxRebateCountTrigger(PoolID)
  local PoolData = self.GachaSystem:GetGachaPoolData(PoolID)
  if not PoolData then
    return 0
  end
  return PoolData:GetMaxRebateCountTrigger()
end

function SM_Common_Gacha:IsRebateTierClaimed(PoolID, CountTrigger)
  local PoolData = self.GachaSystem:GetGachaPoolData(PoolID)
  if not PoolData then
    return false
  end
  return PoolData:IsRebateTierClaimed(CountTrigger)
end

function SM_Common_Gacha:HasSelfSelect(PoolID)
  local PoolData = self.GachaSystem:GetGachaPoolData(PoolID)
  if not PoolData then
    return false
  end
  return PoolData:HasSelfSelect()
end

function SM_Common_Gacha:HasRebate(PoolID)
  local PoolData = self.GachaSystem:GetGachaPoolData(PoolID)
  if not PoolData then
    return false
  end
  return PoolData:HasRebate()
end

function SM_Common_Gacha:IsSelfSelectClaimable(PoolID)
  local PoolData = self.GachaSystem:GetGachaPoolData(PoolID)
  if not PoolData then
    return false
  end
  return PoolData:IsSelfSelectClaimable()
end

function SM_Common_Gacha:IsSelfSelectClaimed(PoolID)
  local PoolData = self.GachaSystem:GetGachaPoolData(PoolID)
  if not PoolData then
    return false
  end
  return PoolData:IsSelfSelectClaimed()
end

function SM_Common_Gacha:GetSelfSelectItemList(PoolID)
  local PoolData = self.GachaSystem:GetGachaPoolData(PoolID)
  if not PoolData then
    return {}
  end
  return PoolData:GetSelfSelectItemList()
end

function SM_Common_Gacha:RefreshFirstGachaFlag()
  self.GachaSystem:RefreshFirstGachaFlag()
end

return SM_Common_Gacha
