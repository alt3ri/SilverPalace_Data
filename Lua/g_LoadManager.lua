local LoadManager = _SP.MakeClass("Global/GlobalSystem/GlobalSystemBase")
LoadManager.DataManagerConfig = require("Global/GlobalSystem/LoadManager/LoadManagerConfig")
LoadManager.LoadError = {
  Success = 0,
  InvalidPath = 1,
  FileNotFound = 2,
  FileOpenFailed = 3,
  FileReadFailed = 4,
  LoadCancelled = 5,
  SystemUnavailable = 6,
  StreamableHandleInvalid = 7,
  AssetLoadFailed = 8,
  InternalError = 9
}

function LoadManager:OnInitialize()
  _SP.LoadManager = self
  self.LuaLoadHandleDelegateIDTable = {}
  self.LoadTimeLimit = 5
  self.LoadLevelTimeLimit = 100
  if _SP.IsEditor then
    self.LoadTimeLimit = tonumber(_SP.CPPUtil.GetIniInfo("JustEditor.ini", "LoadTime", "LoadTimeLimit"))
    self.LoadLevelTimeLimit = tonumber(_SP.CPPUtil.GetIniInfo("JustEditor.ini", "LoadTime", "LoadLevelTimeLimit"))
    self.LoadTransmitTimeLimit = tonumber(_SP.CPPUtil.GetIniInfo("JustEditor.ini", "LoadTime", "LoadTransmitTimeLimit"))
  end
  self.CustomTimeLimit = -1
  _SP.LoadManager:SetAsyncLoadType(_SP.LoadManager.DataManagerConfig.TimingType.Normal)
end

function LoadManager:OnUnInitialize()
end

function LoadManager:AsyncLoadAsset(Path, LuaObject, Callback, Args, Tag)
  if nil == Path or "" == Path then
    return -1
  end
  if type(LuaObject) ~= "table" then
    _SP.Logger.LogError("LoadManager:AsyncLoadAsset LuaObject is invalid")
    return -1
  end
  if type(Callback) ~= "function" then
    _SP.Logger.LogError("LoadManager:AsyncLoadAsset callback is invalid")
    return -1
  end
  if nil ~= Args and type(Args) ~= "table" then
    _SP.Logger.LogError("LoadManager:AsyncLoadAsset Args is invalid")
    return -1
  end
  local DelegateID, Handle = UE.USPLoadManagerSystem.AsyncLoadAsset_CPP(Path, Tag)
  if 0 == Handle then
    _SP.Logger.LogWarn("LoadManager:AsyncLoadAsset AsyncLoadAsset failed")
    return 0
  end
  local CallInfo = ""
  local Event = {
    Callback = Callback,
    LuaObject = LuaObject,
    Args = Args or {},
    DelegateId = DelegateID,
    Path = Path
  }
  _SP.DelegateEntry.EventIDTable[DelegateID] = Event
  self.LuaLoadHandleDelegateIDTable[Handle] = DelegateID
  return Handle
end

function LoadManager:AsyncLoadAssetWithMaxPriority(Path, LuaObject, Callback, Args, Tag)
  if nil == Path or "" == Path then
    return -1
  end
  if type(LuaObject) ~= "table" then
    _SP.Logger.LogError("LoadManager:AsyncLoadAssetWithMaxPriority LuaObject is invalid")
    return -1
  end
  if type(Callback) ~= "function" then
    _SP.Logger.LogError("LoadManager:AsyncLoadAssetWithMaxPriority callback is invalid")
    return -1
  end
  if nil ~= Args and type(Args) ~= "table" then
    _SP.Logger.LogError("LoadManager:AsyncLoadAssetWithMaxPriority Args is invalid")
    return -1
  end
  local DelegateID, Handle = UE.USPLoadManagerSystem.AsyncLoadAssetWithPriority_CPP(Path, Tag, 100)
  if 0 == Handle then
    _SP.Logger.LogWarn("LoadManager:AsyncLoadAssetWithMaxPriority AsyncLoadAsset failed")
    return 0
  end
  local CallInfo = ""
  local Event = {
    Callback = Callback,
    LuaObject = LuaObject,
    Args = Args or {},
    DelegateId = DelegateID,
    Path = Path
  }
  _SP.DelegateEntry.EventIDTable[DelegateID] = Event
  self.LuaLoadHandleDelegateIDTable[Handle] = DelegateID
  return Handle
end

