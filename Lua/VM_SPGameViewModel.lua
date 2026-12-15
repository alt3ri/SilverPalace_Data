local VM_SPGameViewModel = UnLua.Class()

function VM_SPGameViewModel:OnViewModelInitialize()
  self:LogWithGFrameNumberByCheckingEnableLog("VM_SPGameViewModel:OnViewModelInitialize")
  self.ControllerIDToLuaViewModelID = {}
  self.ViewModelIDToLuaObject = {}
  self.SubLuaControllerConfig = {}
  local ok, Config = pcall(require, "Global/GlobalSystem/UIManager/SubDynamicController/SubLuaControllerConfig")
  if ok and type(Config) == "table" then
    self.SubLuaControllerConfig = Config
  else
    _SP.Logger.LogError("VM_SPGameViewModel:OnViewModelInitialize load SubLuaControllerConfig failed, fallback to empty. err=%s", tostring(Config))
  end
end

function VM_SPGameViewModel:OnViewModelUnInitialize()
end

function VM_SPGameViewModel:RegisterLuaViewModel(ViewModelID, LuaObject)
  self.ViewModelIDToLuaObject[ViewModelID] = LuaObject
end

function VM_SPGameViewModel:RegisterControllerIDToViewModelID(ControllerID, ViewModelID)
  self.ControllerIDToLuaViewModelID[ControllerID] = ViewModelID
end

function VM_SPGameViewModel:UnRegisterControllerIDToViewModelID(ControllerID)
  self.ControllerIDToLuaViewModelID[ControllerID] = nil
end

function VM_SPGameViewModel:UnRegisterLuaViewModel(ViewModelID)
  self.ViewModelIDToLuaObject[ViewModelID] = nil
end

function VM_SPGameViewModel:GetLuaViewModelByControllerID(ControllerID)
  if self.ControllerIDToLuaViewModelID[ControllerID] == nil then
    return nil
  end
  return self.ViewModelIDToLuaObject[self.ControllerIDToLuaViewModelID[ControllerID]]
end

function VM_SPGameViewModel:GetWidgetLuaObject(WidgetName)
  local ControllerID = self.ControllerNameToID[WidgetName]
  if nil == ControllerID then
    return nil
  end
  return self:GetWidgetLuaObjectByID(ControllerID)
end

function VM_SPGameViewModel:GetWidgetLuaObjectByID(ControllerID)
  local ViewModel_Lua = self:GetLuaViewModelByControllerID(ControllerID)
  if nil == ViewModel_Lua then
    return nil
  end
  return ViewModel_Lua:GetWidgetLuaObjectByID(ControllerID)
end

function VM_SPGameViewModel:RequestUINavigationActionBar(ControllerID, SelectedStyle, SlotWidget)
  return _SP.UIManager:RequestUINavigationActionBar(ControllerID, SelectedStyle, SlotWidget)
end

function VM_SPGameViewModel:ReleaseUINavigationActionBar(ControllerID)
  return _SP.UIManager:ReleaseUINavigationActionBar(ControllerID)
end

function VM_SPGameViewModel:UpdateUINavigationActionBar(ControllerID, EntryInfos)
  return _SP.UIManager:UpdateUINavigationActionBar(ControllerID, EntryInfos)
end

function VM_SPGameViewModel:GetNavigationCustomDefaultFocus(ControllerID)
  local LuaViewModel = self:GetLuaViewModelByControllerID(ControllerID)
  if LuaViewModel then
    return LuaViewModel:GetNavigationCustomDefaultFocus()
  end
  return nil
end

function VM_SPGameViewModel:_GetConvertedTextFromLocalizationIdsAndTryRemember(ControllerID, KeyNames, LocalizationIds)
  local LuaViewModel = self:GetLuaViewModelByControllerID(ControllerID)
  if LuaViewModel then
    return LuaViewModel:_GetConvertedTextFromLocalizationIdsAndTryRemember(ControllerID, KeyNames, LocalizationIds)
  end
  return {}
end

function VM_SPGameViewModel:ExecuteVMEvent(ControllerID, EventName, ...)
  local LuaViewModel = self:GetLuaViewModelByControllerID(ControllerID)
  if LuaViewModel then
    return LuaViewModel:ExecuteVMEvent(ControllerID, EventName, ...)
  end
