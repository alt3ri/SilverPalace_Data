local s_UINT_FNW_HouseData = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local ProtoCommMacroEnum = require("Global.GlobalSystem.NetWorkManager.ProtoCommMacroEnum")
local EnmHouseState = ProtoCommMacroEnum.EnmHouseState

function s_UINT_FNW_HouseData:OnConstruct()
  self.ParentSubModule:RegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_RES_HOUSE_INFO.cmd, self, self.FakeResponse_HouseInfo)
  self.ParentSubModule:RegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_UNLOCK_HOUSE_RSP.cmd, self, self.FakeResponse_UnlockHouse)
  self.ParentSubModule:RegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_RES_BUY_HOUSE.cmd, self, self.FakeResponse_BuyHouse)
  self.ParentSubModule:RegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_RES_UPGRADE_HOUSE.cmd, self, self.FakeResponse_UpgradeHouse)
  self.ParentSubModule:RegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_RES_CLAIM_HOUSE_INCOME.cmd, self, self.FakeResponse_ClaimHouseIncome)
  self.ParentSubModule:RegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_DISPATCH_CHARACTER_TO_HOUSE_RSP.cmd, self, self.FakeResponse_DispatchCharacter)
  self.ParentSubModule:RegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_BATCH_DISPATCH_CHARACTER_RSP.cmd, self, self.FakeResponse_BatchDispatchCharacter)
  self.ParentSubModule:RegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_EXIT_CHARACTER_FROM_HOUSE_RSP.cmd, self, self.FakeResponse_ExitCharacter)
  self.ParentSubModule:RegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_CLAIM_DISPATCH_REWARD_RSP.cmd, self, self.FakeResponse_ClaimDispatchReward)
  self.ParentSubModule:RegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_BATCH_CLAIM_DISPATCH_REWARD_RSP.cmd, self, self.FakeResponse_BatchClaimDispatchReward)
  self.ParentSubModule:RegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_STATION_INTERIOR_RESIDENT_RSP.cmd, self, self.FakeResponse_StationInteriorResident)
  self.ParentSubModule:RegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_HOUSE_INTERIOR_CHAR_INTERACT_RSP.cmd, self, self.FakeResponse_HouseInteriorCharInteract)
  self.ParentSubModule:RegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_HOUSE_INTERIOR_TASK_INFO_RSP.cmd, self, self.FakeResponse_HouseInteriorTaskInfo)
  self.ParentSubModule:RegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_HOUSE_INTERIOR_TASK_CLAIM_RSP.cmd, self, self.FakeResponse_HouseInteriorTaskClaim)
  self.ParentSubModule:RegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_HOUSE_INTERIOR_CHAPTER_CLAIM_RSP.cmd, self, self.FakeResponse_HouseInteriorChapterClaim)
  self.ParentSubModule:RegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_UPGRADE_HOUSE_SYS_RSP.cmd, self, self.FakeResponse_UpgradeHouseSys)
  self.ParentSubModule:RegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_CLAIM_HOUSE_TARGET_GROUP_REWARD_RSP.cmd, self, self.FakeResponse_ClaimTargetGroupReward)
  self.ParentSubModule:RegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_HOUSE_SHOP_INFO_RSP.cmd, self, self.FakeResponse_ShopInfo)
  self.ParentSubModule:RegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_BUY_HOUSE_SHOP_GOODS_RSP.cmd, self, self.FakeResponse_BuyShopGoods)
  self.ParentSubModule:RegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_REFRESH_HOUSE_SHOP_GOODS_RSP.cmd, self, self.FakeResponse_RefreshShopGoods)
end

function s_UINT_FNW_HouseData:OnInitialize()
  self._dispatchDuration = 60
  self:_initHouseData()
  self:_initHouseSysInfo()
  self:_initShopData()
end

function s_UINT_FNW_HouseData:OnUnInitialize()
  self.ParentSubModule:UnRegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_RES_HOUSE_INFO.cmd)
  self.ParentSubModule:UnRegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_UNLOCK_HOUSE_RSP.cmd)
  self.ParentSubModule:UnRegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_RES_BUY_HOUSE.cmd)
  self.ParentSubModule:UnRegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_RES_UPGRADE_HOUSE.cmd)
  self.ParentSubModule:UnRegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_RES_CLAIM_HOUSE_INCOME.cmd)
  self.ParentSubModule:UnRegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_DISPATCH_CHARACTER_TO_HOUSE_RSP.cmd)
  self.ParentSubModule:UnRegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_BATCH_DISPATCH_CHARACTER_RSP.cmd)
  self.ParentSubModule:UnRegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_EXIT_CHARACTER_FROM_HOUSE_RSP.cmd)
  self.ParentSubModule:UnRegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_CLAIM_DISPATCH_REWARD_RSP.cmd)
  self.ParentSubModule:UnRegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_BATCH_CLAIM_DISPATCH_REWARD_RSP.cmd)
  self.ParentSubModule:UnRegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_STATION_INTERIOR_RESIDENT_RSP.cmd)
  self.ParentSubModule:UnRegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_HOUSE_INTERIOR_CHAR_INTERACT_RSP.cmd)
  self.ParentSubModule:UnRegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_HOUSE_INTERIOR_TASK_INFO_RSP.cmd)
  self.ParentSubModule:UnRegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_HOUSE_INTERIOR_TASK_CLAIM_RSP.cmd)
  self.ParentSubModule:UnRegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_HOUSE_INTERIOR_CHAPTER_CLAIM_RSP.cmd)
  self.ParentSubModule:UnRegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_UPGRADE_HOUSE_SYS_RSP.cmd)
  self.ParentSubModule:UnRegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_CLAIM_HOUSE_TARGET_GROUP_REWARD_RSP.cmd)
  self.ParentSubModule:UnRegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_HOUSE_SHOP_INFO_RSP.cmd)
  self.ParentSubModule:UnRegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_BUY_HOUSE_SHOP_GOODS_RSP.cmd)
  self.ParentSubModule:UnRegisterFakeNetHandler(_SP.MsgInfo.MsgType.SC_REFRESH_HOUSE_SHOP_GOODS_RSP.cmd)
  self._houseList = nil
  self._houseSysInfo = nil
  self._shopData = nil
  self._InteriorTaskConfigById = nil
  self._InteriorTaskDataById = nil
  self._InteriorTaskIdsByChapterId = nil
  self._InteriorChapterDataById = nil
  self._InteriorMilestoneConfigByChapterId = nil
  self._InteriorClaimedMilestonesByChapterId = nil
