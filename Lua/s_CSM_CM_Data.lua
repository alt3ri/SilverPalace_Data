local s_CSM_CM_Data = _SP.MakeClass("Module/CommonSubModule/SubModule_CharacterTraining/ModuleBase/CharacterTrainingSystemBase")

function s_CSM_CM_Data:OnConstruct()
end

function s_CSM_CM_Data:OnInitialize()
  self:BuildMotiveLevelUpFlow()
  self:BuildMotiveBreakUpFlow()
  self:BuildMotiveRefineUpFlow()
  self:BuildMotiveExtraBreakUpFlow()
  self:BuildMotiveChangeSkinFlow()
  self.LongPressBtnClass = _SP.MakeClass("Module/CommonSubModule/SubModule_CharacterTraining/View/v_CharacterTraining_LongPressBtn")
  self.IdentityTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_IdentityTable)
  self.ItemFilterTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_ItemFilterTable)
  self.ItemSortRuleTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_ItemSortRuleTable)
  self.OnCoreTickDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnShowFilterEvent = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnMotiveLvVisChangedEvent = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.MotiveLvUpListChanged = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.MotiveRefineListVisChangedEvent = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.MotiveRefineListChanged = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.FilterRareChanged = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  self.BindMotiveAdd = self.PlayerDetailDataModule:RegisterMotiveAddDelegate(self, self.OnSetAllMotiveList)
  self.BindMotiveRemove = self.PlayerDetailDataModule:RegisterMotiveRemoveDelegate(self, self.OnSetAllMotiveList)
  self.BindMotiveLevelUp = self.PlayerDetailDataModule:RegisterMotiveLevelUpDelegate(self, self.MotiveLevelUpFlow_OnLevelUpResult)
  self.BindMotiveBreakUp = self.PlayerDetailDataModule:RegisterMotiveBreakUpDelegate(self, self.MotiveBreakUpFlow_OnBreakUpResult)
  self.BindMotiveRefineUp = self.PlayerDetailDataModule:RegisterMotiveRefineUpDelegate(self, self.MotiveRefineUpFlow_OnRefineUpResult)
  self.BindMotiveChangeSkin = self.PlayerDetailDataModule:RegisterMotiveSkinChangedDelegate(self, self.MotiveChangeSkinFlow_OnChangeSkinResult)
  self.sortData = {}
  self.sortIDList = {}
  self.curMotiveUID = 0
  self.FilterRareIndex = 1
  self.MaterialMotiveLvCostList = {}
  self.MaterialMotiveRefineCostList = {}
  self.MotiveLvCostList = {}
  self.allMotiveList = {}
  self.longPressBtns = {}
  self.motiveSkinList = {}
  self:OnSetMotiveSkinList()
  self:OnSetSortData()
  self:OnSetAllMotiveList()
end

function s_CSM_CM_Data:OnUnInitialize()
  self.MotiveLevelUpFlow:OnFlowFinish("s_CSM_CM_Data:OnUnInitialize")
  self.MotiveBreakUpFlow:OnFlowFinish("s_CSM_CM_Data:OnUnInitialize")
  self.MotiveRefineUpFlow:OnFlowFinish("s_CSM_CM_Data:OnUnInitialize")
  self.MotiveExtraBreakUpFlow:OnFlowFinish("s_CSM_CM_Data:OnUnInitialize")
  self.MotiveChangeSkinFlow:OnFlowFinish("s_CSM_CM_Data:OnUnInitialize")
  if self.BindMotiveAdd then
    self.PlayerDetailDataModule:UnRegisterMotiveAddDelegate(self.BindMotiveAdd)
    self.BindMotiveAdd = nil
  end
  if self.BindMotiveRemove then
    self.PlayerDetailDataModule:UnRegisterMotiveRemoveDelegate(self.BindMotiveRemove)
    self.BindMotiveRemove = nil
  end
  if self.BindMotiveLevelUp then
    self.PlayerDetailDataModule:UnRegisterMotiveLevelUpDelegate(self.BindMotiveLevelUp)
    self.BindMotiveLevelUp = nil
  end
  if self.BindMotiveBreakUp then
    self.PlayerDetailDataModule:UnRegisterMotiveBreakUpDelegate(self.BindMotiveBreakUp)
    self.BindMotiveBreakUp = nil
  end
  if self.BindMotiveRefineUp then
    self.PlayerDetailDataModule:UnRegisterMotiveRefineUpDelegate(self.BindMotiveRefineUp)
    self.BindMotiveRefineUp = nil
  end
  if self.BindMotiveChangeSkin then
    self.PlayerDetailDataModule:UnRegisterMotiveSkinChangedDelegate(self.BindMotiveChangeSkin)
    self.BindMotiveChangeSkin = nil
  end
end

function s_CSM_CM_Data:OnCoreTick(delta_time)
  if self.MotiveLevelUpFlow ~= nil then
    self.MotiveLevelUpFlow:Tick(delta_time)
  end
  if nil ~= self.MotiveBreakUpFlow then
    self.MotiveBreakUpFlow:Tick(delta_time)
  end
  if nil ~= self.MotiveRefineUpFlow then
    self.MotiveRefineUpFlow:Tick(delta_time)
  end
  if nil ~= self.MotiveExtraBreakUpFlow then
    self.MotiveExtraBreakUpFlow:Tick(delta_time)
  end
  if nil ~= self.MotiveChangeSkinFlow then
    self.MotiveChangeSkinFlow:Tick(delta_time)
  end
  for btn, _ in pairs(self.longPressBtns) do
    btn:OnTick(delta_time)
  end
  self.OnCoreTickDelegate:Broadcast(delta_time)
end

function s_CSM_CM_Data:RegisterCoreTickDelegate(lua_object, callback, ...)
  return self.OnCoreTickDelegate:Register(lua_object, callback, ...)
end

function s_CSM_CM_Data:UnRegisterCoreTickDelegate(bind_id)
  self.OnCoreTickDelegate:UnRegister(bind_id)
end

