local s_CSM_VHSUI_SkinSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_VHSUI_SkinSystem:OnConstruct()
end

function s_CSM_VHSUI_SkinSystem:OnInitialize()
  self.bSingleItemPreview = false
  self._PreviewSkinData = nil
  self._skin_data_list = nil
  self._vehicle_data_map = nil
  self._equipped_skin_id = nil
  self._selected_index = nil
  self._current_vehicle_type = nil
  self._current_vehicle_ID = nil
  self._selected_data = nil
  self._breviewmode = false
  self.TabIndex = nil
  self.VehicleModule = self:GetOtherSubModule("Vehicle")
  self.Popup = self:GetOtherSubModule("Popup")
end

function s_CSM_VHSUI_SkinSystem:OnUnInitialize()
  self.bSingleItemPreview = false
  self._PreviewSkinData = nil
  self._skin_data_list = nil
  self._vehicle_data_map = nil
  self._equipped_skin_id = nil
  self._selected_index = nil
  self._current_vehicle_type = nil
  self._current_vehicle_ID = nil
  self._selected_data = nil
  self._breviewmode = false
  self.TabIndex = nil
end

function s_CSM_VHSUI_SkinSystem:SetSingleItemPreview(bSingleItemPreview, SkinID)
  if not self.bSingleItemPreview and true ~= bSingleItemPreview then
    return
  end
  self.bSingleItemPreview = true == bSingleItemPreview
  self._PreviewSkinData = nil
  self._selected_data = nil
  self._selected_index = nil
  self._skin_data_list = nil
  self._vehicle_data_map = nil
  self._equipped_skin_id = nil
  self._current_vehicle_ID = nil
  self._breviewmode = false
  if self.bSingleItemPreview then
    self._PreviewSkinData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_VehicleSkinTable, SkinID)
  end
end

function s_CSM_VHSUI_SkinSystem:IsSingleItemPreview()
  return self.bSingleItemPreview == true
end

function s_CSM_VHSUI_SkinSystem:GetPreviewSkinData()
  return self._PreviewSkinData
end

function s_CSM_VHSUI_SkinSystem:SetCurrentVehicleType(VehicleType)
  self._current_vehicle_type = VehicleType
end

function s_CSM_VHSUI_SkinSystem:SetCurrentVehicleID(VehicleID)
  self._current_vehicle_ID = VehicleID
end

function s_CSM_VHSUI_SkinSystem:_RefreshVehicleDataMap()
  self._vehicle_data_map = {}
  if self.VehicleModule == nil then
    _SP.Logger.LogWarn("s_CSM_VHSUI_SkinSystem:_RefreshVehicleDataMap: VehicleModule is nil")
    return false
  end
  local vehicleList = self.VehicleModule:GetAllVehicleList()
  if type(vehicleList) ~= "table" then
    _SP.Logger.LogWarn("s_CSM_VHSUI_SkinSystem:_RefreshVehicleDataMap: vehicle list is nil")
    return false
  end
  if #vehicleList <= 0 then
    _SP.Logger.LogWarn("s_CSM_VHSUI_SkinSystem:_RefreshVehicleDataMap: vehicle list is empty")
  end
  for _, vehicleInfo in ipairs(vehicleList) do
    if type(vehicleInfo) == "table" and nil ~= vehicleInfo.id then
      local current = self._vehicle_data_map[vehicleInfo.id]
      if nil == current or vehicleInfo.bUnlocked == true and current.bUnlocked ~= true or nil ~= vehicleInfo.uid and nil == current.uid then
        self._vehicle_data_map[vehicleInfo.id] = vehicleInfo
      end
    else
      _SP.Logger.LogWarn("s_CSM_VHSUI_SkinSystem:_RefreshVehicleDataMap: invalid vehicle info")
    end
  end
  return true
end

