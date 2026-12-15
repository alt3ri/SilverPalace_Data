local s_CSM_CI_Data = _SP.MakeClass("Module/CommonSubModule/SubModule_CharacterTraining/ModuleBase/CharacterTrainingSystemBase")

function s_CSM_CI_Data:OnConstruct()
end

function s_CSM_CI_Data:OnInitialize()
  self:BuildCharacterLevelUpFlow()
  self:BuildCharacterBreakUpFlow()
  self.LongPressBtnClass = _SP.MakeClass("Module/CommonSubModule/SubModule_CharacterTraining/View/v_CharacterTraining_LongPressBtn")
  self.CharacterClientTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CharacterClientTable)
  self.IdentityTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_IdentityTable)
  self.ElementTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_CharacterElementTable)
  self.PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  self.BindCharacterLevelUp = self.PlayerDetailDataModule:RegisterOnCharacterLevelUp(self, self.CharacterLevelUpFlow_OnLevelUpResult)
  self.BindCharacterBreakUp = self.PlayerDetailDataModule:RegisterOnCharacterBreakUp(self, self.CharacterBreakUpFlow_OnBreakUpResult)
  self.bPreviewMaxLevel = false
  self.longPressBtns = {}
end

function s_CSM_CI_Data:OnUnInitialize()
  if self.CharacterLevelUpFlow then
    self.CharacterLevelUpFlow:OnFlowFinish("s_CSM_CI_Data:OnUnInitialize")
    self.CharacterLevelUpFlow = nil
  end
  if self.CharacterBreakUpFlow then
    self.CharacterBreakUpFlow:OnFlowFinish("s_CSM_CI_Data:OnUnInitialize")
    self.CharacterBreakUpFlow = nil
  end
  if self.BindCharacterLevelUp then
    self.PlayerDetailDataModule:UnRegisterOnCharacterLevelUp(self.BindCharacterLevelUp)
    self.BindCharacterLevelUp = nil
  end
  if self.BindCharacterBreakUp then
    self.PlayerDetailDataModule:UnRegisterOnCharacterBreakUp(self.BindCharacterBreakUp)
    self.BindCharacterBreakUp = nil
  end
  self.bPreviewMaxLevel = false
end

function s_CSM_CI_Data:BuildCharacterLevelUpFlow()
  local training_module = self:GetOtherSubModule("CharacterTraining")
  if nil == training_module then
    _SP.Logger.LogError("s_CSM_CI_Data:_BuildTalentLevelUpFlow: CharacterTraining module not found !")
    return
  end
  self.CharacterLevelUpFlow = training_module:BuildBusinessFlow("CharacterLevelUpFlow")
  self.CharacterLevelUpFlow:RegisterStep("DisableInput", training_module, training_module.CommonFlowStep_DisableInput)
  self.CharacterLevelUpFlow:RegisterStep("SendRequest", self, self.CharacterLevelUpFlow_SendRequest, 10)
  self.CharacterLevelUpFlow:RegisterStepTimeout("SendRequest", self.CharacterLevelUpFlow_SendRequest_Timeout)
  self.CharacterLevelUpFlow:RegisterStep("PlayCharacterLevelChangeAnimation", self, self.CharacterLevelUpFlow_PlayCharacterLevelChangeAnimation, 1.1)
  self.CharacterLevelUpFlow:RegisterStep("WaitLevelUpResultOpen", self, self.CharacterLevelUpFlow_WaitLevelUpResultOpen, 0.33)
  self.CharacterLevelUpFlow:RegisterStep("LevelUpResultClose", self, self.CharacterLevelUpFlow_LevelUpResultClose)
  self.CharacterLevelUpFlow:RegisterFinal(training_module, training_module.CommonFlowStep_EnableInput)
end

function s_CSM_CI_Data:CharacterLevelUpFlow_SendRequest(flow, step_name, action_name, inst_id, materialItemList)
  if not self.PlayerDetailDataModule then
    _SP.Logger.LogError("s_CSM_CI_Data:CharacterLevelUpFlow_SendRequest: PlayerDetailDataModule is nil")
    flow:OnFlowFinish()
    return
  end
  self.PlayerDetailDataModule:Request_CharacterLevelUp(inst_id, materialItemList)
