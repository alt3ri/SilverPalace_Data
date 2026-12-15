local DataTableFallback = {}
DataTableFallback.Rules = {
  {
    Name = "QD",
    Suffix = "_QD",
    Tables = {
      "P_FunctionalNPCTable",
      "C_FunctionalNPCConfig",
      "C_FunctionalNPCRegionEffect",
      "P_FunctionalNPC_Com",
      "C_FunctionalNPCInfo",
      "C_FunctionalNPCIconTable"
    }
  },
  {
    Name = "InteractingQD",
    Suffix = "QD",
    Tables = {
      "C_InteractingObjectTypeTable",
      "C_InteractingActorTypeTable",
      "C_InteractingObjectEntryTable"
    }
  },
  {
    Name = "Main",
    Suffix = "_Main",
    Tables = {
      "P_FunctionalNPCTable"
    }
  }
}
DataTableFallback.Composites = {
  P_TaskPersistentTable_QuestMain = {
    "P_TaskPersistentTable_QuestMain",
    "C_TaskPersistentTable_QuestMain"
  },
  P_TaskPersistentTable_POIQuest = {
    "P_TaskPersistentTable_POIQuest",
    "C_TaskPersistentTable_POIQuest"
  },
  P_TaskPersistentTable_Wanted = {
    "P_TaskPersistentTable_Wanted",
    "C_TaskPersistentTable_Wanted"
  },
  P_TaskPersistentTable_DailyTask = {
    "P_TaskPersistentTable_DailyTask",
    "C_TaskPersistentTable_DailyTask"
  },
  P_FunctionalNPCTable = {
    "P_FunctionalNPCTable_Main",
    "P_FunctionalNPC_Com",
    "P_FunctionalNPCTable_QD",
    "P_FunctionalNPC_Com_QD"
  },
  C_NormalConversationNPCDialogue = {
    "C_NormalConversationNPCDialogue",
    "C_NmConversationNPCDialogue_QD"
  },
  C_NormalConversationNPCTable = {
    "C_NormalConversationNPCTable",
    "C_NormalConversationNPCTable_SD",
    "C_NormalConversationNPCTable_QD"
  }
}
for _, rule in ipairs(DataTableFallback.Rules) do
  rule.TableSet = {}
  for _, table_name in ipairs(rule.Tables) do
    rule.TableSet[table_name] = true
  end
end

local function Take(self, TableType)
  local state = self.PairState and self.PairState[TableType]
  if nil == state then
    return nil
  end
  self.PairState[TableType] = nil
  if nil ~= state.LoadId then
    self.PairOwner[state.LoadId] = nil
  end
  return state
end

local function Merge(self, TableType, PairName, pair_msg, msg)
  if nil == msg or nil == msg.items or nil == pair_msg or nil == pair_msg.items then
    return msg
  end
  _SP.Logger.Log(string.format("DataTableFallback: %s rows filled from %s", tostring(TableType), tostring(PairName)))
  return self.Manager.CoverMessageByID(pair_msg, msg)
end

function DataTableFallback:Reset(manager)
  self.Manager = manager
  self.PairState = {}
  self.PairOwner = {}
end

function DataTableFallback:GetPairName(TableType)
  if nil == TableType then
    return nil
  end
  for _, rule in ipairs(self.Rules) do
    if rule.TableSet[TableType] then
      return TableType .. rule.Suffix
    end
  end
  return nil
end

function DataTableFallback:IsComposite(TableType)
  return nil ~= TableType and nil ~= self.Composites[TableType]
end

function DataTableFallback:BuildComposite(TableType, TableGroup)
  local sources = self.Composites[TableType]
  if nil == sources then
    return nil
  end
  local msg, proto, decode_type, base_types
  local loaded = {}
  for i = #sources, 1, -1 do
    local name = sources[i]
    local one, one_proto, one_decode_type, one_base_types = self.Manager:GetTableMsgSync(name, TableGroup)
    if nil ~= one and nil ~= one.items then
      table.insert(loaded, 1, name)
      if nil == msg then
        msg = one
      else
        msg = self.Manager.CoverMessageByID(msg, one)
      end
      proto = one_proto
      decode_type = one_decode_type
      base_types = one_base_types
    end
  end
  if nil == msg then
    _SP.Logger.LogWarn("DataTableFallback: %s \231\154\132\230\157\165\230\186\144\232\161\168\228\184\128\229\188\160\233\131\189\230\178\161\232\175\187\229\136\176", tostring(TableType))
    return nil
  end
  _SP.Logger.Log(string.format("DataTableFallback: %s \231\148\177 %s \230\139\188\229\135\186", tostring(TableType), table.concat(loaded, " + ")))
  return msg, proto, decode_type, base_types