function s_CSM_CM_Data:BuildMotiveLevelUpFlow()
  local training_module = self:GetOtherSubModule("CharacterTraining")
  if nil == training_module then
    _SP.Logger.LogError("s_CSM_CM_Data:BuildMotiveLevelUpFlow: CharacterTraining module not found !")
    return
  end
  self.MotiveLevelUpFlow = training_module:BuildBusinessFlow("MotiveLevelUpFlow")
  self.MotiveLevelUpFlow:RegisterStep("DisableInput", training_module, training_module.CommonFlowStep_DisableInput)
  self.MotiveLevelUpFlow:RegisterStep("SendRequest", self, self.MotiveLevelUpFlow_SendRequest, 5)
  self.MotiveLevelUpFlow:RegisterStepTimeout("SendRequest", self.MotiveLevelUpFlow_SendRequest_Timeout)
  self.MotiveLevelUpFlow:RegisterStep("PlayMotiveLevelChangeAnimation", self, self.MotiveLevelUpFlow_PlayMotiveLevelChangeAnimation, 0.92)
  self.MotiveLevelUpFlow:RegisterStep("WaitLevelUpResultOpen", self, self.MotiveLevelUpFlow_WaitLevelUpResultOpen, 0.33)
  self.MotiveLevelUpFlow:RegisterStep("LevelUpResultClose", self, self.MotiveLevelUpFlow_LevelUpResultClose)
  self.MotiveLevelUpFlow:RegisterFinal(training_module, training_module.CommonFlowStep_EnableInput)
end

function s_CSM_CM_Data:MotiveLevelUpFlow_SendRequest(flow, step_name, action_name, MotiveUID, materialItemList)
  if not self.PlayerDetailDataModule then
    _SP.Logger.LogError("s_CSM_CM_Data:MotiveLevelUpFlow_SendRequest: PlayerDetailDataModule is nil")
    flow:OnFlowFinish()
    return
  end
  self.PlayerDetailDataModule:Request_MotiveLevelUp(MotiveUID, materialItemList)
end

function s_CSM_CM_Data:MotiveLevelUpFlow_OnLevelUpResult(MotiveUID, level_before, level_after, recycle_items)
  if self.MotiveLevelUpFlow ~= nil and self.MotiveLevelUpFlow:IsCurrentStep("SendRequest") then
    self.MotiveLevelUpFlow:AppendCustomArguments(level_before, level_after, recycle_items)
    self.MotiveLevelUpFlow:OnStepFinish("SendRequest")
  else
    local controller = self.ParentSubModule.ViewModel:GetWidgetLuaObject("UMG_CharacterMotive_Popup_Upgrade")
    if nil ~= controller and controller.bIsShow then
      controller:OnShowMotiveLvUp(MotiveUID, level_before, level_after)
    else
      controller = self.ParentSubModule.ViewModel:GetWidgetLuaObject("UMG_CharacterMotive_UpgradeUI")
      if nil ~= controller and controller.bIsShow then
        controller:OnShowMotiveUpgrade()
      end
    end
  end
end

function s_CSM_CM_Data:MotiveLevelUpFlow_SendRequest_Timeout(flow, step_name, action_name, MotiveUID)
  _SP.Logger.LogError("s_CSM_CM_Data:MotiveLevelUpFlow_SendRequest_Timeout: MotiveUID = %s", tostring(MotiveUID))
  flow:OnFlowFinish("ResponseTimeout")
end

function s_CSM_CM_Data:MotiveLevelUpFlow_PlayMotiveLevelChangeAnimation(flow, step_name, action_name, MotiveUID, _, level_before, level_after, recycle_items)
  local controller = self.ParentSubModule.ViewModel:GetWidgetLuaObject("UMG_CharacterMotive_Enhance")
  if nil == controller or not controller.bIsShow then
    flow:OnStepActionFinish(step_name, action_name)
    return
  end
  if level_before == level_after then
    controller:PlayMotiveLevelNotChangeAnimation(flow, step_name, action_name)
    return
  end
  controller:PlayMotiveLevelChangeAnimation(flow, step_name, action_name)
end

function s_CSM_CM_Data:MotiveLevelUpFlow_WaitLevelUpResultOpen(flow, step_name, action_name, MotiveUID, _, level_before, level_after, recycle_items)
  if level_before == level_after then
    flow:OnFlowFinish("MotiveLevelNotChange")
    return
  end
  local curCultivationStage = ""
  if self.PlayerDetailDataModule ~= nil then
    curCultivationStage = self.PlayerDetailDataModule:GetMotiveCultivationStage(MotiveUID)
  end
  if "Break" == curCultivationStage or "ExtraBreak" == curCultivationStage then
    local controllerEnhance = self.ParentSubModule.ViewModel:GetWidgetLuaObject("UMG_CharacterMotive_Enhance")
    if nil ~= controllerEnhance and nil ~= controllerEnhance.WidgetBP and controllerEnhance.WidgetBP:IsValid() and nil ~= controllerEnhance.WidgetBP.Common_Out then
      self.ViewModel:CloseWidget("UMG_CharacterMotive_Enhance")
    end
  elseif "Complete" == curCultivationStage then
    local controllerEnhance = self.ParentSubModule.ViewModel:GetWidgetLuaObject("UMG_CharacterMotive_Enhance")
    if nil ~= controllerEnhance and nil ~= controllerEnhance.WidgetBP and controllerEnhance.WidgetBP:IsValid() and nil ~= controllerEnhance.WidgetBP.Common_Out then
      controllerEnhance:OnShowMotiveLevel()
      controllerEnhance:OnShowMotiveAttribute()
    end
  end
end

function s_CSM_CM_Data:MotiveLevelUpFlow_WaitLevelUpResultClose(flow, step_name, action_name, MotiveUID, _, level_before, level_after, recycle_items)
  local training_module = self:GetTrainingModule()
  if nil == training_module then
    flow:OnFlowFinish("Training module not found")
    return
  end
  training_module:EnableCharacterTrainingUIInput(flow.Name)
end

