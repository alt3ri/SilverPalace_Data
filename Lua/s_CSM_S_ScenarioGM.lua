local s_CSM_S_ScenarioGM = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local ScenarioInstanceTableTypeList = {
  _SP.DataManager.DBConfig.TableType.C_ScenarioInstanceTable,
  _SP.DataManager.DBConfig.TableType.C_ScenarioInstanceTable_D,
  _SP.DataManager.DBConfig.TableType.C_ScenarioInstanceTable_D_Task,
  _SP.DataManager.DBConfig.TableType.C_ScenarioInstanceTable_E1,
  _SP.DataManager.DBConfig.TableType.C_ScenarioInstanceTable_F
}
local ScenarioType2TableName = {
  [_SP.DataManager.DataEnumTypeConfig.ScenarioType.A] = _SP.DataManager.DBConfig.TableType.C_AScenarioTable,
  [_SP.DataManager.DataEnumTypeConfig.ScenarioType.B] = _SP.DataManager.DBConfig.TableType.C_BScenarioTable,
  [_SP.DataManager.DataEnumTypeConfig.ScenarioType.C] = _SP.DataManager.DBConfig.TableType.C_CScenarioTable,
  [_SP.DataManager.DataEnumTypeConfig.ScenarioType.D] = _SP.DataManager.DBConfig.TableType.C_DScenarioTable,
  [_SP.DataManager.DataEnumTypeConfig.ScenarioType.F] = _SP.DataManager.DBConfig.TableType.C_FScenarioTable,
  [_SP.DataManager.DataEnumTypeConfig.ScenarioType.E1] = _SP.DataManager.DBConfig.TableType.C_E1ScenarioTable,
  [_SP.DataManager.DataEnumTypeConfig.ScenarioType.G] = _SP.DataManager.DBConfig.TableType.C_GScenarioTable
}
local DEBUG_PANEL_CONTROLLER_PATH = "Module/CommonSubModule/SubModule_GM/Controller/c_UMG_Common_DebugPanel"
local TASK_SYSTEM_CONFIG_PATH = "Module/CommonSubModule/SubModule_TaskSystem/SMC_Common_TaskSystem"
local ScenarioIDChildIndex = 2
local TaskTableTypeList = {
  {
    Name = "QuestMain",
    List = _SP.DataManager.DBConfig.TableType.P_TasksList_QuestMain,
    Steps = _SP.DataManager.DBConfig.TableType.P_TaskSteps_QuestMain,
    Actions = _SP.DataManager.DBConfig.TableType.P_TaskActions_QuestMain
  },
  {
    Name = "POIQuest",
    List = _SP.DataManager.DBConfig.TableType.P_TasksList_POIQuest,
    Steps = _SP.DataManager.DBConfig.TableType.P_TaskSteps_POIQuest,
    Actions = _SP.DataManager.DBConfig.TableType.P_TaskActions_POIQuest
  },
  {
    Name = "Wanted",
    List = _SP.DataManager.DBConfig.TableType.P_TasksList_Wanted,
    Steps = _SP.DataManager.DBConfig.TableType.P_TaskSteps_Wanted,
    Actions = _SP.DataManager.DBConfig.TableType.P_TaskActions_Wanted
  },
  {
    Name = "DailyTask",
    List = _SP.DataManager.DBConfig.TableType.P_TasksList_DailyTask,
    Steps = _SP.DataManager.DBConfig.TableType.P_TaskSteps_DailyTask,
    Actions = _SP.DataManager.DBConfig.TableType.P_TaskActions_DailyTask
  }
}
local ScenarioActionRole = {Play = 1, Listen = 2}
local ScenarioActionRoleText = {
  [ScenarioActionRole.Play] = "\230\146\173\230\148\190",
  [ScenarioActionRole.Listen] = "\231\155\145\229\144\172"
}
local ScenarioActionTypeMap = {
  [11] = {
    Role = ScenarioActionRole.Play,
    Params = {1}
  },
  [29] = {
    Role = ScenarioActionRole.Play,
    Params = {1}
  },
  [34] = {
    Role = ScenarioActionRole.Play,
    Params = {1}
  },
  [101] = {
    Role = ScenarioActionRole.Play,
    Params = {1}
  },
  [102] = {
    Role = ScenarioActionRole.Play,
    Params = {1}
  },
  [103] = {
    Role = ScenarioActionRole.Play,
    Params = {2}
  },
  [104] = {
    Role = ScenarioActionRole.Play,
    Params = {2}
  },
  [12] = {
    Role = ScenarioActionRole.Listen,
    Params = {1}
  },
  [25] = {
    Role = ScenarioActionRole.Listen,
    Params = {1}
  },
  [53] = {
    Role = ScenarioActionRole.Listen,
    Params = {1}
  },
  [1008] = {
    Role = ScenarioActionRole.Listen,
    Params = {1}
  },
  [1009] = {
    Role = ScenarioActionRole.Listen,
    Params = {1}
  },
  [1034] = {
    Role = ScenarioActionRole.Listen,
    Params = {1}
  }
}
local MapJumpActionParamMap = {
  [1002] = 1,
  [1007] = 1,
  [1021] = 1
}
local TeleportActionParamMap = {
  [10] = 1,
  [1016] = 1,
  [1017] = 1
}
local TransmitToSubLevelActionType = 1016
local OtherMapActionParamMap = {
  [42] = 1,
  [43] = 1,
  [1006] = 1,
  [1009] = 2
}
local WORLD_MAP_DISPLAY_MAX = 5

function s_CSM_S_ScenarioGM:OnConstruct(waitingList)
end

function s_CSM_S_ScenarioGM:OnInitialize(waitingList)
end

function s_CSM_S_ScenarioGM:OnInitializeNetworkData(waitingList)
end

function s_CSM_S_ScenarioGM:OnActive()
end

function s_CSM_S_ScenarioGM:OnClear(waitingList)
end

function s_CSM_S_ScenarioGM:OnUnInitialize()
end

function s_CSM_S_ScenarioGM:OnScenarioChapterInput(SelectedValue)
end

function s_CSM_S_ScenarioGM:OnScenarioActInput(Param1)
end

function s_CSM_S_ScenarioGM:GetDebugPanelItem(ItemTitle, ChildIndex)
  return nil
end

function s_CSM_S_ScenarioGM:GetDebugPanelValue(ItemTitle, ChildIndex)
  local ItemTable = self:GetDebugPanelItem(ItemTitle, ChildIndex)
  return ItemTable and ItemTable.params.value
end

function s_CSM_S_ScenarioGM:SetDebugPanelInputValue(ItemTitle, ChildIndex, Value)
  local ItemTable = self:GetDebugPanelItem(ItemTitle, ChildIndex)
  if nil == ItemTable then
    return
  end
  ItemTable.params.value = Value
  local Widget = ItemTable.widget
  if Widget and Widget:IsValid() then
    local EditWidget = Widget.EditableText_Para
    if EditWidget and EditWidget:GetText() ~= Value then
      EditWidget:SetText(Value)
    end
  end
end

