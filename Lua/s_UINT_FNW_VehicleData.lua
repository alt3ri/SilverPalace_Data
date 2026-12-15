local s_UINT_FNW_VehicleData = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_UINT_FNW_VehicleData:OnConstruct()
  self._vehicle_data, self._equipped = nil, nil
  self._skin_list_by_vehicle = {}
  self._uid_seed = 900000
  self.ParentSubModule:RegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_VEHICLE_DATA_RSP.cmd, self, self.FakeResponse_Data)
  self.ParentSubModule:RegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_VEHICLE_CHANGE_RSP.cmd, self, self.FakeResponse_Change)
  self.ParentSubModule:RegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_VEHICLE_ADD_NOTIFY.cmd, self, self.FakeResponse_Add)
  self.ParentSubModule:RegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_VEHICLE_SKIN_ADD_NOTIFY.cmd, self, self.FakeResponse_SkinAdd)
  self.ParentSubModule:RegisterRuntimeCmdMapping(_SP.MsgInfo.MsgType.CS_VEHICLE_DATA_REQ.cmd, _SP.MsgInfo.MsgType.SC_VEHICLE_DATA_RSP.cmd)
  self.ParentSubModule:RegisterRuntimeCmdMapping(_SP.MsgInfo.MsgType.CS_VEHICLE_CHANGE_REQ.cmd, _SP.MsgInfo.MsgType.SC_VEHICLE_CHANGE_RSP.cmd)
end

function s_UINT_FNW_VehicleData:OnInitializeNetworkData()
  local vehicle_module = self:GetOtherSubModule("Vehicle")
  self.VehicleDataSystem = vehicle_module and vehicle_module:GetSubModuleSystem("VehicleData") or nil
  self:BuildFakeData()
  if self.VehicleDataSystem ~= nil then
    self:FakeResponse_Data(self.VehicleDataSystem, self.VehicleDataSystem.OnRecv_VehicleData)
  end
end

function s_UINT_FNW_VehicleData:OnUnInitialize()
  self.ParentSubModule:UnRegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_VEHICLE_DATA_RSP.cmd)
  self.ParentSubModule:UnRegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_VEHICLE_CHANGE_RSP.cmd)
  self.ParentSubModule:UnRegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_VEHICLE_ADD_NOTIFY.cmd)
  self.ParentSubModule:UnRegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_VEHICLE_SKIN_ADD_NOTIFY.cmd)
  self.ParentSubModule:UnRegisterRuntimeCmdMapping(_SP.MsgInfo.MsgType.CS_VEHICLE_DATA_REQ.cmd)
  self.ParentSubModule:UnRegisterRuntimeCmdMapping(_SP.MsgInfo.MsgType.CS_VEHICLE_CHANGE_REQ.cmd)
  self.VehicleDataSystem, self._vehicle_data, self._equipped = nil, nil, nil
  self._skin_list_by_vehicle = {}
end

