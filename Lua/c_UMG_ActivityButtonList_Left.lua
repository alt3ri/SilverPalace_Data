local c_UMG_ActivityButtonList_Left = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_ActivityButtonList_Left:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {}
  self.DelegateIDTable = {}
  self.AsyncLoadHandles = {}
  self.ButtonInfos = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_ActivityListLeftTable)
  if not self.ButtonInfos then
    _SP.Logger.LogCfgError("C_ActivityListLeftTable", nil, nil, "c_UMG_ActivityButtonList_Left: OnInitialize ButtonInfos is nil")
    return
  end
  local PathInfos = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_MainMenuPathTable)
  self.IconPath = PathInfos[3].IconPath
  if not self.IconPath then
    _SP.Logger.LogCfgError("C_MainMenuPathTable", nil, nil, "c_UMG_ActivityButtonList_Left: OnInitialize IconPath is nil")
    return
  end
  self.C_InputActionJump = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_InputActionJump)
  self.InputActionEnumToNameMap = _SP.DataManager:CreateReverseLookupTable(_SP.DataManager.DataEnumTypeConfig.InputAction)
  self.UniFallViewHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView.BP_OnEntryInitialized, self, self.OnEntryInitialized)
  self:BindSystemFunctionObserver()
  self:InitButtonInfos()
  self.OnInputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
end

function c_UMG_ActivityButtonList_Left:OnUnInitialize()
  if self.UniFallViewHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.UniFallViewHandle)
    self.UniFallViewHandle = nil
  end
  for i = 1, #self.DelegateIDTable do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.DelegateIDTable[i])
  end
  self.DelegateIDTable = {}
  self:UnbindSystemFunctionObserver()
  if self.OnInputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.OnInputDeviceChangedHandle)
    self.OnInputDeviceChangedHandle = nil
  end
end

function c_UMG_ActivityButtonList_Left:SystemJump(DelegateID, JumpID)
  _SP.SystemFunctionController:ExecuteSystemJump(JumpID, _SP.SystemFunctionController.Config.SwitchReason.UserOperation)
end

function c_UMG_ActivityButtonList_Left:OnEnterWorldState(fromState, toState)
  self:ShowByWorldState(toState.EWS)
end

function c_UMG_ActivityButtonList_Left:ShowByWorldState(WorldState)
  local MainModuleType = self.ParentSubModule.MainModule:GetModuleType()
  local showtbl = {
    [UE.EWorldState.EWS_Min] = 0,
    [UE.EWorldState.EWS_Normal] = 1,
    [UE.EWorldState.EWS_Focus] = 0,
    [UE.EWorldState.EWS_Interrogate] = 0,
    [UE.EWorldState.EWS_PreFight] = 0,
    [UE.EWorldState.EWS_Fight] = 0,
    [UE.EWorldState.EWS_PostFight] = 0,
    [UE.EWorldState.EWS_Dialogue] = 0,
    [UE.EWorldState.EWS_Die] = 0,
    [UE.EWorldState.EWS_Max] = 0
  }
  if 1 == showtbl[WorldState] then
    if MainModuleType == _SP.CommonDefine.ModuleType.BigWorld then
      self.ParentSubModule:OpenWidget(self.WidgetName)
    else
      self.ParentSubModule:CloseWidget(self.WidgetName)
    end
  else
    self.ParentSubModule:CloseWidget(self.WidgetName)
  end
end

function c_UMG_ActivityButtonList_Left:OnLeaveWorldState(fromState, toState)
end

function c_UMG_ActivityButtonList_Left:OnShow()
  self:RefreshButtonInfos()
end

function c_UMG_ActivityButtonList_Left:OnHidden()
  for _, handle in pairs(self.AsyncLoadHandles) do
    _SP.LoadManager:ReleaseLoadHandle(handle)
  end
  self.AsyncLoadHandles = {}
end

function c_UMG_ActivityButtonList_Left:UnRegisterButtonDeleagtes()
  for i = 1, #self.DelegateIDTable do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.DelegateIDTable[i])
  end
  self.DelegateIDTable = {}
end

