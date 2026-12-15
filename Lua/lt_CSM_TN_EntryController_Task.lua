local lt_CSM_TN_EntryController_Task = {}

function lt_CSM_TN_EntryController_Task:OnConstruct(ViewModel, ParentController, ViewModelMap, WidgetBP, TaskType)
  self.ViewModel = ViewModel
  self.ParentController = ParentController
  self.WidgetBP = WidgetBP
  self.ParentSubModule = self.ParentController.ParentSubModule
  self.SubModuleConfig = self.ParentSubModule.SubModuleConfig
  for ViewModelKey, ViewModelName in pairs(ViewModelMap) do
    self[ViewModelKey] = ViewModelName
  end
  local TaskModule = self.ParentController:GetOtherSubModule("GameTaskSystem")
  if TaskModule then
    self.TaskInfoSystem = TaskModule:GetSubModuleSystem("TaskInfoSystem")
  end
  self.TaskType = TaskType or _SP.DataManager.DataEnumTypeConfig.EGameTaskType.QuestMain
  self.TaskNavSystem = self.ParentController:GetSubModuleSystem("TaskNavSystem")
  if self.TaskType == _SP.DataManager.DataEnumTypeConfig.EGameTaskType.POIQuest then
    self.TaskNavSystem = self.ParentController:GetSubModuleSystem("TaskNavSystem_POI")
  end
  self.TaskNavUISystem = self.ParentController:GetSubModuleSystem("TaskNavUI")
  self.OnShowTaskChanged = _SP.DeclarationUtil.LuaDelegate()
  self.OnAnimationPlay_TaskDisplayIn = _SP.DeclarationUtil.LuaDelegate()
  self.OnAnimationPlay_TaskDisplayOut = _SP.DeclarationUtil.LuaDelegate()
  self.OnAnimationPlay_TaskFinished = _SP.DeclarationUtil.LuaDelegate()
  self.OnAnimationPlay_TaskFailed = _SP.DeclarationUtil.LuaDelegate()
  self.NewTaskMap = {}
  self.FailedTaskMap = {}
  self.ClickButtonInterval = 1
  self.Timer_ClickButtonInterval = _SP.DeclarationUtil.LuaTimerEvent()
  self.Timer_ClickButtonInterval:Bind(self, self.OnClickButtonIntervalEnd)
  self.bShouldStartAnimationEvent = false
  self.WaitingPlayAnimationProgressTargetIndexList = {}
  self.WaitingPlayAnimationFinishedTargetIndexList = {}
  self.TaskFailedInfo = nil
  local NavigationTrackModule = self.ParentController:GetOtherSubModule("NavigationTrackModule")
  if NavigationTrackModule then
    self.NavigationUISystem = NavigationTrackModule:GetSubModuleSystem("NavigationUISystem")
  end
  self:InitData()
  self:InitView()
  self:InitTimer()
  self:BindDelegate()
end

function lt_CSM_TN_EntryController_Task:OnDestruct()
  self:UnBindDelegate()
  self.OnShowTaskChanged:UnBind()
  self.OnAnimationPlay_TaskDisplayIn:UnBind()
  self.OnAnimationPlay_TaskDisplayOut:UnBind()
  self.OnAnimationPlay_TaskFinished:UnBind()
  self.OnAnimationPlay_TaskFailed:UnBind()
end

function lt_CSM_TN_EntryController_Task:InitData()
  self.EAnimationEventType = {
    None = 1,
    ChangeTask = 2,
    ChangeStep = 3,
    TaskFailed = 4,
    StepTargetFinish = 5,
    TaskSucceed = 6
  }
  self.AnimationEventPriority = {
    [self.EAnimationEventType.None] = 1,
    [self.EAnimationEventType.ChangeTask] = 5,
    [self.EAnimationEventType.ChangeStep] = 4,
    [self.EAnimationEventType.TaskFailed] = 3,
    [self.EAnimationEventType.StepTargetFinish] = 2,
    [self.EAnimationEventType.TaskSucceed] = 1
  }
  self.TimeMap_AnimationEvent = {
    [self.EAnimationEventType.None] = 0.01,
    [self.EAnimationEventType.ChangeTask] = 0.6,
    [self.EAnimationEventType.ChangeStep] = 0.6,
    [self.EAnimationEventType.TaskFailed] = 1.1,
    [self.EAnimationEventType.StepTargetFinish] = 1.1,
    [self.EAnimationEventType.TaskSucceed] = 1.3
  }
  self.bInCarousel = false
  self.TaskIDList_Carousel = {}
  self.CurShowTaskID = nil
  self.CurStepID = nil
  self.CurActionIDList = {}
  self.CurTargetDistanceInfoMap = {}
  self.RealShowTargetList = {}
  self.CurAnimationEventType = self.EAnimationEventType.None
  self.WaitingAnimationEventList = {}
  self.TaskState = self.ParentController.ParentSubModule.SubModuleConfig.TaskState
  self.StepState = self.ParentController.ParentSubModule.SubModuleConfig.StepState
  self.ActionState = self.ParentController.ParentSubModule.SubModuleConfig.ActionState
end

function lt_CSM_TN_EntryController_Task:InitView()
  self.ParentController:SetWidgetLuaBindingValue(self.VM_Vis, UE.ESlateVisibility.Collapsed)
  self.ParentController:SetWidgetLuaBindingValue(self.VM_Operation_Vis, UE.ESlateVisibility.Collapsed)
  if self.WidgetBP.KeyProgress then
    self.WidgetBP.KeyProgress:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  if self.TaskType == _SP.DataManager.DataEnumTypeConfig.EGameTaskType.QuestMain then
    self.ParentController:SetWidgetLuaBindingValue(self.VM_Operation_Vis, UE.ESlateVisibility.SelfHitTestInvisible)
  end
  if self.WidgetBP.Img_Normal then
    self.WidgetBP.Img_Normal:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
  if self.WidgetBP.CP_Mobile then
    self.WidgetBP.CP_Mobile:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function lt_CSM_TN_EntryController_Task:InitTimer()
  self.Timer_AnimationEvent = _SP.DeclarationUtil.LuaTimerEvent()
  self.Timer_AnimationEvent:Bind(self, self.StatTimerEndCurAnimationEvent)
  self.TimeOfEndCurAnimationEvent = 0.01
  self.Timer_EndCurAnimationEvent = _SP.DeclarationUtil.LuaTimerEvent()
  self.Timer_EndCurAnimationEvent:Bind(self, self.EndCurAnimationEvent)
  self.TimeOfCarousel = self.WidgetBP.TimeOfCarousel or 4
  self.Timer_Carousel = _SP.DeclarationUtil.LuaTimerEvent()
  self.Timer_Carousel:Bind(self, self.DisplayNextTaskOnCarousel)
  self.TimeOfCheckDisplayTask = 0.5
  self.Timer_CheckDisplayTask = _SP.DeclarationUtil.LuaTimerEvent()
  self.Timer_CheckDisplayTask:Bind(self, self.CheckDisplayTask)
  self.Timer_CheckDisplayTask:Reset()
  self.Timer_CheckDisplayTask:Start(true, self.TimeOfCheckDisplayTask)
end