end

function VM_SPGameViewModel:OnViewModelEventExecute(ControllerID, EventBindInfo)
  if _SP.GEnv.PrintViewModelEvent then
    self:LogByCheckingEnableLog(string.format("VM_SPGameViewModel:OnViewModelEventExecute EventName : %s", EventBindInfo.EventName))
  end
  if _SP.UIManager:IsDispatchingGamepadBInCoolDown(ControllerID, EventBindInfo.EventName) then
    return
  end
  local EntryWidgetIndex = EventBindInfo.EntryWidgetIndex > 0 and EventBindInfo.EntryWidgetIndex or nil
  self:ExecuteVMEvent(ControllerID, EventBindInfo.EventName, EntryWidgetIndex)
end

function VM_SPGameViewModel:OnViewModelWidgetAnimationEventExecute(ControllerID)
  local LuaViewModel = self:GetLuaViewModelByControllerID(ControllerID)
  if LuaViewModel then
    return LuaViewModel:OnViewModelWidgetAnimationEventExecute(ControllerID)
  end
end

function VM_SPGameViewModel:OnViewModelEventExecute_OnEditableTextBoxChangedEvent(ControllerID, EventBindInfo, Text)
  if _SP.GEnv.PrintViewModelEvent then
    self:LogByCheckingEnableLog(string.format("VM_SPGameViewModel:OnViewModelEventExecute_Implementation EventName : %s", EventBindInfo.EventName))
  end
  local EntryWidgetIndex = EventBindInfo.EntryWidgetIndex > 0 and EventBindInfo.EntryWidgetIndex or nil
  self:ExecuteVMEvent(ControllerID, EventBindInfo.EventName, Text, EntryWidgetIndex)
end

function VM_SPGameViewModel:OnViewModelEventExecute_OnEditableTextBoxCommittedEvent(ControllerID, EventBindInfo, Text, CommittedEvent)
  if _SP.GEnv.PrintViewModelEvent then
    self:LogByCheckingEnableLog(string.format("VM_SPGameViewModel:OnViewModelEventExecute_OnEditableTextBoxCommittedEvent EventName : %s", EventBindInfo.EventName))
  end
  local EntryWidgetIndex = EventBindInfo.EntryWidgetIndex > 0 and EventBindInfo.EntryWidgetIndex or nil
  self:ExecuteVMEvent(ControllerID, EventBindInfo.EventName, Text, CommittedEvent, EntryWidgetIndex)
end

function VM_SPGameViewModel:OnViewModelEventExecute_OnCheckBoxComponentStateChanged(ControllerID, EventBindInfo, bIsChecked)
  if _SP.GEnv.PrintViewModelEvent then
    self:LogByCheckingEnableLog(string.format("VM_SPGameViewModel:OnViewModelEventExecute_OnEditableTextBoxCommittedEvent EventName : %s", EventBindInfo.EventName))
  end
  local EntryWidgetIndex = EventBindInfo.EntryWidgetIndex > 0 and EventBindInfo.EntryWidgetIndex or nil
  self:ExecuteVMEvent(ControllerID, EventBindInfo.EventName, bIsChecked, EntryWidgetIndex)
end

function VM_SPGameViewModel:OnViewModelEventExecute_FloatChanged(ControllerID, EventBindInfo, Value)
  if _SP.GEnv.PrintViewModelEvent then
    self:LogByCheckingEnableLog(string.format("VM_SPGameViewModel:OnViewModelEventExecute_OnEditableTextBoxCommittedEvent EventName : %s", EventBindInfo.EventName))
  end
  local EntryWidgetIndex = EventBindInfo.EntryWidgetIndex > 0 and EventBindInfo.EntryWidgetIndex or nil
  self:ExecuteVMEvent(ControllerID, EventBindInfo.EventName, Value, EntryWidgetIndex)
end

