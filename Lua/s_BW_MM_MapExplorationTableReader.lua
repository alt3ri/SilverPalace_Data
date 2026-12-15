local s_BW_MM_MapExplorationTableReader = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

local function CompareRegisterType(LeftItem, RightItem)
  if LeftItem.sortIndex ~= RightItem.sortIndex then
    return LeftItem.sortIndex < RightItem.sortIndex
  end
  return LeftItem.type > RightItem.type
end

function s_BW_MM_MapExplorationTableReader:OnConstruct()
end

function s_BW_MM_MapExplorationTableReader:OnInitialize()
end

function s_BW_MM_MapExplorationTableReader:OnUnInitialize()
end

function s_BW_MM_MapExplorationTableReader:GetRegionSequenceTableByID(SubRegionID, SequenceID)
  self.P_RegionSequenceTable = self:GetSubRegionSequenceConfigTableByID(SubRegionID, SequenceID)
  return self.P_RegionSequenceTable or nil
end

function s_BW_MM_MapExplorationTableReader:GetRegionRewardTable()
  self.P_RegionRewardTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_RegionRewardTable)
  return self.P_RegionRewardTable
end

function s_BW_MM_MapExplorationTableReader:GetRegionRewardTableByID(RewardID)
  self.P_RegionRewardTable = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_RegionRewardTable, RewardID)
  return self.P_RegionRewardTable or nil
end

function s_BW_MM_MapExplorationTableReader:GetSubRegionRewardThresholds(SubRegionID)
  local thresholds = {}
  if not SubRegionID then
    return thresholds
  end
  local subRegionReward = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_RegionRewardTable, SubRegionID)
  if not subRegionReward or not subRegionReward.Reward then
    return thresholds
  end
  for _, rewardID in ipairs(subRegionReward.Reward) do
    local rewardData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_RegionRewardDataTable, rewardID)
    if rewardData and rewardData.PrograssValue then
      thresholds[#thresholds + 1] = rewardData.PrograssValue
    end
  end
  return thresholds
end

function s_BW_MM_MapExplorationTableReader:GetRegionTable()
  self.P_RegionTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_RegionTable)
  return self.P_RegionTable or nil
end

function s_BW_MM_MapExplorationTableReader:GetRegionTableByID(RegionID)
  self.P_RegionTable = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_RegionTable, RegionID)
  return self.P_RegionTable or nil
end

function s_BW_MM_MapExplorationTableReader:GetRegionProgressTableByID(RegionID)
  self.P_RegionTable = self:GetSubRegionConfigTableByID(RegionID)
  return self.P_RegionTable or nil
end

function s_BW_MM_MapExplorationTableReader:GetRegionIDBySubRegionID(SubRegionID)
  local P_RegionTable = self:GetRegionTable()
  if not P_RegionTable then
    return nil
  end
  for _, RegionTable in pairs(P_RegionTable) do
    for _, Id in pairs(RegionTable.SubRegionID) do
      if Id == SubRegionID then
        return RegionTable.ID
      end
    end
  end
  return nil
end

function s_BW_MM_MapExplorationTableReader:GetSubRegionTable()
  self.P_SubRegionTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_SubRegionTable)
  return self.P_SubRegionTable or nil
end

function s_BW_MM_MapExplorationTableReader:GetSubRegionTableByID(RegionID)
  self.P_SubRegionTable = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_SubRegionTable, RegionID)
  return self.P_SubRegionTable or nil
end

function s_BW_MM_MapExplorationTableReader:GetSubRegionTotalSequences(SubRegionID)
  local P_RegionProgressTable = self:GetSubRegionConfigTableByID(SubRegionID)
  if not P_RegionProgressTable then
    return nil
  end
  if not P_RegionProgressTable.SequenceID then
    return nil
  end
  return P_RegionProgressTable.SequenceID
end

function s_BW_MM_MapExplorationTableReader:GetParamNeedNum(SubRegionID, SequenceID)
  local sequenceTable = self:GetSubRegionSequenceConfigTableByID(SubRegionID, SequenceID)
  if not sequenceTable then
    return 0
  end
  return sequenceTable.ParamNum
end

function s_BW_MM_MapExplorationTableReader:GetRegionProgressTypeRegistTableByID(ID)
  self.P_RegionProgressTypeRegistTable = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_RegionProgressTypeRegistTable, ID)
  return self.P_RegionProgressTypeRegistTable or nil
end

function s_BW_MM_MapExplorationTableReader:GetRealRegionProgressTypeByID(ID)
  local RegistTable = self:GetRegionProgressTypeRegistTableByID(ID)
  if not RegistTable then
    _SP.Logger.LogWarn("GetRealRegionProgressTypeByID: RegistTable is nil")
    return 0
  end
  return RegistTable.RegistType
end

function s_BW_MM_MapExplorationTableReader:GetRegionProgressTypeByID(SubRegionID, SequenceID)
  local SeqType = self:GetRegionSequenceTableByID(SubRegionID, SequenceID)
  if not SeqType then
    _SP.Logger.LogWarn("GetRegionProgressTypeByID: SeqType is nil")
    return 0
  end
  return SeqType.Type