function LoadManager:AsyncLoadAssetsWithMaxPriority(Paths, LuaObject, Callback, Args, Tag)
  if type(Paths) ~= "table" then
    _SP.Logger.LogError("LoadManager:AsyncLoadAssetsWithMaxPriority Paths is invaild")
    return -1
  end
  if type(LuaObject) ~= "table" then
    _SP.Logger.LogError("LoadManager:AsyncLoadAssetsWithMaxPriority LuaObject is invalid")
    return -1
  end
  if type(Callback) ~= "function" then
    _SP.Logger.LogError("LoadManager:AsyncLoadAssetsWithMaxPriority callback is invalid")
    return -1
  end
  if nil ~= Args and type(Args) ~= "table" then
    _SP.Logger.LogError("LoadManager:AsyncLoadAssetsWithMaxPriority Args is invalid")
    return -1
  end
  local ueTArray = UE.TArray("")
  for _, path in ipairs(Paths) do
    if nil ~= path and "" ~= path then
      ueTArray:Add(path)
    end
  end
  if 0 == ueTArray:Length() then
    return -1
  end
  local DelegateID, Handle = UE.USPLoadManagerSystem.AsyncLoadAssetsWithPriority_CPP(ueTArray, Tag, 100)
  if 0 == Handle then
    _SP.Logger.LogWarn("LoadManager:AsyncLoadAssetsWithMaxPriority AsyncLoadAssets failed")
    return 0
  end
  local CallInfo = ""
  local Event = {
    Callback = Callback,
    LuaObject = LuaObject,
    Args = Args or {},
    DelegateId = DelegateID
  }
  _SP.DelegateEntry.EventIDTable[DelegateID] = Event
  self.LuaLoadHandleDelegateIDTable[Handle] = DelegateID
  return Handle
end

function LoadManager:AsyncLoadAssetHighestPriority(Path, LuaObject, Callback, Args, Tag)
  if nil == Path then
    _SP.Logger.LogError("LoadManager:AsyncLoadAssetHighestPriority Path is nil")
    return -1
  end
  if type(LuaObject) ~= "table" then
    _SP.Logger.LogError("LoadManager:AsyncLoadAssetHighestPriority LuaObject is invalid")
    return -1
  end
  if type(Callback) ~= "function" then
    _SP.Logger.LogError("LoadManager:AsyncLoadAssetHighestPriority callback is invalid")
    return -1
  end
  if nil ~= Args and type(Args) ~= "table" then
    _SP.Logger.LogError("LoadManager:AsyncLoadAssetHighestPriority Args is invalid")
    return -1
  end
  local DelegateID, Handle = UE.USPLoadManagerSystem.AsyncLoadAssetHighestPriority_CPP(Path, Tag)
  if 0 == Handle then
    _SP.Logger.LogWarn("LoadManager:AsyncLoadAssetHighestPriority AsyncLoadAsset failed")
    return 0
  end
  local CallInfo = ""
  local Event = {
    Callback = Callback,
    LuaObject = LuaObject,
    Args = Args or {},
    DelegateId = DelegateID,
    Path = Path
  }
  _SP.DelegateEntry.EventIDTable[DelegateID] = Event
  self.LuaLoadHandleDelegateIDTable[Handle] = DelegateID
  return Handle
end

function LoadManager:AsyncLoadAssetsHighestPriority(Paths, LuaObject, Callback, Args, Tag)
  if type(Paths) ~= "table" then
    _SP.Logger.LogError("LoadManager:AsyncLoadAssetsHighestPriority Paths is invaild")
    return -1
  end
  if type(LuaObject) ~= "table" then
    _SP.Logger.LogError("LoadManager:AsyncLoadAssetsHighestPriority LuaObject is invalid")
    return -1
  end
  if type(Callback) ~= "function" then
    _SP.Logger.LogError("LoadManager:AsyncLoadAssetsHighestPriority callback is invalid")
    return -1
  end
  if nil ~= Args and type(Args) ~= "table" then
    _SP.Logger.LogError("LoadManager:AsyncLoadAssetsHighestPriority Args is invalid")
    return -1
  end
  local ueTArray = UE.TArray("")
  for _, path in ipairs(Paths) do
    ueTArray:Add(path)
  end
  local DelegateID, Handle = UE.USPLoadManagerSystem.AsyncLoadAssetsHighestPriority_CPP(ueTArray, Tag)
  if 0 == Handle then
    _SP.Logger.LogWarn("LoadManager:AsyncLoadAssetsHighestPriority AsyncLoadAssets failed")
    return 0
  end
  local CallInfo = ""
  local Event = {
    Callback = Callback,
    LuaObject = LuaObject,
    Args = Args or {},
    DelegateId = DelegateID
  }
  _SP.DelegateEntry.EventIDTable[DelegateID] = Event
  self.LuaLoadHandleDelegateIDTable[Handle] = DelegateID
  return Handle
end

