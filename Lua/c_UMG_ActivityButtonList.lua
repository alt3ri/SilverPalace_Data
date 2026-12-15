local c_UMG_ActivityButtonList = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleControllerBase)

function c_UMG_ActivityButtonList:OnInitialize()
  self.GeneratedVMBindInfo_ReadOnly = {
    Btn_Toggle_UMG_Common_RedDot_Visibility = _SP.CommonDefine.WidgetLuaBindingType.uint8
  }
  self.DelegateIDTable = {}
  self.FoldDelegateIDTable = {}
  self.RedDotWidgetRegisterIDTable = {}
  self.FoldRedDotWidgetRegisterIDTable = {}
  self.LetterRecvRegisterID = nil
  self.LetterReadRegisterID = nil
  self.LetterSubModule = self.ParentSubModule:GetOtherSubModule("Letter")
  self.RedDotUIModule = self:GetOtherSubModule("RedDotUI")
  self.QuickWheelModule = self:GetOtherSubModule("QuickWheelModule")
  self.bLetterEntryVisible = false
  self.CppEventID = _SP.CppEventCenter:RegisterCppEvent(UE.ESPGameLuaEvent.OnPlayerToggleAlt, self, self.OnPlayerToggleAlt)
  self.ButtonInfos = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_ActivityListTable)
  if not self.ButtonInfos then
    _SP.Logger.LogCfgError("C_ActivityListTable", nil, nil, "ActivityButtonList: OnInitialize ButtonInfos is nil")
    return
  end
  self.ButtonWhiteListInfos = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_ActivityListWhiteListTable)
  if not self.ButtonWhiteListInfos then
    _SP.Logger.LogCfgError("C_ActivityListWhiteListTable", nil, nil, "ActivityButtonList: OnInitialize ButtonInfos is nil")
    return
  end
  self.ButtonBlackListActivityIDMap = {}
  local world_region_module = self:GetOtherSubModule("WorldRegionModule")
  local map_id = nil ~= world_region_module and tonumber(world_region_module:GetCurrentMapID()) or nil
  if map_id then
    local BlackListConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_ActivityListBlackListTable, map_id)
    if BlackListConfig and BlackListConfig.ActivityIDList then
      for _, ActID in pairs(BlackListConfig.ActivityIDList) do
        self.ButtonBlackListActivityIDMap[ActID] = true
        _SP.Logger.LogFormat("c_UMG_ActivityButtonList:OnInitialize : BlackListConfig ActivityID[%s] is blacklisted", tostring(ActID))
      end
    end
  end
  local PathInfos = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_MainMenuPathTable)
  self.IconPath = PathInfos[2].IconPath
  if not self.IconPath then
    _SP.Logger.LogCfgError("C_MainMenuPathTable", nil, nil, "ActivityButtonList: OnInitialize IconPath is nil")
    return
  end
  self.IconLoader = _SP.UIManager:CreateIconLoader(self.WidgetName)
  self.UniFallViewHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView.BP_OnEntryInitialized, self, self.OnEntryInitialized)
  self.UniFallViewReleasedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView.BP_OnEntryReleased, self, self.OnEntryReleased)
  self.UniFallViewExpandHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_Expand.BP_OnEntryInitialized, self, self.OnFoldEntryInitialized, true)
  self.UniFallViewExpandReleasedHandle = _SP.DelegateEntry:RegisterEntryInitializedDelegate(self.WidgetBP.UniFallView_Expand.BP_OnEntryReleased, self, self.OnFoldEntryReleased)
  self:BindSystemFunctionObserver()
  self:InitButtonInfos()
  self:RegisterLetterDelegate()
  self.InputSystem = self:GetOtherSubModule("InputSystem")
  self.DebtSubModule = self:GetOtherSubModule("Debt")
  if self.DebtSubModule then
    self.DebtStateChangeBindId = self.DebtSubModule:RegisterDebtStateChangeDelegate(self, self.OnDebtStateChanged)
  end
  self.Timer_Show = _SP.DeclarationUtil.LuaTimerEvent()
  self.Timer_Show:Bind(self, self.BindEvent_Btn_Toggle_Button_OnClicked)
  self.Timer_Show:Reset()
  self.TimeOfShow = 3
  self.WidgetBP.UniFallView_Expand:SetVisibility(UE.ESlateVisibility.Collapsed)
  self.IsExpandVisible = true
  self.IsShowStaminaTip = true
  self.Timer_ShowStaminaTip = _SP.DeclarationUtil.LuaTimerEvent()
  self.Timer_ShowStaminaTip:Bind(self, self.RefreshStaminaTip)
  self.Timer_ShowStaminaTip:Reset()
