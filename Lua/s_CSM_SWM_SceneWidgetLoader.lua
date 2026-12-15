local s_CSM_SWM_SceneWidgetLoader = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_SWM_SceneWidgetLoader:OnConstruct()
end

function s_CSM_SWM_SceneWidgetLoader:OnInitialize()
  self.WhileWorldStateList = {
    [UE.EWorldState.EWS_Fight] = true
  }
  self._LoadedAssetGroup = {}
  self:InitConditionHandler()
  self.OnWorldStateChangeHandle = _SP.WorldStateSystem:RegisterOnWorldStateEnter(self, self.LoadAssetOnWorldStateChange)
  self:CheckAssetLoadConfig()
end

function s_CSM_SWM_SceneWidgetLoader:OnUnInitialize()
  self.WhileWorldStateList = nil
  self.ConditionHandlers = nil
  for _, AssetHandles in pairs(self._LoadedAssetGroup or {}) do
    for _, Handle in pairs(AssetHandles or {}) do
      _SP.LoadManager:ReleaseLoadHandle(Handle)
    end
  end
  self._LoadedAssetGroup = nil
  if self.OnWorldStateChangeHandle then
    _SP.WorldStateSystem:UnRegisterOnWorldStateEnter(self.OnWorldStateChangeHandle)
    self.OnWorldStateChangeHandle = nil
  end
end

function s_CSM_SWM_SceneWidgetLoader:RegisterConditionHandler(FunctionName, LuaObject, Callback)
  self.ConditionHandlers[FunctionName] = {LuaObject = LuaObject, Callback = Callback}
end

function s_CSM_SWM_SceneWidgetLoader:InitConditionHandler()
  self.ConditionHandlers = {}
  self:RegisterConditionHandler("MainModule", self, self.Condition_CheckMainModuleEqual)
  self:RegisterConditionHandler("WorldState", self, self.Condition_CheckWorldStateEqual)
end

function s_CSM_SWM_SceneWidgetLoader:Condition_CheckMainModuleEqual(Params)
  if nil == Params then
    return false
  end
  local CurrentModuleType = _SP.ModuleManager.CurrentModuleType
  for _, Value in pairs(Params) do
    if Value == CurrentModuleType then
      return true
    end
  end
  return false
end

function s_CSM_SWM_SceneWidgetLoader:Condition_CheckWorldStateEqual(Params)
  if nil == Params then
    return false
  end
  local CurrentWorldState = _SP.WorldStateSystem:GetCurrentWorldState()
  for _, Value in pairs(Params) do
    if Value == CurrentWorldState then
      return true
    end
  end
  return false
end

function s_CSM_SWM_SceneWidgetLoader:IsConfigConditionGroupMet(ConditionGroup)
  if nil == ConditionGroup then
    return false
  end
  local IsConditionMet = true
  for _, Condition in pairs(ConditionGroup) do
    IsConditionMet = true
    for FunctionName, Param in pairs(Condition) do
      if not self.ConditionHandlers[FunctionName] then
        _SP.Logger.LogFormat("s_CSM_SWM_SceneWidgetLoader:IsConfigConditionGroupMet ConditionName:%q not registered", FunctionName)
      elseif self.ConditionHandlers[FunctionName].Callback(self.ConditionHandlers[FunctionName].Luaobject, Param) == false then
        IsConditionMet = false
        break
      end
    end
    if true == IsConditionMet then
      return true
    end
  end
  return false
end

function s_CSM_SWM_SceneWidgetLoader:LoadAssetOnWorldStateChange(FromWorldState, ToWorldState)
  if self.WhileWorldStateList[FromWorldState.EWS] == true or self.WhileWorldStateList[ToWorldState.EWS] == true then
    self:CheckAssetLoadConfig()
  end
end

function s_CSM_SWM_SceneWidgetLoader:CheckAssetLoadConfig()
  _SP.Logger.Log("s_CSM_SWM_SceneWidgetLoader:CheckAssetLoadConfig")
  for _, LoadConfig in pairs(self.SubModuleConfig.AutoLoadConfig) do
    if self:IsConfigConditionGroupMet(LoadConfig.ConditionGroup) then
      self:LoadAssetGroupAsync(LoadConfig.AssetGroup)
    else
      self:ReleaseAssetGroup(LoadConfig.AssetGroup)
    end
  end
end