end

function s_CSM_CI_Data:CharacterLevelUpFlow_OnLevelUpResult(inst_id, level_before, level_after, recycle_items)
  if self.CharacterLevelUpFlow ~= nil and self.CharacterLevelUpFlow:IsCurrentStep("SendRequest") then
    self.CharacterLevelUpFlow:AppendCustomArguments(level_before, level_after, recycle_items)
    self.CharacterLevelUpFlow:OnStepFinish("SendRequest")
  else
    local controller = self.ParentSubModule.ViewModel:GetWidgetLuaObject("UMG_CharacterIdentity_Popup_Upgrade")
    if nil ~= controller and controller.bIsShow then
      controller:OnShowCharacterLevelUp(inst_id, level_before, level_after)
    else
      controller = self.ParentSubModule.ViewModel:GetWidgetLuaObject("UMG_CharacterIdentity_UpgradeUI")
      if nil ~= controller and controller.bIsShow then
        controller:OnShowLevelOrBreak()
      end
    end
  end
end

function s_CSM_CI_Data:CharacterLevelUpFlow_SendRequest_Timeout(flow, step_name, action_name, inst_id)
  _SP.Logger.LogError("s_CSM_CI_Data:CharacterLevelUpFlow_SendRequest_Timeout: inst_id = %s", tostring(inst_id))
  flow:OnFlowFinish("ResponseTimeout")
end

function s_CSM_CI_Data:CharacterLevelUpFlow_PlayCharacterLevelChangeAnimation(flow, step_name, action_name, inst_id, _, level_before, level_after, recycle_items)
  local controller = self.ParentSubModule.ViewModel:GetWidgetLuaObject("UMG_CharacterIdentity_Enhance")
  if nil == controller or not controller.bIsShow then
    flow:OnStepActionFinish(step_name, action_name)
    return
  end
  if level_before == level_after then
    controller:PlayCharacterLevelNotChangeAnimation(flow, step_name, action_name)
    return
  end
  controller:PlayCharacterLevelChangeAnimation(flow, step_name, action_name)
end

function s_CSM_CI_Data:CharacterLevelUpFlow_WaitLevelUpResultOpen(flow, step_name, action_name, inst_id, _, level_before, level_after, recycle_items)
  if level_before == level_after then
    flow:OnFlowFinish("CharacterLevelNotChange")
    return
  end
  local need_break = self.PlayerDetailDataModule ~= nil and self.PlayerDetailDataModule:IsCharacterNeedBreak(inst_id)
  if need_break then
    local controllerEnhance = self.ParentSubModule.ViewModel:GetWidgetLuaObject("UMG_CharacterIdentity_Enhance")
    if nil ~= controllerEnhance and nil ~= controllerEnhance.WidgetBP and controllerEnhance.WidgetBP:IsValid() and nil ~= controllerEnhance.WidgetBP.Common_Out then
      controllerEnhance.WidgetBP:PlayAnimation(controllerEnhance.WidgetBP.Common_Out)
    end
  end
end

function s_CSM_CI_Data:CharacterLevelUpFlow_WaitLevelUpResultClose(flow, step_name, action_name, inst_id, _, level_before, level_after, recycle_items)
  local training_module = self:GetTrainingModule()
  if nil == training_module then
    flow:OnFlowFinish("Training module not found")
    return
  end
  training_module:EnableCharacterTrainingUIInput(flow.Name)
end

function s_CSM_CI_Data:CharacterLevelUpFlow_LevelUpResultClose(flow, step_name, action_name, inst_id, _, level_before, level_after, recycle_items)
  local need_break = self.PlayerDetailDataModule ~= nil and self.PlayerDetailDataModule:IsCharacterNeedBreak(inst_id)
  if need_break then
    local controllerUpgradeUI = self.ParentSubModule.ViewModel:GetWidgetLuaObject("UMG_CharacterIdentity_UpgradeUI")
    if nil ~= controllerUpgradeUI then
      controllerUpgradeUI:OnShowLevelOrBreak()
    end
    local controllerAscend = self.ParentSubModule.ViewModel:GetWidgetLuaObject("UMG_CharacterIdentity_Ascend")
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

