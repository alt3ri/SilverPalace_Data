local s_UINT_FNW_FakeNetWorkCommonSystem = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_UINT_FNW_FakeNetWorkCommonSystem:OnConstruct()
  self.CommonResponse = {}
end

function s_UINT_FNW_FakeNetWorkCommonSystem:OnInitialize()
  self:RegisterCommonFakeNetHandler(_SP.MsgInfo.MsgType.SC_RES_CHARACTER_LIST.cmd, self.CHARACTER_LIST)
  self:RegisterCommonFakeNetHandler(_SP.MsgInfo.MsgType.SC_COLLECTION_GET_LIST.cmd, self.COLLECTION_GET_LIST)
  self:RegisterCommonFakeNetHandler(_SP.MsgInfo.MsgType.SC_SHOP_BUY.cmd, self.SHOP_BUY)
  self:RegisterCommonFakeNetHandler(_SP.MsgInfo.MsgType.SC_CHARGE_GOODS_LIST.cmd, self.CHARGE_GOODS_LIST)
  self:RegisterCommonFakeNetHandler(_SP.MsgInfo.MsgType.SC_CHARGE_GOODS_ORDER.cmd, self.CHARGE_GOODS_ORDER)
  self:RegisterCommonFakeNetHandler(_SP.MsgInfo.MsgType.SC_WANTED_SHOP_BUY_RES.cmd, self.WANTED_SHOP_BUY_RES)
end

function s_UINT_FNW_FakeNetWorkCommonSystem:OnUnInitialize()
  self:UnRegisterAllCommonFakeNetHandler()
end

function s_UINT_FNW_FakeNetWorkCommonSystem:RegisterCommonFakeNetHandler(requestCmd, callback)
  local register = _SP.NetWork.RegisterFakeNetHandler
  if nil == register then
    _SP.Logger.LogWarn("s_UINT_FNW_FakeNetWorkCommonSystem:RegisterCommonFakeNetHandler: NetWork not support RegisterCommonFakeNetHandler")
    return
  end
  
  local function errorFunc(errorinfo)
    _SP.Logger.LogWarn("s_UINT_FNW_FakeNetWorkCommonSystem:RegisterCommonFakeNetHandler " .. tostring(errorinfo))
  end
  
  xpcall(register, errorFunc, _SP.NetWork, requestCmd, self, callback)
  self.CommonResponse[requestCmd] = true
end

function s_UINT_FNW_FakeNetWorkCommonSystem:UnRegisterAllCommonFakeNetHandler()
  local unregister = _SP.NetWork.UnRegisterFakeNetHandler
  if nil == unregister then
    _SP.Logger.LogWarn("s_UINT_FNW_FakeNetWorkCommonSystem:UnRegisterAllCommonFakeNetHandler: NetWork not support UnRegisterFakeNetHandler")
    return
  end
  
  local function errorFunc(errorinfo)
    _SP.Logger.LogWarn("s_UINT_FNW_FakeNetWorkCommonSystem:UnRegisterAllCommonFakeNetHandler " .. tostring(errorinfo))
  end
  
  for requestCmd, _ in pairs(self.CommonResponse) do
    xpcall(unregister, errorFunc, _SP.NetWork, requestCmd)
  end
  self.CommonResponse = {}
end

function s_UINT_FNW_FakeNetWorkCommonSystem:CHARACTER_LIST(luaObject, callback)
  local msg = {
    list = {
      [1] = {
        character_id = 1,
        level = 5,
        exp = 0,
        star = 1,
        current_hp = 10000,
        permanent_liquid = 0,
        weapon_bindid = 0
      },
      [2] = {
        character_id = 2,
        level = 1,
        exp = 0,
        star = 1,
        current_hp = 10000,
        permanent_liquid = 0,
        weapon_bindid = 0
      }
    },
    teams = {
      [1] = {
        characters = {1}
      }
    },
    current_team = 1
  }
  
  local function errorFunc(errorinfo)
    _SP.Logger.LogWarn("s_UINT_FNW_FakeNetWorkCommonSystem:CHARACTER_LIST " .. tostring(errorinfo))
  end
  
  xpcall(callback, errorFunc, luaObject, msg)
end