end

function s_UINT_FNW_HouseData:_initHouseData()
  self._houseList = {}
  local houseTblInfo = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_HouseTable)
  if not houseTblInfo then
    _SP.Logger.LogCfgError("P_HouseTable", nil, nil, "s_UINT_FNW_HouseData:_initHouseData P_HouseTable not found, using fallback data")
    self:_initFallbackHouseData()
    return
  end
  local index = 0
  for _, houseInfo in pairs(houseTblInfo) do
    local houseID = houseInfo.ID
    index = index + 1
    local state = EnmHouseState.ENM_HOUSE_STATE_INVALID
    if index <= 3 then
      state = EnmHouseState.ENM_HOUSE_STATE_OPEN
    elseif index <= 5 then
      state = EnmHouseState.ENM_HOUSE_STATE_PURCHASED
    elseif index <= 8 then
      state = EnmHouseState.ENM_HOUSE_STATE_UNLOCKED
    end
    local currentTime = _SP.GameTimeClockSystem:GetCurrentTimeInSeconds()
    local fakeHouseInfo = {
      house_id = houseID,
      state = state,
      level = state == EnmHouseState.ENM_HOUSE_STATE_OPEN and 3 or 1,
      attr_fame = 100,
      attr_positive = 80,
      attr_passenger = 60,
      income = state == EnmHouseState.ENM_HOUSE_STATE_OPEN and 500 or 0,
      char_uid = {},
      dispatch_time = 0,
      last_settle_time = state == EnmHouseState.ENM_HOUSE_STATE_OPEN and currentTime - 3600 or 0,
      income_per_minute = state == EnmHouseState.ENM_HOUSE_STATE_OPEN and 600 or 0,
      intel_income_per_minute = 0,
      intel_pending_income = 0,
      intel_last_settle_time = 0
    }
    self._houseList[houseID] = fakeHouseInfo
  end
end

function s_UINT_FNW_HouseData:_initFallbackHouseData()
  local currentTime = _SP.GameTimeClockSystem:GetCurrentTimeInSeconds()
  local fallbackHouses = {
    {
      id = 1,
      state = EnmHouseState.ENM_HOUSE_STATE_OPEN,
      level = 3
    },
    {
      id = 2,
      state = EnmHouseState.ENM_HOUSE_STATE_OPEN,
      level = 2
    },
    {
      id = 3,
      state = EnmHouseState.ENM_HOUSE_STATE_OPEN,
      level = 1
    },
    {
      id = 4,
      state = EnmHouseState.ENM_HOUSE_STATE_PURCHASED,
      level = 1
    },
    {
      id = 5,
      state = EnmHouseState.ENM_HOUSE_STATE_PURCHASED,
      level = 1
    },
    {
      id = 6,
      state = EnmHouseState.ENM_HOUSE_STATE_UNLOCKED,
      level = 1
    },
    {
      id = 7,
      state = EnmHouseState.ENM_HOUSE_STATE_INVALID,
      level = 1
    }
  }
  for _, h in ipairs(fallbackHouses) do
    local isOpen = h.state == EnmHouseState.ENM_HOUSE_STATE_OPEN
    self._houseList[h.id] = {
      house_id = h.id,
      state = h.state,
      level = h.level,
      attr_fame = 100,
      attr_positive = 80,
      attr_passenger = 60,
      income = isOpen and 500 or 0,
      char_uid = {},
      dispatch_time = 0,
      last_settle_time = isOpen and currentTime - 3600 or 0,
      income_per_minute = isOpen and 600 or 0,
      intel_income_per_minute = 0,
      intel_pending_income = 0,
      intel_last_settle_time = 0
    }
  end
end

function s_UINT_FNW_HouseData:_initHouseSysInfo()
  self._houseSysInfo = {
    level = 1,
    exp = 0,
    attr_fame = 100,
    attr_positive = 80,
    attr_passenger = 60,
    cur_target_group = 1,
    completed_target_list = {},
    last_claim_time = 0,
    acc_income = 0
  }
end

function s_UINT_FNW_HouseData:_initShopData()
  self._shopData = {
    member_ship = {
      level = 1,
      exp = 0,
      refresh_cost = 100
    },
    goods_list = {
      {
        item_id = 10001,
        price = 50,
        item_count = 1,
        is_bought = false
      },
      {
        item_id = 10002,
        price = 100,
        item_count = 2,
        is_bought = false
      },
      {
        item_id = 10003,
        price = 200,
        item_count = 1,
        is_bought = false
      },
      {
        item_id = 10004,
        price = 150,
        item_count = 3,
        is_bought = false
      }
    }
  }
end

function s_UINT_FNW_HouseData:_getCurrentTime()
  return _SP.GameTimeClockSystem:GetCurrentTimeInSeconds()
end

function s_UINT_FNW_HouseData:_buildHouseSysInfoResponse()
  return _SP.DeepCopyTable(self._houseSysInfo, {})