function s_CSM_VHSUI_SkinSystem:LoadAndSortSkinData()
  if self:IsSingleItemPreview() then
    return
  end
  if self.VehicleModule == nil then
    _SP.Logger.LogWarn("s_CSM_VHSUI_SkinSystem:LoadAndSortSkinData: VehicleModule is nil")
    self._skin_data_list = {}
    return
  end
  self:_RefreshVehicleDataMap()
  local Equipped = self.VehicleModule:GetEquippedVehicle()
  if nil == Equipped then
    _SP.Logger.LogWarn("s_CSM_VHSUI_SkinSystem:LoadAndSortSkinData: EquippedID is nil")
    self._skin_data_list = {}
    return
  end
  self:SetEquippedSkinID(Equipped.id)
  local skinTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_VehicleSkinTable)
  if nil == skinTable then
    _SP.Logger.LogWarn("s_CSM_VHSUI_SkinSystem:LoadAndSortSkinData: P_VehicleSkinTable is nil")
    self._skin_data_list = {}
    return
  end
  local vehicleType = self._current_vehicle_type
  local vehicleDataMap = self._vehicle_data_map or {}
  local dataList = {}
  for _, row in pairs(skinTable) do
    if row and nil ~= row.ID and row.VehicleType == vehicleType and vehicleDataMap[row.ID] then
      local skinData = {}
      _SP.CopyTable(row, skinData)
      local vehicleInfo = vehicleDataMap[skinData.ID]
      skinData.Uid = vehicleInfo and vehicleInfo.uid or nil
      table.insert(dataList, skinData)
    end
  end
  if #dataList <= 0 then
    _SP.Logger.LogWarn("s_CSM_VHSUI_SkinSystem:LoadAndSortSkinData: no skin row matched vehicleType=%s", tostring(vehicleType))
    self._skin_data_list = {}
    return
  end
  table.sort(dataList, function(a, b)
    local aUnlocked = vehicleDataMap[a.ID] and vehicleDataMap[a.ID].uid and 1 or 0
    local bUnlocked = vehicleDataMap[b.ID] and vehicleDataMap[b.ID].uid and 1 or 0
    if aUnlocked ~= bUnlocked then
      return aUnlocked > bUnlocked
    end
    local aSort = a.Sort or 0
    local bSort = b.Sort or 0
    if aSort ~= bSort then
      return aSort > bSort
    end
    return false
  end)
  local selectID = self._selected_data and self._selected_data.ID or self._current_vehicle_ID
  if selectID then
    for i, v in ipairs(dataList) do
      if selectID == v.ID then
        self._selected_index = i
        break
      end
    end
  else
    local VehicleUI = self:GetOtherSubModule("VehicleUI")
    if VehicleUI and VehicleUI.SubSystems and VehicleUI.SubSystems.VehicleFrame then
      self._selected_index = VehicleUI.SubSystems.VehicleFrame:GetSkinItemIndex()
      VehicleUI.SubSystems.VehicleFrame:ClearSkinItemIndex()
    end
  end
  self._skin_data_list = dataList
end

function s_CSM_VHSUI_SkinSystem:IsSkinUnlocked(skinID)
  if nil == skinID then
    _SP.Logger.LogWarn("s_CSM_VHSUI_SkinSystem:IsSkinUnlocked: skinID is nil")
    return false
  end
  if nil == self._vehicle_data_map then
    _SP.Logger.LogWarn("s_CSM_VHSUI_SkinSystem:IsSkinUnlocked: vehicle data map is nil, skinID=%s", tostring(skinID))
    return false
  end
  if nil == self._vehicle_data_map[skinID] then
    _SP.Logger.LogWarn("s_CSM_VHSUI_SkinSystem:IsSkinUnlocked: vehicle data not found, skinID=%s", tostring(skinID))
    return false
  end
  return nil ~= self._vehicle_data_map[skinID].uid
end

