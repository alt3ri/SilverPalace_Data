local s_CSM_CMUI_CoffeeEntranceUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_CMUI_CoffeeEntranceUI:OnConstruct(MainModuleConfig, WaitingList)
end

function s_CSM_CMUI_CoffeeEntranceUI:OnInitialize()
  self.HandleProxy = self.ParentSubModule:InitializeSubSystemFunctionHandle(self, {
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.GinkgoCafe,
    WidgetName = "UMG_IntelligenceCenter_LevelSelect"
  })
end

function s_CSM_CMUI_CoffeeEntranceUI:OnUnInitialize()
  self.HandleProxy = nil
end

function s_CSM_CMUI_CoffeeEntranceUI:OnSystemFunctionLoad(Params, WaitingList)
  self.CoffeeMakeModule = self:GetOtherSubModule("CoffeeMake")
  if self.CoffeeMakeModule then
    self.CoffeeMakeModule:InitNetData(WaitingList)
  end
end

function s_CSM_CMUI_CoffeeEntranceUI:OnSystemFunctionActive()
  if not self.CoffeeMakeModule or not self.CoffeeMakeModule:IsCoffeeNetDataValid() then
    _SP.Logger.LogFormat("[CoffeeMake]s_CSM_CMUI_CoffeeEntranceUI:OnSystemFunctionLoad CoffeeMakeModule is nil or CoffeeNetData is not valid")
    self.HandleProxy:TryExitSystem(self.SubSystemName)
    return
  end
  self.ParentSubModule:OpenWidget("UMG_IntelligenceCenter_LevelSelect")
end

function s_CSM_CMUI_CoffeeEntranceUI:OnSystemFunctionDeActive()
  self.ParentSubModule:CloseWidget("UMG_IntelligenceCenter_LevelSelect")
end

function s_CSM_CMUI_CoffeeEntranceUI:TryExitSystem()
  if self.HandleProxy then
    self.HandleProxy:TryExitSystem(self.SubSystemName)
  end
end

return s_CSM_CMUI_CoffeeEntranceUI
