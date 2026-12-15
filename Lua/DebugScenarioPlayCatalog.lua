local Catalog = {}
local WORLD_MAPS = {
  [100] = true,
  [211] = true,
  [213] = true,
  [217] = true,
  [900] = true
}
local PLAY_ACTION_TYPES = {
  [11] = 1,
  [29] = 1,
  [34] = 1,
  [101] = 1,
  [102] = 1,
  [103] = 2,
  [104] = 2
}
local LISTEN_ACTION_TYPES = {
  [12] = 1,
  [25] = 1,
  [53] = 1,
  [1008] = 1,
  [1009] = 1,
  [1034] = 1
}
local JUMP_ACTION_TYPES = {
  [1002] = 1,
  [1007] = 1,
  [1021] = 1
}
local TELEPORT_POS_TYPES = {
  [10] = true,
  [1017] = true
}
local RANGE_POS_TYPES = {
  [1] = true
}
local TRANSMIT_MAP_TYPE = 1016
local TASK_TYPE_META = {
  QuestMain = {
    Label = "\228\184\187\231\186\191\228\187\187\229\138\161",
    IsMain = 1
  },
  POIQuest = {Label = "POI\228\187\187\229\138\161", IsMain = 0},
  Wanted = {
    Label = "\233\128\154\231\188\137\228\187\187\229\138\161",
    IsMain = 0
  },
  DailyTask = {
    Label = "\230\151\165\229\184\184\228\187\187\229\138\161",
    IsMain = 0
  }
}
local Built
local Entries = {}
local EntryById = {}
local InstanceRows = {}
local TaskMap = {}
local ScenarioClass = {}
local TaskUICache = {}
local Source = "empty"
local GraphConfigCache = {}
local HydratedPlayTypes = {}
local HydrateIndex = 1
local ReadyCount = 0
local MapDataTable
local WorldMapIDsCache = {}
local FirstShotCache = {}
local OneShotOutNodeCache = {}
local SequenceConfigDT, SequenceConfigTried
local SequenceLevelMapCache = {}
local LevelPathIndex
local SEQUENCE_CONFIG_PATH = "/Game/LogicRes/DevelopGame/SPSequenceManager/DT_SPSequenceConfig.DT_SPSequenceConfig"
local SUSPECT_FAR_Z = 15000
local SequenceCameraPos = {}
do
  local Ok, Table = pcall(require, "Module/CommonSubModule/SubModule_GM/DebugModule/ScenarioPlay/DebugScenarioCameraPos")
  if Ok and type(Table) == "table" then
    SequenceCameraPos = Table
  end
end
local ManualJump = {}
do
  local Ok, Table = pcall(require, "Module/CommonSubModule/SubModule_GM/DebugModule/ScenarioPlay/DebugScenarioPlayJump")
  if Ok and type(Table) == "table" then
    ManualJump = Table
  end
end
local UNKNOWN_TYPE_LABEL = "\230\156\170\231\159\165\231\177\187\229\158\139"

local function GetTable(TableType)
  if _SP.DataManager == nil or nil == _SP.DataManager.GetTable or nil == TableType then
    return nil
  end
  return _SP.DataManager:GetTable(TableType)
end

local function GetTableType(Name)
  local Types = _SP.DataManager and _SP.DataManager.DBConfig and _SP.DataManager.DBConfig.TableType
  return Types and Types[Name]
end

local function ToWorldId(MapValue)
  local Id = tonumber(MapValue)
  if nil == Id or Id <= 0 then
    return nil
  end
  if Id >= 1000000 then
    return math.floor(Id / 1.0E9)
  end
  return Id
end

local function ToJumpMap(MapValue)
  local Full = tonumber(MapValue)
  if nil ~= Full and Full >= 1000000 then
    return tostring(math.floor(Full))
  end
  local WorldId = ToWorldId(MapValue)
  if nil == WorldId then
    return nil
  end
  return string.format("%03d001001001", WorldId)
end

local function GetMapDataTable()
  if nil == MapDataTable then
    MapDataTable = GetTable(GetTableType("P_MapDataTable")) or false
  end
  if false == MapDataTable then
    return nil
  end
  return MapDataTable
end

local function IsValidMapID(MapID)
  local Table = GetMapDataTable()
  local Id = tonumber(MapID)
  return nil ~= Table and nil ~= Id and nil ~= Table[Id]
end

local function GetMapWorldID(MapID)
  local Table = GetMapDataTable()
  local Id = tonumber(MapID)
  local Row = Table and Id and Table[Id]
  return Row and tonumber(Row.WorldID) or nil
end