function s_CSM_VHSUI_SkinSystem:GetRideState()
  local systemStateObserver = self:GetOtherSubModule("SystemStateObserver")
  local ridingSource = _SP.DataManager.DataEnumTypeConfig.SystemDisableSource.Riding
  return nil ~= systemStateObserver and systemStateObserver:GetConditionState(ridingSource) == true
end

function s_CSM_VHSUI_SkinSystem:EquipSelectedSkin()
  if self:IsSingleItemPreview() then
    return
  end
  local skinData = self:GetSelectSkinData()
  if nil == skinData then
    _SP.Logger.LogWarn("s_CSM_VHSUI_SkinSystem:EquipSelectedSkin: selected skin is nil")
    return
  end
  if nil == self.VehicleModule then
    _SP.Logger.LogError("s_CSM_VHSUI_SkinSystem:EquipSelectedSkin: VehicleModule is nil")
    return
  end
  local vehicleUID = skinData.Uid
  if nil == vehicleUID then
    _SP.Logger.LogWarn("s_CSM_VHSUI_SkinSystem: vehicle uid not found, skinID=%s", tostring(skinData.ID))
    return
  end
  if self.VehicleModule:Request_ChangeVehicle(vehicleUID, skinData.ID) ~= true then
    _SP.Logger.LogWarn("s_CSM_VHSUI_SkinSystem: Request_ChangeVehicle failed, uid=%s, skinID=%s", tostring(vehicleUID), tostring(skinData.ID))
  end
end

function s_CSM_VHSUI_SkinSystem:ShowToastWidgetByID(trans_index, localize_mark, ...)
  if self.Popup == nil then
    _SP.Logger.LogError("s_CSM_VHSUI_SkinSystem:ShowToastWidgetByID: Popup module not found")
    return
  end
  self.Popup:ShowToastWidgetByID(trans_index, localize_mark, ...)
end

function s_CSM_VHSUI_SkinSystem:SetEquippedSkinID(skinID)
  self._equipped_skin_id = skinID
end

function s_CSM_VHSUI_SkinSystem:GetEquippedSkinID()
  return self._equipped_skin_id
end

function s_CSM_VHSUI_SkinSystem:GetSkinDataCount()
  return self._skin_data_list and #self._skin_data_list or 0
end

function s_CSM_VHSUI_SkinSystem:GetSkinData()
  return self._skin_data_list
end

function s_CSM_VHSUI_SkinSystem:GetIndexByID(ID)
  if not self._skin_data_list or #self._skin_data_list <= 0 then
    return 0
  end
  for i, v in ipairs(self._skin_data_list) do
    if ID == v.ID then
      return i
    end
  end
  return 0
end

function s_CSM_VHSUI_SkinSystem:GetSkinDataByIndex(index)
  if not self._skin_data_list then
    return nil
  end
  return self._skin_data_list[index]
end

function s_CSM_VHSUI_SkinSystem:SelectSkinByIndex(index)
  self._selected_index = index
  return self:GetSkinDataByIndex(index)
end

function s_CSM_VHSUI_SkinSystem:GetSelectSkinIndex()
  return self._selected_index or self:GetIndexByID(self:GetEquippedSkinID()) or 1
end

function s_CSM_VHSUI_SkinSystem:SetSelectSkinData(SkinData)
  self._selected_data = SkinData
end

function s_CSM_VHSUI_SkinSystem:GetSelectSkinData()
  return self._selected_data
end

function s_CSM_VHSUI_SkinSystem:SetReviewMode(breviewmode)
  self._breviewmode = breviewmode
end

function s_CSM_VHSUI_SkinSystem:GetReviewMode()
  return self._breviewmode
end

function s_CSM_VHSUI_SkinSystem:SetTabIndex(Index)
  self.TabIndex = Index
end

function s_CSM_VHSUI_SkinSystem:GetTabIndex()
  return self.TabIndex
end

return s_CSM_VHSUI_SkinSystem