function lt_CSM_TN_EntryController_Task:BindDelegate()
  self.OnEntryInitializedHandle = _SP.DelegateEntry:RegisterCPPDelegate_EntryInitialized(self.WidgetBP.UniFallView.BP_OnEntryInitialized, self, self.OnEntryInitialized)
  self.OnLanguageChangedHandle = _SP.MultiLanguageManager:RegisterLanguageChangedDelegate(self, self.OnLanguageChanged)
  if self.TaskNavSystem then
    self.OnTrackTaskHandle = self.TaskNavSystem.OnTrackTaskChange:Register(self, self.OnTrackTaskChange)
    self.OnTaskStateChangeHandle = self.TaskNavSystem.OnTaskStateChange:Register(self, self.OnTaskStateChange)
    self.OnTaskReceivedHandle = self.TaskNavSystem.OnTaskReceived:Register(self, self.OnTaskReceived)
    self.OnStepStateChangeHandle = self.TaskNavSystem.OnStepStateChange:Register(self, self.OnStepStateChange)
    self.OnStepTargetFinishedHandle = self.ParentSubModule:RegisterOnStepTargetFinished(self, self.OnStepTargetFinished)
    self.OnStepTargetProgressChangedHandle = self.ParentSubModule:RegisterOnStepTargetProgressChanged(self, self.OnStepTargetProgressChanged)
    self.OnStepTargetReBuildHandle = self.ParentSubModule:RegisterOnStepTargetReBuild(self, self.OnStepTargetReBuild)
    if self.TaskType == _SP.DataManager.DataEnumTypeConfig.EGameTaskType.QuestMain then
      self.OnEnterValidAreaStateChangedHandle = self.TaskNavSystem:Register_MultiCastDelegate_OnEnterValidAreaStateChanged(self, self.OnEnterValidAreaStateChanged)
    end
  end
  if self.TaskInfoSystem then
    self.OnTaskFailCountdownStartHandle = self.TaskInfoSystem.MultiCastDelegate_OnTaskFailCountdownStart:Register(self, self.OnTaskFailCountdownStart)
    self.OnTaskFailCountdownUpdateHandle = self.TaskInfoSystem.MultiCastDelegate_OnTaskFailCountdownUpdate:Register(self, self.OnTaskFailCountdownUpdate)
    self.OnTaskFailCountdownEndHandle = self.TaskInfoSystem.MultiCastDelegate_OnTaskFailCountdownEnd:Register(self, self.OnTaskFailCountdownEnd)
  end
  self.OnCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
end

function lt_CSM_TN_EntryController_Task:UnBindDelegate()
  if self.OnCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.OnCoreTickHandle)
    self.OnCoreTickHandle = nil
  end
  if self.TaskNavSystem then
    self.TaskNavSystem.OnTrackTaskChange:UnRegister(self.OnTrackTaskHandle)
    self.TaskNavSystem.OnTaskStateChange:UnRegister(self.OnTaskStateChangeHandle)
    self.TaskNavSystem.OnTaskReceived:UnRegister(self.OnTaskReceivedHandle)
    self.TaskNavSystem.OnStepStateChange:UnRegister(self.OnStepStateChangeHandle)
    self.ParentSubModule:UnRegisterOnStepTargetFinished(self.OnStepTargetFinishedHandle)
    self.ParentSubModule:UnRegisterOnStepTargetProgressChanged(self.OnStepTargetProgressChangedHandle)
    self.ParentSubModule:UnRegisterOnStepTargetReBuild(self.OnStepTargetReBuildHandle)
    self.OnStepTargetReBuildHandle = nil
    self.OnStepTargetFinishedHandle = nil
    self.OnStepTargetProgressChangedHandle = nil
    if self.OnEnterValidAreaStateChangedHandle then
      self.TaskNavSystem:UnRegister_MultiCastDelegate_OnEnterValidAreaStateChanged(self.OnEnterValidAreaStateChangedHandle)
      self.OnEnterValidAreaStateChangedHandle = nil
    end
  end
  if self.TaskInfoSystem then
    self.TaskInfoSystem.MultiCastDelegate_OnTaskFailCountdownStart:UnRegister(self.OnTaskFailCountdownStartHandle)
    self.TaskInfoSystem.MultiCastDelegate_OnTaskFailCountdownUpdate:UnRegister(self.OnTaskFailCountdownUpdateHandle)
    self.TaskInfoSystem.MultiCastDelegate_OnTaskFailCountdownEnd:UnRegister(self.OnTaskFailCountdownEndHandle)
  end
  if self.OnLanguageChangedHandle then
    _SP.MultiLanguageManager:UnRegisterLanguageChangedDelegate(self.OnLanguageChangedHandle)
    self.OnLanguageChangedHandle = nil
  end
  _SP.DelegateEntry:UnRegisterCppDelegate(self.OnEntryInitializedHandle)
end

function lt_CSM_TN_EntryController_Task:OnCoreTick(DeltaTime)
  self.Timer_AnimationEvent:TickEvent(DeltaTime)
  self.Timer_EndCurAnimationEvent:TickEvent(DeltaTime)
  self.Timer_ClickButtonInterval:TickEvent(DeltaTime)
  if not self.ParentController.bIsShow then
    return
  end
  if self.bShouldStartAnimationEvent then
    _SP.Logger.Log("lt_CSM_TN_EntryController_Task Start AnimationEvent")
    self.bShouldStartAnimationEvent = false
    self:DoAnimationEvent()
  end
  if self.bInCarousel then
    self.Timer_Carousel:TickEvent(DeltaTime)
  else
    self.Timer_CheckDisplayTask:TickEvent(DeltaTime)
  end
  if self.CurShowTaskID then
    self:CheckActionDistance()
  end
end

function lt_CSM_TN_EntryController_Task:CheckDisplayTask()
  if (self.TaskType == _SP.DataManager.DataEnumTypeConfig.EGameTaskType.QuestMain and next(self.TaskNavSystem.WaitingReceivedTaskList) == nil or self.TaskType == _SP.DataManager.DataEnumTypeConfig.EGameTaskType.POIQuest) and nil == next(self.WaitingAnimationEventList) and not self.Timer_AnimationEvent:IsStart() and not self.Timer_EndCurAnimationEvent:IsStart() then
    local CurTrackTaskID = self.TaskNavSystem:GetCurTrackTaskID()
    if CurTrackTaskID ~= self.CurShowTaskID then
      if not CurTrackTaskID then
        self:AddAnimationEvent(self.EAnimationEventType.ChangeTask)
      elseif self.ParentSubModule:IsStepTargetExistByTaskID(self.TaskType, CurTrackTaskID) then
        self:AddAnimationEvent(self.EAnimationEventType.ChangeTask)
      end
      return
    end
  end
  if not self.CurShowTaskID then
    return
  end
  local CurStepID = self.TaskNavSystem:GetTaskCurStepID(self.CurShowTaskID)
  if self.CurStepID ~= CurStepID and nil == next(self.WaitingAnimationEventList) and self.ParentSubModule:IsStepTargetExist(self.TaskType, CurStepID) and self.CurAnimationEventType == self.EAnimationEventType.None then
    self:AddAnimationEvent(self.EAnimationEventType.ChangeStep)
  end
end

function lt_CSM_TN_EntryController_Task:OnTrackTaskChange(TaskID)
  if not self.ParentController.bIsShow then
    if _SP.SystemFunctionController:IsActiveGroup("TaskPanel") or _SP.SystemFunctionController:IsActiveGroup("BigMapPanel") then
      self:StopCarousel()
      self:ClearAnimationEvent()
      self:SetCurShowTask(TaskID)
      self:UpdateCurOperationTip()
    elseif not _SP.SystemFunctionController:IsSystemFunctionActive(_SP.SystemFunctionController.Config.SystemFunctionType.UIController) then
      self:StopCarousel()
      self:ClearAnimationEvent()
      self:SetCurShowTask(TaskID)
      self:UpdateCurOperationTip()
    end
  else
    if self.TaskNavSystem.WaitingReceivedTaskList and #self.TaskNavSystem.WaitingReceivedTaskList > 0 then
      return
    end
    if not self.bInCarousel then
      if TaskID == self.CurShowTaskID then
        if UE.USPUIFunctionLibrary.IsAnimatinPlaying(self.WidgetBP, "Anim_TaskDisplay_Out") then
          self:ClearAnimationEvent()
          self.CurShowTaskID = nil
          self:SetCurShowTask(TaskID)
        end
        self:UpdateCurOperationTip()
      else
        self:AddAnimationEvent(self.EAnimationEventType.ChangeTask)
      end
    elseif 0 == #self.TaskIDList_Carousel then
      self:StopCarousel()
    end
  end
