local DataManager = _SP.MakeClass("Global/GlobalSystem/GlobalSystemBase")
DataManager.DataManagerConfig = require("Global/GlobalSystem/DataManager/DataManagerConfig")
DataManager.DataEnumTypeConfig = require("Global/GlobalSystem/DataManager/DataEnumTypeConfig")
DataManager.DataTableFallback = require("Global/GlobalSystem/DataManager/DataTableFallback")
local json = require("Util/Json/dkjson")

function DataManager:OnInitialize()
  self.profileName = "g_DataManager"
  self.DataTableMap = {}
  self.ConstDataTableMap = {}
  self.LoadDic = {}
  self.DataFilesVersion = {}
  self.TableMessage = {}
  self.NeedReleaseHandle = {}
  self.LoadedPBArr = {}
  self.LoadedPBindex = 1
  self.AsyncLoadTable = {}
  self.CurMainModuleType = nil
  self.InitPatchVersionFinished = false
  self.PatchDataLoadId = {}
  self.DataTableFallback:Reset(self)
  self.TableGroup = {
    Client = "Client",
    Editor = "Editor",
    Server = "Server"
  }
  self.FastCoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick_FastTick(self, self.OnFastCoreTick)
  self.OnInitPatchFinished = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.DelegateHandle_VersionUpdateFinished = _SP.VersionUpdateManager:RegisterOnVersionUpdateFinished(self, self.OnVersionUpdateFinished)
  self.DelegateHandle_AllPakMounted = _SP.VersionUpdateManager:RegisterOnAllPakMounted(self, self.OnAllPakMounted)
  self.DBConfig = {
    TableType = {}
  }
  local dbconfig_mt = {
    __index = function(t, k)
      return k
    end
  }
  setmetatable(self.DBConfig.TableType, dbconfig_mt)
  self:InitProtoc()
end

function DataManager:OnPostInitialize()
end

function DataManager:OnUnInitialize()
  if self.ServerTableReader ~= nil then
    self.ServerTableReader:Dispose()
    self.ServerTableReader = nil
  end
  for _, v in pairs(self.AsyncLoadTable) do
    v:RemoveAll()
  end
  self.AsyncLoadTable = {}
  if nil ~= self.OnInitPatchFinished then
    self.OnInitPatchFinished:RemoveAll()
    self.OnInitPatchFinished = nil
  end
  self.LoadDic = {}
  self.LoadedPBArr = {}
  self.DataTableFallback:Reset(self)
  self.InitPatchVersionFinished = false
  if nil ~= self.FastCoreTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick_FastTick(self.FastCoreTickHandle)
    self.FastCoreTickHandle = nil
  end
  if self.DelegateHandle_VersionUpdateFinished then
    _SP.VersionUpdateManager:UnregisterOnVersionUpdateFinished(self.DelegateHandle_VersionUpdateFinished)
    self.DelegateHandle_VersionUpdateFinished = nil
  end
  if self.DelegateHandle_AllPakMounted then
    if nil ~= _SP.VersionUpdateManager and nil ~= _SP.VersionUpdateManager.OnAllPakMounted then
      _SP.VersionUpdateManager:UnregisterOnAllPakMounted(self.DelegateHandle_AllPakMounted)
    end
    self.DelegateHandle_AllPakMounted = nil
  end
end

