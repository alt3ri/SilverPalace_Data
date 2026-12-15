local FakeNetWorkManager = require("Global/GlobalSystem/NetWorkManager/Mgr/g_NetWorkManager"):New()

function FakeNetWorkManager:OnInitialize()
  self.holdKeyMap = {}
  self.waitingReposeName = {}
  self.CoreTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self.OnCoreTick)
end

function FakeNetWorkManager:RegisterNetHandler(eventkey, luaobject, callback)
  if not self.holdKeyMap then
    self.holdKeyMap = {}
  end
  self.holdKeyMap[eventkey] = {luaobject, callback}
end

function FakeNetWorkManager:SendPak(MsgTypeInfo, body, lockSend, LocalMode, ResPonse)
  if not self.holdKeyMap then
    self.holdKeyMap = {}
  end
  for name, value in pairs(_SP.MsgInfo.MsgMap) do
    if value.cmd == MsgTypeInfo.cmd and self.holdKeyMap[value.res] and self[name] then
      self.waitingReposeName[#self.waitingReposeName + 1] = name
    end
  end
end

function FakeNetWorkManager:OnCoreTick()
  for _, waitingResponseName in ipairs(self.waitingReposeName) do
    local function errorFunc(errorinfo)
      _SP.Logger.LogWarn("FakeNetWorkManager:SendPak " .. tostring(errorinfo))
    end
    
    local resID = _SP.MsgInfo.MsgMap[waitingResponseName].res
    xpcall(self[waitingResponseName], errorFunc, self, self.holdKeyMap[resID][1], self.holdKeyMap[resID][2])
  end
  self.waitingReposeName = {}
end

function FakeNetWorkManager:CHARACTER_LIST(luaObject, callback)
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
    _SP.Logger.LogWarn("FakeNetWorkManager:CHARACTER_LIST " .. tostring(errorinfo))
  end
  
  xpcall(callback, errorFunc, luaObject, msg)
end

function FakeNetWorkManager:COLLECTION_GET_LIST(luaObject, callback)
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
    _SP.Logger.LogWarn("FakeNetWorkManager:COLLECTION_GET_LIST " .. tostring(errorinfo))
  end
  
  xpcall(callback, errorFunc, luaObject, msg)
end

return FakeNetWorkManager