function s_CSM_S_ScenarioGM:GetPanelScenarioID()
  local ItemTable = self:GetDebugPanelItem(self.Key_Result, ScenarioIDChildIndex)
  local Widget = ItemTable and ItemTable.widget
  if nil == Widget or not Widget:IsValid() then
    return nil
  end
  local EditWidget = Widget.EditableText_Para
  local TypedID = EditWidget and tonumber(EditWidget:GetText())
  if TypedID then
    return TypedID
  end
  local ComboBox = Widget.ComboBox
  local SelectedOption = ComboBox and ComboBox:GetSelectedOption()
  return tonumber(SelectedOption)
end

function s_CSM_S_ScenarioGM:GetScenarioPrototype(PrototypeTableType, TableId)
  local PrototypeTable = _SP.DataManager:GetTable(PrototypeTableType)
  return PrototypeTable and PrototypeTable[TableId]
end

function s_CSM_S_ScenarioGM:GetScenarioGraphName(PrototypeTableType, TableId)
  local Prototype = self:GetScenarioPrototype(PrototypeTableType, TableId)
  return Prototype and Prototype.NodeGraph
end

function s_CSM_S_ScenarioGM:GetScenarioGraphConfig(GraphName)
  self.ScenarioGraphConfigCache = self.ScenarioGraphConfigCache or {}
  local CachedConfig = self.ScenarioGraphConfigCache[GraphName]
  if nil ~= CachedConfig then
    return CachedConfig or nil
  end
  local GraphConfig
  for _, GenderSuffix in ipairs({"", "_H"}) do
    local ConfigTable = _SP.DataManager:GetTable(GraphName .. "_InstanceConfig" .. GenderSuffix)
    local Config = ConfigTable and ConfigTable[1]
    if nil ~= Config then
      GraphConfig = Config
      break
    end
  end
  self.ScenarioGraphConfigCache[GraphName] = GraphConfig or false
  return GraphConfig
end

function s_CSM_S_ScenarioGM:GetScenarioGraphConfigByInstance(InstanceConfig)
  if nil == InstanceConfig then
    return nil
  end
  local PrototypeTableType = ScenarioType2TableName[InstanceConfig.ScenarioType]
  local GraphName = PrototypeTableType and self:GetScenarioGraphName(PrototypeTableType, InstanceConfig.TableId)
  return GraphName and self:GetScenarioGraphConfig(GraphName)
end

function s_CSM_S_ScenarioGM:GetScenarioIDsByChapterAct(Chapter, Act)
  local ScenarioIDs = {}
  local AddedScenarioIDs = {}
  for _, InstanceTableType in ipairs(ScenarioInstanceTableTypeList) do
    local InstanceTable = _SP.DataManager:GetTable(InstanceTableType)
    if nil ~= InstanceTable then
      for ScenarioInstanceID, InstanceConfig in pairs(InstanceTable) do
        local GraphConfig = self:GetScenarioGraphConfigByInstance(InstanceConfig)
        if GraphConfig and (nil == Chapter or (GraphConfig.Chapter or 0) == Chapter) and (nil == Act or GraphConfig.Act == Act) then
          local ScenarioID = InstanceConfig.ID or ScenarioInstanceID
          if not AddedScenarioIDs[ScenarioID] then
            AddedScenarioIDs[ScenarioID] = true
            table.insert(ScenarioIDs, ScenarioID)
          end
        end
      end
    end
  end
  table.sort(ScenarioIDs)
  return ScenarioIDs
end

function s_CSM_S_ScenarioGM:GetScenarioInstanceConfigByID(ScenarioID)
  if nil == ScenarioID then
    return nil
  end
  for _, InstanceTableType in ipairs(ScenarioInstanceTableTypeList) do
    local InstanceTable = _SP.DataManager:GetTable(InstanceTableType)
    if nil ~= InstanceTable then
      for ScenarioInstanceID, InstanceConfig in pairs(InstanceTable) do
        if (InstanceConfig.ID or ScenarioInstanceID) == ScenarioID then
          return InstanceConfig
        end
      end
    end
  end
  return nil
end

function s_CSM_S_ScenarioGM:FormatVector(Vec)
  if nil == Vec then
    return "\230\151\160"
  end
  return string.format("x:%s y:%s z:%s", tostring(Vec.x or Vec.X), tostring(Vec.y or Vec.Y), tostring(Vec.z or Vec.Z))
end

function s_CSM_S_ScenarioGM:FormatRotator(Rot)
  if nil == Rot then
    return "\230\151\160"
  end
  return string.format("pitch:%s yaw:%s roll:%s", tostring(Rot.pitch or Rot.Pitch), tostring(Rot.yaw or Rot.Yaw), tostring(Rot.roll or Rot.Roll))
end

function s_CSM_S_ScenarioGM:FormatField(Value)
  if nil == Value then
    return "\230\151\160"
  end
  return tostring(Value)
end

function s_CSM_S_ScenarioGM:SetPanelText(ItemTitle, Message)
end