function DataManager:OnFastCoreTick(DeltaTime)
  if self.LoadedPBindex <= #self.LoadedPBArr then
    local endpos = math.min(self.LoadedPBindex + 1, #self.LoadedPBArr)
    for i = self.LoadedPBindex, endpos do
      self:HandleDBFile(self.LoadedPBArr[i])
      self.LoadedPBArr[i][2] = nil
    end
    self.LoadedPBindex = endpos + 1
  end
  if #self.NeedReleaseHandle > 0 then
    for key, value in pairs(self.NeedReleaseHandle) do
      _SP.LoadManager:ReleaseLoadHandle(value)
    end
    self.NeedReleaseHandle = {}
  end
end

function DataManager:OnVersionUpdateFinished()
  self.DataFilesVersion = {}
  local disableVersionUpdate = _SP.CPPUtil.GetIniInfo("DataManager.ini", "DataManager", "DisableVersionUpdate") == "True"
  if disableVersionUpdate then
    _SP.Logger.Log("DataManager:OnVersionUpdateFinished disableVersionUpdate")
    self:OnVersionLoadFinished()
  else
    _SP.Logger.Log("DataManager:OnVersionUpdateFinished InitPatchVersion")
    self.InitPatchVersionFinished = false
    self:InitPatchVersion()
  end
  _SP.MultiLanguageManager:OnVersionUpdateFinished()
end

function DataManager:OnVersionLoadFinished()
  self.InitPatchVersionFinished = true
  local loaded_tables = {}
  for k, _ in pairs(self.DataTableMap) do
    table.insert(loaded_tables, k)
  end
  for k, _ in pairs(self.ConstDataTableMap) do
    table.insert(loaded_tables, k)
  end
  for _, v in pairs(loaded_tables) do
    self:UnLoadTable(v)
    self:LoadTable(v)
  end
  for _, value in pairs(self.DataManagerConfig.StartUpTable) do
    self:LoadTable(self.DBConfig.TableType[value])
  end
  self.OnInitPatchFinished:Broadcast()
end

function DataManager:OnAllPakMounted()
  for _, value in pairs(self.DataManagerConfig.WorldPakTable) do
    self:LoadTable(self.DBConfig.TableType[value])
  end
end

function DataManager:InitDataFilesVersion(versions)
  if next(versions) == nil then
    self:OnVersionLoadFinished()
    return
  end
  for _, v in pairs(versions) do
    local file_path = UE.USPFunctionLibrary.CombinePath_CPP("TableData", "Binary", "Patch", v, "DataFilesVersion.json")
    local loadId = _SP.LoadManager:SyncLoadFile(file_path, "DataManager", _SP.PathUtil.DirectoryType.Content)
    self:InitDataFilesVersion_Internal(loadId)
  end
  self:OnVersionLoadFinished()
end

function DataManager:InitDataFilesVersion_Internal(loadid, data)
  local json_info = _SP.LoadManager:GetLoadedFileWithString(loadid)
  table.insert(self.NeedReleaseHandle, loadid)
  local json_data = json.decode(json_info)
  if nil ~= json_data then
    for version, items in pairs(json_data) do
      for _, item in ipairs(items) do
        for k, v in pairs(item) do
          if nil == self.DataFilesVersion[k] then
            self.DataFilesVersion[k] = {}
          end
          local version_info = {version, v}
          table.insert(self.DataFilesVersion[k], version_info)
        end
      end
    end
  end
end

function DataManager:InitPatchVersion()
  local content_dir = UE.UKismetSystemLibrary.GetProjectContentDirectory()
  local path = UE.USPFunctionLibrary.CombinePath_CPP(content_dir, "TableData/Binary/Patch")
  _SP.Logger.Log("DataManager:Search path: " .. path)
  local sub_dirs_str = UE.USPFunctionLibrary.GetSubdirectories_CPP(path, false)
  _SP.Logger.Log("DataManager:Sub dirs str: " .. sub_dirs_str)
  local split_arr = _SP.SPUtil.split(sub_dirs_str, ";")
  local sub_dirs = {}
  if nil ~= split_arr then
    for _, item in pairs(split_arr) do
      if #item > 0 then
        table.insert(sub_dirs, item)
        _SP.Logger.Log("DataManager:Sub dir: " .. item)
      end
    end
  end
  local patch_versions = {}
  for _, sub_dir in ipairs(sub_dirs) do
    if #sub_dir > 0 then
      local patch_version = self.GetLastFolderName(sub_dir)
      table.insert(patch_versions, patch_version)
    end
  end
  self:InitDataFilesVersion(patch_versions)
end

function DataManager:OnMainModuleSwitched()
  local pre_main_module = self.CurMainModuleType
  self.CurMainModuleType = _SP.ModuleManager.CurrentModuleType
  local pre_hash_table = {}
  if self.DataManagerConfig[pre_main_module] ~= nil then
    for _, v in pairs(self.DataManagerConfig[pre_main_module]) do
      pre_hash_table[v] = true
    end
  end
  local cur_hash_table = {}
  if self.DataManagerConfig[self.CurMainModuleType] ~= nil then
    for _, v in pairs(self.DataManagerConfig[self.CurMainModuleType]) do
      cur_hash_table[v] = true
    end
  end
  local load_tables = {}
  local unload_tables = {}
  if self.DataManagerConfig[pre_main_module] ~= nil then
    for _, v in pairs(self.DataManagerConfig[pre_main_module]) do
      if not cur_hash_table[v] then
        table.insert(unload_tables, v)
      end
    end
  end
  if self.DataManagerConfig[self.CurMainModuleType] ~= nil then
    for _, v in pairs(self.DataManagerConfig[self.CurMainModuleType]) do
      if not pre_hash_table[v] then
        table.insert(load_tables, v)
      end
    end
  end
  for _, v in pairs(unload_tables) do
    self:UnLoadTable(v)
  end
  for _, v in pairs(load_tables) do
    self:LoadTable(v)
  end
end

function DataManager.SortVersions(versions)
  local processed = {}
  for _, version_str in ipairs(versions) do
    local parts = {}
    for num in version_str:gmatch("%d+") do
      table.insert(parts, tonumber(num))
    end
    processed[#processed + 1] = {original = version_str, parts = parts}
  end
  table.sort(processed, function(a, b)
    for i = 1, 4 do
      if a.parts[i] < b.parts[i] then
        return true
      elseif a.parts[i] > b.parts[i] then
        return false
      end
    end
    return false
  end)
  local sorted = {}
  for _, item in ipairs(processed) do
    table.insert(sorted, item.original)
  end
  return sorted
end

function DataManager.GetLastFolderName(path)
  path = path:gsub("/+$", "")
  local last_slash_index = path:match(".*()/")
  if last_slash_index then
    return path:sub(last_slash_index + 1)
  else
    return path
  end
end

function DataManager:CreateReverseLookupTable(enumTable)
  local reverseTable = {}
  for key, value in pairs(enumTable) do
    reverseTable[value] = key
  end
  return reverseTable
end

function DataManager:CreateEnumNameList(enum_table, sorter)
  local list = {}
  for name, _ in pairs(enum_table) do
    list[#list + 1] = name
  end
  if nil ~= sorter then
    table.sort(list, sorter)
  end
  return list
end

function DataManager:CreateEnumValueList(enum_table, sorter)
  local list = {}
  for _, value in pairs(enum_table) do
    list[#list + 1] = value
  end
  if nil ~= sorter then
    table.sort(list, sorter)
  end
  return list
end

function DataManager:IsValidEnumValue(enum_table, enum_value)
  if type(enum_value) ~= "number" then
    return false
  end
  local real_enum_table
  if type(enum_table) == "string" then
    real_enum_table = self.DataEnumTypeConfig[enum_table]
    if nil == real_enum_table then
      _SP.Logger.LogWarn("DataManager:IsValidEnumValue: DataEnumTypeConfig[%q] is nil !", enum_table)
      return false
    end
  elseif type(enum_table) == "table" then
    real_enum_table = enum_table
  else
    return false
  end
  for _, value in pairs(real_enum_table) do
    if value == enum_value then
      return true
    end
  end
  return false
end

function DataManager:InitProtoc()
  self.protoc = _SP.protobuf.new()
  self.protoc.unknown_import = self.unknown_import
  self.protoc.unknown_type = self.unknown_type
  self.protoc.include_imports = true
  local public_message_str = [[
        message publicmessage {
            optional bytes message = 1;
            optional bytes body = 2;
            repeated bytes basetypes = 3;
        }
    ]]
  self.protoc:load(public_message_str)
  self.public_message = "publicmessage"
end

function DataManager:unknown_import(name)
  _SP.Logger.Log("DataManager:unknown_import error , name is " .. name)
  return false
end

function DataManager:unknown_type(name)
  _SP.Logger.Log("DataManager:unknown_type error , name is " .. name)
  return false
end

function DataManager:PopLoadingTableByLoadId(loadid)
  if nil == loadid then
    return nil
  end
  for table_type, pending_loadid in pairs(self.LoadDic) do
    if pending_loadid == loadid then
      self.LoadDic[table_type] = nil
      return table_type
    end
  end
  return nil
end

function DataManager:HandleDBFile(fileInfo)
  local table_type = self:PopLoadingTableByLoadId(fileInfo[1])
  if nil ~= table_type then
    table.insert(self.NeedReleaseHandle, fileInfo[1])
  end
  if nil == table_type then
    return
  end
  if nil == fileInfo[2] or 0 == #fileInfo[2] then
    _SP.Logger.LogWarn(string.lower(table_type) .. ".data file info is nil")
    self:OnTableLoaded(table_type, false)
    return
  end
  local decode_ok, msg, proto, decode_type, base_types = pcall(self.DecodeMessage, self, fileInfo[2])
  if not decode_ok then
    _SP.Logger.LogError("DataManager:HandleDBFile decode message failed, table_type=%s, loadid=%s, error=%s", tostring(table_type), tostring(fileInfo[1]), tostring(msg))
    self:OnTableLoaded(table_type, false)
    return
  end
  if nil == msg or nil == msg.items then
    _SP.Logger.LogError("DataManager:HandleDBFile decoded message is invalid, table_type=%s, loadid=%s", tostring(table_type), tostring(fileInfo[1]))
    self:OnTableLoaded(table_type, false)
    return
  end
  msg = self.DataTableFallback:OnMainReady(table_type, msg, proto, decode_type, base_types)
  if nil == msg then
    return
  end
  self:FinalizeAsyncTable(table_type, self.TableGroup.Client, msg, proto, decode_type, base_types)
end

function DataManager:FinalizeAsyncTable(TableType, TableGroup, msg, proto, decode_type, base_types)
  local async_load_success = self:MergeAndCacheTable(TableType, TableGroup, msg, proto, decode_type, base_types)
  if async_load_success then
    _SP.Logger.Log("Async loaded table: " .. TableType)
  else
    _SP.Logger.LogWarn("Async load table failed: " .. TableType)
  end
  self.TableMessage[TableType] = nil
  self:OnTableLoaded(TableType, true == async_load_success)
end

function DataManager:DBLoadDone(loadid, ErrorCode)
  if nil ~= ErrorCode and ErrorCode ~= _SP.LoadManager.LoadError.Success then
    local table_type = self:PopLoadingTableByLoadId(loadid)
    _SP.Logger.LogWarn("DataManager:DBLoadDone load failed, table=%s, loadid=%s, ErrorCode=%s", tostring(table_type), tostring(loadid), tostring(ErrorCode))
    if nil ~= table_type then
      table.insert(self.NeedReleaseHandle, loadid)
      self:OnTableLoaded(table_type, false)
    end
    return
  end
  local FileContent = _SP.LoadManager:GetLoadedFileWithString(loadid)
  if nil == FileContent then
    local table_type = self:PopLoadingTableByLoadId(loadid)
    _SP.Logger.LogError("DataManager:DBLoadDone file content is nil, table=%s, loadid=%s", tostring(table_type), tostring(loadid))
    if nil ~= table_type then
      table.insert(self.NeedReleaseHandle, loadid)
      self:OnTableLoaded(table_type, false)
    end
    return
  end
  self.LoadedPBArr[#self.LoadedPBArr + 1] = {loadid, FileContent}
end

function DataManager:CanLoadTable()
  return self.InitPatchVersionFinished == true
end

function DataManager:OnTableLoaded(TableName, succeed)
  self.DataTableFallback:Cancel(TableName)
  if self.AsyncLoadTable[TableName] ~= nil then
    local multi_delegate = self.AsyncLoadTable[TableName]
    self.AsyncLoadTable[TableName] = nil
    multi_delegate:Broadcast(TableName, succeed)
    multi_delegate:RemoveAll()
  end
end

function DataManager:BindCallBack(TableName, TableRef, Callback)
  if nil == TableName or nil == TableRef or nil == Callback then
    return -1
  end
  if nil == self.AsyncLoadTable[TableName] then
    self.AsyncLoadTable[TableName] = _SP.DeclarationUtil.LuaMultiCastDelegate()
  end
  return self.AsyncLoadTable[TableName]:Register(TableRef, Callback)
end

function DataManager:LoadTableInternal(Table, TableRef, Callback, TableGroup)
  if nil == Table then
    _SP.Logger.LogWarn("DataManager:LoadTable try async load a nil table")
    return -1
  end
  if nil ~= self.DataTableMap[Table] or self.ConstDataTableMap[Table] then
    self:BindCallBack(Table, TableRef, Callback)
    self:OnTableLoaded(Table, true)
    return -1
  end
  if nil ~= self.LoadDic[Table] then
    return self:BindCallBack(Table, TableRef, Callback)
  end
  if not self:CanLoadTable() then
    _SP.Logger.Log(string.format("DataManager: Can not load table %s before hot update finish", tostring(Table)))
  end
  if self.DataTableFallback:IsComposite(Table) then
    self:SyncLoadTable(Table, TableGroup)
    self:BindCallBack(Table, TableRef, Callback)
    self:OnTableLoaded(Table, nil ~= self.DataTableMap[Table] or nil ~= self.ConstDataTableMap[Table])
    return -1
  end
  local dbpath = self:GetDBPath(Table, TableGroup)
  if nil ~= dbpath then
    _SP.Logger.Log("DataManager:LoadTableInternal " .. dbpath)
    local id = _SP.LoadManager:AsyncLoadFile(dbpath, self, self.DBLoadDone, {}, "DataManager", _SP.PathUtil.DirectoryType.Content)
    if id > 0 then
      self.LoadDic[Table] = id
    else
      _SP.Logger.LogWarn("DataManager:LoadTable Table path: %s  LoadFailed id : %s", dbpath, tostring(id))
    end
  end
  if nil ~= self.LoadDic[Table] then
    self.DataTableFallback:Begin(Table, TableGroup)
  end
  local bindID = self:BindCallBack(Table, TableRef, Callback)
  if _SP.IsEditor and nil == self.LoadDic[Table] then
    local loaded_table = self:GetTableInternal(Table, self.TableGroup.Editor)
    self:OnTableLoaded(Table, nil ~= loaded_table)
    return -1
  end
  if nil == self.LoadDic[Table] then
    self:OnTableLoaded(Table, false)
    return -1
  end
  return bindID
end

function DataManager:SyncLoadTable(TableType, TableGroup)
  local msg, proto, decode_type, base_types
  if self.DataTableFallback:IsComposite(TableType) then
    msg, proto, decode_type, base_types = self.DataTableFallback:BuildComposite(TableType, TableGroup)
  else
    local dbpath = self:GetDBPath(TableType, TableGroup)
    if nil ~= dbpath then
      local fileInfo
      local handle = _SP.LoadManager:SyncLoadFile(dbpath, "DataManager", _SP.PathUtil.DirectoryType.Content)
      if handle > 0 then
        fileInfo = _SP.LoadManager:GetLoadedFileWithString(handle)
        table.insert(self.NeedReleaseHandle, handle)
      end
      if nil ~= fileInfo and 0 ~= #fileInfo then
        local msg_tem, proto_tem, type_tem, base_types_tem = self:DecodeMessage(fileInfo)
        if nil ~= msg_tem and nil ~= msg_tem.items then
          msg = msg_tem
          proto = proto_tem
          decode_type = type_tem
          base_types = base_types_tem
        end
      end
    end
    msg = self.DataTableFallback:ApplySync(TableType, TableGroup, msg)
  end
  local sync_load_success = self:MergeAndCacheTable(TableType, TableGroup, msg, proto, decode_type, base_types)
  if sync_load_success then
    _SP.Logger.Log("Sync loaded table: " .. TableType)
  else
    _SP.Logger.LogWarn("Sync load table failed: " .. TableType)
  end
end

function DataManager:MergeAndCacheTable(TableType, TableGroup, msg, proto, decode_type, base_types)
  local patch_proto, patch_decode_type, patch_base_types
  msg, patch_proto, patch_decode_type, patch_base_types = self:GetAllPatchTableMsg(TableType, TableGroup, msg)
  if nil == msg or nil == msg.items then
    _SP.Logger.Log("DataManager:MergeAndCacheTable " .. TableType .. " data is nil")
    return false
  end
  if patch_proto then
    proto = patch_proto
  end
  if patch_decode_type then
    decode_type = patch_decode_type
  end
  if patch_base_types then
    base_types = patch_base_types
  end
  local config = {message = decode_type, proto = proto}
  if TableGroup == self.TableGroup.Client and _SP.IsEditor then
    local editor_tab_msg = self:GetEditorTableMsg(TableType)
    msg = self.MergeMessageByID(msg, editor_tab_msg)
  end
  if self.IsConstTable(proto, TableType) then
    local const_table_res = self.GetConstTableResult(msg)
    self.ConstDataTableMap[TableType] = const_table_res
  else
    local result = self:BiToTable(config, msg, base_types)
    self.DataTableMap[TableType] = result
    self.DBConfig[TableType] = config
  end
  return true
end

function DataManager.GetConstTableResult(msg)
  if nil == msg or nil == msg.items then
    return nil
  end
  local result = {}
  for k, v in pairs(msg.items) do
    result[v.Key] = v.Value
  end
  
  function result.__newindex(_, k, v)
    error("error write to a read-only table with key = " .. tostring(k))
  end
  
  result.__metatable = "Locked"
  return result
end

local PackedStructArrays = setmetatable({}, {__mode = "k"})
local PackedStructTables = setmetatable({}, {__mode = "k"})

local function MaterializeStructArray(array)
  local packed = PackedStructArrays[array]
  if packed then
    local construct = _SP.BaseType[packed.TypeName].InitFromString
    local offset = 1
    for index = 1, packed.Count do
      local items = {
        packed.TypeName,
        string.unpack(packed.Format, packed.Bytes, offset)
      }
      offset = items[#items]
      items[#items] = nil
      rawset(array, index, construct(items))
    end
    PackedStructArrays[array] = nil
    setmetatable(array, nil)
  end
  return array
end

local StructArrayMeta = {
  __index = function(array, key)
    local index = type(key) == "number" and math.tointeger(key)
    if index and index >= 1 and index <= #array then
      return rawget(MaterializeStructArray(array), index)
    end
  end,
  __len = function(array)
    return PackedStructArrays[array].Count
  end,
  __pairs = function(array)
    return next, MaterializeStructArray(array), nil
  end,
  __newindex = function(array, key, value)
    rawset(MaterializeStructArray(array), key, value)
  end
}

local function PackStructArray(array)
  local first = array[1]
  local firstItems = first and first.items
  if not firstItems then
    return
  end
  local typeName = firstItems[1]
  local packing = _SP.BaseType.DataTableDoubleFormats[typeName]
  if not packing then
    return
  end
  local format, width = packing.Format, packing.Width
  local count, chunks, numbers = #array, {}, {}
  for index = 1, count do
    local items = array[index].items
    if not items or items[1] ~= typeName or #items ~= width + 1 then
      return
    end
    for i = 1, width do
      local number = tonumber(items[i + 1])
      if not number then
        return
      end
      numbers[i] = number
    end
    chunks[index] = string.pack(format, table.unpack(numbers, 1, width))
  end
  local packed = setmetatable({}, StructArrayMeta)
  PackedStructArrays[packed] = {
    TypeName = typeName,
    Format = format,
    Count = count,
    Bytes = table.concat(chunks)
  }
  return packed
end

function DataManager:BiToTable(DBConfig, msg, in_base_types)
  local TestInfo1 = {}
  if msg.items == nil then
    return nil
  end
  UE.FLuaCpuProfilerTrace.OutputBeginDynamicEvent("DataManager:BiToTable " .. DBConfig.message)
  local base_types = {}
  if nil ~= in_base_types then
    for _, v in pairs(in_base_types) do
      base_types[v] = true
    end
  end
  if nil == next(base_types) then
    TestInfo1 = msg.items
    TestInfo1 = self.MakeDeepConst(TestInfo1)
    UE.FLuaCpuProfilerTrace.OutputEndEvent()
    return TestInfo1
  end
  for k, v in pairs(DBConfig.proto) do
    local is_base_type = nil ~= base_types[k]
    for i, v1 in pairs(msg.items) do
      local item = v1[k]
      if nil ~= item then
        if is_base_type then
          local item_tem = PackStructArray(item)
          if item_tem then
            PackedStructTables[TestInfo1] = true
          else
            item_tem = item
            for key, value in pairs(item) do
              if "items" == key then
                item_tem = _SP.BaseType[value[1]].InitFromString(value)
              else
                for _, value1 in pairs(value) do
                  item_tem[key] = _SP.BaseType[value1[1]].InitFromString(value1)
                end
              end
            end
          end
          if nil == TestInfo1[msg.items[i].ID] then
            TestInfo1[msg.items[i].ID] = {}
          end
          TestInfo1[msg.items[i].ID][k] = item_tem
        else
          if nil == TestInfo1[msg.items[i].ID] then
            TestInfo1[msg.items[i].ID] = {}
          end
          TestInfo1[msg.items[i].ID][k] = item
        end
      end
    end
  end
  UE.FLuaCpuProfilerTrace.OutputEndEvent()
  TestInfo1 = self.MakeDeepConst(TestInfo1)
  return TestInfo1
end

local PUBLIC_METATABLE = {__metatable = false}

function PUBLIC_METATABLE.__const_cast(proxy)
  return rawget(proxy, "__protected")
end

function PUBLIC_METATABLE.__index(proxy, index)
  local ret = rawget(proxy, "__protected")[index]
  if type(ret) == "table" then
    return DataManager.MakeDeepConstInner(ret, rawget(proxy, "__cache"))
  end
  return ret
end

function PUBLIC_METATABLE.__newindex()
  _SP.Logger.LogWarn("Invalid operation! Can't set value to const table!")
end

function PUBLIC_METATABLE.__pairs(proxy)
  return pairs(rawget(proxy, "__protected"))
end

function PUBLIC_METATABLE.__ipairs(proxy)
  return ipairs(rawget(proxy, "__protected"))
end

function PUBLIC_METATABLE.__len(proxy)
  return #rawget(proxy, "__protected")
end

local SharedMetatables = setmetatable({}, {__mode = "k"})

function DataManager.MakeDeepConstInner(protected_tb, cache)
  local const_tb = cache[protected_tb]
  if const_tb then
    return const_tb
  end
  local orig_meta = getmetatable(protected_tb)
  local new_meta = PUBLIC_METATABLE
  if orig_meta then
    new_meta = SharedMetatables[orig_meta]
    if nil == new_meta then
      new_meta = {}
      for key, value in pairs(orig_meta) do
        if nil == PUBLIC_METATABLE[key] then
          new_meta[key] = value
        end
      end
      for key, value in pairs(PUBLIC_METATABLE) do
        new_meta[key] = value
      end
      SharedMetatables[orig_meta] = new_meta
    end
  end
  const_tb = setmetatable({__protected = protected_tb, __cache = cache}, new_meta)
  cache[protected_tb] = const_tb
  return const_tb
end

function DataManager.MakeDeepConst(protected_tb)
  return DataManager.MakeDeepConstInner(protected_tb, {})
end

function DataManager.IsConstTable(table_proto, table_type)
  table_type = string.lower(table_type)
  if string.sub(table_type, -#"config") == "config" or string.sub(table_type, -#"configtable") == "configtable" then
    local count = 0
    for _, _ in pairs(table_proto) do
      count = count + 1
    end
    if 3 == count then
      local proto_tmp = {
        ID = false,
        Key = false,
        Value = false
      }
      for k, v in pairs(table_proto) do
        if nil ~= proto_tmp[k] then
          proto_tmp[k] = true
        end
      end
      if proto_tmp.ID and proto_tmp.Key and proto_tmp.Value then
        return true
      end
    end
  end
  return false
end

function DataManager:DecodeMessage(fileInfo)
  if nil == fileInfo or 0 == #fileInfo then
    return
  end
  local public_decode_ok, msg_or_error = pcall(_SP.pb.decode, self.public_message, fileInfo)
  if not public_decode_ok then
    _SP.Logger.LogError("DataManager:DecodeMessage decode public message failed, error=%s", tostring(msg_or_error))
    return
  end
  local msg = msg_or_error
  if nil == msg or nil == msg.message or nil == msg.body then
    _SP.Logger.LogError("DataManager:DecodeMessage public message is invalid, hasMsg=%s, hasMessage=%s, hasBody=%s", tostring(nil ~= msg), tostring(nil ~= msg and nil ~= msg.message), tostring(nil ~= msg and nil ~= msg.body))
    return
  end
  local plan, meta
  local plan_ok = false
  local plan_or_error, meta_or_nil
  if not _SP.IsShipping or _SP.GEnv.Platform ~= "IOS" then
    plan_ok, plan_or_error, meta_or_nil = pcall(_SP.pb.ensure_tableplan, msg.message)
  end
  if plan_ok then
    plan = plan_or_error
    meta = meta_or_nil
  else
    _SP.Logger.LogWarn("DataManager:DecodeMessage ensure_tableplan failed, fallback to protoc load, error=%s", tostring(plan_or_error))
  end
  local use_plan_decode = nil ~= plan and nil ~= meta and nil ~= meta.decode_type
  local desc
  if not use_plan_decode then
    local load_ok, load_ret1, _, fallback_desc = pcall(self.protoc.load, self.protoc, msg.message)
    if not load_ok then
      _SP.Logger.LogError("DataManager:DecodeMessage protoc load failed, error=%s", tostring(load_ret1))
      return
    end
    desc = fallback_desc
  end
  if use_plan_decode then
    local proto_tem = meta.proto or {}
    local decode_type = meta.decode_type
    local body_ok, body_or_error = pcall(_SP.pb.decodebody_plan, plan, msg.body)
    if not body_ok then
      _SP.Logger.LogError("DataManager:DecodeMessage decodebody_plan failed, decode_type=%s, error=%s", tostring(decode_type), tostring(body_or_error))
      return
    end
    return body_or_error, proto_tem, decode_type, msg.basetypes
  end
  if nil == desc then
    return
  end
  if nil == desc.file or nil == desc.file[1] or nil == desc.file[1].message_type then
    _SP.Logger.LogError("DataManager:DecodeMessage fallback desc is invalid")
    return
  end
  local proto_tem = {}
  local decode_type
  for ind, t in pairs(desc.file[1].message_type) do
    local _, index = string.find(t.name, "_ARRAY")
    if index then
      decode_type = t.name
      _SP.Logger.LogWarn("DataManager:DecodeMessage old method decode_type is:" .. decode_type)
    elseif 3 ~= #desc.file[1].message_type or 1 ~= ind then
      for k, v in pairs(t.field) do
        proto_tem[v.name] = k
      end
    end
  end
  if nil == decode_type then
    _SP.Logger.Log("decode type is nil")
    return
  end
  local body_ok, body_or_error = pcall(_SP.pb.decodebody, decode_type, msg.body)
  if not body_ok then
    _SP.Logger.LogError("DataManager:DecodeMessage decodebody failed, decode_type=%s, error=%s", tostring(decode_type), tostring(body_or_error))
    return
  end
  return body_or_error, proto_tem, decode_type, msg.basetypes
end

function DataManager:GetTableMsgSync(TableType, TableGroup)
  local dbpath = self:GetDBPath(TableType, TableGroup)
  if nil == dbpath then
    return nil
  end
  local content_dir = UE.UKismetSystemLibrary.GetProjectContentDirectory()
  local full_path = UE.USPFunctionLibrary.CombinePath_CPP(content_dir, dbpath)
  if not UE.UBlueprintPathsLibrary.FileExists(full_path) then
    return nil
  end
  local file_info
  local handle = _SP.LoadManager:SyncLoadFile(dbpath, "DataManager", _SP.PathUtil.DirectoryType.Content)
  if handle > 0 then
    file_info = _SP.LoadManager:GetLoadedFileWithString(handle)
    table.insert(self.NeedReleaseHandle, handle)
  end
  if nil == file_info or 0 == #file_info then
    _SP.Logger.Log(dbpath .. " file is empty")
    return nil
  end
  local decode_ok, msg, proto, decode_type, base_types = pcall(self.DecodeMessage, self, file_info)
  if not decode_ok then
    _SP.Logger.LogError("DataManager:GetTableMsgSync decode failed, table=%s, error=%s", tostring(TableType), tostring(msg))
    return nil
  end
  return msg, proto, decode_type, base_types
end

function DataManager:GetEditorTableMsg(TableType)
  return self:GetTableMsgSync(TableType, self.TableGroup.Editor)
end

function DataManager.CoverMessageByID(source_msg, cover_msg)
  if nil == source_msg or nil == source_msg.items then
    return cover_msg
  end
  if nil == cover_msg or nil == cover_msg.items then
    return source_msg
  end
  local cover_table = {
    items = {}
  }
  for _, item in pairs(source_msg.items) do
    cover_table.items[item.ID] = item
  end
  for _, item in pairs(cover_msg.items) do
    cover_table.items[item.ID] = item
  end
  return cover_table
end

function DataManager.MergeMessageByID(source_msg, merge_msg)
  if nil == merge_msg or nil == merge_msg.items then
    return source_msg
  end
  if nil == source_msg or nil == source_msg.items then
    return merge_msg
  end
  local merged_table = {}
  for _, item in pairs(source_msg.items) do
    merged_table[item.ID] = item
  end
  for _, item in pairs(merge_msg.items) do
    if nil == merged_table[item.ID] then
      merged_table[item.ID] = item
    else
      for k, v in pairs(item) do
        merged_table[item.ID][k] = v
      end
    end
  end
  return {items = merged_table}
end

function DataManager:GetAllPatchTableMsg(TableType, TableGroup, msg)
  if self.DataFilesVersion[TableType] == nil then
    return msg, nil, nil
  end
  _SP.Logger.Log("DataManager:GetAllPatchTableMsg " .. TableType)
  local versions = {}
  for _, version_info in pairs(self.DataFilesVersion[TableType]) do
    table.insert(versions, version_info[1])
  end
  local sorted_versions = self.SortVersions(versions)
  local proto, decode_type, base_types
  for _, version in ipairs(sorted_versions) do
    for _, info in pairs(self.DataFilesVersion[TableType]) do
      if info[1] == version then
        local dbpath = self:GetDBPath(TableType, TableGroup, info[2], info[1])
        if nil ~= dbpath then
          local fileInfo
          local handle = _SP.LoadManager:SyncLoadFile(dbpath, "DataManager", _SP.PathUtil.DirectoryType.Content)
          if handle > 0 then
            _SP.Logger.Log("DataManager:GetAllPatchTableMsg loaded patch table: " .. dbpath)
            fileInfo = _SP.LoadManager:GetLoadedFileWithString(handle)
            table.insert(self.NeedReleaseHandle, handle)
          end
          if nil ~= fileInfo and 0 ~= #fileInfo then
            local msg_tem, proto_tem, decode_type_tem, base_types_tem = self:DecodeMessage(fileInfo)
            msg = self.CoverMessageByID(msg, msg_tem)
            if nil == proto then
              proto = proto_tem
              decode_type = decode_type_tem
              base_types = base_types_tem
            end
          end
        end
        break
      end
    end
  end
  return msg, proto, decode_type, base_types
end

function DataManager:GetDBPath(TableType, TableGroup, PatchFileName, Version)
  if nil ~= Version then
    return UE.USPFunctionLibrary.CombinePath_CPP("TableData/Binary/Patch", Version, PatchFileName)
  end
  local lower_table_type = string.lower(TableType)
  local is_debug = string.find(lower_table_type, "debug")
  if (_SP.IsEditor or _SP.IsStandaloneGame) and not is_debug and TableGroup ~= self.TableGroup.Editor then
    local content_dir = UE.UKismetSystemLibrary.GetProjectContentDirectory()
    local editor_dirs = {
      "System",
      "Task",
      "Scenario"
    }
    for _, dir in ipairs(editor_dirs) do
      local try_path = UE.USPFunctionLibrary.CombinePath_CPP("TableData/Binary", dir, lower_table_type .. ".data")
      local full_path = UE.USPFunctionLibrary.CombinePath_CPP(content_dir, try_path)
      if UE.UBlueprintPathsLibrary.FileExists(full_path) then
        _SP.Logger.Log("DataManager:GetDBPath editor redirect: " .. try_path)
        return try_path
      end
    end
  end
  local dbpath = UE.USPFunctionLibrary.CombinePath_CPP("TableData/Binary", TableGroup, lower_table_type .. ".data")
  if is_debug then
    dbpath = UE.USPFunctionLibrary.CombinePath_CPP("TableData/DebugData/Binary", TableGroup, lower_table_type .. ".data")
  end
  if TableGroup == self.TableGroup.Editor then
    local content_dir = UE.UKismetSystemLibrary.GetProjectContentDirectory()
    local full_path = UE.USPFunctionLibrary.CombinePath_CPP(content_dir, dbpath)
    if not UE.UBlueprintPathsLibrary.FileExists(full_path) then
      return nil
    end
  end
  return dbpath
end

function DataManager:GetTablePairValue(mTable, mKey)
  local refTable = self.ConstDataTableMap[mTable]
  if nil == refTable then
    self:GetTableInternal(mTable, self.TableGroup.Client)
    refTable = self.ConstDataTableMap[mTable]
  end
  if nil ~= refTable then
    return refTable[mKey]
  end
  return nil
end

function DataManager:GetTableInternal(TableType, TableGroup)
  if nil == TableType then
    _SP.Logger.LogError("DataManager:GetTableInternal TableType is nil")
    return nil
  end
  local TargetTable = self.DataTableMap[TableType] or self.ConstDataTableMap[TableType]
  if TargetTable then
    return TargetTable
  end
  if nil ~= self.LoadDic[TableType] then
    local load_id = self.LoadDic[TableType]
    table.insert(self.NeedReleaseHandle, load_id)
    self.LoadDic[TableType] = nil
    self.TableMessage[TableType] = nil
  end
  if nil ~= self.PatchDataLoadId[TableType] then
    for _, info in pairs(self.PatchDataLoadId[TableType]) do
      table.insert(self.NeedReleaseHandle, info.loadid)
    end
    self.PatchDataLoadId[TableType] = nil
  end
  self.DataTableFallback:Cancel(TableType)
  if nil ~= _SP.ModuleManager then
    _SP.Logger.Log(table.concat({
      "DataManager: load table ",
      tostring(TableType),
      " by sync, MainModule: ",
      _SP.FindValueKeyInTbl(_SP.CommonDefine.ModuleType, _SP.ModuleManager.CurrentModuleType)
    }))
  end
  self:SyncLoadTable(TableType, TableGroup)
  if not self:CanLoadTable() then
    _SP.Logger.Log(string.format("DataManager: Can not load table %s before hot update finish", tostring(TableType)))
  end
  TargetTable = self.DataTableMap[TableType] or self.ConstDataTableMap[TableType]
  if nil == TargetTable then
    _SP.Logger.Log("GetTable for type :" .. tostring(TableType) .. " failed")
    return nil
  end
  if nil ~= self.AsyncLoadTable[TableType] then
    self:OnTableLoaded(TableType, true)
  end
  return TargetTable
end

function DataManager:GetTableRowByIDInternal(TableType, ID, TableGroup)
  if type(ID) ~= "number" then
    _SP.Logger.LogWarn("DataManager:GetTableRowByID type of param : ID must be number|int TableType : %s ID : %s", tostring(TableType), tostring(ID))
  end
  local TargetTable = self:GetTableInternal(TableType, TableGroup)
  if nil == TargetTable then
    _SP.Logger.LogWarn("DataManager:GetTableRowByIDInternal, targetTable is nil , table Type: %s, tableGroup: %s", tostring(TableType), tostring(TableGroup))
    return nil
  end
  return TargetTable[ID] or nil
end

function DataManager:GetTable(TableType)
  return self:GetTableInternal(TableType, self.TableGroup.Client)
end

function DataManager:GetTableRowByID(TableType, ID)
  return self:GetTableRowByIDInternal(TableType, ID, self.TableGroup.Client)
end

function DataManager:LoadTable(TableType, TableRef, Callback)
  local LoadID = self:LoadTableInternal(TableType, TableRef, Callback, self.TableGroup.Client)
  return LoadID
end

function DataManager:UnLoadTable(TableType)
  self.DataTableMap[TableType] = nil
  self.ConstDataTableMap[TableType] = nil
  self.DataTableFallback:Cancel(TableType)
end

function DataManager:CancelLoadTable(TableType, BindID, ForceCancelLoad)
  local is_force_cancel = ForceCancelLoad or false
  if nil ~= TableType and nil ~= self.AsyncLoadTable[TableType] then
    if is_force_cancel then
      self.AsyncLoadTable[TableType]:RemoveAll()
      self.AsyncLoadTable[TableType] = nil
      self.LoadDic[TableType] = nil
      self.DataTableFallback:Cancel(TableType)
    else
      self.AsyncLoadTable[TableType]:UnRegister(BindID)
    end
  end
end

function DataManager:GetTableRowsForCpp(TableType)
  local target_table = self:GetTableInternal(TableType, self.TableGroup.Client)
  if nil == target_table then
    _SP.Logger.LogWarn("DataManager:GetTableRowsForCpp target table is nil, table Type: %s", tostring(TableType))
    return nil
  end
  local rows = rawget(target_table, "__protected") or target_table
  if PackedStructTables[rows] then
    for _, row in next, rows, nil, nil do
      for _, value in next, row, nil, nil do
        if PackedStructArrays[value] then
          MaterializeStructArray(value)
        end
      end
    end
    PackedStructTables[rows] = nil
  end
  return rows
end

function DataManager:GetServerTableReader()
  if not _SP.IsEditor then
    return nil, "Server tables are only available in editor"
  end
  if self.ServerTableReader == nil then
    local reader_class = require("Global/GlobalSystem/DataManager/DataServerTableReader")
    self.ServerTableReader = reader_class.New(self)
  end
  return self.ServerTableReader
end

return DataManager
