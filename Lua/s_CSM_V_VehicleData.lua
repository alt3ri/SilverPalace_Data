local TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")
local s_CSM_V_VehicleData = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_V_VehicleData:OnConstruct()
  self.bDataReady = false
  self._EquippedVehicle = nil
  self._OwnedVehicleByUID = {}
  self._OwnedVehicleList = {}
  self._UnownedVehicleByID = {}
  self._UnownedVehicleList = {}
  self._OwnedSkinIDSet = {}
  self._DataRequestPending = false
  self._DataWaitingHandle = nil
  self._DelegateVehicleDataChanged = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._DataResponseEventID = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_VEHICLE_DATA_RSP.cmd, self, self.OnRecv_VehicleData)
  self._ChangeResponseEventID = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_VEHICLE_CHANGE_RSP.cmd, self, self.OnRecv_ChangeVehicle)
  self._AddNotifyEventID = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_VEHICLE_ADD_NOTIFY.cmd, self, self.OnRecv_AddVehicle)
  self._SkinAddNotifyEventID = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_VEHICLE_SKIN_ADD_NOTIFY.cmd, self, self.OnRecv_SkinAddNotify)
  self._HorseParamResponseEventID = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_VEHICLE_HORSE_PARAM_RSP.cmd, self, self.OnRecv_HorseParam)
  self._DisconnectedEventID = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.DisConnected, self, self._OnDisconnected)
  self._EstablishEventID = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.OnEstablish, self, self._OnEstablish)
end

function s_CSM_V_VehicleData:OnInitializeNetworkData(waiting_list)
  if not self:_IsRequestEnabled() then
    return
  end
  if nil ~= waiting_list and _SP.NetWork:IsNetMode() then
    self._DataWaitingHandle = waiting_list:RegisterWaitingList("Vehicle_VehicleData")
  end
  self:Request_VehicleData()
  self:Request_Vehicle_Horse_Param()
end

function s_CSM_V_VehicleData:OnUnInitialize()
  if self._EstablishEventID ~= nil then
    _SP.NetWork:UnRegisterNetHandler(self._EstablishEventID)
  end
  if nil ~= self._DisconnectedEventID then
    _SP.NetWork:UnRegisterNetHandler(self._DisconnectedEventID)
  end
  if nil ~= self._SkinAddNotifyEventID then
    _SP.NetWork:UnRegisterNetHandler(self._SkinAddNotifyEventID)
  end
  if nil ~= self._AddNotifyEventID then
    _SP.NetWork:UnRegisterNetHandler(self._AddNotifyEventID)
  end
  if nil ~= self._ChangeResponseEventID then
    _SP.NetWork:UnRegisterNetHandler(self._ChangeResponseEventID)
  end
  if nil ~= self._DataResponseEventID then
    _SP.NetWork:UnRegisterNetHandler(self._DataResponseEventID)
  end
  if nil ~= self._HorseParamResponseEventID then
    _SP.NetWork:UnRegisterNetHandler(self._HorseParamResponseEventID)
  end
  self._EstablishEventID = nil
  self._DisconnectedEventID = nil
  self._SkinAddNotifyEventID = nil
  self._AddNotifyEventID = nil
  self._ChangeResponseEventID = nil
  self._DataResponseEventID = nil
  self:_FinishWaiting()
  if nil ~= self._DelegateVehicleDataChanged then
    self._DelegateVehicleDataChanged:RemoveAll()
  end
  self._DelegateVehicleDataChanged = nil
  self.bDataReady = false
  self._DataRequestPending = false
  self._EquippedVehicle = nil
  self._OwnedVehicleByUID = {}
  self._OwnedVehicleList = {}
  self._UnownedVehicleByID = {}
  self._UnownedVehicleList = {}
  self._OwnedSkinIDSet = {}
end

function s_CSM_V_VehicleData:_FinishWaiting()
  if self._DataWaitingHandle ~= nil then
    self._DataWaitingHandle:OnWaitingOver()
    self._DataWaitingHandle = nil
  end
end

function s_CSM_V_VehicleData:_SetDataReady(ready)
  local was_ready = self.bDataReady
  self.bDataReady = ready
  if was_ready and not ready and self._DelegateVehicleDataChanged ~= nil then
    self._DelegateVehicleDataChanged:Broadcast(self.SubModuleConfig.VehicleDataChangedReason.DataInvalidated, nil)
  end
