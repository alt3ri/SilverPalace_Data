local SM_Common_WantedPosterEnter = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_Common_WantedPosterEnter.SubModuleConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_WantedPosterEnter/SMC_Common_WantedPosterEnter"):New()
SM_Common_WantedPosterEnter.SystemListConfig = _SP.MakeClass("Module/CommonSubModule/SM_Common_WantedPosterEnter/SL_Common_WantedPosterEnter"):New()

function SM_Common_WantedPosterEnter:OnConstruct(MainModuleConfig)
  self.OnChooseDropSuccessDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
end

function SM_Common_WantedPosterEnter:OnInitialize(MainModuleConfig)
end

function SM_Common_WantedPosterEnter:OnUnInitialize()
end

function SM_Common_WantedPosterEnter:InitNetworkData(Group, WaitingList)
  return self:GetEnterSystem():InitNetworkData(Group, WaitingList)
end

function SM_Common_WantedPosterEnter:IsDataReady()
  return self:GetEnterSystem().DataReady == true
end

function SM_Common_WantedPosterEnter:RegisterSnapShotUpdate(LuaObject, Callback, ...)
  return self:GetEnterSystem().OnSnapShotUpdateDelegate:Register(LuaObject, Callback)
end

function SM_Common_WantedPosterEnter:UnregisterSnapShotUpdate(BindID)
  return self:GetEnterSystem().OnSnapShotUpdateDelegate:UnRegister(BindID)
end

function SM_Common_WantedPosterEnter:RegisterFreeStaminaRemaining(luaObj, callback)
  return self:GetEnterSystem().OnFreeStaminaRemainingDelegate:Register(luaObj, callback)
end

function SM_Common_WantedPosterEnter:UnregisterFreeStaminaRemaining(bindID)
  self:GetEnterSystem().OnFreeStaminaRemainingDelegate:UnRegister(bindID)
end

function SM_Common_WantedPosterEnter:IsWantedPosterUnlocked(WPID)
  return self:GetEnterSystem():IsWantedPosterUnlocked(WPID)
end

function SM_Common_WantedPosterEnter:IsEntryUnlocked(EntryID)
  return self:GetEnterSystem():IsEntryUnlocked(EntryID)
end

function SM_Common_WantedPosterEnter:GetEntryFinishCount(EntryID)
  return self:GetEnterSystem():GetEntryFinishCount(EntryID)
end

function SM_Common_WantedPosterEnter:GetEntryChooseItems(EntryID)
  return self:GetEnterSystem():GetEntryChooseItems(EntryID)
end

function SM_Common_WantedPosterEnter:IsWPHasNewSub(WantedPosterID)
  return self:GetEnterSystem():IsWPHasNewSub(WantedPosterID)
end

function SM_Common_WantedPosterEnter:RequestEnterWP(EntryID)
  return self:GetEnterSystem():RequestEnterWP(EntryID)
end

function SM_Common_WantedPosterEnter:GetSnapShot(WantedID)
  return self:GetEnterSystem():GetSnapShot(WantedID)
end

function SM_Common_WantedPosterEnter:RequestExitWP()
  return self:GetEnterSystem():RequestExitWP()
end

function SM_Common_WantedPosterEnter:GetEnterSystem()
  return self:GetSubModuleSystem("WantedPosterEnter")
end

function SM_Common_WantedPosterEnter:GetWPTalentID(groupID)
  local WPEnterSystem = self:GetEnterSystem()
  if nil ~= WPEnterSystem then
    local groupData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WPGroupTable, groupID)
    if groupData then
      return groupData.Tree
    end
  end
  return nil
end

function SM_Common_WantedPosterEnter:GetWPBattlePass(groupID)
  local WPEnterSystem = self:GetEnterSystem()
  if nil ~= WPEnterSystem then
    local groupData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WPGroupTable, groupID)
    if groupData then
      return groupData.BP
    end
  end
  return nil
end

function SM_Common_WantedPosterEnter:GetWPSeasonTime(groupID)
  local battlePassID = self:GetWPBattlePass(groupID)
  if nil == battlePassID then
    return 0, 0, 0
  end
  local startTime = 0
  local endTime = 0
  local wpSeasonCfg = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_BattlePass, battlePassID)
  if wpSeasonCfg then
    startTime = tonumber(_SP.GameTimeClockSystem:TimeStringToStamp(wpSeasonCfg.StartTime))
    endTime = tonumber(_SP.GameTimeClockSystem:TimeStringToStamp(wpSeasonCfg.EndTime))
  end
  return startTime, endTime
