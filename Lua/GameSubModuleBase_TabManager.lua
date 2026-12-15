local TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")
local ContainerState = {
  None = 1,
  Initialized = 2,
  Active = 3,
  DeActive = 4,
  UnInitialized = 5
}
local ContentState = {
  None = 1,
  Loading = 2,
  Loaded = 3,
  Initializing = 4,
  Initialized = 5,
  Activating = 6,
  Active = 7,
  DeActivating = 8,
  UnLoading = 9
}
local GameSubModuleBase_TabContainerData = {}
GameSubModuleBase_TabContainerData.__metatable = false
GameSubModuleBase_TabContainerData.__index = GameSubModuleBase_TabContainerData

function GameSubModuleBase_TabContainerData:__newindex(key, value)
  _SP.Logger.LogWarn("[GameSubModuleBase_TabContainerData] Can't add new member (key = %s, value = %s) !", tostring(key), tostring(value))
end

function GameSubModuleBase_TabContainerData:__tostring()
  return string.format("SubModuleName: %s, ContainerModule: %s, State: %s", tostring(self.ContainerModule.SubModuleName), tostring(self.ContainerModule), self:GetStateName())
end

function GameSubModuleBase_TabContainerData.New(container_module)
  local instance = setmetatable({
    ContainerModule = container_module,
    State = ContainerState.None
  }, GameSubModuleBase_TabContainerData)
  return instance
end

function GameSubModuleBase_TabContainerData:GetStateName()
  return _SP.FindValueKeyInTbl(ContainerState, self.State) or string.format("UnknownState(%s)", tostring(self.State))
end

local GameSubModuleBase_TabContentData = {}
GameSubModuleBase_TabContentData.__metatable = false
GameSubModuleBase_TabContentData.__index = GameSubModuleBase_TabContentData

function GameSubModuleBase_TabContentData:__newindex(key, value)
  _SP.Logger.LogWarn("[GameSubModuleBase_TabContentData] Can't add new member (key = %s, value = %s) !", tostring(key), tostring(value))
end

function GameSubModuleBase_TabContentData:__tostring()
  return string.format("Index: %s, Name: %s, Tier: %s, SubModuleName: %s, ContentModule: %s, SystemFunctionType: %s, State: %s, Unlock: %s, Enable: %s, Abandoned: %s, ForceKeep: %s, CustomData: %s", tostring(self.Index), tostring(self.Name), tostring(self.Tier), tostring(self.SubModuleName), tostring(self.ContentModule), tostring(self.SystemFunctionType), self:GetStateName(), tostring(self.Unlock), tostring(self.Enable), tostring(self.Abandoned), tostring(self.ForceKeep), type(self.CustomData) ~= "table" and tostring(self.CustomData) or _SP.TableToString(self.CustomData, 1))
end

function GameSubModuleBase_TabContentData.New(tab_manager, tab_container, index, name, sub_module_name, system_function_type)
  local instance = setmetatable({
    TabManager = tab_manager,
    TabContainer = tab_container,
    Index = index,
    Name = name,
    Tier = -1,
    UnloadCountdownElapsed = -1,
    SubModuleName = sub_module_name,
    SystemFunctionType = system_function_type,
    State = ContentState.None,
    Unlock = true,
    Enable = true,
    Blocked = false,
    Abandoned = false,
    ForceKeep = false,
    _block_reason_map = {},
    InitializeWaitingList = _SP.DeclarationUtil.WaitingList(string.format("Tab_%s(%s)", name, sub_module_name))
  }, GameSubModuleBase_TabContentData)
  rawset(instance, "_const_self", _SP.SPUtil.MakeConst(instance))
  instance.InitializeWaitingList:BindCallBack(instance, instance._OnInitializeFinished)
  return instance
end

function GameSubModuleBase_TabContentData:_OnInitializeFinished()
  self.InitializeWaitingList:StopCheck()
  self.TabManager:OnTabInitializeFinish(self.Name)
end

function GameSubModuleBase_TabContentData:Const()
  return self._const_self
end

function GameSubModuleBase_TabContentData:GetStateName()
  return _SP.FindValueKeyInTbl(ContentState, self.State) or string.format("UnknownState(%s)", tostring(self.State))
end

function GameSubModuleBase_TabContentData:IsValid()
  return self.Unlock and self.Enable and not self.Abandoned
end

function GameSubModuleBase_TabContentData:IsEnterable()
  return self.Unlock and self.Enable and not self.Blocked and not self.Abandoned
end

function GameSubModuleBase_TabContentData:IsLoaded()
  return self.ContentModule ~= nil
end

function GameSubModuleBase_TabContentData:IsDuringUnloadCountdown()
  return self.UnloadCountdownElapsed >= 0 and not self.ForceKeep
end

function GameSubModuleBase_TabContentData:GetNameForLog()
  return string.format("%d.%s(%s)", self.Index, self.Name, self.SubModuleName)
end

local GameSubModuleBase_TabManagerContext = {}
GameSubModuleBase_TabManagerContext.__metatable = false
GameSubModuleBase_TabManagerContext.__index = GameSubModuleBase_TabManagerContext

function GameSubModuleBase_TabManagerContext:__newindex(key, value)
  _SP.Logger.LogWarn("[GameSubModuleBase_TabManagerContext] Can't add new member (key = %s, value = %s) !", tostring(key), tostring(value))
end

function GameSubModuleBase_TabManagerContext:__tostring()
  return "TabManagerContext"
end

function GameSubModuleBase_TabManagerContext.New()
  local instance = setmetatable({
    _tier_load_count = {1},
    _tier_load_interval = {0},
    _keep_count = 1,
    _unload_countdown = 1,
    _loading_tier = 1,
    _loading_tier_elapsed = 0
  }, GameSubModuleBase_TabManagerContext)
  return instance
end

function GameSubModuleBase_TabManagerContext:GetLoadCount(tier)
  return self._tier_load_count[tier] or 0
end

function GameSubModuleBase_TabManagerContext:GetTotalLoadCount()
  local total_count = 0
  for _, count in ipairs(self._tier_load_count) do
    total_count = total_count + count
  end
  return total_count
end

function GameSubModuleBase_TabManagerContext:GetTierMax()
  return #self._tier_load_count
end

function GameSubModuleBase_TabManagerContext:SetLoadCount(tier, count, interval)
  if count < 1 then
    return false
  end
  self._tier_load_count[tier] = count
  self._tier_load_interval[tier] = interval or 0
  local total_count = self:GetTotalLoadCount()
  if total_count > self:GetKeepCount() then
    self:SetKeepCount(total_count)
  end
  return true
end

function GameSubModuleBase_TabManagerContext:GetLoadInterval(tier)
  return self._tier_load_interval[tier] or 0
end

function GameSubModuleBase_TabManagerContext:SetLoadInterval(tier, interval)
  if interval < 0 then
    return false
  end
  self._tier_load_interval[tier] = interval
  return true
end

function GameSubModuleBase_TabManagerContext:GetKeepCount()
  return self._keep_count
end

function GameSubModuleBase_TabManagerContext:SetKeepCount(count)
  if count < self:GetTotalLoadCount() then
    return false
  end
  self._keep_count = count
  return true
end

function GameSubModuleBase_TabManagerContext:GetUnloadCountdown()
  return self._unload_countdown
end

function GameSubModuleBase_TabManagerContext:SetUnloadCountdown(countdown)
  if countdown < 0 then
    return false
  end
  self._unload_countdown = countdown
  return true
end

function GameSubModuleBase_TabManagerContext:GetLoadingTier()
  return self._loading_tier
end