end

function c_UMG_ActivityButtonList:OnUnInitialize()
  if self.UniFallViewHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.UniFallViewHandle)
    self.UniFallViewHandle = nil
  end
  if self.UniFallViewReleasedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.UniFallViewReleasedHandle)
    self.UniFallViewReleasedHandle = nil
  end
  if self.UniFallViewExpandHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.UniFallViewExpandHandle)
    self.UniFallViewExpandHandle = nil
  end
  if self.UniFallViewExpandReleasedHandle then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.UniFallViewExpandReleasedHandle)
    self.UniFallViewExpandReleasedHandle = nil
  end
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  if self.Timer_Show then
    self.Timer_Show:UnBind()
    self.Timer_Show = nil
  end
  if self.Timer_ShowStaminaTip then
    self.Timer_ShowStaminaTip:UnBind()
    self.Timer_ShowStaminaTip = nil
  end
  _SP.CppEventCenter:UnRegisterCppEvent(self.CppEventID)
  if nil ~= self.Handle_OnFoldMenuInputHandle and nil ~= self.InputSystem then
    self.InputSystem:UnBindInputStateAndInputActionForOtherSystem(self.Handle_OnFoldMenuInputHandle)
    self.Handle_OnFoldMenuInputHandle = nil
  end
  self:UnRegisterButtonDelegates()
  self:UnRegisterFoldButtonDelegates()
  self:UnRegisterRedDotWidget()
  self:UnBindToggleFoldButtonRedDot()
  self:UnbindSystemFunctionObserver()
  self:UnRegisterLetterDelegate()
  if self.DebtStateChangeBindId and self.DebtSubModule then
    self.DebtSubModule:UnRegisterDebtStateChangeDelegate(self.DebtStateChangeBindId)
    self.DebtStateChangeBindId = nil
  end
  self.DebtSubModule = nil
end

function c_UMG_ActivityButtonList:SystemJump(DelegateID, JumpID, RedDotID)
  self:UpdateExpand(true)
  if self.QuickWheelModule then
    local helper = self.QuickWheelModule:GetMenu_TrackHelper()
    if helper and helper.ReportHomeButtonClick then
      helper:ReportHomeButtonClick(JumpID, RedDotID)
    end
  end
  _SP.SystemFunctionController:ExecuteSystemJump(JumpID, _SP.SystemFunctionController.Config.SwitchReason.UserOperation)
end

function c_UMG_ActivityButtonList:OnEnterWorldState(fromState, toState)
  if toState.EWS == UE.EWorldState.EWS_Focus then
    self:UpdateExpand(true)
  end
end

function c_UMG_ActivityButtonList:OnShow()
  self.OnCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
  self.InputDeviceChangedHandle = _SP.GameSettingSystem:RegisterInputDeviceChangedDelegate(self, self.OnInputDeviceChanged)
  self:OnInputDeviceChanged(_SP.GameSettingSystem:GetCurrentInputDevice())
  self:RefreshButtonInfos()
  self:UpdateToggleFoldButtonRedDotBind()
  self:RefreshStaminaTip()
  self:UpdateExpand(true)
  self:RefreshDebtTips()
  if self.Timer_ShowStaminaTip then
    self.Timer_ShowStaminaTip:Reset()
    self.Timer_ShowStaminaTip:Start(false, self.TimeOfShow)
  end
end

function c_UMG_ActivityButtonList:OnHidden()
  self:UnHoverAllButton()
  self.Timer_Show:Pause()
  if self.Timer_ShowStaminaTip then
    self.Timer_ShowStaminaTip:Pause()
  end
  if self.OnCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.OnCoreTickHandle)
    self.OnCoreTickHandle = nil
  end
  if self.InputDeviceChangedHandle then
    _SP.GameSettingSystem:UnRegisterInputDeviceChangedDelegate(self.InputDeviceChangedHandle)
    self.InputDeviceChangedHandle = nil
  end
  self.bAlwaysVisible = nil
  self:UpdateExpand(true)
end

function c_UMG_ActivityButtonList:OnSwitchFoldMenu()
  self:BindEvent_Btn_Toggle_Button_OnClicked()
end

function c_UMG_ActivityButtonList:SetIsAlwaysVisible(bAlwaysVisible)
  self.bAlwaysVisible = bAlwaysVisible
end

function c_UMG_ActivityButtonList:GetIsExpandVisible()
  return self.IsExpandVisible