end

function SM_Common_WantedPosterEnter:GetWPCurrencyID(groupID)
  local WPEnterSystem = self:GetEnterSystem()
  if nil ~= WPEnterSystem then
    local wpdata = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_WantedPosterTable)
    for _, rowData in pairs(wpdata) do
      if rowData.Group == groupID then
        return rowData.CurrencyID
      end
    end
  end
  return nil
end

function SM_Common_WantedPosterEnter:IsDescBriefEnable(briefType)
  local WPEnterSystem = self:GetEnterSystem()
  if nil ~= WPEnterSystem then
    return 1 == WPEnterSystem.WPDescBriefSwitches[briefType]
  end
  return false
end

function SM_Common_WantedPosterEnter:IsGemDescBriefEnable()
  return self:IsDescBriefEnable(_SP.DataManager.DataEnumTypeConfig.EWPShopType.Gem)
end

function SM_Common_WantedPosterEnter:IsBlessDescBriefEnable()
  return self:IsDescBriefEnable(_SP.DataManager.DataEnumTypeConfig.EWPShopType.Bless)
end

function SM_Common_WantedPosterEnter:IsRelicDescBriefEnable()
  return self:IsDescBriefEnable(_SP.DataManager.DataEnumTypeConfig.EWPShopType.Relic)
end

function SM_Common_WantedPosterEnter:GetFreeStaminaRemaining()
  local WPEnterSystem = self:GetEnterSystem()
  if nil ~= WPEnterSystem then
    return WPEnterSystem.FreeStaminaRemaining
  end
  return 0
end

function SM_Common_WantedPosterEnter:RegisterChooseDropSuccessDelegate(luaObj, callback)
  return self.OnChooseDropSuccessDelegate:Register(luaObj, callback)
end

function SM_Common_WantedPosterEnter:UnRegisterChooseDropSuccessDelegate(bindID)
  self.OnChooseDropSuccessDelegate:UnRegister(bindID)
end

function SM_Common_WantedPosterEnter:GetChooseDropItemAll(WPEntryID)
  local EntryData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WantedPosterEntryTable, WPEntryID)
  if nil == EntryData then
    _SP.Logger.LogCfgError("P_WantedPosterEntryTable", WPEntryID, nil, "s_CSM_WPE_WantedPosterEnter:GetChooseDropItem: P_WantedPosterEntryTable not found")
    return nil, nil
  end
  local dropItemTbl = _SP.UIManager.UIFunctionLibrary:GetDropRewardShow(EntryData.ChooseDropId)
  local rewardShow = {}
  if nil ~= dropItemTbl then
    for index, reward in pairs(dropItemTbl) do
      local ItemID, ItemCount = table.unpack(_SP.SPUtil.split(reward, "="))
      rewardShow[index] = {
        ItemID = tonumber(ItemID),
        ItemCount = tonumber(ItemCount)
      }
    end
  end
  return EntryData.ChooseCnt, rewardShow
end

function SM_Common_WantedPosterEnter:GetChooseDropItem(WPEntryID, IndexTbl)
  local chooseItemMax, chooseItem = self:GetChooseDropItemAll(WPEntryID)
  if nil == chooseItemMax or nil == chooseItem then
    return 0, {}
  end
  local finialItem = {}
  local itemCount = 0
  for _, itemIndex in ipairs(IndexTbl) do
    if nil ~= chooseItem[itemIndex] then
      finialItem[#finialItem + 1] = chooseItem[itemIndex]
      itemCount = itemCount + 1
      if chooseItemMax <= itemCount then
        break
      end
    else
      _SP.Logger.LogError(string.format("SM_Common_WantedPosterEnter:GetChooseDropItem EntryID = %d not Find %d", WPEntryID, itemIndex))
    end
  end
  if #finialItem ~= chooseItemMax then
    _SP.Logger.LogWarn(string.format("SM_Common_WantedPosterEnter:GetChooseDropItem item size %d not equal %d", #finialItem, chooseItemMax))
  end
  return chooseItemMax, finialItem
end

function SM_Common_WantedPosterEnter:RequestChooseDropItem(WPEntryID, ItemIdxTbl)
  local WPEnterSystem = self:GetEnterSystem()
  if nil ~= WPEnterSystem then
    WPEnterSystem:Req_SetChooseDrop(WPEntryID, ItemIdxTbl)
  end
end

return SM_Common_WantedPosterEnter
