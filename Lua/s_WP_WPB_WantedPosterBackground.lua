local s_WP_WPB_WantedPosterBackground = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_WP_WPB_WantedPosterBackground:OnConstruct(waitingList)
  self.CurEventID = nil
  self.CurEventType = nil
  self.RefreshInfo = nil
end

function s_WP_WPB_WantedPosterBackground:OnInitialize(waitingList)
  self.Background_Lua = self.ViewModel:GetWidgetLuaObject("UMG_WantedPoster_Background")
  self:InitializeTabContent()
  self.ProxyHandle = self.ParentSubModule:InitializeSubSystemFunctionHandle(self, {
    SystemFunctionType = _SP.DataManager.DataEnumTypeConfig.SystemFunctionType.WantedPosterBackground,
    WidgetName = "UMG_WantedPoster_Background"
  })
end

function s_WP_WPB_WantedPosterBackground:OnUnInitialize()
end

function s_WP_WPB_WantedPosterBackground:InitializeTabContent()
  for EventType, SubModuleName in pairs(self.SubModuleConfig.EventTypeToSubModuleMap) do
    self.ParentSubModule.TabManager:RegisterTabContent(tostring(EventType), SubModuleName)
  end
end

function s_WP_WPB_WantedPosterBackground:OnActive()
end

function s_WP_WPB_WantedPosterBackground:OnClear(waitingList)
end

function s_WP_WPB_WantedPosterBackground:OnSystemFunctionUpdate(Params)
  self:OnSystemFunctionActive(Params)
end

function s_WP_WPB_WantedPosterBackground:OnSystemFunctionActive(Params)
  if Params.SwitcherParams then
    self:OpenSystem(_SP.DeepCopyTable(Params.SwitcherParams, {}))
    local SwitcherHandle = Params.SwitcherHandle
    if SwitcherHandle then
      SwitcherHandle:SetSwitcherParams(_SP.DataManager.DataEnumTypeConfig.SystemFunctionType.WantedPosterBackground, nil)
    end
  elseif Params.ActiveParams.WantedPosterUIDispatcher then
    self:OpenSystem(Params.ActiveParams.WantedPosterUIDispatcher)
  end
  if self.ProxyHandle then
    self.ProxyHandle:OnSystemFunctionActiveFinish()
  end
end

function s_WP_WPB_WantedPosterBackground:OnSystemFunctionDeActive(Params)
  if Params.DeActiveParams.OnDisConnected or Params.DeActiveParams.WantedPosterUIDispatcherClose then
    self.ViewModel:CloseWidget("UMG_WantedPoster_Background")
    return
  end
  local SubModule = self:GetSubModuleByEventType(self.CurEventType)
  if SubModule then
    local Args = SubModule:GetSystemDeActiveParams()
    local SwitchInfo = {
      EventID = self.CurEventID,
      EventType = self.CurEventType,
      Args = Args
    }
    self.ProxyHandle:SetSwitcherParams(_SP.SystemFunctionController.Config.SystemFunctionType.WantedPosterBackground, SwitchInfo)
  end
  self.ViewModel:CloseWidget("UMG_WantedPoster_Background")
end