function LoadManager:AsyncLoadAssets(Paths, LuaObject, Callback, Args, Tag)
  if type(Paths) ~= "table" then
    _SP.Logger.LogError("LoadManager:AsyncLoadAssets Paths is invaild")
    return -1
  end
  if type(LuaObject) ~= "table" then
    _SP.Logger.LogError("LoadManager:AsyncLoadAssets LuaObject is invalid")
    return -1
  end
  if type(Callback) ~= "function" then
    _SP.Logger.LogError("LoadManager:AsyncLoadAssets callback is invalid")
    return -1
  end
  if nil ~= Args and type(Args) ~= "table" then
    _SP.Logger.LogError("LoadManager:AsyncLoadAssets Args is invalid")
    return -1
  end
  local ueTArray = UE.TArray("")
  for _, path in ipairs(Paths) do
    if nil ~= path and "" ~= path then
      ueTArray:Add(path)
    end
  end
  if 0 == ueTArray:Length() then
    return -1
  end
  local DelegateID, Handle = UE.USPLoadManagerSystem.AsyncLoadAssets_CPP(ueTArray, Tag)
  if 0 == Handle then
    _SP.Logger.LogWarn("LoadManager:AsyncLoadAssets AsyncLoadAssets failed")
    return 0
  end
  local CallInfo = ""
  local Event = {
    Callback = Callback,
    LuaObject = LuaObject,
    Args = Args or {},
    DelegateId = DelegateID
  }
  _SP.DelegateEntry.EventIDTable[DelegateID] = Event
  self.LuaLoadHandleDelegateIDTable[Handle] = DelegateID
  return Handle
end

function LoadManager:AsyncLoadFile(Path, LuaObject, Callback, Args, Tag, DirectoryType)
  if nil == Path then
    _SP.Logger.LogError("LoadManager:AsyncLoadFile Path is nil")
    return -1
  end
  if type(LuaObject) ~= "table" then
    _SP.Logger.LogError("LoadManager:AsyncLoadFile LuaObject is invalid")
    return -1
  end
  if type(Callback) ~= "function" then
    _SP.Logger.LogError("LoadManager:AsyncLoadFile callback is invalid")
    return -1
  end
  if nil ~= Args and type(Args) ~= "table" then
    _SP.Logger.LogError("LoadManager:AsyncLoadFile Args is invalid")
    return -1
  end
  if nil == DirectoryType then
    _SP.Logger.LogError("LoadManager:AsyncLoadFile DirectoryType is nil")
    return -1
  end
  local DelegateID, Handle = UE.USPLoadManagerSystem.AsyncLoadFile_CPP(Path, Tag, DirectoryType)
  if 0 == Handle then
    _SP.Logger.LogWarn("LoadManager:AsyncLoadFile AsyncLoadFile failed")
    return 0
  end
  local CallInfo = ""
  local Event = {
    Callback = Callback,
    LuaObject = LuaObject,
    Args = Args or {},
    DelegateId = DelegateID
  }
  _SP.DelegateEntry.EventIDTable[DelegateID] = Event
  self.LuaLoadHandleDelegateIDTable[Handle] = DelegateID
  return Handle
end

function LoadManager:GetLoadedAsset(Handle)
  return UE.USPLoadManagerSystem.GetLoadedAsset_CPP(Handle)
end

function LoadManager:ResolveObject(Path)
  return UE.USPLoadManagerSystem.ResolveObject_CPP(Path)
end

function LoadManager:IsValid(Path)
  return UE.USPLoadManagerSystem.IsValid_CPP(Path)
end

function LoadManager:GetLoadedFile(Handle)
  return _SP.TypeConversion.toLuaTArray(UE.USPLoadManagerSystem.GetLoadedFileData_CPP(Handle))
end

function LoadManager:GetLoadedFileWithString(Handle)
  return UE.USPLoadManagerSystem.GetLoadedFileString_CPP(Handle)
end

function LoadManager:UnregisterLuaLoadHandleByDelegateID(DelegateID, Handle)
  local HandleTable = self.LuaLoadHandleDelegateIDTable
  if nil ~= Handle and nil ~= HandleTable and HandleTable[Handle] == DelegateID then
    HandleTable[Handle] = nil
  end
end

function LoadManager:ReleaseLoadHandle(Handle)
  local HandleTable = self.LuaLoadHandleDelegateIDTable
  local DelegateID = HandleTable and HandleTable[Handle]
  if nil ~= DelegateID then
    HandleTable[Handle] = nil
    local DelegateEntry = _SP.DelegateEntry
    if nil ~= DelegateEntry and nil ~= DelegateEntry.EventIDTable then
      DelegateEntry.EventIDTable[DelegateID] = nil
    end
  end
  UE.USPLoadManagerSystem.ReleaseLoadHandle_CPP(Handle)
end