function s_CSM_CM_Data:MotiveLevelUpFlow_LevelUpResultClose(flow, step_name, action_name, MotiveUID, _, level_before, level_after, recycle_items)
  local curCultivationStage = ""
  if self.PlayerDetailDataModule ~= nil then
    curCultivationStage = self.PlayerDetailDataModule:GetMotiveCultivationStage(MotiveUID)
  end
  if "Break" == curCultivationStage then
    local controllerUpgradeUI = self.ParentSubModule.ViewModel:GetWidgetLuaObject("UMG_CharacterMotive_UpgradeUI")
    if nil ~= controllerUpgradeUI then
      controllerUpgradeUI:OnShowMotiveUpgrade()
    end
    local controllerAscend = self.ParentSubModule.ViewModel:GetWidgetLuaObject("UMG_CharacterMotive_Ascend")
    if nil ~= controllerAscend and nil ~= controllerAscend.WidgetBP and controllerAscend.WidgetBP:IsValid() and nil ~= controllerAscend.WidgetBP.Common_In then
      controllerAscend.WidgetBP:PlayAnimation(controllerAscend.WidgetBP.Common_In)
    end
  elseif "ExtraBreak" == curCultivationStage then
    local controllerUpgradeUI = self.ParentSubModule.ViewModel:GetWidgetLuaObject("UMG_CharacterMotive_UpgradeUI")
    if nil ~= controllerUpgradeUI then
      controllerUpgradeUI:OnShowMotiveUpgrade()
    end
    local controllerAscend = self.ParentSubModule.ViewModel:GetWidgetLuaObject("UMG_CharacterMotive_SpecialTraining")
    if nil ~= controllerAscend and nil ~= controllerAscend.WidgetBP and controllerAscend.WidgetBP:IsValid() and nil ~= controllerAscend.WidgetBP.Common_In then
      controllerAscend.WidgetBP:PlayAnimation(controllerAscend.WidgetBP.Common_In)
    end
  end
  self:OnShowObtainItem(recycle_items)
  local training_module = self:GetTrainingModule()
  if nil == training_module then
    flow:OnFlowFinish("Training module not found")
    return
  end
  training_module:EnableCharacterTrainingUIInput(flow.Name)
  flow:OnStepActionFinish(step_name, action_name)
end

function s_CSM_CM_Data:OnShowObtainItem(recycle_items)
  if recycle_items and _SP.SPUtil.CountTableNum(recycle_items) > 0 then
    local Item = recycle_items
    local itemList = {}
    for _, v in pairs(Item) do
      if v.count > 0 then
        itemList[#itemList + 1] = {
          id = v.item_id,
          num = v.count
        }
      end
    end
    if #itemList > 0 then
      local SystemFunctionController = self:GetOtherSubModule("SystemFunctionController")
      if nil ~= SystemFunctionController then
        SystemFunctionController:SwitchGroupBySystemLogic("ObtainItemsPopup", itemList, "ObtainItemsUI")
      end
    end
  end
end

function s_CSM_CM_Data:BuildMotiveBreakUpFlow()
  local training_module = self:GetOtherSubModule("CharacterTraining")
  if nil == training_module then
    _SP.Logger.LogError("s_CSM_CM_Data:BuildMotiveBreakUpFlow: CharacterTraining module not found !")
    return
  end
  self.MotiveBreakUpFlow = training_module:BuildBusinessFlow("MotiveBreakUpFlow")
  self.MotiveBreakUpFlow:RegisterStep("DisableInput", training_module, training_module.CommonFlowStep_DisableInput)
  self.MotiveBreakUpFlow:RegisterStep("SendRequest", self, self.MotiveBreakUpFlow_SendRequest, 5)
  self.MotiveBreakUpFlow:RegisterStepTimeout("SendRequest", self.MotiveBreakUpFlow_SendRequest_Timeout)
  self.MotiveBreakUpFlow:RegisterStep("PlayMotiveBreakUpAnimation", self, self.MotiveBreakUpFlow_PlayMotiveBreakUpAnimation, 0.4)
  self.MotiveBreakUpFlow:RegisterStep("WaitBreakUpResultOpen", self, self.MotiveBreakUpFlow_WaitBreakUpResultOpen, 0.2)
  self.MotiveBreakUpFlow:RegisterStep("WaitBreakUpResultClose", self, self.MotiveBreakUpFlow_WaitBreakUpResultClose)
  self.MotiveBreakUpFlow:RegisterStep("BreakUpResultClose", self, self.MotiveBreakUpFlow_BreakUpResultClose)
  self.MotiveBreakUpFlow:RegisterFinal(training_module, training_module.CommonFlowStep_EnableInput)
end

function s_CSM_CM_Data:MotiveBreakUpFlow_SendRequest(flow, step_name, action_name, MotiveUID)
  if not self.PlayerDetailDataModule then
    _SP.Logger.LogError("s_CSM_CM_Data:MotiveBreakUpFlow_SendRequest: PlayerDetailDataModule is nil")
    flow:OnFlowFinish()
    return
  end
  self.PlayerDetailDataModule:Request_MotiveLevelBreak(MotiveUID)
end

function s_CSM_CM_Data:MotiveBreakUpFlow_OnBreakUpResult(MotiveUID, level_before, level_after, recycle_items)
  if self.MotiveBreakUpFlow ~= nil and self.MotiveBreakUpFlow:IsCurrentStep("SendRequest") then
    self.MotiveBreakUpFlow:AppendCustomArguments(level_before, level_after, recycle_items)
    self.MotiveBreakUpFlow:OnStepFinish("SendRequest")
  elseif nil ~= self.MotiveExtraBreakUpFlow and self.MotiveExtraBreakUpFlow:IsCurrentStep("SendRequest") then
    self.MotiveExtraBreakUpFlow:AppendCustomArguments(level_before, level_after, recycle_items)
    self.MotiveExtraBreakUpFlow:OnStepFinish("SendRequest")
  else
    local controller = self.ParentSubModule.ViewModel:GetWidgetLuaObject("UMG_CharacterMotive_Popup_Upgrade")
    if nil ~= controller and controller.bIsShow then
      controller:OnShowMotiveBreakUp(MotiveUID, level_before, level_after)
    else
      controller = self.ParentSubModule.ViewModel:GetWidgetLuaObject("UMG_CharacterMotive_UpgradeUI")
      if nil ~= controller and controller.bIsShow then
        controller:OnShowMotiveUpgrade()
      end
    end
  end
end

function s_CSM_CM_Data:MotiveBreakUpFlow_SendRequest_Timeout(flow, step_name, action_name, MotiveUID)
  _SP.Logger.LogError("s_CSM_CM_Data:MotiveBreakUpFlow_SendRequest_Timeout: MotiveUID = %s", tostring(MotiveUID))
  flow:OnFlowFinish("ResponseTimeout")
end

function s_CSM_CM_Data:MotiveBreakUpFlow_PlayMotiveBreakUpAnimation(flow, step_name, action_name, MotiveUID, level_before, level_after, recycle_items)
  local controller = self.ParentSubModule.ViewModel:GetWidgetLuaObject("UMG_CharacterMotive_Ascend")
  if nil == controller or not controller.bIsShow then
    flow:OnStepActionFinish(step_name, action_name)
    return
  end
  controller:PlayMotiveBreakUpAnimation(MotiveUID, level_before, level_after)
end

