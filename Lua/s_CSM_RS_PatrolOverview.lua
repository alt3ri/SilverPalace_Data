local entity__memento_mori_battle_state_listener = require("Module.CommonSubModule.SubModule_BattleField.EntityClass.entity_MementoMoriBattleStateListener")
local s_CSM_RS_PatrolOverview = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_RS_PatrolOverview:OnConstruct(waitingList)
end

function s_CSM_RS_PatrolOverview:OnInitialize(waitingList)
  self.HouseModule = self:GetOtherSubModule("House")
  if not self.HouseModule then
    _SP.Logger.LogError("s_CSM_RS_PatrolOverview:OnInitialize HouseModule is nil!")
    return
  end
end

function s_CSM_RS_PatrolOverview:OnUnInitialize()
end

function s_CSM_RS_PatrolOverview:SetPatrolSettlementUIDataList(SettlementDataList)
  self.PatrolSettlementUIDataList = {}
  local UnlockHouseIDSet = {}
  self.UnlockHouseIDList = {}
  for _, SettlementData in pairs(SettlementDataList) do
    local HouseID = SettlementData.house_id
    local PatrolOverviewUIData = {}
    PatrolOverviewUIData.HouseID = HouseID
    PatrolOverviewUIData.PatrolRawardItemList = SettlementData.dispatch_rewards or {}
    PatrolOverviewUIData.ExtraPatrolRawardItemList = SettlementData.effect_item_rewards or {}
    local HouseDispatchInfo = self.HouseModule:GetDispatchInfoConst(HouseID) or {}
    if HouseDispatchInfo.DispatchedCharacterList == nil then
      HouseDispatchInfo = setmetatable({
        DispatchedCharacterList = {}
      }, {__index = HouseDispatchInfo})
    end
    PatrolOverviewUIData.HouseDispatchInfo = HouseDispatchInfo
    if SettlementData.fragment_id and 0 ~= SettlementData.fragment_id then
      local FragmentTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_HouseFragment)
      if FragmentTable then
        local FragRow = FragmentTable[SettlementData.fragment_id]
        if FragRow then
          if not PatrolOverviewUIData.PatrolRawardItemList then
            PatrolOverviewUIData.PatrolRawardItemList = {}
          end
          table.insert(PatrolOverviewUIData.PatrolRawardItemList, {
            item_id = FragRow.Itemid,
            count = SettlementData.fragment_count or 0,
            IsFragment = true,
            FragHouseID = FragRow.HouseID
          })
        end
      end
    end
    table.insert(self.PatrolSettlementUIDataList, PatrolOverviewUIData)
    local UnlockHouseID = SettlementData.unlock_house_id
    if UnlockHouseID and 0 ~= UnlockHouseID and not UnlockHouseIDSet[UnlockHouseID] then
      UnlockHouseIDSet[UnlockHouseID] = true
      self.UnlockHouseIDList[#self.UnlockHouseIDList + 1] = UnlockHouseID
    end
  end
  table.sort(self.UnlockHouseIDList, function(a, b)
    return a < b
  end)
  table.sort(self.PatrolSettlementUIDataList, function(a, b)
    if a.HouseDispatchInfo.StartDispatchTime and b.HouseDispatchInfo.StartDispatchTime then
      if a.HouseDispatchInfo.StartDispatchTime ~= b.HouseDispatchInfo.StartDispatchTime then
        return a.HouseDispatchInfo.StartDispatchTime < b.HouseDispatchInfo.StartDispatchTime
      else
        _SP.Logger.LogWarn("s_CSM_RS_PatrolOverview:SetPatrolSettlementUIDataList: a.HouseDispatchInfo.StartDispatchTime == b.HouseDispatchInfo.StartDispatchTime! a.HouseDispatchInfo.StartDispatchTime:%s b.HouseDispatchInfo.StartDispatchTime:%s", a.HouseDispatchInfo.StartDispatchTime, b.HouseDispatchInfo.StartDispatchTime)
        return false
      end
    else
      _SP.Logger.LogWarn("s_CSM_RS_PatrolOverview:SetPatrolSettlementUIDataList: a.HouseDispatchInfo.StartDispatchTime or b.HouseDispatchInfo.StartDispatchTime invalid! a.HouseDispatchInfo.StartDispatchTime:%s b.HouseDispatchInfo.StartDispatchTime:%s", a.HouseDispatchInfo.StartDispatchTime, b.HouseDispatchInfo.StartDispatchTime)
      return false
    end
  end)
end

function s_CSM_RS_PatrolOverview:OpenPatrolOverviewUI(BNotOpenUI)
  local P_HouseDispatchTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_HouseDispatchTable)
  self.PatrolOverviewUIDataList = {}
  for HouseID, P_HouseDispatchTableRow in pairs(P_HouseDispatchTable or {}) do
    local HouseV2Data = self.HouseModule:GetHouseV2Data(HouseID)
    if HouseV2Data then
      if HouseV2Data:IsOpening() and HouseV2Data:IsLandMarkHouse() then
        local PatrolOverviewUIData = {}
        PatrolOverviewUIData.HouseID = HouseID
        PatrolOverviewUIData.PatrolRawardItemList = self:GetPatrolRawardItem(HouseID)
        PatrolOverviewUIData.ExtraPatrolRawardItemList = {}
        PatrolOverviewUIData.HouseDispatchInfo = self.HouseModule:GetDispatchInfoConst(HouseID)
        if PatrolOverviewUIData.HouseDispatchInfo.DispatchState then
          PatrolOverviewUIData.DispatchState = PatrolOverviewUIData.HouseDispatchInfo.DispatchState
        else
          PatrolOverviewUIData.DispatchState = _SP.CommonEnumType.HouseDispatchTypeEnum.Empty
        end
        table.insert(self.PatrolOverviewUIDataList, PatrolOverviewUIData)
        for _, RoleInstID in pairs(PatrolOverviewUIData.HouseDispatchInfo.DispatchedCharacterList) do
          local HouseDispatchSystem = self.HouseModule:GetSubModuleSystem("HouseDispatch")
          local GlobalEffectList = HouseDispatchSystem:GetCharacterGlobalEffectListByInstID(RoleInstID, HouseID)
          local HouseEffectValue = _SP.DataManager.DataEnumTypeConfig.HouseEffectValue
          for _, SkillInfo in pairs(GlobalEffectList) do
            if SkillInfo.EffectTargetType == HouseEffectValue.Reward and SkillInfo.IsActive then
              for _, RewardItem in pairs(SkillInfo.EffectValue or {}) do
                if "table" == type(RewardItem) and RewardItem.ItemID then
                  table.insert(PatrolOverviewUIData.ExtraPatrolRawardItemList, {
                    ItemID = RewardItem.ItemID,
                    Count = RewardItem.Count
                  })
                elseif type(RewardItem) == "string" then
                  local itemIDStr, countStr = string.match(RewardItem, "^(%d+)=(%d+)$")
                  if itemIDStr then
                    table.insert(PatrolOverviewUIData.ExtraPatrolRawardItemList, {
                      ItemID = tonumber(itemIDStr),
                      Count = tonumber(countStr)
                    })
                  end
                end
              end
            end
          end
        end
      end
    else
      _SP.Logger.LogWarn("[PatrolOverview] s_CSM_RS_PatrolOverview:OpenPatrolOverviewUI HouseV2Data is nil! HouseID: %s", HouseID)
    end
  end
  table.sort(self.PatrolOverviewUIDataList, function(a, b)
    if a.DispatchState ~= b.DispatchState then
      if self.ParentSubModule.SubModuleConfig.EPatrolOverviewStateSort[a.DispatchState] ~= nil and self.ParentSubModule.SubModuleConfig.EPatrolOverviewStateSort[b.DispatchState] ~= nil then
        return self.ParentSubModule.SubModuleConfig.EPatrolOverviewStateSort[a.DispatchState] < self.ParentSubModule.SubModuleConfig.EPatrolOverviewStateSort[b.DispatchState]
      else
        _SP.Logger.LogError("s_CSM_RS_PatrolOverview:OpenPatrolOverviewUI: DispatchState invalid! a.DispatchState:%s b.DispatchState:%s", a.DispatchState, b.DispatchState)
        return false
      end
    elseif a.DispatchState == _SP.CommonEnumType.HouseDispatchTypeEnum.Reward or a.DispatchState == _SP.CommonEnumType.HouseDispatchTypeEnum.Dispatching then
      if a.HouseDispatchInfo.StartDispatchTime and b.HouseDispatchInfo.StartDispatchTime then
        if a.HouseDispatchInfo.StartDispatchTime ~= b.HouseDispatchInfo.StartDispatchTime then
          return a.HouseDispatchInfo.StartDispatchTime < b.HouseDispatchInfo.StartDispatchTime
        else
          _SP.Logger.LogError("s_CSM_RS_PatrolOverview:OpenPatrolOverviewUI: a.HouseDispatchInfo.StartDispatchTime == b.HouseDispatchInfo.StartDispatchTime! a.HouseDispatchInfo.StartDispatchTime:%s b.HouseDispatchInfo.StartDispatchTime:%s", a.HouseDispatchInfo.StartDispatchTime, b.HouseDispatchInfo.StartDispatchTime)
          return false
        end
      else
        _SP.Logger.LogError("s_CSM_RS_PatrolOverview:OpenPatrolOverviewUI: a.HouseDispatchInfo.StartDispatchTime or b.HouseDispatchInfo.StartDispatchTime invalid! a.HouseDispatchInfo.StartDispatchTime:%s b.HouseDispatchInfo.StartDispatchTime:%s", a.HouseDispatchInfo.StartDispatchTime, b.HouseDispatchInfo.StartDispatchTime)
        return false
      end
    elseif a.HouseID ~= b.HouseID then
      return a.HouseID > b.HouseID
    else
      _SP.Logger.LogError("s_CSM_RS_PatrolOverview:OpenPatrolOverviewUI: HouseID invalid! a.HouseID:%s b.HouseID:%s", a.HouseID, b.HouseID)
      return false
    end
  end)
  if BNotOpenUI then
  else
    self.ViewModel:OpenWidget("UMG_RealtySystem_ListScreen")
  end