end

function s_UINT_FNW_HouseData:_buildHouseInfoResponse(houseID)
  local houseData = self._houseList[houseID]
  if not houseData then
    return nil
  end
  return _SP.DeepCopyTable(houseData, {})
end

function s_UINT_FNW_HouseData:_buildHouseListResponse()
  local list = {}
  for _, houseData in pairs(self._houseList) do
    table.insert(list, _SP.DeepCopyTable(houseData, {}))
  end
  return list
end

function s_UINT_FNW_HouseData:_buildShopInfoResponse()
  return _SP.DeepCopyTable(self._shopData, {})
end

function s_UINT_FNW_HouseData:_notifyHouseSysChange()
  self.ParentSubModule:NotifyPak(_SP.MsgInfo.MsgType.SC_HOUSE_SYS_CHANGE_NTF, {
    house_sys_info = self:_buildHouseSysInfoResponse()
  })
end

function s_UINT_FNW_HouseData:_buildFakeRewardItems()
  return {
    {item_id = 10001, count = 5},
    {item_id = 10002, count = 3}
  }
end

function s_UINT_FNW_HouseData:FakeResponse_HouseInfo(lua_obj, callback, body)
  local msg = {
    result = 0,
    house_list = self:_buildHouseListResponse(),
    house_sys_info = self:_buildHouseSysInfoResponse()
  }
  self.ParentSubModule:Call(lua_obj, callback, msg)
end

function s_UINT_FNW_HouseData:FakeResponse_UnlockHouse(lua_obj, callback, body)
  local houseID = body.house_id
  local houseData = self._houseList[houseID]
  if not houseData then
    self.ParentSubModule:CallWithErrorCode(lua_obj, callback, -1)
    return
  end
  houseData.state = EnmHouseState.ENM_HOUSE_STATE_UNLOCKED
  local msg = {
    result = 0,
    house_info = self:_buildHouseInfoResponse(houseID)
  }
  self.ParentSubModule:Call(lua_obj, callback, msg)
end

function s_UINT_FNW_HouseData:FakeResponse_BuyHouse(lua_obj, callback, body)
  local houseID = body.house_id
  local houseData = self._houseList[houseID]
  if not houseData then
    self.ParentSubModule:CallWithErrorCode(lua_obj, callback, -1)
    return
  end
  houseData.state = EnmHouseState.ENM_HOUSE_STATE_PURCHASED
  houseData.level = 1
  houseData.last_settle_time = self:_getCurrentTime()
  self._houseSysInfo.exp = self._houseSysInfo.exp + 50
  local msg = {
    result = 0,
    house_info = self:_buildHouseInfoResponse(houseID),
    house_sys_info = self:_buildHouseSysInfoResponse()
  }
  self.ParentSubModule:Call(lua_obj, callback, msg)
end

function s_UINT_FNW_HouseData:FakeResponse_UpgradeHouse(lua_obj, callback, body)
  local houseID = body.house_id
  local houseData = self._houseList[houseID]
  if not houseData then
    self.ParentSubModule:CallWithErrorCode(lua_obj, callback, -1)
    return
  end
  houseData.level = houseData.level + 1
  houseData.income_per_minute = houseData.income_per_minute + 30
  self._houseSysInfo.exp = self._houseSysInfo.exp + 30
  local msg = {
    result = 0,
    house_info = self:_buildHouseInfoResponse(houseID),
    house_sys_info = self:_buildHouseSysInfoResponse()
  }
  self.ParentSubModule:Call(lua_obj, callback, msg)
end

function s_UINT_FNW_HouseData:FakeResponse_ClaimHouseIncome(lua_obj, callback, body)
  local currentTime = self:_getCurrentTime()
  local changedList = {}
  local totalClaimed = 0
  for houseID, houseData in pairs(self._houseList) do
    if houseData.income > 0 or houseData.income_per_minute > 0 then
      totalClaimed = totalClaimed + houseData.income
      houseData.income = 0
      houseData.last_settle_time = currentTime
      table.insert(changedList, self:_buildHouseInfoResponse(houseID))
    end
  end
  self._houseSysInfo.last_claim_time = currentTime
  self._houseSysInfo.acc_income = self._houseSysInfo.acc_income + totalClaimed
  local msg = {
    result = 0,
    house_info_list = changedList,
    house_sys_info = self:_buildHouseSysInfoResponse()
  }
  self.ParentSubModule:Call(lua_obj, callback, msg)
end

function s_UINT_FNW_HouseData:FakeResponse_StationInteriorResident(lua_obj, callback, body)
  local houseID = body.house_id
  local houseData = self._houseList[houseID]
  local residentList = body.char_uid or {}
  local housekeeperUID = body.housekeeper_char_uid or 0
  local errorCode = ProtoCommMacroEnum.EnmTextCode
  local result = 0
  local houseConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_HouseTable, houseID)
  if nil == houseData then
    result = errorCode.ENM_TEXT_HOUSE_NOT_EXIST
  elseif nil == houseConfig or houseConfig.HouseType ~= _SP.DataManager.DataEnumTypeConfig.HouseType.Interior then
    result = errorCode.ENM_TEXT_HOUSE_NOT_INTERIOR
  elseif #residentList > ProtoCommMacroEnum.EnmSizeLimit.MAX_HOUSE_INTERIOR_RESIDENT_NUM then
    result = errorCode.ENM_TEXT_HOUSE_INTERIOR_RESIDENT_FULL
  elseif 0 ~= housekeeperUID then
    local bHousekeeperIsResident = false
    for _, residentUID in ipairs(residentList) do
      if residentUID == housekeeperUID then
        bHousekeeperIsResident = true
        break
      end
    end
    if not bHousekeeperIsResident then
      result = errorCode.ENM_TEXT_HOUSE_HOUSEKEEPER_NOT_RESIDENT
    end
  end
  if 0 == result then
    houseData.interior_resident_info = {
      house_id = houseID,
      resident_char_uid = _SP.DeepCopyTable(residentList, {}),
      housekeeper_char_uid = housekeeperUID
    }
  end
  local interiorInfo = houseData and houseData.interior_resident_info or {
    house_id = houseID,
    resident_char_uid = {},
    housekeeper_char_uid = 0
  }
  self.ParentSubModule:Call(lua_obj, callback, {
    result = result,
    interior_info = _SP.DeepCopyTable(interiorInfo, {})
  })