function s_CSM_CM_Data:MotiveBreakUpFlow_WaitBreakUpResultOpen(flow, step_name, action_name, MotiveUID, level_before, level_after, recycle_items)
  local controllerAscend = self.ParentSubModule.ViewModel:GetWidgetLuaObject("UMG_CharacterMotive_Ascend")
  if nil ~= controllerAscend and nil ~= controllerAscend.WidgetBP and controllerAscend.WidgetBP:IsValid() and nil ~= controllerAscend.WidgetBP.Common_Out then
    controllerAscend.WidgetBP:PlayAnimation(controllerAscend.WidgetBP.Common_Out)
  end
  local controller = self.ParentSubModule.ViewModel:GetWidgetLuaObject("UMG_CharacterMotive_Popup_Upgrade")
  if nil == controller then
    flow:OnStepActionFinish(step_name, action_name)
    return
  end
  controller:OnShowMotiveBreakthrough(MotiveUID, level_before, level_after)
end

function s_CSM_CM_Data:MotiveBreakUpFlow_WaitBreakUpResultClose(flow, step_name, action_name, MotiveUID, level_before, level_after, recycle_items)
  local training_module = self:GetTrainingModule()
  if nil == training_module then
    flow:OnFlowFinish("Training module not found")
    return
  end
  training_module:EnableCharacterTrainingUIInput(flow.Name)
end

function s_CSM_CM_Data:MotiveBreakUpFlow_BreakUpResultClose(flow, step_name, action_name, MotiveUID, level_before, level_after, recycle_items)
  local controllerUpgradeUI = self.ParentSubModule.ViewModel:GetWidgetLuaObject("UMG_CharacterMotive_UpgradeUI")
  if nil ~= controllerUpgradeUI then
    controllerUpgradeUI:OnShowMotiveUpgrade()
  end
  local controllerEnhance = self.ParentSubModule.ViewModel:GetWidgetLuaObject("UMG_CharacterMotive_Enhance")
  if nil ~= controllerEnhance and nil ~= controllerEnhance.WidgetBP and controllerEnhance.WidgetBP:IsValid() and nil ~= controllerEnhance.WidgetBP.Common_In then
    controllerEnhance.WidgetBP:PlayAnimation(controllerEnhance.WidgetBP.Common_In)
  end
  self:OnShowObtainItem(recycle_items)
  flow:OnStepActionFinish(step_name, action_name)
end

function s_CSM_CM_Data:BuildMotiveRefineUpFlow()
  local training_module = self:GetOtherSubModule("CharacterTraining")
  if nil == training_module then
    _SP.Logger.LogError("s_CSM_CM_Data:BuildMotiveRefineUpFlow: CharacterTraining module not found !")
    return
  end
  self.MotiveRefineUpFlow = training_module:BuildBusinessFlow("MotiveRefineUpFlow")
  self.MotiveRefineUpFlow:RegisterStep("DisableInput", training_module, training_module.CommonFlowStep_DisableInput)
  self.MotiveRefineUpFlow:RegisterStep("SendRequest", self, self.MotiveRefineUpFlow_SendRequest, 5)
  self.MotiveRefineUpFlow:RegisterStepTimeout("SendRequest", self.MotiveRefineUpFlow_SendRequest_Timeout)
  self.MotiveRefineUpFlow:RegisterStep("PlayMotiveRefineUpAnimation", self, self.MotiveRefineUpFlow_PlayMotiveRefineUpAnimation, 1.2)
  self.MotiveRefineUpFlow:RegisterStep("WaitRefineUpResultOpen", self, self.MotiveRefineUpFlow_WaitRefineUpResultOpen, 0.2)
  self.MotiveRefineUpFlow:RegisterStep("WaitRefineUpResultClose", self, self.MotiveRefineUpFlow_WaitRefineUpResultClose)
  self.MotiveRefineUpFlow:RegisterFinal(training_module, training_module.CommonFlowStep_EnableInput)
end

function s_CSM_CM_Data:MotiveRefineUpFlow_SendRequest(flow, step_name, action_name, target_unique_id, cost_unique_id_list)
  if not self.PlayerDetailDataModule then
    _SP.Logger.LogError("s_CSM_CM_Data:MotiveRefineUpFlow_SendRequest: PlayerDetailDataModule is nil")
    flow:OnFlowFinish()
    return
  end
  self.PlayerDetailDataModule:Request_MotiveRefineUp(target_unique_id, cost_unique_id_list)
end

function s_CSM_CM_Data:MotiveRefineUpFlow_OnRefineUpResult(motive_unique_id, new_refine, old_refine)
  if self.MotiveRefineUpFlow ~= nil and self.MotiveRefineUpFlow:IsCurrentStep("SendRequest") then
    self.MotiveRefineUpFlow:AppendCustomArguments(new_refine, old_refine)
    self.MotiveRefineUpFlow:OnStepFinish("SendRequest")
  end
end

function s_CSM_CM_Data:MotiveRefineUpFlow_SendRequest_Timeout(flow, step_name, action_name, target_unique_id, cost_unique_id_list)
  _SP.Logger.LogError("s_CSM_CM_Data:MotiveRefineUpFlow_SendRequest_Timeout: MotiveUID = %s", tostring(target_unique_id))
  flow:OnFlowFinish("ResponseTimeout")
end

function s_CSM_CM_Data:MotiveRefineUpFlow_PlayMotiveRefineUpAnimation(flow, step_name, action_name, target_unique_id, cost_unique_id_list, new_refine, old_refine)
  self:ClearAutoMotiveRefineItemList()
  if new_refine <= old_refine then
    flow:OnFlowFinish()
    return
  end
  local controller = self.ParentSubModule.ViewModel:GetWidgetLuaObject("UMG_CharacterMotive_EmpathyLink")
  if nil == controller or not controller.bIsShow then
    flow:OnStepActionFinish(step_name, action_name)
    return
  end
  controller:PlayMotiveRefineUpAnimation()
end

function s_CSM_CM_Data:MotiveRefineUpFlow_WaitRefineUpResultOpen(flow, step_name, action_name, target_unique_id, cost_unique_id_list, new_refine, old_refine)
  local controller = self.ParentSubModule.ViewModel:GetWidgetLuaObject("UMG_CharacterMotive_Popup_EmpathyLink")
  if nil == controller then
    flow:OnStepActionFinish(step_name, action_name)
    return
  end
  controller:OnShowMotiveRefineUp(target_unique_id, new_refine, old_refine)