end

function s_CSM_RS_PatrolOverview:GetPatrolRawardItem(HouseID)
  local PatrolRawardItemList = {}
  local P_HouseDispatchTableRow = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_HouseDispatchTable, HouseID)
  if not P_HouseDispatchTableRow then
    _SP.Logger.LogCfgError("P_HouseDispatchTable", HouseID, nil, "[PatrolOverview] s_CSM_RS_PatrolOverview:GetPatrolRawardItem P_HouseDispatchTableRow is nil! HouseID: %s", HouseID)
    return
  end
  for _, ItemData in pairs(P_HouseDispatchTableRow.DispatchItem or {}) do
    local ItemData = _SP.SPUtil.split(ItemData, "=")
    if 2 == #ItemData then
      table.insert(PatrolRawardItemList, {
        ItemID = tonumber(ItemData[1]),
        Count = tonumber(ItemData[2])
      })
    else
      _SP.Logger.LogWarn("[PatrolOverview] s_CSM_RS_PatrolOverview:GetPatrolRawardItem P_HouseDispatchTableRow.DispatchItem invalid! HouseID:%s,", HouseID)
    end
  end
  return PatrolRawardItemList
end

function s_CSM_RS_PatrolOverview:GetPatrolOverviewUIDataList()
  return _SP.DeepCopyTable(self.PatrolOverviewUIDataList, {})
end

function s_CSM_RS_PatrolOverview:GetPatrolSettlementUIDataList()
  return _SP.DeepCopyTable(self.PatrolSettlementUIDataList, {})
end

function s_CSM_RS_PatrolOverview:GetUnlockHouseIDListConst()
  return _SP.SPUtil.MakeDeepConst(self.UnlockHouseIDList or {})
end

return s_CSM_RS_PatrolOverview
