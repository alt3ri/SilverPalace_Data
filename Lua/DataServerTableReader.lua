local DataServerTableReader = {}
DataServerTableReader.__index = DataServerTableReader
local ReadOnlyProxies = setmetatable({}, {__mode = "k"})
local ReadOnlyOperations = {
  "__add",
  "__sub",
  "__mul",
  "__div",
  "__idiv",
  "__mod",
  "__pow",
  "__unm",
  "__eq",
  "__lt",
  "__le",
  "__concat",
  "__tostring"
}

local function UnwrapReadOnly(value)
  return ReadOnlyProxies[value] or value
end

local function MakeReadOnly(source, cache)
  if type(source) ~= "table" or ReadOnlyProxies[source] then
    return source
  end
  cache = cache or {}
  if nil ~= cache[source] then
    return cache[source]
  end
  local proxy = {}
  ReadOnlyProxies[proxy] = source
  cache[source] = proxy
  local meta = {}
  local source_meta = getmetatable(source)
  if type(source_meta) == "table" then
    for _, name in ipairs(ReadOnlyOperations) do
      local operation = source_meta[name]
      if type(operation) == "function" then
        meta[name] = function(left, right)
          local result = operation(UnwrapReadOnly(left), UnwrapReadOnly(right))
          return cache[result] or result
        end
      end
    end
  end
  
  function meta.__index(_, key)
    return MakeReadOnly(source[key], cache)
  end
  
  function meta.__newindex()
    _SP.Logger.LogWarn("Invalid operation! Can't set value to Server table!")
  end
  
  function meta.__pairs()
    local key
    return function()
      local value
      key, value = next(source, key)
      if nil ~= key then
        return key, MakeReadOnly(value, cache)
      end
    end
  end
  
  function meta.__ipairs()
    local index = 0
    return function()
      index = index + 1
      local value = source[index]
      if nil ~= value then
        return index, MakeReadOnly(value, cache)
      end
    end
  end
  
  function meta.__len()
    return #source
  end
  
  meta.__metatable = false
  return setmetatable(proxy, meta)
end

function DataServerTableReader.New(manager)
  return setmetatable({
    Tables = {},
    Disposed = false,
    PublicMessage = manager.public_message,
    ConvertRows = manager.BiToTable,
    IsConstTable = manager.IsConstTable,
    ConvertContext = {MakeDeepConst = MakeReadOnly}
  }, DataServerTableReader)
end

local function CheckTableType(TableType)
  if type(TableType) ~= "string" or not TableType:match("^[%w_]+$") then
    return nil, "invalid table name"
  end
  return string.lower(TableType)
end

function DataServerTableReader:CheckReadable()
  if self.Disposed then
    return false, "reader is disposed"
  end
  if not _SP.IsEditor then
    return false, "Server tables are only available in editor"
  end
  return true
end

function DataServerTableReader:DecodeFile(file_info, TableType)
  if type(file_info) ~= "string" or 0 == #file_info then
    error("data file is empty")
  end
  if type(_SP.pb.ensure_tableplan) ~= "function" or "function" ~= type(_SP.pb.decodebody_plan) then
    error("table plan decoding is unavailable")
  end
  local public_msg = _SP.pb.decode(self.PublicMessage, file_info)
  if type(public_msg) ~= "table" or "string" ~= type(public_msg.message) or "string" ~= type(public_msg.body) then
    error("invalid public message")
  end
  local plan, meta = _SP.pb.ensure_tableplan(public_msg.message)
  if nil == plan or type(meta) ~= "table" or "table" ~= type(meta.proto) or "string" ~= type(meta.decode_type) then
    error("failed to compile table plan")
  end
  local msg = _SP.pb.decodebody_plan(plan, public_msg.body)
  if type(msg) ~= "table" or nil ~= msg.items and "table" ~= type(msg.items) then
    error("invalid table body")
  end
  msg.items = msg.items or {}
  local items = {}
  for _, row in pairs(msg.items) do
    if type(row) ~= "table" then
      error("invalid table row")
    end
    if nil ~= next(row) then
      if type(row.ID) ~= "number" then
        error("table row has no numeric ID")
      end
      items[row.ID] = row
    end
  end
  msg.items = items
  local rows = self.ConvertRows(self.ConvertContext, {
    message = meta.decode_type,
    proto = meta.proto
  }, msg, public_msg.basetypes)
  if nil == rows then
    error("failed to convert table rows")
  end
  local const_table
  if self.IsConstTable(meta.proto, TableType) then
    local values = {}
    for id, _ in pairs(items) do
      local row = rows[id]
      if nil == row.Key then
        error("constant row has no Key")
      end
      values[row.Key] = row.Value
    end
    const_table = self.ConvertContext.MakeDeepConst(values)
  end
  return {Rows = rows, ConstTable = const_table}
