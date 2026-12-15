local VM_SPGameViewModel_Lua = {}
local TimerEventHandleID
TimerEventHandleID = 0

function VM_SPGameViewModel_Lua:OnInitialize()
  self:LogWithGFrameNumberByCheckingEnableLog("VM_SPGameViewModel_Lua:OnInitialize ViewModelID : %s", tostring(self.ViewModelID))
  self.ControllerMap = {}
  self.ControllerIDToName = {}
  self.ControllerIDToPath = {}
  self.ControllerNameToID = {}
  self.HomeBtnControllerIDList = {}
  self.bTimerIsOnTick = false
  self.TimerEventTbl = {}
  self.TimerEventTbl_PendingDestroy = {}
  self.TimerEventTbl_PendingAdd = {}
  self.TimerEventCancelled = {}
  self.TimerEventPlaybackIdMap = {}
  self.TimerEventControllerMap = {}
  self.AnimationTickCheckerTbl = {}
  self.AnimationTickCheckerTbl_PendingDestroy = {}
  self.AnimationTickCheckerTbl_PendingAdd = {}
  self.CheckerAgent_AnimationOverChecker = _SP.DeclarationUtil.CheckerAgent()
  self.CheckerAgent_AnimationOverChecker:RegisterCheckerFunc(self, self.CheckAnimationPlayOver)
  self.UpdateBindingKeyWhenAssignByControllerID = {}
  self.TableDataMonitorByControllerID = {}
  self.MultiBindWidgetLuaBindingByControllerID = {}
  self.BindingTextSources = {}
  self.BindingTextRawValues = {}
  self.SavedBindingTextSources = {}
  self.SavedBindingTextRawValues = {}
  self.SavedBindingTextLocalizations = {}
  self.CPPViewModel = _SP.UIManager.UILoader:GetCPPViewModel()
  self.LuaBindingValueChangeFuncMap = {}
  self.LuaBindingValueChangeFuncMap[_SP.CommonDefine.WidgetLuaBindingType.uint8] = "ExecuteLuaBinding_uint8_ValueChange_CPP"
  self.LuaBindingValueChangeFuncMap[_SP.CommonDefine.WidgetLuaBindingType.FLinearColor] = "ExecuteLuaBinding_LuaLinearColorToFLinearColor_ValueChange"
  self.LuaBindingValueChangeFuncMap[_SP.CommonDefine.WidgetLuaBindingType.FText] = "ExecuteLuaBinding_FText_WithSource_CPP"
  self.LuaBindingValueChangeFuncMap[_SP.CommonDefine.WidgetLuaBindingType.bool] = "ExecuteLuaBinding_bool_ValueChange_CPP"
  self.LuaBindingValueChangeFuncMap[_SP.CommonDefine.WidgetLuaBindingType.Image_SetBrushFromTexture] = "ExecuteLuaBinding_Image_SetBrushFromTexture"
  self.LuaBindingValueChangeFuncMap[_SP.CommonDefine.WidgetLuaBindingType.float] = "ExecuteLuaBinding_float_ValueChange_CPP"
  self.LuaBindingValueChangeFuncMap[_SP.CommonDefine.WidgetLuaBindingType.FVector2D] = "ExecuteLuaBinding_FVector2D_ValueChange_CPP"
  self.LuaBindingValueChangeFuncMap[_SP.CommonDefine.WidgetLuaBindingType.FSlateColor] = "ExecuteLuaBinding_LuaLinearColorToFSlateColor_ValueChange"
  self.LuaBindingValueChangeFuncMap[_SP.CommonDefine.WidgetLuaBindingType.int32] = "ExecuteLuaBinding_int32_ValueChange_CPP"
  self.LuaBindingValueChangeFuncMap[_SP.CommonDefine.WidgetLuaBindingType.Widget_SetRenderTransformAngle] = "ExecuteLuaBinding_Widget_SetRenderTransformAngle_CPP"
  self.LuaBindingValueChangeFuncMap[_SP.CommonDefine.WidgetLuaBindingType.double] = "ExecuteLuaBinding_double_ValueChange_CPP"
  self.LuaBindingValueChangeFuncMap[_SP.CommonDefine.WidgetLuaBindingType.SPCommonUserWidget_NativeSetIcon] = "ExecuteLuaBinding_CommonUserWidget_NativeSetIcon"
  self.LuaBindingValueChangeFuncMap[_SP.CommonDefine.WidgetLuaBindingType.ETextJustifyType] = "ExecuteLuaBinding_uint8_ValueChange_CPP"
  _SP.UIManager.RichTextReParser:RegistViewmodel(self.ViewModelID)
  _SP.UIManager.LocalizeReParser:RegistViewmodel(self.ViewModelID)
end

function VM_SPGameViewModel_Lua:OnUnInitialize()
  local AnimationControllers = {}
  for _, Controller in pairs(self.ControllerMap or {}) do
    if Controller.CompleteAllTimerAnimations ~= nil then
      AnimationControllers[Controller] = true
      Controller.bAnimationUnInitializing = true
    end
  end
  for _, Controller in pairs(self.TimerEventControllerMap or {}) do
    if Controller.CompleteAllTimerAnimations ~= nil then
      AnimationControllers[Controller] = true
      Controller.bAnimationUnInitializing = true
    end
  end
  for Controller in pairs(AnimationControllers) do
    Controller:BeginTimerAnimationOperation()
    Controller:StopAllUserWidgetAnimationEvent()
    Controller:CompleteAllTimerAnimations()
    Controller:EndTimerAnimationOperation()
  end
  self.CheckerAgent_AnimationOverChecker:Clear()
  self.AnimationCallInfoMap = {}
  _SP.UIManager.LocalizeReParser:UnRegistViewmodel(self.ViewModelID)
  _SP.UIManager.RichTextReParser:UnRegistViewmodel(self.ViewModelID)
  self.BindingTextSources = nil
  self.BindingTextRawValues = nil
  self.SavedBindingTextSources = nil
  self.SavedBindingTextRawValues = nil
  self.SavedBindingTextLocalizations = nil
end

local VMLocalizeArgs = {n = 0}

function VM_SPGameViewModel_Lua:SetVMLocalize(FieldName, LocalizeID, LocalizeMark, ...)
  if nil == self[FieldName] then
    self:LogByCheckingEnableLog(string.format("VM_SPGameViewModel_Lua:SetVMLocalize FieldName : %s is nil", FieldName))
    return
  end
  local LocalizedText = _SP.LocalizeUtil.GetLocalizeText(LocalizeID)
  local ArgsLength = select("#", ...)
  if ArgsLength > 0 then
    if not LocalizeMark then
      LocalizedText = UE.USPFunctionLibrary.FormatText_CPP(LocalizedText, ...)
    else
      for i = 1, ArgsLength do
        local Arg = select(i, ...)
        local bNeedLocalize = _SP.LocalizeUtil.IsMarkedLocalize(LocalizeMark, i - 1)
        VMLocalizeArgs[i] = bNeedLocalize and _SP.LocalizeUtil.GetLocalizeText(Arg) or Arg
      end
      for i = ArgsLength + 1, VMLocalizeArgs.n do
        VMLocalizeArgs[i] = nil
      end
      VMLocalizeArgs.n = ArgsLength
      LocalizedText = UE.USPFunctionLibrary.FormatText_CPP(LocalizedText, table.unpack(VMLocalizeArgs, 1, VMLocalizeArgs.n))
    end
  end
  _SP.UIManager.LocalizeReParser:TryRememberLocalizeText(self.ViewModelID, FieldName, LocalizeID, LocalizeMark, ...)
  self.SavedBindingTextLocalizations[FieldName] = {
    LocalizeID = LocalizeID,
    LocalizeMark = LocalizeMark,
    Args = table.pack(...)
  }
  self:SetWidgetLuaBindingValueNoControllerID(FieldName, LocalizedText, UE.ESPTextSource.FromLocalizationTable)