function c_UMG_ActivityButtonList_Left:InitButtonInfos()
  if self.ButtonInfos and self.IconPath then
    self.ButtonInfos = self:CheckEnableButtonInfos(self.ButtonInfos)
    self:ResortButtonInfos(self.ButtonInfos)
    self.WidgetBP.UniFallView:BP_SetListItems(#self.ButtonInfos)
  end
end

function c_UMG_ActivityButtonList_Left:RefreshButtonInfos()
  self.ButtonInfos = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_ActivityListLeftTable)
  self:UnRegisterButtonDeleagtes()
  if self.ButtonInfos and self.IconPath then
    self.ButtonInfos = self:CheckEnableButtonInfos(self.ButtonInfos)
    self:ResortButtonInfos(self.ButtonInfos)
    self.WidgetBP.UniFallView:BP_ResetItems(#self.ButtonInfos)
  end
end

function c_UMG_ActivityButtonList_Left:BindSystemFunctionObserver()
  self.SystemHandle = {}
  self.SystemEnableID = {}
  self.SystemDisableID = {}
  self.SystemUnlockID = {}
  self.SystemLockID = {}
  local buttonInfos = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_ActivityListLeftTable)
  if not buttonInfos then
    _SP.Logger.LogCfgError("C_ActivityListLeftTable", nil, nil, "ActivityButtonList: BindSystemFunctionObserver buttonInfos is nil")
    return
  end
  for Index, ButtonInfo in ipairs(buttonInfos) do
    if not ButtonInfo.JumpID then
      _SP.Logger.LogFormat("c_UMG_ActivityButtonList_Left:BindSystemFunctionObserver : ButtonInfo JumpID is nil ")
    end
    local JumpConfig, TypeConfig, SystemFunctionGroupConfig = _SP.SystemFunctionController:GetSystemJumpConfig(ButtonInfo.JumpID)
    local bInUnlockMainModule = _SP.SystemFunctionController:IsSystemJumpValid(ButtonInfo.JumpID)
    if bInUnlockMainModule and SystemFunctionGroupConfig and SystemFunctionGroupConfig.SystemTypeList then
      for k, SystemFunctionType in pairs(SystemFunctionGroupConfig.SystemTypeList) do
        if self.SystemHandle[SystemFunctionType] == nil then
          self.SystemHandle[SystemFunctionType] = _SP.SystemFunctionController:RequestSystemObserverHandle(SystemFunctionType)
        end
        if self.SystemHandle[SystemFunctionType] ~= nil then
          self.SystemEnableID[SystemFunctionType] = self.SystemHandle[SystemFunctionType]:RegisterOnSystemFunctionEnable(self, self.OnSystemFunctionEnable)
          self.SystemDisableID[SystemFunctionType] = self.SystemHandle[SystemFunctionType]:RegisterOnSystemFunctionDisable(self, self.OnSystemFunctionDisable)
          self.SystemUnlockID[SystemFunctionType] = self.SystemHandle[SystemFunctionType]:RegisterOnSystemFunctionUnLock(self, self.OnSystemFunctionUnlock)
          self.SystemLockID[SystemFunctionType] = self.SystemHandle[SystemFunctionType]:RegisterOnSystemFunctionLock(self, self.OnSystemFunctionLock)
        end
      end
    end
  end
end

function c_UMG_ActivityButtonList_Left:UnbindSystemFunctionObserver()
  for k, v in pairs(self.SystemHandle) do
    v:UnRegisterOnSystemFunctionEnable(self.SystemEnableID[k])
    v:UnRegisterOnSystemFunctionDisable(self.SystemDisableID[k])
    v:UnRegisterOnSystemFunctionUnLock(self.SystemUnlockID[k])
    v:UnRegisterOnSystemFunctionLock(self.SystemLockID[k])
  end
  self.SystemHandle = {}
  self.SystemEnableID = {}
  self.SystemDisableID = {}
  self.SystemUnlockID = {}
  self.SystemLockID = {}
end

function c_UMG_ActivityButtonList_Left:CheckEnableButtonInfos(ButtonInfos)
  local EnableButtons = {}
  for k, ButtonInfo in ipairs(ButtonInfos) do
    if not ButtonInfo.JumpID then
      _SP.Logger.LogFormat("c_UMG_ActivityButtonList_Left:CheckEnableButtonInfos : ButtonInfo JumpID is nil ")
    end
    local JumpConfig, TypeConfig, SystemFunctionGroupConfig = _SP.SystemFunctionController:GetSystemJumpConfig(ButtonInfo.JumpID)
    local bInUnlockMainModule = _SP.SystemFunctionController:IsSystemJumpValid(ButtonInfo.JumpID)
    if bInUnlockMainModule then
      local isUnlock = _SP.SystemFunctionController:IsSystemJumpUnlock(ButtonInfo.JumpID)
      local isEnable = _SP.SystemFunctionController:IsSystemJumpEnable(ButtonInfo.JumpID)
      if isUnlock then
        EnableButtons[#EnableButtons + 1] = ButtonInfo
      end
      print("Five c_UMG_ActivityButtonList_Left", ButtonInfo.JumpID, "Unlock", isUnlock, "Enable", isEnable)
    end
  end
  return EnableButtons
end

function c_UMG_ActivityButtonList_Left:ResortButtonInfos(ButtonInfos)
  table.sort(ButtonInfos, function(a, b)
    local aPriority = a.Priority
    local bPriority = b.Priority
    if aPriority > bPriority then
      return true
    end
    return false
  end)
end

function c_UMG_ActivityButtonList_Left:OnEntryInitialized(DelegateID, Index, Widget)
  Index = Index + 1
  if Widget then
    if self.DelegateIDTable[Index] then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.DelegateIDTable[Index])
    end
    local ButtonInfo = self.ButtonInfos[Index]
    if not ButtonInfo then
      _SP.Logger.LogFormat("c_UMG_ActivityButtonList_Left:OnEntryInitialized : ButtonInfo[%s] is nil", tostring(Index))
      return
    end
    self.DelegateIDTable[Index] = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button.OnClicked, self, self.SystemJump, ButtonInfo.JumpID)
    local IconPath = table.concat({
      self.IconPath,
      ButtonInfo.IconName,
      ".",
      ButtonInfo.IconName
    })
    local handle = _SP.LoadManager:AsyncLoadAsset(IconPath, self, self.OnLoadIcon, {Widget}, "UIController")
    self.AsyncLoadHandles[handle] = handle
    self:SetInputPrompt(Widget, ButtonInfo)
  end
