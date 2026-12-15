local Comp_ShopMain_SystemParamCheck = {}

function Comp_ShopMain_SystemParamCheck:OnConstruct(ShopMainSystem)
  self.ShopMainSystem = ShopMainSystem
  self:RegistCheckFunction()
end

function Comp_ShopMain_SystemParamCheck:OnUnInitialize()
  self:UnRegistCheckFunction()
end

function Comp_ShopMain_SystemParamCheck:RegistCheckFunction()
  self.CheckHandle_CommonShopUI = _SP.SystemFunctionController:RegisterSystemParamCheckFunction(_SP.SystemFunctionController.Config.SystemFunctionType.CommonShopUI, self, self.CheckCommonShopUISystemParam)
  self.CheckHandle_BuffShopUI = _SP.SystemFunctionController:RegisterSystemParamCheckFunction(_SP.SystemFunctionController.Config.SystemFunctionType.BuffShopUI, self, self.CheckBuffShopUISystemParam)
  self.CheckHandle_SpecialShopUI = _SP.SystemFunctionController:RegisterSystemParamCheckFunction(_SP.SystemFunctionController.Config.SystemFunctionType.SpecialShopUI, self, self.CheckSpecialShopUISystemParam)
end

function Comp_ShopMain_SystemParamCheck:UnRegistCheckFunction()
  _SP.SystemFunctionController:UnRegisterSystemParamCheckFunction(_SP.SystemFunctionController.Config.SystemFunctionType.CommonShopUI)
  _SP.SystemFunctionController:UnRegisterSystemParamCheckFunction(_SP.SystemFunctionController.Config.SystemFunctionType.BuffShopUI)
  _SP.SystemFunctionController:UnRegisterSystemParamCheckFunction(_SP.SystemFunctionController.Config.SystemFunctionType.SpecialShopUI)
end

function Comp_ShopMain_SystemParamCheck:CheckCommonShopUISystemParam(Params)
  local ShopID
  if Params.ActiveParams.SystemJump then
    ShopID = Params.ActiveParams.SystemJump.IntArgs[1]
  elseif Params.ActiveParams.OpenShop then
    ShopID = Params.ActiveParams.OpenShop.ShopID
  else
    _SP.Logger.LogWarn("[Shop]Comp_ShopMain_SystemParamCheck:CheckCommonShopUISystemParam Params is unknown")
  end
  if not ShopID then
    return false
  end
  return nil ~= ShopID
end

function Comp_ShopMain_SystemParamCheck:CheckBuffShopUISystemParam(Params)
  local ShopID
  if Params.ActiveParams.SystemJump then
    ShopID = Params.ActiveParams.SystemJump.IntArgs[1]
  elseif Params.ActiveParams.OpenShop then
    ShopID = Params.ActiveParams.OpenShop.ShopID
  else
    _SP.Logger.LogWarn("[Shop]Comp_ShopMain_SystemParamCheck:CheckBuffShopUISystemParam Params is unknown")
  end
  if not ShopID then
    return false
  end
  return true
end

function Comp_ShopMain_SystemParamCheck:CheckSpecialShopUISystemParam(Params)
  local ShopID
  if Params.ActiveParams.SystemJump then
    ShopID = Params.ActiveParams.SystemJump.IntArgs[1]
  elseif Params.ActiveParams.OpenShop then
    ShopID = Params.ActiveParams.OpenShop.ShopID
  else
    _SP.Logger.LogWarn("[Shop]Comp_ShopMain_SystemParamCheck:CheckSpecialShopUISystemParam Params is unknown")
  end
  if not ShopID then
    return false
  end
  return true
end

function Comp_ShopMain_SystemParamCheck:_IsShopUnlocked(ShopID)
  local ShopData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_ShopTable, ShopID)
  if not ShopData then
    _SP.Logger.LogWarn("[Shop]Comp_ShopMain_SystemParamCheck:_IsShopUnlocked ShopData is nil")
    return false
  end
  if not ShopData.UnlockCondition then
    return true
  else
    local GlobalEventModule = self.ShopMainSystem:GetOtherSubModule("GlobalEvent")
    if not GlobalEventModule then
      _SP.Logger.LogWarn("[Shop]Comp_ShopMain_SystemParamCheck:_IsShopUnlocked GlobalEventModule is nil")
      return false
    end
    return GlobalEventModule:IsUnlockConditionReached(ShopData.UnlockCondition)
  end
end

return Comp_ShopMain_SystemParamCheck