end

function VM_SPGameViewModel_Lua:SetVMScenarioLocalize(FieldName, ScenarioID)
  if nil == self[FieldName] then
    self:LogByCheckingEnableLog(string.format("VM_SPGameViewModel_Lua:SetVMScenarioLocalize FieldName : %s is nil", FieldName))
    return
  end
  local ScenarioLocalizedText = _SP.LocalizeUtil.GetScenarioLocalizeText(ScenarioID)
  ScenarioLocalizedText = UE.USPFunctionLibrary.NamedFormatText_CPP(ScenarioLocalizedText, _SP.LocalizeUtil.GetScenarioArgs())
  _SP.UIManager.LocalizeReParser:TryRememberScenarioLocalizeText(self.ViewModelID, FieldName, ScenarioID)
  self.SavedBindingTextLocalizations[FieldName] = {ScenarioID = ScenarioID}
  self:SetWidgetLuaBindingValueNoControllerID(FieldName, ScenarioLocalizedText, UE.ESPTextSource.FromLocalizationTable)
end

function VM_SPGameViewModel_Lua:SetParentSubModule(ParentSubModule)
  self.ParentSubModule = ParentSubModule
end

function VM_SPGameViewModel_Lua:MarkControllerAsBindOver(ControllerID)
  if self.CPPViewModel and self.CPPViewModel.MarkControllerAsBindOver then
    self.CPPViewModel:MarkControllerAsBindOver(ControllerID)
  end
end

function VM_SPGameViewModel_Lua:GetWidgetLuaObject(WidgetName)
  local ControllerID = self.ControllerNameToID[WidgetName]
  if nil == ControllerID then
    return nil
  end
  return self:GetWidgetLuaObjectByID(ControllerID)
end

function VM_SPGameViewModel_Lua:GetWidgetIDByWidgetName(WidgetName)
  return self.ControllerNameToID[WidgetName]
end

function VM_SPGameViewModel_Lua:GetWidgetLuaObjectByID(ControllerID)
  return self.ControllerMap[ControllerID]
end

function VM_SPGameViewModel_Lua:GetWidgetBlueprintObject(WidgetName)
  local ControllerID = self.ControllerNameToID[WidgetName]
  local WidgetObject = self:GetViewModelWidget(ControllerID)
  return WidgetObject
end

function VM_SPGameViewModel_Lua:GetWidgetBlueprintObjectByID(ControllerID)
  local WidgetObject = self:GetViewModelWidget(ControllerID)
  return WidgetObject
end

function VM_SPGameViewModel_Lua:GetViewModelWidget(ControllerID)
  if not ControllerID then
    return nil
  end
  if not self.CPPViewModel then
    return nil
  end
  return self.CPPViewModel:GetViewModelWidget(ControllerID)
end

function VM_SPGameViewModel_Lua:GetControllerIDByUserWidget(UserWidget)
  if nil == UserWidget then
    return nil
  end
  if not self.CPPViewModel then
    return nil
  end
  return self.CPPViewModel:GetControllerIDByUserWidget(UserWidget)
end

function VM_SPGameViewModel_Lua:GetWidgetLuaObjectByUserWidget(UserWidget)
  if nil == UserWidget then
    return nil
  end
  if not self.CPPViewModel then
    return nil
  end
  local ControllerID = self.CPPViewModel:GetControllerIDByUserWidget(UserWidget)
  if ControllerID > 0 then
    return self:GetWidgetLuaObjectByID(ControllerID)
  end
end

function VM_SPGameViewModel_Lua:GetWidgetBlueprintPath(WidgetName)
  local ControllerID = self.ControllerNameToID[WidgetName]
  if nil == ControllerID then
    return nil
  end
  return self.ControllerIDToPath[ControllerID]
end

function VM_SPGameViewModel_Lua:OpenWidget(WidgetName)
  if _SP.GEnv.PrintViewModelEvent then
    self:LogWithGFrameNumberByCheckingEnableLog("VM_SPGameViewModel_Lua:OpenWidget WidgetName : %s", tostring(WidgetName))
  end
  local ControllerID = self.ControllerNameToID[WidgetName]
  if nil == ControllerID then
    self:LogWarnByCheckingEnableLog(string.format("VM_SPGameViewModel_Lua:OpenWidget FieldName : %s in VM_SPGameViewModel_Lua is nil", WidgetName))
    return
  end
  local WidgetLuaObject = self:GetWidgetLuaObjectByID(ControllerID)
  if nil == WidgetLuaObject then
    self:LogWarnByCheckingEnableLog(string.format("VM_SPGameViewModel_Lua:OpenWidget FieldName : %s in VM_SPGameViewModel_Lua is nil", WidgetName))
    return
  end
  if nil ~= WidgetLuaObject.OnShow_ControllerBase then
    WidgetLuaObject:OnShow_ControllerBase()
  end
end

function VM_SPGameViewModel_Lua:OpenWidgetByID(ControllerID)
  local WidgetLuaObject = self:GetWidgetLuaObjectByID(ControllerID)
  if nil == WidgetLuaObject then
    self:LogWarnByCheckingEnableLog(string.format("VM_SPGameViewModel_Lua:OpenWidget FieldName : %s in VM_SPGameViewModel_Lua is nil", ControllerID))
    return
  end
  if nil ~= WidgetLuaObject.OnShow_ControllerBase then
    WidgetLuaObject:OnShow_ControllerBase()
  end
end

function VM_SPGameViewModel_Lua:CloseWidget(WidgetName)
  if _SP.GEnv.PrintViewModelEvent then
    self:LogWithGFrameNumberByCheckingEnableLog("VM_SPGameViewModel_Lua:CloseWidget WidgetName : %s", tostring(WidgetName))
  end
  local ControllerID = self.ControllerNameToID[WidgetName]
  if nil == ControllerID then
    self:LogWarnByCheckingEnableLog(string.format("VM_SPGameViewModel_Lua:OpenWidget CloseWidget : %s in VM_SPGameViewModel_Lua is nil", WidgetName))
    return
  end
  local WidgetLuaObject = self:GetWidgetLuaObjectByID(ControllerID)
  if nil == WidgetLuaObject then
    self:LogWarnByCheckingEnableLog(string.format("VM_SPGameViewModel_Lua:OpenWidget CloseWidget : %s in VM_SPGameViewModel_Lua is nil", WidgetName))
    return
  end
  WidgetLuaObject:OnHide_ControllerBase()
  return
end

function VM_SPGameViewModel_Lua:CloseWidgetByID(ControllerID)
  local WidgetLuaObject = self:GetWidgetLuaObjectByID(ControllerID)
  if nil == WidgetLuaObject then
    self:LogWarnByCheckingEnableLog(string.format("VM_SPGameViewModel_Lua:OpenWidget CloseWidget : %s in VM_SPGameViewModel_Lua is nil", ControllerID))
    return
  end
  WidgetLuaObject:OnHide_ControllerBase()
  return
end

function VM_SPGameViewModel_Lua:RequestUINavigationActionBar(ControllerID, SelectedStyle, SlotWidget)
  local WidgetLuaObject = self:GetWidgetLuaObjectByID(ControllerID)
  if WidgetLuaObject then
    WidgetLuaObject:RequestUINavigationActionBar_ControllerBase(ControllerID, SelectedStyle, SlotWidget)
  end