end

function DataTableFallback:Begin(TableType, TableGroup)
  if self.PairState == nil or self.PairState[TableType] ~= nil then
    return
  end
  local pair_name = self:GetPairName(TableType)
  if nil == pair_name then
    return
  end
  local manager = self.Manager
  local dbpath = manager:GetDBPath(pair_name, TableGroup)
  if nil == dbpath then
    return
  end
  local full_path = UE.USPFunctionLibrary.CombinePath_CPP(UE.UKismetSystemLibrary.GetProjectContentDirectory(), dbpath)
  if not UE.UBlueprintPathsLibrary.FileExists(full_path) then
    return
  end
  local loadid = _SP.LoadManager:AsyncLoadFile(dbpath, self, self.OnPairLoadDone, {}, "DataTableFallback", _SP.PathUtil.DirectoryType.Content)
  if nil == loadid or loadid <= 0 then
    _SP.Logger.LogWarn("DataTableFallback:Begin load failed, path=%s", tostring(dbpath))
    return
  end
  self.PairState[TableType] = {
    PairName = pair_name,
    Group = TableGroup,
    LoadId = loadid
  }
  self.PairOwner[loadid] = TableType
end

function DataTableFallback:OnMainReady(TableType, msg, proto, decode_type, base_types)
  local state = self.PairState and self.PairState[TableType]
  if nil == state then
    return msg
  end
  if not state.PairDone then
    state.Main = {
      Msg = msg,
      Proto = proto,
      DecodeType = decode_type,
      BaseTypes = base_types
    }
    return nil
  end
  Take(self, TableType)
  return Merge(self, TableType, state.PairName, state.PairMsg, msg)
end

function DataTableFallback:OnPairLoadDone(loadid, ErrorCode)
  local main_type = self.PairOwner and self.PairOwner[loadid]
  if nil == main_type then
    return
  end
  local state = self.PairState[main_type]
  if nil == state then
    return
  end
  local manager = self.Manager
  table.insert(manager.NeedReleaseHandle, loadid)
  self.PairOwner[loadid] = nil
  state.LoadId = nil
  local pair_msg
  if nil ~= ErrorCode and ErrorCode ~= _SP.LoadManager.LoadError.Success then
    _SP.Logger.LogWarn("DataTableFallback: %s load failed, ErrorCode=%s", tostring(state.PairName), tostring(ErrorCode))
  else
    local ok, decoded = pcall(manager.DecodeMessage, manager, _SP.LoadManager:GetLoadedFileWithString(loadid))
    if ok and nil ~= decoded and nil ~= decoded.items then
      pair_msg = decoded
    else
      _SP.Logger.LogWarn("DataTableFallback: %s decode failed", tostring(state.PairName))
    end
  end
  local main = state.Main
  if nil == main then
    state.PairDone = true
    state.PairMsg = pair_msg
    return
  end
  Take(self, main_type)
  manager:FinalizeAsyncTable(main_type, state.Group, Merge(self, main_type, state.PairName, pair_msg, main.Msg), main.Proto, main.DecodeType, main.BaseTypes)
end

function DataTableFallback:Cancel(TableType)
  local state = Take(self, TableType)
  if nil ~= state and nil ~= state.LoadId then
    table.insert(self.Manager.NeedReleaseHandle, state.LoadId)
  end
end

function DataTableFallback:ApplySync(TableType, TableGroup, msg)
  local pair_name = self:GetPairName(TableType)
  if nil == pair_name then
    return msg
  end
  return Merge(self, TableType, pair_name, self.Manager:GetTableMsgSync(pair_name, TableGroup), msg)
end

return DataTableFallback