end

function s_CSM_CM_Data:MotiveRefineUpFlow_WaitRefineUpResultClose(flow, step_name, action_name, target_unique_id, cost_unique_id_list, new_refine, old_refine)
  local training_module = self:GetTrainingModule()
  if nil == training_module then
    flow:OnFlowFinish("Training module not found")
    return
  end
  training_module:EnableCharacterTrainingUIInput(flow.Name)
end

function s_CSM_CM_Data:EnterLevelUpFlow(MotiveUID, materialItemList)
  if self.MotiveLevelUpFlow == nil then
    _SP.Logger.LogError("s_CSM_CM_Data:EnterLevelUpFlow: Level up flow not found")
    return
  end
  self.MotiveLevelUpFlow:Execute(MotiveUID, materialItemList)
end

function s_CSM_CM_Data:OnLevelUpResultOpen()
  _SP.Logger.LogWithGFrameNumber("s_CSM_CM_Data:OnLevelUpResultOpen")
  if self.MotiveLevelUpFlow ~= nil and self.MotiveLevelUpFlow:IsCurrentStep("WaitLevelUpResultOpen") then
    self.MotiveLevelUpFlow:OnStepFinish("WaitLevelUpResultOpen")
  end
end

function s_CSM_CM_Data:OnLevelUpResultClose()
  _SP.Logger.LogWithGFrameNumber("s_CSM_CM_Data:OnLevelUpResultClose")
  if self.MotiveLevelUpFlow ~= nil and self.MotiveLevelUpFlow:IsCurrentStep("WaitLevelUpResultClose") then
    self.MotiveLevelUpFlow:OnStepFinish("WaitLevelUpResultClose")
  end
end

function s_CSM_CM_Data:EnterBreakUpFlow(MotiveUID)
  if self.MotiveBreakUpFlow == nil then
    _SP.Logger.LogError("s_CSM_CM_Data:EnterBreakUpFlow: Break up flow not found")
    return
  end
  self.MotiveBreakUpFlow:Execute(MotiveUID)
end

function s_CSM_CM_Data:OnBreakUpResultClose()
  _SP.Logger.LogWithGFrameNumber("s_CSM_CM_Data:OnBreakUpResultClose")
  if self.MotiveBreakUpFlow ~= nil and self.MotiveBreakUpFlow:IsCurrentStep("WaitBreakUpResultClose") then
    self.MotiveBreakUpFlow:OnStepFinish("WaitBreakUpResultClose")
  end
end

function s_CSM_CM_Data:BuildMotiveChangeSkinFlow()
  local training_module = self:GetOtherSubModule("CharacterTraining")
  if nil == training_module then
    _SP.Logger.LogError("s_CSM_CM_Data:BuildMotiveLevelUpFlow: CharacterTraining module not found !")
    return
  end
  self.MotiveChangeSkinFlow = training_module:BuildBusinessFlow("MotiveChangeSkinFlow")
  self.MotiveChangeSkinFlow:RegisterStep("DisableInput", training_module, training_module.CommonFlowStep_DisableInput)
  self.MotiveChangeSkinFlow:RegisterStep("SendRequest", self, self.MotiveChangeSkinFlow_SendRequest, 5)
  self.MotiveChangeSkinFlow:RegisterStepTimeout("SendRequest", self.MotiveChangeSkinFlow_SendRequest_Timeout)
  self.MotiveChangeSkinFlow:RegisterStep("PlayMotiveLevelChangeAnimation", self, self.MotiveChangeSkinFlow_PlayMotiveLevelChangeAnimation, 0.92)
  self.MotiveChangeSkinFlow:RegisterFinal(training_module, training_module.CommonFlowStep_EnableInput)
end

function s_CSM_CM_Data:MotiveChangeSkinFlow_SendRequest(flow, step_name, action_name, Controller, MotiveUID, SkinID)
  if self.PlayerDetailDataModule == nil then
    _SP.Logger.LogError("s_CSM_CM_Data:MotiveChangeSkinFlow_SendRequest: PlayerDetailDataModule is nil")
    flow:OnFlowFinish()
    return
  end
  self.PlayerDetailDataModule:Request_MotiveChangeSkin(MotiveUID, SkinID)
end

function s_CSM_CM_Data:MotiveChangeSkinFlow_OnChangeSkinResult(MotiveUID, SkinID)
  if self.MotiveChangeSkinFlow ~= nil and self.MotiveChangeSkinFlow:IsCurrentStep("SendRequest") then
    self.MotiveChangeSkinFlow:OnStepFinish("SendRequest")
  end
end

function s_CSM_CM_Data:MotiveChangeSkinFlow_SendRequest_Timeout(flow, step_name, action_name, target_unique_id, cost_unique_id_list)
  _SP.Logger.LogError("s_CSM_CM_Data:MotiveChangeSkinFlow_SendRequest_Timeout: MotiveUID = %s", tostring(target_unique_id))
  flow:OnFlowFinish("ResponseTimeout")
end

function s_CSM_CM_Data:MotiveChangeSkinFlow_PlayMotiveLevelChangeAnimation(flow, step_name, action_name, Controller, MotiveUID, SkinID)
  if nil == Controller then
    flow:OnStepActionFinish(step_name, action_name)
  else
    Controller:PlayChangeMotiveCardAnim(MotiveUID)
  end
end

function s_CSM_CM_Data:EnterChangeSkinFlow(Controller, MotiveUID, SkinID)
  if self.MotiveChangeSkinFlow == nil then
    _SP.Logger.LogError("s_CSM_CM_Data:EnterChangeSkinFlow: Change skin flow not found")
    return
  end
  self.MotiveChangeSkinFlow:Execute(Controller, MotiveUID, SkinID)
end