function GameSubModuleBase_TabManagerContext:SetLoadingTier(tier)
  self._loading_tier = tier
  return true
end

function GameSubModuleBase_TabManagerContext:GetLoadingTierElapsed()
  return self._loading_tier_elapsed
end

function GameSubModuleBase_TabManagerContext:SetLoadingTierElapsed(elapsed)
  self._loading_tier_elapsed = elapsed
end

function GameSubModuleBase_TabManagerContext:ShouldLoadContent(content)
  return nil ~= content and content:IsValid() and content.Tier > 0 and content.Tier <= self._loading_tier
end

function GameSubModuleBase_TabManagerContext:ShouldKeepContent(content)
  return nil ~= content and content:IsValid() and (content.Tier > 0 or content.UnloadCountdownElapsed < self._unload_countdown or content.ForceKeep)
end

local GameSubModuleBase_TabManager = {}
GameSubModuleBase_TabManager.__metatable = false
GameSubModuleBase_TabManager.__index = GameSubModuleBase_TabManager

function GameSubModuleBase_TabManager:__newindex(key, value)
  _SP.Logger.LogWarn("[GameSubModuleBase_TabManager] Can't add new member (key = %s, value = %s) !", tostring(key), tostring(value))
end

function GameSubModuleBase_TabManager:__tostring()
  return "TabManager"
end

GameSubModuleBase_TabManager.ContainerState = _SP.SPUtil.MakeConst(ContainerState)
GameSubModuleBase_TabManager.ContentState = _SP.SPUtil.MakeConst(ContentState)

function GameSubModuleBase_TabManager.New(main_module, container_module, container_module_path)
  if nil == main_module or nil == container_module then
    return nil
  end
  local sub_module_name
  for _, item in pairs(main_module.SubModuleListConfig.value) do
    if item.SubModulePath == container_module_path then
      sub_module_name = item.SubModuleName
      break
    end
  end
  if nil == sub_module_name then
    return nil
  end
  local source_tag = string.format("%s.TabManager", sub_module_name)
  local instance = setmetatable({
    _context = GameSubModuleBase_TabManagerContext.New(),
    _main_module = main_module,
    _container_data = GameSubModuleBase_TabContainerData.New(container_module),
    _content_data_map = {},
    _const_content_data_list = {},
    _source_tag = source_tag,
    _allow_input_during_switch = false,
    _input_lock_held = false,
    _temp_table_pool = require("Util/BusinessUtil/TempTablePool").New(source_tag)
  }, GameSubModuleBase_TabManager)
  local NetWork = _SP.NetWork
  if nil ~= NetWork then
    rawset(instance, "_network_disconnected_event_id", NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.DisConnected, instance, instance._OnNetworkInterrupted))
    rawset(instance, "_network_reconnecting_event_id", NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.Reconnecting, instance, instance._OnNetworkInterrupted))
    rawset(instance, "_network_establish_event_id", NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.OnEstablish, instance, instance._OnNetworkEstablished))
  end
  rawset(instance, "_sub_module_load_start_bind_id", main_module:RegisterSubModuleLoadStartDelegate(instance, instance._OnSubModuleLoadStart))
  rawset(instance, "_sub_module_load_finish_bind_id", main_module:RegisterSubModuleLoadFinishDelegate(instance, instance._OnSubModuleLoadFinish))
  rawset(instance, "_sub_module_unload_start_bind_id", main_module:RegisterSubModuleUnLoadStartDelegate(instance, instance._OnSubModuleUnLoadStart))
  rawset(instance, "_sub_module_unload_finish_bind_id", main_module:RegisterSubModuleUnLoadFinishDelegate(instance, instance._OnSubModuleUnLoadFinish))
  return instance
end

function GameSubModuleBase_TabManager:_RawGetContent(name, try)
  local content = self._content_data_map[name]
  if nil == content and not try then
    _SP.Logger.LogWarn("GameSubModuleBase_TabManager:_RawGetContent: Tab content not found by name = %s", tostring(name))
  end
  return content
end

function GameSubModuleBase_TabManager:_RawGetContentByIndex(index, try)
  local const_content = self._const_content_data_list[index]
  if nil == const_content and not try then
    _SP.Logger.LogWarn("GameSubModuleBase_TabManager:_RawGetContentByIndex: Tab content not found by index = %s", tostring(index))
  end
  return nil ~= const_content and self:_RawGetContent(const_content.Name, try) or nil
end

function GameSubModuleBase_TabManager:_ShouldLoadContent(content)
  return self._container_data.State <= ContainerState.Active and self._context:ShouldLoadContent(content)
end

function GameSubModuleBase_TabManager:_IsLoadingContent(content)
  return self._main_module:IsSubModuleReferenced(content.SubModuleName, self._source_tag) and not content:IsLoaded()
end

function GameSubModuleBase_TabManager:_LoadContent(content)
  if self._container_data.State >= ContainerState.DeActive then
    return
  end
  if not self._main_module:IsSubModuleReferenced(content.SubModuleName, self._source_tag) then
    self._main_module:LoadSubModule(content.SubModuleName, self._source_tag, true)
  end
  if self._main_module:IsSubModuleStable(content.SubModuleName) then
    self:_OnSubModuleLoadFinish(content.SubModuleName, self._main_module:GetSubModule(content.SubModuleName))
  end
end

function GameSubModuleBase_TabManager:_ShouldKeepContent(content)
  return self._container_data.State <= ContainerState.Active and self._context:ShouldKeepContent(content)
end

function GameSubModuleBase_TabManager:_IsUnLoadingContent(content)
  return not self._main_module:IsSubModuleReferenced(content.SubModuleName, self._source_tag) and content:IsLoaded()
end

function GameSubModuleBase_TabManager:_UnloadContent(content)
  if not self._main_module:IsSubModuleReferenced(content.SubModuleName, self._source_tag) then
    return
  end
  if self._container_data.State <= ContainerState.Active then
    for _, other_content in pairs(self._content_data_map) do
      if other_content ~= content and other_content.SubModuleName == content.SubModuleName and self:_ShouldKeepContent(other_content) then
        return
      end
    end
  end
  self._main_module:UnLoadSubModule(content.SubModuleName, self._source_tag)
end