end

function VM_SPGameViewModel_Lua:ReleaseUINavigationActionBar(ControllerID)
  local WidgetLuaObject = self:GetWidgetLuaObjectByID(ControllerID)
  if WidgetLuaObject then
    WidgetLuaObject:ReleaseUINavigationActionBar_ControllerBase(ControllerID)
  end
end

function VM_SPGameViewModel_Lua:UpdateUINavigationActionBar(ControllerID, EntryInfos)
  local WidgetLuaObject = self:GetWidgetLuaObjectByID(ControllerID)
  if WidgetLuaObject then
    WidgetLuaObject:UpdateUINavigationActionBar_ControllerBase(ControllerID, EntryInfos)
  end
end

function VM_SPGameViewModel_Lua:GetNavigationCustomDefaultFocus(ControllerID)
  local WidgetLuaObject = self:GetWidgetLuaObjectByID(ControllerID)
  if WidgetLuaObject then
    return WidgetLuaObject:GetNavigationCustomDefaultFocus()
  end
  return nil
end

function VM_SPGameViewModel_Lua:_GetConvertedTextFromLocalizationIdsAndTryRemember(ControllerID, KeyNames, LocalizationIds)
  if self.ControllerMap[ControllerID] == nil then
    return {}
  end
  local ResultTexts = {}
  for Index, LocalizeID in pairs(LocalizationIds) do
    local LocalizedText = _SP.MultiLanguageManager:TryGetLocalizedText(LocalizeID)
    _SP.UIManager.LocalizeReParser:TryRememberLocalizeTextInVMLuaBinding(ControllerID, self.ViewModelID, KeyNames[Index], LocalizeID)
    self.SavedBindingTextLocalizations[KeyNames[Index]] = {
      LocalizeID = LocalizeID,
      Args = {n = 0}
    }
    self.BindingTextRawValues[ControllerID] = self.BindingTextRawValues[ControllerID] or {}
    self.BindingTextRawValues[ControllerID][KeyNames[Index]] = LocalizedText
    self.SavedBindingTextRawValues[KeyNames[Index]] = LocalizedText
    LocalizedText = self:ConvertTextToRichText(LocalizedText, ControllerID, KeyNames[Index])
    self:SaveBindingValueAcrossModule(KeyNames[Index], LocalizedText, UE.ESPTextSource.FromLocalizationTable)
    self.BindingTextSources[ControllerID] = self.BindingTextSources[ControllerID] or {}
    self.BindingTextSources[ControllerID][KeyNames[Index]] = UE.ESPTextSource.FromLocalizationTable
    ResultTexts[#ResultTexts + 1] = LocalizedText
  end
  return ResultTexts
end

function VM_SPGameViewModel_Lua:ExecuteVMEvent(ControllerID, EventName, ...)
  local WidgetPath = self.ControllerIDToPath[ControllerID]
  if _SP.GEnv.PrintViewModelEvent then
    self:LogWithGFrameNumberByCheckingEnableLog("VM_SPGameViewModel_Lua:ExecuteVMEvent EventName : %s , WidgetPath : %s", tostring(EventName), tostring(WidgetPath))
  end
  local WidgetLuaObject = self:GetWidgetLuaObjectByID(ControllerID)
  if nil == WidgetLuaObject then
    self:LogWithGFrameNumberByCheckingEnableLog("VM_SPGameViewModel_Lua:ExecuteVMEvent WidgetLuaObject is nil EventName : %s", tostring(EventName))
    return
  end
  if type(WidgetLuaObject[EventName]) ~= "function" then
    self:LogWithGFrameNumberByCheckingEnableLog("VM_SPGameViewModel_Lua:ExecuteVMEvent WidgetLuaObject type(WidgetLuaObject[EventName]) ~= function EventName : %s", tostring(EventName))
    return
  end
  WidgetLuaObject[EventName](WidgetLuaObject, ...)
end

function VM_SPGameViewModel_Lua:OnViewModelWidgetAnimationEventExecute(ControllerID)
  if _SP.GEnv.PrintViewModelEvent then
    self:LogByCheckingEnableLog(string.format("VM_SPGameViewModel_Lua:OnViewModelWidgetAnimationEventExecute ControllerID : %s", tostring(ControllerID)))
  end
  local Controller = self:GetWidgetLuaObjectByID(ControllerID)
  if Controller then
    Controller:OnAnimationInputDisableEvent()
  end
end

function VM_SPGameViewModel_Lua:PlayAudioEventByInfo(AudioEventType)
  local AudioID = _SP.UIManager.UIManagerConfig.AudioEventInfo[AudioEventType]
  if nil == AudioID then
    self:LogWarnByCheckingEnableLog("VM_SPGameViewModel_Lua:PlayAudioEventByInfo AudioID is nil AudioEventType : %s", tostring(AudioEventType))
    return
  end
  if _SP.GEnv.PrintViewModelEvent then
    self:LogWithGFrameNumberByCheckingEnableLog("VM_SPGameViewModel_Lua:PlayAudioEventByInfo AudioID : %s", tostring(AudioID))
  end
  _SP.AudioUtil.PlayAudioAt2DSync(AudioID)
end

function VM_SPGameViewModel_Lua:RegisterDynamicWidgetController(ControllerID, Controller, WidgetPath, WidgetName)
  self.ControllerMap[ControllerID] = Controller
  self.ControllerIDToName[ControllerID] = WidgetName
  self.ControllerNameToID[WidgetName] = ControllerID
  self.ControllerIDToPath[ControllerID] = WidgetPath
  Controller.ViewModel = self
  Controller.WidgetPath = WidgetPath
  Controller.ViewModelID = self.ViewModelID
  Controller.WidgetBP = self:GetViewModelWidget(ControllerID)
  Controller.WidgetBinding = self:_ConstructTableDataMonitor(ControllerID)
end

function VM_SPGameViewModel_Lua:UnRegisterDynamicWidgetController(ControllerID)
  local WidgetPath = self.ControllerIDToPath[ControllerID]
  if nil == WidgetPath then
    self:LogWarnByCheckingEnableLog("VM_SPGameViewModel_Lua:UnRegisterDynamicWidgetController WidgetPath is nil ControllerID : %s", tostring(ControllerID))
    return
  end
  local WidgetName = self.ControllerIDToName[ControllerID]
  self.UpdateBindingKeyWhenAssignByControllerID[ControllerID] = nil
  self.ControllerMap[ControllerID] = nil
  self.ControllerIDToPath[ControllerID] = nil
  self.ControllerIDToName[ControllerID] = nil
  self.ControllerNameToID[WidgetName] = nil
  self.TableDataMonitorByControllerID[ControllerID] = nil
  self.MultiBindWidgetLuaBindingByControllerID[ControllerID] = nil
  self.BindingTextSources[ControllerID] = nil
  self.BindingTextRawValues[ControllerID] = nil
end

function VM_SPGameViewModel_Lua:RegisterWidget(ControllerID, WidgetName, Controller, WidgetPath)
  self.ControllerMap[ControllerID] = Controller
  self.ControllerIDToName[ControllerID] = WidgetName
  self.ControllerNameToID[WidgetName] = ControllerID
  self.ControllerIDToPath[ControllerID] = WidgetPath
  Controller.ViewModel = self
  Controller.WidgetName = WidgetName
  Controller.WidgetPath = WidgetPath
  Controller.ViewModelID = self.ViewModelID
  Controller.WidgetBP = self:GetViewModelWidget(ControllerID)
  Controller.WidgetBinding = self:_ConstructTableDataMonitor(ControllerID)
  Controller.ChildUserWidgetNameList = {}
  if self.CPPViewModel then
    local Array = self.CPPViewModel:GetTargetControllerUserWidgetNameArray(ControllerID)
    Controller.ChildUserWidgetNameList = Array:ToTable()
  end
end

function VM_SPGameViewModel_Lua:UnRegisterWidget(ControllerID)
  local WidgetName = self.ControllerIDToName[ControllerID]
  if nil == WidgetName then
    self:LogWarnByCheckingEnableLog("VM_SPGameViewModel_Lua:UnRegisterWidget WidgetName is nil ControllerID : %s", tostring(ControllerID))
    return
  end
  self.UpdateBindingKeyWhenAssignByControllerID[ControllerID] = nil
  self.ControllerMap[ControllerID] = nil
  self.ControllerIDToName[ControllerID] = nil
  self.ControllerNameToID[WidgetName] = nil
  self.ControllerIDToPath[ControllerID] = nil
  self.MultiBindWidgetLuaBindingByControllerID[ControllerID] = nil
  self.TableDataMonitorByControllerID[ControllerID] = nil
  self.BindingTextSources[ControllerID] = nil
  self.BindingTextRawValues[ControllerID] = nil
end

function VM_SPGameViewModel_Lua:FindSubController(ParentControllerID)
  local ParentController = self:GetWidgetLuaObjectByID(ParentControllerID)
  if not ParentController then
    return
  end
  if not ParentController.RegisterSubController then
    return
  end
  for ControllerID, Controller in pairs(self.ControllerMap) do
    if Controller.ParentControllerID == ParentControllerID then
      ParentController:RegisterSubController(ControllerID)
      _SP.UIManager.UIManager.UserWidgetQueue:AddSubControllerID(ParentControllerID, ControllerID)
    end
  end
end

function VM_SPGameViewModel_Lua:OnCoreTick(DeltaTime)
  if self.TimerEventTbl_PendingDestroy ~= nil and nil ~= self.TimerEventTbl then
    for i = 1, #self.TimerEventTbl_PendingDestroy do
      local CancelledHandleID = self.TimerEventTbl_PendingDestroy[i]
      self.TimerEventTbl[CancelledHandleID] = nil
      if nil ~= self.TimerEventCancelled then
        self.TimerEventCancelled[CancelledHandleID] = nil
      end
      self.TimerEventTbl_PendingDestroy[i] = nil
    end
    self.bTimerIsOnTick = true
    for k, v in pairs(self.TimerEventTbl) do
      if nil ~= v and (nil == self.TimerEventCancelled or self.TimerEventCancelled[k] ~= true) then
        if _SP.GEnv.PrintViewModelEvent then
          self:LogWithGFrameNumberByCheckingEnableLog("VM_SPGameViewModel_Lua:OnCoreTick k : %s Time : %s EndTime : %s DeltaTime : %s", tostring(k), tostring(v.Timer), tostring(v.Time), tostring(DeltaTime))
        end
        v:TickEvent(DeltaTime)
      end
    end
    self.bTimerIsOnTick = false
    for k, v in pairs(self.TimerEventTbl_PendingAdd) do
      if nil == self.TimerEventCancelled or self.TimerEventCancelled[k] ~= true then
        self.TimerEventTbl[k] = v
      else
        self.TimerEventCancelled[k] = nil
      end
      self.TimerEventTbl_PendingAdd[k] = nil
    end
  end
  if nil ~= self.CheckerAgent_AnimationOverChecker then
    self.CheckerAgent_AnimationOverChecker:DoAgentCheck()
  end
end

function VM_SPGameViewModel_Lua:StartTimer_Callback(Time, LuaObject, Callback, CallbackParams, PlaybackId)
  CallbackParams = CallbackParams or {}
  local TimerEvent = _SP.DeclarationUtil.LuaTimerEvent()
  TimerEventHandleID = TimerEventHandleID + 1
  if nil ~= PlaybackId then
    self.TimerEventPlaybackIdMap[TimerEventHandleID] = PlaybackId
  end
  local CallbackParamCount = CallbackParams.n or #CallbackParams
  TimerEvent:Bind(self, self.OnTimerEnd_CallBack, TimerEventHandleID, LuaObject, Callback, table.unpack(CallbackParams, 1, CallbackParamCount))
  TimerEvent:Start(false, Time)
  if self.bTimerIsOnTick == true then
    self.TimerEventTbl_PendingAdd[TimerEventHandleID] = TimerEvent
  else
    self.TimerEventTbl[TimerEventHandleID] = TimerEvent
  end
  return TimerEventHandleID
end

function VM_SPGameViewModel_Lua:BindTimerPlaybackId(TimerHandleID, PlaybackId)
  if nil == TimerHandleID or nil == PlaybackId then
    return false
  end
  self.TimerEventPlaybackIdMap = self.TimerEventPlaybackIdMap or {}
  self.TimerEventPlaybackIdMap[TimerHandleID] = PlaybackId
  return true
end

function VM_SPGameViewModel_Lua:RegisterTimerPlaybackId(TimerHandleID, PlaybackId)
  return self:BindTimerPlaybackId(TimerHandleID, PlaybackId)
end

function VM_SPGameViewModel_Lua:BindTimerController(TimerHandleID, Controller)
  if nil == TimerHandleID or nil == Controller then
    return false
  end
  self.TimerEventControllerMap = self.TimerEventControllerMap or {}
  self.TimerEventControllerMap[TimerHandleID] = Controller
  return true
end

function VM_SPGameViewModel_Lua:GetTimerPlaybackId(TimerHandleID)
  if self.TimerEventPlaybackIdMap == nil then
    return nil
  end
  return self.TimerEventPlaybackIdMap[TimerHandleID]
end

function VM_SPGameViewModel_Lua:OnTimerEnd_CallBack(_TimerEventHandleID, LuaObject, Callback, ...)
  local PlaybackId = self:GetTimerPlaybackId(_TimerEventHandleID)
  local Controller = self.TimerEventControllerMap and self.TimerEventControllerMap[_TimerEventHandleID] or nil
  if nil ~= Controller and nil ~= Controller.CompleteTimerAnimation then
    Controller:CompleteTimerAnimation(_TimerEventHandleID, false)
    return
  end
  if nil ~= self.TimerEventPlaybackIdMap then
    self.TimerEventPlaybackIdMap[_TimerEventHandleID] = nil
  end
  if self.TimerEventControllerMap ~= nil then
    self.TimerEventControllerMap[_TimerEventHandleID] = nil
  end
  self:ClearTimer(_TimerEventHandleID)
  if type(Controller) == "table" and nil ~= Controller.ClearPlayAnimationHandleByTimerId then
    Controller:ClearPlayAnimationHandleByTimerId(_TimerEventHandleID, false, false)
  elseif nil ~= PlaybackId and type(Controller) == "table" and nil ~= Controller.ClearPlayAnimationHandleByPlayBackId then
    Controller:ClearPlayAnimationHandleByPlayBackId(PlaybackId)
  end
  if type(LuaObject) ~= "table" then
    self:LogWarnByCheckingEnableLog("VM_SPGameViewModel_Lua:OnTimerEnd_CallBack LuaObject is nil")
    return
  end
  if type(Callback) ~= "function" then
    self:LogWarnByCheckingEnableLog("VM_SPGameViewModel_Lua:OnTimerEnd_CallBack Callback is nil")
    return
  end
  Callback(LuaObject, ...)
end

function VM_SPGameViewModel_Lua:PauseTimerByHandleID(InTimerEventHandleID)
  local TimerEvent = self.TimerEventTbl[InTimerEventHandleID] or self.TimerEventTbl_PendingAdd[InTimerEventHandleID]
  if nil == TimerEvent then
    return nil
  end
  TimerEvent:Pause()
end

function VM_SPGameViewModel_Lua:ContinueTimerByHandleID(InTimerEventHandleID)
  local TimerEvent = self.TimerEventTbl[InTimerEventHandleID] or self.TimerEventTbl_PendingAdd[InTimerEventHandleID]
  if nil == TimerEvent then
    return nil
  end
  TimerEvent:Continue()
end

function VM_SPGameViewModel_Lua:StartTimer_Event(Time, ControllerID, EventName, ...)
  local TimerEvent = _SP.DeclarationUtil.LuaTimerEvent()
  TimerEventHandleID = TimerEventHandleID + 1
  local EventVarArgs = table.pack(...)
  TimerEvent:Bind(self, self.OnTimerEnd_Event, TimerEventHandleID, ControllerID, EventName, table.unpack(EventVarArgs, 1, EventVarArgs.n))
  TimerEvent:Start(false, Time)
  if self.bTimerIsOnTick == true then
    self.TimerEventTbl_PendingAdd[TimerEventHandleID] = TimerEvent
  else
    self.TimerEventTbl[TimerEventHandleID] = TimerEvent
  end
  return TimerEventHandleID
end

function VM_SPGameViewModel_Lua:OnTimerEnd_Event(_TimerEventHandleID, ControllerID, EventName, ...)
  local PlaybackId = self:GetTimerPlaybackId(_TimerEventHandleID)
  local Controller = self.TimerEventControllerMap and self.TimerEventControllerMap[_TimerEventHandleID] or nil
  if nil ~= Controller and nil ~= Controller.CompleteTimerAnimation then
    Controller:CompleteTimerAnimation(_TimerEventHandleID, false)
    return
  end
  if nil ~= self.TimerEventPlaybackIdMap then
    self.TimerEventPlaybackIdMap[_TimerEventHandleID] = nil
  end
  self:ClearTimer(_TimerEventHandleID)
  Controller = Controller or self:GetWidgetLuaObjectByID(ControllerID)
  if nil ~= Controller and nil ~= Controller.ClearPlayAnimationHandleByTimerId then
    Controller:ClearPlayAnimationHandleByTimerId(_TimerEventHandleID, false, false)
  elseif nil ~= PlaybackId and nil ~= Controller and nil ~= Controller.ClearPlayAnimationHandleByPlayBackId then
    Controller:ClearPlayAnimationHandleByPlayBackId(PlaybackId)
  end
  self:ExecuteVMEvent(ControllerID, EventName, ...)
end

function VM_SPGameViewModel_Lua:ClearTimer(_TimerEventHandleID)
  if nil == _TimerEventHandleID then
    return
  end
  self.TimerEventCancelled = self.TimerEventCancelled or {}
  self.TimerEventCancelled[_TimerEventHandleID] = true
  local TimerEvent = (not self.TimerEventTbl or not self.TimerEventTbl[_TimerEventHandleID]) and self.TimerEventTbl_PendingAdd and self.TimerEventTbl_PendingAdd[_TimerEventHandleID]
  if nil ~= TimerEvent and nil ~= TimerEvent.Pause then
    TimerEvent:Pause()
  end
  if nil ~= self.TimerEventPlaybackIdMap then
    self.TimerEventPlaybackIdMap[_TimerEventHandleID] = nil
  end
  if nil ~= self.TimerEventControllerMap then
    self.TimerEventControllerMap[_TimerEventHandleID] = nil
  end
  if nil ~= self.TimerEventTbl_PendingAdd then
    self.TimerEventTbl_PendingAdd[_TimerEventHandleID] = nil
  end
  self.TimerEventTbl_PendingDestroy = self.TimerEventTbl_PendingDestroy or {}
  for Index = 1, #self.TimerEventTbl_PendingDestroy do
    if self.TimerEventTbl_PendingDestroy[Index] == _TimerEventHandleID then
      return
    end
  end
  self.TimerEventTbl_PendingDestroy[#self.TimerEventTbl_PendingDestroy + 1] = _TimerEventHandleID
end

function VM_SPGameViewModel_Lua:StartCheck_AnimationPlayOver_CallBack(WidgetBP, AnimationName, LuaObject, CallBackFunc, ...)
  return self.CheckerAgent_AnimationOverChecker:AddCheckerObject(WidgetBP, AnimationName, LuaObject, CallBackFunc, ...)
end

function VM_SPGameViewModel_Lua:StartCheck_AnimationPlayOver_Event(WidgetBP, AnimationName, ControllerID, EventName, ...)
  return self.CheckerAgent_AnimationOverChecker:AddCheckerObject(WidgetBP, AnimationName, self, self.ExecuteVMEvent, ControllerID, EventName, ...)
end

function VM_SPGameViewModel_Lua:CheckAnimationPlayOver(CheckerID, WidgetBP, AnimationName, LuaObject, CallBackFunc, ...)
  local bIsPlaying = UE.USPUIFunctionLibrary.IsAnimatinPlaying(WidgetBP, AnimationName)
  if false == bIsPlaying then
    CallBackFunc(LuaObject, ...)
    self.CheckerAgent_AnimationOverChecker:RemoveCheckerObject(CheckerID)
  end
end

function VM_SPGameViewModel_Lua:StopCheck_AnimationPlay(HandleID)
  self.CheckerAgent_AnimationOverChecker:RemoveCheckerObject(HandleID)
end

function VM_SPGameViewModel_Lua:GetElapsedTimeByTimerID(_TimerEventHandleID)
  local TimerEvent = not self.TimerEventTbl[_TimerEventHandleID] and self.TimerEventTbl_PendingAdd and self.TimerEventTbl_PendingAdd[_TimerEventHandleID]
  if nil == TimerEvent then
    return nil
  end
  return TimerEvent:GetElapsed()
end

function VM_SPGameViewModel_Lua:TryGetScenarioLocalizedText(FieldName, ScenarioID)
  local ScenarioLocalizedText = _SP.LocalizeUtil.GetScenarioLocalizeText(ScenarioID)
  ScenarioLocalizedText = UE.USPFunctionLibrary.NamedFormatText_CPP(ScenarioLocalizedText, _SP.LocalizeUtil.GetScenarioArgs())
  _SP.UIManager.LocalizeReParser:TryRememberScenarioLocalizeText(self.ViewModelID, FieldName, ScenarioID)
  return ScenarioLocalizedText
end

function VM_SPGameViewModel_Lua:ConvertTextToRichText(Text, ControllerID, KeyName)
  _SP.UIManager.RichTextReParser:ForgetBindingText(self.ViewModelID, ControllerID, KeyName)
  local RawText = Text
  local ActiveParserTypes
  Text, ActiveParserTypes = _SP.RichTextUtil.TryRichTextConversation(Text)
  if nil ~= ActiveParserTypes then
    if next(ActiveParserTypes) then
      _SP.UIManager.RichTextReParser:TryRememberRichTextStringInVMLuaBinding(self.ViewModelID, ActiveParserTypes, ControllerID, KeyName, RawText)
    end
  else
    _SP.Logger.LogError("VM_SPGameViewModel_Lua:ConvertTextToRichText RichText Conversation ActiveParserTypes is nil")
  end
  return Text
end

function VM_SPGameViewModel_Lua:SetWidgetLuaBindingLocalizedText(ControllerID, KeyName, LocalizeID, LocalizeMark, ...)
  if nil == ControllerID or nil == self.ControllerMap[ControllerID] then
    return
  end
  self.SavedBindingTextLocalizations[KeyName] = {
    LocalizeID = LocalizeID,
    LocalizeMark = LocalizeMark,
    Args = table.pack(...)
  }
  _SP.UIManager.LocalizeReParser:ForgetBindingText(self.ViewModelID, ControllerID, KeyName)
  local LocalizedText = _SP.MultiLanguageManager:TryGetLocalizedTextForVM(LocalizeID, LocalizeMark, true, ...)
  _SP.UIManager.LocalizeReParser:TryRememberLocalizeTextInVMLuaBinding(ControllerID, self.ViewModelID, KeyName, LocalizeID, LocalizeMark, ...)
  self:SetWidgetLuaBindingValue(ControllerID, KeyName, LocalizedText, UE.ESPTextSource.FromLocalizationTable)
end

function VM_SPGameViewModel_Lua:SetWidgetLuaBindingScenarioLocalized(ControllerID, KeyName, ScenarioID)
  if nil == ControllerID or nil == self.ControllerMap[ControllerID] then
    return
  end
  self.SavedBindingTextLocalizations[KeyName] = {ScenarioID = ScenarioID}
  _SP.UIManager.LocalizeReParser:ForgetBindingText(self.ViewModelID, ControllerID, KeyName)
  local ScenarioLocalizedText = _SP.LocalizeUtil.GetScenarioLocalizeText(ScenarioID)
  ScenarioLocalizedText = UE.USPFunctionLibrary.NamedFormatText_CPP(ScenarioLocalizedText, _SP.LocalizeUtil.GetScenarioArgs())
  _SP.UIManager.LocalizeReParser:TryRememberScenarioLocalizeTextInVMLuaBinding(ControllerID, self.ViewModelID, KeyName, ScenarioID)
  self:SetWidgetLuaBindingValue(ControllerID, KeyName, ScenarioLocalizedText, UE.ESPTextSource.FromLocalizationTable)
end

function VM_SPGameViewModel_Lua:SetWidgetLuaBindingValue(ControllerID, Key, Value, TextSource)
  if nil == ControllerID then
    return false
  end
  local BindDataType = self:GetWidgetLuaBindingType(ControllerID, Key)
  TextSource = TextSource or UE.ESPTextSource.FromCode
  local RawText = Value
  if BindDataType == _SP.CommonDefine.WidgetLuaBindingType.FText then
    self.BindingTextSources[ControllerID] = self.BindingTextSources[ControllerID] or {}
    self.BindingTextRawValues[ControllerID] = self.BindingTextRawValues[ControllerID] or {}
    self.BindingTextSources[ControllerID][Key] = TextSource
    self.BindingTextRawValues[ControllerID][Key] = RawText
    self.SavedBindingTextRawValues[Key] = RawText
    if TextSource ~= UE.ESPTextSource.FromLocalizationTable then
      self.SavedBindingTextLocalizations[Key] = nil
      _SP.UIManager.LocalizeReParser:ForgetBindingText(self.ViewModelID, ControllerID, Key)
    end
    local ConvertedRichText = self:ConvertTextToRichText(Value, ControllerID, Key)
    Value = ConvertedRichText
  end
  self:SaveBindingValueAcrossModule(Key, Value, TextSource)
  if nil == self.TableDataMonitorByControllerID[ControllerID] then
    return false
  end
  self.TableDataMonitorByControllerID[ControllerID]:AssignWithSource(Key, Value, TextSource)
  if self.MultiBindWidgetLuaBindingByControllerID[ControllerID] then
    for TargetKey, MultiBindKeyList in pairs(self.MultiBindWidgetLuaBindingByControllerID[ControllerID]) do
      if TargetKey == Key then
        for _, MultiBindKey in pairs(MultiBindKeyList) do
          if BindDataType == _SP.CommonDefine.WidgetLuaBindingType.FText then
            self.BindingTextSources[ControllerID][MultiBindKey] = TextSource
            self.BindingTextRawValues[ControllerID][MultiBindKey] = RawText
            self.SavedBindingTextRawValues[MultiBindKey] = RawText
            self.SavedBindingTextLocalizations[MultiBindKey] = self.SavedBindingTextLocalizations[Key]
            _SP.UIManager.LocalizeReParser:ForgetBindingText(self.ViewModelID, ControllerID, MultiBindKey)
          end
          self.TableDataMonitorByControllerID[ControllerID]:AssignWithSource(MultiBindKey, Value, TextSource)
        end
      end
    end
  end
  return true
end

function VM_SPGameViewModel_Lua:SetWidgetLuaBindingRichTextValue(ControllerID, Key, Value)
  local Values = self.BindingTextRawValues[ControllerID]
  if not Values or Values[Key] ~= Value then
    return
  end
  local Sources = self.BindingTextSources[ControllerID]
  self:SetWidgetLuaBindingValue(ControllerID, Key, Value, Sources and Sources[Key])
end

function VM_SPGameViewModel_Lua:SetWidgetLuaBindingValueNoControllerID(Key, Value, TextSource)
  TextSource = TextSource or UE.ESPTextSource.FromCode
  if TextSource ~= UE.ESPTextSource.FromLocalizationTable then
    self.SavedBindingTextLocalizations[Key] = nil
    _SP.UIManager.LocalizeReParser:ForgetBindingText(self.ViewModelID, nil, Key)
  end
  self.SavedBindingTextRawValues[Key] = Value
  self:SaveBindingValueAcrossModule(Key, Value, TextSource)
  for TableDataMonitorControllerID, TableDataMonitorObj in pairs(self.TableDataMonitorByControllerID) do
    if TableDataMonitorControllerID and self.ControllerMap[TableDataMonitorControllerID] then
      local BindDataType = self:GetWidgetLuaBindingType(TableDataMonitorControllerID, Key)
      if BindDataType ~= _SP.CommonDefine.WidgetLuaBindingType.None then
        self:SetWidgetLuaBindingValue(TableDataMonitorControllerID, Key, Value, TextSource)
      end
    end
  end
end

function VM_SPGameViewModel_Lua:SetWidgetLuaBindingLocalizedTextNoControllerID(Key, LocalizeID, LocalizeMark, ...)
  self.SavedBindingTextLocalizations[Key] = {
    LocalizeID = LocalizeID,
    LocalizeMark = LocalizeMark,
    Args = table.pack(...)
  }
  local LocalizedText = _SP.MultiLanguageManager:TryGetLocalizedTextForVM(LocalizeID, LocalizeMark, true, ...)
  local ConvertedRichText = _SP.RichTextUtil.TryRichTextConversation(LocalizedText)
  self.SavedBindingTextRawValues[Key] = LocalizedText
  self:SaveBindingValueAcrossModule(Key, ConvertedRichText, UE.ESPTextSource.FromLocalizationTable)
  for TableDataMonitorControllerID, TableDataMonitorObj in pairs(self.TableDataMonitorByControllerID) do
    if TableDataMonitorControllerID and self.ControllerMap[TableDataMonitorControllerID] then
      local BindDataType = self:GetWidgetLuaBindingType(TableDataMonitorControllerID, Key)
      if BindDataType ~= _SP.CommonDefine.WidgetLuaBindingType.None then
        self:SetWidgetLuaBindingLocalizedText(TableDataMonitorControllerID, Key, LocalizeID, LocalizeMark, ...)
      end
    end
  end
end

function VM_SPGameViewModel_Lua:SetWidgetLuaBindingValueByWidgetName(WidgetName, Key, Value)
  local ControllerID = self.ControllerNameToID[WidgetName]
  self:SetWidgetLuaBindingValue(ControllerID, Key, Value)
end

function VM_SPGameViewModel_Lua:BindWidgetLuaBindingKeyToTargetKey(ControllerID, Key, TargetKey)
  if nil == ControllerID then
    return
  end
  if nil == self.MultiBindWidgetLuaBindingByControllerID[ControllerID] then
    self.MultiBindWidgetLuaBindingByControllerID[ControllerID] = {}
  end
  if nil == self.MultiBindWidgetLuaBindingByControllerID[ControllerID][TargetKey] then
    self.MultiBindWidgetLuaBindingByControllerID[ControllerID][TargetKey] = {}
  end
  local CurLength = #self.MultiBindWidgetLuaBindingByControllerID[ControllerID][TargetKey]
  self.MultiBindWidgetLuaBindingByControllerID[ControllerID][TargetKey][CurLength + 1] = Key
end

function VM_SPGameViewModel_Lua:MarkWidgetLuaBindingKeyUpdateWhenAssign(ControllerID, Key)
  if nil == ControllerID or nil == Key then
    return
  end
  if nil == self.UpdateBindingKeyWhenAssignByControllerID[ControllerID] then
    self.UpdateBindingKeyWhenAssignByControllerID[ControllerID] = {}
  end
  if nil == self.UpdateBindingKeyWhenAssignByControllerID[ControllerID][Key] then
    self.UpdateBindingKeyWhenAssignByControllerID[ControllerID][Key] = true
  end
end

function VM_SPGameViewModel_Lua:MarkControllerAllMarkWidgetLuaBindingKeyUpdateWhenAssign(ControllerID)
  if self.ControllerMap[ControllerID] == nil then
    return
  end
  local Controller = self.ControllerMap[ControllerID]
  if Controller.GeneratedVMBindInfo_ReadOnly then
    for LuaBindingKey, _ in pairs(Controller.GeneratedVMBindInfo_ReadOnly) do
      self:MarkWidgetLuaBindingKeyUpdateWhenAssign(ControllerID, LuaBindingKey)
    end
  end
end

function VM_SPGameViewModel_Lua:GetWidgetLuaBindingType(ControllerID, KeyName)
  if self.ControllerMap[ControllerID] == nil then
    return _SP.CommonDefine.WidgetLuaBindingType.None
  end
  local Controller = self.ControllerMap[ControllerID]
  local BindDataType = _SP.CommonDefine.WidgetLuaBindingType.None
  BindDataType = Controller and Controller.GeneratedVMBindInfo_ReadOnly and Controller.GeneratedVMBindInfo_ReadOnly[KeyName] or BindDataType
  return BindDataType
end

function VM_SPGameViewModel_Lua:_ConstructTableDataMonitor(ControllerID, SourceDataTable)
  if self.TableDataMonitorByControllerID[ControllerID] ~= nil then
    return
  end
  local TableDataMonitorObj = _SP.UIManager.TableMonitorClass.Super:CustomConstruct_WidgetLuaBinding(ControllerID, SourceDataTable)
  TableDataMonitorObj.Delegate_OnValueChange:Bind(self, self._OnWidgetLuaBindingValueChange)
  TableDataMonitorObj.Delegate_OnValueAssign:Bind(self, self._OnWidgetLuaBindingValueAssign)
  self.TableDataMonitorByControllerID[ControllerID] = TableDataMonitorObj
  return TableDataMonitorObj
end

function VM_SPGameViewModel_Lua:SaveBindingValueAcrossModule(FieldName, Value, TextSource)
  self[FieldName] = Value
  self.SavedBindingTextSources[FieldName] = TextSource or UE.ESPTextSource.FromCode
end

function VM_SPGameViewModel_Lua:InitVMVar(ControllerId)
  local Controller = self.ControllerMap[ControllerId]
  if Controller and Controller.ParentSubModule and Controller.ParentSubModule.SubModuleConfig.ViewModelVariableTable then
    if Controller.GeneratedVMBindInfo_ReadOnly then
      for FieldName, BindDataType in pairs(Controller.GeneratedVMBindInfo_ReadOnly) do
        if Controller.WidgetBinding[FieldName] == nil then
          local VariableInfo = Controller.ParentSubModule.SubModuleConfig.ViewModelVariableTable[FieldName]
          if BindDataType == _SP.CommonDefine.WidgetLuaBindingType.FText then
            local CachedValue = self.SavedBindingTextRawValues[FieldName] or self[FieldName]
            if nil == CachedValue and VariableInfo and VariableInfo.Type == BindDataType then
              CachedValue = VariableInfo.Value
            end
            if nil ~= CachedValue then
              local Source = self.SavedBindingTextSources[FieldName]
              local Localization = Source == UE.ESPTextSource.FromLocalizationTable and self.SavedBindingTextLocalizations[FieldName]
              if Localization and Localization.ScenarioID then
                self:SetWidgetLuaBindingScenarioLocalized(ControllerId, FieldName, Localization.ScenarioID)
              elseif Localization then
                self:SetWidgetLuaBindingLocalizedText(ControllerId, FieldName, Localization.LocalizeID, Localization.LocalizeMark, table.unpack(Localization.Args, 1, Localization.Args.n))
              else
                self:SetWidgetLuaBindingValue(ControllerId, FieldName, CachedValue, Source)
              end
            end
          elseif VariableInfo and VariableInfo.Type == BindDataType then
            local Value = VariableInfo.Value
            if VariableInfo.Type == _SP.CommonDefine.WidgetLuaBindingType.FLinearColor then
              local LinearColor = _SP.BaseType.FLinearColor:new(VariableInfo.Value.R, VariableInfo.Value.G, VariableInfo.Value.B, VariableInfo.Value.A)
              Value = LinearColor
            elseif VariableInfo.Type == _SP.CommonDefine.WidgetLuaBindingType.FVector2D then
              local Vector2D = _SP.BaseType.FVector2D:new(VariableInfo.Value.X, VariableInfo.Value.Y)
              Value = Vector2D
            end
            if nil == self[FieldName] or self[FieldName] == Value then
              Controller.WidgetBinding[FieldName] = Value
            end
          end
        end
      end
    end
    for FieldName, VariableInfo in pairs(Controller.ParentSubModule.SubModuleConfig.ViewModelVariableTable) do
      if nil == self[FieldName] then
        local Value = VariableInfo.Value
        if VariableInfo.Type == _SP.CommonDefine.WidgetLuaBindingType.FLinearColor then
          local LinearColor = _SP.BaseType.FLinearColor:new(VariableInfo.Value.R, VariableInfo.Value.G, VariableInfo.Value.B, VariableInfo.Value.A)
          Value = LinearColor
        elseif VariableInfo.Type == _SP.CommonDefine.WidgetLuaBindingType.FVector2D then
          local Vector2D = _SP.BaseType.FVector2D:new(VariableInfo.Value.X, VariableInfo.Value.Y)
          Value = Vector2D
        end
        self:SetWidgetLuaBindingValueNoControllerID(FieldName, Value)
      end
    end
  end
end

function VM_SPGameViewModel_Lua:_OnWidgetLuaBindingValueChange(ControllerID, KeyName, OldValue, NewValue)
  if self:GetWidgetLuaBindingType(ControllerID, KeyName) == _SP.CommonDefine.WidgetLuaBindingType.FText then
    return
  end
  if self.UpdateBindingKeyWhenAssignByControllerID[ControllerID] == nil or self.UpdateBindingKeyWhenAssignByControllerID[ControllerID][KeyName] == nil then
    self:_TryExecuteLuaBindingValueChangeToCPP(ControllerID, KeyName, NewValue)
  end
end

function VM_SPGameViewModel_Lua:_OnWidgetLuaBindingValueAssign(ControllerID, KeyName, OldValue, NewValue, TextSource)
  if self:GetWidgetLuaBindingType(ControllerID, KeyName) == _SP.CommonDefine.WidgetLuaBindingType.FText then
    local bDirectWrite = nil == TextSource
    TextSource = TextSource or UE.ESPTextSource.FromCode
    self.BindingTextSources[ControllerID] = self.BindingTextSources[ControllerID] or {}
    self.BindingTextSources[ControllerID][KeyName] = TextSource
    if TextSource ~= UE.ESPTextSource.FromLocalizationTable then
      _SP.UIManager.LocalizeReParser:ForgetBindingText(self.ViewModelID, ControllerID, KeyName)
    end
    if bDirectWrite then
      self.SavedBindingTextLocalizations[KeyName] = nil
      self.BindingTextRawValues[ControllerID] = self.BindingTextRawValues[ControllerID] or {}
      self.BindingTextRawValues[ControllerID][KeyName] = nil
      self.SavedBindingTextRawValues[KeyName] = NewValue
      _SP.UIManager.RichTextReParser:ForgetBindingText(self.ViewModelID, ControllerID, KeyName)
    end
    self:_TryExecuteLuaBindingValueChangeToCPP(ControllerID, KeyName, NewValue, TextSource)
  else
    if nil == self.UpdateBindingKeyWhenAssignByControllerID[ControllerID] then
      return
    end
    if nil == self.UpdateBindingKeyWhenAssignByControllerID[ControllerID][KeyName] then
      return
    end
    self:_TryExecuteLuaBindingValueChangeToCPP(ControllerID, KeyName, NewValue)
  end
end

function VM_SPGameViewModel_Lua:_TryExecuteLuaBindingValueChangeToCPP(ControllerID, KeyName, Value, TextSource)
  local BindDataType = self:GetWidgetLuaBindingType(ControllerID, KeyName)
  local bAssignValueTypeValid = false
  if BindDataType == _SP.CommonDefine.WidgetLuaBindingType.int32 or BindDataType == _SP.CommonDefine.WidgetLuaBindingType.float or BindDataType == _SP.CommonDefine.WidgetLuaBindingType.double or BindDataType == _SP.CommonDefine.WidgetLuaBindingType.uint8 then
    bAssignValueTypeValid = type(Value) == "number"
  elseif BindDataType == _SP.CommonDefine.WidgetLuaBindingType.bool then
    bAssignValueTypeValid = type(Value) == "boolean"
  elseif BindDataType == _SP.CommonDefine.WidgetLuaBindingType.FText then
    Value = tostring(Value) or nil
    bAssignValueTypeValid = nil ~= Value
  else
    bAssignValueTypeValid = true
  end
  if false == bAssignValueTypeValid then
    _SP.Logger.LogWarn("VM_SPGameViewModel_Lua:_TryExecuteLuaBindingValueChangeToCPP SetWidgetBindingValue Type not match! KeyName : %s", tostring(KeyName))
    return false
  end
  self:SaveBindingValueAcrossModule(KeyName, Value, TextSource)
  if BindDataType == _SP.CommonDefine.WidgetLuaBindingType.None then
    return
  end
  local ExecuteLuaBindingValueChangeFuncName = self.LuaBindingValueChangeFuncMap[BindDataType]
  if nil == ExecuteLuaBindingValueChangeFuncName then
    return
  end
  local ExecuteLuaBindingValueChangeFunc = self[ExecuteLuaBindingValueChangeFuncName]
  if ExecuteLuaBindingValueChangeFunc then
    ExecuteLuaBindingValueChangeFunc(self, KeyName, ControllerID, Value)
    return
  end
  if self.CPPViewModel then
    self.CPPViewModel:_TryExecuteLuaBindingValueChangeToCPP(ExecuteLuaBindingValueChangeFuncName, ControllerID, KeyName, Value, TextSource)
  end
end

function VM_SPGameViewModel_Lua:ExecuteLuaBinding_LuaLinearColorToFSlateColor_ValueChange(KeyName, ControllerID, Value)
  local SlateColor = _SP.TypeConversion.toUESlateColor(Value)
  if self.CPPViewModel == nil then
    return
  end
  self.CPPViewModel:ExecuteLuaBinding_FSlateColor_ValueChange_CPP(KeyName, ControllerID, SlateColor)
end

function VM_SPGameViewModel_Lua:ExecuteLuaBinding_LuaLinearColorToFLinearColor_ValueChange(KeyName, ControllerID, Value)
  local FLinearColor = _SP.TypeConversion.toUELinearColor(Value)
  if self.CPPViewModel == nil then
    return
  end
  self.CPPViewModel:ExecuteLuaBinding_FLinearColor_ValueChange_CPP(KeyName, ControllerID, FLinearColor)
end

function VM_SPGameViewModel_Lua:ExecuteLuaBinding_Image_SetBrushFromTexture(KeyName, ControllerID, Texture2D, bMatchSize)
  if self.CPPViewModel == nil then
    return
  end
  self.CPPViewModel:ExecuteLuaBinding_Image_SetBrushFromTexture_CPP(KeyName, ControllerID, Texture2D, bMatchSize or false)
end

function VM_SPGameViewModel_Lua:ExecuteLuaBinding_CommonUserWidget_NativeSetIcon(KeyName, ControllerID, Texture2D)
  if self.CPPViewModel == nil then
    return
  end
  self.CPPViewModel:ExecuteLuaBinding_CommonUserWidget_NativeSetIcon_CPP(KeyName, ControllerID, Texture2D)
end

function VM_SPGameViewModel_Lua:UpdateLuaControllerWidgetBind(UserWidget, ControllerID, EntryWidgetIndex)
  local EntryWidgetController = self:GetWidgetLuaObjectByID(ControllerID)
  if EntryWidgetController and EntryWidgetController.bListController then
    EntryWidgetController.WidgetBP = UserWidget
    EntryWidgetController.EntryWidgetIndex = EntryWidgetIndex
  end
end

function VM_SPGameViewModel_Lua:RegisterHomeBtn(controllerID)
  self.HomeBtnControllerIDList[controllerID] = true
end

function VM_SPGameViewModel_Lua:UnRegisterHomeBtn(controllerID)
  self.HomeBtnControllerIDList[controllerID] = nil
end

function VM_SPGameViewModel_Lua:IsHomeBtnController(controllerID)
  return self.HomeBtnControllerIDList[controllerID]
end

function VM_SPGameViewModel_Lua:GetHomeBtnControllerList()
  return self.HomeBtnControllerIDList
end

function VM_SPGameViewModel_Lua:SetCPPEnableLog(bEnable)
  self.CPPViewModel.bEnableLog = bEnable
end

function VM_SPGameViewModel_Lua:LogByCheckingEnableLog(...)
  if _SP.UIManager.bEnableViewModelLog then
    _SP.Logger.Log(...)
  end
end

function VM_SPGameViewModel_Lua:LogWarnByCheckingEnableLog(...)
  if _SP.UIManager.bEnableViewModelLog then
    _SP.Logger.LogWarn(...)
  end
end

function VM_SPGameViewModel_Lua:LogWithGFrameNumberByCheckingEnableLog(...)
  if _SP.UIManager.bEnableViewModelLog then
    _SP.Logger.LogWithGFrameNumber(...)
  end
end

return VM_SPGameViewModel_Lua
