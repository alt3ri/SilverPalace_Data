local c_UMG_TaskDisplay_area_New = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_TaskDisplay_area_New:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Panel_Task_New_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Task_QuestMain_TextBlock_TaskTitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Task_QuestMain_SizeBox_Operation_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Task_QuestMain_RichText_Operation_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Task_QuestMain_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Task_POI_TextBlock_TaskTitle_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Task_POI_SizeBox_Operation_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Task_POI_RichText_Operation_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Task_POI_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Text_Task_New_Text = _SP.CommonDefine.WidgetLuaBindingType.FText,
    UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Task_QuestMain_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Task_POI_UMG_InputPrompt_WBPText = _SP.CommonDefine.WidgetLuaBindingType.FText,
    Task_POI_ImageProgressBg_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Task_POI_OverlayKeyPressTemp_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Task_QuestMain_ImageArrow_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Task_QuestMain_OverlayKeyPressTemp_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Task_QuestMain_ImageProgressBg_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8,
    Task_POI_ImageArrow_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.WidgetBinding.Text_Task_New_Text = ""
  self.WidgetBinding.Panel_Task_New_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.Task_QuestMain_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.Task_POI_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.Task_QuestMain_UMG_InputPrompt_WBPText = ""
  self.WidgetBinding.Task_POI_UMG_InputPrompt_WBPText = ""
  self.WidgetBinding.Task_QuestMain_ImageArrow_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.Task_POI_ImageArrow_Visibility = UE.ESlateVisibility.Collapsed
  self.WidgetBinding.Task_QuestMain_OverlayKeyPressTemp_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  self.WidgetBinding.Task_POI_OverlayKeyPressTemp_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
  self.WidgetBinding.Task_QuestMain_ImageProgressBg_Visibility = UE.ESlateVisibility.Hidden
  self.WidgetBinding.Task_POI_ImageProgressBg_Visibility = UE.ESlateVisibility.Hidden
  self.ShortPressTime = self.WidgetBP.ShortPressTime or 0.2
  self.LongPressTime = self.WidgetBP.LongPressTime or 0.8
  self.Timer_LongPress = _SP.DeclarationUtil.LuaTimerEvent()
  self.Timer_LongPress:Bind(self, self.OnLongPressEventEnd)
  self:PlayAnimation("ClearTask")
  self.CurTopTaskType = nil
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self:LoadIconAsset()
  self:InitEntryController()
  self.OnInputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
  self.RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  if nil ~= self.RedDotUIModule then
    self.RedDotTaskHandler = self.RedDotUIModule:RegisterRedDotWidget(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.TaskPanel, self.WidgetBP.UMG_Common_RedDot)
  end
end

function c_UMG_TaskDisplay_area_New:OnUnInitialize()
  self.IconLoader:UnInitializeIconLoader()
  self:ResetLongPressProgress()
  if self.OnInputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.OnInputDeviceChangedHandle)
    self.OnInputDeviceChangedHandle = nil
  end
  if nil ~= self.RedDotTaskHandler then
    self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.RedDotTaskHandler)
    self.RedDotTaskHandler = nil
  end
  self:UnInitEntryController()
end

