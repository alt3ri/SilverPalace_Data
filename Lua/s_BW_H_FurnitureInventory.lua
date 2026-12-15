local s_BW_H_FurnitureInventory = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local TypeConfig = require("Global/GlobalSystem/NetWorkManager/ConnectInfo/TypeConfig")

local function IsPositiveInteger(Value)
  return type(Value) == "number" and Value > 0 and Value < math.huge and 0 == Value % 1
end

function s_BW_H_FurnitureInventory:OnConstruct()
  self._Inventory = nil
  self._InventoryByFurnitureID = {}
  self._bWasDisconnected = false
  self._InventoryChangedDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self._InventoryRspHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_FURNITURE_GET_INVENTORY_RSP.cmd, self, self.OnRecv_FurnitureGetInventory)
  self._InventoryNtfHandle = _SP.NetWork:RegisterNetHandler(_SP.MsgInfo.MsgType.SC_FURNITURE_INVENTORY_NTF.cmd, self, self.OnRecv_FurnitureInventory)
  self._DisconnectedHandle = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.DisConnected, self, self._OnDisconnected)
  self._EstablishedHandle = _SP.NetWork:RegisterNetHandler(TypeConfig.ConnectEvent.OnEstablish, self, self._OnEstablished)
end

function s_BW_H_FurnitureInventory:OnInitializeNetworkData(WaitingList)
  self:Req_FurnitureGetInventory()
end

function s_BW_H_FurnitureInventory:OnClear(WaitingList)
  self._bWasDisconnected = false
  self:_ClearInventory()
end

function s_BW_H_FurnitureInventory:OnUnInitialize()
  _SP.NetWork:UnRegisterNetHandler(self._InventoryRspHandle)
  _SP.NetWork:UnRegisterNetHandler(self._InventoryNtfHandle)
  _SP.NetWork:UnRegisterNetHandler(self._DisconnectedHandle)
  _SP.NetWork:UnRegisterNetHandler(self._EstablishedHandle)
  self._InventoryRspHandle = nil
  self._InventoryNtfHandle = nil
  self._DisconnectedHandle = nil
  self._EstablishedHandle = nil
  self._Inventory = nil
  self._InventoryByFurnitureID = {}
  self._bWasDisconnected = false
  self._InventoryChangedDelegate:RemoveAll()
  self._InventoryChangedDelegate = nil
end

function s_BW_H_FurnitureInventory:Req_FurnitureGetInventory()
  if not _SP.NetWork:IsNetMode() then
    return false
  end
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_FURNITURE_GET_INVENTORY_REQ, {}, false)
  return true
end

function s_BW_H_FurnitureInventory:OnRecv_FurnitureGetInventory(Msg)
  if nil == Msg then
    return
  end
  if 0 ~= Msg.result then
    self.ParentSubModule:OnProtocolErrorCode("FurnitureGetInventory", Msg.result)
    return
  end
  self:_ReplaceInventory(Msg.inventory or {})
end

function s_BW_H_FurnitureInventory:OnRecv_FurnitureInventory(Msg)
  if nil ~= Msg then
    self:_ReplaceInventory(Msg.inventory or {})
  end
end

function s_BW_H_FurnitureInventory:_ReplaceInventory(Inventory)
  self._Inventory = _SP.DeepCopyTable(Inventory, {})
  self._InventoryByFurnitureID = {}
  for _, Entry in ipairs(self._Inventory) do
    local FurnitureID = tonumber(Entry.furniture_id)
    if IsPositiveInteger(FurnitureID) then
      self._InventoryByFurnitureID[FurnitureID] = Entry
    end
  end
  self._InventoryChangedDelegate:Broadcast(self:GetFurnitureInventorySnapshot())
end

function s_BW_H_FurnitureInventory:_ClearInventory()
  self._Inventory = nil
  self._InventoryByFurnitureID = {}
  self._InventoryChangedDelegate:Broadcast({})
end

function s_BW_H_FurnitureInventory:_OnDisconnected()
  self._bWasDisconnected = true
  self:_ClearInventory()
end

function s_BW_H_FurnitureInventory:_OnEstablished()
  if self._bWasDisconnected then
    self._bWasDisconnected = false
    self:Req_FurnitureGetInventory()
  end
end

function s_BW_H_FurnitureInventory:GetFurnitureInventorySnapshot()
  if self._Inventory == nil then
    return nil
  end
  return _SP.DeepCopyTable(self._Inventory, {})
end

function s_BW_H_FurnitureInventory:GetFurnitureCountByItemID(ItemID)
  if not IsPositiveInteger(ItemID) or self._Inventory == nil then
    return 0
  end
  local ItemRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_ItemTable, ItemID)
  if nil == ItemRow or ItemRow.UseType ~= _SP.DataManager.DataEnumTypeConfig.UseEffectType.ConvertFurniture then
    return 0
  end
  local FurnitureID = type(ItemRow.Param) == "table" and tonumber(ItemRow.Param[1]) or nil
  if not IsPositiveInteger(FurnitureID) then
    return 0
  end
  local Entry = self._InventoryByFurnitureID[FurnitureID]
  return nil ~= Entry and (tonumber(Entry.count) or 0) or 0
end

function s_BW_H_FurnitureInventory:RegisterFurnitureInventoryChangedDelegate(LuaObject, Callback, ...)
  return self._InventoryChangedDelegate:Register(LuaObject, Callback, ...)
end

function s_BW_H_FurnitureInventory:UnRegisterFurnitureInventoryChangedDelegate(BindID)
  if self._InventoryChangedDelegate ~= nil then
    self._InventoryChangedDelegate:UnRegister(BindID)
  end
end

return s_BW_H_FurnitureInventory