local function collect_vehicle_ids()
  local ids = {}
  local table_type = _SP.DataManager.DBConfig.TableType.P_VehicleTable
  local config = table_type and _SP.DataManager:GetTable(table_type) or nil
  if config then
    for key, row in pairs(config) do
      local id = tonumber(row and (row.ID or key))
      if id and id > 0 then
        ids[#ids + 1] = math.floor(id)
      end
    end
  end
  if 0 == #ids then
    ids = {1001}
  end
  table.sort(ids)
  return ids
end

local function collect_skin_rows_by_vehicle()
  local result = {}
  local table_type = _SP.DataManager.DBConfig.TableType.P_VehicleSkinTable
  local config = table_type and _SP.DataManager:GetTable(table_type) or nil
  if config then
    for key, row in pairs(config) do
      local skin_id = tonumber(row and (row.ID or key))
      local vehicle_id = tonumber(row and row.VehicleType)
      if skin_id and skin_id > 0 and vehicle_id and vehicle_id > 0 then
        local list = result[vehicle_id]
        if nil == list then
          list = {}
          result[vehicle_id] = list
        end
        list[#list + 1] = {
          SkinID = math.floor(skin_id),
          Sort = tonumber(row.Sort) or 0
        }
      end
    end
  end
  return result
end

local function pick_skin_id(skin_rows, claimed)
  local best_id, best_sort = nil, math.huge
  for _, entry in ipairs(skin_rows) do
    if (nil == claimed or not claimed[entry.SkinID]) and (nil == best_id or best_sort > entry.Sort or entry.Sort == best_sort and best_id > entry.SkinID) then
      best_id, best_sort = entry.SkinID, entry.Sort
    end
  end
  return best_id
end

local function shuffle(values)
  for index = #values, 2, -1 do
    local target_index = math.random(1, index)
    values[index], values[target_index] = values[target_index], values[index]
  end
end

local function contains_skin_id(skin_ids, skin_id)
  for _, value in ipairs(skin_ids) do
    if value == skin_id then
      return true
    end
  end
  return false
end

function s_UINT_FNW_VehicleData:BuildFakeData()
  local ids = collect_vehicle_ids()
  local skin_rows_by_vehicle = collect_skin_rows_by_vehicle()
  self._skin_list_by_vehicle = skin_rows_by_vehicle
  local owned, unowned = {}, {}
  shuffle(ids)
  local owned_count = math.random(1, math.max(1, math.min(2, #ids)))
  for index = 1, owned_count do
    local vehicle_id = ids[index]
    self._uid_seed = self._uid_seed + 1
    local base_skin_id = pick_skin_id(skin_rows_by_vehicle[vehicle_id] or {}, nil)
    owned[#owned + 1] = {
      uid = self._uid_seed,
      id = vehicle_id,
      skin_ids = nil ~= base_skin_id and {base_skin_id} or {}
    }
  end
  for index = owned_count + 1, #ids do
    unowned[#unowned + 1] = {
      uid = 0,
      id = ids[index],
      skin_ids = {}
    }
  end
  local equipped_vehicle = owned[math.random(1, #owned)]
  self._equipped = {
    uid = equipped_vehicle.uid,
    id = equipped_vehicle.id,
    skin_id = equipped_vehicle.skin_ids[1] or 0
  }
  self._vehicle_data = {owned = owned, unowned = unowned}
  _SP.Logger.Log(string.format("UINavigationTest VehicleData fake data rebuilt: owned=%d, unowned=%d", #owned, #unowned))
  return _SP.DeepCopyTable(self._vehicle_data, {})
end

function s_UINT_FNW_VehicleData:GetFakeData()
  return self._vehicle_data and _SP.DeepCopyTable(self._vehicle_data, {}) or nil
end

function s_UINT_FNW_VehicleData:GetCurrentData()
  if self._vehicle_data == nil then
    return nil
  end
  return {
    equipped = self._equipped and _SP.DeepCopyTable(self._equipped, {}) or nil,
    vehicle_data = _SP.DeepCopyTable(self._vehicle_data, {})
  }
end

function s_UINT_FNW_VehicleData:_BuildDataResponse()
  if self._vehicle_data == nil then
    self:BuildFakeData()
  end
  return {
    result = 0,
    equipped = self._equipped and _SP.DeepCopyTable(self._equipped, {}) or nil,
    vehicle_data = _SP.DeepCopyTable(self._vehicle_data, {})
  }
end

function s_UINT_FNW_VehicleData:FakeResponse_Data(lua_obj, callback)
  self.ParentSubModule:Call(lua_obj, callback, self:_BuildDataResponse())
end

function s_UINT_FNW_VehicleData:FakeResponse_Change(lua_obj, callback, body)
  local response = self:_BuildChangeResponse(body and tonumber(body.uid) or nil, body and tonumber(body.skin_id) or nil)
  if nil ~= response then
    self.ParentSubModule:Call(lua_obj, callback, response)
    return
  end
  self.ParentSubModule:CallWithErrorCode(lua_obj, callback)
end

function s_UINT_FNW_VehicleData:_BuildChangeResponse(uid, skin_id)
  for _, vehicle in ipairs(self._vehicle_data and self._vehicle_data.owned or {}) do
    if vehicle.uid == uid then
      local resolved_skin_id = skin_id
      if nil == resolved_skin_id or resolved_skin_id <= 0 then
        resolved_skin_id = pick_skin_id(self._skin_list_by_vehicle[vehicle.id] or {}, nil)
      end
      if nil == resolved_skin_id then
        return nil
      end
      self._equipped = {
        uid = uid,
        id = vehicle.id,
        skin_id = resolved_skin_id
      }
      return {
        result = 0,
        uid = uid,
        skin_id = resolved_skin_id
      }
    end
  end
  return nil
end

function s_UINT_FNW_VehicleData:FakeResponse_Add(_, _, body)
  local data = body and body.new_one or nil
  self:_RecordAddedVehicle(data)
end

function s_UINT_FNW_VehicleData:FakeResponse_SkinAdd(_, _, body)
  if self._vehicle_data == nil then
    return false
  end
  local skin_id = tonumber(body and body.new_skin_id)
  if nil == skin_id or skin_id <= 0 then
    return false
  end
  local vehicle_id = self:_ResolveNotifyVehicleID(tonumber(body and body.uid) or 0)
  if nil == vehicle_id then
    _SP.Logger.LogWarn("s_UINT_FNW_VehicleData:FakeResponse_SkinAdd no vehicle matched, skin id: " .. tostring(skin_id))
    return false
  end
  self:_SyncFakeSkin(vehicle_id, skin_id)
  return true
end

function s_UINT_FNW_VehicleData:_RecordAddedVehicle(data)
  if type(data) ~= "table" or tonumber(data.uid) == nil or nil == tonumber(data.id) then
    return false
  end
  if "table" ~= type(self._vehicle_data) or "table" ~= type(self._vehicle_data.owned) or "table" ~= type(self._vehicle_data.unowned) then
    return false
  end
  local uid, vehicle_id = tonumber(data.uid), tonumber(data.id)
  for _, vehicle in ipairs(self._vehicle_data.owned) do
    if vehicle.uid == uid then
      return false
    end
  end
  local skin_ids = {}
  for _, skin_id in ipairs("table" == type(data.skin_ids) and data.skin_ids or {}) do
    skin_id = tonumber(skin_id)
    if nil ~= skin_id and skin_id > 0 then
      skin_ids[#skin_ids + 1] = skin_id
    end
  end
  self._vehicle_data.owned[#self._vehicle_data.owned + 1] = {
    uid = uid,
    id = vehicle_id,
    skin_ids = skin_ids
  }
  for index = #self._vehicle_data.unowned, 1, -1 do
    if self._vehicle_data.unowned[index].id == vehicle_id then
      table.remove(self._vehicle_data.unowned, index)
    end
  end
  return true
end

function s_UINT_FNW_VehicleData:_PickUnclaimedSkinID(uid, vehicle_id)
  local claimed = {}
  for _, vehicle in ipairs(self._vehicle_data.owned) do
    if uid > 0 and vehicle.uid == uid or uid <= 0 and vehicle.id == vehicle_id then
      for _, skin_id in ipairs(vehicle.skin_ids) do
        claimed[skin_id] = true
      end
    end
  end
  for _, vehicle in ipairs(self._vehicle_data.unowned) do
    if vehicle.id == vehicle_id then
      for _, skin_id in ipairs(vehicle.skin_ids) do
        claimed[skin_id] = true
      end
    end
  end
  return pick_skin_id(self._skin_list_by_vehicle[vehicle_id] or {}, claimed)
end

function s_UINT_FNW_VehicleData:_SyncFakeSkin(vehicle_id, skin_id)
  for _, vehicle in ipairs(self._vehicle_data.owned) do
    if vehicle.id == vehicle_id then
      if not contains_skin_id(vehicle.skin_ids, skin_id) then
        vehicle.skin_ids[#vehicle.skin_ids + 1] = skin_id
      end
      return
    end
  end
  for _, vehicle in ipairs(self._vehicle_data.unowned) do
    if vehicle.id == vehicle_id then
      if not contains_skin_id(vehicle.skin_ids, skin_id) then
        vehicle.skin_ids[#vehicle.skin_ids + 1] = skin_id
      end
      return
    end
  end
  self._vehicle_data.unowned[#self._vehicle_data.unowned + 1] = {
    uid = 0,
    id = vehicle_id,
    skin_ids = {skin_id}
  }
end

function s_UINT_FNW_VehicleData:_ResolveNotifyVehicleID(uid)
  if uid > 0 then
    for _, vehicle in ipairs(self._vehicle_data.owned) do
      if vehicle.uid == uid then
        return vehicle.id
      end
    end
    return nil
  end
  if #self._vehicle_data.unowned > 0 then
    return self._vehicle_data.unowned[1].id
  end
  return nil
end

function s_UINT_FNW_VehicleData:NotifyAddedVehicleSkin(uid, skin_id)
  if self._vehicle_data == nil then
    self:BuildFakeData()
  end
  local target_uid = tonumber(uid) or 0
  if target_uid < 0 then
    target_uid = 0
  end
  local vehicle_id = self:_ResolveNotifyVehicleID(target_uid)
  if nil == vehicle_id then
    _SP.Logger.LogWarn("s_UINT_FNW_VehicleData:NotifyAddedVehicleSkin no vehicle matched, uid: " .. tostring(uid))
    return false
  end
  local resolved_skin_id = tonumber(skin_id)
  if nil == resolved_skin_id or resolved_skin_id <= 0 then
    resolved_skin_id = self:_PickUnclaimedSkinID(target_uid, vehicle_id)
  end
  if nil == resolved_skin_id then
    _SP.Logger.LogWarn("s_UINT_FNW_VehicleData:NotifyAddedVehicleSkin no unclaimed skin, vehicle id: " .. tostring(vehicle_id))
    return false
  end
  self:_SyncFakeSkin(vehicle_id, resolved_skin_id)
  self.ParentSubModule:NotifyPak(_SP.MsgInfo.MsgType.SC_VEHICLE_SKIN_ADD_NOTIFY, {uid = target_uid, new_skin_id = resolved_skin_id})
  return true
end

return s_UINT_FNW_VehicleData
