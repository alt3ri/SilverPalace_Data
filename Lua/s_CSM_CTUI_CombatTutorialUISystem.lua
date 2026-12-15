local s_CSM_CTUI_CombatTutorialUISystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_CTUI_CombatTutorialUISystem:OnConstruct(waitingList)
  self.bCombatTutorialActive = false
end

function s_CSM_CTUI_CombatTutorialUISystem:OnInitialize(waitingList)
  self.CombatTutorialSubModule = nil
  self.DungeonModule = self:GetOtherSubModule("DungeonModule")
  if self.DungeonModule then
    if not self.EnterAlreadyHandle then
      self.EnterAlreadyHandle = self.DungeonModule:RegisterCharacterTrialEnterAlready(self, self.OnEnterAlready)
    end
    if not self.BattleStartHandle then
      self.BattleStartHandle = self.DungeonModule:RegisterCharacterTrialBattleStart(self, self.OnBattleStart)
    end
    if not self.BattleEndHandle then
      self.BattleEndHandle = self.DungeonModule:RegisterCharacterTrialBattleEnd(self, self.OnBattleEnd)
    end
  end
  self.CombatTutorialController = self.ViewModel:GetWidgetLuaObject("UMG_CharBattleTutorial_Specialty")
  self.CharacterTutorialTaskDetail = self.ViewModel:GetWidgetLuaObject("CharacterTutorialTaskDetail")
  self.CharacterTutorialToastTutorial = self.ViewModel:GetWidgetLuaObject("CharacterTutorialToastTutorial")
  self.QuestExtraDescText = -1
  self.QuestDescText = -1
  self.QuestHeadlineText = -1
end

function s_CSM_CTUI_CombatTutorialUISystem:OnInitializeNetworkData(waitingList)
end

function s_CSM_CTUI_CombatTutorialUISystem:OnActive()
  self.CurProgress = -1
  self.bFinished = false
  if self.CharacterTutorialTaskDetail then
    self.CharacterTutorialTaskDetail:SetTutorialType(true)
  end
  if self.CharacterTutorialToastTutorial then
    self.CharacterTutorialToastTutorial:SetTutorialType(true)
  end
  self:InitTaskTitleController()
end

function s_CSM_CTUI_CombatTutorialUISystem:OnClear(waitingList)
end

function s_CSM_CTUI_CombatTutorialUISystem:OnUnInitialize()
  self.bCombatTutorialActive = false
  local UIDispatchSystem = self:GetSubModuleOtherSystem("CharacterTutorialUIDispatchSystem")
  if UIDispatchSystem then
    UIDispatchSystem:PauseOrResumeUIGuideEventListening(false)
  end
  self:UnInitTaskTitle()
  if self.Controller_TraceInfo then
    self.Controller_TraceInfo:Release()
    self.Controller_TraceInfo = nil
  end
  if self.EnterAlreadyHandle then
    self.DungeonModule:UnRegisterCharacterTrialEnterAlready(self.EnterAlreadyHandle)
    self.EnterAlreadyHandle = nil
  end
  if self.BattleStartHandle then
    self.DungeonModule:UnRegisterCharacterTrialBattleStart(self.BattleStartHandle)
    self.BattleStartHandle = nil
  end
  if self.BattleEndHandle then
    self.DungeonModule:UnRegisterCharacterTrialBattleEnd(self.BattleEndHandle)
    self.BattleEndHandle = nil
  end
  self:UnRegisterOnCombatTutorialEvent()
  self:ExitHUDGroup()
end

function s_CSM_CTUI_CombatTutorialUISystem:OnCoreTick()
  if not self.bCombatTutorialActive then
    return
  end
  local CurrentTargetInfo = self:GetCurrentCombatTutorialTargetInfo()
  if CurrentTargetInfo then
    if CurrentTargetInfo.CurrentProgress ~= self.CurProgress then
      self.CurProgress = CurrentTargetInfo.CurrentProgress
      self.CombatTutorialController:UpdateProgress(CurrentTargetInfo.CurrentProgress, CurrentTargetInfo.TargetTypeParam)
    end
    if CurrentTargetInfo.QuestExtraDescText ~= self.QuestExtraDescText then
      self.QuestExtraDescText = CurrentTargetInfo.QuestExtraDescText
      local CurDeviceID = _SP.GameSettingSystem:GetCurrentInputDevice()
      local QuestExtraDescText
      if 1 == CurDeviceID then
        QuestExtraDescText = CurrentTargetInfo.QuestExtraDescText
      elseif 2 == CurDeviceID then
        QuestExtraDescText = CurrentTargetInfo.ControllerQuestExtraDescText
      elseif 3 == CurDeviceID then
        QuestExtraDescText = CurrentTargetInfo.MobileQuestExtraDescText
      end
      self.CharacterTutorialTaskDetail:UpdateCombatTutorialTaskDetail(QuestExtraDescText)
    end
    if CurrentTargetInfo.QuestDescText ~= self.QuestDescText then
      self.QuestDescText = CurrentTargetInfo.QuestDescText
      self.CombatTutorialController:UpdateDescText(CurrentTargetInfo.QuestDescText)
    end
    if CurrentTargetInfo.QuestHeadlineText ~= self.QuestHeadlineText then
      self.QuestHeadlineText = CurrentTargetInfo.QuestHeadlineText
      if self.Controller_TraceInfo then
        self.Controller_TraceInfo:SetTextByTransID(CurrentTargetInfo.QuestHeadlineText)
        self.Controller_TraceInfo:SetIconName("TutorialTask")
        self.Controller_TraceInfo:Activate()
      end
    end
  end
end

