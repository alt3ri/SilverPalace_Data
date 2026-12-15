local s_BW_HUI_HouseUISys = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_BW_HUI_HouseUISys:OnConstruct(waitingList)
  self.HouseList = {}
  self.HouseDataTable = {}
  self.HouseDataList = {}
end

function s_BW_HUI_HouseUISys:OnInitialize(waitingList)
  self.HouseModule = self:GetOtherSubModule("House")
  self.HouseSystem = self.HouseModule.SubSystems.House
  self.UpdateTime = 1
  self.Timer = 0
end

function s_BW_HUI_HouseUISys:OnInitializeNetworkData(waitingList)
end

function s_BW_HUI_HouseUISys:OnActive()
  self:InitHouseConfigList()
  self:InitHouseData()
end

function s_BW_HUI_HouseUISys:InitHouseConfigList()
  self.HouseConfigList = {}
  local C_HouseDataTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_HouseTable)
  for _, House in ipairs(C_HouseDataTable) do
    self.HouseConfigList[#self.HouseConfigList + 1] = House
  end
end

function s_BW_HUI_HouseUISys:InitHouseData()
  self.HouseDataTable = {}
  for _, HouseConfig in ipairs(self.HouseConfigList) do
    self.HouseDataTable[HouseConfig.ID] = {}
    self.HouseDataTable[HouseConfig.ID].IsHave = false
    self.HouseDataTable[HouseConfig.ID].ID = HouseConfig.ID
    self.HouseDataTable[HouseConfig.ID].HouseConfig = HouseConfig
  end
end

function s_BW_HUI_HouseUISys:OnCoreTick(DeltaTime)
  self.Timer = self.Timer + DeltaTime
  if self.Timer >= self.UpdateTime then
    self.Timer = 0
    self:UpdateHouseList()
    self.ParentSubModule.UpdateHouseListEvent:Broadcast()
  end
end

function s_BW_HUI_HouseUISys:UpdateHouseList()
  local HouseList = self.HouseSystem:GetHouseDataList()
  local DropUpdateList, DropRestTimeUpdateList = self.HouseSystem:RefreshHouseDropByTime(HouseList)
  for _, House in ipairs(HouseList) do
    self.HouseDataTable[House.ID].IsHave = true
  end
  for _, DropUpdate in ipairs(DropUpdateList) do
    self.HouseDataTable[DropUpdate.HouseID].DropNum = DropUpdate.DropNum
  end
  for _, DropRestTimeUpdate in ipairs(DropRestTimeUpdateList) do
    self.HouseDataTable[DropRestTimeUpdate.HouseID].RestTime = DropRestTimeUpdate.RestTime
  end
end

function s_BW_HUI_HouseUISys:GetShowHouseDataList()
  self.HouseDataList = _SP.SPUtil.map2array(self.HouseDataTable)
  return self.HouseDataList
end

function s_BW_HUI_HouseUISys:GetHouseDataByHouseID(HouseID)
  return self.HouseDataTable[HouseID]
end

function s_BW_HUI_HouseUISys:GetHouseConfigByHouseID(HouseID)
  return _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_HouseTable, HouseID)
end

function s_BW_HUI_HouseUISys:OnClear(waitingList)
end

function s_BW_HUI_HouseUISys:OnUnInitialize()
  self.HouseList = {}
end

return s_BW_HUI_HouseUISys