function s_CSM_CI_Data:OnShowObtainItem(recycle_items)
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

function s_CSM_CI_Data:BuildCharacterBreakUpFlow()
  local training_module = self:GetOtherSubModule("CharacterTraining")
  if nil == training_module then
    _SP.Logger.LogError("s_CSM_CI_Data:_BuildTalentBreakUpFlow: CharacterTraining module not found !")
    return
  end
  self.CharacterBreakUpFlow = training_module:BuildBusinessFlow("CharacterBreakUpFlow")
  self.CharacterBreakUpFlow:RegisterStep("DisableInput", training_module, training_module.CommonFlowStep_DisableInput)
  self.CharacterBreakUpFlow:RegisterStep("SendRequest", self, self.CharacterBreakUpFlow_SendRequest, 10)
  self.CharacterBreakUpFlow:RegisterStepTimeout("SendRequest", self.CharacterBreakUpFlow_SendRequest_Timeout)
  self.CharacterBreakUpFlow:RegisterStep("PlayCharacterBreakUpAnimation", self, self.CharacterBreakUpFlow_PlayCharacterBreakUpAnimation, 0.4)
  self.CharacterBreakUpFlow:RegisterStep("WaitBreakUpResultOpen", self, self.CharacterBreakUpFlow_WaitBreakUpResultOpen, 0.2)
  self.CharacterBreakUpFlow:RegisterStep("WaitBreakUpResultClose", self, self.CharacterBreakUpFlow_WaitBreakUpResultClose)
  self.CharacterBreakUpFlow:RegisterStep("BreakUpResultClose", self, self.CharacterBreakUpFlow_BreakUpResultClose)
  self.CharacterBreakUpFlow:RegisterFinal(training_module, training_module.CommonFlowStep_EnableInput)
end

function s_CSM_CI_Data:CharacterBreakUpFlow_SendRequest(flow, step_name, action_name, inst_id, materialItemList)
  if not self.PlayerDetailDataModule then
    _SP.Logger.LogError("s_CSM_CI_Data:CharacterBreakUpFlow_SendRequest: PlayerDetailDataModule is nil")
    flow:OnFlowFinish()
    return
  end
  self.PlayerDetailDataModule:Request_CharacterBreakUp(inst_id, materialItemList)
end

function s_CSM_CI_Data:CharacterBreakUpFlow_OnBreakUpResult(inst_id, level_before, level_after, recycle_items)
  if self.CharacterBreakUpFlow ~= nil and self.CharacterBreakUpFlow:IsCurrentStep("SendRequest") then
    self.CharacterBreakUpFlow:AppendCustomArguments(level_before, level_after, recycle_items)
    self.CharacterBreakUpFlow:OnStepFinish("SendRequest")
  else
    local controller = self.ParentSubModule.ViewModel:GetWidgetLuaObject("UMG_CharacterIdentity_Popup_Upgrade")
    if nil ~= controller and controller.bIsShow then
      controller:OnShowCharacterBreakUp(inst_id, level_before, level_after)
    else
      controller = self.ParentSubModule.ViewModel:GetWidgetLuaObject("UMG_CharacterIdentity_UpgradeUI")
      if nil ~= controller and controller.bIsShow then
        controller:OnShowLevelOrBreak()
      end
    end
  end
end

function s_CSM_CI_Data:CharacterBreakUpFlow_SendRequest_Timeout(flow, step_name, action_name, inst_id)
  _SP.Logger.LogError("s_CSM_CI_Data:CharacterBreakUpFlow_SendRequest_Timeout: inst_id = %s", tostring(inst_id))
  flow:OnFlowFinish("ResponseTimeout")
end