function s_UINT_FNW_FakeNetWorkCommonSystem:COLLECTION_GET_LIST(luaObject, callback)
  local msg = {}
  msg.item_list = {}
  msg.result = 0
  local CollectionObjectTable = _SP.DataManager.DBConfig.TableType.P_WorldCollectObjTable
  local CollectionObjectConfig = _SP.DataManager:GetTable(CollectionObjectTable)
  if CollectionObjectConfig then
    local uniqueID = 0
    for ID, value in pairs(CollectionObjectConfig) do
      local item = {
        uniq_id = uniqueID,
        locate_id = ID,
        cfg_id = value.TemplateID,
        gen_ts = 0,
        reward_ts = -1,
        destroy_ts = -1,
        type = value.CollectType,
        block_id = value.BlockID,
        location = {
          x = value.PosX,
          y = value.PosY,
          z = value.PosZ
        },
        collect_type = "ECOLLECT_NORMAL",
        rotation = {
          pitch = value.Pitch,
          yaw = value.Direction,
          roll = value.Roll
        },
        from_id = 0,
        from_location = {
          x = value.PosX,
          y = value.PosY,
          z = value.PosZ
        },
        from_type = "ECOLLECT_NORMAL",
        locate_type = "ECOLLECT_LOCATE_TABLE"
      }
      msg.item_list[#msg.item_list + 1] = item
      uniqueID = uniqueID + 1
    end
  end
  
  local function errorFunc(errorinfo)
    _SP.Logger.LogWarn("s_UINT_FNW_FakeNetWorkCommonSystem:COLLECTION_GET_LIST " .. tostring(errorinfo))
  end
  
  xpcall(callback, errorFunc, luaObject, msg)
end

function s_UINT_FNW_FakeNetWorkCommonSystem:SHOP_BUY(luaObject, callback, body)
  local msg = {}
  msg.result = 0
  msg.shop_id = body.shop_id
  msg.goods = body.goods
  
  local function errorFunc(errorinfo)
    _SP.Logger.LogWarn("s_UINT_FNW_FakeNetWorkCommonSystem:SHOP_BUY " .. tostring(errorinfo))
  end
  
  xpcall(callback, errorFunc, luaObject, msg)
end

function s_UINT_FNW_FakeNetWorkCommonSystem:CHARGE_GOODS_LIST(luaObject, callback, body)
  _SP.Logger.Log("s_UINT_FNW_FakeNetWorkCommonSystem:CHARGE_GOODS_LIST")
  local msg = {}
  msg.result = 0
  local retPayTable = {}
  local templates = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_ChargeAwardTable)
  local item = {}
  for k, v in pairs(templates) do
    item.id = v.ID
    item.charge_type = templates[v.ID].ChargeType
    item.sub_id = templates[v.ID].SubID
    item.currency = templates[v.ID].Currency
    item.real_price = templates[v.ID].RealPrice
    item.is_show = true
    item.areas_id = templates[v.ID].AreasID
    item.start_time = templates[v.ID].StartTime
    item.end_time = templates[v.ID].EndTime
    item.period_type = templates[v.ID].PeriodType
    item.period_num = templates[v.ID].PeriodNum
    item.is_first_charge = templates[v.ID].isFirstCharge
    retPayTable[v.ID] = item
    item = {}
  end
  msg.goods_list = retPayTable
  
  local function errorFunc(errorinfo)
    _SP.Logger.LogWarn("s_UINT_FNW_FakeNetWorkCommonSystem:CHARGE_GOODS_LIST " .. tostring(errorinfo))
  end
  
  xpcall(callback, errorFunc, luaObject, msg)
end

function s_UINT_FNW_FakeNetWorkCommonSystem:CHARGE_GOODS_ORDER(luaObject, callback, body)
  _SP.Logger.Log("s_UINT_FNW_FakeNetWorkCommonSystem:CHARGE_GOODS_ORDER")
  local goodsId = body.goods_id
  local strGoodsId = tostring(goodsId)
  local templates = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_ChargeAwardTable)
  local template = templates[goodsId]
  local developer_payload = "test_dev_payload" .. strGoodsId
  local price = template.RealPrice or 0
  local currency = template.Currency or "CNY"
  local oerderId = "test_oreder_id" .. strGoodsId
  
  local function errorFunc(errorinfo)
    _SP.Logger.LogWarn("s_UINT_FNW_FakeNetWorkCommonSystem:CHARGE_GOODS_ORDER " .. tostring(errorinfo))
  end
  
  local orderMsg = {}
  orderMsg.result = 0
  orderMsg.goods_id = goodsId
  orderMsg.currency = currency
  orderMsg.price = price
  orderMsg.developer_payload = developer_payload
  orderMsg.notify_id = "test_notify_id_" .. strGoodsId
  orderMsg.order_sign = "test_order_sign" .. strGoodsId
  xpcall(callback, errorFunc, luaObject, orderMsg)
  local FakeDataModule = _SP.ModuleManager.CurrentModule.SubModules.FakeDataManager
  local payResult = FakeDataModule.payResult or 1
  local payErrorCode = FakeDataModule.payErrorCode or 0
  local payAmount = price
  _SP.PaymentSystem:OnOrderCreateResBySDK(payResult, oerderId, payErrorCode, {}, developer_payload, payAmount, 0, 0, 0)
  if 1 ~= payResult then
    return
  end
  local finishMsg = {}
  finishMsg.result = 0
  finishMsg.developer_payload = developer_payload
  finishMsg.order_sign = oerderId
  finishMsg.goods_id = goodsId
  _SP.PaymentSystem:OnShippedNotify(finishMsg)
end

function s_UINT_FNW_FakeNetWorkCommonSystem:WANTED_SHOP_BUY_RES(luaObject, callback, body)
  local msg = {}
  msg.result = 0
  msg.shop_id = body.shop_id
  
  local function errorFunc(errorinfo)
    _SP.Logger.LogWarn("s_UINT_FNW_FakeNetWorkCommonSystem:WANTED_SHOP_BUY_RES " .. tostring(errorinfo))
  end
  
  xpcall(callback, errorFunc, luaObject, msg)
end

return s_UINT_FNW_FakeNetWorkCommonSystem
