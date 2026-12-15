local s_CSM_CTUI_CharacterTutorialUISystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_CTUI_CharacterTutorialUISystem:OnConstruct(waitingList)
  self.OnEventHoldTime = _SP.DeclarationUtil.LuaDelegate()
  self.OnGroupUpdatePre = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnGroupUpdate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnStepUpdate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnStepStateUpdate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnToastActive = _SP.DeclarationUtil.LuaMultiCastDelegate()
end

function s_CSM_CTUI_CharacterTutorialUISystem:OnInitialize(waitingList)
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
  local CommonUISubModule = self:GetOtherSubModule("CommonUISubModule")
  if CommonUISubModule then
    self.Controller_TraceInfo = CommonUISubModule:GetTraceInfoController("CharacterTutorial")
  end
  self.DungeonID = nil
  self.CharacterName = nil
  self.TutorialState = nil
  self.ToastActiveCount = 0
end

function s_CSM_CTUI_CharacterTutorialUISystem:OnEnterAlready(dungeonId)
  _SP.Logger.LogFormat("s_CSM_CTUI_CharacterTutorialUISystem: OnEnterAlready")
  self.DungeonID = dungeonId
  self:InitTutorialCharacterName()
end

function s_CSM_CTUI_CharacterTutorialUISystem:OnTutorialStart()
  _SP.Logger.LogFormat("s_CSM_CTUI_CharacterTutorialUISystem: OnTutorialStart")
  self.TutorialState = "TutorialStart"
  self.ViewModel:OpenWidget("CharacterTutorialToastTutorial")
  local DungeonUIDispatcherModule = self.ParentSubModule:GetOtherSubModule("DungeonUIDispatcher")
  if DungeonUIDispatcherModule then
    DungeonUIDispatcherModule:DispatchEvent(DungeonUIDispatcherModule.EventEnum.SetCharacterTutorialUIMode, true)
  end
  if not self.DungeonID then
    _SP.Logger.LogWarn("s_CSM_CTUI_CharacterTutorialUISystem: OnTutorialStart DungeonID is nil")
    return
  end
  local UIDispatchSystem = self:GetSubModuleOtherSystem("CharacterTutorialUIDispatchSystem")
  if UIDispatchSystem then
    UIDispatchSystem:PauseOrResumeUIGuideEventListening(true)
  end
  self.SwitcherHandle = _SP.SystemFunctionController:SwitchBackgroundGroup("MainHUD_CharacterTutorial", _SP.SystemFunctionController.Config.SwitchReason.SystemLogic, "active_reason", {
    self.DungeonID
  })
end

function s_CSM_CTUI_CharacterTutorialUISystem:OnTutorialEnd()
  _SP.Logger.LogFormat("s_CSM_CTUI_CharacterTutorialUISystem: OnTutorialEnd")
  self.TutorialState = "TutorialEnd"
  self.ViewModel:OpenWidget("CharacterTutorialToastTutorial")
  self:UnInitTaskTitle()
  local DungeonUIDispatcherModule = self.ParentSubModule:GetOtherSubModule("DungeonUIDispatcher")
  if DungeonUIDispatcherModule then
    DungeonUIDispatcherModule:DispatchEvent(DungeonUIDispatcherModule.EventEnum.SetCharacterTutorialUIMode, false)
  end
  local UIDispatchSystem = self:GetSubModuleOtherSystem("CharacterTutorialUIDispatchSystem")
  if UIDispatchSystem then
    UIDispatchSystem:PauseOrResumeUIGuideEventListening(false)
  end
  local SkillsListController = self.ViewModel:GetWidgetLuaObject("CharacterTutorialList")
  if SkillsListController then
    SkillsListController:ClearStepList()
  end
  if self.SwitcherHandle then
    self.SwitcherHandle:OnSystemExit()
    self.SwitcherHandle = nil
  end
  self.curGroupInfo = nil
  self.curStepInfo = nil
  self.curStepIndex = nil
  self.curStepAchieveTarget = nil
