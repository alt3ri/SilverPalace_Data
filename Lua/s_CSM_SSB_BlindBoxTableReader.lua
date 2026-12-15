local s_CSM_SSB_BlindBoxTableReader = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local ConstKey = {
  BlindBoxMoneyId = "BlindBoxMoneyId"
}

local function GetTableType(Name)
  return _SP.DataManager.DBConfig.TableType[Name]
end

local function SortByBlindBoxDropID(A, B)
  return A.BlindBoxDropID < B.BlindBoxDropID
end

function s_CSM_SSB_BlindBoxTableReader:OnConstruct()
  self:_ClearConfigIndex()
end

function s_CSM_SSB_BlindBoxTableReader:OnUnInitialize()
  self:_ClearConfigIndex()
end

function s_CSM_SSB_BlindBoxTableReader:_ClearConfigIndex()
  self._bConfigIndexBuilt = false
  self._BoxConfigByActivity = {}
  self._ActivityIDList = {}
  self._DropRowsByBlindBox = {}
  self._DropRowByID = {}
  self._ConstMap = {}
  self._bShowIndexBuilt = false
  self._ShowCaseRowByActivity = {}
end

function s_CSM_SSB_BlindBoxTableReader:_EnsureShowIndex()
  if self._bShowIndexBuilt then
    return true
  end
  local TableType = GetTableType("C_BlindBoxTable")
  local ShowTable = TableType and _SP.DataManager:GetTable(TableType)
  if not ShowTable then
    _SP.Logger.LogWarn("[SkinBlindBox] C_BlindBoxTable is unavailable")
    return false
  end
  for _, Row in pairs(ShowTable) do
    local ActivityID = tonumber(Row.Activity_ID) or 0
    local BlindBoxDropID = tonumber(Row.ID) or 0
    if Row.Show_Case == true and ActivityID > 0 and BlindBoxDropID > 0 then
      local OldRow = self._ShowCaseRowByActivity[ActivityID]
      if OldRow then
        _SP.Logger.LogWarn("[SkinBlindBox] multiple Show_Case rows ActivityID:%d BlindBoxDropID:%d,%d", ActivityID, tonumber(OldRow.ID) or 0, BlindBoxDropID)
      end
      if not OldRow or BlindBoxDropID < (tonumber(OldRow.ID) or 0) then
        self._ShowCaseRowByActivity[ActivityID] = Row
      end
    end
  end
  self._bShowIndexBuilt = true
  return true
end

