local Support = require("Module/CommonSubModule/SubModule_QAGM/QAGMSupport")
local Json = require("Util/Json/dkjson")
local QAGMStableIdAllocator = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local STORAGE_PATH = "QAGM/StableIds.json"
local SCHEMA_VERSION = 1
local Copy = Support.CopyTable

local function Warn(message)
  if _SP.Logger ~= nil and type(_SP.Logger.LogWarn) == "function" then
    _SP.Logger.LogWarn("[QAGMStableIdAllocator] " .. tostring(message))
  end
end

local function NormalizeKey(ownerId, logicalKey)
  local owner = tostring(ownerId or "")
  local key = tostring(logicalKey or "")
  if "" == owner or "" == key then
    return nil
  end
  return owner .. "::" .. key
end

local function StopSaveTicker(self)
  local handle = self.SaveTick
  if nil == handle then
    return true
  end
  local ticker = _SP.LuaCoreTicker
  if nil == ticker or type(ticker.UnRegisterLuaCoreTick) ~= "function" then
    return false
  end
  local ok, result = pcall(function()
    local unregistered = ticker:UnRegisterLuaCoreTick(handle)
    return unregistered
  end)
  if ok and false ~= result then
    self.SaveTick = nil
  end
  return ok and false ~= result
end

function QAGMStableIdAllocator:OnInitialize()
  local saveTickerStopped = true
  if self.SaveTick ~= nil then
    saveTickerStopped = StopSaveTicker(self)
  end
  self.IsActive = true
  self.NextId = 1
  self.IdByKey = {}
  self.KeyById = {}
  self.Diagnostics = {}
  self.Dirty = false
  self.SaveTickCleanupPending = not saveTickerStopped
  self:Load()
end

function QAGMStableIdAllocator:OnUnInitialize()
  local saveTickerStopped = StopSaveTicker(self)
  local saved = true
  if self.Dirty then
    saved = self:Save()
  end
  self.IsActive = false
  self.SaveTickCleanupPending = not saveTickerStopped
  if saveTickerStopped and saved then
    self.IdByKey = nil
    self.KeyById = nil
    self.Diagnostics = nil
  end
  return saveTickerStopped
end

function QAGMStableIdAllocator:AddDiagnostic(message)
  if self.Diagnostics ~= nil then
    self.Diagnostics[#self.Diagnostics + 1] = tostring(message)
  end
  Warn(message)
end

function QAGMStableIdAllocator:Load()
  local loadManager = _SP.LoadManager
  local pathUtil = _SP.PathUtil
  if nil == loadManager or nil == pathUtil or nil == pathUtil.DirectoryType or type(loadManager.LoadFileToString) ~= "function" then
    return
  end
  local content = loadManager:LoadFileToString(STORAGE_PATH, "QAGMStableIds", pathUtil.DirectoryType.Saved)
  if nil == content or "" == content then
    return
  end
  local ok, raw = pcall(Json.decode, content)
  if not ok or type(raw) ~= "table" or tonumber(raw.schemaVersion) ~= SCHEMA_VERSION then
    self:AddDiagnostic("StableIds\230\150\135\228\187\182\230\151\160\230\149\136\230\136\150\231\137\136\230\156\172\230\156\170\231\159\165\239\188\140\229\183\178\228\189\191\231\148\168\229\189\147\229\137\141\228\188\154\232\175\157\229\136\134\233\133\141")
    return
  end
  local persistedNextId = tonumber(raw.nextId)
  if nil ~= persistedNextId and persistedNextId > 0 and 0 == persistedNextId % 1 then
    self.NextId = math.max(self.NextId, persistedNextId)
  end
  local ids = raw.ids
  if type(ids) ~= "table" then
    self:AddDiagnostic("StableIds.ids\228\184\141\230\152\175\229\175\185\232\177\161\239\188\140\229\183\178\228\189\191\231\148\168\229\189\147\229\137\141\228\188\154\232\175\157\229\136\134\233\133\141")
    return
  end
  for key, id in pairs(ids) do
    local numericId = tonumber(id)
    if type(key) == "string" and nil ~= numericId and numericId > 0 and 0 == numericId % 1 and nil == self.KeyById[numericId] then
      self.IdByKey[key] = numericId
      self.KeyById[numericId] = key
      self.NextId = math.max(self.NextId, numericId + 1)
    else
      self:AddDiagnostic("StableIds\229\140\133\229\144\171\233\135\141\229\164\141\230\136\150\230\151\160\230\149\136ID: " .. tostring(key))
    end
  end
end

function QAGMStableIdAllocator:Save()
  local loadManager = _SP.LoadManager
  local pathUtil = _SP.PathUtil
  if nil == loadManager or nil == pathUtil or nil == pathUtil.DirectoryType or type(loadManager.SaveStringToFile) ~= "function" or "function" ~= type(Json.encode) then
    return false
  end
  local ok, content = pcall(Json.encode, {
    schemaVersion = SCHEMA_VERSION,
    nextId = self.NextId,
    ids = self.IdByKey or {}
  }, {indent = true})
  if not ok then
    self:AddDiagnostic("StableIds\231\188\150\231\160\129\229\164\177\232\180\165: " .. tostring(content))
    return false
  end
  local encoding = loadManager.EncodingOptions and loadManager.EncodingOptions.ForceUTF8WithoutBOM or nil
  local saved = loadManager:SaveStringToFile(STORAGE_PATH, content, pathUtil.DirectoryType.Saved, encoding)
  if true ~= saved then
    self:AddDiagnostic("StableIds\229\134\153\229\133\165\229\164\177\232\180\165")
    return false
  end
  self.Dirty = false
  return true
end

function QAGMStableIdAllocator:ScheduleSave()
  if self.SaveTick ~= nil then
    if not self.SaveTickCleanupPending then
      return true
    end
    if not StopSaveTicker(self) then
      return false
    end
    self.SaveTickCleanupPending = false
  end
  local ticker = _SP.LuaCoreTicker
  if nil == ticker or type(ticker.RegisterLuaCoreTick) ~= "function" then
    return self:Save()
  end
  local handle
  handle = ticker:RegisterLuaCoreTick(self, function(owner)
    if owner.SaveTick ~= handle or not StopSaveTicker(owner) then
      return
    end
    if owner.IsActive and owner.Dirty then
      owner:Save()
    end
  end)
  self.SaveTick = handle
  if nil == handle then
    return self:Save()
  end
  return true
end

function QAGMStableIdAllocator:Allocate(ownerId, logicalKey)
  if not self.IsActive then
    return nil, "AllocatorInactive"
  end
  local key = NormalizeKey(ownerId, logicalKey)
  if nil == key then
    return nil, "InvalidLogicalKey"
  end
  local existing = self.IdByKey[key]
  if nil ~= existing then
    return existing, nil
  end
  local id = self.NextId
  self.NextId = id + 1
  self.IdByKey[key] = id
  self.KeyById[id] = key
  self.Dirty = true
  self:ScheduleSave()
  return id, nil
end

function QAGMStableIdAllocator:Get(ownerId, logicalKey)
  local key = NormalizeKey(ownerId, logicalKey)
  return nil ~= key and self.IdByKey[key] or nil
end

function QAGMStableIdAllocator:GetDiagnostics()
  return Copy(self.Diagnostics or {})
end

function QAGMStableIdAllocator:Snapshot()
  return {
    schemaVersion = SCHEMA_VERSION,
    nextId = self.NextId,
    ids = Copy(self.IdByKey or {})
  }
end

return QAGMStableIdAllocator