end

function c_UMG_ActivityButtonList:UnHoverAllButton()
  local num = self.WidgetBP.UniFallView:GetListItems()
  for i = 1, num do
    local widget = self.WidgetBP.UniFallView:GetEntryWidgetFromItem(i - 1)
    if widget and widget.Img_Hover then
      widget.Img_Hover:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  end
  local num = self.WidgetBP.UniFallView_Expand:GetListItems()
  for i = 1, num do
    local widget = self.WidgetBP.UniFallView_Expand:GetEntryWidgetFromItem(i - 1)
    if widget and widget.Img_Hover then
      widget.Img_Hover:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  end
end

function c_UMG_ActivityButtonList:UnRegisterButtonDelegates()
  for i = 1, #self.DelegateIDTable do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.DelegateIDTable[i].OnClicked)
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.DelegateIDTable[i].OnHovered)
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.DelegateIDTable[i].OnUnHovered)
    self.DelegateIDTable[i] = nil
  end
  self.DelegateIDTable = {}
end

function c_UMG_ActivityButtonList:UnRegisterFoldButtonDelegates()
  for i = 1, #self.FoldDelegateIDTable do
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.FoldDelegateIDTable[i].OnClicked)
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.FoldDelegateIDTable[i].OnHovered)
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.FoldDelegateIDTable[i].OnUnHovered)
    self.FoldDelegateIDTable[i] = nil
  end
  self.FoldDelegateIDTable = {}
end

function c_UMG_ActivityButtonList:UnRegisterRedDotWidget()
  for Index, RedDotWidgetRegisterID in pairs(self.RedDotWidgetRegisterIDTable) do
    if self.RedDotUIModule then
      self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(RedDotWidgetRegisterID)
    end
  end
  self.RedDotWidgetRegisterIDTable = {}
  self:UnFoldRegisterRedDotWidget()
end

function c_UMG_ActivityButtonList:UnFoldRegisterRedDotWidget()
  for Index, RedDotWidgetRegisterID in pairs(self.FoldRedDotWidgetRegisterIDTable) do
    if self.RedDotUIModule then
      self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(RedDotWidgetRegisterID)
    end
  end
  self.FoldRedDotWidgetRegisterIDTable = {}
end

