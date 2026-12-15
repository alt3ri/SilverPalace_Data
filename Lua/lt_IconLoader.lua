local lt_IconLoader = {}

function lt_IconLoader:OnConstruct(Tag)
  self.Tag = "lt_IconLoader_" .. tostring(Tag or "nil")
  self.LoadParamPool = _SP.UIManager.LoadParamPool
  self.DelegateTable = self.LoadParamPool:PopObject()
  self.HandleTable = self.LoadParamPool:PopObject()
  self.IsUnInitializing = false
  self.IsRecycled = false
end

function lt_IconLoader:OnRecycle()
  if self.IsRecycled then
    return
  end
  self.IsUnInitializing = true
  if self.HandleTable then
    local Handles = {}
    for Handle, _ in pairs(self.HandleTable) do
      Handles[#Handles + 1] = Handle
    end
    for _, Handle in ipairs(Handles) do
      self:ReleaseHandle(Handle)
    end
  end
  if self.DelegateTable then
    local DelegateInfos = {}
    for _, DelegateInfo in pairs(self.DelegateTable) do
      DelegateInfos[#DelegateInfos + 1] = DelegateInfo
    end
    for _, DelegateInfo in ipairs(DelegateInfos) do
      self:RecoverDelegateInfo(DelegateInfo)
    end
    if self.LoadParamPool then
      self.LoadParamPool:PushObject(self.DelegateTable)
    end
    self.DelegateTable = nil
  end
  if self.HandleTable then
    if self.LoadParamPool then
      self.LoadParamPool:PushObject(self.HandleTable)
    end
    self.HandleTable = nil
  end
  self.LoadParamPool = nil
  self.IsUnInitializing = false
  self.IsRecycled = true
end

function lt_IconLoader:UnInitializeIconLoader()
  if not self.LoadParamPool or self.IsRecycled or self.IsUnInitializing then
    return
  end
  self.IsUnInitializing = true
  local Handles = {}
  for Handle, _ in pairs(self.HandleTable or {}) do
    Handles[#Handles + 1] = Handle
  end
  for _, Handle in ipairs(Handles) do
    self:ReleaseHandle(Handle)
  end
  _SP.UIManager.IconLoaderPool:Recycle(self)
end

function lt_IconLoader:ReleaseHandle(Handle)
  if not (not self.IsRecycled and self.HandleTable) or self.HandleTable[Handle] == nil then
    return
  end
  local DelegateInfo = self.DelegateTable and self.DelegateTable[Handle]
  if self.DelegateTable then
    self.DelegateTable[Handle] = nil
  end
  self.HandleTable[Handle] = nil
  if DelegateInfo then
    self:RecoverDelegateInfo(DelegateInfo)
  end
  _SP.LoadManager:ReleaseLoadHandle(Handle)
end

function lt_IconLoader:PreLoadIcons(IconPathList)
  self:LoadIconList(IconPathList, nil, nil)
end

function lt_IconLoader:IsAllIconsLoadFinished()
  return self.DelegateTable == nil or nil == next(self.DelegateTable)
end

function lt_IconLoader:LoadIconList(IconPathList, LuaObject, Callback, ...)
  if self.IsRecycled or self.IsUnInitializing or not self.LoadParamPool then
    return nil
  end
  if not IconPathList or 0 == #IconPathList then
    if LuaObject and Callback then
      Callback(LuaObject, {}, ...)
    else
      _SP.Logger.LogWarn("lt_IconLoader:LoadIconList, IconPathList is nil or empty")
    end
    return nil
  end
  local DelegateParam = self.LoadParamPool:PopObject()
  local AsyncLoadHandle = _SP.LoadManager:AsyncLoadAssetsHighestPriority(IconPathList, self, self.OnLoadIconListFinish, DelegateParam, self.Tag)
  if nil == AsyncLoadHandle or AsyncLoadHandle <= 0 then
    _SP.Logger.LogWarn("lt_IconLoader:LoadIconList, AsyncLoadAssets error for IconPathList: %s", table.concat(IconPathList, ", "))
    self.LoadParamPool:PushObject(DelegateParam)
    return nil
  end
  self:CreateDelegateInfo(AsyncLoadHandle, DelegateParam, LuaObject, Callback, ...)
  return AsyncLoadHandle
end

function lt_IconLoader:LoadIcon(IconPath, LuaObject, Callback, ...)
  if self.IsRecycled or self.IsUnInitializing or not self.LoadParamPool then
    return nil
  end
  if nil == IconPath or "" == IconPath then
    _SP.Logger.LogWarn("lt_IconLoader:LoadIcon, IconPath is nil or empty")
    return nil
  end
  local TextureAsset = _SP.LoadManager:ResolveObject(IconPath)
  if TextureAsset then
    if LuaObject and Callback then
      Callback(LuaObject, TextureAsset, ...)
    end
    return nil
  end
  local DelegateParam = self.LoadParamPool:PopObject()
  local AsyncLoadHandle = _SP.LoadManager:AsyncLoadAssetHighestPriority(IconPath, self, self.OnLoadIconFinish, DelegateParam, self.Tag)
  if nil == AsyncLoadHandle or AsyncLoadHandle <= 0 then
    _SP.Logger.LogWarn("lt_IconLoader:LoadIcon, AsyncLoadAsset error for IconPath: %s", IconPath)
    self.LoadParamPool:PushObject(DelegateParam)
    return nil
  end
  self:CreateDelegateInfo(AsyncLoadHandle, DelegateParam, LuaObject, Callback, ...)
  return AsyncLoadHandle
end

function lt_IconLoader:SyncLoadIcon(IconPath, LuaObject, Callback, ...)
  if self.IsRecycled or self.IsUnInitializing or not self.LoadParamPool then
    return nil
  end
  if nil == IconPath or "" == IconPath then
    _SP.Logger.LogWarn("lt_IconLoader:SyncLoadIcon, IconPath is nil or empty")
    return nil
  end
  local TextureAsset = _SP.LoadManager:ResolveObject(IconPath)
  if TextureAsset then
    if LuaObject and Callback then
      Callback(LuaObject, TextureAsset, ...)
    end
    return nil
  end
  local AsyncLoadHandle, AssetObject = _SP.LoadManager:SyncLoadAsset(IconPath, self.Tag)
  if nil == AsyncLoadHandle or AsyncLoadHandle <= 0 then
    _SP.Logger.LogWarn("lt_IconLoader:LoadIcon, AsyncLoadAsset error for IconPath: %s", IconPath)
    return nil
  end
  self.HandleTable[AsyncLoadHandle] = true
  if LuaObject and Callback then
    Callback(LuaObject, AssetObject, ...)
  end
  return AsyncLoadHandle
end

function lt_IconLoader:CallbackBase(LuaObject, TextureAssetOrList, Callback, Args, ArgCount)
  if LuaObject and Callback then
    if Args then
      Callback(LuaObject, TextureAssetOrList, table.unpack(Args, 1, ArgCount or #Args))
    else
      Callback(LuaObject, TextureAssetOrList)
    end
  end
end

function lt_IconLoader:OnLoadIconFinish(Handle, Texture, ErrorCode)
  if self.IsRecycled or self.IsUnInitializing or not self.DelegateTable then
    return
  end
  local DelegateInfo = self.DelegateTable[Handle]
  if nil == DelegateInfo then
    return
  end
  self.DelegateTable[Handle] = nil
  if nil ~= ErrorCode and ErrorCode ~= _SP.LoadManager.LoadError.Success then
    _SP.Logger.LogError("lt_IconLoader:OnLoadIconFinish load failed, Handle=%s, ErrorCode=%s", tostring(Handle), tostring(ErrorCode))
  elseif nil == Texture then
    _SP.Logger.LogError("lt_IconLoader:OnLoadIconFinish Texture is nil, Handle=%s", tostring(Handle))
  end
  local LuaObject = DelegateInfo.LuaObject
  local Callback = DelegateInfo.Callback
  local ArgCount = DelegateInfo.ArgCount or 0
  local CallbackArgs = self:CopyCallbackArgs(DelegateInfo.Args, ArgCount)
  self:RecoverDelegateInfo(DelegateInfo)
  self:CallbackBase(LuaObject, Texture, Callback, CallbackArgs, ArgCount)
end

function lt_IconLoader:OnLoadIconListFinish(Handle, LoadedTextures, ErrorCode)
  if self.IsRecycled or self.IsUnInitializing or not self.DelegateTable then
    return
  end
  local DelegateInfo = self.DelegateTable[Handle]
  if nil == DelegateInfo then
    return
  end
  self.DelegateTable[Handle] = nil
  if nil ~= ErrorCode and ErrorCode ~= _SP.LoadManager.LoadError.Success then
    _SP.Logger.LogError("lt_IconLoader:OnLoadIconListFinish load failed, Handle=%s, ErrorCode=%s", tostring(Handle), tostring(ErrorCode))
  elseif nil == LoadedTextures or #LoadedTextures <= 0 then
    _SP.Logger.LogError("lt_IconLoader:OnLoadIconListFinish LoadedTextures is empty, Handle=%s", tostring(Handle))
  end
  local LuaObject = DelegateInfo.LuaObject
  local Callback = DelegateInfo.Callback
  local ArgCount = DelegateInfo.ArgCount or 0
  local CallbackArgs = self:CopyCallbackArgs(DelegateInfo.Args, ArgCount)
  self:RecoverDelegateInfo(DelegateInfo)
  self:CallbackBase(LuaObject, LoadedTextures, Callback, CallbackArgs, ArgCount)
end

function lt_IconLoader:CopyCallbackArgs(Args, ArgCount)
  if not Args or ArgCount <= 0 then
    return nil
  end
  local CallbackArgs = {}
  for i = 1, ArgCount do
    CallbackArgs[i] = Args[i]
  end
  return CallbackArgs
end

function lt_IconLoader:CreateDelegateInfo(AsyncLoadHandle, DelegateParam, LuaObject, Callback, ...)
  local Info = self.LoadParamPool:PopObject()
  Info.LuaObject = LuaObject
  Info.Callback = Callback
  Info.ArgCount = select("#", ...)
  Info.Args = self.LoadParamPool:PopObject()
  for i = 1, Info.ArgCount do
    Info.Args[i] = select(i, ...)
  end
  Info.DelegateParam = DelegateParam
  self.DelegateTable[AsyncLoadHandle] = Info
  self.HandleTable[AsyncLoadHandle] = true
end

function lt_IconLoader:RecoverDelegateInfo(DelegateInfo)
  if not DelegateInfo then
    return
  end
  local Args = DelegateInfo.Args
  local DelegateParam = DelegateInfo.DelegateParam
  DelegateInfo.LuaObject = nil
  DelegateInfo.Callback = nil
  DelegateInfo.IconPath = nil
  DelegateInfo.Args = nil
  DelegateInfo.ArgCount = nil
  DelegateInfo.DelegateParam = nil
  if Args and self.LoadParamPool then
    self.LoadParamPool:PushObject(Args)
  end
  if DelegateParam and self.LoadParamPool then
    self.LoadParamPool:PushObject(DelegateParam)
  end
  if self.LoadParamPool then
    self.LoadParamPool:PushObject(DelegateInfo)
  end
end

return lt_IconLoader
