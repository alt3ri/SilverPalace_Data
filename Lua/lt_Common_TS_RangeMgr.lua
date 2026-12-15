local lt_Common_TS_RangeMgr = {}

function lt_Common_TS_RangeMgr:OnConstruct()
  self.CellSize = 3000
  self.ItemCnt = 0
  self.RangeGrid = {}
  self.MinCellXMap = {}
  self.MaxCellXMap = {}
  self.MinCellYMap = {}
  self.MaxCellYMap = {}
  self.TempIDMap = {}
end

function lt_Common_TS_RangeMgr:AddRangeByRadius(ID, X, Y, Z, Radius)
  if nil == ID or nil == X or nil == Y then
    return
  end
  self:RemoveRange(ID)
  local MinCellX = math.floor((X - Radius) / self.CellSize)
  local MaxCellX = math.floor((X + Radius) / self.CellSize)
  local MinCellY = math.floor((Y - Radius) / self.CellSize)
  local MaxCellY = math.floor((Y + Radius) / self.CellSize)
  for CellX = MinCellX, MaxCellX do
    local ColumnMap = self.RangeGrid[CellX]
    if nil == ColumnMap then
      ColumnMap = {}
      self.RangeGrid[CellX] = ColumnMap
    end
    for CellY = MinCellY, MaxCellY do
      local CellMap = ColumnMap[CellY]
      if nil == CellMap then
        CellMap = {}
        ColumnMap[CellY] = CellMap
      end
      CellMap[ID] = true
    end
  end
  self.MinCellXMap[ID] = MinCellX
  self.MaxCellXMap[ID] = MaxCellX
  self.MinCellYMap[ID] = MinCellY
  self.MaxCellYMap[ID] = MaxCellY
  self.ItemCnt = self.ItemCnt + 1
end

function lt_Common_TS_RangeMgr:RemoveRange(ID)
  local MinCellX = self.MinCellXMap[ID]
  if nil == MinCellX then
    return
  end
  local MaxCellX = self.MaxCellXMap[ID]
  local MinCellY = self.MinCellYMap[ID]
  local MaxCellY = self.MaxCellYMap[ID]
  for CellX = MinCellX, MaxCellX do
    local ColumnMap = self.RangeGrid[CellX]
    if nil ~= ColumnMap then
      for CellY = MinCellY, MaxCellY do
        local CellMap = ColumnMap[CellY]
        if nil ~= CellMap then
          CellMap[ID] = nil
          if nil == next(CellMap) then
            ColumnMap[CellY] = nil
          end
        end
      end
      if nil == next(ColumnMap) then
        self.RangeGrid[CellX] = nil
      end
    end
  end
  self.MinCellXMap[ID] = nil
  self.MaxCellXMap[ID] = nil
  self.MinCellYMap[ID] = nil
  self.MaxCellYMap[ID] = nil
  self.ItemCnt = self.ItemCnt - 1
end

function lt_Common_TS_RangeMgr:GetItemCnt()
  return self.ItemCnt
end

function lt_Common_TS_RangeMgr:QueryNearIDList(X, Y, Z, OutIDMap)
  _SP.SPUtil.ResetTable(self.TempIDMap)
  local CenterCellX = math.floor(X / self.CellSize)
  local CenterCellY = math.floor(Y / self.CellSize)
  for OffsetX = -1, 1 do
    local ColumnMap = self.RangeGrid[CenterCellX + OffsetX]
    if nil ~= ColumnMap then
      for OffsetY = -1, 1 do
        local CellMap = ColumnMap[CenterCellY + OffsetY]
        if nil ~= CellMap then
          for ID in pairs(CellMap) do
            if self.TempIDMap[ID] == nil then
              self.TempIDMap[ID] = true
              OutIDMap[ID] = true
            end
          end
        end
      end
    end
  end
end

return lt_Common_TS_RangeMgr