end

function s_UINT_FNW_HouseData:FakeResponse_HouseInteriorCharInteract(lua_obj, callback, body)
  local houseID = body.house_id
  local errorCode = ProtoCommMacroEnum.EnmTextCode
  if self._houseList[houseID] == nil then
    self.ParentSubModule:CallWithErrorCode(lua_obj, callback, errorCode.ENM_TEXT_HOUSE_NOT_EXIST)
    return
  end
  local houseConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_HouseTable, houseID)
  if nil == houseConfig or houseConfig.HouseType ~= _SP.DataManager.DataEnumTypeConfig.HouseType.Interior then
    self.ParentSubModule:CallWithErrorCode(lua_obj, callback, errorCode.ENM_TEXT_HOUSE_NOT_INTERIOR)
    return
  end
  local characterID = body.char_id or 0
  if characterID <= 0 then
    self.ParentSubModule:CallWithErrorCode(lua_obj, callback, errorCode.ENM_TEXT_CHARACTER_NOT_EXIST)
    return
  end
  local characterConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_CharacterTable, characterID)
  if nil == characterConfig then
    self.ParentSubModule:CallWithErrorCode(lua_obj, callback, errorCode.ENM_TEXT_CHARACTER_NOT_EXIST)
    return
  end
  self.ParentSubModule:Call(lua_obj, callback, {result = 0})
end

function s_UINT_FNW_HouseData:FakeResponse_DispatchCharacter(lua_obj, callback, body)
  local houseID = body.house_id
  local houseData = self._houseList[houseID]
  if not houseData then
    self.ParentSubModule:CallWithErrorCode(lua_obj, callback, -1)
    return
  end
  houseData.char_uid = body.char_uid or {}
  houseData.dispatch_time = self:_getCurrentTime()
  local msg = {
    result = 0,
    house_info = {
      self:_buildHouseInfoResponse(houseID)
    },
    house_sys_info = self:_buildHouseSysInfoResponse()
  }
  self.ParentSubModule:Call(lua_obj, callback, msg)
end

function s_UINT_FNW_HouseData:FakeResponse_BatchDispatchCharacter(lua_obj, callback, body)
  local dispatchResultList = {}
  local houseInfoList = {}
  for _, dispatchItem in ipairs(body.dispatch_list or {}) do
    local houseID = dispatchItem.house_id
    local houseData = self._houseList[houseID]
    if houseData then
      houseData.char_uid = dispatchItem.char_uid or {}
      houseData.dispatch_time = self:_getCurrentTime()
      table.insert(dispatchResultList, {house_id = houseID, result = 0})
      table.insert(houseInfoList, self:_buildHouseInfoResponse(houseID))
    else
      table.insert(dispatchResultList, {house_id = houseID, result = -1})
    end
  end
  local msg = {
    result = 0,
    dispatch_result_list = dispatchResultList,
    house_info_list = houseInfoList,
    house_sys_info = self:_buildHouseSysInfoResponse()
  }
  self.ParentSubModule:Call(lua_obj, callback, msg)
end

function s_UINT_FNW_HouseData:FakeResponse_ExitCharacter(lua_obj, callback, body)
  local houseID = body.house_id
  local houseData = self._houseList[houseID]
  if not houseData then
    self.ParentSubModule:CallWithErrorCode(lua_obj, callback, -1)
    return
  end
  houseData.char_uid = {}
  houseData.dispatch_time = 0
  local msg = {
    result = 0,
    house_info = self:_buildHouseInfoResponse(houseID),
    house_sys_info = self:_buildHouseSysInfoResponse()
  }
  self.ParentSubModule:Call(lua_obj, callback, msg)
end

function s_UINT_FNW_HouseData:FakeResponse_ClaimDispatchReward(lua_obj, callback, body)
  local houseID = body.house_id
  local houseData = self._houseList[houseID]
  if not houseData then
    self.ParentSubModule:CallWithErrorCode(lua_obj, callback, -1)
    return
  end
  houseData.char_uid = {}
  houseData.dispatch_time = 0
  local msg = {
    result = 0,
    house_info = self:_buildHouseInfoResponse(houseID),
    house_sys_info = self:_buildHouseSysInfoResponse(),
    dispatch_rewards = self:_buildFakeRewardItems(),
    effect_item_rewards = {}
  }
  self.ParentSubModule:Call(lua_obj, callback, msg)
end

function s_UINT_FNW_HouseData:FakeResponse_BatchClaimDispatchReward(lua_obj, callback, body)
  local claimResultList = {}
  local houseInfoList = {}
  for houseID, houseData in pairs(self._houseList) do
    if #houseData.char_uid > 0 and houseData.dispatch_time > 0 then
      local elapsed = self:_getCurrentTime() - houseData.dispatch_time
      if elapsed >= self._dispatchDuration then
        houseData.char_uid = {}
        houseData.dispatch_time = 0
        table.insert(claimResultList, {
          house_id = houseID,
          result = 0,
          dispatch_rewards = self:_buildFakeRewardItems(),
          effect_item_rewards = {}
        })
        table.insert(houseInfoList, self:_buildHouseInfoResponse(houseID))
      end
    end
  end
  local msg = {
    result = 0,
    claim_result_list = claimResultList,
    house_info_list = houseInfoList,
    house_sys_info = self:_buildHouseSysInfoResponse()
  }
  self.ParentSubModule:Call(lua_obj, callback, msg)
