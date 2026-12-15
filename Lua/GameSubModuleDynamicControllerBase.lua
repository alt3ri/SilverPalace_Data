local GameSubModuleDynamicControllerBase = {}
GameSubModuleDynamicControllerBase.bIsShow = false

function GameSubModuleDynamicControllerBase:OnConstruct_ControllerBase()
  if _SP.GEnv.PrintViewModelEvent then
    _SP.Logger.LogWithGFrameNumber("GameSubModuleDynamicControllerBase:OnConstruct_ControllerBase name : %s", tostring(self.WidgetName))
  end
  self.bIsShow = false
  self.bInit = false
  self:OnConstruct()
  self.SubControllerMap = {}
end

function GameSubModuleDynamicControllerBase:OnShow_ControllerBase()
  if self.WidgetBP == nil then
    _SP.Logger.LogWarn("GameSubModuleDynamicControllerBase:OnShow_ControllerBase name : %s WidgetBP is nil", tostring(self.WidgetName))
    return
  end
  self.bIsShow = true
  if _SP.GEnv.PrintViewModelEvent then
    _SP.Logger.LogWithGFrameNumber("GameSubModuleDynamicControllerBase:OnShow_ControllerBase name : %s SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)", tostring(self.WidgetName))
  end
  if self.bListController then
    self.WidgetBP:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  end
  self:OnShow()
  self:CallSubControllerFunction("OnShow_ControllerBase")
end

function GameSubModuleDynamicControllerBase:OnHide_ControllerBase()
  if self.WidgetBP == nil then
    _SP.Logger.LogWarn("GameSubModuleDynamicControllerBase:OnHide_ControllerBase name : %s WidgetBP is nil", tostring(self.WidgetName))
    return
  end
  self.bIsShow = false
  self:OnHidden()
  self:CallSubControllerFunction("OnHide_ControllerBase")
end

function GameSubModuleDynamicControllerBase:OnInitialize_ControllerBase(WaitingList)
  self.bInit = true
  _SP.Logger.LogWithGFrameNumber("GameSubModuleDynamicControllerBase:OnInitialize_ControllerBase name : %s", tostring(self.WidgetName))
  self:CallSubControllerFunction("OnInitialize_ControllerBase")
  self:OnInitialize(WaitingList)
  self:CallSubControllerFunction("OnParentController_Initialized_ControllerBase")
end

function GameSubModuleDynamicControllerBase:OnUnInitialize_ControllerBase(bCallFromEntryReleased)
  if self.bIsShow == true then
    self:OnHide_ControllerBase()
  end
  _SP.UIManager:UILog("GameSubModuleDynamicControllerBase:OnUnInitialize_ControllerBase name : %s", tostring(self.WidgetName))
  self.ModuleEventIDTable = self.ModuleEventIDTable or {}
  for i = 1, #self.ModuleEventIDTable do
    self.ParentSubModule.MainModule.EventDispatcher:UnRegisterEvent(self.ModuleEventIDTable[i])
  end
  if not self.bListController and self.WidgetBP ~= nil and true == self.WidgetBP:IsValid() then
    self.WidgetBP:StopAllAnimations()
  end
  local parent_controller = self:GetParentController()
  if nil ~= parent_controller then
    parent_controller:CancelAllLoadIcon(self)
  end
  if not self.bListController or not bCallFromEntryReleased then
    self:UnInitializeAllSubController()
  end
  if not self.bInit then
    return
  end
  self:OnUnInitialize()
end

function GameSubModuleDynamicControllerBase:OnEntryWidgetInitialized_ControllerBase(EntryIndex, EntryWidget)
  self.WidgetBP = EntryWidget
  self.EntryWidgetIndex = EntryIndex
  self:OnInitialize_ControllerBase()
  self:OnEntryWidgetInitialized(EntryIndex, EntryWidget)
  self:OnShow_ControllerBase()
end

function GameSubModuleDynamicControllerBase:OnEntryWidgetReleased_ControllerBase(EntryIndex, EntryWidget)
  self:OnEntryWidgetReleased(EntryIndex, EntryWidget)
  self:OnUnInitialize_ControllerBase(true)
  self.EntryWidgetIndex = nil
  self.WidgetBP = nil
end

function GameSubModuleDynamicControllerBase:OnParentController_Initialized_ControllerBase()
  self:OnParentController_Initialized()
end

function GameSubModuleDynamicControllerBase:OnConstruct()
end

function GameSubModuleDynamicControllerBase:OnInitialize(WaitingList)
end

function GameSubModuleDynamicControllerBase:OnHidden()
end

function GameSubModuleDynamicControllerBase:OnShow()
end

