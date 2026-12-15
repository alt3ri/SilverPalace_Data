local SM_Common_CoffeeMake = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_CoffeeMake.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_CoffeeMake/SMC_Common_CoffeeMake"):New()
SM_Common_CoffeeMake.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SubModule_CoffeeMake/SL_Common_CoffeeMake"):New()

function SM_Common_CoffeeMake:OnConstruct(MainModuleConfig)
end

function SM_Common_CoffeeMake:OnInitialize(MainModuleConfig)
end

function SM_Common_CoffeeMake:OnUnInitialize()
end

function SM_Common_CoffeeMake:InitNetData(WaitingList)
  return self:GetCoffeeMakeSystem():InitNetData(WaitingList)
end

function SM_Common_CoffeeMake:IsCoffeeNetDataValid()
  return self:GetCoffeeMakeSystem().bNetDataValid == true
end

function SM_Common_CoffeeMake:RequestStartStage(StageID)
  return self:GetCoffeeMakeSystem():RequestStartStage(StageID)
end

function SM_Common_CoffeeMake:ExitGameplay()
  return self:GetCoffeeMakeSystem():ExitGameplay()
end

function SM_Common_CoffeeMake:RequestClaimRepeatableReward(StageID, ReceiveTime)
  return self:GetCoffeeMakeSystem():RequestClaimRepeatableReward(StageID, ReceiveTime)
end

function SM_Common_CoffeeMake:GetCoffeeMakeSystem()
  return self:GetSubModuleSystem("CoffeeMakeSystem")
end

function SM_Common_CoffeeMake:GetCoffeeMakeProcessV2()
  return self:GetSubModuleSystem("CoffeeMakeProcessV2")
end

function SM_Common_CoffeeMake:ResetMakingOrder()
  return self:GetCoffeeMakeProcessV2():ResetMakingOrder()
end

function SM_Common_CoffeeMake:GetUnlockIngreIDList()
  return self:GetCoffeeMakeProcessV2().UnlockIngreIDList or {}
end

function SM_Common_CoffeeMake:GetUnlockAddInsIDList()
  return self:GetCoffeeMakeProcessV2().UnlockAddInsIDList or {}
end

function SM_Common_CoffeeMake:GetHasGrindStep(StageID)
  return self:GetCoffeeMakeProcessV2():GetHasGrindStep(StageID)
end

return SM_Common_CoffeeMake
