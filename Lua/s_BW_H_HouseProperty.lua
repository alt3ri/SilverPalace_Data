local s_BW_H_HouseProperty = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_BW_H_HouseProperty:OnConstruct()
  self.PropertyData = {}
  self.PropertyChangeDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
end

function s_BW_H_HouseProperty:OnInitialize()
end

function s_BW_H_HouseProperty:OnUnInitialize()
  if self.PropertyChangeDelegate then
    self.PropertyChangeDelegate:RemoveAll()
    self.PropertyChangeDelegate = nil
  end
end

function s_BW_H_HouseProperty:OnInitializeNetworkData(WaitingList)
end

function s_BW_H_HouseProperty:OnOtherHouseSysInfoChange(HouseSysInfo, IsInit)
  local PropertyTypeConfig = _SP.CommonEnumType.HousePropertyTypeEnum
  if IsInit then
    self.PropertyData[PropertyTypeConfig.Famous] = HouseSysInfo.attr_fame
    self.PropertyData[PropertyTypeConfig.Positive] = HouseSysInfo.attr_positive
    self.PropertyData[PropertyTypeConfig.Passenger] = HouseSysInfo.attr_passenger
    return
  end
  local house_sys_info = HouseSysInfo
  if not house_sys_info then
    return
  end
  local ChangedProperties = {}
  local PropertyTypeConfig = _SP.CommonEnumType.HousePropertyTypeEnum
  local attr_fame = house_sys_info.attr_fame
  if attr_fame then
    local OldFamous = self.PropertyData[PropertyTypeConfig.Famous] or 0
    if OldFamous ~= attr_fame then
      table.insert(ChangedProperties, PropertyTypeConfig.Famous)
    end
    self.PropertyData[PropertyTypeConfig.Famous] = attr_fame
  end
  local attr_positive = house_sys_info.attr_positive
  if attr_positive then
    local OldPositive = self.PropertyData[PropertyTypeConfig.Positive] or 0
    if OldPositive ~= attr_positive then
      table.insert(ChangedProperties, PropertyTypeConfig.Positive)
    end
    self.PropertyData[PropertyTypeConfig.Positive] = attr_positive
  end
  local attr_passenger = house_sys_info.attr_passenger
  if attr_passenger then
    local OldPassenger = self.PropertyData[PropertyTypeConfig.Passenger] or 0
    if OldPassenger ~= attr_passenger then
      table.insert(ChangedProperties, PropertyTypeConfig.Passenger)
    end
    self.PropertyData[PropertyTypeConfig.Passenger] = attr_passenger
  end
  if #ChangedProperties > 0 then
    self.PropertyChangeDelegate:Broadcast(ChangedProperties)
  end
end

function s_BW_H_HouseProperty:GetPropertyValue(PropertyType)
  return self.PropertyData[PropertyType] or 0
end

return s_BW_H_HouseProperty