end

function lt_CSM_TN_EntryController_Task:OnTaskStateChange(TaskID, TaskState)
  if not TaskID or TaskID ~= self.CurShowTaskID then
    return
  end
  if TaskState == self.TaskState.Success then
    if self.CurAnimationEventType == self.EAnimationEventType.StepTargetFinish then
      self:PlayTaskSucceedAnimation()
    else
      self:AddAnimationEvent(self.EAnimationEventType.TaskSucceed)
    end
  elseif TaskState == self.TaskState.Failed then
    if self.TaskType == _SP.DataManager.DataEnumTypeConfig.EGameTaskType.POIQuest then
      self.FailedTaskMap[TaskID] = true
      self:AddAnimationEvent(self.EAnimationEventType.TaskFailed)
    elseif self.TaskType == _SP.DataManager.DataEnumTypeConfig.EGameTaskType.QuestMain then
      self.FailedTaskMap[TaskID] = true
      if self:GetCurOperationType() == self.SubModuleConfig.ETaskOperationType.ResetTask then
        self:AddAnimationEvent(self.EAnimationEventType.TaskFailed)
      end
    end
  end
end

function lt_CSM_TN_EntryController_Task:OnTaskReceived(TaskID)
  _SP.Logger.LogWithGFrameNumber("lt_CSM_TN_EntryController_Task:OnTaskReceived TaskType is %s, TaskID is %s", self.TaskType, TaskID)
  if not self.ParentSubModule:IsStepTargetExistByTaskID(self.TaskType, TaskID) or TaskID == self.CurShowTaskID then
    return
  end
  if self.TaskType == _SP.DataManager.DataEnumTypeConfig.EGameTaskType.QuestMain then
    if self.NewTaskMap[TaskID] then
      return
    end
    _SP.Logger.LogWithGFrameNumber("lt_CSM_TN_EntryController_Task:AddTaskToCarousel Succeed TaskType is %s, TaskID is %s", self.TaskType, TaskID)
    self.TaskIDList_Carousel[#self.TaskIDList_Carousel + 1] = TaskID
    self.NewTaskMap[TaskID] = true
    self:StartCarousel()
  end
end

function lt_CSM_TN_EntryController_Task:OnStepStateChange(TaskID, StepID, StepState)
  if StepState ~= self.StepState.Start or not self.ParentSubModule:IsStepTargetExist(self.TaskType, StepID) then
    return
  end
  if self.bInCarousel then
    if TaskID == self.CurShowTaskID and not self.ParentController.bIsShow then
      self:UpdateTaskInfo()
    end
    return
  end
  if TaskID ~= self.TaskNavSystem:GetCurTrackTaskID() and self.TaskType == _SP.DataManager.DataEnumTypeConfig.EGameTaskType.QuestMain then
    if TaskID ~= self.CurShowTaskID and not self.NewTaskMap[TaskID] and not self.TaskFailedInfo then
      self.TaskIDList_Carousel[#self.TaskIDList_Carousel + 1] = TaskID
      self:StartCarousel()
    end
    return
  end
  if TaskID ~= self.CurShowTaskID then
    return
  end
  if self.CurShowTaskID then
    if self.TaskFailedInfo and self.TaskFailedInfo.TaskID == TaskID then
      self.TaskFailedInfo = nil
      self:SetCurShowTask(TaskID, true)
      return
    end
    if self.CurStepID and self:IsNoPlayRefreshAnimation(self.CurStepID) then
      self:UpdateStepTargetInfo(true)
    else
      self:AddAnimationEvent(self.EAnimationEventType.ChangeStep)
    end
  end
end

function lt_CSM_TN_EntryController_Task:OnStepTargetFinished(TaskType, StepID, TargetIndex, CurProgress, MaxProgress)
  self:OnStepTargetChanged(TaskType, StepID, TargetIndex, CurProgress, MaxProgress, true)
end

function lt_CSM_TN_EntryController_Task:OnStepTargetProgressChanged(TaskType, StepID, TargetIndex, CurProgress, MaxProgress)
  self:OnStepTargetChanged(TaskType, StepID, TargetIndex, CurProgress, MaxProgress, false)
end

function lt_CSM_TN_EntryController_Task:OnStepTargetReBuild(TaskType, StepID)
  if TaskType ~= self.TaskType then
    return
  end
  if not (self.CurShowTaskID and self.CurStepID) or StepID ~= self.CurStepID then
    return
  end
  self:UpdateStepTargetInfo(true)
end

function lt_CSM_TN_EntryController_Task:OnStepTargetChanged(TaskType, StepID, TargetIndex, CurProgress, MaxProgress, bFinished)
  if TaskType ~= self.TaskType then
    return
  end
  if not (self.CurShowTaskID and self.CurStepID) or StepID ~= self.CurStepID then
    return
  end
  _SP.Logger.Log("lt_CSM_TN_EntryController_Task:OnStepTargetChanged", tostring(StepID), tostring(TargetIndex), tostring(CurProgress), tostring(MaxProgress), tostring(bFinished))
  if self:IsNoPlayRefreshAnimation(self.CurStepID) then
    return
  end
  local TargetInfo = self.RealShowTargetList[TargetIndex]
  local Widget = self:GetTargetEntryWidgetByIndex(TargetIndex)
  if TargetInfo then
    TargetInfo.CurProgress = CurProgress or TargetInfo.CurProgress
    TargetInfo.MaxProgress = MaxProgress or TargetInfo.MaxProgress
    if Widget then
      self:RefreshTargetEntryWidgetText(Widget, TargetInfo)
      self:ApplyTargetFinishedState(Widget, bFinished)
      if self.CurAnimationEventType == self.EAnimationEventType.StepTargetFinish then
        self:PlayTargetEntryFlash(Widget, bFinished)
        return
      end
    end
  end
  self:EnqueueWaitingPlayTarget(TargetIndex, bFinished)
  self:AddAnimationEvent(self.EAnimationEventType.StepTargetFinish)
end

function lt_CSM_TN_EntryController_Task:ApplyTargetFinishedState(Widget, bFinished)
  if not bFinished then
    return
  end
  Widget.Panel_Finish:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  Widget.Text_Distance:SetVisibility(UE.ESlateVisibility.Collapsed)
end

function lt_CSM_TN_EntryController_Task:EnqueueWaitingPlayTarget(TargetIndex, bFinished)
  if bFinished then
    self.WaitingPlayAnimationFinishedTargetIndexList[#self.WaitingPlayAnimationFinishedTargetIndexList + 1] = TargetIndex
  else
    self.WaitingPlayAnimationProgressTargetIndexList[#self.WaitingPlayAnimationProgressTargetIndexList + 1] = TargetIndex
  end
end

function lt_CSM_TN_EntryController_Task:IsTargetAllFinished(TargetInfo)
  return nil ~= TargetInfo and (TargetInfo.MaxProgress or 0) > 0 and (TargetInfo.CurProgress or 0) >= (TargetInfo.MaxProgress or 0)
end

function lt_CSM_TN_EntryController_Task:RefreshTargetEntryWidgetText(Widget, TargetInfo)
  local ActionDesc = _SP.RichTextUtil.TryRichTextConversation(_SP.MultiLanguageManager:GetLanguageTransData(TargetInfo.TransID))
  local MaxProgress = TargetInfo.MaxProgress or 0
  if not TargetInfo.bHideProgress and (MaxProgress > 1 and TargetInfo.DisplayActionID or not TargetInfo.DisplayActionID) then
    ActionDesc = string.format("%s   (%d/%d)", ActionDesc, TargetInfo.CurProgress or 0, MaxProgress)
  end
  Widget.Text_ActionName:SetText(ActionDesc)
  Widget.Text_ActionName_1:SetText(ActionDesc)
end

function lt_CSM_TN_EntryController_Task:PlayTargetEntryFlash(Widget, bFinished)
  if bFinished then
    if Widget.Panel_ListGuide then
      Widget.Panel_ListGuide:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    end
    Widget:PlayAnimation(Widget.Anim_SubTask_Finished_Flash)
  else
    Widget:PlayAnimation(Widget.Anim_SubTask_Update_Flash)
  end
end

function lt_CSM_TN_EntryController_Task:OnEntryInitialized(DelegateID, Index, Widget)
  if self.TaskFailedInfo and self.TaskFailedInfo.TaskID == self.CurShowTaskID and self.TaskFailedInfo.ActionTransID then
    Widget.Text_Distance:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget.Panel_Finish:SetVisibility(UE.ESlateVisibility.Hidden)
    Widget.Panel_ListGuide:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget.Text_ActionName:SetText(_SP.RichTextUtil.TryRichTextConversation(_SP.MultiLanguageManager:GetLanguageTransData(self.TaskFailedInfo.ActionTransID)))
    Widget.Text_ActionName_1:SetText(_SP.RichTextUtil.TryRichTextConversation(_SP.MultiLanguageManager:GetLanguageTransData(self.TaskFailedInfo.ActionTransID)))
    Widget.Text_ActionNecessary:SetVisibility(UE.ESlateVisibility.Collapsed)
    Widget.Text_ActionNecessary_1:SetVisibility(UE.ESlateVisibility.Collapsed)
    return
  end
  local TargetInfo = self.RealShowTargetList[Index + 1]
  if not TargetInfo then
    return
  end
  local ActionUIConfig = self.TaskNavSystem:GetActionDesireUIConfig(TargetInfo.DisplayActionID)
  Widget:StopAnimation(Widget.Anim_SubTask_Finished_Flash)
  Widget:StopAnimation(Widget.Anim_SubTask_Update_Flash)
  if Widget.HorizontalBox_0 then
    Widget.HorizontalBox_0:SetRenderOpacity(1)
  end
  Widget.Panel_Finish:SetVisibility(UE.ESlateVisibility.Hidden)
  self:RefreshTargetEntryWidgetText(Widget, TargetInfo)
  if Widget.Text_ActionNecessary then
    if ActionUIConfig and ActionUIConfig.bShowAsOptional then
      Widget.Text_ActionNecessary:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      Widget.Text_ActionNecessary_1:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    else
      Widget.Text_ActionNecessary:SetVisibility(UE.ESlateVisibility.Collapsed)
      Widget.Text_ActionNecessary_1:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
    Widget.Text_ActionNecessary:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1500100969))
    Widget.Text_ActionNecessary_1:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1500100969))
  end
  Widget.Text_Distance:SetVisibility(UE.ESlateVisibility.Collapsed)
  if TargetInfo.bIsFinished and not self:IsNoPlayRefreshAnimation(self.CurStepID) then
    if Widget.Panel_ListGuide then
      Widget.Panel_ListGuide:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    end
    Widget:PlayAnimation(Widget.Anim_SubTask_Finished_Flash, Widget.Anim_SubTask_Finished_Flash:GetEndTime())
  else
    if Widget.Panel_ListGuide then
      Widget.Panel_ListGuide:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
    if TargetInfo.bShowDistance and self.CurTargetDistanceInfoMap[Index + 1] then
      Widget.Text_Distance:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    end
  end