function s_CSM_SSB_BlindBoxTableReader:_EnsureConfigIndex()
  if self._bConfigIndexBuilt then
    return true
  end
  local BoxTableType = GetTableType("P_BlindBoxTable")
  local DropTableType = GetTableType("P_BlindBoxDropTable")
  local ConstTableType = GetTableType("P_BlindBoxConstTable")
  if not (BoxTableType and DropTableType) or not ConstTableType then
    _SP.Logger.LogWarn("[SkinBlindBox] config table type is unavailable Box:%s Drop:%s Const:%s", tostring(BoxTableType), tostring(DropTableType), tostring(ConstTableType))
    return false
  end
  local BoxTable = _SP.DataManager:GetTable(BoxTableType)
  local DropTable = _SP.DataManager:GetTable(DropTableType)
  local ConstTable = _SP.DataManager:GetTable(ConstTableType)
  if not (BoxTable and DropTable) or not ConstTable then
    _SP.Logger.LogWarn("[SkinBlindBox] config table is not loaded")
    return false
  end
  for _, Row in pairs(BoxTable) do
    local ActivityID = tonumber(Row.Activity_ID) or 0
    if ActivityID > 0 then
      self._BoxConfigByActivity[ActivityID] = Row
      self._ActivityIDList[#self._ActivityIDList + 1] = ActivityID
    end
  end
  table.sort(self._ActivityIDList)
  for _, Row in pairs(DropTable) do
    local BlindBoxDropID = tonumber(Row.ID) or 0
    local BlindBoxID = tonumber(Row.Blind_Box_ID) or 0
    if BlindBoxDropID > 0 and BlindBoxID > 0 then
      local RowList = self._DropRowsByBlindBox[BlindBoxID]
      if not RowList then
        RowList = {}
        self._DropRowsByBlindBox[BlindBoxID] = RowList
      end
      RowList[#RowList + 1] = {BlindBoxDropID = BlindBoxDropID, Row = Row}
      self._DropRowByID[BlindBoxDropID] = Row
    end
  end
  for _, RowList in pairs(self._DropRowsByBlindBox) do
    table.sort(RowList, SortByBlindBoxDropID)
  end
  for _, Row in pairs(ConstTable) do
    if Row.Key then
      self._ConstMap[string.match(Row.Key, "^%s*(.-)%s*$")] = Row.Value
    end
  end
  self._bConfigIndexBuilt = true
  return true
end

function s_CSM_SSB_BlindBoxTableReader:GetConfiguredActivityIDs()
  if not self:_EnsureConfigIndex() then
    return {}
  end
  return _SP.DeepCopyTable(self._ActivityIDList, {})
end

function s_CSM_SSB_BlindBoxTableReader:GetBlindBoxConfig(ActivityID)
  ActivityID = tonumber(ActivityID) or 0
  if not self:_EnsureConfigIndex() then
    return nil
  end
  local Row = self._BoxConfigByActivity[ActivityID]
  if not Row then
    _SP.Logger.LogWarn("[SkinBlindBox] GetBlindBoxConfig row not found ActivityID:%d", ActivityID)
    return nil
  end
  return _SP.DeepCopyTable(Row, {})
end

function s_CSM_SSB_BlindBoxTableReader:GetBlindBoxID(ActivityID)
  if not self:_EnsureConfigIndex() then
    return 0
  end
  local Row = self._BoxConfigByActivity[tonumber(ActivityID) or 0]
  return Row and tonumber(Row.Blind_Box_ID) or 0
end

function s_CSM_SSB_BlindBoxTableReader:GetPullCount(ActivityID)
  if not self:_EnsureConfigIndex() then
    return 0
  end
  local Row = self._BoxConfigByActivity[tonumber(ActivityID) or 0]
  return Row and tonumber(Row.Pull_Count) or 0
end

function s_CSM_SSB_BlindBoxTableReader:GetCoinCost(ActivityID, DrawIndex)
  if not self:_EnsureConfigIndex() then
    return nil
  end
  local Row = self._BoxConfigByActivity[tonumber(ActivityID) or 0]
  local CoinCosts = Row and Row.Coin_Costs
  return CoinCosts and tonumber(CoinCosts[DrawIndex]) or nil
end

function s_CSM_SSB_BlindBoxTableReader:GetCoinCosts(ActivityID)
  local Result = {}
  if not self:_EnsureConfigIndex() then
    return Result
  end
  local Row = self._BoxConfigByActivity[tonumber(ActivityID) or 0]
  local CoinCosts = Row and Row.Coin_Costs
  if not CoinCosts then
    return Result
  end
  for Index = 1, #CoinCosts do
    Result[#Result + 1] = tonumber(CoinCosts[Index]) or 0
  end
  return Result
end

function s_CSM_SSB_BlindBoxTableReader:GetCoinMoneyID()
  if not self:_EnsureConfigIndex() then
    return 0
  end
  return tonumber(self._ConstMap[ConstKey.BlindBoxMoneyId]) or 0
end

function s_CSM_SSB_BlindBoxTableReader:GetPityRemainCount(ActivityID)
  return self:GetPullCount(ActivityID)
end

function s_CSM_SSB_BlindBoxTableReader:_GetItemRare(ItemID)
  local ItemTableReader = self:GetOtherSubModule("ItemTableReader")
  local ItemInfo = ItemTableReader and ItemTableReader:GetReadonlyItemInfoById(ItemID)
  return ItemInfo and tonumber(ItemInfo.Rare) or 0
end

function s_CSM_SSB_BlindBoxTableReader:_BuildDropConfig(BlindBoxDropID, Row)
  local ItemID = tonumber(Row.Item_ID) or 0
  return {
    BlindBoxDropID = BlindBoxDropID,
    BlindBoxID = tonumber(Row.Blind_Box_ID) or 0,
    ItemID = ItemID,
    ItemCount = tonumber(Row.Item_Count) or 0,
    Rare = self:_GetItemRare(ItemID),
    TierType = tonumber(Row.Tier_Type) or 0
  }
end

function s_CSM_SSB_BlindBoxTableReader:GetDropConfig(BlindBoxDropID)
  BlindBoxDropID = math.tointeger(tonumber(BlindBoxDropID)) or 0
  if not self:_EnsureConfigIndex() then
    return nil
  end
  local Row = self._DropRowByID[BlindBoxDropID]
  if not Row then
    _SP.Logger.LogWarn("[SkinBlindBox] GetDropConfig drop not found BlindBoxDropID:%d", BlindBoxDropID)
    return nil
  end
  return self:_BuildDropConfig(BlindBoxDropID, Row)
end

function s_CSM_SSB_BlindBoxTableReader:GetDropConfigList(BlindBoxID)
  if not self:_EnsureConfigIndex() then
    return {}
  end
  local DropConfigList = {}
  for _, Entry in ipairs(self._DropRowsByBlindBox[tonumber(BlindBoxID) or 0] or {}) do
    DropConfigList[#DropConfigList + 1] = self:_BuildDropConfig(Entry.BlindBoxDropID, Entry.Row)
  end
  return DropConfigList
end

function s_CSM_SSB_BlindBoxTableReader:GetPullWeights(BlindBoxDropID)
  if not self:_EnsureConfigIndex() then
    return {}
  end
  local Row = self._DropRowByID[math.tointeger(tonumber(BlindBoxDropID)) or 0]
  local Weights = {}
  for Index, Weight in ipairs(Row and Row.Pull_Weights or {}) do
    Weights[Index] = tonumber(Weight) or 0
  end
  return Weights
end

function s_CSM_SSB_BlindBoxTableReader:GetShowConfig(BlindBoxDropID)
  BlindBoxDropID = math.tointeger(tonumber(BlindBoxDropID)) or 0
  local TableType = GetTableType("C_BlindBoxTable")
  if not TableType then
    _SP.Logger.LogWarn("[SkinBlindBox] GetShowConfig C_BlindBoxTable type is unavailable")
    return nil
  end
  local Row = _SP.DataManager:GetTableRowByID(TableType, BlindBoxDropID)
  if not Row then
    return nil
  end
  local RewardAudioIDs = {}
  for _, AudioID in ipairs(Row.Audio_ID or {}) do
    local ID = math.tointeger(tonumber(AudioID))
    if ID and ID > 0 then
      RewardAudioIDs[#RewardAudioIDs + 1] = ID
    end
  end
  return {
    BlindBoxDropID = BlindBoxDropID,
    ActivityID = tonumber(Row.Activity_ID) or 0,
    ShowCase = Row.Show_Case == true,
    ShowCaseVideo = Row.ShowCase_Video,
    RewardVideo = Row.Reward_Video,
    RewardAudioIDs = RewardAudioIDs
  }
end

function s_CSM_SSB_BlindBoxTableReader:GetShowCaseVideo(ActivityID)
  if not self:_EnsureShowIndex() then
    return nil
  end
  local Row = self._ShowCaseRowByActivity[tonumber(ActivityID) or 0]
  local ShowCaseVideo = Row and Row.ShowCase_Video
  if not ShowCaseVideo or "" == ShowCaseVideo then
    return nil
  end
  return ShowCaseVideo
end

function s_CSM_SSB_BlindBoxTableReader:GetShowCaseBlindBoxDropID(ActivityID)
  if not self:_EnsureShowIndex() then
    return nil
  end
  local Row = self._ShowCaseRowByActivity[tonumber(ActivityID) or 0]
  return Row and math.tointeger(tonumber(Row.ID)) or nil
end

function s_CSM_SSB_BlindBoxTableReader:GetDropCount(BlindBoxID)
  if not self:_EnsureConfigIndex() then
    return 0
  end
  local RowList = self._DropRowsByBlindBox[tonumber(BlindBoxID) or 0]
  return RowList and #RowList or 0
end

return s_CSM_SSB_BlindBoxTableReader
