local s_CSM_CMUI_StepUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_CMUI_StepUI:OnConstruct()
end

function s_CSM_CMUI_StepUI:OnInitialize(WaitingList)
  if _SP.ModuleManager.CurrentModuleType ~= _SP.CommonDefine.ModuleType.CoffeeMake then
    _SP.Logger.Log("[CoffeeMake]s_CSM_CMUI_StepUI:OnInitialize CurrentModuleType is not CoffeeMake")
    return
  end
  self:LoadAssets(WaitingList)
  self.Params = {}
end

function s_CSM_CMUI_StepUI:LoadAssets(WaitingList)
  local AssetPaths = {}
  local CoffeeIngreTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_CoffeeIngre)
  if CoffeeIngreTable then
    for _, v in pairs(CoffeeIngreTable) do
      AssetPaths[#AssetPaths + 1] = v.IconPath
    end
  end
  local CoffeeAddInsTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_CoffeeAddIns)
  if CoffeeAddInsTable then
    for _, v in pairs(CoffeeAddInsTable) do
      AssetPaths[#AssetPaths + 1] = v.IconPath
    end
  end
  AssetPaths[#AssetPaths + 1] = self.SubModuleConfig.Btn_QTE_1_IconPath
  AssetPaths[#AssetPaths + 1] = self.SubModuleConfig.Btn_QTE_2_IconPath
  AssetPaths[#AssetPaths + 1] = self.SubModuleConfig.Btn_QTE_3_IconPath
  AssetPaths[#AssetPaths + 1] = self.SubModuleConfig.CupSize_1_IconPath
  AssetPaths[#AssetPaths + 1] = self.SubModuleConfig.CupSize_2_IconPath
  AssetPaths[#AssetPaths + 1] = self.SubModuleConfig.CupSize_3_IconPath
  self.WaitingListHandle = WaitingList:RegisterWaitingList(self.SubSystemName)
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.SubSystemName)
  self.IconLoader:LoadIconList(AssetPaths, self, self.OnLoadIconFinish)
end

function s_CSM_CMUI_StepUI:OnLoadIconFinish()
  if self.WaitingListHandle then
    self.WaitingListHandle:OnWaitingOver()
    self.WaitingListHandle = nil
  end
end

function s_CSM_CMUI_StepUI:OnUnInitialize()
  if self.WaitingListHandle then
    self.WaitingListHandle:OnWaitingOver()
    self.WaitingListHandle = nil
  end
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  self.StepType = nil
  self.Params = nil
end

function s_CSM_CMUI_StepUI:CreateAndOpenWidget(StepType, Params)
  local WidgetName = self.SubModuleConfig.StepToWidget[StepType]
  if WidgetName then
    self.StepType = StepType
    self.Params = Params
    self.ParentSubModule:OpenWidget(WidgetName)
  else
    _SP.Logger.LogWarn("[CoffeeMake]s_CSM_CMUI_StepUI:CreateAndOpenWidget StepType=%q WidgetName is nil", StepType)
  end
end

function s_CSM_CMUI_StepUI:CloseStepWidget(StepType)
  local WidgetName = self.SubModuleConfig.StepToWidget[StepType]
  if WidgetName then
    self.ParentSubModule:CloseWidget(WidgetName)
  end
end

function s_CSM_CMUI_StepUI:SetCurStepWidgetShow(bShow)
  local WidgetName = self.SubModuleConfig.StepToWidget[self.StepType]
  if WidgetName then
    local Controller = self.ParentSubModule.ViewModel:GetWidgetLuaObject(WidgetName)
    if Controller and Controller.SetStepWidgetShow then
      Controller:SetStepWidgetShow(bShow)
    end
  end
end

function s_CSM_CMUI_StepUI:SetStepPaused(StepType, Paused)
  local WidgetName = self.SubModuleConfig.StepToWidget[StepType]
  if WidgetName then
    local Controller = self.ParentSubModule.ViewModel:GetWidgetLuaObject(WidgetName)
    if Controller and Controller.SetGamePaused then
      Controller:SetGamePaused(Paused)
    end
  end
end

function s_CSM_CMUI_StepUI:OpenExitPopup()
  local PopupModule = self:GetOtherSubModule("Popup")
  if not PopupModule then
    _SP.Logger.LogWarn("s_CSM_CMUI_StepUI:OpenExitPopup PopupModule is nil")
    return
  end
  local args = {}
  args.title = _SP.MultiLanguageManager:GetLanguageTransData(1890210182)
  args.content = _SP.MultiLanguageManager:GetLanguageTransData(1890210183)
  
  function args.cancelCallBack()
  end
  
  args.confirmCallBack = self.ExitGameplay
  args.luaObject = self
  args.ConfirmDescId = 1890210185
  args.CancelDescId = 1890210184
  PopupModule:OnOpenDialog(args)
end

function s_CSM_CMUI_StepUI:ExitGameplay()
  _SP.Logger.Log("[CoffeeMake]s_CSM_CMUI_StepUI:ExitGameplay")
  local CoffeeMakeModule = self:GetOtherSubModule("CoffeeMake")
  if CoffeeMakeModule then
    CoffeeMakeModule:ExitGameplay()
  end
end

function s_CSM_CMUI_StepUI:OpenRestartPopup()
  local CoffeeMakeModule = self:GetOtherSubModule("CoffeeMake")
  if CoffeeMakeModule then
    local ProcessV2 = CoffeeMakeModule:GetCoffeeMakeProcessV2()
    if ProcessV2.PauseHandle then
      ProcessV2:SetPauseEnable(false)
      ProcessV2:OnGameplayPaused(true)
      local PopupModule = self:GetOtherSubModule("Popup")
      if not PopupModule then
        _SP.Logger.LogWarn("s_CSM_CMUI_StepUI:OpenRestartPopup PopupModule is nil")
        return
      end
      local args = {}
      args.title = _SP.MultiLanguageManager:GetLanguageTransData(1890210259)
      args.content = _SP.MultiLanguageManager:GetLanguageTransData(1890210260)
      args.cancelCallBack = self.OnCancel
      args.confirmCallBack = self.Restart
      args.closeCallBack = self.OnCancel
      args.luaObject = self
      args.ConfirmDescId = 1890210261
      args.CancelDescId = 1890210262
      PopupModule:OnOpenDialog(args)
    end
  end
end

function s_CSM_CMUI_StepUI:OnCancel()
  _SP.Logger.Log("[CoffeeMake]s_CSM_CMUI_StepUI:OnCancel")
  local CoffeeMakeModule = self:GetOtherSubModule("CoffeeMake")
  if CoffeeMakeModule then
    CoffeeMakeModule:GetCoffeeMakeProcessV2():SetPauseEnable(true)
    CoffeeMakeModule:GetCoffeeMakeProcessV2():OnGameplayPaused(false)
  end
end

function s_CSM_CMUI_StepUI:Restart()
  _SP.Logger.Log("[CoffeeMake]s_CSM_CMUI_StepUI:Restart")
  local CoffeeMakeModule = self:GetOtherSubModule("CoffeeMake")
  if CoffeeMakeModule then
    CoffeeMakeModule:GetCoffeeMakeProcessV2():SetPauseEnable(true)
    CoffeeMakeModule:GetCoffeeMakeProcessV2():OnGameplayPaused(false)
    CoffeeMakeModule:ResetMakingOrder()
  end
end

function s_CSM_CMUI_StepUI:GetStepDelegate(StepType, Params)
  if not self.Params then
    return
  end
  return self.Params.Delegate
end

return s_CSM_CMUI_StepUI
