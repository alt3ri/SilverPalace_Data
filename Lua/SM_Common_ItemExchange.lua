local SM_Common_ItemExchange = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_ItemExchange.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_ItemExchange/SMC_Common_ItemExchange"):New()
SM_Common_ItemExchange.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_ItemExchange/SL_Common_ItemExchange"):New()

function SM_Common_ItemExchange:OnConstruct(MainModuleConfig)
  self.ExchangeSystem = self:GetSubModuleSystem("ExchangeSystem")
end

function SM_Common_ItemExchange:OnInitialize(MainModuleConfig)
end

function SM_Common_ItemExchange:OnUnInitialize()
end

function SM_Common_ItemExchange:RegisterOnItemExchangeCompleteDelegate(LuaObject, Callback, ...)
  return self.ExchangeSystem:RegisterOnItemExchangeCompleteDelegate(LuaObject, Callback, ...)
end

function SM_Common_ItemExchange:UnRegisterOnItemExchangeCompleteDelegate(BindID)
  self.ExchangeSystem:UnRegisterOnItemExchangeCompleteDelegate(BindID)
end

function SM_Common_ItemExchange:GetExchangeSystem()
  return self:GetSubModuleSystem("ExchangeSystem")
end

function SM_Common_ItemExchange:TryExchangeItem(TargetItemID, TargetItemCount, SourceItemID, exactly)
  return self.ExchangeSystem:TryExchangeItem(TargetItemID, TargetItemCount, SourceItemID, exactly)
end

function SM_Common_ItemExchange:CanExchangeItem(TargetItemID, TargetItemCount, SourceItemID, exactly)
  return self.ExchangeSystem:CanExchangeItem(TargetItemID, TargetItemCount, SourceItemID, exactly)
end

function SM_Common_ItemExchange:GetExchangeItemCost(TargetItemID)
  return self.ExchangeSystem:GetExchangeItemCost(TargetItemID)
end

function SM_Common_ItemExchange:GetExchangeItemCandidates(TargetItemID)
  return self.ExchangeSystem:GetExchangeItemCandidates(TargetItemID)
end

function SM_Common_ItemExchange:HasRecipe(Requirements)
  return self.ExchangeSystem:HasRecipe(Requirements)
end

function SM_Common_ItemExchange:GetNeedItemID(TargetItemID)
  return self.ExchangeSystem:GetNeedItemID(TargetItemID)
end

function SM_Common_ItemExchange:GetMaxExchangeInfo(TargetItemID)
  return self.ExchangeSystem:GetMaxExchangeInfo(TargetItemID)
end

function SM_Common_ItemExchange:TryMultiExchangeItem(Requirements, exactly)
  return self.ExchangeSystem:TryMultiExchangeItem(Requirements, exactly)
end

function SM_Common_ItemExchange:GetExchangePlanResultEnum()
  return self.SubModuleConfig.ExchangePlanResult
end

function SM_Common_ItemExchange:GetItemExchangePlan(Requirements, exactly, preview)
  return self.ExchangeSystem:GetItemExchangePlan(Requirements, exactly, preview)
end

function SM_Common_ItemExchange:ExecuteItemExchangePlan(ItemExchangeEntries)
  return self.ExchangeSystem:ExecuteItemExchangePlan(ItemExchangeEntries)
end

function SM_Common_ItemExchange:RegisterOnMultiItemExchangeCompleteDelegate(LuaObject, Callback, ...)
  return self.ExchangeSystem:RegisterOnMultiItemExchangeCompleteDelegate(LuaObject, Callback, ...)
end

function SM_Common_ItemExchange:UnRegisterOnMultiItemExchangeCompleteDelegate(BindID)
  self.ExchangeSystem:UnRegisterOnMultiItemExchangeCompleteDelegate(BindID)
end

function SM_Common_ItemExchange:ShowCommonItemExchangePopup(Params)
  if _SP.SystemFunctionController == nil then
    _SP.Logger.LogError("SM_Common_ItemExchange:ShowCommonItemExchangePopup: SystemFunctionController is nil")
    return nil
  end
  return _SP.SystemFunctionController:SwitchDependentGroup("ItemExchange", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "Single", Params, false)
end

function SM_Common_ItemExchange:ShowSingleExchangePopup(Params)
  if _SP.SystemFunctionController == nil then
    _SP.Logger.LogError("SM_Common_ItemExchange:ShowSingleExchangePopup: SystemFunctionController is nil")
    return nil
  end
  if not _SP.SystemFunctionController:IsGroupValid("ItemExchange") then
    _SP.Logger.LogWarn("SM_Common_ItemExchange:ShowSingleExchangePopup: ItemExchange group is invalid")
    return nil
  end
  return _SP.SystemFunctionController:SwitchDependentGroup("ItemExchange", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "SingleExchange", Params, false)
end

function SM_Common_ItemExchange:ShowMultiItemExchangePopup(Params)
  if _SP.SystemFunctionController == nil then
    _SP.Logger.LogWarn("SM_Common_ItemExchange:ShowMultiItemExchangePopup: SystemFunctionController is nil")
    return nil
  end
  if not _SP.SystemFunctionController:IsGroupValid("ItemExchange") then
    _SP.Logger.LogWarn("SM_Common_ItemExchange:ShowMultiItemExchangePopup: ItemExchange group is invalid")
    return nil
  end
  if type(Params) ~= "table" or "table" ~= type(Params.ItemExchangeEntries) or 0 == #Params.ItemExchangeEntries then
    _SP.Logger.LogWarn("SM_Common_ItemExchange:ShowMultiItemExchangePopup: Invalid item exchange entries !")
    return nil
  end
  return _SP.SystemFunctionController:SwitchDependentGroup("ItemExchange", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "Multi", Params, false)
end

function SM_Common_ItemExchange:ShowMultiItemExchangePopupByRequirements(Requirements, LuaObject, Callback)
  if not self:HasRecipe(Requirements) then
    return false
  end
  local can_exchange, requirement_results, entries = self:GetItemExchangePlan(Requirements, false, true)
  local result_enum = self:GetExchangePlanResultEnum()
  for _, result in pairs(requirement_results) do
    if result == result_enum.NoRecipe then
      return false
    end
  end
  local params = {
    CanExchange = can_exchange,
    ItemExchangeEntries = entries,
    LuaObj = LuaObject,
    LuaFunc = Callback
  }
  local handle = self:ShowMultiItemExchangePopup(params)
  return nil ~= handle
end

return SM_Common_ItemExchange