function s_CSM_SWM_SceneWidgetLoader:LoadAssetGroupAsync(AssetGroupNames)
  if nil == AssetGroupNames then
    _SP.Logger.LogWarn("s_CSM_SWM_SceneWidgetLoader:LoadAssetGroupAsync AssetGroupID is nil")
    return nil
  end
  local Result = {}
  for _, GroupName in pairs(AssetGroupNames) do
    local AssetGroup = self.SubModuleConfig.LoadAssetGroup[GroupName]
    if nil == AssetGroup then
      _SP.Logger.LogWarn("s_CSM_SWM_SceneWidgetLoader:LoadAssetGroupAsync GroupName:%q not found in SMC_Common_SceneWidgetManager.LoadAssetGroup", GroupName)
    else
      if nil ~= self._LoadedAssetGroup[GroupName] then
        _SP.Logger.LogFormat("s_CSM_SWM_SceneWidgetLoader:LoadAssetGroupAsync AssetGroup:%q already loaded, skipping", GroupName)
        table.insert(Result, GroupName)
      end
      local LoadHandleList = {}
      for _, AssetPath in pairs(AssetGroup) do
        local Handle = _SP.LoadManager:AsyncLoadAsset(AssetPath, self, self.OnAssetLoadFinished, {AssetPath, GroupName}, "SceneWidgetLoader")
        _SP.Logger.LogFormat("s_CSM_SWM_SceneWidgetLoader:LoadAssetGroupAsync Begin loading AssetPath:%q, Handle:%d ...", AssetPath, Handle)
        table.insert(LoadHandleList, Handle)
      end
      if nil ~= next(LoadHandleList) then
        _SP.Logger.LogFormat("s_CSM_SWM_SceneWidgetLoader:LoadAssetGroupAsync AssetGroup:%q Loading %d assets", GroupName, #LoadHandleList)
        self._LoadedAssetGroup[GroupName] = LoadHandleList
        table.insert(Result, GroupName)
      end
    end
  end
  return Result
end

function s_CSM_SWM_SceneWidgetLoader:ReleaseAssetGroup(AssetGroupNames)
  if nil == AssetGroupNames then
    _SP.Logger.Log("s_CSM_SWM_SceneWidgetLoader:ReleaseAssetByHandle AssetGroupIDs is nil")
    return
  end
  for _, GroupName in pairs(AssetGroupNames) do
    local AssetHandleToRelease = self._LoadedAssetGroup[GroupName]
    if nil == AssetHandleToRelease then
      _SP.Logger.LogFormat("s_CSM_SWM_SceneWidgetLoader:ReleaseAssetByHandle _LoadedAssetGroup:%q not found", GroupName)
      return
    end
    _SP.Logger.LogFormat("s_CSM_SWM_SceneWidgetLoader:ReleaseAssetByHandle GroupName:%q, Releasing %d assets", GroupName, #AssetHandleToRelease)
    for _, LoadHandle in pairs(AssetHandleToRelease) do
      _SP.Logger.LogFormat("s_CSM_SWM_SceneWidgetLoader:ReleaseAssetByHandle Released AssetHandle:%d", LoadHandle)
      _SP.LoadManager:ReleaseLoadHandle(LoadHandle)
    end
    self._LoadedAssetGroup[GroupName] = nil
  end
end

function s_CSM_SWM_SceneWidgetLoader:OnAssetLoadFinished(Handle, LoadAsset, AssetPath, GroupName, ErrorCode)
  _SP.Logger.LogFormat("s_CSM_SWM_SceneWidgetLoader:OnAssetLoadFinished Handle:%q, AssetPath:%q, GroupName:%q", Handle, AssetPath, GroupName)
  if nil ~= ErrorCode and ErrorCode ~= _SP.LoadManager.LoadError.Success then
    _SP.Logger.LogError("s_CSM_SWM_SceneWidgetLoader:OnAssetLoadFinished load failed, AssetPath=%s, GroupName=%s, ErrorCode=%s", tostring(AssetPath), tostring(GroupName), tostring(ErrorCode))
  elseif nil == LoadAsset then
    _SP.Logger.LogError("s_CSM_SWM_SceneWidgetLoader:OnAssetLoadFinished LoadAsset is nil, AssetPath=%s, GroupName=%s", tostring(AssetPath), tostring(GroupName))
  end
end

return s_CSM_SWM_SceneWidgetLoader