function VM_SPGameViewModel:OnViewModelEventExecute_OnEntryWidgetInitialized(ControllerID, EventBindInfo, EntryIndex, EntryWidget, EntryWidgetControllerID)
  if _SP.GEnv.PrintViewModelEvent then
    self:LogByCheckingEnableLog(string.format("VM_SPGameViewModel:OnViewModelEventExecute_OnEntryWidgetInitialized EventName : %s", EventBindInfo.EventName))
  end
  if EntryWidgetControllerID > 0 then
    local ParentController = self:GetWidgetLuaObjectByID(ControllerID)
    if ParentController then
      ParentController:RegisterSubController(EntryWidgetControllerID)
    end
    self:ExecuteVMEvent(EntryWidgetControllerID, "OnEntryWidgetInitialized_ControllerBase", EntryIndex, EntryWidget)
  end
  self:ExecuteVMEvent(ControllerID, EventBindInfo.EventName, EntryIndex, EntryWidget, EntryWidgetControllerID)
end

function VM_SPGameViewModel:OnViewModelEventExecute_OnEntryWidgetReleased(ControllerID, EventBindInfo, EntryIndex, EntryWidget, EntryWidgetControllerID)
  if _SP.GEnv.PrintViewModelEvent then
    self:LogByCheckingEnableLog(string.format("VM_SPGameViewModel:OnViewModelEventExecute_OnEntryWidgetReleased EventName : %s", EventBindInfo.EventName))
  end
  self:ExecuteVMEvent(ControllerID, EventBindInfo.EventName, EntryIndex, EntryWidget, EntryWidgetControllerID)
  if EntryWidgetControllerID > 0 then
    self:ExecuteVMEvent(EntryWidgetControllerID, "OnEntryWidgetReleased_ControllerBase", EntryIndex, EntryWidget)
    _SP.UIManager.UILoader:DestroyCreatedDynamicController(EntryWidgetControllerID)
  end
end

function VM_SPGameViewModel:OnViewModelLuaBindingExecuted_CheckBoxStateChanged(ControllerID, NewValue)
  local Controller = self:GetWidgetLuaObjectByID(ControllerID)
  if nil == Controller then
    self:LogWithGFrameNumberByCheckingEnableLog("VM_SPGameViewModel:OnViewModelLuaBindingExecuted_CheckBoxStateChanged Controller is nil. ControllerID : %s", tostring(ControllerID))
    return
  end
end

local CurrentWorldState

function VM_SPGameViewModel:OnUIInputHappened(ControllerID, bPressed, UIInputEvent)
  local Controller = self:GetWidgetLuaObjectByID(ControllerID)
  if nil == Controller then
    self:LogWithGFrameNumberByCheckingEnableLog("VM_SPGameViewModel:OnUIInputHappened Controller is nil. ControllerID : %s bPressed : %s InputLogicKey : %s", tostring(ControllerID), tostring(bPressed), tostring(UIInputEvent.InputLogicKey))
    return false
  end
  local UIManagerSubModule = _SP.ModuleManager:GetSubModule("UIManager")
  local fun = Controller.OnKeyHappened_UIManager
  local bExecuteFunc = false
  if type(fun) == "function" then
    bExecuteFunc = fun(Controller, bPressed, UIInputEvent)
    if true == bExecuteFunc and (UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_Q or UIInputEvent.InputLogicKey == _SP.DataManager.DataEnumTypeConfig.InputLogicKey.LK_Key_E) then
      CurrentWorldState = _SP.WorldStateSystem:GetCurrentWorldState()
      if CurrentWorldState == UE.EWorldState.EWS_Interactive or CurrentWorldState == UE.EWorldState.EWS_Dialogue or CurrentWorldState == UE.EWorldState.EWS_UISystem then
        _SP.AudioUtil.PlayAudioAt2DSync(14014, "VM_SPGameViewModel:OnUIInputHappened Q or E")
      end
    end
  end
  if false == bExecuteFunc or nil == bExecuteFunc then
    fun = Controller.OnKeyHappened_ControllerBase
    if type(fun) == "function" then
      bExecuteFunc = fun(Controller, bPressed, UIInputEvent)
    end
  end
  return bExecuteFunc
end

function VM_SPGameViewModel:UpdateUIInputConsumeInfo(bPressed, InputConsumeInfo)
end