function GameSubModuleDynamicControllerBase:OnUnInitialize()
end

function GameSubModuleDynamicControllerBase:OnParentController_Initialized()
end

function GameSubModuleDynamicControllerBase:OnEntryWidgetInitialized(EntryIndex, EntryWidget)
end

function GameSubModuleDynamicControllerBase:OnEntryWidgetReleased(EntryIndex, EntryWidget)
end

function GameSubModuleDynamicControllerBase:OnAnimationInputDisableEvent()
  local ParentController = self:GetParentController()
  if nil ~= ParentController then
    return ParentController:OnControllerFadeInAnimationEnd()
  end
end

function GameSubModuleDynamicControllerBase:PlayAnimation(_AnimationName, _StartAtTime, _NumLoopsToPlay, _PlayMode, _PlaybackSpeed, _bRestoreState, _EventName)
  local args = {
    WidgetBP = self.WidgetBP,
    AnimationName = _AnimationName or "",
    EventName = _EventName,
    AnimationParams = {
      StartAtTime = _StartAtTime or 0,
      NumLoopsToPlay = _NumLoopsToPlay or 1,
      PlayMode = _PlayMode or 0,
      RestoreState = _bRestoreState or false,
      PlaybackSpeed = 1
    }
  }
  local ParentController = self:GetParentController()
  if nil ~= ParentController then
    return ParentController:PlayUserWidgetAnimation(args)
  end
end

function GameSubModuleDynamicControllerBase:PlayUserWidgetAnimation(args)
  local ParentController = self:GetParentController()
  if nil ~= ParentController then
    return ParentController:PlayUserWidgetAnimation(args)
  end
end

function GameSubModuleDynamicControllerBase:StopAnimation(AnimationName)
  if nil == AnimationName then
    _SP.Logger.LogWithGFrameNumber("GameSubModuleDynamicControllerBase:StopAnimation AnimationName is nil")
    return
  end
  local ParentController = self:GetParentController()
  if nil ~= ParentController then
    return ParentController:StopUserWidgetAnimation(self.WidgetBP, AnimationName)
  end
end

function GameSubModuleDynamicControllerBase:StopUserWidgetAnimation(WidgetBP, AnimationName)
  local ParentController = self:GetParentController()
  if nil ~= ParentController then
    return ParentController:StopUserWidgetAnimation(WidgetBP, AnimationName)
  end
end

function GameSubModuleDynamicControllerBase:GetParentSubModule()
  return self.ParentSubModule
end

function GameSubModuleDynamicControllerBase:GetSubModuleSystem(SystemName)
  if self.ParentSubModule ~= nil then
    return self.ParentSubModule:GetSubModuleSystem(SystemName)
  end
  return nil
end

function GameSubModuleDynamicControllerBase:GetOtherSubModule(TargetSubModule)
  if self.ParentSubModule ~= nil then
    return self.ParentSubModule:GetOtherSubModule(TargetSubModule)
  end
end

function GameSubModuleDynamicControllerBase:GetEnableDebug()
  if self.ParentSubModule ~= nil then
    return self.ParentSubModule:GetEnableDebug()
  end
  return false
end

function GameSubModuleDynamicControllerBase:SetWidgetLuaBindingValue(KeyName, Value)
  self.ViewModel:SetWidgetLuaBindingValue(self.ControllerID, KeyName, Value)
end

function GameSubModuleDynamicControllerBase:SetWidgetLuaBindingLocalizedText(KeyName, LocalizeID, LocalizeMark, ...)
  self.ViewModel:SetWidgetLuaBindingLocalizedText(self.ControllerID, KeyName, LocalizeID, LocalizeMark, ...)
end

function GameSubModuleDynamicControllerBase:SetWidgetLuaBindingScenarioLocalized(KeyName, ScenarioID)
  self.ViewModel:SetWidgetLuaBindingScenarioLocalized(self.ControllerID, KeyName, ScenarioID)
end

function GameSubModuleDynamicControllerBase:BindWidgetLuaBindingKeyToTargetKey(Key, TargetKey)
  self.ViewModel:BindWidgetLuaBindingKeyToTargetKey(self.ControllerID, Key, TargetKey)
end

function GameSubModuleDynamicControllerBase:SetParentControllerID(ParentControllerID)
  self.ParentControllerID = ParentControllerID
end

function GameSubModuleDynamicControllerBase:UnregisterFromParentController()
  if self.ViewModel == nil then
    return
  end
  if nil == self.ParentControllerID then
    return
  end
  local ParentController = self.ViewModel:GetWidgetLuaObjectByID(self.ParentControllerID)
  if nil == ParentController then
    return
  end
  ParentController:UnRegisterSubController(self.ControllerID)
  self.ParentControllerID = nil