end

function s_CSM_CTUI_CharacterTutorialUISystem:OnRefreshPlayerTutorial()
  _SP.Logger.LogFormat("s_CSM_CTUI_CharacterTutorialUISystem: OnRefreshPlayerTutorial")
  self.curGroupInfo = nil
  self.curStepInfo = nil
  self.curStepIndex = 0
  self.curStepAchieveTarget = 0
end

function s_CSM_CTUI_CharacterTutorialUISystem:OnBattleStart(bTutorial)
  _SP.Logger.LogFormat("s_CSM_CTUI_CharacterTutorialUISystem: OnBattleStart")
  if not bTutorial then
    self.TutorialState = "BattleStart"
    self.ViewModel:OpenWidget("CharacterTutorialToastTutorial")
  end
end

function s_CSM_CTUI_CharacterTutorialUISystem:OnBattleEnd(bTutorial)
  _SP.Logger.LogFormat("s_CSM_CTUI_CharacterTutorialUISystem: OnBattleEnd")
  if not bTutorial then
    self.TutorialState = "BattleEnd"
    self.ViewModel:OpenWidget("CharacterTutorialToastTutorial")
  end
end

function s_CSM_CTUI_CharacterTutorialUISystem:InitTaskTitle()
  if not self.curGroupInfo or not self.curGroupInfo.TutorialGroupConfig then
    return
  end
  if self.Controller_TraceInfo then
    self.Controller_TraceInfo:SetTextByTransID(self.curGroupInfo.TutorialGroupConfig.QuestPanelHeadlineID)
    self.Controller_TraceInfo:SetIconName("TutorialTask")
    self.Controller_TraceInfo:Activate()
  end
end

function s_CSM_CTUI_CharacterTutorialUISystem:UnInitTaskTitle()
  if self.Controller_TraceInfo then
    self.Controller_TraceInfo:DeActivate()
  end
end

function s_CSM_CTUI_CharacterTutorialUISystem:OnInitializeNetworkData(waitingList)
end

function s_CSM_CTUI_CharacterTutorialUISystem:OnActive()
end

function s_CSM_CTUI_CharacterTutorialUISystem:OnClear(waitingList)
end

function s_CSM_CTUI_CharacterTutorialUISystem:OnCoreTick(DeltaTime)
  if self.PlayerTutorialModule == nil then
    self.PlayerTutorialModule = self:GetOtherSubModule("PlayerTutorial")
    if self.PlayerTutorialModule then
      if not self.TutorialStartHandle then
        self.TutorialStartHandle = self.PlayerTutorialModule:RegisterOnStartPlayerTutorial(self, self.OnTutorialStart)
      end
      if not self.TutorialEndHandle then
        self.TutorialEndHandle = self.PlayerTutorialModule:RegisterOnFinishPlayerTutorial(self, self.OnTutorialEnd)
      end
      if not self.RefreshPlayerTutorialHandle then
        self.RefreshPlayerTutorialHandle = self.PlayerTutorialModule:RegisterOnRefreshPlayerTutorial(self, self.OnRefreshPlayerTutorial)
      end
    end
  end
  if self.TutorialState == "TutorialStart" then
    self:UpdateCharacterTutorialInfo()
  end
end