function LoadManager:SyncLoadAsset(Path, Tag)
  if nil == Path then
    _SP.Logger.LogError("LoadManager:LoadAsset Path is nil")
    return -1, nil
  end
  return UE.USPLoadManagerSystem.SyncLoadAsset_CPP(Path, Tag)
end

function LoadManager:SyncLoadFile(Path, Tag, DirectoryType)
  if nil == Path then
    _SP.Logger.LogError("LoadManager:LoadFile Path is nil")
    return -1
  end
  if nil == DirectoryType then
    _SP.Logger.LogError("LoadManager:SyncLoadFile DirectoryType is nil")
    return -1
  end
  return UE.USPLoadManagerSystem.SyncLoadFile_CPP(Path, Tag, DirectoryType)
end

function LoadManager:LoadFile(Path, LogError, Tag, DirectoryType)
  if nil == DirectoryType then
    _SP.Logger.LogError("LoadManager:LoadFile DirectoryType is nil")
    return ""
  end
  return UE.USPLoadManagerSystem.LoadFile_CPP(Path, LogError, Tag, DirectoryType)
end

function LoadManager:LoadFileBinary(Path, Tag, DirectoryType)
  if nil == DirectoryType then
    _SP.Logger.LogError("LoadManager:LoadFileBinary DirectoryType is nil")
    return ""
  end
  return UE.USPLoadManagerSystem.LoadFileBinary_CPP(Path, Tag, DirectoryType)
end

function LoadManager:LoadFileToString(Path, Tag, DirectoryType)
  if nil == DirectoryType then
    _SP.Logger.LogError("LoadManager:LoadFileToString DirectoryType is nil")
    return ""
  end
  return UE.USPLoadManagerSystem.LoadFileToString_CPP(Path, Tag, DirectoryType)
end

LoadManager.EncodingOptions = {
  AutoDetect = 0,
  ForceAnsi = 1,
  ForceUnicode = 2,
  ForceUTF8 = 3,
  ForceUTF8WithoutBOM = 4
}

function LoadManager:SaveStringToFile(Path, Data, DirectoryType, Encoding)
  if nil == DirectoryType then
    _SP.Logger.LogError("LoadManager:SaveStringToFile DirectoryType is nil")
    return false
  end
  return UE.USPLoadManagerSystem.SaveStringToFile_CPP(Path, Data, DirectoryType, Encoding or self.EncodingOptions.AutoDetect)
end

function LoadManager:DeleteFile(Path, DirectoryType)
  if nil == DirectoryType then
    _SP.Logger.LogError("LoadManager:DeleteFile DirectoryType is nil")
    return false
  end
  return UE.USPLoadManagerSystem.DeleteFile_CPP(Path, DirectoryType)
end

function LoadManager:DeleteDirectoryRecursively(Directory, DirectoryType)
  if nil == DirectoryType then
    _SP.Logger.LogError("LoadManager:DeleteDirectoryRecursively DirectoryType is nil")
    return false
  end
  return UE.USPLoadManagerSystem.DeleteDirectoryRecursively_CPP(Directory, DirectoryType)
end

function LoadManager:FindFiles(FilePath, Extension, DirectoryType)
  if nil == DirectoryType then
    _SP.Logger.LogError("LoadManager:FindFiles DirectoryType is nil")
    return ""
  end
  return UE.USPLoadManagerSystem.FindFiles_CPP(FilePath, Extension, DirectoryType)
end

function LoadManager:SetAsyncLoadingTimeLimit(LimitTime)
  if nil == LimitTime then
    return
  end
  UE.USPLoadManagerSystem.SetAsyncLoadingTimeLimit_CPP(tonumber(LimitTime))
end

function LoadManager:ResetAsyncLoadingTimeLimit()
  UE.USPLoadManagerSystem.ResetAsyncLoadingTimeLimit_CPP()
end

function LoadManager:SetCustomAsyncLoadingTimeLimit(LimitTime)
  if nil == LimitTime then
    return
  end
  self.CustomTimeLimit = tonumber(LimitTime[1])
  self:SetAsyncLoadingTimeLimit(self.CustomTimeLimit)
end

function LoadManager:SetAsyncLoadType(LoadingTiming)
  if nil == LoadingTiming then
    return
  elseif LoadingTiming == self.DataManagerConfig.TimingType.LoadLevel then
    self:SetAsyncLoadingTimeLimit(self.LoadLevelTimeLimit)
  elseif LoadingTiming == self.DataManagerConfig.TimingType.LoadTransmit then
    self:SetAsyncLoadingTimeLimit(self.LoadTransmitTimeLimit)
  elseif self.CustomTimeLimit > 0 then
    self:SetAsyncLoadingTimeLimit(self.CustomTimeLimit)
  else
    self:SetAsyncLoadingTimeLimit(self.LoadTimeLimit)
  end
end

return LoadManager