end

function s_UINT_FNW_HouseData:FakeResponse_UpgradeHouseSys(lua_obj, callback, body)
  self._houseSysInfo.level = self._houseSysInfo.level + 1
  self._houseSysInfo.exp = 0
  local msg = {
    result = 0,
    house_sys_info = self:_buildHouseSysInfoResponse()
  }
  self.ParentSubModule:Call(lua_obj, callback, msg)
end

function s_UINT_FNW_HouseData:FakeResponse_ClaimTargetGroupReward(lua_obj, callback, body)
  local currentGroupID = self._houseSysInfo.cur_target_group
  self._houseSysInfo.cur_target_group = currentGroupID + 1
  self._houseSysInfo.completed_target_list = {}
  self._houseSysInfo.attr_fame = self._houseSysInfo.attr_fame + 20
  self._houseSysInfo.attr_positive = self._houseSysInfo.attr_positive + 15
  self._houseSysInfo.attr_passenger = self._houseSysInfo.attr_passenger + 10
  local msg = {
    result = 0,
    group_id = currentGroupID,
    items = self:_buildFakeRewardItems(),
    attr_fame = 20,
    attr_positive = 15,
    attr_passenger = 10,
    unlock_house_id = 0,
    accept_task_id = 0
  }
  self.ParentSubModule:Call(lua_obj, callback, msg)
  self:_notifyHouseSysChange()
end

function s_UINT_FNW_HouseData:FakeResponse_ShopInfo(lua_obj, callback, body)
  local msg = {
    result = 0,
    house_shop_info = self:_buildShopInfoResponse()
  }
  self.ParentSubModule:Call(lua_obj, callback, msg)
end

function s_UINT_FNW_HouseData:FakeResponse_BuyShopGoods(lua_obj, callback, body)
  local itemID = body.item_id
  local found = false
  for _, goods in ipairs(self._shopData.goods_list) do
    if goods.item_id == itemID then
      goods.is_bought = true
      found = true
      break
    end
  end
  if not found then
    self.ParentSubModule:CallWithErrorCode(lua_obj, callback, -1)
    return
  end
  self._shopData.member_ship.exp = self._shopData.member_ship.exp + 10
  local msg = {
    result = 0,
    house_shop_info = self:_buildShopInfoResponse()
  }
  self.ParentSubModule:Call(lua_obj, callback, msg)
end

function s_UINT_FNW_HouseData:FakeResponse_RefreshShopGoods(lua_obj, callback, body)
  for _, goods in ipairs(self._shopData.goods_list) do
    goods.is_bought = false
  end
  self._shopData.member_ship.refresh_cost = self._shopData.member_ship.refresh_cost + 50
  local msg = {
    result = 0,
    house_shop_info = self:_buildShopInfoResponse()
  }
  self.ParentSubModule:Call(lua_obj, callback, msg)
end

function s_UINT_FNW_HouseData:FakeNotify_ShopCrossDay()
  for _, goods in ipairs(self._shopData.goods_list) do
    goods.is_bought = false
  end
  self._shopData.member_ship.refresh_cost = 100
  self.ParentSubModule:NotifyPak(_SP.MsgInfo.MsgType.SC_UPDATE_HOUSE_SHOP_INFO_NTF, {
    member_ship = _SP.DeepCopyTable(self._shopData.member_ship, {})
  })
end

function s_UINT_FNW_HouseData:TestCase_FullPurchaseFlow()
  _SP.Logger.Log("===== TestCase_FullPurchaseFlow \229\188\128\229\167\139 =====")
  local testHouseID
  for houseID, houseData in pairs(self._houseList) do
    if houseData.state == EnmHouseState.ENM_HOUSE_STATE_INVALID then
      testHouseID = houseID
      break
    end
  end
  if not testHouseID then
    _SP.Logger.LogWarn("TestCase_FullPurchaseFlow: \230\178\161\230\156\137\230\137\190\229\136\176 INVALID \231\138\182\230\128\129\231\154\132\230\136\191\228\186\167\231\148\168\228\186\142\230\181\139\232\175\149")
    return
  end
  _SP.Logger.Log("TestCase_FullPurchaseFlow: \230\181\139\232\175\149\230\136\191\228\186\167ID = %d", testHouseID)
  _SP.Logger.Log("\230\173\165\233\170\1641: \232\167\163\233\148\129\230\136\191\228\186\167")
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_UNLOCK_HOUSE_REQ, {house_id = testHouseID}, false)
  _SP.Logger.Log("\230\173\165\233\170\1642: \232\180\173\228\185\176\230\136\191\228\186\167")
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_REQ_BUY_HOUSE, {house_id = testHouseID}, false)
  _SP.Logger.Log("\230\173\165\233\170\1643: \229\141\135\231\186\167\230\136\191\228\186\167")
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_REQ_UPGRADE_HOUSE, {house_id = testHouseID}, false)
  _SP.Logger.Log("===== TestCase_FullPurchaseFlow \231\187\147\230\157\159\239\188\136\229\147\141\229\186\148\229\176\134\229\156\168\228\184\139\228\184\128\229\184\167\229\155\158\232\176\131\239\188\137=====")
end