function s_CSM_CTUI_CharacterTutorialUISystem:OnUnInitialize()
  if self.Controller_TraceInfo then
    self.Controller_TraceInfo:Release()
  end
  if self.EnterAlreadyHandle then
    self.DungeonModule:UnRegisterCharacterTrialEnterAlready(self.EnterAlreadyHandle)
    self.EnterAlreadyHandle = nil
  end
  if self.TutorialStartHandle then
    self.PlayerTutorialModule:UnregisterOnStartPlayerTutorial(self.TutorialStartHandle)
    self.TutorialStartHandle = nil
  end
  if self.TutorialEndHandle then
    self.PlayerTutorialModule:UnregisterOnFinishPlayerTutorial(self.TutorialEndHandle)
    self.TutorialEndHandle = nil
  end
  if self.RefreshPlayerTutorialHandle then
    self.PlayerTutorialModule:UnregisterOnRefreshPlayerTutorial(self.RefreshPlayerTutorialHandle)
    self.RefreshPlayerTutorialHandle = nil
  end
  if self.BattleStartHandle then
    self.DungeonModule:UnRegisterCharacterTrialBattleStart(self.BattleStartHandle)
    self.BattleStartHandle = nil
  end
  if self.BattleEndHandle then
    self.DungeonModule:UnRegisterCharacterTrialBattleEnd(self.BattleEndHandle)
    self.BattleEndHandle = nil
  end
  local UIDispatchSystem = self:GetSubModuleOtherSystem("CharacterTutorialUIDispatchSystem")
  if UIDispatchSystem then
    UIDispatchSystem:PauseOrResumeUIGuideEventListening(false)
  end
end

function s_CSM_CTUI_CharacterTutorialUISystem:InitTutorialCharacterName()
  if not self.DungeonID then
    _SP.Logger.LogWarn("s_CSM_CTUI_CharacterTutorialUISystem: InitTutorialCharacterName DungeonID is nil")
    return
  end
  local RepeatableDungeonsClient = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_RepeatableDungeonsClientTable, self.DungeonID)
  if RepeatableDungeonsClient then
    local PDDModule = self:GetOtherSubModule("PlayerDetailDataModule")
    if PDDModule then
      if RepeatableDungeonsClient.CharacterID == 1002 then
        self.CharacterName = PDDModule:GetCharacterNameIconFromTable(1001)
      else
        self.CharacterName = PDDModule:GetCharacterNameIconFromTable(RepeatableDungeonsClient.CharacterID)
      end
    end
  end
end