end

function s_CSM_V_VehicleData:_OnDisconnected()
  self._DataRequestPending = false
  self:_SetDataReady(false)
end

function s_CSM_V_VehicleData:_OnEstablish()
  self:Request_VehicleData()
end

function s_CSM_V_VehicleData:_IsRequestEnabled()
  if _SP.NetWork == nil then
    return false
  end
  if _SP.NetWork:IsNetMode() then
    return true
  end
  return nil ~= self:GetOtherSubModule("FakeNetWork")
end

function s_CSM_V_VehicleData:Request_VehicleData()
  if not self:_IsRequestEnabled() or self._DataRequestPending then
    return false
  end
  self._DataRequestPending = true
  self:_SetDataReady(false)
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_VEHICLE_DATA_REQ, {}, false)
  return true
end

function s_CSM_V_VehicleData:Request_ChangeVehicle(uid, skin_id)
  if not self:_IsRequestEnabled() or not self:_IsPositiveInteger(uid) then
    return false
  end
  if nil ~= skin_id and not self:_IsPositiveInteger(skin_id) then
    _SP.Logger.LogWarn("s_CSM_V_VehicleData:Request_ChangeVehicle invalid skin_id: " .. tostring(skin_id))
    return false
  end
  local body = {uid = uid}
  if nil ~= skin_id then
    body.skin_id = skin_id
  else
    local vehicle = self.bDataReady and self._OwnedVehicleByUID[uid] or nil
    local default_skin_id = nil ~= vehicle and self:_ResolveDefaultSkinID(vehicle.id) or nil
    if nil ~= default_skin_id then
      body.skin_id = default_skin_id
    else
      _SP.Logger.LogWarn("s_CSM_V_VehicleData:Request_ChangeVehicle no default skin resolved, uid: " .. tostring(uid))
    end
  end
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_VEHICLE_CHANGE_REQ, body, true)
  return true
end

function s_CSM_V_VehicleData:Request_Vehicle_Horse_Param()
  if not self:_IsRequestEnabled() then
    return false
  end
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_VEHICLE_HORSE_PARAM_REQ, {}, false)
  return true
end

function s_CSM_V_VehicleData:_IsPositiveInteger(value)
  return type(value) == "number" and value > 0 and value == math.floor(value)
end

function s_CSM_V_VehicleData:_CollectSkinIDs(TargetSkinIDs, SourceSkinIDs, OwnedSkinIDSet, OutAddedSkinIDs)
  local seen = {}
  for _, skin_id in ipairs(TargetSkinIDs) do
    seen[skin_id] = true
  end
  local changed = false
  for _, skin_id in ipairs(type(SourceSkinIDs) == "table" and SourceSkinIDs or {}) do
    if not self:_IsPositiveInteger(skin_id) then
      _SP.Logger.LogWarn("s_CSM_V_VehicleData:_CollectSkinIDs invalid skin id: " .. tostring(skin_id))
    else
      OwnedSkinIDSet[skin_id] = true
      if not seen[skin_id] then
        seen[skin_id] = true
        TargetSkinIDs[#TargetSkinIDs + 1] = skin_id
        changed = true
        if nil ~= OutAddedSkinIDs then
          OutAddedSkinIDs[#OutAddedSkinIDs + 1] = skin_id
        end
      end
    end
  end
  return changed
end

function s_CSM_V_VehicleData:_GetVehicleSkinRow(SkinID)
  if not self:_IsPositiveInteger(SkinID) then
    return nil
  end
  local SkinRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_VehicleSkinTable, SkinID)
  if type(SkinRow) ~= "table" then
    _SP.Logger.LogWarn("s_CSM_V_VehicleData:_GetVehicleSkinRow skin row not found: " .. tostring(SkinID))
    return nil
  end
  return SkinRow
end

function s_CSM_V_VehicleData:_ResolveDefaultSkinID(VehicleID)
  if not self:_IsPositiveInteger(VehicleID) then
    return nil
  end
  local SkinTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_VehicleSkinTable)
  if type(SkinTable) ~= "table" then
    _SP.Logger.LogWarn("s_CSM_V_VehicleData:_ResolveDefaultSkinID skin table unavailable, vehicle id: " .. tostring(VehicleID))
    return nil
  end
  local default_skin_id, default_sort = nil, math.huge
  for _, row in pairs(SkinTable) do
    if type(row) == "table" and tonumber(row.VehicleType) == VehicleID and self:_IsPositiveInteger(row.ID) then
      local sort = tonumber(row.Sort) or 0
      if nil == default_skin_id or default_sort > sort or sort == default_sort and default_skin_id > row.ID then
        default_skin_id, default_sort = row.ID, sort
      end
    end
  end
  if nil == default_skin_id then
    _SP.Logger.LogWarn("s_CSM_V_VehicleData:_ResolveDefaultSkinID no skin row for vehicle id: " .. tostring(VehicleID))
  end
  return default_skin_id