function c_UMG_TaskDisplay_area_New:LoadIconAsset()
  local C_TaskTypeUITable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_TaskTypeUITable)
  local IconList = {}
  if C_TaskTypeUITable then
    for _, Config in pairs(C_TaskTypeUITable) do
      if Config.task_type_icon then
        IconList[#IconList + 1] = Config.task_type_icon
      end
      if Config.optional_task_type_icon then
        IconList[#IconList + 1] = Config.optional_task_type_icon
      end
    end
  end
  self.IconLoader:LoadIconList(IconList, self, self.DoNothing)
end

function c_UMG_TaskDisplay_area_New:DoNothing()
end

function c_UMG_TaskDisplay_area_New:OnShow()
  self:SetWidgetLuaBindingLocalizedText("UMG_InputPrompt_WBPText", 1500100834)
  self:SetWidgetLuaBindingLocalizedText("Text_Task_New_Text", 1520000197)
  local InputSystem = self:GetOtherSubModule("InputSystem")
  if InputSystem then
    InputSystem:BindInputStateAndInputActionForOtherSystem(_SP.DataManager.DataEnumTypeConfig.InputAction.TrackingTask, true, self, self.TrackingTask)
    InputSystem:BindInputStateAndInputActionForOtherSystem(_SP.DataManager.DataEnumTypeConfig.InputAction.POIReset, true, self, self.OnPressPuzzleReset)
    InputSystem:BindInputStateAndInputActionForOtherSystem(_SP.DataManager.DataEnumTypeConfig.InputAction.POIReset, false, self, self.OnReleasePuzzleReset)
  end
  self:ReplayShownTaskEntry(self.EntryController_Task)
  self:ReplayShownTaskEntry(self.EntryController_POI)
end

function c_UMG_TaskDisplay_area_New:ReplayShownTaskEntry(EntryController)
  if not EntryController or not EntryController.CurShowTaskID then
    return
  end
  if EntryController.bShouldStartAnimationEvent then
    return
  end
  if EntryController.CurAnimationEventType ~= EntryController.EAnimationEventType.None then
    return
  end
  EntryController:SetCurShowTask(EntryController.CurShowTaskID, true)
end

function c_UMG_TaskDisplay_area_New:OnHidden()
  local InputSystem = self:GetOtherSubModule("InputSystem")
  if InputSystem then
    InputSystem:UnBindInputStateAndInputActionForOtherSystem(_SP.DataManager.DataEnumTypeConfig.InputAction.TrackingTask, true, self)
    InputSystem:UnBindInputStateAndInputActionForOtherSystem(_SP.DataManager.DataEnumTypeConfig.InputAction.POIReset, true, self)
    InputSystem:UnBindInputStateAndInputActionForOtherSystem(_SP.DataManager.DataEnumTypeConfig.InputAction.POIReset, false, self)
  end
  self:ResetLongPressProgress()
end

function c_UMG_TaskDisplay_area_New:InitEntryController()
  local ViewModelMap_Task = {
    VM_TaskName = "Task_QuestMain_TextBlock_TaskTitle_Text",
    VM_Vis = "Task_QuestMain_Visibility",
    VM_Operation_Vis = "Task_QuestMain_SizeBox_Operation_Visibility",
    VM_Operation_Text = "Task_QuestMain_RichText_Operation_Text",
    VM_UMG_InputPrompt_WBPText = "Task_QuestMain_UMG_InputPrompt_WBPText",
    VM_ImageArrow_Visibility = "Task_QuestMain_ImageArrow_Visibility"
  }
  self.EntryController_Task = _SP.MakeClass("Module/CommonSubModule/SubModule_TaskNav/Controller/EntryController/lt_CSM_TN_EntryController_Task").New(self.ViewModel, self, ViewModelMap_Task, self.WidgetBP.Task_QuestMain, _SP.DataManager.DataEnumTypeConfig.EGameTaskType.QuestMain)
  local ViewModelMap_POI = {
    VM_TaskName = "Task_POI_TextBlock_TaskTitle_Text",
    VM_Vis = "Task_POI_Visibility",
    VM_Operation_Vis = "Task_POI_SizeBox_Operation_Visibility",
    VM_Operation_Text = "Task_POI_RichText_Operation_Text",
    VM_UMG_InputPrompt_WBPText = "Task_POI_UMG_InputPrompt_WBPText",
    VM_ImageArrow_Visibility = "Task_POI_ImageArrow_Visibility"
  }
  self.EntryController_POI = _SP.MakeClass("Module/CommonSubModule/SubModule_TaskNav/Controller/EntryController/lt_CSM_TN_EntryController_Task").New(self.ViewModel, self, ViewModelMap_POI, self.WidgetBP.Task_POI, _SP.DataManager.DataEnumTypeConfig.EGameTaskType.POIQuest)
  if self.EntryController_Task then
    self.EntryController_Task.OnShowTaskChanged:Bind(self, self.OnShowTaskChanged)
    self.EntryController_Task.OnAnimationPlay_TaskDisplayIn:Bind(self, self.OnAnimationPlay_TaskDisplayIn)
    self.EntryController_Task.OnAnimationPlay_TaskDisplayOut:Bind(self, self.OnAnimationPlay_TaskDisplayOut)
    self.EntryController_Task.OnAnimationPlay_TaskFinished:Bind(self, self.OnAnimationPlay_TaskFinished)
    self.EntryController_Task.OnAnimationPlay_TaskFailed:Bind(self, self.OnAnimationPlay_TaskFailed)
  end
  if self.EntryController_POI then
    self.EntryController_POI.OnShowTaskChanged:Bind(self, self.OnShowTaskChanged)
    self.EntryController_POI.OnAnimationPlay_TaskDisplayIn:Bind(self, self.OnAnimationPlay_TaskDisplayIn)
    self.EntryController_POI.OnAnimationPlay_TaskDisplayOut:Bind(self, self.OnAnimationPlay_TaskDisplayOut)
    self.EntryController_POI.OnAnimationPlay_TaskFinished:Bind(self, self.OnAnimationPlay_TaskFinished)
    self.EntryController_POI.OnAnimationPlay_TaskFailed:Bind(self, self.OnAnimationPlay_TaskFailed)
  end
end

function c_UMG_TaskDisplay_area_New:UnInitEntryController()
  if self.EntryController_Task then
    self.EntryController_Task:OnDestruct()
  end
  if self.EntryController_POI then
    self.EntryController_POI:OnDestruct()
  end
end

function c_UMG_TaskDisplay_area_New:TrackingTask()
  if self.CurTopTaskType == _SP.DataManager.DataEnumTypeConfig.EGameTaskType.QuestMain and 2 ~= _SP.GameSettingSystem:GetCurrentInputDevice() then
    self.EntryController_Task:Button_Operation_OnButtonClicked()
  elseif self.CurTopTaskType == nil then
    self.EntryController_Task:PlayPointsAnimation()
  end
end

function c_UMG_TaskDisplay_area_New:OnShowTaskChanged(TaskType, TaskID)
  if self.WidgetBinding.Task_QuestMain_Visibility == UE.ESlateVisibility.SelfHitTestInvisible then
    self.CurTopTaskType = _SP.DataManager.DataEnumTypeConfig.EGameTaskType.QuestMain
  elseif self.WidgetBinding.Task_POI_Visibility == UE.ESlateVisibility.SelfHitTestInvisible then
    self.CurTopTaskType = _SP.DataManager.DataEnumTypeConfig.EGameTaskType.POIQuest
  else
    self.CurTopTaskType = nil
    self:StopAnimation("Anim_TaskDisplay_In")
    self:PlayAnimation("ClearTask")
    if self.WidgetBP.Anim_TaskDisplay_Out then
      self:PlayAnimation("Anim_TaskDisplay_Out", self.WidgetBP.Anim_TaskDisplay_Out:GetEndTime())
    end
  end
end

function c_UMG_TaskDisplay_area_New:CheckHideQuestMain()
  if self.WidgetBinding.Task_POI_Visibility == UE.ESlateVisibility.SelfHitTestInvisible then
    self.EntryController_Task:EnterCompactMode()
  else
    self.EntryController_Task:ExitCompactMode()
  end
end

function c_UMG_TaskDisplay_area_New:OnAnimationPlay_TaskDisplayIn(TaskType)
  if not self.CurTopTaskType then
    self:PlayAnimation("Anim_TaskDisplay_In")
  elseif TaskType == self.CurTopTaskType then
    self:PlayAnimation("Anim_TaskDisplay_In")
  end
end

function c_UMG_TaskDisplay_area_New:OnAnimationPlay_TaskDisplayOut(TaskType)
  if TaskType == self.CurTopTaskType then
    self:PlayAnimation("Anim_TaskDisplay_Out")
  end
end

function c_UMG_TaskDisplay_area_New:OnAnimationPlay_TaskFinished(TaskType)
  if TaskType == self.CurTopTaskType then
    self:PlayAnimation("Anim_Task_Finished_Flash")
  end
end

function c_UMG_TaskDisplay_area_New:OnAnimationPlay_TaskFailed(TaskType)
  if TaskType == self.CurTopTaskType then
    self:PlayAnimation("Anim_Task_Failed_Flash")
  end
end

function c_UMG_TaskDisplay_area_New:OpenTaskPanel()
  _SP.SystemFunctionController:ExecuteSystemJump(10801, _SP.SystemFunctionController.Config.SwitchReason.UserOperation)
end

function c_UMG_TaskDisplay_area_New:LoadIcon(IconPath, LuaObject, Callback, ...)
  return self.IconLoader:LoadIcon(IconPath, LuaObject, Callback, ...)
end

function c_UMG_TaskDisplay_area_New:BindEvent_Task_Button_OnClicked()
  self:OpenTaskPanel()
end

function c_UMG_TaskDisplay_area_New:BindEvent_Task_QuestMain_Button_Operation_OnClicked()
  self.EntryController_Task:Button_Operation_OnButtonClicked()
end

function c_UMG_TaskDisplay_area_New:BindEvent_Task_POI_Button_Operation_OnClicked()
  self.EntryController_POI:Button_Operation_OnButtonClicked()
end

function c_UMG_TaskDisplay_area_New:OnPressPuzzleReset()
  if 2 ~= _SP.GameSettingSystem:GetCurrentInputDevice() then
    local TaskOperationType = self.EntryController_Task:GetCurOperationType()
    local TaskOperationType_POI = self.EntryController_POI:GetCurOperationType()
    if TaskOperationType == self.ParentSubModule.SubModuleConfig.ETaskOperationType.ResetPuzzle or TaskOperationType == self.ParentSubModule.SubModuleConfig.ETaskOperationType.ResetTask then
      self.EntryController_Task:Button_Operation_OnButtonClicked()
    elseif TaskOperationType_POI == self.ParentSubModule.SubModuleConfig.ETaskOperationType.ResetPuzzle or TaskOperationType_POI == self.ParentSubModule.SubModuleConfig.ETaskOperationType.ResetTask then
      self.EntryController_POI:Button_Operation_OnButtonClicked()
    end
    return
  end
  self.Timer_LongPress:Start(false, self.LongPressTime)
  self:RegisterCoreTick()
end

function c_UMG_TaskDisplay_area_New:OnReleasePuzzleReset()
  if 2 == _SP.GameSettingSystem:GetCurrentInputDevice() then
    if self.Timer_LongPress:IsStart() and self.Timer_LongPress:GetElapsed() <= self.ShortPressTime then
      if self.CurTopTaskType == _SP.DataManager.DataEnumTypeConfig.EGameTaskType.QuestMain then
        self.EntryController_Task:Button_Operation_OnButtonClicked()
      end
    else
      local TaskOperationType_POI = self.EntryController_POI:GetCurOperationType()
      local TaskOperationType = self.EntryController_Task:GetCurOperationType()
      if TaskOperationType_POI == self.ParentSubModule.SubModuleConfig.ETaskOperationType.None and TaskOperationType ~= self.ParentSubModule.SubModuleConfig.ETaskOperationType.ResetPuzzle and TaskOperationType ~= self.ParentSubModule.SubModuleConfig.ETaskOperationType.ResetTask then
        self.EntryController_Task:Button_Operation_OnButtonClicked()
      end
    end
  end
  self:ResetLongPressProgress()
end

function c_UMG_TaskDisplay_area_New:ResetLongPressProgress()
  self:UnRegisterCoreTick()
  self.Timer_LongPress:Reset()
  self.EntryController_Task:SetButtonProgress(0)
  self.EntryController_POI:SetButtonProgress(0)
end

function c_UMG_TaskDisplay_area_New:OnLongPressEventEnd()
  local TaskOperationType = self.EntryController_Task:GetCurOperationType()
  local TaskOperationType_POI = self.EntryController_POI:GetCurOperationType()
  if TaskOperationType == self.ParentSubModule.SubModuleConfig.ETaskOperationType.ResetPuzzle or TaskOperationType == self.ParentSubModule.SubModuleConfig.ETaskOperationType.ResetTask then
    self.EntryController_Task:Button_Operation_OnButtonClicked()
  elseif TaskOperationType_POI == self.ParentSubModule.SubModuleConfig.ETaskOperationType.ResetPuzzle or TaskOperationType_POI == self.ParentSubModule.SubModuleConfig.ETaskOperationType.ResetTask then
    self.EntryController_POI:Button_Operation_OnButtonClicked()
  end
  self:ResetLongPressProgress()
end

function c_UMG_TaskDisplay_area_New:GetCurActivePuzzleResetTaskController()
  if self.EntryController_Task:GetCurOperationType() == self.ParentSubModule.SubModuleConfig.ETaskOperationType.ResetPuzzle then
    return self.EntryController_Task
  elseif self.EntryController_POI:GetCurOperationType() == self.ParentSubModule.SubModuleConfig.ETaskOperationType.ResetPuzzle then
    return self.EntryController_POI
  end
  return nil
end

function c_UMG_TaskDisplay_area_New:RegisterCoreTick()
  self:UnRegisterCoreTick()
  self.OnCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
end

function c_UMG_TaskDisplay_area_New:UnRegisterCoreTick()
  if self.OnCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.OnCoreTickHandle)
    self.OnCoreTickHandle = nil
  end
end

function c_UMG_TaskDisplay_area_New:OnCoreTick(DeltaTime)
  self.Timer_LongPress:TickEvent(DeltaTime)
  local ActivePuzzleResetTaskController = self:GetCurActivePuzzleResetTaskController()
  if ActivePuzzleResetTaskController then
    ActivePuzzleResetTaskController:SetButtonProgress(self.Timer_LongPress:GetTimerPercent())
  end
end

local NormalScale = UE.FVector2D(1, 1)
local SmallScale = UE.FVector2D(0.8, 0.8)

function c_UMG_TaskDisplay_area_New:OnInputDeviceChanged(InputDevice)
  self:ResetLongPressProgress()
  if 2 == InputDevice then
    self.WidgetBinding.Task_QuestMain_ImageProgressBg_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    self.WidgetBinding.Task_POI_ImageProgressBg_Visibility = UE.ESlateVisibility.SelfHitTestInvisible
    if self.EntryController_Task.WidgetBP and self.EntryController_Task.WidgetBP.UMG_InputPrompt then
      self.EntryController_Task.WidgetBP.UMG_InputPrompt:SetRenderScale(SmallScale)
    end
    if self.EntryController_POI.WidgetBP and self.EntryController_POI.WidgetBP.UMG_InputPrompt then
      self.EntryController_POI.WidgetBP.UMG_InputPrompt:SetRenderScale(SmallScale)
    end
  else
    self.WidgetBinding.Task_QuestMain_ImageProgressBg_Visibility = UE.ESlateVisibility.Hidden
    self.WidgetBinding.Task_POI_ImageProgressBg_Visibility = UE.ESlateVisibility.Hidden
    if self.EntryController_Task.WidgetBP and self.EntryController_Task.WidgetBP.UMG_InputPrompt then
      self.EntryController_Task.WidgetBP.UMG_InputPrompt:SetRenderScale(NormalScale)
    end
    if self.EntryController_POI.WidgetBP and self.EntryController_POI.WidgetBP.UMG_InputPrompt then
      self.EntryController_POI.WidgetBP.UMG_InputPrompt:SetRenderScale(NormalScale)
    end
  end
end

return c_UMG_TaskDisplay_area_New