function s_CSM_CTUI_CharacterTutorialUISystem:UpdateCharacterTutorialInfo()
  local curGroupInfo, curStepInfo, holdingTime = self.PlayerTutorialModule:GetCurrentTutorialGroupAndStep()
  if not curGroupInfo then
    return
  end
  if curGroupInfo.TutorialGroupConfig and curGroupInfo.TutorialGroupConfig.ActionType == _SP.DataManager.DataEnumTypeConfig.ActionTypeEnum.HUDGuide then
    if not self.curGroupInfo then
      _SP.Logger.LogFormat("s_CSM_CTUI_CharacterTutorialUISystem: UpdateCharacterTutorialInfo init curGroupInfo = %s curStepInfo = %s", curGroupInfo.TutorialGroupID, curStepInfo and curStepInfo.TutorialStepID or "nil")
      self.curGroupInfo = curGroupInfo
      self.curStepInfo = nil
      self.curStepIndex = 0
      self.curStepAchieveTarget = 0
      self.OnGroupUpdate:Broadcast(false)
      self:InitTaskTitle()
      return
    end
    if curGroupInfo.TutorialGroupID ~= self.curGroupInfo.TutorialGroupID then
      _SP.Logger.LogFormat("s_CSM_CTUI_CharacterTutorialUISystem: UpdateCharacterTutorialInfo curGroupInfo = %s preGroupInfo = %s", curGroupInfo.TutorialGroupID, self.curGroupInfo.TutorialGroupID)
      self.curGroupInfo = curGroupInfo
      self.curStepInfo = nil
      self.curStepIndex = 0
      self.curStepAchieveTarget = 0
      self.OnGroupUpdate:Broadcast(false)
      return
    end
  else
    if not self.curGroupInfo then
      _SP.Logger.LogFormat("s_CSM_CTUI_CharacterTutorialUISystem: UpdateCharacterTutorialInfo init curGroupInfo = %s curStepInfo = %s", curGroupInfo.TutorialGroupID, curStepInfo and curStepInfo.TutorialStepID or "nil")
      self.curGroupInfo = curGroupInfo
      self.curStepInfo = curStepInfo
      self.curStepIndex = curGroupInfo.TutorialStepIndex
      self.curStepAchieveTarget = 0
      self.OnGroupUpdate:Broadcast(true)
      self:InitTaskTitle()
      return
    end
    if holdingTime then
      self:UpdateHoldPercent(holdingTime)
    end
    if curGroupInfo.TutorialGroupID ~= self.curGroupInfo.TutorialGroupID then
      _SP.Logger.LogFormat("s_CSM_CTUI_CharacterTutorialUISystem: UpdateCharacterTutorialInfo curGroupInfo = %s preGroupInfo = %s", curGroupInfo.TutorialGroupID, self.curGroupInfo.TutorialGroupID)
      self.curGroupInfo = curGroupInfo
      self.curStepInfo = curStepInfo
      self.curStepIndex = curGroupInfo.TutorialStepIndex
      self.curStepAchieveTarget = 0
      self.OnGroupUpdate:Broadcast(true)
      return
    end
    if curGroupInfo.TutorialStepIndex ~= self.curStepIndex then
      _SP.Logger.LogFormat("s_CSM_CTUI_CharacterTutorialUISystem: UpdateCharacterTutorialInfo curStepInfo = %s preStepInfo = %s", curStepInfo and curStepInfo.TutorialStepID or "nil", self.curStepInfo and self.curStepInfo.TutorialStepID or "nil")
      if curGroupInfo.TutorialStepIndex > self.curStepIndex then
        local Len = _SP.SPUtil.CountTableNum(curGroupInfo.TutorialStepList)
        if Len < curGroupInfo.TutorialStepIndex then
          local bLastGroup = self:CheckIsLastGroup()
          if bLastGroup then
            self.OnStepUpdate:Broadcast("LastGroup", self.curStepIndex)
          else
            self.OnStepUpdate:Broadcast("LastStep", self.curStepIndex)
          end
        else
          self.OnStepUpdate:Broadcast("Normal", self.curStepIndex, curGroupInfo.TutorialStepIndex)
        end
        if self.curStepInfo and self.curStepInfo.TutorialStepConfig and self.curStepInfo.TutorialStepConfig.InputType == _SP.DataManager.DataEnumTypeConfig.InputTypeEnum.Hold then
          self.OnEventHoldTime:ExecuteIfBind(self.curStepIndex, 1)
        end
      elseif curGroupInfo.TutorialStepIndex < self.curStepIndex then
        self.OnStepUpdate:Broadcast("Normal", self.curStepIndex, curGroupInfo.TutorialStepIndex)
        if self.curStepInfo and self.curStepInfo.TutorialStepConfig and self.curStepInfo.TutorialStepConfig.InputType == _SP.DataManager.DataEnumTypeConfig.InputTypeEnum.Hold then
          self.OnEventHoldTime:ExecuteIfBind(self.curStepIndex, 0)
        end
      end
      self.curStepInfo = curStepInfo
      self.curStepIndex = curGroupInfo.TutorialStepIndex
      self.curStepAchieveTarget = 0
    end
    if curStepInfo and curStepInfo.AchieveTarget ~= self.curStepAchieveTarget then
      if 1 == curStepInfo.AchieveTarget then
        self.OnStepStateUpdate:Broadcast("Success")
      elseif -1 == curStepInfo.AchieveTarget then
        self.OnStepStateUpdate:Broadcast("Fail")
      elseif 0 == curStepInfo.AchieveTarget then
        self.OnStepStateUpdate:Broadcast("Idle")
      end
      self.curStepAchieveTarget = curStepInfo.AchieveTarget
    end
  end
end

function s_CSM_CTUI_CharacterTutorialUISystem:CheckIsLastGroup()
  local tutorial_sys = self.PlayerTutorialModule.SubSystems.PlayerTutorialSystem
  if tutorial_sys then
    return tutorial_sys.CurrentTutorialGroupIndex == #tutorial_sys.TutorialGroupList
  end
  return false