end

function s_CSM_V_VehicleData:_BuildEquipped(RawEquipped, OwnedByUID)
  if type(RawEquipped) ~= "table" or not self:_IsPositiveInteger(RawEquipped.uid) then
    return nil
  end
  local vehicle = OwnedByUID[RawEquipped.uid]
  if nil == vehicle then
    return nil
  end
  local skin_id = 0
  if self:_IsPositiveInteger(RawEquipped.skin_id) then
    skin_id = RawEquipped.skin_id
  else
    skin_id = self:_ResolveDefaultSkinID(vehicle.id) or 0
    _SP.Logger.LogWarn("s_CSM_V_VehicleData:_BuildEquipped missing valid skin_id, uid: " .. tostring(vehicle.uid) .. ", fallback skin id: " .. tostring(skin_id))
  end
  return {
    uid = vehicle.uid,
    id = vehicle.id,
    skin_id = skin_id
  }
end

function s_CSM_V_VehicleData:_BuildSnapshot(msg)
  local owned_by_uid, owned_list = {}, {}
  local unowned_by_id, unowned_list = {}, {}
  local owned_skin_id_set = {}
  local vehicle_data = type(msg.vehicle_data) == "table" and msg.vehicle_data or {}
  for _, data in ipairs("table" == type(vehicle_data.owned) and vehicle_data.owned or {}) do
    if type(data) == "table" and self:_IsPositiveInteger(data.uid) and self:_IsPositiveInteger(data.id) then
      local current = owned_by_uid[data.uid]
      if nil == current then
        current = {
          uid = data.uid,
          id = data.id,
          skin_ids = {}
        }
        owned_by_uid[data.uid] = current
        owned_list[#owned_list + 1] = current
      else
        current.id = data.id
      end
      self:_CollectSkinIDs(current.skin_ids, data.skin_ids, owned_skin_id_set)
    else
      _SP.Logger.LogWarn("s_CSM_V_VehicleData:_BuildSnapshot invalid owned vehicle")
    end
  end
  for _, data in ipairs("table" == type(vehicle_data.unowned) and vehicle_data.unowned or {}) do
    if type(data) == "table" and self:_IsPositiveInteger(data.id) then
      local current = unowned_by_id[data.id]
      if nil == current then
        current = {
          uid = 0,
          id = data.id,
          skin_ids = {}
        }
        unowned_by_id[data.id] = current
        unowned_list[#unowned_list + 1] = current
      end
      self:_CollectSkinIDs(current.skin_ids, data.skin_ids, owned_skin_id_set)
    else
      _SP.Logger.LogWarn("s_CSM_V_VehicleData:_BuildSnapshot invalid unowned vehicle")
    end
  end
  return owned_by_uid, owned_list, unowned_by_id, unowned_list, owned_skin_id_set, self:_BuildEquipped(msg.equipped, owned_by_uid)
end

function s_CSM_V_VehicleData:OnRecv_VehicleData(msg)
  self._DataRequestPending = false
  self:_FinishWaiting()
  if 0 ~= msg.result then
    self:_SetDataReady(false)
    self.ParentSubModule:OnProtocolErrorCode(msg.result)
    return
  end
  local owned_by_uid, owned_list, unowned_by_id, unowned_list, owned_skin_id_set, equipped = self:_BuildSnapshot(msg)
  if nil == equipped then
    self:_SetDataReady(false)
    _SP.Logger.LogError("s_CSM_V_VehicleData:OnRecv_VehicleData missing valid equipped vehicle")
    return
  end
  self._OwnedVehicleByUID = owned_by_uid
  self._OwnedVehicleList = owned_list
  self._UnownedVehicleByID = unowned_by_id
  self._UnownedVehicleList = unowned_list
  self._OwnedSkinIDSet = owned_skin_id_set
  self._EquippedVehicle = equipped
  self.bDataReady = true
  self._DelegateVehicleDataChanged:Broadcast(self.SubModuleConfig.VehicleDataChangedReason.FullData, nil)
end

function s_CSM_V_VehicleData:OnRecv_ChangeVehicle(msg)
  if 0 ~= msg.result then
    self.ParentSubModule:OnProtocolErrorCode(msg.result)
    return
  end
  if not self.bDataReady then
    self:Request_VehicleData()
    return
  end
  local vehicle = self:_IsPositiveInteger(msg.uid) and self._OwnedVehicleByUID[msg.uid] or nil
  if nil == vehicle then
    _SP.Logger.LogWarn("s_CSM_V_VehicleData:OnRecv_ChangeVehicle invalid or unknown uid: " .. tostring(msg.uid))
    self:Request_VehicleData()
    return
  end
  local skin_id = self:_IsPositiveInteger(msg.skin_id) and msg.skin_id or self:_ResolveDefaultSkinID(vehicle.id) or 0
  local current = self._EquippedVehicle
  if nil ~= current and current.uid == vehicle.uid and current.skin_id == skin_id then
    return
  end
  self._EquippedVehicle = {
    uid = vehicle.uid,
    id = vehicle.id,
    skin_id = skin_id
  }
  self._DelegateVehicleDataChanged:Broadcast(self.SubModuleConfig.VehicleDataChangedReason.EquippedChanged, _SP.DeepCopyTable(self._EquippedVehicle, {}))
end

function s_CSM_V_VehicleData:OnRecv_AddVehicle(msg)
  if not self.bDataReady then
    self:Request_VehicleData()
    return
  end
  local data = msg.new_one
  if not (type(data) == "table" and self:_IsPositiveInteger(data.uid)) or not self:_IsPositiveInteger(data.id) then
    _SP.Logger.LogWarn("s_CSM_V_VehicleData:OnRecv_AddVehicle invalid new_one")
    return
  end
  local new_skin_ids = {}
  for _, skin_id in ipairs("table" == type(data.skin_ids) and data.skin_ids or {}) do
    if self:_IsPositiveInteger(skin_id) and not self._OwnedSkinIDSet[skin_id] then
      self._OwnedSkinIDSet[skin_id] = true
      new_skin_ids[#new_skin_ids + 1] = skin_id
    end
  end
  local changed = false
  local current = self._OwnedVehicleByUID[data.uid]
  if nil == current then
    current = {
      uid = data.uid,
      id = data.id,
      skin_ids = {}
    }
    self._OwnedVehicleByUID[data.uid] = current
    self._OwnedVehicleList[#self._OwnedVehicleList + 1] = current
    changed = true
  elseif current.id ~= data.id then
    current.id = data.id
    changed = true
  end
  local added_skin_ids = {}
  if self:_CollectSkinIDs(current.skin_ids, data.skin_ids, self._OwnedSkinIDSet, added_skin_ids) then
    changed = true
  end
  if self:_RemoveUnownedVehicle(data.id) then
    changed = true
  end
  if changed then
    self._DelegateVehicleDataChanged:Broadcast(self.SubModuleConfig.VehicleDataChangedReason.VehicleAdded, _SP.DeepCopyTable(current, {}))
  end
  if #new_skin_ids > 0 then
    local added_set = {}
    for _, skin_id in ipairs(added_skin_ids) do
      added_set[skin_id] = true
    end
    for _, skin_id in ipairs(new_skin_ids) do
      if added_set[skin_id] then
        self:ShowObtainRareItemsPopup(skin_id)
      end
    end
  end
end

function s_CSM_V_VehicleData:OnRecv_HorseParam(msg)
  if nil == msg or 0 ~= msg.result then
    return
  end
  local ButlerLevel = msg.butler and msg.butler.riding_cost_reduce_ratio or 0
  self.ParentSubModule:SetHorseMountSkillExternalValue("s_CSM_V_VehicleData", "HMS_GroundStaminaSprintCost_Level", ButlerLevel)
end

function s_CSM_V_VehicleData:_RemoveUnownedVehicle(VehicleID)
  if self._UnownedVehicleByID[VehicleID] == nil then
    return false
  end
  self._UnownedVehicleByID[VehicleID] = nil
  for index = #self._UnownedVehicleList, 1, -1 do
    if self._UnownedVehicleList[index].id == VehicleID then
      table.remove(self._UnownedVehicleList, index)
    end
  end
  return true
end

function s_CSM_V_VehicleData:OnRecv_SkinAddNotify(msg)
  if not self.bDataReady then
    self:Request_VehicleData()
    return
  end
  local skin_id = nil ~= msg and msg.new_skin_id or nil
  if not self:_IsPositiveInteger(skin_id) then
    _SP.Logger.LogWarn("s_CSM_V_VehicleData:OnRecv_SkinAddNotify invalid new_skin_id: " .. tostring(skin_id))
    return
  end
  local skin_row = self:_GetVehicleSkinRow(skin_id)
  local vehicle_id = nil ~= skin_row and tonumber(skin_row.VehicleType) or nil
  if not self:_IsPositiveInteger(vehicle_id) then
    _SP.Logger.LogWarn("s_CSM_V_VehicleData:OnRecv_SkinAddNotify unknown vehicle type, skin id: " .. tostring(skin_id))
    self:Request_VehicleData()
    return
  end
  local uid = msg.uid
  local vehicle = self:_IsPositiveInteger(uid) and self._OwnedVehicleByUID[uid] or nil
  if nil ~= vehicle then
    if vehicle.id ~= vehicle_id then
      _SP.Logger.LogWarn("s_CSM_V_VehicleData:OnRecv_SkinAddNotify skin " .. tostring(skin_id) .. " does not belong to uid " .. tostring(uid))
      self:Request_VehicleData()
      return
    end
  elseif self:_IsPositiveInteger(uid) then
    _SP.Logger.LogWarn("s_CSM_V_VehicleData:OnRecv_SkinAddNotify unknown owned uid: " .. tostring(uid))
    self:Request_VehicleData()
    return
  else
    vehicle = self._UnownedVehicleByID[vehicle_id]
    if nil == vehicle then
      vehicle = {
        uid = 0,
        id = vehicle_id,
        skin_ids = {}
      }
      self._UnownedVehicleByID[vehicle_id] = vehicle
      self._UnownedVehicleList[#self._UnownedVehicleList + 1] = vehicle
    end
  end
  if self:_CollectSkinIDs(vehicle.skin_ids, {skin_id}, self._OwnedSkinIDSet) then
    self._DelegateVehicleDataChanged:Broadcast(self.SubModuleConfig.VehicleDataChangedReason.VehicleAdded, _SP.DeepCopyTable(vehicle, {}))
    if msg.reason == _SP.MsgEnum.EnmItemReason.ENM_ITEM_CHANGE_BLINDBOX_DRAW_REWARD then
      return
    end
    self:ShowObtainRareItemsPopup(skin_id)
  end
end

function s_CSM_V_VehicleData:ShowObtainRareItemsPopup(SkinID)
  if type(SkinID) ~= "number" then
    _SP.Logger.LogWarn("s_CSM_V_VehicleData:ShowObtainRareItemsPopup SkinID not number")
    return
  end
  local VehicleSkinRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_VehicleSkinTable, SkinID)
  if nil == VehicleSkinRow then
    _SP.Logger.LogError("VehicleSkinRow not found, SkinID:%s", tostring(SkinID))
    return
  end
  local ActiveParams = {
    RareItemList = {
      {
        ItemID = VehicleSkinRow.GoodsId,
        ItemConfig = {},
        Source = 0,
        IsNew = true,
        ConvertAwardList = {},
        ExtraAwardList = {},
        CharacterID = -1,
        MotiveID = -1,
        VehicleID = SkinID,
        Rare = VehicleSkinRow.SkinRarity
      }
    },
    RareItemSource = 0
  }
  local PreciousAwardShowModule = self:GetOtherSubModule("PreciousAwardShow")
  if PreciousAwardShowModule then
    PreciousAwardShowModule:EnqueueObtainRareItems(ActiveParams.RareItemList, ActiveParams.RareItemSource)
  else
    _SP.Logger.LogWarn("s_CSM_V_VehicleData:ShowObtainRareItemsPopup PreciousAwardShowModule is nil")
  end
  local ItemsidePanelModule = self:GetOtherSubModule("ItemsidePanel")
  if not ItemsidePanelModule then
    _SP.Logger.LogWarn("s_CSM_V_VehicleData:ShowObtainRareItemsPopup ItemsidePanelModule is nil")
    return
  end
  local Item = {
    id = SkinID,
    TipType = ItemsidePanelModule.SubModuleConfig.PreciousItemType.VehicleUnlock,
    bIsNew = true
  }
  ItemsidePanelModule:PushNewSideTip({Item})
end

function s_CSM_V_VehicleData:GetVehicleDataSnapshot()
  if not self.bDataReady then
    return nil
  end
  local OwnedList = {}
  for _, Vehicle in ipairs(self._OwnedVehicleList) do
    OwnedList[#OwnedList + 1] = _SP.DeepCopyTable(Vehicle, {})
  end
  local UnownedList = {}
  for _, Vehicle in ipairs(self._UnownedVehicleList) do
    UnownedList[#UnownedList + 1] = _SP.DeepCopyTable(Vehicle, {})
  end
  return {
    equipped = self._EquippedVehicle ~= nil and _SP.DeepCopyTable(self._EquippedVehicle, {}) or nil,
    vehicle_data = {owned = OwnedList, unowned = UnownedList}
  }
end

function s_CSM_V_VehicleData:IsVehicleDataReady()
  return self.bDataReady
end

function s_CSM_V_VehicleData:IsHorseSkinOwnedByItemID(ItemID)
  if not self.bDataReady then
    return false
  end
  local item_row = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_ItemTable, ItemID)
  if nil == item_row then
    return false
  end
  local skin_table = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_VehicleSkinTable) or {}
  for _, skin_row in pairs(skin_table) do
    if tonumber(skin_row.GoodsId) == ItemID and nil ~= _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_VehicleTable, skin_row.VehicleType) and self._OwnedSkinIDSet[skin_row.ID] == true then
      return true
    end
  end
  return false
end

function s_CSM_V_VehicleData:GetEquippedVehicle()
  if not self.bDataReady or self._EquippedVehicle == nil then
    return nil
  end
  local skin_id = self._EquippedVehicle.skin_id
  return {
    uid = self._EquippedVehicle.uid,
    id = self:_IsPositiveInteger(skin_id) and skin_id or nil
  }
end

function s_CSM_V_VehicleData:GetOwnedVehicleByUID(uid)
  local vehicle = self.bDataReady and self._OwnedVehicleByUID[uid] or nil
  return nil ~= vehicle and _SP.DeepCopyTable(vehicle, {}) or nil
end

function s_CSM_V_VehicleData:GetOwnedVehicleList()
  if not self.bDataReady then
    return nil
  end
  local vehicle_list = {}
  for _, vehicle in ipairs(self._OwnedVehicleList) do
    for _, skin_id in ipairs(vehicle.skin_ids) do
      vehicle_list[#vehicle_list + 1] = {
        uid = vehicle.uid,
        id = skin_id
      }
    end
  end
  return vehicle_list
end

function s_CSM_V_VehicleData:GetAllVehicleList()
  if not self.bDataReady then
    return nil
  end
  local vehicle_list, seen = {}, {}
  for _, vehicle in ipairs(self._OwnedVehicleList) do
    for _, skin_id in ipairs(vehicle.skin_ids) do
      if not seen[skin_id] then
        seen[skin_id] = true
        vehicle_list[#vehicle_list + 1] = {
          uid = vehicle.uid,
          id = skin_id,
          bUnlocked = true
        }
      end
    end
  end
  for _, vehicle in ipairs(self._UnownedVehicleList) do
    for _, skin_id in ipairs(vehicle.skin_ids) do
      if not seen[skin_id] then
        seen[skin_id] = true
        vehicle_list[#vehicle_list + 1] = {id = skin_id, bUnlocked = true}
      end
    end
  end
  return vehicle_list
end

function s_CSM_V_VehicleData:RegisterVehicleDataChangedDelegate(object, callback, ...)
  return self._DelegateVehicleDataChanged:Register(object, callback, ...)
end

function s_CSM_V_VehicleData:UnRegisterVehicleDataChangedDelegate(bind_id)
  if self._DelegateVehicleDataChanged ~= nil then
    self._DelegateVehicleDataChanged:UnRegister(bind_id)
  end
end

return s_CSM_V_VehicleData