function VM_SPGameViewModel:_TryExecuteLuaBindingValueChangeToCPP(ExecuteLuaBindingValueChangeFuncName, ControllerID, KeyName, Value, TextSource)
  local ExecuteLuaBindingValueChangeFunc = self[ExecuteLuaBindingValueChangeFuncName]
  if nil == ExecuteLuaBindingValueChangeFunc then
    return
  end
  if nil ~= TextSource then
    ExecuteLuaBindingValueChangeFunc(self, KeyName, ControllerID, Value, TextSource)
  else
    ExecuteLuaBindingValueChangeFunc(self, KeyName, ControllerID, Value)
  end
end

function VM_SPGameViewModel:ExecuteLuaBinding_LuaLinearColorToFSlateColor_ValueChange(KeyName, ControllerID, Value)
  local SlateColor = _SP.TypeConversion.toUESlateColor(Value)
  self:ExecuteLuaBinding_FSlateColor_ValueChange_CPP(KeyName, ControllerID, SlateColor)
end

function VM_SPGameViewModel:ExecuteLuaBinding_LuaLinearColorToFLinearColor_ValueChange(KeyName, ControllerID, Value)
  local FLinearColor = _SP.TypeConversion.toUELinearColor(Value)
  self:ExecuteLuaBinding_FLinearColor_ValueChange_CPP(KeyName, ControllerID, FLinearColor)
end

function VM_SPGameViewModel:ExecuteLuaBinding_Image_SetBrushFromTexture(KeyName, ControllerID, Texture2D, bMatchSize)
  self:ExecuteLuaBinding_Image_SetBrushFromTexture_CPP(KeyName, ControllerID, Texture2D, bMatchSize or false)
end

function VM_SPGameViewModel:ExecuteLuaBinding_CommonUserWidget_NativeSetIcon(KeyName, ControllerID, Texture2D)
  self:ExecuteLuaBinding_CommonUserWidget_NativeSetIcon_CPP(KeyName, ControllerID, Texture2D)
end

function VM_SPGameViewModel:CreateLuaControllerFromCPP(ControllerName, UserWidget, ParentControllerID, WidgetNameInWidgetTree, WidgetPath, EntryWidgetIndex)
  _SP.Logger.LogFormat("VM_SPGameViewModel:CreateLuaControllerFromCPP ControllerName=%s WidgetPath=:%s", tostring(ControllerName), tostring(WidgetPath))
  local CreatedControllerID = -1
  if nil == UserWidget then
    _SP.Logger.LogFormat("VM_SPGameViewModel:CreateLuaControllerFromCPP UserWidget is nil. ControllerName=%s", tostring(ControllerName))
    return CreatedControllerID
  end
  if type(ControllerName) ~= "string" then
    _SP.Logger.LogFormat("VM_SPGameViewModel:CreateLuaControllerFromCPP ControllerName is invalid")
    return CreatedControllerID
  end
  local ParentLuaViewModel = self:GetLuaViewModelByControllerID(ParentControllerID)
  if nil == ParentLuaViewModel then
    _SP.Logger.LogWarn("VM_SPGameViewModel:CreateLuaControllerFromCPP ParentLuaViewModel nil. ParentControllerID=%s ControllerName=%s", tostring(ParentControllerID), tostring(ControllerName))
    return CreatedControllerID
  end
  local ParentSubModule = ParentLuaViewModel.ParentSubModule
  local WidgetInfo = self:FindSubLuaControllerEntry(ParentSubModule, WidgetPath, ControllerName, WidgetNameInWidgetTree)
  if nil == WidgetInfo then
    _SP.Logger.LogWarn("VM_SPGameViewModel:CreateLuaControllerFromCPP entry not found. WidgetPath=%s ControllerName=%s", tostring(WidgetPath), tostring(ControllerName))
    return CreatedControllerID
  end
  local ControllerID = _SP.UIManager.UILoader:CreateDynamicControllerFromExistingUserWidget(UserWidget, ParentSubModule, ParentControllerID, WidgetInfo, EntryWidgetIndex, WidgetNameInWidgetTree)
  CreatedControllerID = ControllerID or CreatedControllerID
  return CreatedControllerID
end