end

function s_CSM_CTUI_CharacterTutorialUISystem:UpdateHoldPercent(holdingTime)
  if self.curStepInfo and self.curStepInfo.TutorialStepConfig and self.curStepInfo.TutorialStepConfig.InputType == _SP.DataManager.DataEnumTypeConfig.InputTypeEnum.Hold then
    local curTime = holdingTime or 0
    local maxTime = self.curStepInfo.TutorialStepConfig.HoldingTime and self.curStepInfo.TutorialStepConfig.HoldingTime / 1000 or self.curStepInfo.StepDuration
    self.OnEventHoldTime:ExecuteIfBind(self.curStepIndex, curTime / maxTime)
  end
end

function s_CSM_CTUI_CharacterTutorialUISystem:GetCurGroupStepList()
  return self.curGroupInfo and self.curGroupInfo.TutorialStepList or nil
end

function s_CSM_CTUI_CharacterTutorialUISystem:GetCurGroupInfo()
  return self.curGroupInfo
end

function s_CSM_CTUI_CharacterTutorialUISystem:GetCurStepInfo()
  return self.curStepInfo
end

function s_CSM_CTUI_CharacterTutorialUISystem:GetCurStepIndex()
  return self.curStepIndex or 1
end

function s_CSM_CTUI_CharacterTutorialUISystem:UpdateToastActive(isActive)
  local curCount = self.ToastActiveCount
  if isActive then
    curCount = curCount + 1
  else
    curCount = curCount - 1
  end
  if 0 == self.ToastActiveCount and curCount > 0 then
    self.OnToastActive:Broadcast(true)
  elseif self.ToastActiveCount > 0 and 0 == curCount then
    self.OnToastActive:Broadcast(false)
  end
  self.ToastActiveCount = curCount
end

function s_CSM_CTUI_CharacterTutorialUISystem:RegisterOnGroupUpdatePre(luaobject, callback, ...)
  return self.OnGroupUpdatePre:Register(luaobject, callback, ...)
end

function s_CSM_CTUI_CharacterTutorialUISystem:UnRegisterOnGroupUpdatePre(bindID)
  self.OnGroupUpdatePre:UnRegister(bindID)
end

function s_CSM_CTUI_CharacterTutorialUISystem:RegisterOnGroupUpdate(luaobject, callback, ...)
  return self.OnGroupUpdate:Register(luaobject, callback, ...)
end

function s_CSM_CTUI_CharacterTutorialUISystem:UnRegisterOnGroupUpdate(bindID)
  self.OnGroupUpdate:UnRegister(bindID)
end

function s_CSM_CTUI_CharacterTutorialUISystem:RegisterOnStepUpdate(luaobject, callback, ...)
  return self.OnStepUpdate:Register(luaobject, callback, ...)
end

function s_CSM_CTUI_CharacterTutorialUISystem:UnRegisterOnStepUpdate(bindID)
  self.OnStepUpdate:UnRegister(bindID)
end

function s_CSM_CTUI_CharacterTutorialUISystem:RegisterOnStepStateUpdate(luaobject, callback, ...)
  return self.OnStepStateUpdate:Register(luaobject, callback, ...)
end

function s_CSM_CTUI_CharacterTutorialUISystem:UnRegisterOnStepStateUpdate(bindID)
  self.OnStepStateUpdate:UnRegister(bindID)
end

function s_CSM_CTUI_CharacterTutorialUISystem:RegisterOnToastActive(luaobject, callback, ...)
  return self.OnToastActive:Register(luaobject, callback, ...)
end

function s_CSM_CTUI_CharacterTutorialUISystem:UnRegisterOnToastActive(bindID)
  self.OnToastActive:UnRegister(bindID)
end

return s_CSM_CTUI_CharacterTutorialUISystem