end

local function LoadTableInternal(self, TableType)
  local readable, err = self:CheckReadable()
  if not readable then
    return nil, err
  end
  local table_name
  table_name, err = CheckTableType(TableType)
  if nil == table_name then
    return nil, err
  end
  local handle
  local ok, entry = pcall(function()
    local dbpath = UE.USPFunctionLibrary.CombinePath_CPP("TableData/Binary/Server", table_name .. ".data")
    local full_path = UE.USPFunctionLibrary.CombinePath_CPP(UE.UKismetSystemLibrary.GetProjectContentDirectory(), dbpath)
    if not UE.UBlueprintPathsLibrary.FileExists(full_path) then
      error("data file does not exist: " .. dbpath)
    end
    handle = _SP.LoadManager:SyncLoadFile(dbpath, "DataServerTableReader", _SP.PathUtil.DirectoryType.Content)
    if type(handle) ~= "number" or handle <= 0 then
      error("failed to load data file: " .. dbpath)
    end
    return self:DecodeFile(_SP.LoadManager:GetLoadedFileWithString(handle), table_name)
  end)
  if type(handle) == "number" and handle > 0 then
    local release_ok, release_err = pcall(_SP.LoadManager.ReleaseLoadHandle, _SP.LoadManager, handle)
    if not release_ok then
      _SP.Logger.LogError("DataServerTableReader:GetTablerelease failed, table=%s, error=%s", tostring(TableType), tostring(release_err))
      return nil, tostring(release_err)
    end
  end
  if not ok then
    _SP.Logger.LogWarn("DataServerTableReader:GetTablefailed, table=%s, error=%s", tostring(TableType), tostring(entry))
    return nil, tostring(entry)
  end
  self.Tables[table_name] = entry
  return entry.Rows
end

function DataServerTableReader:GetTable(TableType)
  local readable, err = self:CheckReadable()
  if not readable then
    return nil, err
  end
  local table_name
  table_name, err = CheckTableType(TableType)
  if nil == table_name then
    return nil, err
  end
  local entry = self.Tables[table_name]
  if nil ~= entry then
    return entry.Rows
  end
  return LoadTableInternal(self, TableType)
end

function DataServerTableReader:GetTableRowByID(TableType, ID)
  if type(ID) ~= "number" then
    return nil, "row ID must be a number"
  end
  local rows, err = self:GetTable(TableType)
  if nil == rows then
    return nil, err
  end
  return rows[ID]
end

function DataServerTableReader:GetConstTable(TableType)
  local rows, err = self:GetTable(TableType)
  if nil == rows then
    return nil, err
  end
  local entry = self.Tables[string.lower(TableType)]
  if nil == entry.ConstTable then
    return nil, "table is not a constant table"
  end
  return entry.ConstTable
end

function DataServerTableReader:GetConstValue(TableType, Key)
  if nil == Key then
    return nil, "constant key must not be nil"
  end
  local values, err = self:GetConstTable(TableType)
  if nil == values then
    return nil, err
  end
  return values[Key]
end

function DataServerTableReader:UnLoadTable(TableType)
  local table_name, err = CheckTableType(TableType)
  if nil == table_name then
    return false, err
  end
  self.Tables[table_name] = nil
  return true
end

function DataServerTableReader:Dispose()
  self.Tables = {}
  self.Disposed = true
  self.ConvertRows = nil
  self.IsConstTable = nil
  self.ConvertContext = nil
  self.PublicMessage = nil
end

return DataServerTableReader