function c_UMG_ActivityButtonList:InitButtonInfos()
  if self.ButtonInfos and self.IconPath and self.ButtonWhiteListInfos then
    self.ButtonInfos, self.FoldEnableButtons = self:CheckEnableButtonInfos(self.ButtonInfos, self.ButtonWhiteListInfos, self.ButtonBlackListActivityIDMap)
    self.WidgetBP.UniFallView:BP_SetListItems(#self.ButtonInfos)
    self.WidgetBP.UniFallView_Expand:BP_SetListItems(#self.FoldEnableButtons)
  end
  self.WidgetBP.Btn_Toggle:SetVisibility(UE.ESlateVisibility.Collapsed)
  if #self.FoldEnableButtons and #self.FoldEnableButtons > 0 then
    self.WidgetBP.Btn_Toggle:SetVisibility(UE.ESlateVisibility.Visible)
  end
  self.WidgetBP.Btn_Toggle.UMG_InputPrompt:WBPSetText(_SP.RichTextUtil.TryRichTextConversation("<RickTextImage_Input Key=\"FoldMenu\">"))
  self.WidgetBP.Btn_Toggle.UMG_InputPrompt:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
end

function c_UMG_ActivityButtonList:RefreshButtonInfos()
  self.ButtonInfos = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_ActivityListTable)
  self:UnRegisterButtonDelegates()
  self:UnRegisterFoldButtonDelegates()
  self:UnRegisterRedDotWidget()
  if self.ButtonInfos and self.IconPath and self.ButtonWhiteListInfos then
    self.ButtonInfos, self.FoldEnableButtons = self:CheckEnableButtonInfos(self.ButtonInfos, self.ButtonWhiteListInfos, self.ButtonBlackListActivityIDMap)
    self.WidgetBP.UniFallView:BP_ResetItems(#self.ButtonInfos)
    self.WidgetBP.UniFallView_Expand:BP_ResetItems(#self.FoldEnableButtons)
  end
  self.WidgetBP.Btn_Toggle:SetVisibility(UE.ESlateVisibility.Collapsed)
  if #self.FoldEnableButtons and #self.FoldEnableButtons > 0 then
    self.WidgetBP.Btn_Toggle:SetVisibility(UE.ESlateVisibility.Visible)
  end
end

function c_UMG_ActivityButtonList:BindSystemFunctionObserver()
  self.SystemHandle = {}
  self.SystemEnableID = {}
  self.SystemDisableID = {}
  self.SystemUnlockID = {}
  self.SystemLockID = {}
  local buttonInfos = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_ActivityListTable)
  if not buttonInfos then
    _SP.Logger.LogCfgError("C_ActivityListTable", nil, nil, "ActivityButtonList: BindSystemFunctionObserver buttonInfos is nil")
    return
  end
  for Index, ButtonInfo in ipairs(buttonInfos) do
    if not ButtonInfo.JumpID then
      _SP.Logger.LogFormat("c_UMG_ActivityButtonList:BindSystemFunctionObserver : ButtonInfo JumpID is nil ")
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

function c_UMG_ActivityButtonList:UnbindSystemFunctionObserver()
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

function c_UMG_ActivityButtonList:CheckEnableButtonInfos(ButtonInfos, ButtonWhiteListInfos, ButtonBlackListActivityIDMap)
  local EnableButtons = {}
  local FoldEnableButtons = {}
  local CurrentModuleType = _SP.ModuleManager.CurrentModuleType
  local CurrentWhiteList = ButtonWhiteListInfos[CurrentModuleType]
  CurrentWhiteList = CurrentWhiteList or ButtonWhiteListInfos[_SP.CommonDefine.ModuleType.BigWorld]
  local ActivityIDList = {}
  for _, ActID in ipairs(CurrentWhiteList.ActivityIDList) do
    if CurrentModuleType == _SP.CommonDefine.ModuleType.Story then
      if not ButtonBlackListActivityIDMap[ActID] then
        ActivityIDList[#ActivityIDList + 1] = ActID
      end
    else
      ActivityIDList[#ActivityIDList + 1] = ActID
    end
  end
  local Authentic = _SP.VersionUpdateManager.Authentic
  if Authentic:IsInAudit() and CurrentModuleType == _SP.CommonDefine.ModuleType.Story then
    local bExist
    for _, ActID in ipairs(ActivityIDList) do
      if 1 == ActID then
        bExist = true
      end
    end
    if not bExist then
      table.insert(ActivityIDList, 1)
    end
    _SP.Logger.LogWithGFrameNumber("c_UMG_ActivityButtonList:CheckEnableButtonInfos InAudit ActivityIDList: [%s]", table.concat(ActivityIDList, ","))
  end
  for _, EachKey in ipairs(ActivityIDList) do
    local ButtonInfo = ButtonInfos[EachKey]
    if not ButtonInfo.JumpID then
      _SP.Logger.LogFormat("c_UMG_ActivityButtonList:CheckEnableButtonInfos : ButtonInfo JumpID is nil ")
    end
    local JumpConfig, TypeConfig, SystemFunctionGroupConfig = _SP.SystemFunctionController:GetSystemJumpConfig(ButtonInfo.JumpID)
    local bInUnlockMainModule = _SP.SystemFunctionController:IsSystemJumpValid(ButtonInfo.JumpID)
    if bInUnlockMainModule then
      local isUnlock = _SP.SystemFunctionController:IsSystemJumpUnlock(ButtonInfo.JumpID)
      local isEnable = _SP.SystemFunctionController:IsSystemJumpEnable(ButtonInfo.JumpID)
      if SystemFunctionGroupConfig.Name == "LetterUI" then
        self.bLetterEntryVisible = self:CheckLetterUIEntryNeedShow()
        isUnlock = isUnlock and self.bLetterEntryVisible
      end
      if isUnlock then
        local bIsFold = ButtonInfo.IsFold
        if bIsFold then
          FoldEnableButtons[#FoldEnableButtons + 1] = ButtonInfo
        else
          EnableButtons[#EnableButtons + 1] = ButtonInfo
        end
      end
      print("Five c_UMG_ActivityButtonList", ButtonInfo.JumpID, "Unlock", isUnlock, "Enable", isEnable)
    end
  end
  return EnableButtons, FoldEnableButtons
end

function c_UMG_ActivityButtonList:ResortButtonInfos(ButtonInfos)
  table.sort(ButtonInfos, function(a, b)
    local aPriority = a.Priority
    local bPriority = b.Priority
    if aPriority > bPriority then
      return true
    end
    return false
  end)
end

function c_UMG_ActivityButtonList:OnEntryInitialized(DelegateID, Index, Widget, IsFold)
  Index = Index + 1
  if Widget then
    if self.DelegateIDTable[Index] then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.DelegateIDTable[Index].OnClicked)
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.DelegateIDTable[Index].OnHovered)
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.DelegateIDTable[Index].OnUnHovered)
      self.DelegateIDTable[Index] = nil
    end
    local ButtonInfo = self.ButtonInfos[Index]
    if not ButtonInfo then
      _SP.Logger.LogFormat("c_UMG_ActivityButtonList:OnEntryInitialized : ButtonInfo[%s] is nil", tostring(Index))
      return
    end
    self.DelegateIDTable[Index] = {}
    self.DelegateIDTable[Index].OnClicked = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button.OnClicked, self, self.SystemJump, ButtonInfo.JumpID, ButtonInfo.RedDotValue)
    self.DelegateIDTable[Index].OnHovered = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button.OnHovered, self, self.ButtonHovered, Widget, true)
    self.DelegateIDTable[Index].OnUnHovered = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button.OnUnHovered, self, self.ButtonHovered, Widget, false)
    local IconPath = table.concat({
      self.IconPath,
      ButtonInfo.IconName,
      ".",
      ButtonInfo.IconName
    })
    self.IconLoader:LoadIcon(IconPath, self, self.OnLoadIcon, Widget)
    Widget.Key:SetVisibility(UE.ESlateVisibility.Collapsed)
    self:SetInputPrompt(Widget, ButtonInfo)
    if ButtonInfo.RedDotValue and self.RedDotUIModule then
      self.RedDotWidgetRegisterIDTable[Index] = self.RedDotUIModule:RegisterRedDotWidget(ButtonInfo.RedDotValue, Widget.UMG_Common_RedDot)
    end
  end