function GameSubModuleBase_TabManager:_ChangeContentState(content, target_state)
  if nil == content or content.State == target_state then
    return false
  end
  local old_state = content.State
  content.State = target_state
  local const_content = content:Const()
  if target_state >= ContentState.Initializing and target_state <= ContentState.DeActivating then
    if nil == content.ContentModule then
      _SP.Logger.LogWarn("GameSubModuleBase_TabManager:_ChangeContentState: Can't change %s state from %s to %s because content module not loaded", content:GetNameForLog(), tostring(old_state), tostring(target_state))
      content.State = old_state
      return false
    end
    if target_state == ContentState.Initializing then
      if old_state >= ContentState.Initializing then
        _SP.Logger.LogWarn("GameSubModuleBase_TabManager:_ChangeContentState: Can't change %s state from %s to %s", content:GetNameForLog(), tostring(old_state), tostring(target_state))
        content.State = old_state
        return false
      end
      if nil ~= content.ContentModule.TabContentData then
        local owner = content.ContentModule.TabContentData
        local bOwnerIsThisContent = owner == const_content
        local bOwnerStillHeldByThisManager = owner.TabManager == self and owner.State >= ContentState.Initializing and owner.State <= ContentState.DeActivating
        if bOwnerIsThisContent or bOwnerStillHeldByThisManager then
          _SP.Logger.LogWarn("GameSubModuleBase_TabManager:_ChangeContentState: Can't change %s state from %s to %s because content module has already been initialized by %s", content:GetNameForLog(), tostring(old_state), tostring(target_state), owner:GetNameForLog())
          content.State = old_state
          return false
        end
        rawset(content.ContentModule, "TabContentData", nil)
      end
      if not content:IsValid() or self._next_content_data == content and nil ~= self._current_content_data then
        return self:_ChangeContentState(content, ContentState.Loaded)
      end
      local const_content_before = nil ~= self._previous_content_data and self._previous_content_data:Const() or nil
      rawset(content.ContentModule, "TabContentData", const_content)
      self._container_data.ContainerModule:OnTabPreInitialize_SubModuleBase(const_content, const_content_before, const_content.InitializeWaitingList)
      content.ContentModule:OnTabInitialize_SubModuleBase(const_content, const_content_before, const_content.InitializeWaitingList)
      self._container_data.ContainerModule:OnTabPostInitialize_SubModuleBase(const_content, const_content_before, const_content.InitializeWaitingList)
      if not content.InitializeWaitingList:CheckWaitingListIsEmpty() then
        content.InitializeWaitingList:StartCheck()
      else
        return self:_ChangeContentState(content, ContentState.Initialized)
      end
    elseif target_state == ContentState.Initialized then
      if old_state ~= ContentState.Initializing then
        _SP.Logger.LogWarn("GameSubModuleBase_TabManager:_ChangeContentState: Can't change %s state from %s to %s", content:GetNameForLog(), tostring(old_state), tostring(target_state))
        content.State = old_state
        return false
      end
      if nil == content.ContentModule.TabContentData then
        _SP.Logger.LogWarn("GameSubModuleBase_TabManager:_ChangeContentState: Can't change %s state from %s to %s because content module not initialized", content:GetNameForLog(), tostring(old_state), tostring(target_state))
        content.State = old_state
        return false
      end
      if content.ContentModule.TabContentData ~= const_content then
        _SP.Logger.LogWarn("GameSubModuleBase_TabManager:_ChangeContentState: Can't change %s state from %s to %s because content module has already been initialized by %s", content:GetNameForLog(), tostring(old_state), tostring(target_state), content.ContentModule.TabContentData:GetNameForLog())
        content.State = old_state
        return false
      end
      if content == self._next_content_data and nil ~= self._first_switch_waiting_handle then
        self._first_switch_waiting_handle:OnWaitingOver()
        rawset(self, "_first_switch_waiting_handle", nil)
      end
      if self._container_data.State == ContainerState.Active then
        return self:_ChangeContentState(content, ContentState.Activating)
      elseif self._container_data.State >= ContainerState.DeActive then
        return self:_ChangeContentState(content, ContentState.Loaded)
      end
    elseif target_state == ContentState.Activating then
      if old_state ~= ContentState.Initialized then
        _SP.Logger.LogWarn("GameSubModuleBase_TabManager:_ChangeContentState: Can't change %s state from %s to %s", content:GetNameForLog(), tostring(old_state), tostring(target_state))
        content.State = old_state
        return false
      end
      if nil == content.ContentModule.TabContentData then
        _SP.Logger.LogWarn("GameSubModuleBase_TabManager:_ChangeContentState: Can't change %s state from %s to %s because content module not initialized", content:GetNameForLog(), tostring(old_state), tostring(target_state))
        content.State = old_state
        return false
      end
      if content.ContentModule.TabContentData ~= const_content then
        _SP.Logger.LogWarn("GameSubModuleBase_TabManager:_ChangeContentState: Can't change %s state from %s to %s because content module has already been initialized by %s", content:GetNameForLog(), tostring(old_state), tostring(target_state), content.ContentModule.TabContentData:GetNameForLog())
        content.State = old_state
        return false
      end
      local const_content_before = nil ~= self._previous_content_data and self._previous_content_data:Const() or nil
      self._container_data.ContainerModule:OnTabPreActive_SubModuleBase(const_content, const_content_before)
      content.ContentModule:OnTabActive_SubModuleBase(const_content, const_content_before)
      self._container_data.ContainerModule:OnTabPostActive_SubModuleBase(const_content, const_content_before)
    elseif target_state == ContentState.Active then
      if old_state ~= ContentState.Activating then
        _SP.Logger.LogWarn("GameSubModuleBase_TabManager:_ChangeContentState: Can't change %s state from %s to %s", content:GetNameForLog(), tostring(old_state), tostring(target_state))
        content.State = old_state
        return false
      end
      if nil == content.ContentModule.TabContentData then
        _SP.Logger.LogWarn("GameSubModuleBase_TabManager:_ChangeContentState: Can't change %s state from %s to %s because content module not initialized", content:GetNameForLog(), tostring(old_state), tostring(target_state))
        content.State = old_state
        return false
      end
      if content.ContentModule.TabContentData ~= const_content then
        _SP.Logger.LogWarn("GameSubModuleBase_TabManager:_ChangeContentState: Can't change %s state from %s to %s because content module has already been initialized by %s", content:GetNameForLog(), tostring(old_state), tostring(target_state), content.ContentModule.TabContentData:GetNameForLog())
        content.State = old_state
        return false
      end
      if not content:IsValid() or content ~= self._current_content_data and content ~= self._next_content_data then
        return self:_ChangeContentState(content, ContentState.DeActivating)
      end
      if content == self._next_content_data then
        self:_OnContentSwitchFinish()
      end
    elseif target_state == ContentState.DeActivating then
      if old_state ~= ContentState.Active then
        _SP.Logger.LogWarn("GameSubModuleBase_TabManager:_ChangeContentState: Can't change %s state from %s to %s", content:GetNameForLog(), tostring(old_state), tostring(target_state))
        content.State = old_state
        return false
      end
      if nil == content.ContentModule.TabContentData then
        _SP.Logger.LogWarn("GameSubModuleBase_TabManager:_ChangeContentState: Can't change %s state from %s to %s because content module not initialized", content:GetNameForLog(), tostring(old_state), tostring(target_state))
        content.State = old_state
        return false
      end
      if content.ContentModule.TabContentData ~= const_content then
        _SP.Logger.LogWarn("GameSubModuleBase_TabManager:_ChangeContentState: Can't change %s state from %s to %s because content module has already been initialized by %s", content:GetNameForLog(), tostring(old_state), tostring(target_state), content.ContentModule.TabContentData:GetNameForLog())
        content.State = old_state
        return false
      end
      local const_content_next = nil ~= self._next_content_data and self._next_content_data:Const() or nil
      self._container_data.ContainerModule:OnTabPreDeActive_SubModuleBase(const_content, const_content_next)
      content.ContentModule:OnTabDeActive_SubModuleBase(const_content, const_content_next)
      self._container_data.ContainerModule:OnTabPostDeActive_SubModuleBase(const_content, const_content_next)
    end
  else
    if nil ~= content.ContentModule and content.ContentModule.TabContentData == const_content then
      local content_module = content.ContentModule
      rawset(content.ContentModule, "TabContentData", nil)
      local const_content_next = nil ~= self._next_content_data and self._next_content_data:Const() or nil
      self._container_data.ContainerModule:OnTabPreUnInitialize_SubModuleBase(const_content, const_content_next)
      content_module:OnTabUnInitialize_SubModuleBase(const_content, const_content_next)
      self._container_data.ContainerModule:OnTabPostUnInitialize_SubModuleBase(const_content, const_content_next)
    end
    if self._current_content_data == content then
      self:_SetCurrentContent(nil)
      if nil ~= self._next_content_data then
        self:_UpdateContentState(self._next_content_data)
      end
    elseif content.Abandoned then
      self:_UnloadContent(content)
      content.State = ContentState.None
      self._content_data_map[content.Name] = nil
      table.remove(self._const_content_data_list, content.Index)
      for _, remain_content in pairs(self._content_data_map) do
        if remain_content.Index > content.Index then
          remain_content.Index = remain_content.Index - 1
        end
      end
    elseif target_state == ContentState.Loading then
      if content:IsLoaded() then
        content.State = ContentState.Loaded
      elseif content:IsValid() then
        self:_LoadContent(content)
      end
    elseif target_state == ContentState.Loaded then
      if self._container_data.State >= ContainerState.DeActive then
        if self._main_module:IsSubModuleReferenced(content.SubModuleName, self._source_tag) then
          content.State = ContentState.UnLoading
          self:_UnloadContent(content)
        else
          content.State = ContentState.None
        end
      elseif not content:IsLoaded() then
        if self._main_module:IsSubModuleReferenced(content.SubModuleName, self._source_tag) then
          content.State = ContentState.Loading
        else
          content.State = ContentState.None
        end
      end
    elseif target_state == ContentState.UnLoading then
      if content:IsLoaded() then
        self:_UnloadContent(content)
      else
        content.State = ContentState.None
      end
    end
  end
  return true
