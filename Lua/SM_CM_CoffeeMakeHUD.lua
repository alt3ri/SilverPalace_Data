local SM_CM_CoffeeMakeHUD = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_CM_CoffeeMakeHUD.SubModuleConfig = _SP.MakeClass("Module/MainModule_CoffeeMake/SM_CM_CoffeeMakeHUD/SMC_CM_CoffeeMakeHUD"):New()
SM_CM_CoffeeMakeHUD.SystemListConfig = _SP.MakeClass("Module/MainModule_CoffeeMake/SM_CM_CoffeeMakeHUD/SL_CM_CoffeeMakeHUD"):New()

function SM_CM_CoffeeMakeHUD:OnConstruct(MainModuleConfig)
end

function SM_CM_CoffeeMakeHUD:OnInitialize(MainModuleConfig)
end

function SM_CM_CoffeeMakeHUD:OnUnInitialize()
end

function SM_CM_CoffeeMakeHUD:CreateAndOpenStepWidget(StepType, Params)
  return self:GetStepSystem():CreateAndOpenWidget(StepType, Params)
end

function SM_CM_CoffeeMakeHUD:CloseStepWidget(StepType)
  return self:GetStepSystem():CloseStepWidget(StepType)
end

function SM_CM_CoffeeMakeHUD:SetStepPaused(StepType, Paused)
  return self:GetStepSystem():SetStepPaused(StepType, Paused)
end

function SM_CM_CoffeeMakeHUD:OpenMainWidget()
  return self:OpenWidget("UMG_CoffeeMake_Main")
end

function SM_CM_CoffeeMakeHUD:GetStepSystem()
  return self:GetSubModuleSystem("StepUI")
end

function SM_CM_CoffeeMakeHUD:ShowTimeUp(LuaObject, Callback)
  self:OpenWidget("UMG_CoffeeMake_CountDown")
  local CountDownContrller = self.ViewModel:GetWidgetLuaObject("UMG_CoffeeMake_CountDown")
  if not CountDownContrller then
    _SP.Logger.LogWarn("[CoffeeMake]SM_CM_CoffeeMakeHUD:ShowTimeUp MainController is nil")
    return
  end
  CountDownContrller:ShowTimeUp(LuaObject, Callback)
end

function SM_CM_CoffeeMakeHUD:ShowPreCountDown(LuaObject, Callback)
  self:OpenWidget("UMG_CoffeeMake_CountDown")
  local CountDownContrller = self.ViewModel:GetWidgetLuaObject("UMG_CoffeeMake_CountDown")
  if not CountDownContrller then
    _SP.Logger.LogWarn("[CoffeeMake]SM_CM_CoffeeMakeHUD:ShowPreCountDown MainController is nil")
    return
  end
  CountDownContrller:ShowPreCountDown(LuaObject, Callback)
end

function SM_CM_CoffeeMakeHUD:ShowMatch(bMatched, CoffeeIcon)
  if not self.bMatchUIOpened then
    self.bMatchUIOpened = true
    self:OpenWidget("UMG_CoffeeMake_Achievement")
  end
  local AchievementController = self.ViewModel:GetWidgetLuaObject("UMG_CoffeeMake_Achievement")
  if not AchievementController then
    _SP.Logger.LogWarn("[CoffeeMake]SM_CM_CoffeeMakeHUD:ShowMatch AchievementController is nil")
    return
  end
  AchievementController:ShowMatch(bMatched, CoffeeIcon)
end

function SM_CM_CoffeeMakeHUD:PlayMovieByName(MovieName, bLoop)
  local MainController = self.ViewModel:GetWidgetLuaObject("UMG_CoffeeMake_Main")
  if not MainController then
    _SP.Logger.LogWarn("[CoffeeMake]SM_CM_CoffeeMakeHUD:PlayMovieByName MainController is nil")
    return
  end
  MainController:OpenAndPlayMovie(MovieName, bLoop)
end

function SM_CM_CoffeeMakeHUD:SetLevelSelectQuitEnable(Enable)
  local MainController = self.ViewModel:GetWidgetLuaObject("UMG_CoffeeMake_Main")
  if not MainController then
    return
  end
  local Visibility = Enable and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  MainController:SetWidgetLuaBindingValue("Btn_Exit_Visibility", Visibility)
end

return SM_CM_CoffeeMakeHUD