end

function c_UMG_ActivityButtonList:OnFoldEntryInitialized(DelegateID, Index, Widget, IsFold)
  Index = Index + 1
  if Widget then
    if self.FoldDelegateIDTable[Index] then
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.FoldDelegateIDTable[Index].OnClicked)
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.FoldDelegateIDTable[Index].OnHovered)
      _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.FoldDelegateIDTable[Index].OnUnHovered)
      self.FoldDelegateIDTable[Index] = nil
    end
    local ButtonInfo = self.FoldEnableButtons[Index]
    if not ButtonInfo then
      _SP.Logger.LogFormat("c_UMG_ActivityButtonList:OnEntryInitialized : ButtonInfo[%s] is nil", tostring(Index))
      return
    end
    self.FoldDelegateIDTable[Index] = {}
    self.FoldDelegateIDTable[Index].OnClicked = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button.OnClicked, self, self.SystemJump, ButtonInfo.JumpID, ButtonInfo.RedDotValue)
    self.FoldDelegateIDTable[Index].OnHovered = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button.OnHovered, self, self.ButtonHovered, Widget, true)
    self.FoldDelegateIDTable[Index].OnUnHovered = _SP.DelegateEntry:RegisterMulticastCPPDelegate(Widget.Button.OnUnHovered, self, self.ButtonHovered, Widget, false)
    local IconPath = table.concat({
      self.IconPath,
      ButtonInfo.IconName,
      ".",
      ButtonInfo.IconName
    })
    self.IconLoader:LoadIcon(IconPath, self, self.OnLoadIcon, Widget)
    Widget.Key:SetVisibility(UE.ESlateVisibility.Collapsed)
    self:SetInputPrompt(Widget, ButtonInfo)
    if ButtonInfo.RedDotValue and self.RedDotUIModule then
      self.FoldRedDotWidgetRegisterIDTable[Index] = self.RedDotUIModule:RegisterRedDotWidget(ButtonInfo.RedDotValue, Widget.UMG_Common_RedDot)
    end
  end
end

function c_UMG_ActivityButtonList:OnEntryReleased(DelegateID, Index, Widget)
  Index = Index + 1
  if self.DelegateIDTable[Index] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.DelegateIDTable[Index].OnClicked)
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.DelegateIDTable[Index].OnHovered)
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.DelegateIDTable[Index].OnUnHovered)
    self.DelegateIDTable[Index] = nil
  end
  if self.RedDotUIModule and self.RedDotWidgetRegisterIDTable[Index] then
    self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.RedDotWidgetRegisterIDTable[Index])
    self.RedDotWidgetRegisterIDTable[Index] = nil
  end
end