function s_CSM_S_ScenarioGM:OnSearchScenario()
  local Chapter = tonumber(self:GetDebugPanelValue(self.Key_Chapter)) or 0
  local Act = tonumber(self:GetDebugPanelValue(self.Key_Act))
  if nil ~= Act and Act < 0 then
    Act = nil
  end
  local ScenarioIDs = self:GetScenarioIDsByChapterAct(Chapter, Act)
  local Elements = {}
  for _, ScenarioID in ipairs(ScenarioIDs) do
    Elements[#Elements + 1] = tostring(ScenarioID)
  end
  self.ScenarioIDComboxData.elements = Elements
  local ActText = Act and tostring(Act) or "\229\133\168\233\131\168"
  if #Elements > 0 then
    self:SetPanelText(self.Key_Feedback, string.format("\231\171\160:%s \229\185\149:%s \230\137\190\229\136\176 %d \230\157\161\229\137\167\230\131\133", Chapter, ActText, #Elements))
  else
    self:SetPanelText(self.Key_Feedback, string.format("\231\171\160:%s \229\185\149:%s \230\178\161\230\156\137\229\140\185\233\133\141\231\154\132\229\137\167\230\131\133", Chapter, ActText))
  end
end

function s_CSM_S_ScenarioGM:OnShowScenarioBasicInfo()
  local ScenarioID = self:GetPanelScenarioID()
  if nil == ScenarioID then
    self:SetPanelText(self.Key_BasicInfo, "\232\175\183\229\133\136\233\128\137\230\139\169\230\136\150\232\190\147\229\133\165\229\137\167\230\131\133\229\174\158\228\190\139ID")
    return
  end
  local InstanceConfig = self:GetScenarioInstanceConfigByID(ScenarioID)
  if nil == InstanceConfig then
    self:SetPanelText(self.Key_BasicInfo, string.format("\229\137\167\230\131\133\229\174\158\228\190\139ID:%s \230\137\190\228\184\141\229\136\176 InstanceConfig", tostring(ScenarioID)))
    return
  end
  local PrototypeTableType = ScenarioType2TableName[InstanceConfig.ScenarioType]
  local ScenarioTypeText = tostring(InstanceConfig.ScenarioType)
  if PrototypeTableType then
    ScenarioTypeText = string.format("%s(%s)", ScenarioTypeText, tostring(PrototypeTableType))
  end
  local Prototype = PrototypeTableType and self:GetScenarioPrototype(PrototypeTableType, InstanceConfig.TableId)
  local ExistMaleText = self:FormatField(Prototype and Prototype.bExistMale)
  local GraphConfig = self:GetScenarioGraphConfigByInstance(InstanceConfig) or {}
  self:SetPanelText(self.Key_BasicInfo, string.format("\229\137\167\230\131\133\229\174\158\228\190\139ID:%s \229\137\167\230\131\133\229\142\159\229\158\139ID:%s \230\156\137\231\148\183\228\184\187\229\137\167\230\131\133:%s ScenarioType:%s \n Chapter:%s Act:%s Sec:%s Cut:%s \n Position:%s \n Rotation:%s", tostring(ScenarioID), self:FormatField(InstanceConfig.TableId), ExistMaleText, ScenarioTypeText, self:FormatField(GraphConfig.Chapter or 0), self:FormatField(GraphConfig.Act), self:FormatField(GraphConfig.Section), self:FormatField(GraphConfig.Cut), self:FormatVector(InstanceConfig.Position), self:FormatRotator(InstanceConfig.Rotation)))
end

function s_CSM_S_ScenarioGM:IsClientParamMatchScenario(ParamValue, ScenarioID)
  if nil == ParamValue then
    return false
  end
  local Text = tostring(ParamValue)
  if tonumber(Text) == ScenarioID then
    return true
  end
  for _, Separator in ipairs({",", "#"}) do
    for _, Piece in ipairs(_SP.SPUtil.split(Text, Separator)) do
      if tonumber(Piece) == ScenarioID then
        return true
      end
    end
  end
  return false
end

function s_CSM_S_ScenarioGM:GetActionTypeName(TargetType)
  if nil == TargetType then
    return "\230\151\160"
  end
  if nil == self.ActionTypeNameMap then
    self.ActionTypeNameMap = {}
    local TaskSystemConfig = require(TASK_SYSTEM_CONFIG_PATH)
    for TargetTypeKey, ScriptPath in pairs(TaskSystemConfig and TaskSystemConfig.ActionTypeMap or {}) do
      local PathParts = _SP.SPUtil.split(ScriptPath, "/")
      local FileName = PathParts[#PathParts] or ""
      FileName = FileName:gsub("^lt_Common_TaskSystem_Action_", "")
      FileName = FileName:gsub("^lt_Common_TS_ActionGroup_", "")
      self.ActionTypeNameMap[tonumber(TargetTypeKey)] = FileName
    end
  end
  return self.ActionTypeNameMap[tonumber(TargetType)] or tostring(TargetType)
end

function s_CSM_S_ScenarioGM:BuildTaskActionEntries(TaskConfig, StepTable, ActionTable)
  local Entries = {}
  for _, StepID in ipairs(TaskConfig.steps or {}) do
    local StepConfig = StepTable[StepID]
    if StepConfig then
      local ActionSlots = {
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
      for _, ActionSlot in ipairs(ActionSlots) do
        for _, ActionID in ipairs(ActionSlot[2] or {}) do
          local ActionConfig = ActionTable[ActionID]
          if ActionConfig then
            Entries[#Entries + 1] = {
              StepID = StepID,
              Slot = ActionSlot[1],
              ActionID = ActionID,
              ActionConfig = ActionConfig
            }
          end
        end
      end
    end
  end
  return Entries
end

function s_CSM_S_ScenarioGM:GetMapDataTable()
  if self.MapDataTable == nil then
    self.MapDataTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_MapDataTable) or false
  end
  if self.MapDataTable == false then
    return nil
  end
  return self.MapDataTable
end

function s_CSM_S_ScenarioGM:GetMapData(MapID)
  local MapDataTable = self:GetMapDataTable()
  local ID = tonumber(MapID)
  if nil == MapDataTable or nil == ID then
    return nil
  end
  return MapDataTable[ID]
end

function s_CSM_S_ScenarioGM:GetWorldName(WorldID)
  if self.WorldDataTable == nil then
    self.WorldDataTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_WorldData) or false
  end
  if self.WorldDataTable == false then
    return nil
  end
  local WorldConfig = self.WorldDataTable[tonumber(WorldID)]
  if nil == WorldConfig or nil == WorldConfig.NameID then
    return nil
  end
  if nil == _SP.MultiLanguageManager then
    return tostring(WorldConfig.NameID)
  end
  return _SP.MultiLanguageManager:GetLanguageTransData(WorldConfig.NameID)
end

function s_CSM_S_ScenarioGM:GetMapDataDiagnostic()
  if self.MapDataDiagnostic ~= nil then
    return self.MapDataDiagnostic
  end
  local Diagnostic = {RowCount = 0, WorldIDSetCount = 0}
  local MapDataTable = self:GetMapDataTable()
  if nil ~= MapDataTable then
    for _, MapData in pairs(MapDataTable) do
      Diagnostic.RowCount = Diagnostic.RowCount + 1
      if nil ~= tonumber(MapData.WorldID) then
        Diagnostic.WorldIDSetCount = Diagnostic.WorldIDSetCount + 1
      end
    end
  end
  self.MapDataDiagnostic = Diagnostic
  return Diagnostic
end

function s_CSM_S_ScenarioGM:GetMapIDsByWorldID(WorldID)
  local ID = tonumber(WorldID)
  if nil == ID then
    return {}
  end
  self.WorldMapIDsCache = self.WorldMapIDsCache or {}
  if nil ~= self.WorldMapIDsCache[ID] then
    return self.WorldMapIDsCache[ID]
  end
  local MapIDs = {}
  local MapDataTable = self:GetMapDataTable()
  if nil ~= MapDataTable then
    for MapIDKey, MapData in pairs(MapDataTable) do
      if tonumber(MapData.WorldID) == ID then
        local MapID = tonumber(MapIDKey)
        if nil ~= MapID then
          MapIDs[#MapIDs + 1] = MapID
        end
      end
    end
    if 0 == #MapIDs then
      local Base = ID * 1.0E9
      for MapIDKey in pairs(MapDataTable) do
        local MapID = tonumber(MapIDKey)
        if nil ~= MapID and Base <= MapID and MapID < Base + 1.0E9 then
          MapIDs[#MapIDs + 1] = MapID
        end
      end
    end
    table.sort(MapIDs)
  end
  self.WorldMapIDsCache[ID] = MapIDs
  return MapIDs
end

function s_CSM_S_ScenarioGM:FormatMapBrief(MapID)
  local MapData = self:GetMapData(MapID)
  local LevelPath = MapData and MapData.LevelPath
  if nil ~= LevelPath and "" ~= LevelPath then
    return string.format("MapID=%s(LevelPath=%s)", tostring(MapID), tostring(LevelPath))
  end
  return string.format("MapID=%s", tostring(MapID))
end

function s_CSM_S_ScenarioGM:FormatWorldID(WorldID, bWithMaps)
  local Parts = {
    string.format("WorldID=%s", tostring(WorldID))
  }
  local WorldName = self:GetWorldName(WorldID)
  if nil ~= WorldName and "" ~= WorldName then
    Parts[#Parts + 1] = string.format("World=%s", tostring(WorldName))
  end
  if bWithMaps then
    local MapIDs = self:GetMapIDsByWorldID(WorldID)
    if 0 == #MapIDs then
      Parts[#Parts + 1] = string.format("(P_MapDataTable \230\159\165\228\184\141\229\136\176\232\175\165\228\184\150\231\149\140\231\154\132\229\156\176\229\155\190\239\188\154\229\133\177 %d \232\161\140\239\188\140\229\133\182\228\184\173 WorldID \229\136\151\230\156\137\229\128\188 %d \232\161\140)", self:GetMapDataDiagnostic().RowCount, self:GetMapDataDiagnostic().WorldIDSetCount)
    else
      Parts[#Parts + 1] = string.format("\229\155\190\230\149\176=%d", #MapIDs)
      local Shown = {}
      for Index, MapID in ipairs(MapIDs) do
        if Index > WORLD_MAP_DISPLAY_MAX then
          break
        end
        Shown[#Shown + 1] = self:FormatMapBrief(MapID)
      end
      Parts[#Parts + 1] = table.concat(Shown, " | ")
      if #MapIDs > WORLD_MAP_DISPLAY_MAX then
        Parts[#Parts + 1] = string.format("\226\128\166(\232\191\152\230\156\137%d\229\188\160)", #MapIDs - WORLD_MAP_DISPLAY_MAX)
      end
    end
  end
  return table.concat(Parts, " ")
end

function s_CSM_S_ScenarioGM:FormatMapID(IDValue, bJumpTarget)
  local ID = tonumber(IDValue)
  if nil == ID or ID <= 0 then
    return "\230\151\160"
  end
  local MapData = self:GetMapData(ID)
  if nil == MapData then
    local Parts = {
      self:FormatWorldID(ID, true)
    }
    if nil == self:GetWorldName(ID) then
      Parts[#Parts + 1] = "(C_WorldData \233\135\140\230\178\161\230\156\137\232\175\165 WorldID \231\154\132\229\144\141\229\173\151)"
    end
    if bJumpTarget then
      Parts[#Parts + 1] = "\226\154\160 \232\191\153\230\152\175 WorldID \228\184\141\230\152\175 MapID\239\188\136\230\156\170\230\140\135\229\174\154\229\133\183\228\189\147\229\155\190\239\188\140\232\183\179\229\155\190\228\188\154\230\138\165 TargetMapData is nil\239\188\137"
    end
    return table.concat(Parts, " ")
  end
  local WorldID = tonumber(MapData.WorldID) or math.floor(ID / 1.0E9)
  local Parts = {
    string.format("MapID=%s WorldID=%s", tostring(ID), tostring(WorldID))
  }
  local WorldName = self:GetWorldName(WorldID)
  if nil ~= WorldName and "" ~= WorldName then
    Parts[#Parts + 1] = string.format("World=%s", tostring(WorldName))
  end
  if nil ~= MapData.LevelPath and "" ~= MapData.LevelPath then
    Parts[#Parts + 1] = string.format("LevelPath=%s", tostring(MapData.LevelPath))
  end
  return table.concat(Parts, " ")
end

function s_CSM_S_ScenarioGM:GetMapJumpTargetMapID(Entry)
  if nil == Entry then
    return nil
  end
  local ParamIndex = MapJumpActionParamMap[tonumber(Entry.ActionConfig.target_type)]
  if nil == ParamIndex then
    return nil
  end
  local MapID = tonumber(Entry.ActionConfig["client_param" .. ParamIndex])
  if nil == MapID or MapID <= 0 then
    return nil
  end
  return MapID
end

function s_CSM_S_ScenarioGM:GetTeleportTargetMapID(Entry)
  if nil == Entry then
    return nil
  end
  if tonumber(Entry.ActionConfig.target_type) ~= TransmitToSubLevelActionType then
    return nil
  end
  local MapID = tonumber(Entry.ActionConfig["client_param" .. TeleportActionParamMap[TransmitToSubLevelActionType]])
  if nil == MapID or MapID <= 0 then
    return nil
  end
  return MapID
end

function s_CSM_S_ScenarioGM:ParseTriple(Value)
  if type(Value) == "table" then
    local First = tonumber(Value.x or Value.X or Value.pitch or Value.Pitch)
    local Second = tonumber(Value.y or Value.Y or Value.yaw or Value.Yaw)
    local Third = tonumber(Value.z or Value.Z or Value.roll or Value.Roll)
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

function s_CSM_S_ScenarioGM:IsZeroTriple(Triple)
  if nil == Triple then
    return true
  end
  return 0 == Triple[1] and 0 == Triple[2] and 0 == Triple[3]
end

function s_CSM_S_ScenarioGM:FormatMapJumpEntry(Entry, TaskID)
  if nil == Entry then
    return "\230\151\160"
  end
  local ActionText = self:FormatMapActionEntry(Entry, MapJumpActionParamMap, TaskID)
  local MapID = self:GetMapJumpTargetMapID(Entry)
  if nil == MapID then
    return ActionText
  end
  return string.format("%s \226\134\146 %s", ActionText, self:FormatMapID(MapID, true))
end

function s_CSM_S_ScenarioGM:FormatWorldIDList(WorldIDs, bWithMaps)
  if 0 == #WorldIDs then
    return "\230\151\160"
  end
  local Parts = {}
  for Index, WorldID in ipairs(WorldIDs) do
    Parts[#Parts + 1] = string.format("%d=%s", Index, self:FormatWorldID(WorldID, bWithMaps))
  end
  return table.concat(Parts, " | ")
end

function s_CSM_S_ScenarioGM:FormatMapActionEntry(Entry, ParamMap, TaskID)
  local ActionConfig = Entry.ActionConfig
  local ParamIndex = ParamMap[tonumber(ActionConfig.target_type)]
  return string.format("Task:%s Step:%s Action:%s(%s) %s(%s) client_param%d:%s", tostring(TaskID), tostring(Entry.StepID), tostring(Entry.ActionID), Entry.Slot, self:FormatField(ActionConfig.target_type), self:GetActionTypeName(ActionConfig.target_type), ParamIndex, tostring(ActionConfig["client_param" .. ParamIndex]))
end

function s_CSM_S_ScenarioGM:FormatMapActionEntryList(Entries, ParamMap, TaskID)
  if 0 == #Entries then
    return "\230\151\160"
  end
  local Parts = {}
  for Index, Entry in ipairs(Entries) do
    Parts[#Parts + 1] = string.format("%d=%s", Index, self:FormatMapActionEntry(Entry, ParamMap, TaskID))
  end
  return table.concat(Parts, " | ")
end

function s_CSM_S_ScenarioGM:FindScenarioTaskReferences(ScenarioID)
  local Lines = {}
  if nil == ScenarioID then
    return Lines
  end
  local References = {}
  for _, TaskTable in ipairs(TaskTableTypeList) do
    local TaskListTable = _SP.DataManager:GetTable(TaskTable.List)
    local StepTable = _SP.DataManager:GetTable(TaskTable.Steps)
    local ActionTable = _SP.DataManager:GetTable(TaskTable.Actions)
    if TaskListTable and StepTable and ActionTable then
      for TaskID, TaskConfig in pairs(TaskListTable) do
        local OrderedEntries = self:BuildTaskActionEntries(TaskConfig, StepTable, ActionTable)
        local OtherMapEntries = {}
        local TeleportEntries = {}
        for _, Entry in ipairs(OrderedEntries) do
          local TargetType = tonumber(Entry.ActionConfig.target_type)
          if OtherMapActionParamMap[TargetType] then
            OtherMapEntries[#OtherMapEntries + 1] = Entry
          elseif TeleportActionParamMap[TargetType] then
            TeleportEntries[#TeleportEntries + 1] = Entry
          end
        end
        local OtherMapText = self:FormatMapActionEntryList(OtherMapEntries, OtherMapActionParamMap, TaskID)
        local TeleportText = self:FormatMapActionEntryList(TeleportEntries, TeleportActionParamMap, TaskID)
        local TaskWorldIDs = {}
        local AddedWorldIDs = {}
        for _, Entry in ipairs(OrderedEntries) do
          local WorldID = tonumber(Entry.ActionConfig.MapID)
          if nil ~= WorldID and WorldID > 0 and not AddedWorldIDs[WorldID] then
            AddedWorldIDs[WorldID] = true
            TaskWorldIDs[#TaskWorldIDs + 1] = WorldID
          end
        end
        local TaskWorldText = self:FormatWorldIDList(TaskWorldIDs, true)
        local LastMapJump, LastTeleport
        for _, Entry in ipairs(OrderedEntries) do
          local TargetType = tonumber(Entry.ActionConfig.target_type)
          if MapJumpActionParamMap[TargetType] then
            LastMapJump = Entry
          end
          if TeleportActionParamMap[TargetType] then
            LastTeleport = Entry
          end
          local ActionConfig = Entry.ActionConfig
          local ScenarioAction = ScenarioActionTypeMap[TargetType]
          if ScenarioAction then
            for _, ParamIndex in ipairs(ScenarioAction.Params) do
              if self:IsClientParamMatchScenario(ActionConfig["client_param" .. ParamIndex], ScenarioID) then
                References[#References + 1] = {
                  Text = string.format("[%s][%s] Task:%s Step:%s Action:%s(%s) target_type:%s(%s) client_param%d:%s", TaskTable.Name, ScenarioActionRoleText[ScenarioAction.Role] or tostring(ScenarioAction.Role), tostring(TaskID), tostring(Entry.StepID), tostring(Entry.ActionID), Entry.Slot, self:FormatField(ActionConfig.target_type), self:GetActionTypeName(ActionConfig.target_type), ParamIndex, tostring(ActionConfig["client_param" .. ParamIndex])),
                  MapJumpText = self:FormatMapJumpEntry(LastMapJump, TaskID),
                  OtherMapText = OtherMapText,
                  TeleportText = TeleportText,
                  WorldText = self:FormatMapID(ActionConfig.MapID),
                  TaskWorldText = TaskWorldText,
                  JumpMapID = self:GetMapJumpTargetMapID(LastMapJump),
                  TeleportMapID = self:GetTeleportTargetMapID(LastTeleport),
                  WorldID = tonumber(ActionConfig.MapID),
                  TaskWorldIDs = TaskWorldIDs
                }
                break
              end
            end
          end
        end
      end
    end
  end
  table.sort(References, function(A, B)
    return A.Text < B.Text
  end)
  for _, Reference in ipairs(References) do
    Lines[#Lines + 1] = Reference.Text
    Lines[#Lines + 1] = "Action\230\137\128\229\177\158\228\184\150\231\149\140:" .. Reference.WorldText
    Lines[#Lines + 1] = "\228\187\187\229\138\161\229\134\133\228\184\150\231\149\140:" .. Reference.TaskWorldText
    Lines[#Lines + 1] = "\230\156\128\232\191\145\232\183\179\229\155\190:" .. Reference.MapJumpText
    Lines[#Lines + 1] = "\229\133\182\228\187\150\229\136\135\229\155\190:" .. Reference.OtherMapText
    Lines[#Lines + 1] = "\230\156\128\232\191\145\228\188\160\233\128\129:" .. Reference.TeleportText
  end
  return Lines, #References, References
end

function s_CSM_S_ScenarioGM:OnShowScenarioTaskInfo()
  local ScenarioID = self:GetPanelScenarioID()
  if nil == ScenarioID then
    self:SetPanelText(self.Key_TaskInfo, "\232\175\183\229\133\136\233\128\137\230\139\169\230\136\150\232\190\147\229\133\165\229\137\167\230\131\133\229\174\158\228\190\139ID")
    return
  end
  local Lines, ReferenceCount = self:FindScenarioTaskReferences(ScenarioID)
  if 0 == #Lines then
    self:SetPanelText(self.Key_TaskInfo, string.format("\229\137\167\230\131\133\229\174\158\228\190\139ID:%s \230\156\170\232\162\171\228\187\187\228\189\149\228\187\187\229\138\161 action \229\188\149\231\148\168", tostring(ScenarioID)))
    return
  end
  self:SetPanelText(self.Key_TaskInfo, string.format("\229\137\167\230\131\133\229\174\158\228\190\139ID:%s \229\133\177 %d \230\157\161\229\188\149\231\148\168", tostring(ScenarioID), ReferenceCount) .. "\n" .. table.concat(Lines, "\n"))
end

function s_CSM_S_ScenarioGM:IsValidMapID(MapID)
  return self:GetMapData(MapID) ~= nil
end

function s_CSM_S_ScenarioGM:GetFirstMapIDByWorldID(WorldID)
  local ID = tonumber(WorldID)
  if nil == ID or ID <= 0 then
    return nil
  end
  local MapIDs = self:GetMapIDsByWorldID(ID)
  return MapIDs[1]
end

function s_CSM_S_ScenarioGM:GetMapWorldID(MapID)
  local MapData = self:GetMapData(MapID)
  if nil == MapData then
    return nil
  end
  return tonumber(MapData.WorldID)
end

function s_CSM_S_ScenarioGM:GetCurrentWorldID(WorldRegionModule)
  if nil ~= WorldRegionModule and nil ~= WorldRegionModule.GetCurrentWorldID then
    local WorldID = tonumber(WorldRegionModule:GetCurrentWorldID())
    if nil ~= WorldID and WorldID > 0 then
      return WorldID
    end
  end
  local CurrentMapID = WorldRegionModule and tonumber(WorldRegionModule:GetCurrentMapID()) or nil
  return self:GetMapWorldID(CurrentMapID)
end

function s_CSM_S_ScenarioGM:GetScenarioSystem()
  local Manager = _SP.ModuleManager
  local CurrentModule = Manager and Manager.CurrentModule
  if nil == CurrentModule then
    return nil
  end
  local SubModules = CurrentModule.SubModules
  local ScenarioModule = SubModules and SubModules.ScenarioModule
  if nil == ScenarioModule and nil ~= CurrentModule.GetSubModule then
    ScenarioModule = CurrentModule:GetSubModule("ScenarioModule")
  end
  return ScenarioModule and ScenarioModule.SubSystems and ScenarioModule.SubSystems.ScenarioSys
end

function s_CSM_S_ScenarioGM:GetWorldRegionModule()
  local Manager = _SP.ModuleManager
  local CurrentModule = Manager and Manager.CurrentModule
  if nil == CurrentModule then
    return nil
  end
  local SubModules = CurrentModule.SubModules
  local WorldRegionModule = SubModules and SubModules.WorldRegionModule
  if nil == WorldRegionModule and nil ~= CurrentModule.GetSubModule then
    WorldRegionModule = CurrentModule:GetSubModule("WorldRegionModule")
  end
  return WorldRegionModule
end

function s_CSM_S_ScenarioGM:FindJumpTargetMapID(References)
  for _, Reference in ipairs(References) do
    if self:IsValidMapID(Reference.TeleportMapID) then
      return Reference.TeleportMapID, "\230\156\128\232\191\145\228\188\160\233\128\129"
    end
  end
  for _, Reference in ipairs(References) do
    if self:IsValidMapID(Reference.JumpMapID) then
      return Reference.JumpMapID, "\230\156\128\232\191\145\232\183\179\229\155\190"
    end
  end
  for _, Reference in ipairs(References) do
    local MapID = self:GetFirstMapIDByWorldID(Reference.WorldID)
    if nil ~= MapID then
      return MapID, "Action\230\137\128\229\177\158\228\184\150\231\149\140"
    end
  end
  for _, Reference in ipairs(References) do
    for _, WorldID in ipairs(Reference.TaskWorldIDs or {}) do
      local MapID = self:GetFirstMapIDByWorldID(WorldID)
      if nil ~= MapID then
        return MapID, string.format("\228\187\187\229\138\161\229\134\133\228\184\150\231\149\140(WorldID=%s)", tostring(WorldID))
      end
    end
  end
  return nil, nil
end

function s_CSM_S_ScenarioGM:IsInRealGameSession()
  local NetWork = _SP.NetWork
  return nil ~= NetWork and nil ~= NetWork.ConnectObj
end

function s_CSM_S_ScenarioGM:OnJumpToScenarioMap()
  local ScenarioID = self:GetPanelScenarioID()
  if nil == ScenarioID then
    self:SetPanelText(self.Key_JumpMap, "\232\175\183\229\133\136\233\128\137\230\139\169\230\136\150\232\190\147\229\133\165\229\137\167\230\131\133\229\174\158\228\190\139ID")
    return
  end
  local _, _, References = self:FindScenarioTaskReferences(ScenarioID)
  if nil == References or 0 == #References then
    self:SetPanelText(self.Key_JumpMap, string.format("\229\137\167\230\131\133\229\174\158\228\190\139ID:%s \230\156\170\232\162\171\228\187\187\228\189\149\228\187\187\229\138\161 action \229\188\149\231\148\168\239\188\140\230\151\160\230\179\149\231\161\174\229\174\154\231\155\174\230\160\135\229\156\176\229\155\190", tostring(ScenarioID)))
    return
  end
  local TargetMapID, Source = self:FindJumpTargetMapID(References)
  if nil == TargetMapID then
    self:SetPanelText(self.Key_JumpMap, string.format("\229\137\167\230\131\133\229\174\158\228\190\139ID:%s \230\156\170\230\137\190\229\136\176\231\155\174\230\160\135\229\156\176\229\155\190\239\188\136\230\156\128\232\191\145\228\188\160\233\128\129/\230\156\128\232\191\145\232\183\179\229\155\190/Action\230\137\128\229\177\158\228\184\150\231\149\140/\228\187\187\229\138\161\229\134\133\228\184\150\231\149\140 \233\131\189\230\178\161\230\156\137\229\143\175\231\148\168 MapID\239\188\137", tostring(ScenarioID)))
    return
  end
  local WorldRegionModule = self:GetWorldRegionModule()
  if nil == WorldRegionModule then
    self:SetPanelText(self.Key_JumpMap, "WorldRegionModule \228\184\186\231\169\186\239\188\140\230\151\160\230\179\149\232\183\179\229\155\190")
    return
  end
  local CurrentMapID = tonumber(WorldRegionModule:GetCurrentMapID())
  local CurrentWorldID = self:GetCurrentWorldID(WorldRegionModule)
  local TargetWorldID = self:GetMapWorldID(TargetMapID)
  if nil ~= CurrentWorldID and nil ~= TargetWorldID and CurrentWorldID == TargetWorldID or CurrentMapID == TargetMapID then
    self:SetPanelText(self.Key_JumpMap, string.format("\229\189\147\229\137\141\228\184\150\231\149\140\228\184\142\231\155\174\230\160\135\228\184\150\231\149\140\231\155\184\229\144\140\239\188\136\229\189\147\229\137\141 WorldID=%s\239\188\140\231\155\174\230\160\135 WorldID=%s\239\188\137\239\188\140\228\184\141\232\183\179\229\155\190\227\128\130\230\157\165\230\186\144:%s \231\155\174\230\160\135:%s", tostring(CurrentWorldID), tostring(TargetWorldID), Source, self:FormatMapID(TargetMapID)))
    return
  end
  if not self:IsInRealGameSession() then
    self:SetPanelText(self.Key_JumpMap, string.format("\228\184\141\229\156\168\229\174\158\230\156\186\230\184\184\230\136\143\228\184\173\239\188\140\230\151\160\230\179\149\232\183\179\229\155\190\227\128\130\231\155\174\230\160\135:%s\239\188\136\230\157\165\230\186\144:%s\239\188\137", self:FormatMapID(TargetMapID), tostring(Source)))
    return
  end
  WorldRegionModule:TravelToMap(TargetMapID)
  self:SetPanelText(self.Key_JumpMap, string.format("\232\183\179\229\155\190\228\184\173 \226\134\146 \230\157\165\230\186\144:%s \231\155\174\230\160\135:%s\239\188\136\229\189\147\229\137\141 MapID=%s\239\188\137", Source, self:FormatMapID(TargetMapID), tostring(CurrentMapID)))
end

function s_CSM_S_ScenarioGM:TeleportPlayerToPosition(Position, Rotation)
  local RoleManager = _SP.ModuleManager:GetSubModule("RoleManager")
  if nil == RoleManager then
    return false
  end
  local TargetRotation = Rotation or {
    0,
    0,
    0
  }
  local Transform = _SP.TypeConversion.NewTransform(_SP.BaseType.FVector:new(Position[1], Position[2], Position[3]), _SP.BaseType.FRotator:new(TargetRotation[1], TargetRotation[2], TargetRotation[3]))
  RoleManager:TeleportCurrentCharacter(Transform, true)
  return true
end

function s_CSM_S_ScenarioGM:TransmitByTransform(Position, Rotation)
  local TransmitModule = _SP.ModuleManager:GetSubModule("TransmitSystem")
  if nil == TransmitModule then
    return false
  end
  local TargetRotation = Rotation or {
    0,
    0,
    0
  }
  local Transform = _SP.TypeConversion.NewTransform(_SP.BaseType.FVector:new(Position[1], Position[2], Position[3]), _SP.BaseType.FRotator:new(TargetRotation[1], TargetRotation[2], TargetRotation[3]))
  TransmitModule:TransmitByTransform(Transform)
  return true
end

function s_CSM_S_ScenarioGM:OnTeleportToScenarioPosition()
  local ScenarioID = self:GetPanelScenarioID()
  if nil == ScenarioID then
    self:SetPanelText(self.Key_Teleport, "\232\175\183\229\133\136\233\128\137\230\139\169\230\136\150\232\190\147\229\133\165\229\137\167\230\131\133\229\174\158\228\190\139ID")
    return
  end
  local _, _, References = self:FindScenarioTaskReferences(ScenarioID)
  local InstanceConfig = self:GetScenarioInstanceConfigByID(ScenarioID)
  local Position = InstanceConfig and self:ParseTriple(InstanceConfig.Position) or nil
  local Rotation = InstanceConfig and self:ParseTriple(InstanceConfig.Rotation) or nil
  if self:IsZeroTriple(Position) then
    Position = nil
  end
  local SourceText = string.format("\229\137\167\230\131\133\229\174\158\228\190\139 Position:%s Rotation:%s", self:FormatVector(InstanceConfig and InstanceConfig.Position), self:FormatRotator(InstanceConfig and InstanceConfig.Rotation))
  local TargetMapID, MapSource = self:FindJumpTargetMapID(References)
  local WorldRegionModule = self:GetWorldRegionModule()
  local CurrentMapID = WorldRegionModule and tonumber(WorldRegionModule:GetCurrentMapID()) or nil
  local CurrentWorldID = self:GetCurrentWorldID(WorldRegionModule)
  local TargetWorldID = self:GetMapWorldID(TargetMapID)
  if nil ~= TargetWorldID and nil ~= CurrentWorldID and CurrentWorldID ~= TargetWorldID then
    self:SetPanelText(self.Key_Teleport, string.format("\229\189\147\229\137\141\228\184\150\231\149\140\228\184\142\228\188\160\233\128\129\231\155\174\230\160\135\228\184\150\231\149\140\228\184\141\229\144\140\239\188\136\229\189\147\229\137\141 WorldID=%s MapID=%s\239\188\140\231\155\174\230\160\135 WorldID=%s MapID=%s\239\188\140\230\157\165\230\186\144:%s\239\188\137\239\188\140\232\175\183\229\133\136\232\183\179\229\155\190%s\228\188\160\233\128\129\228\189\141\231\189\174\230\157\165\230\186\144:%s", tostring(CurrentWorldID), tostring(CurrentMapID), tostring(TargetWorldID), self:FormatMapID(TargetMapID), tostring(MapSource), "\n", SourceText))
    return
  end
  if nil == Position then
    self:SetPanelText(self.Key_Teleport, string.format("\229\137\167\230\131\133\229\174\158\228\190\139ID:%s \230\156\170\230\137\190\229\136\176\229\143\175\231\148\168\231\154\132\228\188\160\233\128\129\228\189\141\231\189\174\239\188\136\229\137\167\230\131\133\229\174\158\228\190\139 Position \228\184\186\231\169\186\230\136\150\228\184\186 (0,0,0)\239\188\137", tostring(ScenarioID)))
    return
  end
  if not self:TransmitByTransform(Position, Rotation) then
    self:SetPanelText(self.Key_Teleport, "RoleManager \228\184\186\231\169\186\239\188\140\230\151\160\230\179\149\228\188\160\233\128\129")
    return
  end
  local RotationText = "\230\151\160"
  if nil ~= Rotation then
    RotationText = string.format("pitch:%s yaw:%s roll:%s", tostring(Rotation[1]), tostring(Rotation[2]), tostring(Rotation[3]))
  end
  self:SetPanelText(self.Key_Teleport, string.format("\229\183\178\228\188\160\233\128\129 \226\134\146 \228\189\141\231\189\174:x:%s y:%s z:%s \230\151\139\232\189\172:%s \230\157\165\230\186\144:%s", tostring(Position[1]), tostring(Position[2]), tostring(Position[3]), RotationText, SourceText))
end

function s_CSM_S_ScenarioGM:OnPlayScenario()
  local ScenarioID = self:GetPanelScenarioID()
  if nil == ScenarioID then
    self:SetPanelText(self.Key_Play, "\232\175\183\229\133\136\233\128\137\230\139\169\230\136\150\232\190\147\229\133\165\229\137\167\230\131\133\229\174\158\228\190\139ID")
    return
  end
  local ScenarioSys = self:GetScenarioSystem()
  if nil == ScenarioSys then
    self:SetPanelText(self.Key_Play, "ScenarioSys \228\184\186\231\169\186\239\188\140\230\151\160\230\179\149\230\146\173\230\148\190\229\137\167\230\131\133")
    return
  end
  local PlayerParams = ScenarioSys:GetPlayerParams()
  PlayerParams.ScenarioInstanceIDs = {ScenarioID}
  PlayerParams.PlayReason = "s_CSM_S_ScenarioGM:OnPlayScenario"
  ScenarioSys:ControllerPlay(PlayerParams)
  self:SetPanelText(self.Key_Play, string.format("\229\183\178\232\175\183\230\177\130\230\146\173\230\148\190\229\137\167\230\131\133\229\174\158\228\190\139ID:%s", tostring(ScenarioID)))
end

function s_CSM_S_ScenarioGM:GetPlayScenarioFunctionType()
  local EnumConfig = _SP.DataManager and _SP.DataManager.DataEnumTypeConfig
  local FunctionTypeTable = EnumConfig and EnumConfig.NormalConversationFunctionType
  return tonumber(FunctionTypeTable and FunctionTypeTable.PlayScenario) or 2
end

function s_CSM_S_ScenarioGM:GetConversationNPCType()
  local EnumConfig = _SP.DataManager and _SP.DataManager.DataEnumTypeConfig
  local NPCTypeTable = EnumConfig and EnumConfig.FunctionalNPCType
  return tonumber(NPCTypeTable and NPCTypeTable.NormalConversationNPC) or 102
end

function s_CSM_S_ScenarioGM:GetConversationNPCTable()
  local TableType = _SP.DataManager.DBConfig.TableType
  local NPCTable = _SP.DataManager:GetTable(TableType.C_NormalConversationNPCTable_QD)
  if nil ~= NPCTable and nil ~= next(NPCTable) then
    return NPCTable
  end
  return _SP.DataManager:GetTable(TableType.C_NormalConversationNPCTable)
end

function s_CSM_S_ScenarioGM:FindConversationNPCsByScenario(ScenarioID)
  local Rows = {}
  if nil == ScenarioID then
    return Rows
  end
  local NPCTable = self:GetConversationNPCTable()
  if nil == NPCTable then
    return Rows
  end
  local PlayScenarioFunctionType = self:GetPlayScenarioFunctionType()
  for _, Row in pairs(NPCTable) do
    if tonumber(Row.FunctionType1) == PlayScenarioFunctionType then
      local ScenarioIDs = {}
      local bMatch = false
      for _, Param in ipairs(Row.Param11 or {}) do
        local ID = tonumber(Param)
        if nil ~= ID and ID > 0 then
          ScenarioIDs[#ScenarioIDs + 1] = ID
          if nil ~= ScenarioID and ID == ScenarioID then
            bMatch = true
          end
        end
      end
      if bMatch and #ScenarioIDs > 0 then
        Rows[#Rows + 1] = {Row = Row, ScenarioIDs = ScenarioIDs}
      end
    end
  end
  table.sort(Rows, function(A, B)
    return (tonumber(A.Row.ID) or 0) < (tonumber(B.Row.ID) or 0)
  end)
  return Rows
end

function s_CSM_S_ScenarioGM:OnShowScenarioConversationNPC()
  local ScenarioID = self:GetPanelScenarioID()
  if nil == ScenarioID then
    self:SetPanelText(self.Key_ConversationNPC, "\232\175\183\229\133\136\233\128\137\230\139\169\230\136\150\232\190\147\229\133\165\229\137\167\230\131\133\229\174\158\228\190\139ID")
    return
  end
  local Rows = self:FindConversationNPCsByScenario(ScenarioID)
  if 0 == #Rows then
    self:SetPanelText(self.Key_ConversationNPC, string.format("\229\137\167\230\131\133\229\174\158\228\190\139ID:%s \230\178\161\230\156\137\229\175\185\229\186\148\231\154\132\228\186\164\228\186\146NPC", tostring(ScenarioID)))
    return
  end
  local Lines = {}
  for Index, Info in ipairs(Rows) do
    Lines[#Lines + 1] = string.format("%d=TemplateID:%s \228\186\164\228\186\146\231\137\169\229\174\158\228\190\139ID:%s NPCInfoID:%s \229\137\167\230\131\133\229\174\158\228\190\139ID:%s", Index, self:FormatField(Info.Row.ID), self:FormatField(Info.Row.InteractingEntityID), self:FormatField(Info.Row.NPCInfoID), table.concat(Info.ScenarioIDs, ","))
  end
  self:SetPanelText(self.Key_ConversationNPC, string.format("\229\137\167\230\131\133\229\174\158\228\190\139ID:%s \229\133\177 %d \230\157\161\228\186\164\228\186\146NPC", tostring(ScenarioID), #Rows) .. "\n" .. table.concat(Lines, "\n"))
end

function s_CSM_S_ScenarioGM:MakeDebugFunctionalNPCID()
  self.DebugFunctionalNPCIDSeq = (self.DebugFunctionalNPCIDSeq or 0) + 1
  return -self.DebugFunctionalNPCIDSeq
end

function s_CSM_S_ScenarioGM:SpawnFunctionalNPCNearPlayer(Row, ID)
  local CurrentModule = _SP.ModuleManager and _SP.ModuleManager.CurrentModule
  local RoleManager = CurrentModule and CurrentModule:GetSubModule("RoleManager")
  local FunctionalNPCModule = CurrentModule and CurrentModule:GetSubModule("FunctionalNPCModule")
  if nil == RoleManager or nil == FunctionalNPCModule then
    return false
  end
  local FunctionalNPCSystem = FunctionalNPCModule:GetSubModuleSystem("FunctionalNPC")
  if nil == FunctionalNPCSystem then
    return false
  end
  local X, Y, Z = RoleManager:GetCurrentCharacterFeetLocation()
  local FootLocation = _SP.TypeConversion.toUEVector(_SP.BaseType.FVector:new(X, Y, Z))
  local PlayerRot = RoleManager:GetCharacterTransform().Rotation:ToRotator()
  local SpawnLocation = FootLocation + PlayerRot:GetForwardVector() * 200
  SpawnLocation = _SP.BaseType.FVector:new(SpawnLocation.X, SpawnLocation.Y, SpawnLocation.Z)
  local SpawnRot = _SP.BaseType.FRotator:new(PlayerRot.Pitch, PlayerRot.Yaw + 180, PlayerRot.Roll)
  local NPCData = {}
  NPCData.TemplateID = tonumber(Row.ID)
  NPCData.ID = ID
  NPCData.StartState = 0
  NPCData.Position = SpawnLocation
  NPCData.Rotation = SpawnRot
  NPCData.Type = self:GetConversationNPCType()
  NPCData.NPCInfoID = tonumber(Row.NPCInfoID) or 0
  FunctionalNPCSystem.ExtraFunctionalNPCList[ID] = NPCData
  FunctionalNPCSystem:UpdateInstanceStateCache(ID, UE.ESPLEInstancesState.Load)
  FunctionalNPCSystem:HandleSingleInstanceStateChange(UE.ESPLEInstancesState.Load, NPCData, false)
  FunctionalNPCSystem:UpdateInstanceStateCache(ID, UE.ESPLEInstancesState.Active)
  FunctionalNPCSystem:HandleSingleInstanceStateChange(UE.ESPLEInstancesState.Active, NPCData, false)
  return true
end

function s_CSM_S_ScenarioGM:OnCreateScenarioConversationNPC()
  local ScenarioID = self:GetPanelScenarioID()
  if nil == ScenarioID then
    self:SetPanelText(self.Key_CreateNPC, "\232\175\183\229\133\136\233\128\137\230\139\169\230\136\150\232\190\147\229\133\165\229\137\167\230\131\133\229\174\158\228\190\139ID")
    return
  end
  local Rows = self:FindConversationNPCsByScenario(ScenarioID)
  if 0 == #Rows then
    self:SetPanelText(self.Key_CreateNPC, string.format("\229\137\167\230\131\133\229\174\158\228\190\139ID:%s \230\178\161\230\156\137 FunctionType1 = PlayScenario \231\154\132\228\186\164\228\186\146NPC", tostring(ScenarioID)))
    return
  end
  local Info = Rows[1]
  local ID = self:MakeDebugFunctionalNPCID()
  if not self:SpawnFunctionalNPCNearPlayer(Info.Row, ID) then
    self:SetPanelText(self.Key_CreateNPC, "\229\136\155\229\187\186\229\164\177\232\180\165\239\188\154RoleManager / FunctionalNPCModule \228\184\141\229\143\175\231\148\168")
    return
  end
  local MoreText = ""
  if #Rows > 1 then
    MoreText = string.format("\239\188\136\229\140\185\233\133\141 %d \230\157\161\239\188\140\231\148\168\231\172\172\228\184\128\230\157\161\239\188\137", #Rows)
  end
  self:SetPanelText(self.Key_CreateNPC, string.format("\229\183\178\229\136\155\229\187\186\228\186\164\228\186\146NPC \226\134\146 \229\174\158\228\190\139ID:%s TemplateID:%s \228\186\164\228\186\146\231\137\169\229\174\158\228\190\139ID:%s \229\137\167\230\131\133\229\174\158\228\190\139ID:%s%s", tostring(ID), self:FormatField(Info.Row.ID), self:FormatField(Info.Row.InteractingEntityID), table.concat(Info.ScenarioIDs, ","), MoreText))
end

function s_CSM_S_ScenarioGM:OnSelectScenario(SelectedValue)
  if type(SelectedValue) ~= "string" or "" == SelectedValue or "options" == SelectedValue then
    return
  end
  local ItemTable = self:GetDebugPanelItem(self.Key_Result, ScenarioIDChildIndex)
  local Widget = ItemTable and ItemTable.widget
  local EditWidget = Widget and Widget.EditableText_Para
  if EditWidget and EditWidget:HasAnyUserFocus() then
    return
  end
  self:SetDebugPanelInputValue(self.Key_Result, ScenarioIDChildIndex, SelectedValue)
end

return s_CSM_S_ScenarioGM