local function GetMapIDsByWorldID(WorldID)
  local Id = tonumber(WorldID)
  if nil == Id then
    return {}
  end
  if nil ~= WorldMapIDsCache[Id] then
    return WorldMapIDsCache[Id]
  end
  local MapIDs = {}
  local Table = GetMapDataTable()
  if nil ~= Table then
    for MapIDKey, MapData in pairs(Table) do
      if tonumber(MapData.WorldID) == Id then
        local MapID = tonumber(MapIDKey)
        if nil ~= MapID then
          MapIDs[#MapIDs + 1] = MapID
        end
      end
    end
    if 0 == #MapIDs then
      local Base = Id * 1.0E9
      for MapIDKey in pairs(Table) do
        local MapID = tonumber(MapIDKey)
        if nil ~= MapID and Base <= MapID and MapID < Base + 1.0E9 then
          MapIDs[#MapIDs + 1] = MapID
        end
      end
    end
    table.sort(MapIDs)
  end
  WorldMapIDsCache[Id] = MapIDs
  return MapIDs
end

local function GetFirstMapIDByWorldID(WorldID)
  local Id = tonumber(WorldID)
  if nil == Id or Id <= 0 then
    return nil
  end
  return GetMapIDsByWorldID(Id)[1]
end

local function ResolveJumpMap(MapValue)
  local Full = tonumber(MapValue)
  if nil ~= Full and Full >= 1000000 and IsValidMapID(Full) then
    return tostring(math.floor(Full)), GetMapWorldID(Full) or ToWorldId(Full)
  end
  local WorldId = ToWorldId(MapValue)
  if nil == WorldId then
    return nil, nil
  end
  local Spliced = tonumber(ToJumpMap(WorldId))
  if IsValidMapID(Spliced) then
    return tostring(Spliced), WorldId
  end
  local First = GetFirstMapIDByWorldID(WorldId)
  if nil ~= First then
    return tostring(First), WorldId
  end
  return nil, WorldId
end

local function PickJumpMap(LastTeleportMap, LastJump, ActionMap, LastWorld)
  if IsValidMapID(LastTeleportMap) then
    return ResolveJumpMap(LastTeleportMap)
  end
  if IsValidMapID(LastJump) then
    return ResolveJumpMap(LastJump)
  end
  return ResolveJumpMap(ActionMap or LastWorld)
end

local function GetFallbackParentWorld(_DungeonWorldId)
  return 100
end

local function ParseTriple(Value)
  if type(Value) == "table" then
    local First = tonumber(Value.x or Value.X or Value.pitch or Value.Pitch or Value[1])
    local Second = tonumber(Value.y or Value.Y or Value.yaw or Value.Yaw or Value[2])
    local Third = tonumber(Value.z or Value.Z or Value.roll or Value.Roll or Value[3])
    if nil == First or nil == Second or nil == Third then
      return nil
    end
    return {
      First,
      Second,
      Third
    }
  end
  if nil == Value then
    return nil
  end
  local Parts = {}
  for Item in string.gmatch(tostring(Value), "[^,]+") do
    local Number = tonumber(Item)
    if nil == Number then
      return nil
    end
    Parts[#Parts + 1] = Number
  end
  if 3 ~= #Parts then
    return nil
  end
  return Parts
end

local function IsZeroTriple(Triple)
  return nil == Triple or 0 == Triple[1] and 0 == Triple[2] and 0 == Triple[3]
end

local function PlayTypeName(ScenarioType)
  local Enum = _SP.DataManager and _SP.DataManager.DataEnumTypeConfig and _SP.DataManager.DataEnumTypeConfig.ScenarioType
  if nil == Enum then
    return tostring(ScenarioType or "?")
  end
  if ScenarioType == Enum.A then
    return "A"
  end
  if ScenarioType == Enum.B then
    return "B"
  end
  if ScenarioType == Enum.C then
    return "C"
  end
  if ScenarioType == Enum.D then
    return "D"
  end
  if ScenarioType == Enum.F then
    return "F"
  end
  if ScenarioType == Enum.E1 then
    return "E1"
  end
  if ScenarioType == Enum.G then
    return "G"
  end
  return tostring(ScenarioType or "?")
end

local function FormatChapter(Act, Section, Chapter)
  if nil ~= Act then
    return string.format("\231\172\172%d\229\185\149\231\172\172%d\232\138\130", Act, Section or 0)
  end
  if 0 == Chapter then
    return "\229\186\143\231\171\160"
  end
  if nil ~= Chapter then
    return string.format("Chapter%03d", Chapter)
  end
  return "\230\156\170\229\136\134\231\187\132"
end

local function ResolveLang(Id)
  Id = tonumber(Id)
  if nil == Id or 0 == Id then
    return nil
  end
  local Manager = _SP.MultiLanguageManager
  if nil == Manager or nil == Manager.GetLanguageTransData then
    return nil
  end
  local Text = Manager:GetLanguageTransData(Id)
  if nil == Text or "" == Text or Text == tostring(Id) then
    return nil
  end
  return Text
end

local function GetTaskTypeLabel(TypeId)
  TypeId = tonumber(TypeId)
  if nil == TypeId then
    return UNKNOWN_TYPE_LABEL
  end
  local TypeTable = GetTable(GetTableType("C_TaskTypeUITable"))
  local Row = TypeTable and TypeTable[TypeId]
  local Name = Row and ResolveLang(Row.task_type_name)
  if nil ~= Name then
    return Name
  end
  return UNKNOWN_TYPE_LABEL
end

local function FindTaskUI(TaskId)
  TaskId = tonumber(TaskId)
  if nil == TaskId then
    return nil
  end
  if nil ~= TaskUICache[TaskId] then
    return TaskUICache[TaskId] or nil
  end
  local Found
  for _, TableName in ipairs({
    "C_TaskTaskUITable",
    "C_TaskTaskUITable_POI"
  }) do
    local Table = GetTable(GetTableType(TableName))
    local Row = Table and Table[TaskId]
    if nil ~= Row then
      Found = Row
      break
    end
  end
  TaskUICache[TaskId] = Found or false
  return Found
end

local function RecordScenarioClass(ScenarioId, TaskId, TableName)
  ScenarioId = tonumber(ScenarioId)
  if nil == ScenarioId then
    return
  end
  local Class = ScenarioClass[ScenarioId]
  if nil == Class then
    Class = {}
    ScenarioClass[ScenarioId] = Class
  end
  local UI = FindTaskUI(TaskId)
  local TypeId = UI and tonumber(UI.task_type) or nil
  if nil ~= TypeId then
    Class.TypeId = Class.TypeId or TypeId
  end
end

local function CollectScenarioIds(ParamValue, Out)
  if nil == ParamValue then
    return
  end
  local Text = tostring(ParamValue)
  local Single = tonumber(Text)
  if nil ~= Single then
    Out[Single] = true
    return
  end
  for Piece in string.gmatch(Text, "[^,#]+") do
    local Id = tonumber(Piece)
    if nil ~= Id then
      Out[Id] = true
    end
  end
end

local function FormatField(Value)
  if nil == Value then
    return "\230\151\160"
  end
  return tostring(Value)
end

local function FormatVector(Vec)
  if type(Vec) ~= "table" then
    return "\230\151\160"
  end
  return string.format("x:%s y:%s z:%s", tostring(Vec.x or Vec.X), tostring(Vec.y or Vec.Y), tostring(Vec.z or Vec.Z))
end

local function FormatRotator(Rot)
  if type(Rot) ~= "table" then
    return "\230\151\160"
  end
  return string.format("pitch:%s yaw:%s roll:%s", tostring(Rot.pitch or Rot.Pitch), tostring(Rot.yaw or Rot.Yaw), tostring(Rot.roll or Rot.Roll))
end

local function GetPrototypeTableType(ScenarioType)
  local Types = _SP.DataManager and _SP.DataManager.DBConfig and _SP.DataManager.DBConfig.TableType
  local Enum = _SP.DataManager and _SP.DataManager.DataEnumTypeConfig and _SP.DataManager.DataEnumTypeConfig.ScenarioType
  if nil == Types or nil == Enum then
    return nil
  end
  if ScenarioType == Enum.A then
    return Types.C_AScenarioTable
  end
  if ScenarioType == Enum.B then
    return Types.C_BScenarioTable
  end
  if ScenarioType == Enum.C then
    return Types.C_CScenarioTable
  end
  if ScenarioType == Enum.D then
    return Types.C_DScenarioTable
  end
  if ScenarioType == Enum.F then
    return Types.C_FScenarioTable
  end
  if ScenarioType == Enum.E1 then
    return Types.C_E1ScenarioTable
  end
  if ScenarioType == Enum.G then
    return Types.C_GScenarioTable
  end
  return nil
end

local function GetPrototype(InstanceConfig)
  if nil == InstanceConfig then
    return nil, nil
  end
  local PrototypeType = GetPrototypeTableType(InstanceConfig.ScenarioType)
  local PrototypeTable = PrototypeType and GetTable(PrototypeType)
  local Prototype = PrototypeTable and PrototypeTable[InstanceConfig.TableId]
  return Prototype, PrototypeType
end

local function GetGraphConfig(InstanceConfig)
  if nil == InstanceConfig then
    return nil
  end
  local PrototypeType = GetPrototypeTableType(InstanceConfig.ScenarioType)
  local PrototypeTable = PrototypeType and GetTable(PrototypeType)
  local Prototype = PrototypeTable and PrototypeTable[InstanceConfig.TableId]
  local GraphName = Prototype and Prototype.NodeGraph
  if nil == GraphName or "" == GraphName then
    return nil
  end
  local Cached = GraphConfigCache[GraphName]
  if nil ~= Cached then
    return Cached or nil
  end
  local GraphConfig
  for _, Suffix in ipairs({"", "_H"}) do
    local ConfigTable = GetTable(GraphName .. "_InstanceConfig" .. Suffix)
    local Config = ConfigTable and ConfigTable[1]
    if nil ~= Config then
      GraphConfig = Config
      break
    end
  end
  GraphConfigCache[GraphName] = GraphConfig or false
  return GraphConfig
end

local function GetInstanceTableTypes()
  local Types = _SP.DataManager and _SP.DataManager.DBConfig and _SP.DataManager.DBConfig.TableType
  if nil == Types then
    return {}
  end
  local Names = {
    "C_ScenarioInstanceTable",
    "C_ScenarioInstanceTable_D",
    "C_ScenarioInstanceTable_D_Task",
    "C_ScenarioInstanceTable_E1",
    "C_ScenarioInstanceTable_F"
  }
  local Result = {}
  for _, Name in ipairs(Names) do
    if nil ~= Types[Name] then
      Result[#Result + 1] = Types[Name]
    end
  end
  return Result
end

local function HasSuspectFlag(Suspect, Flag)
  return nil ~= Suspect and "" ~= Suspect and nil ~= string.find(tostring(Suspect), Flag, 1, true)
end

local function NormalizeLevelPath(Path)
  local Text
  if nil == Path then
    return nil
  end
  if type(Path) == "string" then
    Text = Path
  elseif type(Path) == "userdata" then
    local Ok, Value = pcall(function()
      if Path.ToString then
        return Path:ToString()
      end
    end)
    if Ok and type(Value) == "string" then
      Text = Value
    end
    if nil == Text then
      Ok, Value = pcall(function()
        if Path.GetAssetPathString then
          return Path:GetAssetPathString()
        end
      end)
      if Ok and type(Value) == "string" then
        Text = Value
      end
    end
    if nil == Text then
      Ok, Value = pcall(function()
        return tostring(Path)
      end)
      if Ok then
        Text = Value
      end
    end
  else
    Text = tostring(Path)
  end
  if nil == Text then
    return nil
  end
  Text = string.gsub(Text, "^%s+", "")
  Text = string.gsub(Text, "%s+$", "")
  Text = string.gsub(Text, "\"", "")
  Text = string.gsub(Text, "\\", "/")
  if "" == Text or "None" == Text or "nil" == Text then
    return nil
  end
  Text = string.match(Text, "^(.-)%.[^./]+$") or Text
  return string.lower(Text)
end

local function IterUArray(Arr)
  if nil == Arr then
    return {}
  end
  if type(Arr) == "table" then
    local List = {}
    local Count = #Arr
    if Count > 0 then
      for Index = 1, Count do
        List[#List + 1] = Arr[Index]
      end
      return List
    end
    for _, Value in pairs(Arr) do
      List[#List + 1] = Value
    end
    return List
  end
  local Ok, Table = pcall(function()
    return Arr:ToTable()
  end)
  if Ok and type(Table) == "table" then
    return Table
  end
  local List = {}
  local Num
  Ok, Num = pcall(function()
    return Arr:Num()
  end)
  if Ok and type(Num) == "number" then
    for Index = 1, Num do
      local ItemOk, Item = pcall(function()
        return Arr:Get(Index)
      end)
      if ItemOk and nil ~= Item then
        List[#List + 1] = Item
      end
    end
  end
  return List
end

local function GetSequenceConfigDT()
  if SequenceConfigTried then
    return SequenceConfigDT
  end
  SequenceConfigTried = true
  if _SP.LoadManager == nil or nil == _SP.LoadManager.SyncLoadAsset then
    return nil
  end
  local Ok, Handle = pcall(function()
    return _SP.LoadManager:SyncLoadAsset(SEQUENCE_CONFIG_PATH, "GM")
  end)
  if not Ok or nil == Handle then
    return nil
  end
  local AssetOk, Asset = pcall(function()
    return _SP.LoadManager:GetLoadedAsset(Handle)
  end)
  if AssetOk then
    SequenceConfigDT = Asset
  end
  return SequenceConfigDT
end

local function GetMapDefaultXYZ(MapRow)
  local Pos = MapRow and MapRow.DefaultPos
  if nil == Pos then
    return nil
  end
  local X = tonumber(Pos.X or Pos.x)
  local Y = tonumber(Pos.Y or Pos.y)
  local Z = tonumber(Pos.Z or Pos.z)
  if nil == X or nil == Y or nil == Z then
    return nil
  end
  return {
    X,
    Y,
    Z
  }
end

local function DistanceSq(Left, Right)
  if nil == Left or nil == Right then
    return nil
  end
  local DX = Left[1] - Right[1]
  local DY = Left[2] - Right[2]
  local DZ = Left[3] - Right[3]
  return DX * DX + DY * DY + DZ * DZ
end

local function PathSlashCount(Text)
  local Count = 0
  for _ in string.gmatch(Text, "/") do
    Count = Count + 1
  end
  return Count
end

local function BuildLevelPathIndex()
  if nil ~= LevelPathIndex then
    return LevelPathIndex
  end
  LevelPathIndex = {}
  local Table = GetMapDataTable()
  if nil == Table then
    return LevelPathIndex
  end
  for MapIDKey, MapData in pairs(Table) do
    local MapId = tonumber(MapIDKey)
    local Path = NormalizeLevelPath(MapData and MapData.LevelPath)
    if nil ~= MapId and nil ~= Path then
      local List = LevelPathIndex[Path]
      if nil == List then
        List = {}
        LevelPathIndex[Path] = List
      end
      List[#List + 1] = {
        MapId = MapId,
        WorldId = tonumber(MapData.WorldID) or ToWorldId(MapId),
        Default = GetMapDefaultXYZ(MapData)
      }
    end
  end
  return LevelPathIndex
end

local function CollectMapsForLevelPath(Path)
  local Index = BuildLevelPathIndex()
  local Exact = Index[Path]
  if nil ~= Exact then
    return Exact
  end
  local BestKey, BestLen
  for Key in pairs(Index) do
    local Dir = string.match(Key, "^(.*)/[^/]+$")
    if nil ~= Dir and PathSlashCount(Dir) >= 4 and (Path == Dir or string.sub(Path, 1, #Dir + 1) == Dir .. "/") and (nil == BestLen or BestLen < #Dir) then
      BestKey = Key
      BestLen = #Dir
    end
  end
  return BestKey and Index[BestKey] or nil
end

local function PickMapFromCandidates(Candidates, CameraPos)
  if nil == Candidates or 0 == #Candidates then
    return nil
  end
  if nil ~= CameraPos then
    local Best, BestDist
    for _, Item in ipairs(Candidates) do
      if nil ~= Item.Default then
        local Dist = DistanceSq(CameraPos, Item.Default)
        if nil ~= Dist and (nil == BestDist or BestDist > Dist) then
          Best = Item
          BestDist = Dist
        end
      end
    end
    if nil ~= Best then
      local JumpMap = ResolveJumpMap(Best.MapId or Best.WorldId)
      if nil ~= JumpMap then
        return tonumber(JumpMap), "sequence_level"
      end
    end
  end
  local Worlds = {}
  for _, Item in ipairs(Candidates) do
    if nil ~= Item.WorldId then
      Worlds[Item.WorldId] = true
    end
  end
  local WorldList = {}
  for WorldId in pairs(Worlds) do
    WorldList[#WorldList + 1] = WorldId
  end
  table.sort(WorldList)
  for _, WorldId in ipairs(WorldList) do
    if WORLD_MAPS[WorldId] then
      local JumpMap = ResolveJumpMap(WorldId)
      if nil ~= JumpMap then
        return tonumber(JumpMap), "sequence_level"
      end
    end
  end
  if 1 == #WorldList then
    local JumpMap = ResolveJumpMap(WorldList[1])
    if nil ~= JumpMap then
      return tonumber(JumpMap), "sequence_level"
    end
  end
  local JumpMap = ResolveJumpMap(Candidates[1].MapId or Candidates[1].WorldId)
  if nil == JumpMap then
    return nil
  end
  return tonumber(JumpMap), "sequence_level"
end

local function FindSequenceConfigRow(DT, SequenceId)
  if nil == DT or nil == DT.RowStruct then
    return nil
  end
  local RowStruct = DT.RowStruct()
  if nil == RowStruct then
    return nil
  end
  local Key = tostring(math.floor(SequenceId))
  local Ok, Result = pcall(function()
    return UE.UDataTableFunctionLibrary.GetDataTableRowFromName(DT, Key, RowStruct)
  end)
  if Ok and Result then
    return RowStruct
  end
  local Names
  Ok, Names = pcall(function()
    return UE.UDataTableFunctionLibrary.GetDataTableRowNames(DT, nil):ToTable()
  end)
  if not Ok or type(Names) ~= "table" then
    return nil
  end
  for Index = 1, #Names do
    if tostring(Names[Index]) == Key then
      RowStruct = DT.RowStruct()
      Ok, Result = pcall(function()
        return UE.UDataTableFunctionLibrary.GetDataTableRowFromName(DT, Names[Index], RowStruct)
      end)
      if Ok and Result then
        return RowStruct
      end
    end
  end
  return nil
end

local function GetSequenceLevelPaths(SequenceId)
  local Cached = SequenceLevelMapCache[SequenceId]
  if nil ~= Cached then
    if false == Cached then
      return nil
    end
    return Cached
  end
  local DT = GetSequenceConfigDT()
  if nil == DT or nil == UE or nil == UE.UDataTableFunctionLibrary then
    SequenceLevelMapCache[SequenceId] = false
    return nil
  end
  local Row = FindSequenceConfigRow(DT, SequenceId)
  if nil == Row then
    SequenceLevelMapCache[SequenceId] = false
    return nil
  end
  local Paths = {}
  for _, Cfg in ipairs(IterUArray(Row.SubLevelConfigs)) do
    local Path = NormalizeLevelPath(Cfg and (Cfg.LevelSoftPath or Cfg.level_soft_path))
    if nil ~= Path then
      Paths[#Paths + 1] = Path
    end
  end
  if 0 == #Paths then
    SequenceLevelMapCache[SequenceId] = false
    return nil
  end
  SequenceLevelMapCache[SequenceId] = Paths
  return Paths
end

local function ResolveSequenceLevelMap(SequenceId, CameraPos)
  SequenceId = tonumber(SequenceId)
  if nil == SequenceId then
    return nil
  end
  local Paths = GetSequenceLevelPaths(SequenceId)
  if nil ~= Paths then
    local Seen = {}
    local Candidates = {}
    for _, Path in ipairs(Paths) do
      local Maps = CollectMapsForLevelPath(Path)
      if nil ~= Maps then
        for _, Item in ipairs(Maps) do
          local Key = Item.MapId
          if nil ~= Key and not Seen[Key] then
            Seen[Key] = true
            Candidates[#Candidates + 1] = Item
          end
        end
      end
    end
    return PickMapFromCandidates(Candidates, CameraPos)
  end
  return nil
end

local function IsCameraZOutlier(Z, MapId)
  Z = tonumber(Z)
  if nil == Z then
    return true
  end
  local Table = GetMapDataTable()
  local Row = Table and MapId and Table[tonumber(MapId)]
  local Default = GetMapDefaultXYZ(Row)
  if nil ~= Default then
    return math.abs(Z - Default[3]) > SUSPECT_FAR_Z
  end
  return math.abs(Z) > SUSPECT_FAR_Z
end

local function GetSequenceCameraPos(SequenceId)
  SequenceId = tonumber(SequenceId)
  if nil == SequenceId then
    return nil, nil, nil
  end
  local Row = SequenceCameraPos[SequenceId]
  if nil == Row then
    return nil, nil, nil
  end
  local Pos = {
    tonumber(Row.X),
    tonumber(Row.Y),
    tonumber(Row.Z)
  }
  if IsZeroTriple(Pos) then
    return nil, nil, nil
  end
  local Map = tonumber(Row.Map)
  local MapSource
  if nil == Map then
    Map, MapSource = ResolveSequenceLevelMap(SequenceId, Pos)
  end
  local Source = Row.Src == "sequence_track" and "sequence_track" or Row.Src == "main_anchor" and "main_anchor" or "sequence_camera"
  if HasSuspectFlag(Row.Suspect, "z_outlier") then
    if nil == Map or IsCameraZOutlier(Pos[3], Map) then
      return nil, nil, Map, Source, MapSource
    end
  elseif HasSuspectFlag(Row.Suspect, "no_map") and nil == Map then
    return nil, nil, nil
  end
  return Pos, {
    tonumber(Row.Pitch) or 0,
    tonumber(Row.Yaw) or 0,
    tonumber(Row.Roll) or 0
  }, Map, Source, MapSource
end

local ONESHOT_OUT_NODE_NAMES = {
  OneShotOutStart = true,
  OneShotOutEnd = true,
  OneShotOutPrepare = true,
  OneShotOutStartBattle = true,
  OneShotOutPreStart = true,
  BattleMonsterOneShotOutStart = true,
  BattleMonsterOneShotOutEnd = true
}

local function IsOneShotOutNodeType(NodeContentType)
  if type(NodeContentType) == "string" then
    return true == ONESHOT_OUT_NODE_NAMES[NodeContentType]
  end
  local Type = tonumber(NodeContentType)
  if nil == Type then
    return false
  end
  local Enum = _SP.DataManager and _SP.DataManager.DataEnumTypeConfig and _SP.DataManager.DataEnumTypeConfig.NodeContentType
  if nil ~= Enum then
    return Type == Enum.OneShotOutStart or Type == Enum.OneShotOutEnd or Type == Enum.OneShotOutPrepare or Type == Enum.OneShotOutStartBattle or Type == Enum.OneShotOutPreStart or Type == Enum.BattleMonsterOneShotOutStart or Type == Enum.BattleMonsterOneShotOutEnd
  end
  return 6 == Type or 7 == Type or 8 == Type or 9 == Type or 10 == Type or 14 == Type or 15 == Type
end

local function GraphHasOneShotOutNodes(GraphName)
  if nil == GraphName or "" == GraphName then
    return false
  end
  local Cached = OneShotOutNodeCache[GraphName]
  if nil ~= Cached then
    return Cached
  end
  local Found = false
  for _, Suffix in ipairs({"", "_H"}) do
    local Nodes = GetTable(GraphName .. "_NodeTable" .. Suffix)
    if nil ~= Nodes then
      for _, Node in pairs(Nodes) do
        if IsOneShotOutNodeType(Node.NodeContentType) then
          Found = true
          break
        end
      end
    end
    if Found then
      break
    end
  end
  OneShotOutNodeCache[GraphName] = Found
  return Found
end

local function GetFirstShotTransform(GraphName)
  if nil == GraphName or "" == GraphName then
    return nil, nil
  end
  local Cached = FirstShotCache[GraphName]
  if nil ~= Cached then
    if false == Cached then
      return nil, nil
    end
    return Cached.Pos, Cached.Rot
  end
  for _, Suffix in ipairs({"", "_H"}) do
    local Nodes = GetTable(GraphName .. "_NodeTable" .. Suffix)
    local Contents = GetTable(GraphName .. "_NodeContentTable" .. Suffix)
    if nil ~= Nodes and nil ~= Contents then
      local List = {}
      for _, Node in pairs(Nodes) do
        local Frame = tonumber(Node.FrameNumber)
        local ContentId = tonumber(Node.NodeContent)
        if nil ~= Frame and nil ~= ContentId and not IsOneShotOutNodeType(Node.NodeContentType) then
          List[#List + 1] = {Frame = Frame, ContentId = ContentId}
        end
      end
      table.sort(List, function(Left, Right)
        if Left.Frame ~= Right.Frame then
          return Left.Frame < Right.Frame
        end
        return Left.ContentId < Right.ContentId
      end)
      for _, Item in ipairs(List) do
        local Content = Contents[Item.ContentId]
        local Pos = Content and ParseTriple(Content.CharacterPosition)
        if not IsZeroTriple(Pos) then
          local Rot = ParseTriple(Content.CharacterRotation)
          FirstShotCache[GraphName] = {Pos = Pos, Rot = Rot}
          return Pos, Rot
        end
      end
    end
  end
  FirstShotCache[GraphName] = false
  return nil, nil
end

local function GetPlayScenarioFunctionType()
  local EnumConfig = _SP.DataManager and _SP.DataManager.DataEnumTypeConfig
  local FunctionTypeTable = EnumConfig and EnumConfig.NormalConversationFunctionType
  return tonumber(FunctionTypeTable and FunctionTypeTable.PlayScenario) or 2
end

local function GetConversationNPCType()
  local EnumConfig = _SP.DataManager and _SP.DataManager.DataEnumTypeConfig
  local NPCTypeTable = EnumConfig and EnumConfig.FunctionalNPCType
  return tonumber(NPCTypeTable and NPCTypeTable.NormalConversationNPC) or 102
end

local function BuildConversationPosIndex()
  local NpcType = GetConversationNPCType()
  local ByTemplate = {}
  local ById = {}
  
  local function Ingest(Table)
    if nil == Table then
      return
    end
    for Key, Row in pairs(Table) do
      local Template = tonumber(Row.TemplateID)
      local Pos = ParseTriple(Row.Position)
      if not IsZeroTriple(Pos) then
        local Type = tonumber(Row.Type)
        local Match = nil == Type or Type == NpcType
        local Npc = {
          Pos = Pos,
          Rot = ParseTriple(Row.Rotation),
          MapId = tonumber(Row.MapID),
          Id = tonumber(Row.ID or Key),
          Match = Match
        }
        if nil ~= Template then
          local Existing = ByTemplate[Template]
          if nil == Existing or Match and not Existing.Match then
            ByTemplate[Template] = Npc
          end
        end
        if nil ~= Npc.Id then
          local Existing = ById[Npc.Id]
          if nil == Existing or Match and not Existing.Match then
            ById[Npc.Id] = Npc
          end
        end
      end
    end
  end
  
  Ingest(GetTable(GetTableType("P_FunctionalNPCTable_QD")))
  Ingest(GetTable(GetTableType("P_FunctionalNPCTable")))
  Ingest(GetTable(GetTableType("P_FunctionalNPCTable_Main")))
  local Index = {}
  
  local function Remember(ScenarioId, Npc)
    ScenarioId = tonumber(ScenarioId)
    if nil ~= ScenarioId and ScenarioId > 0 and nil == Index[ScenarioId] then
      Index[ScenarioId] = Npc
    end
  end
  
  local function Scan(Table)
    if nil == Table then
      return
    end
    local PlayType = GetPlayScenarioFunctionType()
    for _, Row in pairs(Table) do
      if tonumber(Row.FunctionType1) == PlayType then
        local Npc = ByTemplate[tonumber(Row.ID)] or ById[tonumber(Row.InteractingEntityID)] or ByTemplate[tonumber(Row.InteractingEntityID)]
        if nil ~= Npc then
          local Params = Row.Param11
          if type(Params) == "table" then
            for _, Param in ipairs(Params) do
              Remember(Param, Npc)
            end
          else
            local Ids = {}
            CollectScenarioIds(Params, Ids)
            for Id in pairs(Ids) do
              Remember(Id, Npc)
            end
          end
        end
      end
    end
  end
  
  local QD = GetTable(GetTableType("C_NormalConversationNPCTable_QD"))
  if nil ~= QD and nil ~= next(QD) then
    Scan(QD)
  else
    Scan(GetTable(GetTableType("C_NormalConversationNPCTable")))
  end
  return Index
end

local function GetTaskTableSpecs()
  local Types = _SP.DataManager and _SP.DataManager.DBConfig and _SP.DataManager.DBConfig.TableType
  if nil == Types then
    return {}
  end
  return {
    {
      Name = "QuestMain",
      List = Types.P_TasksList_QuestMain,
      Steps = Types.P_TaskSteps_QuestMain,
      Actions = Types.P_TaskActions_QuestMain
    },
    {
      Name = "POIQuest",
      List = Types.P_TasksList_POIQuest,
      Steps = Types.P_TaskSteps_POIQuest,
      Actions = Types.P_TaskActions_POIQuest
    },
    {
      Name = "Wanted",
      List = Types.P_TasksList_Wanted,
      Steps = Types.P_TaskSteps_Wanted,
      Actions = Types.P_TaskActions_Wanted
    },
    {
      Name = "DailyTask",
      List = Types.P_TasksList_DailyTask,
      Steps = Types.P_TaskSteps_DailyTask,
      Actions = Types.P_TaskActions_DailyTask
    }
  }
end

local function BuildTaskActionEntries(TaskConfig, StepTable, ActionTable)
  local Result = {}
  for _, StepID in ipairs(TaskConfig.steps or {}) do
    local StepConfig = StepTable[StepID]
    if StepConfig then
      local Slots = {
        {
          "action",
          StepConfig.actions
        },
        {
          "post",
          StepConfig.post_id
        },
        {
          "fail",
          StepConfig.fail_action
        },
        {
          "postfail",
          StepConfig.post_failaction
        }
      }
      for _, Slot in ipairs(Slots) do
        for _, ActionID in ipairs(Slot[2] or {}) do
          local ActionConfig = ActionTable[ActionID]
          if ActionConfig then
            Result[#Result + 1] = {
              StepID = StepID,
              Slot = Slot[1],
              ActionConfig = ActionConfig
            }
          end
        end
      end
    end
  end
  return Result
end

local function IsTaskStandSource(Source)
  return "task" == Source or "task_range" == Source or "task_post" == Source
end

local function GetStepPostStand(StepConfig, ActionTable)
  if nil == StepConfig or nil == ActionTable then
    return nil, nil, nil, nil
  end
  local RangePos, RangeRadius, RangeWorld
  for _, ActionID in ipairs(StepConfig.post_id or {}) do
    local Action = ActionTable[ActionID]
    if Action then
      local TargetType = tonumber(Action.target_type)
      local ActionWorld = ToWorldId(Action.MapID)
      if TELEPORT_POS_TYPES[TargetType] then
        local Pos = ParseTriple(Action.client_param1)
        if not IsZeroTriple(Pos) then
          return Pos, ParseTriple(Action.client_param2), nil, ActionWorld
        end
      elseif RANGE_POS_TYPES[TargetType] then
        local Pos = ParseTriple(Action.client_param1)
        if not IsZeroTriple(Pos) and nil == RangePos then
          RangePos = Pos
          RangeRadius = tonumber(Action.client_param2)
          RangeWorld = ActionWorld
        end
      end
    end
  end
  if RangePos then
    return RangePos, nil, RangeRadius, RangeWorld
  end
  return nil, nil, nil, nil
end

local function BetterTaskHit(Old, New)
  if nil == Old then
    return true
  end
  local OldHasPos = nil ~= Old.X
  local NewHasPos = nil ~= New.X
  if OldHasPos ~= NewHasPos then
    return NewHasPos
  end
  if (New.IsMain or 0) ~= (Old.IsMain or 0) then
    return (New.IsMain or 0) > (Old.IsMain or 0)
  end
  if (New.PlayRank or 9) ~= (Old.PlayRank or 9) then
    return (New.PlayRank or 9) < (Old.PlayRank or 9)
  end
  return false
end

local function ApplyTaskHit(ScenarioId, Hit)
  local Old = TaskMap[ScenarioId]
  if not BetterTaskHit(Old, Hit) then
    return
  end
  TaskMap[ScenarioId] = {
    MapId = Hit.MapId,
    JumpMap = Hit.JumpMap,
    ParentWorld = Hit.ParentWorld,
    X = Hit.X,
    Y = Hit.Y,
    Z = Hit.Z,
    Pitch = Hit.Pitch,
    Yaw = Hit.Yaw,
    Roll = Hit.Roll,
    IsMain = Hit.IsMain,
    TaskType = Hit.TaskType,
    TaskId = Hit.TaskId,
    StepId = Hit.StepID,
    PlayRank = Hit.PlayRank,
    MapSource = Hit.JumpMap and "task" or nil,
    PosSource = Hit.X ~= nil and (Hit.FromPost and "task_post" or Hit.Range and "task_range" or "task") or nil,
    Range = Hit.Range
  }
end

local function ResolveParentWorld(MapId, StepConfig, ActionTable, LastWorld)
  local WorldId = ToWorldId(MapId)
  if nil ~= WorldId and WORLD_MAPS[WorldId] then
    return nil
  end
  for _, ActionID in ipairs(StepConfig and StepConfig.fail_action or {}) do
    local Fail = ActionTable[ActionID]
    local FailWorld = Fail and ToWorldId(Fail.MapID)
    if nil ~= FailWorld and WORLD_MAPS[FailWorld] then
      return FailWorld
    end
  end
  if nil ~= LastWorld and WORLD_MAPS[LastWorld] then
    return LastWorld
  end
  if nil ~= WorldId then
    return GetFallbackParentWorld(WorldId)
  end
  return nil
end

local function ScanTaskTables()
  for _, Spec in ipairs(GetTaskTableSpecs()) do
    local Meta = TASK_TYPE_META[Spec.Name] or {
      Label = Spec.Name,
      IsMain = 0
    }
    local TaskList = GetTable(Spec.List)
    local StepTable = GetTable(Spec.Steps)
    local ActionTable = GetTable(Spec.Actions)
    if TaskList and StepTable and ActionTable then
      for Key, TaskConfig in pairs(TaskList) do
        local TaskId = tonumber(TaskConfig.ID or Key)
        local Ordered = BuildTaskActionEntries(TaskConfig, StepTable, ActionTable)
        local LastJump, LastJumpStep, LastTeleportMap, LastTeleportStep, LastPos, LastRot, LastPosStep, LastPosWorld, LastRangePos, LastRangeRadius, LastRangeStep, LastRangeWorld, LastWorld
        for _, Item in ipairs(Ordered) do
          local Action = Item.ActionConfig
          local TargetType = tonumber(Action.target_type)
          local ActionWorld = ToWorldId(Action.MapID)
          if nil ~= ActionWorld then
            LastWorld = ActionWorld
          end
          local JumpParam = JUMP_ACTION_TYPES[TargetType]
          if JumpParam then
            LastJump = Action["client_param" .. JumpParam]
            LastJumpStep = Item.StepID
          end
          if TargetType == TRANSMIT_MAP_TYPE then
            LastTeleportMap = Action.client_param1
            LastTeleportStep = Item.StepID
          end
          if TELEPORT_POS_TYPES[TargetType] then
            local Pos = ParseTriple(Action.client_param1)
            if not IsZeroTriple(Pos) then
              LastPos = Pos
              LastRot = ParseTriple(Action.client_param2)
              LastPosStep = Item.StepID
              LastPosWorld = ActionWorld
            end
          elseif RANGE_POS_TYPES[TargetType] then
            local Pos = ParseTriple(Action.client_param1)
            if not IsZeroTriple(Pos) then
              LastRangePos = Pos
              LastRangeRadius = tonumber(Action.client_param2)
              LastRangeStep = Item.StepID
              LastRangeWorld = ActionWorld
            end
          end
          local PlayParam = PLAY_ACTION_TYPES[TargetType]
          local ListenParam = LISTEN_ACTION_TYPES[TargetType]
          local ParamIndex = PlayParam or ListenParam
          if ParamIndex then
            local Ids = {}
            CollectScenarioIds(Action["client_param" .. ParamIndex], Ids)
            local StepId = tonumber(Item.StepID)
            local StepJump = tonumber(LastJumpStep) == StepId and LastJump or nil
            local StepTele = tonumber(LastTeleportStep) == StepId and LastTeleportMap or nil
            local JumpMap, MapId = PickJumpMap(StepTele, StepJump, Action.MapID, nil)
            local PlayWorld = ToWorldId(MapId or JumpMap)
            local StepPos = tonumber(LastPosStep) == StepId and LastPos or nil
            if nil == StepPos and nil ~= LastPos and nil ~= PlayWorld and LastPosWorld == PlayWorld then
              StepPos = LastPos
            end
            local StepRot = StepPos and LastRot or nil
            local StepRange
            if nil == StepPos then
              local RangePos = tonumber(LastRangeStep) == StepId and LastRangePos or nil
              if nil == RangePos and nil ~= LastRangePos and nil ~= PlayWorld and LastRangeWorld == PlayWorld then
                RangePos = LastRangePos
              end
              if RangePos then
                StepPos = RangePos
                StepRange = LastRangeRadius
              end
            end
            local FromPost = false
            if nil == StepPos then
              local PostPos, PostRot
              do
                local PostPos, PostRot, PostRange, PostWorld = GetStepPostStand(StepTable[Item.StepID], ActionTable)
                if PostPos and (nil == PostWorld or nil == PlayWorld or PostWorld == PlayWorld) then
                  StepPos = PostPos
                  StepRot = PostRot
                  StepRange = PostRange
                  FromPost = true
                end
              end
            end
            local ParentWorld = ResolveParentWorld(MapId, StepTable[Item.StepID], ActionTable, LastWorld)
            local Hit = {
              MapId = MapId,
              JumpMap = JumpMap,
              ParentWorld = ParentWorld,
              IsMain = Meta.IsMain,
              TaskType = Meta.Label,
              TaskId = TaskId,
              StepID = StepId,
              PlayRank = PlayParam and 0 or 1,
              Range = StepRange,
              FromPost = FromPost
            }
            if StepPos then
              Hit.X, Hit.Y, Hit.Z = StepPos[1], StepPos[2], StepPos[3]
              if StepRot then
                Hit.Pitch, Hit.Yaw, Hit.Roll = StepRot[1], StepRot[2], StepRot[3]
              end
            end
            for ScenarioId in pairs(Ids) do
              ApplyTaskHit(ScenarioId, Hit)
              RecordScenarioClass(ScenarioId, TaskId, Spec.Name)
            end
          end
        end
      end
    end
  end
end

local function EnsureTaskInfo(ScenarioId)
  local Info = TaskMap[ScenarioId]
  if nil == Info then
    Info = {}
    TaskMap[ScenarioId] = Info
  end
  return Info
end

local function SetPos(Info, Pos, Rot, Source)
  if nil == Info or IsZeroTriple(Pos) then
    return false
  end
  Info.X, Info.Y, Info.Z = Pos[1], Pos[2], Pos[3]
  if Rot then
    Info.Pitch, Info.Yaw, Info.Roll = Rot[1], Rot[2], Rot[3]
  end
  Info.PosSource = Source
  Info.Range = nil
  return true
end

local function FillMapIfEmpty(Info, MapValue, Source)
  if nil == Info or nil ~= Info.JumpMap and Info.JumpMap ~= "" then
    return
  end
  local JumpMap, MapId = ResolveJumpMap(MapValue)
  if nil == JumpMap then
    return
  end
  Info.JumpMap = JumpMap
  if nil ~= MapId then
    Info.MapId = MapId
  end
  if nil ~= Source and (nil == Info.MapSource or "" == Info.MapSource) then
    Info.MapSource = Source
  end
end

local function ApplySequenceCameraMap(Info, MapValue, Source)
  if nil == Info or nil == MapValue then
    return
  end
  local JumpMap, MapId = ResolveJumpMap(MapValue)
  if nil == JumpMap then
    return
  end
  Info.JumpMap = JumpMap
  if nil ~= MapId then
    Info.MapId = MapId
  end
  Info.MapSource = Source or "sequence_camera"
end

local function FillInstanceTransform(ScenarioId, InstanceConfig)
  local Pos = ParseTriple(InstanceConfig.Position)
  if IsZeroTriple(Pos) then
    return
  end
  SetPos(EnsureTaskInfo(ScenarioId), Pos, ParseTriple(InstanceConfig.Rotation), "instance")
end

local function FillFallbackTransform(ScenarioId, InstanceConfig, NpcIndex)
  local Info = EnsureTaskInfo(ScenarioId)
  if Info.PosSource == "instance" then
    return
  end
  local PlayType = PlayTypeName(InstanceConfig.ScenarioType)
  if "C" ~= PlayType then
    return
  end
  local Npc = NpcIndex and NpcIndex[ScenarioId]
  if IsTaskStandSource(Info.PosSource) then
    if nil ~= Npc then
      FillMapIfEmpty(Info, Npc.MapId, "npc")
    end
    return
  end
  if nil ~= Npc then
    SetPos(Info, Npc.Pos, Npc.Rot, "npc")
    FillMapIfEmpty(Info, Npc.MapId, "npc")
  end
end

local function FillDefaultWorldForCInstancePos(ScenarioId, InstanceConfig)
  if PlayTypeName(InstanceConfig and InstanceConfig.ScenarioType) ~= "C" then
    return false
  end
  local Info = EnsureTaskInfo(ScenarioId)
  if Info.PosSource ~= "instance" then
    return false
  end
  if Info.JumpMap ~= nil and Info.JumpMap ~= "" then
    return false
  end
  FillMapIfEmpty(Info, 100, "default_world")
  return Info.JumpMap ~= nil and Info.JumpMap ~= ""
end

local function ApplyManualOverride(ScenarioId)
  local Row = ManualJump[tonumber(ScenarioId)]
  if nil == Row then
    return
  end
  local Info = EnsureTaskInfo(ScenarioId)
  if nil ~= Row.Map then
    local JumpMap, MapId = ResolveJumpMap(Row.Map)
    if nil ~= JumpMap then
      Info.JumpMap = JumpMap
      if nil ~= MapId then
        Info.MapId = MapId
      end
      Info.MapSource = "manual"
    end
  end
  if nil ~= Row.ParentWorld then
    Info.ParentWorld = ToWorldId(Row.ParentWorld)
  end
  local Pos = {
    tonumber(Row.X),
    tonumber(Row.Y),
    tonumber(Row.Z)
  }
  if IsZeroTriple(Pos) then
    return
  end
  SetPos(Info, Pos, {
    tonumber(Row.Pitch) or 0,
    tonumber(Row.Yaw) or 0,
    tonumber(Row.Roll) or 0
  }, "manual")
end

local function BuildBasicInfo(ScenarioId, InstanceConfig, Graph, bReady)
  local Prototype, PrototypeType = GetPrototype(InstanceConfig)
  local ScenarioTypeText = tostring(InstanceConfig and InstanceConfig.ScenarioType)
  if nil ~= PrototypeType then
    ScenarioTypeText = string.format("%s(%s)", ScenarioTypeText, tostring(PrototypeType))
  end
  local ChapterText, ActText, SecText, CutText
  if not bReady then
    ChapterText, ActText, SecText, CutText = "\230\156\170\229\138\160\232\189\189", "\230\156\170\229\138\160\232\189\189", "\230\156\170\229\138\160\232\189\189", "\230\156\170\229\138\160\232\189\189"
  else
    local GraphConfig = Graph or {}
    ChapterText = FormatField(GraphConfig.Chapter or 0)
    ActText = FormatField(GraphConfig.Act)
    SecText = FormatField(GraphConfig.Section)
    CutText = FormatField(GraphConfig.Cut)
  end
  return string.format("\229\137\167\230\131\133\229\174\158\228\190\139ID:%s \229\137\167\230\131\133\229\142\159\229\158\139ID:%s \230\156\137\231\148\183\228\184\187\229\137\167\230\131\133:%s ScenarioType:%s\nChapter:%s Act:%s Sec:%s Cut:%s\nPosition:%s\nRotation:%s", tostring(ScenarioId), FormatField(InstanceConfig and InstanceConfig.TableId), FormatField(Prototype and Prototype.bExistMale), ScenarioTypeText, ChapterText, ActText, SecText, CutText, FormatVector(InstanceConfig and InstanceConfig.Position), FormatRotator(InstanceConfig and InstanceConfig.Rotation))
end

local function ApplyGraph(Entry)
  if nil == Entry or Entry.GraphReady then
    return
  end
  local InstanceConfig = InstanceRows[Entry.Id]
  local Graph = InstanceConfig and GetGraphConfig(InstanceConfig) or nil
  local Act = Graph and tonumber(Graph.Act) or nil
  local Section = Graph and tonumber(Graph.Section) or nil
  local ChapterNum = 0
  if nil ~= Graph then
    ChapterNum = tonumber(Graph.Chapter) or 0
  end
  Entry.Act = Act
  Entry.Section = Section
  Entry.ChapterNum = ChapterNum
  Entry.Chapter = Graph and FormatChapter(Act, Section, ChapterNum) or nil
  Entry.BasicInfo = BuildBasicInfo(Entry.Id, InstanceConfig, Graph, true)
  Entry.GraphReady = true
  ReadyCount = ReadyCount + 1
  local PlayType = InstanceConfig and PlayTypeName(InstanceConfig.ScenarioType) or Entry.PlayType
  if "C" == PlayType then
    local Curve = Graph and tonumber(Graph.CameraTransitionOutCurveID)
    Entry.HasOneShotOut = nil ~= Curve and 0 ~= Curve
  elseif "B" == PlayType then
    local Prototype = GetPrototype(InstanceConfig)
    Entry.HasOneShotOut = GraphHasOneShotOutNodes(Prototype and Prototype.NodeGraph)
  else
    Entry.HasOneShotOut = false
  end
  if InstanceConfig and "B" == PlayType then
    local Info = EnsureTaskInfo(Entry.Id)
    if Info.PosSource ~= "instance" then
      local Prototype = GetPrototype(InstanceConfig)
      local SequenceId = Graph and Graph.BSequenceId
      local Pos, Rot, Map, CameraSource, MapSource = GetSequenceCameraPos(SequenceId)
      local FillSource = MapSource or "sequence_track" == CameraSource and "sequence_track" or "sequence_camera"
      if Pos then
        SetPos(Info, Pos, Rot, CameraSource or "sequence_camera")
        Info.BSequenceId = SequenceId
        ApplySequenceCameraMap(Info, Map, FillSource)
      else
        if Map then
          FillMapIfEmpty(Info, Map, FillSource)
        end
        local GraphName = Prototype and Prototype.NodeGraph
        Pos, Rot = GetFirstShotTransform(GraphName)
        if Pos then
          SetPos(Info, Pos, Rot, "first_shot")
        end
      end
    end
  end
  ApplyManualOverride(Entry.Id)
  FillDefaultWorldForCInstancePos(Entry.Id, InstanceConfig)
end

local function BuildFromDataManager()
  Entries = {}
  EntryById = {}
  InstanceRows = {}
  TaskMap = {}
  ScenarioClass = {}
  TaskUICache = {}
  GraphConfigCache = {}
  OneShotOutNodeCache = {}
  HydratedPlayTypes = {}
  HydrateIndex = 1
  ReadyCount = 0
  MapDataTable = nil
  WorldMapIDsCache = {}
  FirstShotCache = {}
  if nil == SequenceConfigDT then
    SequenceConfigTried = false
  end
  SequenceLevelMapCache = {}
  LevelPathIndex = nil
  local InstanceTables = {}
  for _, TableType in ipairs(GetInstanceTableTypes()) do
    local InstanceTable = GetTable(TableType)
    if nil ~= InstanceTable then
      InstanceTables[#InstanceTables + 1] = InstanceTable
    end
  end
  if 0 == #InstanceTables then
    return false
  end
  ScanTaskTables()
  local NpcIndex = BuildConversationPosIndex()
  local Seen = {}
  local Index = 0
  local DefaultWorldCount = 0
  local DefaultWorldIds = {}
  for _, InstanceTable in ipairs(InstanceTables) do
    for Key, InstanceConfig in pairs(InstanceTable) do
      local ScenarioId = tonumber(InstanceConfig.ID or Key)
      if nil ~= ScenarioId and not Seen[ScenarioId] then
        Seen[ScenarioId] = true
        local Class = ScenarioClass[ScenarioId] or {}
        local TypeId = tonumber(Class.TypeId)
        Index = Index + 1
        local Entry = {
          Index = Index,
          Id = ScenarioId,
          TypeId = TypeId,
          TaskType = GetTaskTypeLabel(TypeId),
          Chapter = nil,
          ChapterNum = nil,
          Act = nil,
          Section = nil,
          GraphReady = false,
          PlayType = PlayTypeName(InstanceConfig.ScenarioType),
          Name = "",
          TOD = "",
          Level = "",
          Coord = "",
          Note = "",
          BasicInfo = BuildBasicInfo(ScenarioId, InstanceConfig, nil, false)
        }
        Entries[Index] = Entry
        EntryById[ScenarioId] = Entry
        InstanceRows[ScenarioId] = InstanceConfig
        FillInstanceTransform(ScenarioId, InstanceConfig)
        FillFallbackTransform(ScenarioId, InstanceConfig, NpcIndex)
        ApplyManualOverride(ScenarioId)
        if FillDefaultWorldForCInstancePos(ScenarioId, InstanceConfig) then
          DefaultWorldCount = DefaultWorldCount + 1
          DefaultWorldIds[#DefaultWorldIds + 1] = ScenarioId
        end
      end
    end
  end
  table.sort(Entries, function(Left, Right)
    return (Left.Id or 0) < (Right.Id or 0)
  end)
  for i = 1, #Entries do
    Entries[i].Index = i
  end
  if DefaultWorldCount > 0 then
    table.sort(DefaultWorldIds)
    _SP.Logger.Log(string.format("[DebugScenarioPlay] C\231\177\187\229\174\158\228\190\139\229\157\144\230\160\135\230\151\160\228\187\187\229\138\161\229\155\190\239\188\140\233\187\152\232\174\164\229\164\167\228\184\150\231\149\140 %d \230\157\161: %s", DefaultWorldCount, table.concat(DefaultWorldIds, ",")))
  end
  return #Entries > 0
end

function Catalog.EnsureBuilt()
  if Built then
    return
  end
  Built = true
  if BuildFromDataManager() then
    Source = "DataManager"
    return
  end
  Entries = {}
  TaskMap = {}
  Source = "empty"
end

function Catalog.HydratePlayType(PlayType)
  Catalog.EnsureBuilt()
  if nil == PlayType or "" == PlayType or HydratedPlayTypes[PlayType] then
    return
  end
  HydratedPlayTypes[PlayType] = true
  local Count = 0
  for i = 1, #Entries do
    if Entries[i].PlayType == PlayType then
      ApplyGraph(Entries[i])
      Count = Count + 1
    end
  end
  _SP.Logger.Log(string.format("[DebugScenarioPlay] \229\138\160\232\189\189 %s \231\177\187\229\185\149\232\138\130\239\188\140%d \230\157\161", tostring(PlayType), Count))
end

function Catalog.HydrateTaskType(TypeId)
  Catalog.EnsureBuilt()
  TypeId = tonumber(TypeId)
  if nil == TypeId then
    return
  end
  local Count = 0
  for i = 1, #Entries do
    local Entry = Entries[i]
    if tonumber(Entry.TypeId) == TypeId and not Entry.GraphReady then
      ApplyGraph(Entry)
      Count = Count + 1
    end
  end
  if Count > 0 then
    _SP.Logger.Log(string.format("[DebugScenarioPlay] \229\138\160\232\189\189\228\187\187\229\138\161\231\177\187\229\158\139 %s \231\154\132\229\185\149\232\138\130\239\188\140%d \230\157\161", tostring(TypeId), Count))
  end
end

function Catalog.HydrateEntry(ScenarioId)
  Catalog.EnsureBuilt()
  local Entry = EntryById[tonumber(ScenarioId)]
  if nil == Entry then
    return nil
  end
  ApplyGraph(Entry)
  return Entry
end

function Catalog.HydrateBatch(Limit)
  Catalog.EnsureBuilt()
  Limit = tonumber(Limit) or 8
  local Did = 0
  while HydrateIndex <= #Entries and Limit > Did do
    local Entry = Entries[HydrateIndex]
    HydrateIndex = HydrateIndex + 1
    if nil ~= Entry and not Entry.GraphReady then
      ApplyGraph(Entry)
      Did = Did + 1
    end
  end
  return Catalog.IsHydrated()
end

function Catalog.IsHydrated()
  Catalog.EnsureBuilt()
  return 0 == #Entries or ReadyCount >= #Entries
end

function Catalog.GetHydrateProgress()
  Catalog.EnsureBuilt()
  return ReadyCount, #Entries
end

function Catalog.GetEntries()
  Catalog.EnsureBuilt()
  return Entries
end

function Catalog.GetTaskInfo(ScenarioId)
  Catalog.EnsureBuilt()
  return TaskMap[tonumber(ScenarioId)]
end

function Catalog.GetGraphConfigById(ScenarioId)
  Catalog.EnsureBuilt()
  local InstanceConfig = InstanceRows[tonumber(ScenarioId)]
  return InstanceConfig and GetGraphConfig(InstanceConfig) or nil
end

function Catalog.HasTODConfiguredById(ScenarioId)
  Catalog.EnsureBuilt()
  local InstanceConfig = InstanceRows[tonumber(ScenarioId)]
  if nil == InstanceConfig then
    return false
  end
  local Graph = GetGraphConfig(InstanceConfig)
  local ExitTODPresetID = Graph and tonumber(Graph.ExitTODPresetID)
  if nil ~= ExitTODPresetID and ExitTODPresetID > 0 then
    return true
  end
  local Prototype = GetPrototype(InstanceConfig)
  local GraphName = Prototype and Prototype.NodeGraph
  if nil == GraphName or "" == GraphName then
    return false
  end
  for _, Suffix in ipairs({"", "_H"}) do
    local Contents = GetTable(GraphName .. "_NodeContentTable" .. Suffix)
    if nil ~= Contents then
      for _, Content in pairs(Contents) do
        local PresetID = Content and tonumber(Content.TODPresetID)
        if nil ~= PresetID and PresetID > 0 then
          return true
        end
      end
    end
  end
  return false
end

function Catalog.HasOneShotOutById(ScenarioId)
  Catalog.EnsureBuilt()
  local Entry = EntryById[tonumber(ScenarioId)]
  if Entry and Entry.GraphReady then
    return Entry.HasOneShotOut == true
  end
  local InstanceConfig = InstanceRows[tonumber(ScenarioId)]
  if nil == InstanceConfig then
    return false
  end
  local PlayType = PlayTypeName(InstanceConfig.ScenarioType)
  if "C" == PlayType then
    local Graph = GetGraphConfig(InstanceConfig)
    local Curve = Graph and tonumber(Graph.CameraTransitionOutCurveID)
    return nil ~= Curve and 0 ~= Curve
  end
  if "B" == PlayType then
    local Prototype = GetPrototype(InstanceConfig)
    return GraphHasOneShotOutNodes(Prototype and Prototype.NodeGraph)
  end
  return false
end

function Catalog.GetSource()
  Catalog.EnsureBuilt()
  return Source
end

return Catalog