function c_UMG_ActivityButtonList:OnFoldEntryReleased(DelegateID, Index, Widget)
  Index = Index + 1
  if self.FoldDelegateIDTable[Index] then
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.FoldDelegateIDTable[Index].OnClicked)
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.FoldDelegateIDTable[Index].OnHovered)
    _SP.DelegateEntry:UnRegisterCppMulticastDelegate(self.FoldDelegateIDTable[Index].OnUnHovered)
    self.FoldDelegateIDTable[Index] = nil
  end
  if self.RedDotUIModule and self.FoldRedDotWidgetRegisterIDTable[Index] then
    self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.FoldRedDotWidgetRegisterIDTable[Index])
    self.FoldRedDotWidgetRegisterIDTable[Index] = nil
  end
end

function c_UMG_ActivityButtonList:ButtonHovered(DelegateID, Widget, bHovered)
  if Widget then
    if bHovered then
      if Widget.Img_Hover then
        Widget.Img_Hover:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      end
    elseif Widget.Img_Hover then
      Widget.Img_Hover:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  end
end

function c_UMG_ActivityButtonList:OnSystemFunctionEnable(SystemFunctionType, params)
end

function c_UMG_ActivityButtonList:OnSystemFunctionDisable(SystemFunctionType, params)
end

function c_UMG_ActivityButtonList:OnSystemFunctionLock(SystemFunctionType, params)
  self:RefreshButtonInfos()
end

function c_UMG_ActivityButtonList:OnSystemFunctionUnlock(SystemFunctionType, params)
  self:RefreshButtonInfos()
end

function c_UMG_ActivityButtonList:GetWidgetByJumpID(JumpID)
  if self:GetIsExpandVisible() then
    self:OnSwitchFoldMenu()
  end
  self:SetIsAlwaysVisible(true)
  for Index, v in pairs(self.ButtonInfos) do
    if v.JumpID == JumpID then
      local Widget = self.WidgetBP.UniFallView:GetEntryWidgetFromItem(Index - 1)
      if Widget and Widget.Button then
        Widget = Widget.Button
      end
      return Widget
    end
  end
  for Index, v in pairs(self.FoldEnableButtons) do
    if v.JumpID == JumpID then
      local Widget = self.WidgetBP.UniFallView_Expand:GetEntryWidgetFromItem(Index - 1)
      if Widget and Widget.Button then
        Widget = Widget.Button
      end
      return Widget
    end
  end
  return nil
end

function c_UMG_ActivityButtonList:OnLoadIcon(Texture, ImgWidget)
  if ImgWidget then
    ImgWidget.Image:SetBrushFromTexture(Texture)
    if ImgWidget.Img_Hover then
      local hoverMaterial = ImgWidget.Img_Hover:GetDynamicMaterial()
      if hoverMaterial then
        hoverMaterial:SetTextureParameterValue("BaseTexture", Texture)
      end
    end
  end
end

function c_UMG_ActivityButtonList:UpdateExpand(bExpand)
  if self.IsExpandVisible == nil then
    self.IsExpandVisible = bExpand
  elseif self.IsExpandVisible == bExpand then
    return
  end
  self.IsExpandVisible = bExpand
  if self.IsExpandVisible then
    self.WidgetBP.Btn_Toggle:PlayAnimation(self.WidgetBP.Btn_Toggle.Anim_Collapse)
    self.WidgetBP.UniFallView_Expand:SetVisibility(UE.ESlateVisibility.Collapsed)
    self.Timer_Show:Reset()
  else
    self.WidgetBP.Btn_Toggle:PlayAnimation(self.WidgetBP.Btn_Toggle.Anim_Expand)
    self.WidgetBP.UniFallView_Expand:SetVisibility(UE.ESlateVisibility.Visible)
    self.Timer_Show:Reset()
    self.Timer_Show:Start(false, self.TimeOfShow)
  end
  self:UpdateToggleFoldButtonRedDotBind()
end

function c_UMG_ActivityButtonList:BindEvent_Btn_Toggle_Button_OnClicked()
  self:UpdateExpand(not self.IsExpandVisible)
  self.bAlwaysVisible = nil
end

function c_UMG_ActivityButtonList:OnPlayerToggleAlt(ToggleAltValue)
  if 1 == ToggleAltValue then
    self:UpdateExpand(false)
  elseif 0 == ToggleAltValue then
    self:UpdateExpand(true)
  end
end

function c_UMG_ActivityButtonList:SetInputPrompt(ItemWidget, ButtonInfo)
  if ItemWidget.UMG_InputPrompt then
    if ButtonInfo.InputAction and ButtonInfo.OperationText then
      ItemWidget.UMG_InputPrompt:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      ItemWidget.UMG_InputPrompt:WBPSetText(_SP.RichTextUtil.TryRichTextConversation(ButtonInfo.OperationText))
    else
      ItemWidget.UMG_InputPrompt:SetVisibility(UE.ESlateVisibility.Collapsed)
    end
  end