end

function GameSubModuleBase_TabManager:_UpdateContentState(content)
  if nil == content then
    return false
  end
  local target_state
  if content.State == ContentState.Initializing then
    if content.InitializeWaitingList:CheckWaitingListIsEmpty() then
      content.InitializeWaitingList:CheckAndExecuteWaitingList()
      if content.State ~= ContentState.Initializing then
        return true
      end
    end
    if content.InitializeWaitingList.bToCheckCountDown then
      if self._container_data.State > ContainerState.Active then
        target_state = ContentState.Loaded
      else
        target_state = ContentState.Initializing
      end
    elseif content == self._next_content_data then
      if content:IsValid() and self._container_data.State <= ContainerState.Active then
        target_state = ContentState.Initialized
      else
        target_state = ContentState.Loaded
      end
    else
      target_state = ContentState.Loaded
    end
  elseif content.State == ContentState.Initialized then
    if content:IsValid() and self._container_data.State <= ContainerState.Active and (self._current_content_data == content and nil == self._next_content_data or self._next_content_data == content) then
      if self._container_data.State == ContainerState.Active then
        target_state = ContentState.Activating
      else
        target_state = ContentState.Initialized
      end
    else
      target_state = ContentState.Loaded
    end
  elseif content.State == ContentState.Active then
    if content:IsValid() and self._container_data.State <= ContainerState.Active and (self._current_content_data == content and nil == self._next_content_data or self._next_content_data == content) then
      target_state = ContentState.Active
    else
      target_state = ContentState.DeActivating
    end
  elseif content.State == ContentState.Activating or content.State == ContentState.DeActivating then
    target_state = content.State
  end
  if nil == target_state then
    if self:_ShouldLoadContent(content) then
      if content:IsLoaded() then
        if self._next_content_data == content and nil == self._current_content_data then
          target_state = ContentState.Initializing
        else
          target_state = ContentState.Loaded
        end
      else
        target_state = ContentState.Loading
      end
    elseif content:IsLoaded() then
      if self:_ShouldKeepContent(content) then
        target_state = ContentState.Loaded
      else
        target_state = ContentState.UnLoading
      end
    else
      target_state = ContentState.None
    end
  end
  if nil == target_state or target_state == content.State then
    return false
  end
  return self:_ChangeContentState(content, target_state)
end

function GameSubModuleBase_TabManager:_CalcIndexRange(index_min, index_max, index_center, index_count)
  index_count = math.min(index_count, index_max - index_min + 1)
  local index_begin = index_center - math.floor(index_count * 0.5)
  local index_end = index_begin + index_count - 1
  local delta = 0
  if index_min > index_begin then
    delta = index_begin - index_min
  elseif index_max < index_end then
    delta = index_end - index_max
  end
  index_begin = index_begin - delta
  index_end = index_end - delta
  return index_begin, index_end
end

function GameSubModuleBase_TabManager:_UpdateContentTier()
  local anchor_content_data = self._next_content_data or self._current_content_data
  if nil == anchor_content_data then
    return
  end
  local index_min = 1
  local index_max = #self._const_content_data_list
  local need_update_map = self._temp_table_pool:BorrowTempTable(true)
  local index_begin, index_end = self:_CalcIndexRange(index_min, index_max, anchor_content_data.Index, self._context:GetKeepCount())
  for _, content in pairs(self._content_data_map) do
    content.Tier = -1
    if index_begin <= content.Index and index_end >= content.Index then
      if content.UnloadCountdownElapsed >= 0 then
        content.UnloadCountdownElapsed = -1
        need_update_map[content] = true
      end
    elseif content.UnloadCountdownElapsed < 0 then
      content.UnloadCountdownElapsed = 0
      need_update_map[content] = true
    end
  end
  index_begin = anchor_content_data.Index + 1
  index_end = index_begin - 1
  local tier_max = self._context:GetTierMax()
  for tier = 1, tier_max do
    local new_index_begin, new_index_end = self:_CalcIndexRange(index_min, index_max, anchor_content_data.Index, self._context:GetLoadCount(tier) + index_end - index_begin + 1)
    if index_begin > new_index_begin then
      for index = new_index_begin, index_begin - 1 do
        local content = self:_RawGetContentByIndex(index)
        if nil ~= content and content:IsValid() and content.Tier ~= tier then
          content.Tier = tier
          need_update_map[content] = true
        end
      end
      index_begin = new_index_begin
    end
    if index_end < new_index_end then
      for index = index_end + 1, new_index_end do
        local content = self:_RawGetContentByIndex(index)
        if nil ~= content and content:IsValid() and content.Tier ~= tier then
          content.Tier = tier
          need_update_map[content] = true
        end
      end
      index_end = new_index_end
    end
  end
  self._context:SetLoadingTier(1)
  self._context:SetLoadingTierElapsed(0)
  self:_UpdateContentLoadingTier(0, need_update_map)
  for content, _ in pairs(need_update_map) do
    self:_UpdateContentState(content)
  end
  self._temp_table_pool:ReturnTempTable(need_update_map, true)
end

function GameSubModuleBase_TabManager:_UpdateContentLoadingTier(delta_seconds, out_need_update_map)
  if nil == out_need_update_map then
    out_need_update_map = {}
  end
  local tier_max = self._context:GetTierMax()
  local loading_tier = self._context:GetLoadingTier()
  if tier_max <= loading_tier then
    return out_need_update_map
  end
  local loaded_tier = tier_max
  for _, content in pairs(self._content_data_map) do
    if content.Tier > 0 and not content:IsLoaded() then
      loaded_tier = content.Tier - 1
      if loaded_tier < 1 then
        break
      end
    end
  end
  if loading_tier < loaded_tier then
    self._context:SetLoadingTier(loaded_tier)
    self._context:SetLoadingTierElapsed(0)
  elseif loading_tier == loaded_tier then
    local loading_tier_elapsed = self._context:GetLoadingTierElapsed() + delta_seconds
    if loading_tier_elapsed < self._context:GetLoadInterval(loading_tier + 1) then
      self._context:SetLoadingTierElapsed(loading_tier_elapsed)
    else
      self._context:SetLoadingTier(loading_tier + 1)
      self._context:SetLoadingTierElapsed(0)
      for _, content in pairs(self._content_data_map) do
        if self:_ShouldLoadContent(content) and not content:IsLoaded() then
          out_need_update_map[content] = true
        end
      end
    end
  end
  return out_need_update_map
end