end

function c_UMG_ActivityButtonList_Left:SetInputPrompt(ItemWidget, ButtonInfo)
  local InputActionText = self:GetInputActionTextByJumpID(ButtonInfo.JumpID)
  if InputActionText then
    ItemWidget.UMG_InputPrompt:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    ItemWidget.UMG_InputPrompt:WBPSetText(InputActionText)
  else
    ItemWidget.UMG_InputPrompt:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_ActivityButtonList_Left:GetInputActionTextByJumpID(JumpID)
  if not (self.C_InputActionJump and self.InputActionEnumToNameMap) or not JumpID then
    return
  end
  local InputAction
  for _, Config in pairs(self.C_InputActionJump) do
    if Config.JumpID == JumpID then
      InputAction = Config.InputAction
    end
  end
  if not InputAction then
    return
  end
  local InputActionName = self.InputActionEnumToNameMap[InputAction]
  if not InputActionName then
    return
  end
  local Text = string.format("<RickTextImage_Input Key=\"%s\">", tostring(InputActionName))
  return _SP.RichTextUtil.TryRichTextConversation(Text)
end

function c_UMG_ActivityButtonList_Left:OnInputDeviceChanged()
  if not self.ButtonInfos then
    return
  end
  for index, ButtonInfo in pairs(self.ButtonInfos) do
    local Widget = self.WidgetBP.UniFallView:GetEntryWidgetFromItem(index - 1)
    if Widget then
      self:SetInputPrompt(Widget, ButtonInfo)
    end
  end
end

function c_UMG_ActivityButtonList_Left:OnKeyHappened_UIManager(bIsTrigger, UIInputEvent)
  return false
end

function c_UMG_ActivityButtonList_Left:OnSystemFunctionEnable(SystemFunctionType, params)
end

function c_UMG_ActivityButtonList_Left:OnSystemFunctionDisable(SystemFunctionType, params)
end

function c_UMG_ActivityButtonList_Left:OnSystemFunctionLock(SystemFunctionType, params)
  self:RefreshButtonInfos()
end

function c_UMG_ActivityButtonList_Left:OnSystemFunctionUnlock(SystemFunctionType, params)
  self:RefreshButtonInfos()
end

function c_UMG_ActivityButtonList_Left:GetWidgetByJumpID(JumpID)
  for Index, v in pairs(self.ButtonInfos) do
    if v.JumpID == JumpID then
      local Widget = self.WidgetBP.UniFallView:GetEntryWidgetFromItem(Index - 1)
      if Widget and Widget.Button then
        Widget = Widget.Button
      end
      return Widget
    end
  end
  _SP.Logger.Log("c_UMG_ActivityButtonList:GetWidgetByJumpID(%s)", tostring(JumpID))
  return nil
end

function c_UMG_ActivityButtonList_Left:OnLoadIcon(DelegateID, Object, widget, ErrorCode)
  if nil ~= ErrorCode and ErrorCode ~= _SP.LoadManager.LoadError.Success then
    _SP.Logger.LogError("c_UMG_ActivityButtonList_Left:OnLoadIcon load failed, DelegateID=%s, ErrorCode=%s", tostring(DelegateID), tostring(ErrorCode))
    return
  end
  if Object and widget and widget:IsValid() then
    widget.Image:SetBrushFromTexture(Object)
  else
    _SP.Logger.LogError("c_UMG_ActivityButtonList_Left:OnLoadIcon Object or widget is nil, DelegateID=%s", tostring(DelegateID))
  end
end

return c_UMG_ActivityButtonList_Left