end

function c_UMG_ActivityButtonList:GetInputActionKeyByValue(value)
  for key, val in pairs(_SP.DataManager.DataEnumTypeConfig.InputAction) do
    if val == value then
      return key
    end
  end
  return nil
end

function c_UMG_ActivityButtonList:RegisterLetterDelegate()
  if self.LetterSubModule then
    if not self.LetterRecvRegisterID then
      self.LetterRecvRegisterID = self.LetterSubModule:RegisterOnLetterRecvDelegate(self, self.UpdateLetterUIEntry)
    end
    if not self.LetterReadRegisterID then
      self.LetterReadRegisterID = self.LetterSubModule:RegisterOnLetterAllReadDelegate(self, self.UpdateLetterUIEntry)
    end
  end
end

function c_UMG_ActivityButtonList:UnRegisterLetterDelegate()
  if self.LetterSubModule then
    if self.LetterRecvRegisterID then
      self.LetterSubModule:UnRegisterOnLetterRecvDelegate(self.LetterRecvRegisterID)
      self.LetterRecvRegisterID = nil
    end
    if self.LetterReadRegisterID then
      self.LetterSubModule:UnRegisterOnLetterAllReadDelegate(self.LetterReadRegisterID)
      self.LetterReadRegisterID = nil
    end
  end
end

function c_UMG_ActivityButtonList:UpdateLetterUIEntry()
  local bVisible = self:CheckLetterUIEntryNeedShow()
  if bVisible ~= self.bLetterEntryVisible then
    self.bLetterEntryVisible = bVisible
    self:RefreshButtonInfos()
  end
end

function c_UMG_ActivityButtonList:CheckLetterUIEntryNeedShow()
  local bNeedShow = false
  if self.LetterSubModule and self.LetterSubModule:IsAnyValidLetterUnRead() then
    bNeedShow = true
  end
  return bNeedShow
end

function c_UMG_ActivityButtonList:OnCoreTick(DeltaTime)
  if self.Timer_ShowStaminaTip then
    self.Timer_ShowStaminaTip:TickEvent(DeltaTime)
  end
  if self.bAlwaysVisible then
    return
  end
end

function c_UMG_ActivityButtonList:BindToggleFoldButtonRedDot()
  if self.RedDotUIModule and not self.ToggleFoldRedDotWidgetRegisterID then
    self.ToggleFoldRedDotWidgetRegisterID = self.RedDotUIModule:RegisterRedDotWidget(_SP.DataManager.DataEnumTypeConfig.RedDotClientConfigType.HUD_Fold, self.WidgetBP.Btn_Toggle.UMG_Common_RedDot)
  end
end

function c_UMG_ActivityButtonList:UnBindToggleFoldButtonRedDot()
  if self.RedDotUIModule and self.ToggleFoldRedDotWidgetRegisterID then
    self.RedDotUIModule:UnRegisterRedDotWidgetByRegisterID(self.ToggleFoldRedDotWidgetRegisterID)
    self.ToggleFoldRedDotWidgetRegisterID = nil
  end
end