function s_CSM_CM_Data:BuildMotiveExtraBreakUpFlow()
  local training_module = self:GetOtherSubModule("CharacterTraining")
  if nil == training_module then
    _SP.Logger.LogError("s_CSM_CM_Data:BuildMotiveLevelUpFlow: CharacterTraining module not found !")
    return
  end
  self.MotiveExtraBreakUpFlow = training_module:BuildBusinessFlow("MotiveExtraBreakUpFlow")
  self.MotiveExtraBreakUpFlow:RegisterStep("DisableInput", training_module, training_module.CommonFlowStep_DisableInput)
  self.MotiveExtraBreakUpFlow:RegisterStep("SendRequest", self, self.MotiveExtraBreakUpFlow_SendRequest, 5)
  self.MotiveExtraBreakUpFlow:RegisterStepTimeout("SendRequest", self.MotiveExtraBreakUpFlow_SendRequest_Timeout)
  self.MotiveExtraBreakUpFlow:RegisterStep("PlayMotiveExtraBreakUpAnimation", self, self.MotiveExtraBreakUpFlow_PlayMotiveExtraBreakUpAnimation, 4.33)
  self.MotiveExtraBreakUpFlow:RegisterStep("WaitExtraBreakUpResultOpen", self, self.MotiveExtraBreakUpFlow_WaitExtraBreakUpResultOpen, 0.2)
  self.MotiveExtraBreakUpFlow:RegisterStep("WaitExtraBreakUpResultClose", self, self.MotiveExtraBreakUpFlow_WaitExtraBreakUpResultClose)
  self.MotiveExtraBreakUpFlow:RegisterStep("LevelUpResultClose", self, self.MotiveExtraBreakUpFlow_ExtraBreakUpResultClose)
  self.MotiveExtraBreakUpFlow:RegisterFinal(training_module, training_module.CommonFlowStep_EnableInput)
end

function s_CSM_CM_Data:MotiveExtraBreakUpFlow_SendRequest(flow, step_name, action_name, MotiveUID)
  if self.PlayerDetailDataModule == nil then
    _SP.Logger.LogError("s_CSM_CM_Data:MotiveExtraBreakUpFlow_SendRequest: PlayerDetailDataModule is nil")
    flow:OnFlowFinish()
    return
  end
  self.PlayerDetailDataModule:Request_MotiveLevelBreak(MotiveUID)
end

function s_CSM_CM_Data:MotiveExtraBreakUpFlow_SendRequest_Timeout(flow, step_name, action_name, MotiveUID)
  _SP.Logger.LogError("s_CSM_CM_Data:MotiveExtraBreakUpFlow_SendRequest_Timeout: MotiveUID = %s", tostring(MotiveUID))
  flow:OnFlowFinish("ResponseTimeout")
end

function s_CSM_CM_Data:MotiveExtraBreakUpFlow_PlayMotiveExtraBreakUpAnimation(flow, step_name, action_name, MotiveUID)
  local controllerUpgradeUI = self.ParentSubModule.ViewModel:GetWidgetLuaObject("UMG_CharacterMotive_UpgradeUI")
  if nil ~= controllerUpgradeUI then
    controllerUpgradeUI:OnChangeMotiveCard(MotiveUID)
  end
end

function s_CSM_CM_Data:MotiveExtraBreakUpFlow_WaitExtraBreakUpResultOpen(flow, step_name, action_name, MotiveUID, level_before, level_after, recycle_items)
  local controllerAscend = self.ParentSubModule.ViewModel:GetWidgetLuaObject("UMG_CharacterMotive_SpecialTraining")
  if nil ~= controllerAscend and nil ~= controllerAscend.WidgetBP and controllerAscend.WidgetBP:IsValid() and nil ~= controllerAscend.WidgetBP.Common_Out then
    controllerAscend.WidgetBP:PlayAnimation(controllerAscend.WidgetBP.Common_Out)
  end
  local controller = self.ParentSubModule.ViewModel:GetWidgetLuaObject("UMG_CharacterMotive_Popup_SpecialTraining")
  if nil == controller then
    flow:OnStepActionFinish(step_name, action_name)
    return
  end
  controller:OnShowMotiveExtraBreakthrough(MotiveUID)
end

function s_CSM_CM_Data:MotiveExtraBreakUpFlow_WaitExtraBreakUpResultClose(flow, step_name, action_name)
  local training_module = self:GetTrainingModule()
  if nil == training_module then
    flow:OnFlowFinish("Training module not found")
    return
  end
  training_module:EnableCharacterTrainingUIInput(flow.Name)
end

function s_CSM_CM_Data:MotiveExtraBreakUpFlow_ExtraBreakUpResultClose(flow, step_name, action_name, MotiveUID, level_before, level_after, recycle_items)
  local controllerUpgradeUI = self.ParentSubModule.ViewModel:GetWidgetLuaObject("UMG_CharacterMotive_UpgradeUI")
  if nil ~= controllerUpgradeUI then
    controllerUpgradeUI:OnShowMotiveUpgrade()
  end
  local controllerEnhance = self.ParentSubModule.ViewModel:GetWidgetLuaObject("UMG_CharacterMotive_Enhance")
  if nil ~= controllerEnhance and nil ~= controllerEnhance.WidgetBP and controllerEnhance.WidgetBP:IsValid() and nil ~= controllerEnhance.WidgetBP.Common_In then
    controllerEnhance.WidgetBP:PlayAnimation(controllerEnhance.WidgetBP.Common_In)
  end
  self:OnShowObtainItem(recycle_items)
  flow:OnStepActionFinish(step_name, action_name)
end

function s_CSM_CM_Data:EnterExtraBreakUpFlow(MotiveUID, SkinID)
  if self.MotiveExtraBreakUpFlow == nil then
    _SP.Logger.LogError("s_CSM_CM_Data:EnterExtraBreakUpFlow: Extra break up flow not found")
    return
  end
  self.MotiveExtraBreakUpFlow:Execute(MotiveUID)
end

function s_CSM_CM_Data:OnExtraBreakUpResultClose()
  _SP.Logger.LogWithGFrameNumber("s_CSM_CM_Data:OnExtraBreakUpResultClose")
  if self.MotiveExtraBreakUpFlow ~= nil and self.MotiveExtraBreakUpFlow:IsCurrentStep("WaitExtraBreakUpResultClose") then
    self.MotiveExtraBreakUpFlow:OnStepFinish("WaitExtraBreakUpResultClose")
  end
end

function s_CSM_CM_Data:RegisterShowFilterMotiveDelegate(lua_object, callback, ...)
  return self.OnShowFilterEvent:Register(lua_object, callback, ...)
end

function s_CSM_CM_Data:UnRegisterShowFilterMotiveDelegate(bindID)
  return self.OnShowFilterEvent:UnRegister(bindID)
end

function s_CSM_CM_Data:RegisterMotiveLvVisChangedDelegate(lua_object, callback, ...)
  return self.OnMotiveLvVisChangedEvent:Register(lua_object, callback, ...)
end

function s_CSM_CM_Data:UnRegisterMotiveLvVisChangedDelegate(bindID)
  return self.OnMotiveLvVisChangedEvent:UnRegister(bindID)
end