function s_CSM_CI_Data:CharacterBreakUpFlow_PlayCharacterBreakUpAnimation(flow, step_name, action_name, inst_id, level_before, level_after, recycle_items)
  if level_before == level_after then
    flow:OnStepActionFinish(step_name, action_name)
    return
  end
  if self.PlayerDetailDataModule ~= nil then
    local audio_id = self.PlayerDetailDataModule:GetCharacterBreakAudioID(inst_id)
    if nil ~= audio_id then
      _SP.AudioUtil.PlayAudioAt2DSync(audio_id)
    end
  end
  local controller = self.ParentSubModule.ViewModel:GetWidgetLuaObject("UMG_CharacterIdentity_Ascend")
  if nil == controller or not controller.bIsShow then
    flow:OnStepActionFinish(step_name, action_name)
    return
  end
  controller:PlayCharacterBreakUpAnimation()
end

function s_CSM_CI_Data:CharacterBreakUpFlow_WaitBreakUpResultOpen(flow, step_name, action_name, inst_id, level_before, level_after, recycle_items)
  local controllerAscend = self.ParentSubModule.ViewModel:GetWidgetLuaObject("UMG_CharacterIdentity_Ascend")
  if nil ~= controllerAscend and nil ~= controllerAscend.WidgetBP and controllerAscend.WidgetBP:IsValid() and nil ~= controllerAscend.WidgetBP.Common_Out then
    controllerAscend.WidgetBP:PlayAnimation(controllerAscend.WidgetBP.Common_Out)
  end
  local controller = self.ParentSubModule.ViewModel:GetWidgetLuaObject("UMG_CharacterIdentity_Popup_Upgrade")
  if nil == controller then
    flow:OnStepActionFinish(step_name, action_name)
    return
  end
  controller:OnShowCharacterBreakUp(inst_id, level_before, level_after)
end

function s_CSM_CI_Data:CharacterBreakUpFlow_WaitBreakUpResultClose(flow, step_name, action_name, inst_id, level_before, level_after, recycle_items)
  local training_module = self:GetTrainingModule()
  if nil == training_module then
    flow:OnFlowFinish("Training module not found")
    return
  end
  training_module:EnableCharacterTrainingUIInput(flow.Name)
end

function s_CSM_CI_Data:CharacterBreakUpFlow_BreakUpResultClose(flow, step_name, action_name, inst_id, level_before, level_after, recycle_items)
  local controllerUpgradeUI = self.ParentSubModule.ViewModel:GetWidgetLuaObject("UMG_CharacterIdentity_UpgradeUI")
  if nil ~= controllerUpgradeUI then
    controllerUpgradeUI:OnShowLevelOrBreak()
  end
  local controllerEnhance = self.ParentSubModule.ViewModel:GetWidgetLuaObject("UMG_CharacterIdentity_Enhance")
  if nil ~= controllerEnhance and nil ~= controllerEnhance.WidgetBP and controllerEnhance.WidgetBP:IsValid() and nil ~= controllerEnhance.WidgetBP.Common_In then
    controllerEnhance.WidgetBP:PlayAnimation(controllerEnhance.WidgetBP.Common_In)
  end
  self:OnShowObtainItem(recycle_items)
  flow:OnStepActionFinish(step_name, action_name)
end

function s_CSM_CI_Data:OnGetCharacterNameWithJop(CharacterID)
  if not CharacterID or 0 == CharacterID then
    _SP.Logger.LogError("s_CSM_CS_CharacterUIData:OnGetCharacterNameWithJop(): CharacterID is nil")
    return
  end
  local t = self.CharacterClientTable
  if not t then
    _SP.Logger.LogError("s_CSM_CS_CharacterUIData:OnGetCharacterNameWithJop(): C_CharacterClientTable is nil")
    return
  end
  return t[CharacterID].NameWithJob
end

function s_CSM_CI_Data:OnGetIdentityData(IdentityID)
  if not IdentityID or 0 == IdentityID then
    _SP.Logger.LogError("s_CSM_CI_Data:OnGetIdentityData(): IdentityID is nil")
    return
  end
  return self.IdentityTable[IdentityID]
end