function VM_SPGameViewModel:UpdateLuaControllerWidgetBindFromCPP(UserWidget, ParentControllerID, ControllerID, EntryWidgetIndex)
  local LuaViewModel = self:GetLuaViewModelByControllerID(ControllerID)
  if LuaViewModel then
    return LuaViewModel:UpdateLuaControllerWidgetBind(UserWidget, ControllerID, EntryWidgetIndex)
  end
end

function VM_SPGameViewModel:FindSubLuaControllerEntry(ParentSubModule, WidgetPath, ControllerName, WidgetNameInWidgetTree)
  if nil ~= ParentSubModule and nil ~= ParentSubModule.SubModuleConfig then
    local DynamicWidgetList = ParentSubModule.SubModuleConfig.DynamicWidgetList
    if type(DynamicWidgetList) == "table" then
      local FoundIndex
      local bWidgetTreeNameMatch = false
      for i = 1, #DynamicWidgetList do
        local Entry = DynamicWidgetList[i]
        if type(Entry) == "table" and Entry.WidgetPath == WidgetPath then
          if nil == FoundIndex then
            FoundIndex = i
          elseif not bWidgetTreeNameMatch then
            self:LogWarnByCheckingEnableLog("VM_SPGameViewModel:FindSubLuaControllerEntry Multiple entries with the same WidgetPath. WidgetPath=%s", tostring(WidgetPath))
          end
          if Entry.WidgetNameInWidgetTree and Entry.WidgetNameInWidgetTree == WidgetNameInWidgetTree then
            if bWidgetTreeNameMatch then
              self:LogWarnByCheckingEnableLog("VM_SPGameViewModel:FindSubLuaControllerEntry Multiple entries with the same WidgetNameInWidgetTree. WidgetPath=%s WidgetNameInWidgetTree=%s", tostring(WidgetPath), tostring(WidgetNameInWidgetTree))
              break
            else
              FoundIndex = i
              bWidgetTreeNameMatch = true
            end
          end
        end
      end
      if FoundIndex then
        return DynamicWidgetList[FoundIndex]
      end
    end
  end
  local Config = self.SubLuaControllerConfig
  if type(Config) ~= "table" then
    return nil
  end
  local EntryArray = Config[WidgetPath]
  if type(EntryArray) ~= "table" then
    return nil
  end
  if "" == ControllerName then
    return nil
  end
  for i = 1, #EntryArray do
    local Entry = EntryArray[i]
    if type(Entry) == "table" and Entry.ControllerName == ControllerName then
      return {
        ControllerName = Entry.ControllerName,
        WidgetPath = WidgetPath,
        LuaFile = Entry.LuaFile,
        InputBindingList = Entry.InputBindingList
      }
    end
  end
  return nil
end

function VM_SPGameViewModel:OnWidgetParserUserWidgetConstruct_AutoControllerCreated(ControllerID, ParentControllerID, WidgetName)
  local LuaViewModel = self:GetLuaViewModelByControllerID(ControllerID)
  if not LuaViewModel then
    _SP.Logger.LogWarn("VM_SPGameViewModel:OnWidgetParserUserWidgetConstruct_AutoControllerCreated LuaViewModel is nil")
    return
  end
  local EventName = string.format("BindEvent_%s_AutoControllerCreated", WidgetName)
  LuaViewModel:ExecuteVMEvent(ParentControllerID, EventName, ControllerID, WidgetName)
end

function VM_SPGameViewModel:SetCPPEnableLog(bEnable)
  self.bEnableLog = bEnable
end

function VM_SPGameViewModel:LogByCheckingEnableLog(...)
  if _SP.UIManager.bEnableViewModelLog then
    _SP.Logger.Log(...)
  end
end

function VM_SPGameViewModel:LogWarnByCheckingEnableLog(...)
  if _SP.UIManager.bEnableViewModelLog then
    _SP.Logger.LogWarn(...)
  end
end

function VM_SPGameViewModel:LogWithGFrameNumberByCheckingEnableLog(...)
  if _SP.UIManager.bEnableViewModelLog then
    _SP.Logger.LogWithGFrameNumber(...)
  end
end

return VM_SPGameViewModel