end

function s_BW_MM_MapExplorationTableReader:GetSubRegionConfigTableByID(SubRegionID)
  local CSubRegionConfigReadTarget = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_SubRegionConfigReadTarget, SubRegionID)
  if not CSubRegionConfigReadTarget then
    _SP.Logger.LogCfgError("C_SubRegionConfigReadTarget", SubRegionID, nil, "GetSubRegionConfigTableByID: CSubRegionConfigReadTarget is nil")
    return nil
  end
  if not CSubRegionConfigReadTarget.RegionProgressSheet then
    _SP.Logger.LogWarn("GetSubRegionConfigTableByID: P_RegionProgressSheet is nil")
    return nil
  end
  local SubRegionConfigTableConfigType = _SP.DataManager.DBConfig.TableType[CSubRegionConfigReadTarget.RegionProgressSheet]
  if not SubRegionConfigTableConfigType then
    _SP.Logger.LogWarn("GetSubRegionConfigTableByID: SubRegionConfigTableConfigType is nil")
    return nil
  end
  local SubRegionConfigTable = _SP.DataManager:GetTableRowByID(SubRegionConfigTableConfigType, SubRegionID)
  if not SubRegionConfigTable then
    _SP.Logger.LogCfgError(CSubRegionConfigReadTarget.RegionProgressSheet, SubRegionID, nil, "GetSubRegionConfigTableByID: SubRegionConfigTable is nil")
    return nil
  end
  return SubRegionConfigTable
end

function s_BW_MM_MapExplorationTableReader:GetSubRegionSequenceConfigTableByID(SubRegionID, SequenceID)
  local CSubRegionConfigReadTarget = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_SubRegionConfigReadTarget, SubRegionID)
  if not CSubRegionConfigReadTarget then
    _SP.Logger.LogCfgError("C_SubRegionConfigReadTarget", SubRegionID, nil, "GetSubRegionConfigTableByID: CSubRegionConfigReadTarget is nil")
    return nil
  end
  if not CSubRegionConfigReadTarget.RegionSequenceSheet then
    _SP.Logger.LogWarn("GetSubRegionConfigTableByID: P_RegionProgressSheet is nil")
    return nil
  end
  local SubRegionConfigTableConfigType = _SP.DataManager.DBConfig.TableType[CSubRegionConfigReadTarget.RegionSequenceSheet]
  if not SubRegionConfigTableConfigType then
    _SP.Logger.LogWarn("GetSubRegionSequenceConfigTableByID: SubRegionConfigTableConfigType is nil")
    return nil
  end
  local SubRegionConfigTable = _SP.DataManager:GetTableRowByID(SubRegionConfigTableConfigType, SequenceID)
  if not SubRegionConfigTable then
    _SP.Logger.LogCfgError(CSubRegionConfigReadTarget.RegionSequenceSheet, SequenceID, nil, "GetSubRegionSequenceConfigTableByID: SubRegionConfigTable is nil")
    return nil
  end
  return SubRegionConfigTable
end

function s_BW_MM_MapExplorationTableReader:GetSubRegionRegionSequenceUIConfigTableByID(SubRegionID, SequenceID)
  local CSubRegionConfigReadTarget = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_SubRegionConfigReadTarget, SubRegionID)
  if not CSubRegionConfigReadTarget then
    _SP.Logger.LogCfgError("C_SubRegionConfigReadTarget", SubRegionID, nil, "GetSubRegionConfigTableByID: CSubRegionConfigReadTarget is nil")
    return nil
  end
  if not CSubRegionConfigReadTarget.RegionSequenceSheet then
    _SP.Logger.LogWarn("GetSubRegionConfigTableByID: P_RegionProgressSheet is nil")
    return nil
  end
  local SubRegionConfigTableConfigType = _SP.DataManager.DBConfig.TableType[CSubRegionConfigReadTarget.SequenceUISheet]
  if not SubRegionConfigTableConfigType then
    _SP.Logger.LogWarn("GetSubRegionSequenceConfigTableByID: SubRegionConfigTableConfigType is nil")
    return nil
  end
  local SubRegionConfigTable = _SP.DataManager:GetTableRowByID(SubRegionConfigTableConfigType, SequenceID)
  if not SubRegionConfigTable then
    _SP.Logger.LogCfgError(CSubRegionConfigReadTarget.SequenceUISheet, SequenceID, nil, "GetSubRegionSequenceConfigTableByID: SubRegionConfigTable is nil")
    return nil
  end
  return SubRegionConfigTable
end

function s_BW_MM_MapExplorationTableReader:GetRegionRegistTypeBySequenceID(SubRegionID, SequenceID)
  local SequenceTable = self:GetSubRegionSequenceConfigTableByID(SubRegionID, SequenceID)
  if not SequenceTable then
    _SP.Logger.LogWarn("GetRegionRegistTypeBySequenceID: SequenceTable is nil")
    return 0
  end
  return SequenceTable.Type
end