function s_CSM_CTUI_CombatTutorialUISystem:OnEnterAlready(dungeonId)
  _SP.Logger.LogFormat("s_CSM_CTUI_CharacterTutorialUISystem: OnEnterAlready dungeonId:%s", dungeonId)
  local UIDispatchSystem = self:GetSubModuleOtherSystem("CharacterTutorialUIDispatchSystem")
  if UIDispatchSystem then
    UIDispatchSystem:PauseOrResumeUIGuideEventListening(true)
  end
  self:RegisterOnCombatTutorialEvent()
end

function s_CSM_CTUI_CombatTutorialUISystem:OnBattleStart(bTutorial)
  _SP.Logger.LogFormat("s_CSM_CTUI_CharacterTutorialUISystem: OnBattleStart")
  self.QuestHeadlineText = -1
  self:RegisterOnCombatTutorialEvent()
end

function s_CSM_CTUI_CombatTutorialUISystem:OnBattleEnd(bTutorial)
  _SP.Logger.LogFormat("s_CSM_CTUI_CharacterTutorialUISystem: OnBattleEnd")
  self.Controller_TraceInfo:SetTextByTransID(1863010008)
end

function s_CSM_CTUI_CombatTutorialUISystem:RegisterOnCombatTutorialEvent()
  if self.CombatTutorialSubModule == nil then
    self.CombatTutorialSubModule = self:GetOtherSubModule("CombatTutorial")
  end
  if self.CombatTutorialSubModule then
    if nil == self.OnCombatTutorialEventRegisterID then
      self.OnCombatTutorialEventRegisterID = self.CombatTutorialSubModule:RegisterOnCombatTutorialEvent(self, self.OnCombatTutorialEvent)
    end
    if nil == self.OnCombatTutorialTargetFinishRegisterID then
      self.OnCombatTutorialTargetFinishRegisterID = self.CombatTutorialSubModule:RegisterOnCombatTutorialTargetFinish(self, self.OnCombatTutorialFinishEvent)
    end
  end
end

function s_CSM_CTUI_CombatTutorialUISystem:UnRegisterOnCombatTutorialEvent()
  if self.CombatTutorialSubModule then
    if self.OnCombatTutorialEventRegisterID then
      self.CombatTutorialSubModule:UnregisterOnCombatTutorialEvent(self.OnCombatTutorialEventRegisterID)
      self.OnCombatTutorialEventRegisterID = nil
    end
    if self.OnCombatTutorialTargetFinishRegisterID then
      self.CombatTutorialSubModule:UnregisterOnCombatTutorialTargetFinish(self.OnCombatTutorialTargetFinishRegisterID)
      self.OnCombatTutorialTargetFinishRegisterID = nil
    end
  end
end

function s_CSM_CTUI_CombatTutorialUISystem:InitTaskTitleController()
  local CommonUISubModule = self:GetOtherSubModule("CommonUISubModule")
  if CommonUISubModule and not self.Controller_TraceInfo then
    self.Controller_TraceInfo = CommonUISubModule:GetTraceInfoController("CombatTutorialUI")
  end
end

function s_CSM_CTUI_CombatTutorialUISystem:UnInitTaskTitle()
  if self.Controller_TraceInfo then
    self.Controller_TraceInfo:DeActivate()
  end
end

function s_CSM_CTUI_CombatTutorialUISystem:ExitHUDGroup()
  if self.SwitcherHandle then
    self.SwitcherHandle:OnSystemExit()
    self.SwitcherHandle = nil
  end
end

function s_CSM_CTUI_CombatTutorialUISystem:OnCombatTutorialEvent(bStarted)
  bStarted = bStarted or false
  if self.bCombatTutorialActive == bStarted then
    _SP.Logger.Log("s_CSM_CTUI_CombatTutorialUISystem:OnCombatTutorialEvent ActiveState No Change", bStarted)
    return
  end
  self.bCombatTutorialActive = bStarted
  _SP.Logger.Log("s_CSM_CTUI_CombatTutorialUISystem:OnCombatTutorialEvent", bStarted)
  if bStarted then
    self.bFinished = false
    self.SwitcherHandle = _SP.SystemFunctionController:SwitchBackgroundGroup("MainHUD_CombatTutorial", _SP.SystemFunctionController.Config.SwitchReason.SystemLogic)
    self.ViewModel:OpenWidget("CharacterTutorialToastTutorial")
  else
    self.bFinished = true
    self.ViewModel:OpenWidget("CharacterTutorialToastTutorial")
    self.ViewModel:CloseWidget("CharacterTutorialToastGroup")
    self:UnRegisterOnCombatTutorialEvent()
    self.QuestExtraDescText = -1
    self.QuestDescText = -1
    self.QuestHeadlineText = -1
  end
end

function s_CSM_CTUI_CombatTutorialUISystem:OnCombatTutorialFinishEvent(bGroupFinish)
  _SP.Logger.Log("s_CSM_CTUI_CombatTutorialUISystem:OnCombatTutorialFinishEvent", bGroupFinish)
  if not self.bFinished then
    self.ViewModel:OpenWidget("CharacterTutorialToastGroup")
  end
  if bGroupFinish then
    self:OnCombatTutorialEvent(false)
  end
end

function s_CSM_CTUI_CombatTutorialUISystem:GetCurrentCombatTutorialTargetInfo()
  if self.CombatTutorialSubModule then
    return self.CombatTutorialSubModule:GetCurrentTargetInfo()
  end
end

function s_CSM_CTUI_CombatTutorialUISystem:GetCurrentCombatTutorialGroupAndStepID()
  if self.CombatTutorialSystem then
    local Group, Step = self.CombatTutorialSystem:GetCurrentTutorialGroupAndStep()
    return Group and Group.TutorialGroupID, Step and Step.TutorialStepID
  end
end

return s_CSM_CTUI_CombatTutorialUISystem