function GameSubModuleBase_TabManager:_SetContentCustomData(content, custom_data)
  if nil == content or content.CustomData == custom_data then
    return
  end
  rawset(content, "CustomData", custom_data)
  if nil ~= content.ContentModule then
    content.ContentModule:OnTabCustomData_SubModuleBase(content:Const(), custom_data)
  end
end

function GameSubModuleBase_TabManager:_SetCurrentContent(content)
  if content == self._current_content_data then
    return false
  end
  if nil ~= content and not content:IsValid() then
    return false
  end
  rawset(self, "_previous_content_data", self._current_content_data)
  rawset(self, "_current_content_data", content)
  return true
end

function GameSubModuleBase_TabManager:_GetContentInitOwner(content)
  if content.ContentModule == nil then
    return nil
  end
  local owner = content.ContentModule.TabContentData
  if nil == owner or owner == content:Const() then
    return nil
  end
  if owner.TabManager == self and owner.State >= ContentState.Initializing and owner.State <= ContentState.DeActivating then
    return owner
  end
  return nil
end

function GameSubModuleBase_TabManager:_AcquireInputLock()
  if self._allow_input_during_switch or self._input_lock_held then
    return
  end
  rawset(self, "_input_lock_held", true)
  _SP.UIManager:DisableInput(self._source_tag)
end

function GameSubModuleBase_TabManager:_ReleaseInputLock()
  if not self._input_lock_held then
    return
  end
  rawset(self, "_input_lock_held", false)
  _SP.UIManager:EnableInput(self._source_tag)
end

function GameSubModuleBase_TabManager:_AbortSwitch(reason)
  local content = self._next_content_data
  if nil ~= content then
    _SP.Logger.LogWithGFrameNumber("GameSubModuleBase_TabManager:_AbortSwitch: reason: %s, content: %s", tostring(reason), content:GetNameForLog())
    rawset(self, "_next_content_data", nil)
    if content.State == ContentState.Initializing then
      content.InitializeWaitingList:StopCheck()
      content.InitializeWaitingList:EmptyWaitingList()
    end
    if content.State >= ContentState.Initializing and content.State <= ContentState.DeActivating then
      self:_ChangeContentState(content, ContentState.Loaded)
    end
  end
  if nil ~= self._first_switch_waiting_handle then
    self._first_switch_waiting_handle:OnWaitingOver()
    rawset(self, "_first_switch_waiting_handle", nil)
  end
  self:_ReleaseInputLock()
  self:_UpdateContentTier()
  return nil ~= content
end

function GameSubModuleBase_TabManager:_SetNextContent(content)
  if content == self._next_content_data then
    return false
  end
  if nil ~= content and not content:IsEnterable() then
    return false
  end
  if nil == content then
    self:_ReleaseInputLock()
  else
    self:_AcquireInputLock()
  end
  rawset(self, "_next_content_data", content)
  self:_UpdateContentTier()
  if nil ~= self._current_content_data then
    self:_UpdateContentState(self._current_content_data)
  end
  if nil ~= content then
    self:_UpdateContentState(content)
    local init_owner = self:_GetContentInitOwner(content)
    if nil ~= init_owner then
      _SP.Logger.LogWarn("GameSubModuleBase_TabManager:_SetNextContent: Rollback switch to %s because content module has already been initialized by %s", content:GetNameForLog(), init_owner:GetNameForLog())
      self:_AbortSwitch("InitializeConflict")
      return false
    end
  end
  return true
end

function GameSubModuleBase_TabManager:_AutoChooseNextContent(force)
  if not force and self._next_content_data ~= nil then
    return false
  end
  if nil ~= self._current_content_data then
    for i = self._current_content_data.Index - 1, 1, -1 do
      if self:_SetNextContent(self:_RawGetContentByIndex(i, true)) then
        return true
      end
    end
    for i = self._current_content_data.Index + 1, #self._const_content_data_list do
      if self:_SetNextContent(self:_RawGetContentByIndex(i, true)) then
        return true
      end
    end
  end
  for i = 1, #self._const_content_data_list do
    if self:_SetNextContent(self:_RawGetContentByIndex(i, true)) then
      return true
    end
  end
  if force then
    self:_SetNextContent(nil)
  end
  return false
end

function GameSubModuleBase_TabManager:_OnContentSwitchFinish()
  if self._next_content_data == nil then
    return
  end
  self:_SetCurrentContent(self._next_content_data)
  self:_SetNextContent(nil)
end

function GameSubModuleBase_TabManager:_OnSubModuleLoadStart(sub_module_name)
  for _, content in pairs(self._content_data_map) do
    if content.SubModuleName == sub_module_name then
      self:_ChangeContentState(content, ContentState.Loading)
    end
  end
end

function GameSubModuleBase_TabManager:_OnSubModuleLoadFinish(sub_module_name, sub_module)
  if nil == sub_module_name then
    _SP.Logger.LogWarn("GameSubModuleBase_TabManager:_OnSubModuleLoadFinish: Parameter sub_module_name is nil !")
    return
  end
  if nil == sub_module then
    _SP.Logger.LogWarn("GameSubModuleBase_TabManager:_OnSubModuleLoadFinish: Parameter sub_module is nil (sub_module_name = %s) !", tostring(sub_module_name))
    return
  end
  for _, content in pairs(self._content_data_map) do
    if content.SubModuleName == sub_module_name then
      rawset(sub_module, "TabContainer", self._container_data.ContainerModule)
      rawset(content, "ContentModule", sub_module)
      self:_UpdateContentState(content)
    end
  end
end

function GameSubModuleBase_TabManager:_OnSubModuleUnLoadStart(sub_module_name)
  for _, content in pairs(self._content_data_map) do
    if content.SubModuleName == sub_module_name then
      self:_ChangeContentState(content, ContentState.UnLoading)
    end
  end
end

function GameSubModuleBase_TabManager:_OnSubModuleUnLoadFinish(sub_module_name)
  for _, content in pairs(self._content_data_map) do
    if content.SubModuleName == sub_module_name then
      rawset(content, "ContentModule", nil)
      self:_UpdateContentState(content)
    end
  end
end

function GameSubModuleBase_TabManager:_OnSystemUnlock(system_function_type, unlock, params)
  for _, content in pairs(self._content_data_map) do
    if content.SystemFunctionType == system_function_type then
      self:SetTabUnlock(content.Name, unlock)
    end
  end
end

function GameSubModuleBase_TabManager:_IsGateOnlyDisableReason(DisableReason)
  local system_disable_source = _SP.DataManager.DataEnumTypeConfig.SystemDisableSource
  return nil ~= system_disable_source and DisableReason == system_disable_source.Reconnecting
end

function GameSubModuleBase_TabManager:_ApplySystemEnableState(content, enable, reason_map)
  local bHasReason = nil ~= reason_map and nil ~= next(reason_map)
  local bHasRevokeReason = false
  if bHasReason then
    for disable_reason in pairs(reason_map) do
      if not self:_IsGateOnlyDisableReason(disable_reason) then
        bHasRevokeReason = true
        break
      end
    end
  end
  if bHasRevokeReason then
    self:_SetTabBlocked(content, nil, true)
    self:SetTabEnable(content.Name, false)
    return
  end
  if bHasReason then
    self:_SetTabBlocked(content, reason_map, true)
    return
  end
  self:_SetTabBlocked(content, nil, true)
  if enable then
    if not content.Enable then
      self:SetTabEnable(content.Name, true)
    end
  else
    self:SetTabEnable(content.Name, false)
  end
end