function c_UMG_ActivityButtonList:UpdateToggleFoldButtonRedDotBind()
  if self.IsExpandVisible then
    self:BindToggleFoldButtonRedDot()
    self:SetWidgetLuaBindingValue("Btn_Toggle_UMG_Common_RedDot_Visibility", UE.ESlateVisibility.SelfHitTestInvisible)
  else
    self:SetWidgetLuaBindingValue("Btn_Toggle_UMG_Common_RedDot_Visibility", UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_ActivityButtonList:OnInputDeviceChanged(DeviceType)
  self:RefreshButtonInfos()
  local num = self.WidgetBP.UniFallView:GetListItems()
  local Expandnum = self.WidgetBP.UniFallView_Expand:GetListItems()
  if 1 == DeviceType then
    for i = 1, num do
      local widget = self.WidgetBP.UniFallView:GetEntryWidgetFromItem(i - 1)
      local ButtonInfo = self.ButtonInfos[i]
      if ButtonInfo and ButtonInfo.InputAction and ButtonInfo.OperationText and widget and widget.UMG_InputPrompt then
        widget.UMG_InputPrompt:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      end
    end
    for i = 1, Expandnum do
      local ButtonInfo = self.FoldEnableButtons[i]
      local widget = self.WidgetBP.UniFallView_Expand:GetEntryWidgetFromItem(i - 1)
      if ButtonInfo and ButtonInfo.InputAction and ButtonInfo.OperationText and widget and widget.UMG_InputPrompt then
        widget.UMG_InputPrompt:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
      end
    end
    self.WidgetBP.Btn_Toggle.UMG_InputPrompt:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  else
    for i = 1, num do
      local widget = self.WidgetBP.UniFallView:GetEntryWidgetFromItem(i - 1)
      if widget and widget.UMG_InputPrompt then
        widget.UMG_InputPrompt:SetVisibility(UE.ESlateVisibility.Collapsed)
      end
    end
    for i = 1, Expandnum do
      local widget = self.WidgetBP.UniFallView_Expand:GetEntryWidgetFromItem(i - 1)
      if widget and widget.UMG_InputPrompt then
        widget.UMG_InputPrompt:SetVisibility(UE.ESlateVisibility.Collapsed)
      end
    end
    self.WidgetBP.Btn_Toggle.UMG_InputPrompt:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_ActivityButtonList:RefreshStaminaTip()
  local StaminaTip = self.WidgetBP.Btn_Toggle.StaminaTip
  if not self.IsShowStaminaTip then
    if StaminaTip:IsVisible() then
      StaminaTip:UnbindAllFromAnimationFinished(StaminaTip.Common_Out)
      StaminaTip:BindToAnimationFinished(StaminaTip.Common_Out, function()
        StaminaTip:SetVisibility(UE.ESlateVisibility.Collapsed)
      end)
      StaminaTip:StopAnimation(StaminaTip.Common_In)
      StaminaTip:PlayAnimation(StaminaTip.Common_Out)
      return
    end
    StaminaTip:SetVisibility(UE.ESlateVisibility.Collapsed)
    return
  end
  self.IsShowStaminaTip = false
  local fullStamina = _SP.NetWork.ServerGlobalConfig.stamina_regen_max
  local curStamina = _SP.NetWork:GetStaminaCur()
  if not curStamina or not fullStamina then
    StaminaTip:SetVisibility(UE.ESlateVisibility.Collapsed)
    return
  end
  local staminaNum = curStamina .. "/" .. fullStamina
  StaminaTip.Text_Num:SetText(staminaNum)
  StaminaTip:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
  StaminaTip:PlayAnimation(StaminaTip.Common_In)
  local event_data = _SP.TrackSystem:GetEventDataFromPool()
  event_data.stamina_current = curStamina
  event_data.stamina_max = fullStamina
  event_data.is_full = fullStamina > curStamina and 0 or 1
  event_data.overflow_amount = fullStamina > curStamina and 0 or fullStamina - curStamina
  local event = _SP.TrackSystem.Config.Event_ID.User_Event
  local category = _SP.TrackSystem.Config.CategoryType.Stamina_Buy
  local sub_category = _SP.TrackSystem.Config.SubCategoryType.Stamina_Login_Remind
  _SP.Logger.LogWithGFrameNumber("c_UMG_ActivityButtonList:RefreshStaminaTip: event: %s, category: %s, sub_category: %s, event_data: %s", tostring(event), tostring(category), tostring(sub_category), _SP.TableToString(event_data, 1))
  _SP.TrackSystem:ActiveFunctionalTrack(event, category, sub_category, event_data)
end

function c_UMG_ActivityButtonList:RefreshDebtTips()
  local DebtSubModule = self:GetOtherSubModule("Debt")
  if nil ~= DebtSubModule and DebtSubModule:IsDebt() then
    self.WidgetBP.PaymentDue:SetVisibility(UE.ESlateVisibility.SelfHitTestInvisible)
    self.WidgetBP.PaymentDue:PlayAnimation(self.WidgetBP.PaymentDue.PaymentDue_Loop, 0, 0, UE.EUMGSequencePlayMode.Forward, 1)
  else
    self.WidgetBP.PaymentDue:SetVisibility(UE.ESlateVisibility.Collapsed)
  end
end

function c_UMG_ActivityButtonList:OnDebtStateChanged()
  self:RefreshDebtTips()
end

function c_UMG_ActivityButtonList:BindEvent_PaymentDue_Btn_Click_OnClicked()
  if self.DebtSubModule == nil or not self.DebtSubModule:IsDebt() then
    return
  end
  self.DebtSubModule:ShowDebtUI()
end

return c_UMG_ActivityButtonList
