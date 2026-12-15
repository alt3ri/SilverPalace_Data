local s_CSM_HDUI_DataSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_HDUI_DataSystem:OnConstruct()
  self.TreeType = _SP.DataManager.DataEnumTypeConfig.WorldSkillTreeType.HorseMountSkill
  self._current_vehicle_type = _SP.DataManager.DataEnumTypeConfig.VehicleType.Horse
  self._home_attribute_list = {}
  self._detail_attribute_list = {}
  self._attribute_value_cache = {}
  self.TotalCount = 0
end

function s_CSM_HDUI_DataSystem:OnInitialize()
  self._world_skill_tree_module = self:GetOtherSubModule("WorldSkillTree")
  self:RefreshAttributeData()
  self:_BuildMaxTableMaxCount()
end

function s_CSM_HDUI_DataSystem:OnUnInitialize()
  self._home_attribute_list = {}
  self._detail_attribute_list = {}
  self._attribute_value_cache = {}
  self._world_skill_tree_module = nil
  self.TotalCount = 0
end

function s_CSM_HDUI_DataSystem:SetCurrentVehicleType(VehicleType)
  if self._current_vehicle_type == VehicleType then
    return
  end
  self._current_vehicle_type = VehicleType
  self:RefreshAttributeData()
end

function s_CSM_HDUI_DataSystem:GetCurrentVehicleType()
  return self._current_vehicle_type
end

function s_CSM_HDUI_DataSystem:_BuildMaxTableMaxCount()
  local NodeTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_WorldSkillTreeNodeTable)
  local NodeTableByID = {}
  if type(NodeTable) == "table" then
    for _, Row in pairs(NodeTable) do
      local NodeID = Row.ID
      if type(Row) == "table" and type(NodeID) == "number" and not NodeTableByID[NodeID] and self.TreeType == Row.TreeType then
        NodeTableByID[NodeID] = true
        self.TotalCount = self.TotalCount + 1
      end
    end
  end
end

function s_CSM_HDUI_DataSystem:GetTalentNodeCount()
  local WorldSkillTreeModule = self._world_skill_tree_module or self:GetOtherSubModule("WorldSkillTree")
  if not WorldSkillTreeModule then
    return 0, 0
  end
  local TreeInfo = WorldSkillTreeModule:GetTreeInfo(self.TreeType)
  local ActivatedCount = 0
  for _, NodeInfo in ipairs(TreeInfo and TreeInfo.nodes or {}) do
    if (tonumber(NodeInfo.level) or 0) > 0 then
      ActivatedCount = ActivatedCount + 1
    end
  end
  return ActivatedCount, self.TotalCount
end

local function SortAttributeData(Left, Right, SortField)
  local LeftOrder = tonumber(Left[SortField]) or 0
  local RightOrder = tonumber(Right[SortField]) or 0
  if LeftOrder == RightOrder then
    return (tonumber(Left.ID) or 0) < (tonumber(Right.ID) or 0)
  end
  return LeftOrder < RightOrder
end

function s_CSM_HDUI_DataSystem:GetAttributeValue(AttributeKey)
  if not AttributeKey then
    return nil
  end
  local VehicleModule = self:GetOtherSubModule("Vehicle")
  if not VehicleModule then
    _SP.Logger.LogWarn("s_CSM_HDUI_DataSystem:GetAttributeValue Vehicle module is nil")
    return nil
  end
  return VehicleModule:GetHorseMountSkillLevel(AttributeKey)
end

function s_CSM_HDUI_DataSystem:_GetStaminaNumericValue(AttributeKey, Level)
  if "HorseGroundStaminaMax" == AttributeKey then
    local _, MaxStamina = UE.UHorseMountSkillFunctionLibrary.GetHorseMountSkillFloatValue(_SP.GetWorld(), UE.EHorseMountSkillConfigKey.GroundStaminaMaxValue, Level)
    return MaxStamina
  elseif "HorseFlyingStaminaMax" == AttributeKey then
    local _, MaxStamina = UE.UHorseMountSkillFunctionLibrary.GetHorseMountSkillFloatValue(_SP.GetWorld(), UE.EHorseMountSkillConfigKey.FlyStaminaMaxValue, Level)
    return MaxStamina
  end
  return nil
end

function s_CSM_HDUI_DataSystem:_BuildAttributeDisplayValue(Row)
  local ShowType = tonumber(Row.ShowType) or 1
  local AttributeKey = Row.AttributeKey
  if 2 == ShowType then
    local Level = self:GetAttributeValue(AttributeKey) or 0
    Level = Level + 1
    return "Lv." .. tostring(Level)
  end
  local Level = self:GetAttributeValue(AttributeKey) or 0
  local Stamina = self:_GetStaminaNumericValue(AttributeKey, Level)
  if nil ~= Stamina then
    return tostring(math.floor(Stamina + 0.5))
  end
  return self:GetAttributeValue(AttributeKey)
end

function s_CSM_HDUI_DataSystem:_BuildAttributeData(Row)
  local Data = {
    ID = Row.ID,
    AttributeKey = Row.AttributeKey,
    AttributeName = Row.AttributeName,
    AttributeDesc = Row.AttributeDesc,
    AttributeIcon = Row.AttributeIcon,
    HomeSortOrder = Row.HomeSortOrder,
    DetailSortOrder = Row.DetailSortOrder,
    ShowType = tonumber(Row.ShowType) or 1
  }
  Data.AttributeValue = self:_BuildAttributeDisplayValue(Row)
  self._attribute_value_cache[Row.AttributeKey] = Data.AttributeValue
  return Data
end

function s_CSM_HDUI_DataSystem:RefreshAttributeData()
  self._home_attribute_list = {}
  self._detail_attribute_list = {}
  self._attribute_value_cache = {}
  local AttributeTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_VehicleAttributeShow)
  if not AttributeTable then
    _SP.Logger.LogWarn("s_CSM_HDUI_DataSystem:RefreshAttributeData C_VehicleAttributeShow is nil")
    return
  end
  for _, Row in pairs(AttributeTable) do
    if Row.Type == self._current_vehicle_type then
      local Data = self:_BuildAttributeData(Row)
      if (tonumber(Row.HomeSortOrder) or 0) > 0 then
        table.insert(self._home_attribute_list, Data)
      end
      if (tonumber(Row.DetailSortOrder) or 0) > 0 then
        table.insert(self._detail_attribute_list, Data)
      end
    end
  end
  table.sort(self._home_attribute_list, function(Left, Right)
    return SortAttributeData(Left, Right, "HomeSortOrder")
  end)
  table.sort(self._detail_attribute_list, function(Left, Right)
    return SortAttributeData(Left, Right, "DetailSortOrder")
  end)
end

function s_CSM_HDUI_DataSystem:GetHomeAttributeList()
  return self._home_attribute_list
end

function s_CSM_HDUI_DataSystem:GetDetailAttributeList()
  return self._detail_attribute_list
end

return s_CSM_HDUI_DataSystem