end

function lt_CSM_TN_EntryController_Task:GetTargetEntryWidgetByIndex(TargetIndex)
  if not TargetIndex or not self.RealShowTargetList[TargetIndex] then
    return nil
  end
  return self.WidgetBP.UniFallView:GetEntryWidgetFromItem(TargetIndex - 1)
end

function lt_CSM_TN_EntryController_Task:StartCarousel()
  if not self.bInCarousel then
    self.bInCarousel = true
    self:AddAnimationEvent(self.EAnimationEventType.ChangeTask)
    self.Timer_Carousel:Reset()
    self.Timer_Carousel:Start(true, self.TimeOfCarousel)
    _SP.Logger.Log("lt_CSM_TN_EntryController_Task:Start Carousel")
  end
end

function lt_CSM_TN_EntryController_Task:RemoveTaskFromCarousel()
  if not self.bInCarousel then
    return
  end
  table.remove(self.TaskIDList_Carousel, 1)
  if 0 == #self.TaskIDList_Carousel and self.CurShowTaskID == self.TaskNavSystem:GetCurTrackTaskID() then
    self:StopCarousel()
  end
end

function lt_CSM_TN_EntryController_Task:StopCarousel()
  if self.bInCarousel then
    self.TaskIDList_Carousel = {}
    self.bInCarousel = false
    self.Timer_Carousel:Reset()
    self.NewTaskMap = {}
    _SP.Logger.Log("lt_CSM_TN_EntryController_Task:Stop Carousel")
    self:UpdateCurOperationTip()
  end
end

function lt_CSM_TN_EntryController_Task:DisplayNextTaskOnCarousel()
  if 0 == #self.TaskIDList_Carousel then
    self:StopCarousel()
  end
  local NextShowTaskID = self:GetNextTrackTask()
  if self.ParentSubModule:IsStepTargetExistByTaskID(self.TaskType, NextShowTaskID) then
    self:AddAnimationEvent(self.EAnimationEventType.ChangeTask)
  else
    table.remove(self.TaskIDList_Carousel, 1)
    if #self.TaskIDList_Carousel > 0 then
      self:DisplayNextTaskOnCarousel()
    else
      self:StopCarousel()
    end
  end
end