function s_CSM_CM_Data:RegisterMotiveLvListChangedDelegate(lua_object, callback, ...)
  return self.MotiveLvUpListChanged:Register(lua_object, callback, ...)
end

function s_CSM_CM_Data:UnRegisterMotiveLvListChangedDelegate(bindID)
  return self.MotiveLvUpListChanged:UnRegister(bindID)
end

function s_CSM_CM_Data:RegisterFilterRareChangedDelegate(lua_object, callback, ...)
  return self.FilterRareChanged:Register(lua_object, callback, ...)
end

function s_CSM_CM_Data:UnRegisterFilterRareChangedDelegate(bindID)
  return self.FilterRareChanged:UnRegister(bindID)
end

function s_CSM_CM_Data:OnGetIdentityData(IdentityID)
  if not IdentityID or 0 == IdentityID then
    _SP.Logger.LogError("s_CSM_CM_Data:OnGetIdentityData(): IdentityID is nil")
    return
  end
  return self.IdentityTable[IdentityID]
end

function s_CSM_CM_Data:OnSetSortData()
  if not self.ItemFilterTable or not self.ItemSortRuleTable then
    _SP.Logger.LogError("s_CSM_CM_Data:OnSetSortData(): ItemFilterTable or ItemSortRuleTable is nil")
    return
  end
  local motiveSort = {}
  for _, v in pairs(self.ItemFilterTable) do
    if v.FilterType == _SP.DataManager.DataEnumTypeConfig.FilterType.Motivation then
      _SP.CopyTable(v.SortRule, motiveSort)
    end
  end
  self.sortData = {}
  for _, v in pairs(motiveSort) do
    self.sortData[v] = self.ItemSortRuleTable[v]
  end
  local len = _SP.SPUtil.CountTableNum(self.sortData)
  if len <= 0 then
    _SP.Logger.LogWarn("s_CSM_CM_Data:OnSetSortData(): Sort data table is empty")
    return
  end
  for _, v in pairs(self.sortData) do
    self.sortIDList[#self.sortIDList + 1] = v.ID
  end
end

function s_CSM_CM_Data:OnGetSortData()
  return self.sortData, self.sortIDList
end

function s_CSM_CM_Data:SetFilterRareIndex(FilterRareIndex)
  if self.FilterRareIndex == FilterRareIndex then
    return
  end
  self.FilterRareIndex = FilterRareIndex
  self.FilterRareChanged:Broadcast(FilterRareIndex)
end

function s_CSM_CM_Data:GetFilterRareIndex()
  return self.FilterRareIndex
end

function s_CSM_CM_Data:OnSetCurMotiveID(motiveID)
  self.CurMotiveID = motiveID
end

function s_CSM_CM_Data:OnGetCurMotiveID()
  return self.CurMotiveID
end

function s_CSM_CM_Data:GetMotiveLvCostList()
  return self.MaterialMotiveLvCostList
end

function s_CSM_CM_Data:SetChooseMotiveLVItemList(itemList)
  self.MaterialMotiveLvCostList = itemList
  self.MotiveLvUpListChanged:Broadcast(itemList)
end

function s_CSM_CM_Data:OnShowMotiveLvUptList(isShow)
  self.OnMotiveLvVisChangedEvent:Broadcast(isShow)
end

function s_CSM_CM_Data:SetAutoMotiveLVItemList(itemList)
  self.MaterialMotiveLvCostList = itemList
end

function s_CSM_CM_Data:ClearAutoMotiveLVItemList()
  _SP.SPUtil.ResetTable(self.MaterialMotiveLvCostList)
end

function s_CSM_CM_Data:EnterRefineUpFlow(target_unique_id, cost_unique_id_list)
  if self.MotiveRefineUpFlow == nil then
    _SP.Logger.LogError("s_CSM_CM_Data:EnterRefineUpFlow: Level up flow not found")
    return
  end
  self.MotiveRefineUpFlow:Execute(target_unique_id, cost_unique_id_list)
end

function s_CSM_CM_Data:OnRefineUpResultOpen()
  _SP.Logger.LogWithGFrameNumber("s_CSM_CM_Data:OnRefineUpResultOpen")
  if self.MotiveRefineUpFlow ~= nil and self.MotiveRefineUpFlow:IsCurrentStep("WaitRefineUpResultOpen") then
    self.MotiveRefineUpFlow:OnStepFinish("WaitRefineUpResultOpen")
  end
end

function s_CSM_CM_Data:OnRefineUpResultClose()
  _SP.Logger.LogWithGFrameNumber("s_CSM_CM_Data:OnRefineUpResultClose")
  if self.MotiveRefineUpFlow ~= nil and self.MotiveRefineUpFlow:IsCurrentStep("WaitRefineUpResultClose") then
    self.MotiveRefineUpFlow:OnStepFinish("WaitRefineUpResultClose")
  end
end

function s_CSM_CM_Data:GetMotiveRefineCostList()
  return self.MaterialMotiveRefineCostList
end

function s_CSM_CM_Data:SetAutoMotiveRefineItemList(itemList)
  self.MaterialMotiveRefineCostList = itemList
end

function s_CSM_CM_Data:GetMotiveRefineCostList()
  return self.MaterialMotiveRefineCostList
end

function s_CSM_CM_Data:SetChooseMotiveRefineItemList(itemList)
  self.MaterialMotiveRefineCostList = itemList
  self.MotiveRefineListChanged:Broadcast(itemList)
end

function s_CSM_CM_Data:ClearAutoMotiveRefineItemList()
  _SP.SPUtil.ResetTable(self.MaterialMotiveRefineCostList)
end

function s_CSM_CM_Data:IsMotiveCanLevelUp(motive_uid, print_warn)
  return self.PlayerDetailDataModule ~= nil and self.PlayerDetailDataModule:IsMotiveCanLevelUp(motive_uid, print_warn) or false
end

function s_CSM_CM_Data:IsMotiveCanBreak(motive_uid, print_warn)
  return self.PlayerDetailDataModule ~= nil and self.PlayerDetailDataModule:IsMotiveCanBreak(motive_uid, print_warn) or false
end

function s_CSM_CM_Data:IsMotiveCanExtraBreak(motive_uid, print_warn)
  return self.PlayerDetailDataModule ~= nil and self.PlayerDetailDataModule:IsMotiveCanExtraBreak(motive_uid, print_warn) or false
end

function s_CSM_CM_Data:GetMotiveCultivationStage(motive_uid)
  return self.PlayerDetailDataModule ~= nil and self.PlayerDetailDataModule:GetMotiveCultivationStage(motive_uid) or "Complete"
end

function s_CSM_CM_Data:OnShowMotiveRefineList(isShow)
  self.MotiveRefineListVisChangedEvent:Broadcast(isShow)
end

function s_CSM_CM_Data:RegisterMotiveRefineListVisChangedDelegate(lua_object, callback, ...)
  return self.MotiveRefineListVisChangedEvent:Register(lua_object, callback, ...)
end

function s_CSM_CM_Data:UnRegisterMotiveRefineListVisChangedDelegate(bindID)
  return self.MotiveRefineListVisChangedEvent:UnRegister(bindID)
end

function s_CSM_CM_Data:RegisterMotiveRefineListChangedDelegate(lua_object, callback, ...)
  return self.MotiveRefineListChanged:Register(lua_object, callback, ...)
end

function s_CSM_CM_Data:UnRegisterMotiveRefineListChangedDelegate(bindID)
  return self.MotiveRefineListChanged:UnRegister(bindID)
end

function s_CSM_CM_Data:OnSetAllMotiveList()
  self.allMotiveList = {}
  local allMotiveList = {}
  allMotiveList = self.PlayerDetailDataModule:GetAllMotiveDataList() or {}
  if not allMotiveList or #allMotiveList <= 0 then
    return
  end
  for _, motiveData in pairs(allMotiveList) do
    self.allMotiveList[#self.allMotiveList + 1] = motiveData
  end
end

function s_CSM_CM_Data:OnGetAllMotiveList()
  return self.allMotiveList
end

function s_CSM_CM_Data:OnGetAllMotiveLvCostList()
  local unlocked_motive_list = {}
  local locked_motive_list = {}
  for _, motive_data in pairs(self.allMotiveList) do
    if not motive_data:IsSouvenir() and motive_data.UniqueID ~= self.curMotiveUID and (not motive_data.OwnerInstID or 0 == motive_data.OwnerInstID) then
      local target_list = 0 == motive_data.LockState and unlocked_motive_list or locked_motive_list
      target_list[#target_list + 1] = motive_data
    end
  end
  local motive_lv_cost_list = {}
  for _, motive in ipairs(unlocked_motive_list) do
    motive_lv_cost_list[#motive_lv_cost_list + 1] = motive
  end
  for _, motive in ipairs(locked_motive_list) do
    motive_lv_cost_list[#motive_lv_cost_list + 1] = motive
  end
  return motive_lv_cost_list
end

function s_CSM_CM_Data:OnCanAddMotiveLvCostItem()
  if not self.MaterialMotiveLvCostList or #self.MaterialMotiveLvCostList <= 0 then
    return true
  end
  local costList = {}
  for i, v in ipairs(self.MaterialMotiveLvCostList) do
    costList[i] = {}
    if v.UniqueID then
      costList[i].motive_unique_id = v.UniqueID
      costList[i].count = 1
    else
      costList[i].item_id = v.ItemID
      costList[i].count = v.count
    end
  end
  local allExp, costCoin, toLevel, toExp = self.PlayerDetailDataModule:GetMotiveDestLevelByExpItem(self.curMotiveUID, costList)
  local motiveMaxLevel = self.PlayerDetailDataModule:GetMotiveCurrentMaxLevel(self.curMotiveUID)
  if toLevel >= motiveMaxLevel then
    return false
  end
  return true
end

function s_CSM_CM_Data:OnSetMotiveSkinList()
  local MotiveSkinTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_MotiveSkinTable)
  for _, v in pairs(MotiveSkinTable) do
    self.motiveSkinList[v.MotiveID] = v
  end
end

function s_CSM_CM_Data:OnGetMotiveSkinID(MotiveTID)
  if not MotiveTID then
    _SP.Logger.LogError("s_CSM_CM_Data:OnGetMotiveSkinID(): MotiveTID is nil")
    return 0
  end
  return self.motiveSkinList[MotiveTID] and self.motiveSkinList[MotiveTID].ID or nil
end

function s_CSM_CM_Data:GetMotiveSkinData(MotiveTID)
  if not MotiveTID then
    _SP.Logger.LogError("s_CSM_CM_Data:OnGetMotiveSkinID(): MotiveTID is nil")
    return 0
  end
  return self.motiveSkinList[MotiveTID] and self.motiveSkinList[MotiveTID] or nil
end

function s_CSM_CM_Data:OnShowFilter()
  self.OnShowFilterEvent:Broadcast()
end

function s_CSM_CM_Data:OnGetAllMotiveRefineCostList()
  local curMotiveData = self.PlayerDetailDataModule:GetMotiveData(self.curMotiveUID)
  local costList = {}
  for _, motive_data in pairs(self.allMotiveList) do
    if not motive_data:IsSouvenir() and motive_data.ItemID == curMotiveData.ItemID and motive_data.UniqueID ~= self.curMotiveUID and (not motive_data.OwnerInstID or 0 == motive_data.OwnerInstID) then
      costList[#costList + 1] = motive_data
    end
  end
  return costList
end

function s_CSM_CM_Data:OnCanAddMotiveRefineCostItem()
  if not self.MaterialMotiveRefineCostList or #self.MaterialMotiveRefineCostList <= 0 then
    return true
  end
  local motiveRefine = self.PlayerDetailDataModule:GetMotiveRefine(self.curMotiveUID)
  local motiveMaxRefin = self.PlayerDetailDataModule:GetMotiveMaxRefine(self.curMotiveUID)
  local materialCount = #self.MaterialMotiveRefineCostList
  if motiveMaxRefin <= motiveRefine + materialCount then
    return false
  else
    return true
  end
end

function s_CSM_CM_Data:OnSetCurMotiveUID(motiveUID)
  if not motiveUID or 0 == motiveUID then
    _SP.Logger.LogError("s_CSM_CM_Data:OnSetCurMotiveUID(): motiveUID is nil or zero")
    return
  end
  self.curMotiveUID = motiveUID
end

function s_CSM_CM_Data:OnGetCurMotiveUID()
  return self.curMotiveUID
end

function s_CSM_CM_Data:CreateLongPressBtns(controller)
  local btn = self.LongPressBtnClass.New(controller)
  self.longPressBtns[btn] = true
  return btn
end

function s_CSM_CM_Data:DestroyLongPressBtns(btn)
  self.longPressBtns[btn] = nil
end

return s_CSM_CM_Data