function s_CSM_CI_Data:OnGetElementData(ElementID)
  if not ElementID or 0 == ElementID then
    _SP.Logger.LogError("s_CSM_CI_Data:OnGetElementData(): ElementID is nil")
    return
  end
  return self.ElementTable[ElementID]
end

function s_CSM_CI_Data:OnCoreTick(delta_time)
  if self.CharacterLevelUpFlow ~= nil then
    self.CharacterLevelUpFlow:Tick(delta_time)
  end
  if nil ~= self.CharacterBreakUpFlow then
    self.CharacterBreakUpFlow:Tick(delta_time)
  end
  for btn, _ in pairs(self.longPressBtns) do
    btn:OnTick(delta_time)
  end
end

function s_CSM_CI_Data:EnterLevelUpFlow(inst_id, materialItemList)
  if self.CharacterLevelUpFlow == nil then
    _SP.Logger.LogError("s_CSM_CI_Data:EnterLevelUpFlow: Level up flow not found")
    return
  end
  self.CharacterLevelUpFlow:Execute(inst_id, materialItemList)
end

function s_CSM_CI_Data:OnLevelUpResultOpen()
  _SP.Logger.LogWithGFrameNumber("s_CSM_CI_Data:OnLevelUpResultOpen")
  if self.CharacterLevelUpFlow ~= nil and self.CharacterLevelUpFlow:IsCurrentStep("WaitLevelUpResultOpen") then
    self.CharacterLevelUpFlow:OnStepFinish("WaitLevelUpResultOpen")
  end
end

function s_CSM_CI_Data:OnLevelUpResultClose()
  _SP.Logger.LogWithGFrameNumber("s_CSM_CI_Data:OnLevelUpResultClose")
  if self.CharacterLevelUpFlow ~= nil and self.CharacterLevelUpFlow:IsCurrentStep("WaitLevelUpResultClose") then
    self.CharacterLevelUpFlow:OnStepFinish("WaitLevelUpResultClose")
  end
end

function s_CSM_CI_Data:EnterBreakUpFlow(inst_id, materialItemList)
  if self.CharacterBreakUpFlow == nil then
    _SP.Logger.LogError("s_CSM_CI_Data:EnterBreakUpFlow: Level up flow not found")
    return
  end
  self.CharacterBreakUpFlow:Execute(inst_id, materialItemList)
end

function s_CSM_CI_Data:OnBreakUpResultOpen()
  _SP.Logger.LogWithGFrameNumber("s_CSM_CI_Data:OnBreakUpResultOpen")
  if self.CharacterBreakUpFlow ~= nil and self.CharacterBreakUpFlow:IsCurrentStep("WaitBreakUpResultOpen") then
    self.CharacterBreakUpFlow:OnStepFinish("WaitBreakUpResultOpen")
  end
end

function s_CSM_CI_Data:OnBreakUpResultClose()
  _SP.Logger.LogWithGFrameNumber("s_CSM_CI_Data:OnBreakUpResultClose")
  if self.CharacterBreakUpFlow ~= nil and self.CharacterBreakUpFlow:IsCurrentStep("WaitBreakUpResultClose") then
    self.CharacterBreakUpFlow:OnStepFinish("WaitBreakUpResultClose")
  end
end

function s_CSM_CI_Data:GetIsPreviewMaxLevel()
  local training_module = self:GetTrainingModule()
  return nil ~= training_module and training_module:IsPreviewMaxLevel() or false
end

function s_CSM_CI_Data:SetIsPreviewMaxLevel(bPreviewMaxLevel)
  local training_module = self:GetTrainingModule()
  if nil ~= training_module and training_module:SwitchPreviewMaxLevel(bPreviewMaxLevel) then
    training_module:ReportCharacterTraining("Click", "Character_Init_Full_Level", "Character_Init_Full_Level")
  end
end

function s_CSM_CI_Data:CreateLongPressBtns(controller)
  local btn = self.LongPressBtnClass.New(controller)
  self.longPressBtns[btn] = true
  return btn
end

function s_CSM_CI_Data:DestroyLongPressBtns(btn)
  self.longPressBtns[btn] = nil
end

return s_CSM_CI_Data