function GameSubModuleBase_TabManager:_SetTabBlocked(content, reason_map, bNotify)
  if nil == content then
    return false
  end
  _SP.SPUtil.ResetTable(content._block_reason_map)
  local bBlocked = false
  if nil ~= reason_map then
    for disable_reason in pairs(reason_map) do
      if self:_IsGateOnlyDisableReason(disable_reason) then
        content._block_reason_map[disable_reason] = true
        bBlocked = true
      end
    end
  end
  local bChanged = content.Blocked ~= bBlocked
  content.Blocked = bBlocked
  if bChanged and bNotify then
    _SP.Logger.LogWithGFrameNumber("GameSubModuleBase_TabManager:_SetTabBlocked: tab: %s, blocked: %s", content:GetNameForLog(), tostring(bBlocked))
    self._container_data.ContainerModule:OnTabBlockChange_SubModuleBase(content:Const())
  end
  return bChanged
end

function GameSubModuleBase_TabManager:_RefreshSystemFunctionStates()
  local SystemFunctionController = _SP.SystemFunctionController
  if nil == SystemFunctionController then
    return
  end
  for _, content in pairs(self._content_data_map) do
    local system_function_type = content.SystemFunctionType
    if nil ~= system_function_type then
      local reason_map = SystemFunctionController:GetSystemFunctionDisableInfo(system_function_type)
      local bEnable = SystemFunctionController:IsSystemFunctionEnable(system_function_type)
      self:_ApplySystemEnableState(content, bEnable, reason_map)
    end
  end
end

function GameSubModuleBase_TabManager:_OnNetworkInterrupted()
  local content = self._next_content_data
  if nil == content then
    return
  end
  _SP.Logger.LogWithGFrameNumber("GameSubModuleBase_TabManager:_OnNetworkInterrupted: release switch input lock, content: %s", content:GetNameForLog())
  self:_ReleaseInputLock()
end

function GameSubModuleBase_TabManager:_OnNetworkEstablished()
  self:_RefreshSystemFunctionStates()
end

function GameSubModuleBase_TabManager:_OnSystemEnable(system_function_type, enable, params)
  local reason_map = nil ~= params and params.DisableParams or nil
  for _, content in pairs(self._content_data_map) do
    if content.SystemFunctionType == system_function_type then
      self:_ApplySystemEnableState(content, enable, reason_map)
    end
  end
end

function GameSubModuleBase_TabManager:OnContainerInitialize(waiting_list)
  if self._container_data.State ~= ContainerState.None then
    return
  end
  self._container_data.State = ContainerState.Initialized
  if self._next_content_data ~= nil and not self._next_content_data:IsLoaded() then
    rawset(self, "_first_switch_waiting_handle", waiting_list:RegisterWaitingList(self._source_tag))
  end
end

function GameSubModuleBase_TabManager:OnContainerActive()
  local container_state = self._container_data.State
  if container_state ~= ContainerState.Initialized and container_state ~= ContainerState.DeActive then
    return
  end
  local b_resume_from_deactive = container_state == ContainerState.DeActive
  self._container_data.State = ContainerState.Active
  if b_resume_from_deactive then
    if self._current_content_data ~= nil then
      self:_UpdateContentState(self._current_content_data)
    end
    if nil ~= self._next_content_data then
      self:_UpdateContentState(self._next_content_data)
    end
    return
  end
  if nil ~= self._next_content_data then
    self:_UpdateContentState(self._next_content_data)
  end
end

function GameSubModuleBase_TabManager:OnContainerTick(delta_seconds)
  if self._container_data.State ~= ContainerState.Active then
    return
  end
  if self._next_content_data ~= nil and self._next_content_data.InitializeWaitingList.bToCheckCountDown then
    self._next_content_data.InitializeWaitingList:CheckAndExecuteWaitingList()
  end
  local need_update_map = self._temp_table_pool:BorrowTempTable(true)
  local content_data_map = _SP.CopyTable(self._content_data_map, self._temp_table_pool:BorrowTempTable(true))
  for _, content in pairs(content_data_map) do
    if content.State == ContentState.Loaded and content:IsDuringUnloadCountdown() then
      content.UnloadCountdownElapsed = content.UnloadCountdownElapsed + delta_seconds
      if not self:_ShouldKeepContent(content) then
        need_update_map[content] = true
      end
    end
  end
  self._temp_table_pool:ReturnTempTable(content_data_map, true)
  self:_UpdateContentLoadingTier(delta_seconds, need_update_map)
  for content, _ in pairs(need_update_map) do
    self:_UpdateContentState(content)
  end
  self._temp_table_pool:ReturnTempTable(need_update_map, true)
end

function GameSubModuleBase_TabManager:OnContainerDeActive()
  if self._container_data.State ~= ContainerState.Active then
    return
  end
  self._container_data.State = ContainerState.DeActive
  self:_AbortSwitch("ContainerDeActive")
  self:UpdateAllTabState()
  local sub_module_cfg = self._main_module:FindSubModuleConfig(self._container_data.ContainerModule.SubModuleName)
  if nil ~= sub_module_cfg and self._main_module:CheckSubModuleShouldConstructOnLoading(sub_module_cfg) then
    self._container_data.State = ContainerState.Initialized
  end
end

function GameSubModuleBase_TabManager:_StopInitializingContentWaiting()
  local content_data_map = _SP.CopyTable(self._content_data_map, self._temp_table_pool:BorrowTempTable(true))
  for _, content in pairs(content_data_map) do
    if content.State == ContentState.Initializing then
      content.InitializeWaitingList:StopCheck()
      content.InitializeWaitingList:EmptyWaitingList()
    end
  end
  self._temp_table_pool:ReturnTempTable(content_data_map, true)
end

function GameSubModuleBase_TabManager:_UnregisterNetworkHandlers()
  if self._network_establish_event_id ~= nil then
    _SP.NetWork:UnRegisterNetHandler(self._network_establish_event_id)
    rawset(self, "_network_establish_event_id", nil)
  end
  if nil ~= self._network_reconnecting_event_id then
    _SP.NetWork:UnRegisterNetHandler(self._network_reconnecting_event_id)
    rawset(self, "_network_reconnecting_event_id", nil)
  end
  if nil ~= self._network_disconnected_event_id then
    _SP.NetWork:UnRegisterNetHandler(self._network_disconnected_event_id)
    rawset(self, "_network_disconnected_event_id", nil)
  end
end

function GameSubModuleBase_TabManager:_UninitializeContents()
  local content_data_map = _SP.CopyTable(self._content_data_map, self._temp_table_pool:BorrowTempTable(true))
  for _, content in pairs(content_data_map) do
    local b_need_uninitialize = content.State >= ContentState.Initializing and content.State <= ContentState.DeActivating
    if b_need_uninitialize and content.ContentModule ~= nil and content.ContentModule.TabContentData == content:Const() then
      self:_ChangeContentState(content, ContentState.Loaded)
    end
    self:_UnloadContent(content)
  end
  self._temp_table_pool:ReturnTempTable(content_data_map, true)
end

function GameSubModuleBase_TabManager:_UnregisterSubModuleDelegates()
  if self._sub_module_unload_finish_bind_id ~= nil then
    self._main_module:UnRegisterSubModuleUnLoadFinishDelegate(self._sub_module_unload_finish_bind_id)
    rawset(self, "_sub_module_unload_finish_bind_id", nil)
  end
  if nil ~= self._sub_module_unload_start_bind_id then
    self._main_module:UnRegisterSubModuleUnLoadStartDelegate(self._sub_module_unload_start_bind_id)
    rawset(self, "_sub_module_unload_start_bind_id", nil)
  end
  if nil ~= self._sub_module_load_finish_bind_id then
    self._main_module:UnRegisterSubModuleLoadFinishDelegate(self._sub_module_load_finish_bind_id)
    rawset(self, "_sub_module_load_finish_bind_id", nil)
  end
  if nil ~= self._sub_module_load_start_bind_id then
    self._main_module:UnRegisterSubModuleLoadStartDelegate(self._sub_module_load_start_bind_id)
    rawset(self, "_sub_module_load_start_bind_id", nil)
  end