function s_UINT_FNW_HouseData:TestCase_DispatchAndClaim()
  _SP.Logger.Log("===== TestCase_DispatchAndClaim \229\188\128\229\167\139 =====")
  local testHouseID
  for houseID, houseData in pairs(self._houseList) do
    if houseData.state == EnmHouseState.ENM_HOUSE_STATE_OPEN and 0 == #houseData.char_uid then
      testHouseID = houseID
      break
    end
  end
  if not testHouseID then
    _SP.Logger.LogWarn("TestCase_DispatchAndClaim: \230\178\161\230\156\137\230\137\190\229\136\176\229\143\175\230\180\190\233\129\163\231\154\132\230\136\191\228\186\167")
    return
  end
  _SP.Logger.Log("TestCase_DispatchAndClaim: \230\181\139\232\175\149\230\136\191\228\186\167ID = %d", testHouseID)
  _SP.Logger.Log("\230\173\165\233\170\1641: \230\180\190\233\129\163\232\167\146\232\137\178\229\136\176\230\136\191\228\186\167")
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_DISPATCH_CHARACTER_TO_HOUSE_REQ, {
    house_id = testHouseID,
    char_uid = {1001, 1002}
  }, false)
  _SP.Logger.Log("\230\173\165\233\170\1642: \233\162\134\229\143\150\230\180\190\233\129\163\229\165\150\229\138\177\239\188\136\230\168\161\230\139\159\229\183\178\229\136\176\230\156\159\239\188\137")
  local houseData = self._houseList[testHouseID]
  houseData.dispatch_time = self:_getCurrentTime() - self._dispatchDuration - 1
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_CLAIM_DISPATCH_REWARD_REQ, {house_id = testHouseID}, false)
  _SP.Logger.Log("===== TestCase_DispatchAndClaim \231\187\147\230\157\159\239\188\136\229\147\141\229\186\148\229\176\134\229\156\168\228\184\139\228\184\128\229\184\167\229\155\158\232\176\131\239\188\137=====")
end

function s_UINT_FNW_HouseData:TestCase_ShopOperations()
  _SP.Logger.Log("===== TestCase_ShopOperations \229\188\128\229\167\139 =====")
  _SP.Logger.Log("\230\173\165\233\170\1641: \230\159\165\232\175\162\229\149\134\229\186\151\228\191\161\230\129\175")
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_HOUSE_SHOP_INFO_REQ, {}, false)
  _SP.Logger.Log("\230\173\165\233\170\1642: \232\180\173\228\185\176\231\172\172\228\184\128\228\184\170\229\149\134\229\147\129")
  local firstGoods = self._shopData.goods_list[1]
  if firstGoods then
    _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_BUY_HOUSE_SHOP_GOODS_REQ, {
      item_id = firstGoods.item_id
    }, false)
  end
  _SP.Logger.Log("\230\173\165\233\170\1643: \229\136\183\230\150\176\229\149\134\229\186\151")
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_REFRESH_HOUSE_SHOP_GOODS_REQ, {}, false)
  _SP.Logger.Log("===== TestCase_ShopOperations \231\187\147\230\157\159\239\188\136\229\147\141\229\186\148\229\176\134\229\156\168\228\184\139\228\184\128\229\184\167\229\155\158\232\176\131\239\188\137=====")
end

function s_UINT_FNW_HouseData:TestCase_BatchOperations()
  _SP.Logger.Log("===== TestCase_BatchOperations \229\188\128\229\167\139 =====")
  local dispatchList = {}
  local count = 0
  for houseID, houseData in pairs(self._houseList) do
    if houseData.state == EnmHouseState.ENM_HOUSE_STATE_OPEN and 0 == #houseData.char_uid and count < 3 then
      table.insert(dispatchList, {
        house_id = houseID,
        char_uid = {
          1001 + count
        }
      })
      count = count + 1
    end
  end
  if 0 == #dispatchList then
    _SP.Logger.LogWarn("TestCase_BatchOperations: \230\178\161\230\156\137\230\137\190\229\136\176\229\143\175\230\137\185\233\135\143\230\180\190\233\129\163\231\154\132\230\136\191\228\186\167")
    return
  end
  _SP.Logger.Log("\230\173\165\233\170\1641: \230\137\185\233\135\143\230\180\190\233\129\163 %d \228\184\170\230\136\191\228\186\167", #dispatchList)
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_BATCH_DISPATCH_CHARACTER_REQ, {dispatch_list = dispatchList}, false)
  _SP.Logger.Log("\230\173\165\233\170\1642: \230\168\161\230\139\159\230\137\128\230\156\137\230\180\190\233\129\163\229\136\176\230\156\159\229\185\182\230\137\185\233\135\143\233\162\134\229\143\150")
  for _, item in ipairs(dispatchList) do
    local houseData = self._houseList[item.house_id]
    if houseData then
      houseData.dispatch_time = self:_getCurrentTime() - self._dispatchDuration - 1
    end
  end
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_BATCH_CLAIM_DISPATCH_REWARD_REQ, {}, false)
  _SP.Logger.Log("===== TestCase_BatchOperations \231\187\147\230\157\159\239\188\136\229\147\141\229\186\148\229\176\134\229\156\168\228\184\139\228\184\128\229\184\167\229\155\158\232\176\131\239\188\137=====")
end

function s_UINT_FNW_HouseData:TestCase_SystemUpgrade()
  _SP.Logger.Log("===== TestCase_SystemUpgrade \229\188\128\229\167\139 =====")
  _SP.Logger.Log("\230\173\165\233\170\1641: \229\141\135\231\186\167\230\136\191\228\186\167\231\179\187\231\187\159")
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_UPGRADE_HOUSE_SYS_REQ, {}, false)
  _SP.Logger.Log("\230\173\165\233\170\1642: \233\162\134\229\143\150\231\155\174\230\160\135\231\187\132\229\165\150\229\138\177")
  _SP.NetWork:SendPak(_SP.MsgInfo.MsgType.CS_CLAIM_HOUSE_TARGET_GROUP_REWARD_REQ, {}, false)
  _SP.Logger.Log("===== TestCase_SystemUpgrade \231\187\147\230\157\159\239\188\136\229\147\141\229\186\148\229\176\134\229\156\168\228\184\139\228\184\128\229\184\167\229\155\158\232\176\131\239\188\137=====")
