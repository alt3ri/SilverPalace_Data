local s_CSM_V_VehicleBuff = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_V_VehicleBuff:OnConstruct(waitingList)
  self._buff_id_set = {}
end

function s_CSM_V_VehicleBuff:OnInitialize(waitingList)
  self._role_manager_module = self:GetOtherSubModule("RoleManager")
  self._outside_buff_module = self:GetOtherSubModule("OutsideBuff")
  if self._outside_buff_module ~= nil then
    self._outside_buff_update_bind_id = self._outside_buff_module:RegisterOnOutsideBuffUpdate(self, self._OnOutsideBuffUpdate)
  end
  self._vehicle_data_changed_bind_id = self.ParentSubModule:RegisterVehicleDataChangedDelegate(self, self._OnVehicleDataChanged)
end

function s_CSM_V_VehicleBuff:OnActive()
  self:_RefreshOutsideBuff()
end

function s_CSM_V_VehicleBuff:OnClear(waitingList)
end

function s_CSM_V_VehicleBuff:OnUnInitialize()
  if self._outside_buff_module ~= nil and nil ~= self._outside_buff_update_bind_id then
    self._outside_buff_module:UnRegisterOnOutsideBuffUpdate(self._outside_buff_update_bind_id)
    self._outside_buff_update_bind_id = nil
  end
  if nil ~= self._vehicle_data_changed_bind_id then
    self.ParentSubModule:UnRegisterVehicleDataChangedDelegate(self._vehicle_data_changed_bind_id)
    self._vehicle_data_changed_bind_id = nil
  end
  self:ClearBuff()
end

function s_CSM_V_VehicleBuff:_RefreshOutsideBuff()
  if self._outside_buff_module == nil then
    return
  end
  local buff_data_map = self._outside_buff_module:GetOutsideBuffDataMap()
  if nil == buff_data_map then
    return
  end
  self:ClearBuff()
  for _, buff_data in pairs(buff_data_map) do
    if buff_data.IsActive then
      self:ApplyBuff(buff_data.ID, true)
    end
  end
end

function s_CSM_V_VehicleBuff:_OnOutsideBuffUpdate(buff_data)
  _SP.Logger.LogWithGFrameNumber("s_CSM_V_VehicleBuff:_OnOutsideBuffUpdate: %s", _SP.TableToString(buff_data, 1))
  if self:IsBuffApplying(buff_data.ID) then
    if not buff_data.IsActive then
      self:CancelBuff(buff_data.ID, true)
    end
  elseif buff_data.IsActive then
    self:ApplyBuff(buff_data.ID, true)
  end
end

function s_CSM_V_VehicleBuff:_OnVehicleDataChanged(reason, data)
  self:_RefreshOutsideBuff()
end

function s_CSM_V_VehicleBuff:IsBuffCanApply(buff_id, try)
  local buff_cfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_OutsideBuffTable, buff_id)
  if nil == buff_cfg then
    if not try then
      _SP.Logger.LogWarn("s_CSM_V_VehicleBuff:IsBuffCanApply: P_OutsideBuffTable row not found by ID = %s", tostring(buff_id))
    end
    return false
  end
  if buff_cfg.TargetType ~= _SP.DataManager.DataEnumTypeConfig.BuffTargetType.Vehicle then
    if not try then
      _SP.Logger.LogWarn("s_CSM_V_VehicleBuff:IsBuffCanApply: Buff (ID = %s) target is not vehicle !", tostring(buff_id))
    end
    return false
  end
  local target_params = buff_cfg.TargetParams
  if type(target_params) ~= "table" or #target_params <= 0 then
    return true
  end
  local equipped_vehicle = self.ParentSubModule:GetEquippedVehicle()
  if nil == equipped_vehicle then
    if not try then
      _SP.Logger.LogWarn("s_CSM_V_VehicleBuff:IsBuffCanApply: No equipped vehicle found and buff (ID = %s) can only apply to vehicle { %s }", tostring(buff_id), table.concat(buff_cfg.TargetParams, ", "))
    end
    return false
  end
  for _, vehicle_id in ipairs(target_params) do
    if vehicle_id == equipped_vehicle.id then
      return true
    end
  end
  if not try then
    _SP.Logger.LogWarn("s_CSM_V_VehicleBuff:IsBuffCanApply: Buff (ID = %s) can only apply to vehicle { %s }", tostring(buff_id), table.concat(buff_cfg.TargetParams, ", "))
  end
  return false
end

function s_CSM_V_VehicleBuff:IsBuffApplying(buff_id)
  return self._buff_id_set[buff_id] == true
end

function s_CSM_V_VehicleBuff:GetApplyingBuffIDList(out_buff_id_list)
  if type(out_buff_id_list) ~= "table" then
    out_buff_id_list = {}
  end
  for buff_id, _ in pairs(self._buff_id_set) do
    out_buff_id_list[#out_buff_id_list + 1] = buff_id
  end
  table.sort(out_buff_id_list)
  return out_buff_id_list
end

function s_CSM_V_VehicleBuff:ApplyBuff(buff_id, try)
  if self._role_manager_module == nil then
    _SP.Logger.LogError("s_CSM_V_VehicleBuff:ApplyBuff: RoleManager not found !")
    return false
  end
  if self:IsBuffApplying(buff_id) then
    if not try then
      _SP.Logger.LogWarn("s_CSM_V_VehicleBuff:ApplyBuff: Buff (ID = %s) is applying !", tostring(buff_id))
    end
    return false
  end
  if not self:IsBuffCanApply(buff_id, try) then
    return false
  end
  if self._role_manager_module:ApplyVehicleBuff(buff_id) then
    _SP.Logger.LogWithGFrameNumber("s_CSM_V_VehicleBuff:ApplyBuff: Successfully apply buff %s", tostring(buff_id))
    self._buff_id_set[buff_id] = true
    return true
  end
  return false
end

function s_CSM_V_VehicleBuff:CancelBuff(buff_id, try)
  if self._role_manager_module == nil then
    _SP.Logger.LogError("s_CSM_V_VehicleBuff:ApplyBuff: RoleManager not found !")
    return false
  end
  if not self:IsBuffApplying(buff_id) then
    if not try then
      _SP.Logger.LogWarn("s_CSM_V_VehicleBuff:ApplyBuff: Buff (ID = %s) is not applied !", tostring(buff_id))
    end
    return false
  end
  _SP.Logger.LogWithGFrameNumber("s_CSM_V_VehicleBuff:CancelBuff: Cancel buff %s", tostring(buff_id))
  self._buff_id_set[buff_id] = nil
  return self._role_manager_module:CancelVehicleBuff(buff_id)
end

function s_CSM_V_VehicleBuff:ClearBuff()
  _SP.Logger.LogWithGFrameNumber("s_CSM_V_VehicleBuff:ClearBuff: {%s}", table.concat(self:GetApplyingBuffIDList(), ", "))
  _SP.SPUtil.ResetTable(self._buff_id_set)
  if self._role_manager_module ~= nil then
    self._role_manager_module:ClearVehicleBuffs()
  end
end

return s_CSM_V_VehicleBuff