function s_BW_MM_MapExplorationTableReader:GetParamNum(SubRegionID, SequenceID)
  local SequenceTable = self:GetSubRegionSequenceConfigTableByID(SubRegionID, SequenceID)
  if not SequenceTable then
    _SP.Logger.LogWarn("GetParamNum: SequenceTable is nil")
    return 0
  end
  if SequenceTable.ParamNum then
    return SequenceTable.ParamNum
  end
  return 0
end

function s_BW_MM_MapExplorationTableReader:GetSubRegionTotalRegisterType(SubRegionID)
  local TotalRegisterType = {}
  local keyTable = {}
  local retTable = {}
  local totalSequencesTable = self:GetSubRegionTotalSequences(SubRegionID)
  if nil ~= totalSequencesTable then
    for _, sequences in pairs(totalSequencesTable) do
      local sequenceTable = self:GetRegionSequenceTableByID(SubRegionID, sequences)
      if sequenceTable then
        local tabelParam = sequenceTable.Type
        local RegistTable = self:GetRegionProgressTypeRegistTableByID(tabelParam)
        if RegistTable then
          local sortIndex = RegistTable.sortIndex or 0
          local curSortIndex = TotalRegisterType[RegistTable.RegistType]
          if nil == curSortIndex or sortIndex < curSortIndex then
            TotalRegisterType[RegistTable.RegistType] = sortIndex
          end
        end
      end
    end
  end
  for type, sortIndex in pairs(TotalRegisterType) do
    keyTable[#keyTable + 1] = {type = type, sortIndex = sortIndex}
  end
  table.sort(keyTable, CompareRegisterType)
  for _, item in ipairs(keyTable) do
    table.insert(retTable, item.type)
  end
  return retTable
end

function s_BW_MM_MapExplorationTableReader:GetSubRegionTotalSecequenceByType(SubRegionID, TypeID)
  local TotalSecequence = {}
  local totalSequencesTable = self:GetSubRegionTotalSequences(SubRegionID)
  if nil ~= totalSequencesTable then
    for _, sequences in pairs(totalSequencesTable) do
      local sequenceTable = self:GetRegionSequenceTableByID(SubRegionID, sequences)
      if sequenceTable then
        local realType = self:GetRealRegionProgressTypeByID(sequenceTable.Type)
        if realType == TypeID then
          table.insert(TotalSecequence, sequences)
        end
      end
    end
  end
  return TotalSecequence
end

function s_BW_MM_MapExplorationTableReader:GetSubRegionTotalSecequenceNumByType(SubRegionID, TypeID)
  local totalSequencesTable = self:GetSubRegionTotalSecequenceByType(SubRegionID, TypeID)
  local TotalSecequenceNum = 0
  for _, sequences in pairs(totalSequencesTable) do
    local sequenceTable = self:GetRegionSequenceTableByID(SubRegionID, sequences)
    if sequenceTable then
      TotalSecequenceNum = TotalSecequenceNum + (sequenceTable.ParamNum or 0)
    end
  end
  return TotalSecequenceNum
end

function s_BW_MM_MapExplorationTableReader:CheckSubRegionInvaid(SubRegionID)
  local MapDataTable = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_MapDataTable, SubRegionID)
  if not MapDataTable then
    _SP.Logger.LogCfgError("P_MapDataTable", SubRegionID, nil, "CheckSubRegionInvaid: MapDataTable is nil")
    return false
  end
  if MapDataTable.bsubregion == nil then
    _SP.Logger.LogWarn("CheckSubRegionInvaid: bsubregion is nil")
    return false
  end
  return 1 == MapDataTable.bsubregion
end

function s_BW_MM_MapExplorationTableReader:GetZoneTableDataByID(ID)
  local MapDataTable = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_ZoneTable, ID)
  if not MapDataTable then
    _SP.Logger.LogCfgError("P_ZoneTable", ID, nil, "GetZoneTableData: MapDataTable is nil")
    return nil
  end
  return MapDataTable
end

function s_BW_MM_MapExplorationTableReader:GetZoneIDByRegionID(RegionID)
  if not self.P_ZoneTable then
    self.P_ZoneTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_ZoneTable)
  end
  for ID, row in pairs(self.P_ZoneTable) do
    for _, zoneID in pairs(row.RegionID) do
      if RegionID == zoneID then
        return ID
      end
    end
  end
  return 0
end

function s_BW_MM_MapExplorationTableReader:GetRegionTableDataByID(ID)
  local MapDataTable = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.RegionTable, ID)
  if not MapDataTable then
    _SP.Logger.LogCfgError("RegionTable", ID, nil, "GetRegionTableData: MapDataTable is nil")
    return nil
  end
  return MapDataTable
end

function s_BW_MM_MapExplorationTableReader:GetSubRegionTableDataByID(ID)
  local MapDataTable = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_SubRegionTable, ID)
  if not MapDataTable then
    _SP.Logger.LogCfgError("RegionTable", ID, nil, "GetSubRegionTableData: MapDataTable is nil")
    return nil
  end
  return MapDataTable
end

return s_BW_MM_MapExplorationTableReader