end

function GameSubModuleDynamicControllerBase:CallSubControllerFunction(FunctionName)
  if self.ViewModel == nil then
    return
  end
  if nil == self.SubControllerMap then
    _SP.Logger.LogWithGFrameNumber("GameSubModuleDynamicControllerBase:CallSubControllerFunction name : %s SubControllerMap is nil, FunctionName : %s", tostring(self.WidgetName or ""), tostring(FunctionName))
    return
  end
  for SubControllerID, _ in pairs(self.SubControllerMap) do
    local SubController = self.ViewModel:GetWidgetLuaObjectByID(SubControllerID)
    if SubController and SubController[FunctionName] then
      if self.ViewModel:IsHomeBtnController(SubControllerID) then
        if "OnShow_ControllerBase" == FunctionName or "OnHide_ControllerBase" == FunctionName then
          local RootControllerID = _SP.UIManager:GetRootUserWidgetID(SubControllerID)
          local RootController = self.ViewModel:GetWidgetLuaObjectByID(RootControllerID)
          if RootController and RootController.bShowHomeButton then
            SubController[FunctionName](SubController)
          end
        end
      elseif not SubController.bListController then
        SubController[FunctionName](SubController)
      end
    end
  end
end

function GameSubModuleDynamicControllerBase:RegisterSubController(SubControllerID)
  if SubControllerID == self.ControllerID then
    return
  end
  if self.SubControllerMap == nil then
    _SP.Logger.LogWithGFrameNumber("GameSubModuleDynamicControllerBase:RegisterSubController name : %s SubControllerMap is nil", tostring(self.WidgetName or ""))
    return
  end
  local SubController = self.ViewModel:GetWidgetLuaObjectByID(SubControllerID)
  if SubController then
    if SubController.UnregisterFromParentController then
      SubController:UnregisterFromParentController()
    end
    SubController:SetParentControllerID(self.ControllerID)
    self.SubControllerMap[SubControllerID] = true
  end
end

function GameSubModuleDynamicControllerBase:UnInitializeAllSubController()
  local CacheSubControllerMap = self.SubControllerMap or {}
  for SubControllerID, _ in pairs(CacheSubControllerMap) do
    _SP.UIManager.UILoader:DestroyCreatedDynamicController(SubControllerID)
  end
  self.SubControllerMap = {}
end

function GameSubModuleDynamicControllerBase:UnRegisterSubController(SubControllerID)
  if self.SubControllerMap == nil then
    _SP.Logger.LogWithGFrameNumber("GameSubModuleDynamicControllerBase:UnRegisterSubController name : %s SubControllerMap is nil", tostring(self.WidgetName or ""))
    return
  end
  self.SubControllerMap[SubControllerID] = nil
end

function GameSubModuleDynamicControllerBase:GetParentController()
  if self.ParentControllerID == nil or nil == self.ViewModel then
    return nil
  end
  return self.ViewModel:GetWidgetLuaObjectByID(self.ParentControllerID)
end

function GameSubModuleDynamicControllerBase:GetIconLoader()
  local parent_controller = self:GetParentController()
  return nil ~= parent_controller and parent_controller:GetIconLoader() or nil
end

function GameSubModuleDynamicControllerBase:LoadIconList(asset_path_list, lua_object, callback, ...)
  local parent_controller = self:GetParentController()
  return nil ~= parent_controller and parent_controller:LoadIconList(asset_path_list, lua_object, callback, ...)
end

function GameSubModuleDynamicControllerBase:LoadIcon(asset_path, lua_object, callback, ...)
  local parent_controller = self:GetParentController()
  return nil ~= parent_controller and parent_controller:LoadIcon(asset_path, lua_object, callback, ...)
end

function GameSubModuleDynamicControllerBase:SyncLoadIcon(asset_path, lua_object, callback, ...)
  local parent_controller = self:GetParentController()
  return nil ~= parent_controller and parent_controller:SyncLoadIcon(asset_path, lua_object, callback, ...)
end

function GameSubModuleDynamicControllerBase:CancelLoadIcon(lua_object, callback)
  local parent_controller = self:GetParentController()
  if nil ~= parent_controller then
    parent_controller:CancelLoadIcon(lua_object, callback)
  end
end

function GameSubModuleDynamicControllerBase:CancelAllLoadIcon(lua_object)
  local parent_controller = self:GetParentController()
  if nil ~= parent_controller then
    parent_controller:CancelAllLoadIcon(lua_object)
  end
end

return GameSubModuleDynamicControllerBase