function lt_CSM_TN_EntryController_Task:AddAnimationEvent(AnimationEventType)
  _SP.Logger.Log("lt_CSM_TN_EntryController_Task:AddAnimationEvent " .. tostring(AnimationEventType))
  if self.CurAnimationEventType == self.EAnimationEventType.None and 0 == #self.WaitingAnimationEventList then
    self.WaitingAnimationEventList[#self.WaitingAnimationEventList + 1] = AnimationEventType
    if self.ParentController.bIsShow then
      self.bShouldStartAnimationEvent = false
      self:DoAnimationEvent()
    elseif AnimationEventType == self.EAnimationEventType.ChangeStep then
      self.bShouldStartAnimationEvent = false
      self:DoAnimationEvent()
    else
      self.bShouldStartAnimationEvent = true
    end
  else
    local LastAnimationEvent = self.WaitingAnimationEventList[#self.WaitingAnimationEventList]
    if LastAnimationEvent then
      local LastPriority = self.AnimationEventPriority[LastAnimationEvent]
      local NewPriority = self.AnimationEventPriority[AnimationEventType]
      if LastPriority > NewPriority or LastAnimationEvent == AnimationEventType then
        return false
      end
    end
    if not self.ParentController.bIsShow and LastAnimationEvent == self.EAnimationEventType.StepTargetFinish and AnimationEventType == self.EAnimationEventType.ChangeStep then
      table.remove(self.WaitingAnimationEventList, #self.WaitingAnimationEventList)
    end
    self.WaitingAnimationEventList[#self.WaitingAnimationEventList + 1] = AnimationEventType
    if not self.ParentController.bIsShow and self.CurAnimationEventType == self.EAnimationEventType.None and AnimationEventType == self.EAnimationEventType.ChangeStep then
      self:DoAnimationEvent()
    end
  end
  _SP.Logger.Log("lt_CSM_TN_EntryController_Task:AddAnimationEvent Success " .. tostring(AnimationEventType))
  return true
end

function lt_CSM_TN_EntryController_Task:DoAnimationEvent()
  self.CurAnimationEventType = self.WaitingAnimationEventList[1] or self.EAnimationEventType.None
  table.remove(self.WaitingAnimationEventList, 1)
  if self.CurAnimationEventType == self.EAnimationEventType.None then
    return
  end
  _SP.Logger.LogWithGFrameNumber("lt_CSM_TN_EntryController_Task:DoAnimationEvent EventType %s", tostring(self.CurAnimationEventType))
  if not self.ParentController.bIsShow then
    if self.CurAnimationEventType == self.EAnimationEventType.ChangeTask then
      self:SetCurShowTask(self:GetNextTrackTask())
    elseif self.CurAnimationEventType == self.EAnimationEventType.StepTargetFinish then
      self:UpdateTaskInfo()
    elseif self.CurAnimationEventType == self.EAnimationEventType.ChangeStep and self:IsCurStepShouldDisplay() then
      self:UpdateTaskInfo()
    end
    self:EndCurAnimationEvent()
    return
  end
  local bIsValid = true
  local AnimationTime = 0
  if self.CurAnimationEventType == self.EAnimationEventType.ChangeTask then
    if self.CurShowTaskID then
      local NextTrackTask = self:GetNextTrackTask()
      if NextTrackTask == self.CurShowTaskID then
        _SP.Logger.Log("lt_CSM_TN_EntryController_Task:DoAnimationEvent ChangeTask Failed,TaskID is", NextTrackTask)
        if self.bInCarousel then
          self:RemoveTaskFromCarousel()
        end
        self:EndCurAnimationEvent()
        return
      end
      if NextTrackTask then
        AnimationTime = 1.2
      end
      self.WidgetBP:StopAnimation(self.WidgetBP.Anim_TaskDisplay_TaskRefresh)
      self.WidgetBP:StopAnimation(self.WidgetBP.Anim_TaskDisplay_In)
      self:PlayAnimation("Anim_TaskDisplay_Out")
      self.OnAnimationPlay_TaskDisplayOut:ExecuteIfBind(self.TaskType)
    else
      self:SetCurShowTask(self:GetNextTrackTask())
    end
    if self.WidgetBP.Panel_Track then
      self.WidgetBP.Panel_Track:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  elseif self.CurAnimationEventType == self.EAnimationEventType.ChangeStep then
    if self:IsCurStepShouldDisplay() then
      _SP.Logger.Log("lt_CSM_TN_EntryController_Task:DoAnimationEvent ChangeStep", self:GetDesireStepID())
      if self.CurShowTaskID and self.FailedTaskMap[self.CurShowTaskID] then
        self.FailedTaskMap[self.CurShowTaskID] = nil
        self:SetCurShowTask(self.CurShowTaskID, true)
      elseif self:GetDesireStepID() == self.CurStepID then
        bIsValid = false
      else
        self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_TaskDisplay_TaskRefresh)
        self:UpdateStepTargetInfo()
      end
    else
      bIsValid = false
    end
  elseif self.CurAnimationEventType == self.EAnimationEventType.TaskFailed then
    if self.WidgetBP.Panel_Track then
      self.WidgetBP.Panel_Track:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
    self:PlayAnimation("Anim_Task_Failed_Flash")
    self.OnAnimationPlay_TaskFailed:ExecuteIfBind(self.TaskType)
    self:TrySetTaskFailedCountdownView()
  elseif self.CurAnimationEventType == self.EAnimationEventType.StepTargetFinish then
    local bIsPlayAnimation = false
    for _, TargetIndex in ipairs(self.WaitingPlayAnimationFinishedTargetIndexList) do
      local TargetInfo = self.RealShowTargetList[TargetIndex]
      local Widget = self:GetTargetEntryWidgetByIndex(TargetIndex)
      if Widget and TargetInfo then
        self:RefreshTargetEntryWidgetText(Widget, TargetInfo)
        self:ApplyTargetFinishedState(Widget, true)
        self:PlayTargetEntryFlash(Widget, true)
        bIsPlayAnimation = true
      end
    end
    self.WaitingPlayAnimationFinishedTargetIndexList = {}
    for _, TargetIndex in ipairs(self.WaitingPlayAnimationProgressTargetIndexList) do
      local TargetInfo = self.RealShowTargetList[TargetIndex]
      local Widget = self:GetTargetEntryWidgetByIndex(TargetIndex)
      if Widget and TargetInfo then
        self:RefreshTargetEntryWidgetText(Widget, TargetInfo)
        self:PlayTargetEntryFlash(Widget, false)
        bIsPlayAnimation = true
      end
    end
    self.WaitingPlayAnimationProgressTargetIndexList = {}
    if not bIsPlayAnimation then
      bIsValid = false
    elseif self.CurShowTaskID and self.TaskNavSystem:IsTaskFinished(self.CurShowTaskID) then
      self:PlayTaskSucceedAnimation()
    end
  elseif self.CurAnimationEventType == self.EAnimationEventType.TaskSucceed then
    if self.CurShowTaskID and self.TaskNavSystem:IsTaskFinished(self.CurShowTaskID) then
      self:PlayTaskSucceedAnimation()
    else
      bIsValid = false
    end
  end
  if bIsValid then
    self.Timer_AnimationEvent:Reset()
    local Time = self.TimeMap_AnimationEvent[self.CurAnimationEventType]
    if AnimationTime > 0 then
      Time = AnimationTime
    end
    self.Timer_AnimationEvent:Start(false, Time)
  else
    self:EndCurAnimationEvent()
  end
end

function lt_CSM_TN_EntryController_Task:EndCurAnimationEvent()
  if #self.WaitingAnimationEventList > 0 then
    self:DoAnimationEvent()
  else
    self.CurAnimationEventType = self.EAnimationEventType.None
  end
end

function lt_CSM_TN_EntryController_Task:StatTimerEndCurAnimationEvent()
  self.Timer_EndCurAnimationEvent:Reset()
  self.Timer_EndCurAnimationEvent:Start(false, self.TimeOfEndCurAnimationEvent)
end

function lt_CSM_TN_EntryController_Task:ClearAnimationEvent()
  self.Timer_AnimationEvent:Reset()
  self.Timer_EndCurAnimationEvent:Reset()
  self.CurAnimationEventType = self.EAnimationEventType.None
  self.WaitingAnimationEventList = {}
end

function lt_CSM_TN_EntryController_Task:SetCurShowTask(TaskID, bForce)
  if self.CurShowTaskID == TaskID and not bForce then
    return
  end
  self.CurStepID = nil
  self.CurActionIDList = {}
  self.TaskFailedInfo = nil
  if TaskID then
    if self.ParentSubModule:IsStepTargetExistByTaskID(self.TaskType, TaskID) then
      self.CurShowTaskID = TaskID
      self:UpdateTaskInfo()
      self.ParentController:SetWidgetLuaBindingValue(self.VM_Vis, UE.ESlateVisibility.SelfHitTestInvisible)
      self.WidgetBP:StopAnimation(self.WidgetBP.Anim_Task_Finished_FlashOut)
      self.WidgetBP:StopAnimation(self.WidgetBP.Anim_TaskDisplay_TaskRefresh)
      self:StopAnimation("Anim_Task_Failed_Flash")
      self:StopAnimation("Anim_TaskDisplay_Out")
      self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_TaskDisplay_In)
      self.WidgetBP:PlayAnimation(self.WidgetBP.Task_Loop, 0, 0)
      self.OnAnimationPlay_TaskDisplayIn:ExecuteIfBind(self.TaskType)
      if self.TaskType == _SP.DataManager.DataEnumTypeConfig.EGameTaskType.QuestMain then
        self.TaskNavUISystem:TryPlayTaskStartAnim(TaskID)
      end
      if self.NewTaskMap[self.CurShowTaskID] then
        self.ParentController:SetWidgetLuaBindingValue("Panel_Task_New_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
        self.NewTaskMap[self.CurShowTaskID] = nil
      else
        self.ParentController:SetWidgetLuaBindingValue("Panel_Task_New_Visibility", UE.ESlateVisibility.Collapsed)
      end
      if self.bInCarousel then
        self:RemoveTaskFromCarousel()
      end
      self:UpdateCurOperationTip()
    else
      _SP.Logger.Log("lt_CSM_TN_EntryController_Task:SetCurShowTask TaskType is %s, TaskID is %s, but not exist in StepTargetMap", self.TaskType, TaskID)
    end
  else
    self.CurShowTaskID = nil
    self.ParentController:SetWidgetLuaBindingValue(self.VM_Vis, UE.ESlateVisibility.Collapsed)
  end
  _SP.Logger.LogWithGFrameNumber("lt_CSM_TN_EntryController_Task:SetCurShowTask TaskType is %s, TaskID is %s", self.TaskType, self.CurShowTaskID)
  self.OnShowTaskChanged:ExecuteIfBind(self.TaskType, self.CurShowTaskID)
end

function lt_CSM_TN_EntryController_Task:OnLanguageChanged()
  if self.CurShowTaskID then
    self.WidgetBP.UniFallView:ResetAllItems()
    self.ViewModel:SetWidgetLuaBindingLocalizedTextNoControllerID("StaticText_NavTip", 1500100743)
  end
end

function lt_CSM_TN_EntryController_Task:PlayAnimation(_AnimationName, _StartAtTime, _NumLoopsToPlay, _PlayMode, _PlaybackSpeed, _bRestoreState)
  local args = {
    WidgetBP = self.WidgetBP,
    AnimationName = _AnimationName or "",
    LuaObject = self,
    Callback = self[_AnimationName .. "_OnAnimationEnd"],
    AnimationParams = {
      StartAtTime = _StartAtTime or 0,
      NumLoopsToPlay = _NumLoopsToPlay or 1,
      PlayMode = _PlayMode or 0,
      RestoreState = _bRestoreState or false,
      PlaybackSpeed = 1
    }
  }
  return self:PlayUserWidgetAnimation(args)
end

function lt_CSM_TN_EntryController_Task:PlayUserWidgetAnimation(args)
  return self.ParentController:PlayUserWidgetAnimation_ReceiveEndByTimer(args)
end

function lt_CSM_TN_EntryController_Task:StopUserWidgetAnimation(WidgetBP, AnimationName)
  self.ParentController:StopUserWidgetAnimation(WidgetBP, AnimationName)
end

function lt_CSM_TN_EntryController_Task:StopAnimation(AnimationName)
  self.ParentController:StopUserWidgetAnimation(self.WidgetBP, AnimationName)
end

function lt_CSM_TN_EntryController_Task:UpdateTaskInfo()
  if self.CurShowTaskID then
    local TaskUIConfig = self.TaskNavSystem:GetTaskUIConfig(self.CurShowTaskID)
    if not TaskUIConfig then
      return
    end
    local IconPath = ""
    if self.TaskType == _SP.DataManager.DataEnumTypeConfig.EGameTaskType.QuestMain then
      local TaskTypeConfig = self.TaskNavSystem:GetTaskTypeConfig(TaskUIConfig.task_type)
      if TaskTypeConfig then
        IconPath = TaskTypeConfig.task_type_icon or IconPath
      end
    elseif self.TaskType == _SP.DataManager.DataEnumTypeConfig.EGameTaskType.POIQuest then
      local TaskTypeConfig = self.TaskNavSystem:GetTaskTypeConfig(_SP.DataManager.DataEnumTypeConfig.GameTaskType.POITask)
      IconPath = TaskTypeConfig and TaskTypeConfig.task_type_icon or IconPath
    end
    self.ParentController:LoadIcon(IconPath, self, self.OnTaskTypeNavIconLoaded, self.CurShowTaskID)
    self.ParentController:SetWidgetLuaBindingLocalizedText(self.VM_TaskName, TaskUIConfig.task_name)
    self:UpdateStepTargetInfo()
  end
end

function lt_CSM_TN_EntryController_Task:UpdateStepTargetInfo(bNoAnimation)
  if not self.CurShowTaskID then
    return
  end
  self.WaitingPlayAnimationProgressTargetIndexList = {}
  self.WaitingPlayAnimationFinishedTargetIndexList = {}
  self.CurStepID = self.TaskNavSystem:GetTaskCurStepID(self.CurShowTaskID)
  local PrevRealShowTargetCount = #self.RealShowTargetList
  self.RealShowTargetList = {}
  self.CurTargetDistanceInfoMap = {}
  local StepTargetInfoList = self.ParentSubModule:GetStepTargetInfoList(self.TaskType, self.CurStepID) or {}
  if StepTargetInfoList then
    for TargetIndex, TargetInfo in ipairs(StepTargetInfoList) do
      self.RealShowTargetList[TargetIndex] = TargetInfo
      local ActionUIConfig = self.TaskNavSystem:GetActionDesireUIConfig(TargetInfo.DisplayActionID)
      if ActionUIConfig and ActionUIConfig.nav_point and not ActionUIConfig.bHideDistance then
        local ParamArr = _SP.SPUtil.split(ActionUIConfig.nav_point, ",")
        if nil ~= ParamArr and 3 == #ParamArr then
          local x, y, z = tonumber(ParamArr[1]), tonumber(ParamArr[2]), tonumber(ParamArr[3])
          if x and y and z then
            local Info = {}
            if ActionUIConfig.NavRange then
              Info.NavRange = ActionUIConfig.NavRange / 100
            end
            Info.TargetPos = _SP.BaseType.FVector:new(x, y, z)
            self.CurTargetDistanceInfoMap[TargetIndex] = Info
          end
        end
      end
    end
  end
  if bNoAnimation and PrevRealShowTargetCount == #self.RealShowTargetList then
    for index = 1, #self.RealShowTargetList do
      local WidgetIndex = index - 1
      local Widget = self.WidgetBP.UniFallView:GetEntryWidgetFromItem(WidgetIndex)
      if Widget then
        self:OnEntryInitialized(0, WidgetIndex, Widget)
      end
    end
  else
    self.WidgetBP.UniFallView:BP_ResetItems(#self.RealShowTargetList)
  end
  self:UpdateCurOperationTip()
end

function lt_CSM_TN_EntryController_Task:OnTaskTypeNavIconLoaded(Image, TaskID)
  if self.WidgetBP and self.WidgetBP.Img_Task and TaskID == self.CurShowTaskID then
    self.WidgetBP.Img_Task:SetBrushFromTexture(Image)
  end
end

function lt_CSM_TN_EntryController_Task:IsCurStepShouldDisplay()
  if not self.CurShowTaskID then
    return false
  end
  return self.ParentSubModule:IsStepTargetExistByTaskID(self.TaskType, self.CurShowTaskID)
end

function lt_CSM_TN_EntryController_Task:GetDesireStepID()
  return self.TaskNavSystem:GetTaskCurStepID(self.CurShowTaskID)
end

function lt_CSM_TN_EntryController_Task:TrackingTask()
  if self.CurShowTaskID then
    self:StopCarousel()
    self.TaskNavSystem:TrySetCurTrackTask(self.CurShowTaskID)
  end
end

function lt_CSM_TN_EntryController_Task:Anim_TaskDisplay_In_OnAnimationEnd()
end

function lt_CSM_TN_EntryController_Task:Anim_TaskDisplay_Out_OnAnimationEnd()
  local NextShowTaskID = self:GetNextTrackTask()
  self:SetCurShowTask(NextShowTaskID, true)
end

function lt_CSM_TN_EntryController_Task:GetNextTrackTask()
  if self.bInCarousel then
    return self.TaskIDList_Carousel[1]
  else
    return self.TaskNavSystem:GetCurTrackTaskID()
  end
end

function lt_CSM_TN_EntryController_Task:PlayTaskSucceedAnimation()
  if self.WidgetBP:IsAnimationPlaying(self.WidgetBP.Anim_Task_Finished_FlashOut) then
    return
  end
  if self.CurShowTaskID == nil or not self.TaskNavSystem:IsTaskFinished(self.CurShowTaskID) then
    return
  end
  if self.WidgetBP.Panel_Track then
    self.WidgetBP.Panel_Track:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  self.WidgetBP:PlayAnimation(self.WidgetBP.Anim_Task_Finished_FlashOut)
  self.OnAnimationPlay_TaskFinished:ExecuteIfBind(self.TaskType)
end

function lt_CSM_TN_EntryController_Task:Anim_Task_Failed_Flash_OnAnimationEnd()
  if self:GetCurOperationType() == self.SubModuleConfig.ETaskOperationType.ResetTask then
    self:UpdateTaskTitle_TaskFailedCountdown()
  end
end

function lt_CSM_TN_EntryController_Task:Anim_TaskDisplay_TaskRefresh_OnAnimationEnd()
end

function lt_CSM_TN_EntryController_Task:CanResetPuzzle()
  if not self.CurShowTaskID or not self.CurStepID then
    return false
  end
  if self.TaskType == _SP.DataManager.DataEnumTypeConfig.EGameTaskType.POIQuest then
    local StepUIConfig_POI = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_TaskStepUITable_POI, self.CurStepID)
    if StepUIConfig_POI then
      return StepUIConfig_POI.bShowReset
    end
  else
    local StepUIConfig = self.TaskNavSystem:GetStepUIConfig(self.CurStepID)
    if StepUIConfig then
      return StepUIConfig.bShowReset or false
    end
  end
  return false
end

function lt_CSM_TN_EntryController_Task:ResetPuzzle()
  if not self:CanResetPuzzle() then
    return
  end
  if self.Timer_ClickButtonInterval:IsStart() then
    return
  end
  self.Timer_ClickButtonInterval:Start(false, self.ClickButtonInterval)
  local PuzzleModule = self.ParentController:GetOtherSubModule("PuzzleModule")
  if PuzzleModule then
    if self.ParentSubModule then
      self.ParentSubModule:OnClickTaskResetPuzzle(self.TaskType, self.CurShowTaskID)
    end
    PuzzleModule:ResetCurrentPuzzle()
    _SP.Logger.Log("lt_CSM_TN_EntryController_Task:ResetPuzzle")
  end
end

function lt_CSM_TN_EntryController_Task:OnClickButtonIntervalEnd()
end

function lt_CSM_TN_EntryController_Task:ResetTask()
  if not self.TaskInfoSystem then
    return
  end
  if not self.TaskFailedInfo then
    local ResetTaskPuzzleID = self:GetResetTaskPuzzleID()
    if ResetTaskPuzzleID then
      self.TaskInfoSystem:ChangeTaskPuzzleToFailed(self.TaskType, self.CurShowTaskID, ResetTaskPuzzleID)
    end
  elseif self.ParentSubModule then
    self.ParentSubModule:OnClickTaskResetPuzzle(self.TaskType, self.CurShowTaskID)
  end
end

function lt_CSM_TN_EntryController_Task:CheckActionDistance()
  for TargetIndex, TargetInfo in pairs(self.RealShowTargetList) do
    local ActionDistanceInfo = self.CurTargetDistanceInfoMap[TargetIndex]
    if ActionDistanceInfo then
      local Widget = self:GetTargetEntryWidgetByIndex(TargetIndex)
      if Widget then
        local Distance = self.ParentSubModule:GetNavDistanceByActionID(self.TaskType == _SP.DataManager.DataEnumTypeConfig.EGameTaskType.POIQuest, TargetInfo.DisplayActionID, ActionDistanceInfo.TargetPos)
        if ActionDistanceInfo.NavRange and Distance < ActionDistanceInfo.NavRange then
          Widget.Text_Distance:SetText(_SP.MultiLanguageManager:GetLanguageTransData(1000012172))
        else
          Widget.Text_Distance:SetText(tostring(Distance) .. "m")
        end
      end
    end
  end
end

function lt_CSM_TN_EntryController_Task:UpdateCurOperationTip()
  self.WidgetBP.UMG_InputPrompt:WBPSetLongPress(false)
  local CurOperationType = self:GetCurOperationType()
  self.ParentController:SetWidgetLuaBindingValue(self.VM_Operation_Vis, UE.ESlateVisibility.SelfHitTestInvisible)
  if CurOperationType == self.SubModuleConfig.ETaskOperationType.None then
    self.ParentController:SetWidgetLuaBindingValue(self.VM_Operation_Vis, UE.ESlateVisibility.Hidden)
    self.ParentController:SetWidgetLuaBindingValue(self.VM_UMG_InputPrompt_WBPText, "")
  elseif CurOperationType == self.SubModuleConfig.ETaskOperationType.TrackTask then
    self.ParentController:SetWidgetLuaBindingLocalizedText(self.VM_Operation_Text, 1510001023, _SP.LocalizeUtil.LocalizeMark(0), 1500100743)
    self.ParentController:SetWidgetLuaBindingValue(self.VM_UMG_InputPrompt_WBPText, "<RickTextImage_Input Key=\"TrackingTask\"/>")
  elseif CurOperationType == self.SubModuleConfig.ETaskOperationType.ResetPuzzle then
    self.WidgetBP.UMG_InputPrompt:WBPSetLongPress(true)
    self.ParentController:SetWidgetLuaBindingLocalizedText(self.VM_Operation_Text, 1510001023, _SP.LocalizeUtil.LocalizeMark(0), 1820100022)
    self.ParentController:SetWidgetLuaBindingValue(self.VM_UMG_InputPrompt_WBPText, "<RickTextImage_Input Key=\"POIReset\"/>")
  elseif CurOperationType == self.SubModuleConfig.ETaskOperationType.OpenSystem then
    _SP.UIManager.RichTextReParser:CleanCachedText(self.ParentController.ViewModel.ViewModelID, self.ParentController.ControllerID, self.VM_Operation_Text)
    local StepUIConfig = self.TaskNavSystem:GetStepUIConfig(self.CurStepID)
    if StepUIConfig then
      self.ParentController:SetWidgetLuaBindingLocalizedText(self.VM_Operation_Text, 1510001023, _SP.LocalizeUtil.LocalizeMark(0), StepUIConfig.OperationText)
    end
    self.ParentController:SetWidgetLuaBindingValue(self.VM_UMG_InputPrompt_WBPText, "<RickTextImage_Input Key=\"TrackingTask\"/>")
  elseif CurOperationType == self.SubModuleConfig.ETaskOperationType.ResetTask then
    self.WidgetBP.UMG_InputPrompt:WBPSetLongPress(true)
    self.ParentController:SetWidgetLuaBindingValue(self.VM_UMG_InputPrompt_WBPText, "<RickTextImage_Input Key=\"POIReset\"/>")
    self.ParentController:SetWidgetLuaBindingLocalizedText(self.VM_Operation_Text, 1820500059, nil, "")
  end
end

function lt_CSM_TN_EntryController_Task:GetCurOperationType()
  if not self.CurShowTaskID then
    return self.SubModuleConfig.ETaskOperationType.None
  end
  if self.TaskType == _SP.DataManager.DataEnumTypeConfig.EGameTaskType.QuestMain then
    if not self.ParentSubModule:CanSwitchTrackTask() then
      return self.SubModuleConfig.ETaskOperationType.None
    end
    if self.bInCarousel then
      return self.SubModuleConfig.ETaskOperationType.TrackTask
    end
    if self:CanResetPuzzle() and not self:CanResetTask() then
      return self.SubModuleConfig.ETaskOperationType.ResetPuzzle
    end
    local StepUIConfig = self.TaskNavSystem:GetStepUIConfig(self.CurStepID)
    if StepUIConfig and StepUIConfig.OperationText then
      return self.SubModuleConfig.ETaskOperationType.OpenSystem
    end
  elseif self.TaskType == _SP.DataManager.DataEnumTypeConfig.EGameTaskType.POIQuest and self:CanResetPuzzle() and not self:CanResetTask() then
    return self.SubModuleConfig.ETaskOperationType.ResetPuzzle
  end
  if self.CurShowTaskID and self:CanResetTask() then
    return self.SubModuleConfig.ETaskOperationType.ResetTask
  end
  return self.SubModuleConfig.ETaskOperationType.None
end

function lt_CSM_TN_EntryController_Task:Button_Operation_OnButtonClicked()
  local CurOperationType = self:GetCurOperationType()
  if CurOperationType == self.SubModuleConfig.ETaskOperationType.None then
    self:PlayPointsAnimation()
  elseif CurOperationType == self.SubModuleConfig.ETaskOperationType.TrackTask then
    self:TrackingTask()
  elseif CurOperationType == self.SubModuleConfig.ETaskOperationType.ResetPuzzle then
    self:ResetPuzzle()
  elseif CurOperationType == self.SubModuleConfig.ETaskOperationType.OpenSystem then
    local StepUIConfig = self.TaskNavSystem:GetStepUIConfig(self.CurStepID)
    if StepUIConfig and StepUIConfig.JumpID then
      _SP.SystemFunctionController:ExecuteSystemJump(StepUIConfig.JumpID, _SP.SystemFunctionController.Config.SwitchReason.UserOperation)
    end
  elseif CurOperationType == self.SubModuleConfig.ETaskOperationType.ResetTask then
    self:ResetTask()
  end
end

function lt_CSM_TN_EntryController_Task:PlayPointsAnimation()
  if self.NavigationUISystem then
    self.NavigationUISystem:PlayPointsAnim()
  end
end

function lt_CSM_TN_EntryController_Task:SetButtonProgress(Progress)
  if Progress <= 0 then
    if self.WidgetBP.UMG_InputPrompt then
      self.WidgetBP.UMG_InputPrompt:WBPProcessHold(Progress)
    end
  elseif Progress > 0 and self.WidgetBP.UMG_InputPrompt then
    self.WidgetBP.UMG_InputPrompt:WBPProcessHold(Progress)
  end
end

function lt_CSM_TN_EntryController_Task:OnEnterValidAreaStateChanged(TaskID)
  if not TaskID or TaskID ~= self.CurShowTaskID then
    return
  end
  self:UpdateStepTargetInfo()
end

function lt_CSM_TN_EntryController_Task:IsNoPlayRefreshAnimation(StepID)
  if not StepID then
    return false
  end
  local StepUIConfig = self.TaskNavSystem:GetStepUIConfig(StepID)
  if StepUIConfig and StepUIConfig.bNoPlayRefreshAnimation then
    return true
  end
  return false
end

function lt_CSM_TN_EntryController_Task:OnTaskFailCountdownStart(TaskType, TaskID, Second)
  if self.TaskType ~= TaskType or self.CurShowTaskID ~= TaskID then
    return
  end
  if self.TaskFailedInfo then
    self.ParentController:SetWidgetLuaBindingLocalizedText(self.VM_Operation_Text, 1820500059, nil, "(" .. tostring(Second) .. "s)")
    _SP.Logger.Log("lt_CSM_TN_EntryController_Task:OnTaskFailCountdownStart", TaskType, TaskID, Second)
  end
end

function lt_CSM_TN_EntryController_Task:OnTaskFailCountdownUpdate(TaskType, TaskID, Second)
  if self.TaskType ~= TaskType or self.CurShowTaskID ~= TaskID then
    return
  end
  if self.TaskFailedInfo then
    self.ParentController:SetWidgetLuaBindingLocalizedText(self.VM_Operation_Text, 1820500059, nil, "(" .. tostring(Second) .. "s)")
  end
end

function lt_CSM_TN_EntryController_Task:OnTaskFailCountdownEnd(TaskType, TaskID)
  if self.TaskType ~= TaskType or self.CurShowTaskID ~= TaskID then
    return
  end
  if self.TaskFailedInfo then
    self.ParentController:SetWidgetLuaBindingLocalizedText(self.VM_Operation_Text, 1820500059, nil, "(" .. tostring(0) .. "s)")
  end
  _SP.Logger.Log("lt_CSM_TN_EntryController_Task:OnTaskFailCountdownEnd", TaskType, TaskID)
end

function lt_CSM_TN_EntryController_Task:CanResetTask()
  return self:GetResetTaskPuzzleID() ~= nil
end

function lt_CSM_TN_EntryController_Task:GetResetTaskPuzzleID()
  local StepUIConfig = self.TaskNavSystem:GetStepUIConfig(self.CurStepID)
  if StepUIConfig and StepUIConfig.ResetTaskPuzzleID then
    return StepUIConfig.ResetTaskPuzzleID
  end
  return nil
end

function lt_CSM_TN_EntryController_Task:TrySetTaskFailedCountdownView()
  if self:GetCurOperationType() == self.SubModuleConfig.ETaskOperationType.ResetTask then
    self.TaskFailedInfo = {
      TaskID = self.CurShowTaskID,
      ActionTransID = 1820500056
    }
    self.WaitingPlayAnimationProgressTargetIndexList = {}
    self.WaitingPlayAnimationFinishedTargetIndexList = {}
    self.CurActionIDList = {}
    self.CurTargetDistanceInfoMap = {}
    self.RealShowTargetList = {}
    self.WidgetBP.UniFallView:BP_ResetItems(1)
  end
end

function lt_CSM_TN_EntryController_Task:UpdateTaskTitle_TaskFailedCountdown()
  local TaskUIConfig = self.TaskNavSystem:GetTaskUIConfig(self.CurShowTaskID)
  if not TaskUIConfig then
    return
  end
  self.ParentController:SetWidgetLuaBindingLocalizedText(self.VM_TaskName, 1820500057, _SP.LocalizeUtil.LocalizeMark(0), TaskUIConfig.task_name)
  self.TaskFailedInfo = {
    TaskID = self.CurShowTaskID,
    ActionTransID = 1820500058
  }
  self.WidgetBP.UniFallView:BP_ResetItems(1)
end

function lt_CSM_TN_EntryController_Task:EnterCompactMode()
  self.bIsEnterCompactMode = true
  self.WidgetBP:StopAnimation(self.WidgetBP.Compactmode_Out)
  self:PlayAnimation("Compactmode_In")
  if self.WidgetBP.UniFallView then
    self.WidgetBP.UniFallView:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  if self.WidgetBP.Overlay_Operation then
    self.WidgetBP.Overlay_Operation:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
  _SP.Logger.Log("lt_CSM_TN_EntryController_Task:EnterCompactMode")
end

function lt_CSM_TN_EntryController_Task:ExitCompactMode()
  if self.bIsEnterCompactMode == true then
    self:StopAnimation("Compactmode_In")
    self.WidgetBP:StopAnimation(self.WidgetBP.Compactmode_Loop)
    self.WidgetBP:PlayAnimation(self.WidgetBP.Compactmode_Out)
    if self.WidgetBP.UniFallView then
      self.WidgetBP.UniFallView:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    end
    if self.WidgetBP.Overlay_Operation then
      self.WidgetBP.Overlay_Operation:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    end
    _SP.Logger.Log("lt_CSM_TN_EntryController_Task:ExitCompactMode")
  end
  self.bIsEnterCompactMode = false
end

function lt_CSM_TN_EntryController_Task:Compactmode_In_OnAnimationEnd()
  self.WidgetBP:PlayAnimation(self.WidgetBP.Compactmode_Loop, 0, 0)
end

return lt_CSM_TN_EntryController_Task