end

function s_UINT_FNW_HouseData:_InitInteriorHandbookData()
  if self._InteriorTaskDataById ~= nil then
    return
  end
  self._InteriorTaskConfigById = {}
  self._InteriorTaskDataById = {}
  self._InteriorTaskIdsByChapterId = {}
  self._InteriorChapterDataById = {}
  self._InteriorMilestoneConfigByChapterId = {}
  self._InteriorClaimedMilestonesByChapterId = {}
  local TaskTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_HouseInteriorTaskTable)
  local ChapterTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_HouseInteriorChapterTable)
  if nil == TaskTable or nil == ChapterTable then
    _SP.Logger.LogCfgError("P_HouseInteriorTaskTable", nil, nil, "s_UINT_FNW_HouseData:_InitInteriorHandbookData task or chapter config not found")
    return
  end
  for _, ChapterConfig in pairs(ChapterTable) do
    local ChapterId = tonumber(ChapterConfig.ChapterID) or 0
    local FinishTaskCount = tonumber(ChapterConfig.FinishTaskCount) or 0
    if ChapterId > 0 and FinishTaskCount > 0 then
      self._InteriorMilestoneConfigByChapterId[ChapterId] = self._InteriorMilestoneConfigByChapterId[ChapterId] or {}
      self._InteriorMilestoneConfigByChapterId[ChapterId][FinishTaskCount] = ChapterConfig
      self._InteriorTaskIdsByChapterId[ChapterId] = self._InteriorTaskIdsByChapterId[ChapterId] or {}
    end
  end
  for _, TaskConfig in pairs(TaskTable) do
    local TaskId = tonumber(TaskConfig.ID) or 0
    local ChapterId = tonumber(TaskConfig.ChapterID) or 0
    local TaskIdList = self._InteriorTaskIdsByChapterId[ChapterId]
    if TaskId > 0 and nil ~= TaskIdList then
      self._InteriorTaskConfigById[TaskId] = TaskConfig
      TaskIdList[#TaskIdList + 1] = TaskId
    end
  end
  local ChapterIdList = {}
  for ChapterId, _ in pairs(self._InteriorTaskIdsByChapterId) do
    ChapterIdList[#ChapterIdList + 1] = ChapterId
  end
  table.sort(ChapterIdList)
  for ChapterIndex, ChapterId in ipairs(ChapterIdList) do
    local TaskIdList = self._InteriorTaskIdsByChapterId[ChapterId]
    table.sort(TaskIdList)
    local Mode = ChapterIndex % 3
    self._InteriorClaimedMilestonesByChapterId[ChapterId] = {}
    for TaskIndex, TaskId in ipairs(TaskIdList) do
      local NeedCount = math.max(0, tonumber(self._InteriorTaskConfigById[TaskId].NeedCount) or 0)
      local bFinished = 2 ~= Mode or 0 == TaskIndex % 2 or 0 == NeedCount
      self._InteriorTaskDataById[TaskId] = {
        task_id = TaskId,
        progress = bFinished and NeedCount or math.floor(NeedCount / 2),
        is_finished = bFinished,
        has_claimed = bFinished and (0 == Mode or 2 == Mode and 0 == TaskIndex % 4)
      }
    end
    if 0 == Mode then
      for FinishTaskCount, _ in pairs(self._InteriorMilestoneConfigByChapterId[ChapterId]) do
        if FinishTaskCount <= #TaskIdList then
          self._InteriorClaimedMilestonesByChapterId[ChapterId][FinishTaskCount] = true
        end
      end
    end
    self:_RefreshInteriorChapterData(ChapterId)
  end
end

function s_UINT_FNW_HouseData:_RefreshInteriorChapterData(ChapterId)
  local TaskIdList = self._InteriorTaskIdsByChapterId[ChapterId]
  local Progress = 0
  for _, TaskId in ipairs(TaskIdList) do
    if self._InteriorTaskDataById[TaskId].is_finished then
      Progress = Progress + 1
    end
  end
  local bClaimed = true
  for FinishTaskCount, _ in pairs(self._InteriorMilestoneConfigByChapterId[ChapterId]) do
    if not self._InteriorClaimedMilestonesByChapterId[ChapterId][FinishTaskCount] then
      bClaimed = false
      break
    end
  end
  self._InteriorChapterDataById[ChapterId] = {
    task_id = ChapterId,
    progress = Progress,
    is_finished = #TaskIdList > 0 and Progress >= #TaskIdList,
    has_claimed = bClaimed
  }
end

function s_UINT_FNW_HouseData:FakeResponse_HouseInteriorTaskInfo(lua_obj, callback, body)
  self:_InitInteriorHandbookData()
  local TaskList = {}
  local ChapterList = {}
  for _, TaskData in pairs(self._InteriorTaskDataById) do
    TaskList[#TaskList + 1] = _SP.DeepCopyTable(TaskData, {})
  end
  for _, ChapterData in pairs(self._InteriorChapterDataById) do
    ChapterList[#ChapterList + 1] = _SP.DeepCopyTable(ChapterData, {})
  end
  self.ParentSubModule:Call(lua_obj, callback, {
    result = 0,
    task_list = TaskList,
    chapter_list = ChapterList
  })
end

function s_UINT_FNW_HouseData:FakeResponse_HouseInteriorTaskClaim(lua_obj, callback, body)
  self:_InitInteriorHandbookData()
  local TaskId = tonumber(body and body.task_id) or 0
  local TaskData = self._InteriorTaskDataById[TaskId]
  local ErrorCode = ProtoCommMacroEnum.EnmTextCode
  if nil == TaskData then
    self.ParentSubModule:CallWithErrorCode(lua_obj, callback, ErrorCode.ENM_TEXT_INTERIOR_TASK_NOT_FOUND)
    return
  end
  if not TaskData.is_finished then
    self.ParentSubModule:CallWithErrorCode(lua_obj, callback, ErrorCode.ENM_TEXT_INTERIOR_TASK_NOT_FINISHED)
    return
  end
  if TaskData.has_claimed then
    self.ParentSubModule:CallWithErrorCode(lua_obj, callback, ErrorCode.ENM_TEXT_INTERIOR_TASK_ALREADY_CLAIMED)
    return
  end
  TaskData.has_claimed = true
  self:_NotifyInteriorHandbookRewards(self._InteriorTaskConfigById[TaskId].RewardList, _SP.MsgEnum.EnmItemReason.ENM_ITEM_CHANGE_HOUSE_INTERIOR_TASK_REWARD)
  self.ParentSubModule:Call(lua_obj, callback, {
    result = 0,
    task_data = _SP.DeepCopyTable(TaskData, {})
  })
end

function s_UINT_FNW_HouseData:FakeResponse_HouseInteriorChapterClaim(lua_obj, callback, body)
  self:_InitInteriorHandbookData()
  local ChapterId = tonumber(body and body.chapter_id) or 0
  local FinishTaskCount = tonumber(body and body.finish_task_count) or 0
  local ChapterData = self._InteriorChapterDataById[ChapterId]
  local MilestoneConfigMap = self._InteriorMilestoneConfigByChapterId[ChapterId]
  local ErrorCode = ProtoCommMacroEnum.EnmTextCode
  local Result = 0
  if nil == ChapterData then
    Result = ErrorCode.ENM_TEXT_INTERIOR_CHAPTER_NOT_FOUND
  elseif nil == MilestoneConfigMap[FinishTaskCount] then
    Result = ErrorCode.ENM_TEXT_INTERIOR_CHAPTER_MILESTONE_NOT_FOUND
  elseif FinishTaskCount > ChapterData.progress then
    Result = ErrorCode.ENM_TEXT_INTERIOR_CHAPTER_PROGRESS_NOT_ENOUGH
  elseif self._InteriorClaimedMilestonesByChapterId[ChapterId][FinishTaskCount] then
    Result = ErrorCode.ENM_TEXT_INTERIOR_CHAPTER_ALREADY_CLAIMED
  end
  if 0 ~= Result then
    self.ParentSubModule:CallWithErrorCode(lua_obj, callback, Result)
    return
  end
  self._InteriorClaimedMilestonesByChapterId[ChapterId][FinishTaskCount] = true
  self:_RefreshInteriorChapterData(ChapterId)
  self:_NotifyInteriorHandbookRewards(MilestoneConfigMap[FinishTaskCount].RewardList, _SP.MsgEnum.EnmItemReason.ENM_ITEM_CHANGE_HOUSE_INTERIOR_CHAPTER_REWARD)
  self.ParentSubModule:Call(lua_obj, callback, {
    result = 0,
    chapter_data = _SP.DeepCopyTable(self._InteriorChapterDataById[ChapterId], {})
  })
end

function s_UINT_FNW_HouseData:NotifyHouseInteriorTaskProgress(TaskId, Progress)
  self:_InitInteriorHandbookData()
  TaskId = tonumber(TaskId) or 0
  Progress = tonumber(Progress)
  local TaskData = self._InteriorTaskDataById[TaskId]
  if nil == TaskData or TaskData.has_claimed or nil == Progress or Progress ~= Progress then
    return false
  end
  local TaskConfig = self._InteriorTaskConfigById[TaskId]
  local NeedCount = math.max(0, tonumber(TaskConfig.NeedCount) or 0)
  TaskData.progress = math.floor(math.max(0, math.min(Progress, NeedCount)))
  TaskData.is_finished = NeedCount <= TaskData.progress
  local ChapterId = tonumber(TaskConfig.ChapterID)
  self:_RefreshInteriorChapterData(ChapterId)
  self.ParentSubModule:NotifyPak(_SP.MsgInfo.MsgType.SC_HOUSE_INTERIOR_TASK_UPDATE_NTF, {
    changed_task_list = {
      _SP.DeepCopyTable(TaskData, {})
    },
    changed_chapter_list = {
      _SP.DeepCopyTable(self._InteriorChapterDataById[ChapterId], {})
    }
  })
  return true
end

function s_UINT_FNW_HouseData:_NotifyInteriorHandbookRewards(RewardList, Reason)
  local PreciousAward = self.ParentSubModule:GetSubModuleSystem("PreciousAward")
  if nil == PreciousAward then
    return
  end
  local Items = {}
  for _, RewardText in ipairs(RewardList or {}) do
    local Parts = _SP.SPUtil.split(tostring(RewardText), "=")
    local ItemId = tonumber(Parts[1])
    local Count = tonumber(Parts[2])
    if nil ~= ItemId and ItemId > 0 and nil ~= Count and Count > 0 then
      local Award = PreciousAward:BuildPreciousAward(ItemId, false, {}, {})
      Award.item_count = Count
      Items[#Items + 1] = Award
    end
  end
  if #Items > 0 then
    PreciousAward:NotifyDefaultAward({
      result = 0,
      items = Items,
      type = _SP.MsgEnum.EnmAwardShowType.ENM_AST_SCREEN,
      source = Reason
    }, Reason)
  end
end

return s_UINT_FNW_HouseData