end

function GameSubModuleBase_TabManager:_UnregisterSystemFunctionDelegates()
  if self._system_enable_delegate_bind_id ~= nil then
    _SP.SystemFunctionController:UnRegisterOnSystemFunctionEnable(self._system_enable_delegate_bind_id)
    rawset(self, "_system_enable_delegate_bind_id", nil)
  end
  if nil ~= self._system_unlock_delegate_bind_id then
    _SP.SystemFunctionController:UnRegisterOnSystemFunctionUnlock(self._system_unlock_delegate_bind_id)
    rawset(self, "_system_unlock_delegate_bind_id", nil)
  end
end

function GameSubModuleBase_TabManager:OnContainerUnInitialize()
  _SP.Logger.LogWithGFrameNumber("GameSubModuleBase_TabManager:OnContainerUnInitialize: source_tag: %s, container_state: %s", tostring(self._source_tag), self._container_data:GetStateName())
  self:_UnregisterNetworkHandlers()
  self:_StopInitializingContentWaiting()
  if self._container_data.State == ContainerState.Active then
    self:OnContainerDeActive()
  end
  self._container_data.State = ContainerState.UnInitialized
  self:_AbortSwitch("ContainerUnInitialize")
  self:_UninitializeContents()
  self:_UnregisterSubModuleDelegates()
  self:_UnregisterSystemFunctionDelegates()
  self:_ReleaseInputLock()
end

function GameSubModuleBase_TabManager:RegisterTabContent(name, sub_module_name, custom_data, unlock, enable)
  if type(name) ~= "string" or #name < 1 then
    _SP.Logger.LogWarn("GameSubModuleBase_TabManager:RegisterTabContent: Invalid tab name = %s", tostring(name))
    return nil
  end
  local existing_content = self:GetTabContent(name, true)
  if nil ~= existing_content then
    _SP.Logger.LogWarn("GameSubModuleBase_TabManager:RegisterTabContent: Duplicated registration by tab name = %s", tostring(name))
    return existing_content
  end
  if type(sub_module_name) ~= "string" or #sub_module_name < 1 then
    _SP.Logger.LogWarn("GameSubModuleBase_TabManager:RegisterTabContent: Invalid sub module name = %s", tostring(sub_module_name))
    return nil
  end
  if nil == self._main_module:FindSubModuleConfig(sub_module_name) then
    _SP.Logger.LogWarn("GameSubModuleBase_TabManager:RegisterTabContent: SubModuleConfig not found by MainModuleType = %s, MainModulePath = %s, SubModuleName = %s", tostring(self._main_module.ModuleType), tostring(self._main_module.MainModulePath), tostring(sub_module_name))
    return nil
  end
  local index = #self._const_content_data_list + 1
  local content = GameSubModuleBase_TabContentData.New(self, self._container_data, index, name, sub_module_name)
  self:_SetContentCustomData(content, custom_data)
  if nil ~= unlock then
    content.Unlock = unlock
  end
  if nil ~= enable then
    content.Enable = enable
  end
  self._content_data_map[name] = content
  local const_content = content:Const()
  self._const_content_data_list[index] = const_content
  return const_content
end

function GameSubModuleBase_TabManager:RegisterTabContentFromSystemType(name, system_function_type, custom_data)
  if type(name) ~= "string" or #name < 1 then
    _SP.Logger.LogWarn("GameSubModuleBase_TabManager:RegisterTabContentFromSystemType: Invalid tab name = %s", tostring(name))
    return nil
  end
  local existing_content = self:GetTabContent(name, true)
  if nil ~= existing_content then
    _SP.Logger.LogWarn("GameSubModuleBase_TabManager:RegisterTabContentFromSystemType: Duplicated registration by tab name = %s", tostring(name))
    return existing_content
  end
  if type(system_function_type) ~= "number" or nil == _SP.FindValueKeyInTbl(_SP.SystemFunctionController.Config.SystemFunctionType, system_function_type) then
    _SP.Logger.LogWarn("GameSubModuleBase_TabManager:RegisterTabContentFromSystemType: Invalid system function type = %s", tostring(system_function_type))
    return nil
  end
  local SystemFunctionController = self._main_module:GetSubModule("SystemFunctionController")
  if nil == SystemFunctionController then
    _SP.Logger.LogWarn("GameSubModuleBase_TabManager:RegisterTabContentFromSystemType: SystemFunctionController not found in current main module: MainModuleType = %s, MainModulePath = %s", tostring(self._main_module.ModuleType), tostring(self._main_module.MainModulePath))
    return nil
  end
  local sub_module_name = SystemFunctionController:GetSystemSubModuleName(system_function_type)
  if nil == sub_module_name then
    _SP.Logger.LogWarn("GameSubModuleBase_TabManager:RegisterTabContentFromSystemType: Failed to find sub module name by SystemFunctionType = %s", SystemFunctionController:GetSystemFunctionName(system_function_type))
    return
  end
  if nil == self._main_module:FindSubModuleConfig(sub_module_name) then
    _SP.Logger.LogWarn("GameSubModuleBase_TabManager:RegisterTabContentFromSystemType: SubModuleConfig not found by MainModuleType = %s, MainModulePath = %s, SubModuleName = %s", tostring(self._main_module.ModuleType), tostring(self._main_module.MainModulePath), tostring(sub_module_name))
    return nil
  end
  if nil == self._system_unlock_delegate_bind_id then
    rawset(self, "_system_unlock_delegate_bind_id", SystemFunctionController:RegisterOnSystemFunctionUnlock(self, self._OnSystemUnlock))
  end
  if nil == self._system_enable_delegate_bind_id then
    rawset(self, "_system_enable_delegate_bind_id", SystemFunctionController:RegisterOnSystemFunctionEnable(self, self._OnSystemEnable))
  end
  local index = #self._const_content_data_list + 1
  local content = GameSubModuleBase_TabContentData.New(self, self._container_data, index, name, sub_module_name, system_function_type)
  self:_SetContentCustomData(content, custom_data)
  content.Unlock = SystemFunctionController:IsSystemFunctionUnlock(system_function_type)
  content.Enable = SystemFunctionController:CheckTargetSystemFunctionEnable(system_function_type)
  self:_SetTabBlocked(content, SystemFunctionController:GetSystemFunctionDisableInfo(system_function_type), false)
  self._content_data_map[name] = content
  local const_content = content:Const()
  self._const_content_data_list[index] = const_content
  return const_content
end

function GameSubModuleBase_TabManager:UnRegisterTabContent(name)
  local content = self:_RawGetContent(name)
  if nil == content then
    return false
  end
  content.Abandoned = true
  if self._next_content_data == content then
    self:_AutoChooseNextContent(true)
  end
  self:_UpdateContentState(content)
  return true
end

function GameSubModuleBase_TabManager:GetTabContent(name, try)
  local content = self:_RawGetContent(name, try)
  return nil ~= content and content:Const() or nil
end

function GameSubModuleBase_TabManager:GetTabContentByIndex(index, try)
  local const_content = self._const_content_data_list[index]
  if nil == const_content and not try then
    _SP.Logger.LogWarn("GameSubModuleBase_TabManager:GetTabContentByIndex: Tab content not found by index = %s", tostring(index))
  end
  return const_content
end