function s_WP_WPB_WantedPosterBackground:OpenSystem(SystemInfo)
  local EventID = SystemInfo.EventID
  local EventType = SystemInfo.EventType
  local Args = SystemInfo.Args or {}
  if not EventID or not EventType then
    _SP.Logger.LogWarn("s_WP_WPB_WantedPosterBackground:OpenSystem EventID %s or EventType %s is nil", tostring(EventID), tostring(EventType))
    return
  end
  local PrevEventType = self.CurEventType
  local PrevModule = self:GetSubModuleByEventType(PrevEventType)
  self.CurEventID = EventID
  self.CurEventType = EventType
  local TabParams = {}
  TabParams.EventID = EventID
  local ParseParams = {}
  if EventType == self.SubModuleConfig.EEventType.RandomReward_Bless or EventType == self.SubModuleConfig.EEventType.RewardTip_Bless then
    ParseParams[#ParseParams + 1] = _SP.DataManager.DataEnumTypeConfig.WantedPosterRandomRewardType.Bless
  elseif EventType == self.SubModuleConfig.EEventType.RandomReward_Relic or EventType == self.SubModuleConfig.EEventType.RewardTip_Relic or EventType == self.SubModuleConfig.EEventType.RewardTip_RelicNegative then
    ParseParams[#ParseParams + 1] = _SP.DataManager.DataEnumTypeConfig.WantedPosterRandomRewardType.Relic
  elseif EventType == self.SubModuleConfig.EEventType.RandomReward_Gem or EventType == self.SubModuleConfig.EEventType.RewardTip_Gem then
    ParseParams[#ParseParams + 1] = _SP.DataManager.DataEnumTypeConfig.WantedPosterRandomRewardType.Gem
  elseif EventType == self.SubModuleConfig.EEventType.GemEvolution then
    ParseParams[#ParseParams + 1] = "GemEvolution"
  elseif EventType == self.SubModuleConfig.EEventType.GemMerge then
    ParseParams[#ParseParams + 1] = "GemMerge"
  end
  TabParams.Args = {}
  for _, Param in pairs(ParseParams) do
    TabParams.Args[#TabParams.Args + 1] = Param
  end
  for _, Param in pairs(Args) do
    TabParams.Args[#TabParams.Args + 1] = Param
  end
  self:InitRefreshInfo(Args[1])
  local EventType_String = tostring(EventType)
  self.ParentSubModule.TabManager:SetTabCustomData(EventType_String, TabParams)
  if PrevModule and PrevModule == self:GetCurActiveEventSubModule() then
    self:AttachWidgetToBackground(EventType)
  else
    self.ParentSubModule.TabManager:SwitchTab(EventType_String)
  end
end

function s_WP_WPB_WantedPosterBackground:AttachWidgetToBackground(EventType)
  local SubModule = self:GetSubModuleByEventType(EventType)
  local WidgetName
  if SubModule and SubModule:GetViewModel() then
    WidgetName = self.SubModuleConfig.EventTypeToWidgetNameMap[EventType]
    if not WidgetName then
      _SP.Logger.LogWarn("s_WP_WPB_WantedPosterBackground:AttachWidgetToBackground WidgetName is nil, EventType is %s", tostring(EventType))
      return
    end
    local Controller = SubModule:GetViewModel():GetWidgetLuaObject(WidgetName)
    if Controller then
      self.Background_Lua:AttachWidgetToBackground(Controller.WidgetBP, Controller.ControllerID)
    end
  end
  if self.Background_Lua then
    self.Background_Lua:Open()
  end
  if SubModule and WidgetName then
    SubModule:OpenWidget(WidgetName)
  end
end

function s_WP_WPB_WantedPosterBackground:InitRefreshInfo(Args)
  self.RefreshInfo = {}
  if self.CurEventType == self.SubModuleConfig.EEventType.RandomReward_Bless or self.CurEventType == self.SubModuleConfig.EEventType.RandomReward_Relic or self.CurEventType == self.SubModuleConfig.EEventType.RandomReward_Gem then
    self.RefreshInfo.RefreshNum = Args.RefreshNum or 0
    self.RefreshInfo.RefreshMax = Args.RefreshMax or 0
    self.RefreshInfo.RefreshCost = Args.RefreshCurrency or 0
  else
    self.RefreshInfo = nil
  end
end

function s_WP_WPB_WantedPosterBackground:GetCurEventType()
  return self.CurEventType
end

function s_WP_WPB_WantedPosterBackground:GetRefreshInfo()
  return self.RefreshInfo
end

function s_WP_WPB_WantedPosterBackground:TryExitSystem()
  if self.ProxyHandle then
    self.ProxyHandle:TryExitSystem()
  end
end

function s_WP_WPB_WantedPosterBackground:OnRefreshButtonClicked()
  local SubModule = self:GetCurActiveEventSubModule()
  if SubModule then
    SubModule:OnRefreshButtonClicked()
  end
end

function s_WP_WPB_WantedPosterBackground:OnConfirmButtonClicked()
  local SubModule = self:GetCurActiveEventSubModule()
  if SubModule then
    SubModule:OnConfirmButtonClicked()
  end
end

function s_WP_WPB_WantedPosterBackground:GetCurActiveEventSubModule()
  return self:GetSubModuleByEventType(self.CurEventType)
end

function s_WP_WPB_WantedPosterBackground:CheckIsRefreshReward(...)
  local SubModule = self:GetCurActiveEventSubModule()
  if SubModule and SubModule.CheckIsRefreshReward and SubModule:CheckIsRefreshReward(...) then
    local Args = {
      ...
    }
    local RewardInfo = Args[1]
    self:InitRefreshInfo(RewardInfo)
    self.Background_Lua:InitRefreshButton()
    return true
  end
  return false
end

function s_WP_WPB_WantedPosterBackground:GetSubModuleNameByEventType(EventType)
  if not EventType then
    return
  end
  return self.SubModuleConfig.EventTypeToSubModuleMap[EventType]
end

function s_WP_WPB_WantedPosterBackground:GetSubModuleByEventType(EventType)
  if not EventType then
    return
  end
  local SubModuleName = self:GetSubModuleNameByEventType(EventType)
  if not SubModuleName then
    return
  end
  return self:GetOtherSubModule(SubModuleName)
end

return s_WP_WPB_WantedPosterBackground