function GameSubModuleBase_TabManager:GetTabContentList()
  return self._const_content_data_list
end

function GameSubModuleBase_TabManager:SortTabContentList(sorter)
  table.sort(self._const_content_data_list, sorter)
  for index, const_content in ipairs(self._const_content_data_list) do
    self._content_data_map[const_content.Name].Index = index
  end
end

function GameSubModuleBase_TabManager:IsTabUnlock(name)
  local content = self:_RawGetContent(name)
  return nil ~= content and content.Unlock
end

function GameSubModuleBase_TabManager:SetTabUnlock(name, unlock)
  local content = self:_RawGetContent(name)
  if nil == content then
    return false
  end
  if content.Unlock == unlock then
    return false
  end
  content.Unlock = unlock
  self._container_data.ContainerModule:OnTabUnlock_SubModuleBase(content:Const())
  if not content.Unlock and (self._current_content_data == content or self._next_content_data == content) then
    self:_AutoChooseNextContent(self._next_content_data == content)
  end
  self:_UpdateContentState(content)
  return true
end

function GameSubModuleBase_TabManager:IsTabEnable(name)
  local content = self:_RawGetContent(name)
  return nil ~= content and content.Enable and not content.Abandoned
end

function GameSubModuleBase_TabManager:IsTabEnterable(name)
  local content = self:_RawGetContent(name, true)
  return nil ~= content and content:IsEnterable()
end

function GameSubModuleBase_TabManager:GetTabBlockReasonMap(name, out_reason_map)
  local result_map = out_reason_map or {}
  local content = self:_RawGetContent(name, true)
  if nil == content then
    return result_map
  end
  for disable_reason in pairs(content._block_reason_map) do
    result_map[disable_reason] = true
  end
  return result_map
end

function GameSubModuleBase_TabManager:SetTabEnable(name, enable)
  local content = self:_RawGetContent(name)
  if nil == content then
    return false
  end
  if content.Enable == enable then
    return false
  end
  content.Enable = enable
  if not enable then
    self:_SetTabBlocked(content, nil, true)
  end
  self._container_data.ContainerModule:OnTabEnable_SubModuleBase(content:Const())
  if not enable then
    if self._next_content_data == content then
      self:_AbortSwitch("TabDisabled")
      self:_AutoChooseNextContent(false)
    elseif self._current_content_data == content then
      self:_AutoChooseNextContent(false)
    end
  end
  self:_UpdateContentState(content)
  return true
end

function GameSubModuleBase_TabManager:IsTabForceKeep(name)
  local content = self:_RawGetContent(name)
  return nil ~= content and content.ForceKeep
end

function GameSubModuleBase_TabManager:SetTabForceKeep(name, force_keep)
  local content = self:_RawGetContent(name)
  if nil == content then
    return false
  end
  if content.ForceKeep == force_keep then
    return false
  end
  content.ForceKeep = force_keep
  return true
end

function GameSubModuleBase_TabManager:IsTabCanSwitch(name, log)
  local content = self:_RawGetContent(name, not log)
  if nil == content then
    return false
  end
  if content.Blocked then
    if log then
      _SP.Logger.LogWarn("GameSubModuleBase_TabManager:IsTabCanSwitch: Can't switch blocked %s", content:GetNameForLog())
    end
    return false
  end
  if self._container_data.State > ContainerState.Active then
    _SP.Logger.LogWarn("GameSubModuleBase_TabManager:IsTabCanSwitch: Can't switch %s after container deactivated", content:GetNameForLog())
    return false
  end
  if not content.Unlock then
    if log then
      _SP.Logger.LogWarn("GameSubModuleBase_TabManager:IsTabCanSwitch: Can't switch locked %s", content:GetNameForLog())
    end
    return false
  end
  if not content.Enable then
    if log then
      _SP.Logger.LogWarn("GameSubModuleBase_TabManager:IsTabCanSwitch: Can't switch disable %s", content:GetNameForLog())
    end
    return false
  end
  if content.Abandoned then
    if log then
      _SP.Logger.LogWarn("GameSubModuleBase_TabManager:IsTabCanSwitch: Can't switch abandoned %s", content:GetNameForLog())
    end
    return false
  end
  if content == self._current_content_data then
    if log then
      _SP.Logger.LogWarn("GameSubModuleBase_TabManager:IsTabCanSwitch: Can't switch to current tab %s", content:GetNameForLog())
    end
    return false
  end
  if content == self._next_content_data then
    if log then
      _SP.Logger.LogWarn("GameSubModuleBase_TabManager:IsTabCanSwitch: Duplicated switch request to tab %s", content:GetNameForLog())
    end
    return false
  end
  return true
end

function GameSubModuleBase_TabManager:IsTabLoaded(name)
  local content = self:_RawGetContent(name)
  return nil ~= content and content:IsLoaded()
end

function GameSubModuleBase_TabManager:GetTabModule(name)
  local content = self:_RawGetContent(name)
  return nil ~= content and content.ContentModule or nil
end

function GameSubModuleBase_TabManager:GetCurrentTab()
  return self._current_content_data ~= nil and self._current_content_data:Const() or nil
end

function GameSubModuleBase_TabManager:IsCurrentTab(name)
  local content = self:_RawGetContent(name)
  return nil ~= content and content == self._current_content_data
end

function GameSubModuleBase_TabManager:GetNextTab()
  return self._next_content_data ~= nil and self._next_content_data:Const() or nil
end

function GameSubModuleBase_TabManager:IsNextTab(name)
  local content = self:_RawGetContent(name)
  return nil ~= content and content == self._next_content_data
end

function GameSubModuleBase_TabManager:SwitchTab(name, try)
  if self:IsSwitchingTab() then
    return false
  end
  if not self:IsTabCanSwitch(name, not try) then
    return false
  end
  return self:_SetNextContent(self:_RawGetContent(name, try))
end

function GameSubModuleBase_TabManager:AllowInputDuringSwitch(allow_input_during_switch)
  if self._allow_input_during_switch == allow_input_during_switch then
    return false
  end
  self._allow_input_during_switch = not not allow_input_during_switch
  return true
end

function GameSubModuleBase_TabManager:IsInputDuringSwitchAllowed()
  return self._allow_input_during_switch
end

function GameSubModuleBase_TabManager:IsSwitchingTab()
  return self._next_content_data ~= nil
end

function GameSubModuleBase_TabManager:UpdateTabState(name)
  local content = self:_RawGetContent(name)
  if nil ~= content then
    self:_UpdateContentState(content)
  end
end

function GameSubModuleBase_TabManager:UpdateAllTabState()
  for _, content in pairs(self._content_data_map) do
    self:_UpdateContentState(content)
  end
end

function GameSubModuleBase_TabManager:SetTabCustomData(name, custom_data)
  local content = self:_RawGetContent(name)
  if nil == content then
    return
  end
  self:_SetContentCustomData(content, custom_data)
end

function GameSubModuleBase_TabManager:OnTabInitializeFinish(name)
  local content = self:_RawGetContent(name)
  if nil == content then
    return
  end
  self:_ChangeContentState(content, ContentState.Initialized)
end

function GameSubModuleBase_TabManager:OnTabActiveFinish(name)
  local content = self:_RawGetContent(name)
  if nil == content then
    return
  end
  self:_ChangeContentState(content, ContentState.Active)
end

function GameSubModuleBase_TabManager:OnTabDeActiveFinish(name)
  local content = self:_RawGetContent(name)
  if nil == content or content.State ~= ContentState.DeActivating then
    return
  end
  self:_ChangeContentState(content, ContentState.Loaded)
end

return GameSubModuleBase_TabManager
