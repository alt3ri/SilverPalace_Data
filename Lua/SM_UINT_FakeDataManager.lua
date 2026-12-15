local SM_UINT_FakeDataManager = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_UINT_FakeDataManager.SubModuleConfig = _SP.MakeClass("Module/MainModule_UINavigationTest/SM_UINT_FakeDataManager/SMC_UINT_FakeDataManager"):New()
SM_UINT_FakeDataManager.SystemListConfig = _SP.MakeClass("Module/MainModule_UINavigationTest/SM_UINT_FakeDataManager/SL_UINT_FakeDataManager"):New()
SM_UINT_FakeDataManager.GemModeType = _SP.SPUtil.MakeConst({
  Normal = 1,
  Evolution = 2,
  Synthesis = 3
})

function SM_UINT_FakeDataManager:NormalizeGemID(Value)
  local NumberValue = tonumber(Value)
  local IntegerValue = NumberValue and math.tointeger(NumberValue) or nil
  return IntegerValue and IntegerValue > 0 and IntegerValue or nil
end

function SM_UINT_FakeDataManager:CopyArray(SourceArray)
  local Result = {}
  for Index, Value in ipairs(SourceArray or {}) do
    Result[Index] = Value
  end
  return Result
end

function SM_UINT_FakeDataManager:BuildEvolveEdgeKey(SourceGemID, TargetGemID)
  return string.format("E:%d:%d", SourceGemID, TargetGemID)
end

function SM_UINT_FakeDataManager:BuildMergeEdgeKey(SourceGemID1, SourceGemID2, TargetGemID)
  local FirstSourceGemID = math.min(SourceGemID1, SourceGemID2)
  local SecondSourceGemID = math.max(SourceGemID1, SourceGemID2)
  return string.format("M:%d:%d:%d", FirstSourceGemID, SecondSourceGemID, TargetGemID)
end

function SM_UINT_FakeDataManager:AddSourceGemRelation(SourceRelationMap, GemID, Edge)
  local RelationList = SourceRelationMap[GemID]
  if not RelationList then
    RelationList = {}
    SourceRelationMap[GemID] = RelationList
  end
  RelationList[#RelationList + 1] = Edge
end

function SM_UINT_FakeDataManager:BuildGemChainTestFixture(RequestedSourceGemID, bRequireCompendiumMapping)
  local GemConfigTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_WPGem)
  if type(GemConfigTable) ~= "table" then
    return nil, "P_WPGem is not ready"
  end
  local ValidGemIDs = {}
  for _, GemConfig in pairs(GemConfigTable) do
    local GemID = self:NormalizeGemID(GemConfig and GemConfig.ID)
    if GemID then
      ValidGemIDs[GemID] = true
    end
  end
  local EvolveEdges = {}
  local MergeEdges = {}
  local SourceRelationMap = {}
  local MaxGemID = 0
  for GemID in pairs(ValidGemIDs) do
    MaxGemID = math.max(MaxGemID, GemID)
  end
  for _, GemConfig in pairs(GemConfigTable) do
    local TargetGemID = self:NormalizeGemID(GemConfig and GemConfig.ID)
    local SourceGemIDs = GemConfig and GemConfig.GemSource
    local ModeType = tonumber(GemConfig and GemConfig.ModeType)
    if TargetGemID and type(SourceGemIDs) == "table" then
      local NormalizedSources = {}
      for _, SourceValue in ipairs(SourceGemIDs) do
        local SourceGemID = self:NormalizeGemID(SourceValue)
        if SourceGemID then
          NormalizedSources[#NormalizedSources + 1] = SourceGemID
        end
      end
      if ModeType == self.GemModeType.Evolution and 1 == #NormalizedSources and ValidGemIDs[NormalizedSources[1]] and NormalizedSources[1] ~= TargetGemID then
        local Edge = {
          EdgeKey = self:BuildEvolveEdgeKey(NormalizedSources[1], TargetGemID),
          src_gem_id = NormalizedSources[1],
          target_gem_id = TargetGemID
        }
        EvolveEdges[#EvolveEdges + 1] = Edge
        self:AddSourceGemRelation(SourceRelationMap, NormalizedSources[1], Edge)
      elseif ModeType == self.GemModeType.Synthesis and 2 == #NormalizedSources and ValidGemIDs[NormalizedSources[1]] and ValidGemIDs[NormalizedSources[2]] and NormalizedSources[1] ~= NormalizedSources[2] and NormalizedSources[1] ~= TargetGemID and NormalizedSources[2] ~= TargetGemID then
        table.sort(NormalizedSources)
        local Edge = {
          EdgeKey = self:BuildMergeEdgeKey(NormalizedSources[1], NormalizedSources[2], TargetGemID),
          source_gem_ids = self:CopyArray(NormalizedSources),
          target_gem_id = TargetGemID
        }
        MergeEdges[#MergeEdges + 1] = Edge
        self:AddSourceGemRelation(SourceRelationMap, NormalizedSources[1], Edge)
        self:AddSourceGemRelation(SourceRelationMap, NormalizedSources[2], Edge)
      end
    end
  end
  table.sort(EvolveEdges, function(Left, Right)
    return Left.EdgeKey < Right.EdgeKey
  end)
  table.sort(MergeEdges, function(Left, Right)
    return Left.EdgeKey < Right.EdgeKey
  end)
  local GemIDToCompendiumID = {}
  local CompendiumIDToGemID = {}
  local CompendiumTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_CompendiumContentTable)
  local WantedGemType = _SP.DataManager.DataEnumTypeConfig.CompendiumType.WantedGem
  local CompendiumModule = self:GetOtherSubModule("Compendium")
  local WantedGemContentType = WantedGemType
  for _, CompendiumConfig in pairs(CompendiumTable or {}) do
    local CompendiumTypeConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_CompendiumTypeTable, CompendiumConfig.CompendiumTypeId)
    if CompendiumTypeConfig and CompendiumTypeConfig.CompendiumType == WantedGemType and CompendiumConfig.ContentType == WantedGemContentType then
      local CompendiumID = self:NormalizeGemID(CompendiumConfig.ID)
      local ContentParam = CompendiumConfig.ContentParam
      local MappedGemID = type(ContentParam) == "table" and self:NormalizeGemID(ContentParam[1]) or nil
      if CompendiumID and MappedGemID and ValidGemIDs[MappedGemID] and not GemIDToCompendiumID[MappedGemID] and not CompendiumIDToGemID[CompendiumID] then
        GemIDToCompendiumID[MappedGemID] = CompendiumID
        CompendiumIDToGemID[CompendiumID] = MappedGemID
      end
    end
  end
  local SourceGemID = self:NormalizeGemID(RequestedSourceGemID)
  if nil ~= RequestedSourceGemID and not SourceGemID then
    return nil, string.format("invalid SourceGemID=%s", tostring(RequestedSourceGemID))
  end
  if SourceGemID and not ValidGemIDs[SourceGemID] then
    return nil, string.format("SourceGemID=%s is not configured in P_WPGem", tostring(SourceGemID))
  end
  local SourceCandidateList = {}
  for GemID in pairs(SourceRelationMap) do
    if not bRequireCompendiumMapping or GemIDToCompendiumID[GemID] then
      SourceCandidateList[#SourceCandidateList + 1] = GemID
    end
  end
  table.sort(SourceCandidateList)
  if SourceGemID then
    local bIsSourceCandidate = false
    for _, CandidateGemID in ipairs(SourceCandidateList) do
      if CandidateGemID == SourceGemID then
        bIsSourceCandidate = true
        break
      end
    end
    if not bIsSourceCandidate then
      local Reason = bRequireCompendiumMapping and "no source edge or compendium mapping" or "no source edge"
      return nil, string.format("SourceGemID=%s has %s", tostring(SourceGemID), Reason)
    end
  elseif #SourceCandidateList > 0 then
    SourceGemID = SourceCandidateList[math.random(1, #SourceCandidateList)]
  else
    return nil, "P_WPGem does not contain a valid source candidate"
  end
  local SourceEvolveEdges = {}
  for _, Edge in ipairs(EvolveEdges) do
    if Edge.src_gem_id == SourceGemID then
      SourceEvolveEdges[#SourceEvolveEdges + 1] = Edge
    end
  end
  local SourceMergeEdges = {}
  for _, Edge in ipairs(MergeEdges) do
    if Edge.source_gem_ids[1] == SourceGemID or Edge.source_gem_ids[2] == SourceGemID then
      SourceMergeEdges[#SourceMergeEdges + 1] = Edge
    end
  end
  return {
    EvolveEdge = SourceEvolveEdges[1],
    MergeEdge = SourceMergeEdges[1],
    AnyEvolveEdge = EvolveEdges[1],
    AnyMergeEdge = MergeEdges[1],
    FullEvolveEdges = SourceEvolveEdges,
    FullMergeEdges = SourceMergeEdges,
    SourceGemID = SourceGemID,
    ExpectedEdgeCount = #SourceEvolveEdges + #SourceMergeEdges,
    UnknownGemID = MaxGemID + 1000000,
    GemIDToCompendiumID = GemIDToCompendiumID,
    CompendiumIDToGemID = CompendiumIDToGemID
  }
end

local GemChainTestCases = {
  ViewData = {
    {
      Method = "SetupGemChainViewDataTest",
      WaitFrames = 2
    },
    {
      Method = "VerifyGemChainViewDataTest"
    }
  },
  BriefData = {
    {
      Method = "SetupGemChainBriefDataTest",
      WaitFrames = 2
    },
    {
      Method = "VerifyGemChainBriefDataTest"
    }
  },
  HasSource = {
    {
      Method = "SetupGemChainHasSourceTest",
      WaitFrames = 2
    },
    {
      Method = "VerifyGemChainHasSourceTest"
    }
  },
  CompendiumByGem = {
    {
      Method = "SetupGemChainCompendiumMappingTest",
      WaitFrames = 0
    },
    {
      Method = "VerifyGemChainCompendiumByGemTest"
    }
  },
  GemByCompendium = {
    {
      Method = "SetupGemChainCompendiumMappingTest",
      WaitFrames = 0
    },
    {
      Method = "VerifyGemChainGemByCompendiumTest"
    }
  },
  IsNewCompendium = {
    {
      Method = "VerifyGemIsNewCompendiumTest"
    }
  },
  IncrementAffected = {
    {
      Method = "SetupGemChainIncrementAffectedTest",
      WaitFrames = 2
    },
    {
      Method = "VerifyGemChainIncrementAffectedTest"
    }
  },
  EarlyIncrement = {
    {
      Method = "SetupGemChainEarlyIncrementTest",
      WaitFrames = 2
    },
    {
      Method = "ReleaseGemChainEarlyIncrementFullResponse",
      WaitFrames = 2
    },
    {
      Method = "VerifyGemChainEarlyIncrementTest"
    }
  },
  DuplicateFullResponse = {
    {
      Method = "SetupGemChainDuplicateFullResponseTest",
      WaitFrames = 2
    },
    {
      Method = "RequestGemChainDuplicateFullResponse",
      WaitFrames = 2
    },
    {
      Method = "VerifyGemChainDuplicateFullResponseTest"
    }
  },
  InvalidDualFieldIncrement = {
    {
      Method = "SetupGemChainInvalidDualFieldIncrementTest",
      WaitFrames = 2
    },
    {
      Method = "NotifyGemChainInvalidDualFieldIncrement",
      WaitFrames = 2
    },
    {
      Method = "VerifyGemChainInvalidDualFieldIncrementTest"
    }
  },
  RefreshFailure = {
    {
      Method = "SetupGemChainRefreshFailureTest",
      WaitFrames = 2
    },
    {
      Method = "RequestGemChainFailureRefresh",
      WaitFrames = 2
    },
    {
      Method = "VerifyGemChainRefreshFailureTest"
    }
  }
}
local GemChainTestGroups = {
  ViewData = {"ViewData"},
  BriefData = {"BriefData"},
  HasSource = {"HasSource"},
  CompendiumByGem = {
    "CompendiumByGem"
  },
  GemByCompendium = {
    "GemByCompendium"
  },
  IsNewCompendium = {
    "IsNewCompendium"
  },
  IncrementAffected = {
    "IncrementAffected"
  },
  Lifecycle = {
    "EarlyIncrement",
    "DuplicateFullResponse",
    "InvalidDualFieldIncrement",
    "RefreshFailure"
  }
}
SM_UINT_FakeDataManager.CompendiumTestCases = _SP.SPUtil.MakeConst({
  FullSnapshot = {
    {
      Method = "SetupCompendiumFullSnapshotTest",
      WaitFrames = 2
    },
    {
      Method = "VerifyCompendiumFullSnapshotTest"
    }
  },
  DuplicateFullSnapshot = {
    {
      Method = "SetupCompendiumDuplicateFullSnapshotTest",
      WaitFrames = 2
    },
    {
      Method = "RequestCompendiumDuplicateFullSnapshot",
      WaitFrames = 2
    },
    {
      Method = "VerifyCompendiumDuplicateFullSnapshotTest"
    }
  },
  EarlyIncrement = {
    {
      Method = "SetupCompendiumEarlyIncrementTest",
      WaitFrames = 2
    },
    {
      Method = "ReleaseCompendiumEarlyIncrementFullResponse",
      WaitFrames = 1
    },
    {
      Method = "VerifyCompendiumEarlyIncrementTest"
    }
  },
  IncrementEvent = {
    {
      Method = "SetupCompendiumIncrementEventTest",
      WaitFrames = 2
    },
    {
      Method = "NotifyCompendiumIncrementEvent",
      WaitFrames = 2
    },
    {
      Method = "VerifyCompendiumIncrementEventTest"
    }
  },
  AwardViewData = {
    {
      Method = "SetupCompendiumAwardViewDataTest",
      WaitFrames = 2
    },
    {
      Method = "VerifyCompendiumAwardViewDataTest"
    }
  },
  ClaimSingle = {
    {
      Method = "SetupCompendiumClaimSingleTest",
      WaitFrames = 2
    },
    {
      Method = "RequestCompendiumClaimSingle",
      WaitFrames = 2
    },
    {
      Method = "VerifyCompendiumClaimSingleTest"
    }
  },
  ClaimAll = {
    {
      Method = "SetupCompendiumClaimAllTest",
      WaitFrames = 2
    },
    {
      Method = "RequestCompendiumClaimAll",
      WaitFrames = 2
    },
    {
      Method = "VerifyCompendiumClaimAllTest"
    }
  },
  ClaimFailure = {
    {
      Method = "SetupCompendiumClaimFailureTest",
      WaitFrames = 2
    },
    {
      Method = "RequestCompendiumClaimFailure",
      WaitFrames = 2
    },
    {
      Method = "VerifyCompendiumClaimFailureTest"
    }
  },
  ClaimAllMismatch = {
    {
      Method = "SetupCompendiumClaimAllMismatchTest",
      WaitFrames = 2
    },
    {
      Method = "RequestCompendiumClaimAllMismatch",
      WaitFrames = 2
    },
    {
      Method = "VerifyCompendiumClaimAllMismatchTest"
    }
  },
  ClaimAllFailure = {
    {
      Method = "SetupCompendiumClaimAllFailureTest",
      WaitFrames = 2
    },
    {
      Method = "RequestCompendiumClaimAllFailure",
      WaitFrames = 2
    },
    {
      Method = "VerifyCompendiumClaimAllFailureTest"
    }
  },
  ClaimInFlightDisconnect = {
    {
      Method = "SetupCompendiumClaimInFlightDisconnectTest",
      WaitFrames = 2
    },
    {
      Method = "RequestCompendiumHeldClaimAndDisconnect",
      WaitFrames = 2
    },
    {
      Method = "ReleaseCompendiumLateClaimResponses",
      WaitFrames = 2
    },
    {
      Method = "VerifyCompendiumClaimInFlightDisconnectTest"
    }
  },
  IndependentSnapshots = {
    {
      Method = "SetupCompendiumIndependentSnapshotsTest",
      WaitFrames = 2
    },
    {
      Method = "RequestCompendiumInvalidAwardHistory",
      WaitFrames = 2
    },
    {
      Method = "VerifyCompendiumIndependentSnapshotsTest"
    }
  },
  InvalidEntryIndependentSnapshot = {
    {
      Method = "SetupCompendiumInvalidEntryIndependentTest",
      WaitFrames = 2
    },
    {
      Method = "RequestCompendiumInvalidEntrySnapshot",
      WaitFrames = 2
    },
    {
      Method = "VerifyCompendiumInvalidEntryIndependentTest"
    }
  },
  WantedHandlers = {
    {
      Method = "SetupCompendiumWantedHandlersTest",
      WaitFrames = 2
    },
    {
      Method = "VerifyCompendiumWantedHandlersTest"
    }
  }
})
SM_UINT_FakeDataManager.CompendiumTestGroups = _SP.SPUtil.MakeConst({
  FullAndIncrement = {
    "FullSnapshot",
    "DuplicateFullSnapshot",
    "EarlyIncrement",
    "IncrementEvent"
  },
  AwardViewData = {
    "AwardViewData"
  },
  ClaimSingle = {
    "ClaimSingle",
    "ClaimFailure",
    "ClaimInFlightDisconnect"
  },
  ClaimAll = {
    "ClaimAll",
    "ClaimAllFailure",
    "ClaimAllMismatch"
  },
  IndependentSnapshots = {
    "IndependentSnapshots",
    "InvalidEntryIndependentSnapshot"
  },
  WantedHandlers = {
    "WantedHandlers"
  },
  All = {
    "FullSnapshot",
    "DuplicateFullSnapshot",
    "EarlyIncrement",
    "IncrementEvent",
    "AwardViewData",
    "ClaimSingle",
    "ClaimAll",
    "ClaimAllFailure",
    "ClaimFailure",
    "ClaimInFlightDisconnect",
    "ClaimAllMismatch",
    "IndependentSnapshots",
    "InvalidEntryIndependentSnapshot",
    "WantedHandlers"
  }
})

function SM_UINT_FakeDataManager:OnConstruct()
  self.DelayTimer = _SP.DeclarationUtil.LuaTimerEvent()
  self.PopupTimer = _SP.DeclarationUtil.LuaTimerEvent()
  self.GemChainTestRunner = nil
  self.GemChainTestResults = {}
  self.GemChainTestFixture = nil
  self.GemChainTestContext = nil
  self.CompendiumTestRunner = nil
  self.CompendiumTestResults = {}
  self.CompendiumTestFixture = nil
  self.CompendiumTestContext = nil
end

function SM_UINT_FakeDataManager:OnInitialize(MainModuleConfig)
  self:BuildWheelFakeData()
  self:BuildMapFakeData()
  self:UnlockAllCondition()
  self:UnlockAllFeature()
  self:BuildRegionFakeData()
end

function SM_UINT_FakeDataManager:OnUnInitialize()
  self:StopGemChainTests()
  self:StopCompendiumTests()
  self.DelayTimer:UnBind()
  self.PopupTimer:UnBind()
end

function SM_UINT_FakeDataManager:NeedAutoTickSystem()
  return true
end

function SM_UINT_FakeDataManager:NeedAutoTickSubModule()
  return true
end

function SM_UINT_FakeDataManager:OnCoreTick(DeltaTime)
  if self.DelayTimer ~= nil then
    self.DelayTimer:TickEvent(DeltaTime)
  end
  if nil ~= self.PopupTimer then
    self.PopupTimer:TickEvent(DeltaTime)
  end
  self:TickGemChainTests()
  self:TickCompendiumTests()
end

function SM_UINT_FakeDataManager:BuildMapFakeData()
  local mapModule = self:GetOtherSubModule("MapSubModule")
  if not mapModule then
    return
  end
  local mapSystem = mapModule:GetSubModuleSystem("Map")
  if not mapSystem then
    return
  end
  mapSystem:OnInitializeNetworkData()
end

function SM_UINT_FakeDataManager:BuildWheelFakeData()
  local wheelSubModule = self:GetOtherSubModule("QuickWheelModule")
  if not wheelSubModule then
    return
  end
  local wheelSystem = wheelSubModule:GetSubModuleSystem("QuickWheel")
  if not wheelSystem then
    return
  end
  wheelSystem.JoyStickSensitivityScale = 5.0
end

function SM_UINT_FakeDataManager:UnlockAllCondition()
  local GlobalEventModule = self:GetOtherSubModule("GlobalEvent")
  if GlobalEventModule then
    local GlobalEventSystem = GlobalEventModule:GetGlobalEventSystem()
    local FakeMsgInfo = {
      result = 0,
      unlock_condition_list = {}
    }
    local UnlockConditionTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_UnlockConditionTable)
    for _, v in pairs(UnlockConditionTable or {}) do
      table.insert(FakeMsgInfo.unlock_condition_list, v.ID)
    end
    GlobalEventSystem:OnUnlockConditionQueryRsp(FakeMsgInfo)
  end
end

function SM_UINT_FakeDataManager:UnlockAllFeature()
  local UnlockFeatureTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_UnlockFeatureTable)
  if not UnlockFeatureTable then
    return
  end
  for _, v in pairs(UnlockFeatureTable) do
    if v.ClientSystemType then
      _SP.SystemFunctionController:SetSystemFunctionUnlockState(v.ClientSystemType, 1, "GlobalEvent")
      _SP.Logger.LogFormat("s_CSM_GE_GlobalEvent:OnUnlockFeatureUpdateNtf FeatureID:%q ClientSystemType:%q Unlocked", v.ID, v.ClientSystemType)
    end
  end
end

function SM_UINT_FakeDataManager:GetFakeTaskNet()
  local FakeNetWork = self:GetOtherSubModule("FakeNetWork")
  if nil == FakeNetWork then
    return
  end
  local TaskModule = FakeNetWork:GetSubModuleSystem("Task")
  if nil == TaskModule then
    return
  end
  return TaskModule
end

function SM_UINT_FakeDataManager:BuildItemFakeData(itemID, itemNum)
  local playerDetailDataModule = _SP.ModuleManager.CurrentModule.SubModules.PlayerDetailDataModule
  if not playerDetailDataModule then
    return
  end
  local BagDataSystem = playerDetailDataModule:GetSubModuleSystem("BagData")
  local msgInfo = {}
  msgInfo.items = {}
  
  local function add(itemid, count)
    local itemInfo = {}
    itemInfo.bind_id = itemid
    itemInfo.item_id = itemid
    itemInfo.item_num = count
    msgInfo.items[#msgInfo.items + 1] = itemInfo
  end
  
  if itemID then
    add(itemID, itemNum or 10)
  else
    local ItemTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_ItemTable)
    for key, value in pairs(ItemTable) do
      add(value.ID, itemNum or 10)
    end
  end
  BagDataSystem:OnItemChangeResponse(msgInfo)
end

function SM_UINT_FakeDataManager:BuildShopFakeData(ShopID)
  local ShopModule = self:GetOtherSubModule("ShopModule")
  if not ShopModule then
    return
  end
  ShopModule:OpenShop(ShopID)
  local FakeMsgInfo = {
    result = 0,
    shop_id = ShopID,
    goods = {}
  }
  local ShopItem = ShopModule:GetShopInfoByID(ShopID)
  if not ShopItem then
    return
  end
  for _, v in pairs(ShopItem.CommodityInfos) do
    local good = {
      id = v.CommodityID,
      period_type = "ENM_PERIOD_NONE",
      money_num = 500,
      money_id = 1,
      period_num = 10
    }
    table.insert(FakeMsgInfo.goods, good)
  end
  self.DelayTimer:Bind(self, function()
    ShopModule:GetShopMainSystem():OnShopGoodsListRsp(FakeMsgInfo)
  end)
  self.DelayTimer:Start(false, 0.5)
end

function SM_UINT_FakeDataManager:BuildMoneyFakeData(MoneyType, Number)
  local FakePlayerMoney = {
    {
      type = MoneyType,
      amount = Number or 100000
    }
  }
  _SP.NetWork:HandleMoneyDataUpdate(FakePlayerMoney)
end

function SM_UINT_FakeDataManager:OpenDieWidget()
  local DeathUIModule = self:GetOtherSubModule("DeathUI")
  if not DeathUIModule then
    return
  end
  DeathUIModule:RegisterClickRebirth(self, function()
    DeathUIModule:CloseDeathUI()
  end)
  DeathUIModule:OpenDeathUI()
end

function SM_UINT_FakeDataManager:OpenDetectiveGuide()
  _SP.SystemFunctionController:SwitchMutexGroup("DetectiveGuide", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "active_reason", {}, false)
end

function SM_UINT_FakeDataManager:OpenDungeonSettlementWidget(bSucceeded)
  local DungeonUIDispatcherModule = self:GetOtherSubModule("DungeonUIDispatcher")
  if not DungeonUIDispatcherModule then
    return
  end
  local UIParam = {
    Victory = false,
    RewardList = {},
    IsLimitReached = false,
    CountDownTime = 60,
    DungeonID = 201001
  }
  DungeonUIDispatcherModule:DispatchEvent(DungeonUIDispatcherModule.EventEnum.ShowDungeonSettlementUI, UIParam)
end

function SM_UINT_FakeDataManager:BuildStoreFakeData(storeId, subStoreId, payResult, payErrorCode)
  self.payResult = payResult or 1
  self.payErrorCode = payErrorCode or 0
  _SP.ThirdPartyCppEventCenter:UnRegisterCppEvent(_SP.PaymentSystem.OnHPayDoneEventID)
  _SP.ThirdPartyCppEventCenter:UnRegisterCppEvent(_SP.PaymentSystem.OnHQueryProductDoneEventID)
  _SP.SystemFunctionController:SwitchMutexGroup("StoreUI", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "active_reason", {storeId, subStoreId}, false)
end

function SM_UINT_FakeDataManager:WantedPosterRevivePopup()
  local WantedPosterReviveModule = self:GetOtherSubModule("WantedPosterRevive")
  if WantedPosterReviveModule then
    WantedPosterReviveModule:GetReviveSystem().GetRevivableCharacterIDList = function(self)
      local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
      if nil == PlayerDetailDataModule then
        _SP.Logger.LogWarn("s_WP_WPR_Revive:GetRevivableCharacterIDList -- PlayerDetailDataModule is nil")
        return {}
      end
      local CharacterIDList = PlayerDetailDataModule:GetCurrentTeamInstIDList()
      if nil == CharacterIDList then
        _SP.Logger.LogWarn("s_WP_WPR_Revive:GetRevivableCharacterIDList -- CharacterIDList is nil")
        return {}
      end
      local RevivableCharacterIDList = {}
      for i = 1, _SP.SPUtil.CountTableNum(CharacterIDList) - 1 do
        table.insert(RevivableCharacterIDList, CharacterIDList[i])
      end
      return RevivableCharacterIDList
    end
    WantedPosterReviveModule:OpenRevivePopup()
  end
end

function SM_UINT_FakeDataManager:WantedPosterShop(ShopID)
  local WantedPosterShopModule = self:GetOtherSubModule("WantedPosterShop")
  if WantedPosterShopModule then
    local RawWantedPosterShop = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WantedPosterShop, ShopID)
    if not RawWantedPosterShop then
      return
    end
    local FakeMsgInfo = {
      result = 0,
      shop = {
        shop_id = ShopID,
        goods_list = {}
      }
    }
    local ShopItemNum = 10
    local P_WPShop = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_WPShop)
    local Count = 0
    for _, v in pairs(P_WPShop) do
      Count = Count + 1
      if ShopItemNum <= Count then
        break
      end
      local Temp = {
        goods_id = v.ID,
        buy_count = 0,
        price = v.CostNum
      }
      table.insert(FakeMsgInfo.shop.goods_list, Temp)
    end
    WantedPosterShopModule:OpenShop(ShopID)
    self.DelayTimer:Bind(self, function()
      WantedPosterShopModule:GetShopManagerSystem():OnShopGoodsListRsp(FakeMsgInfo)
    end)
    self.DelayTimer:Start(false, 0.5)
  end
end

function SM_UINT_FakeDataManager:WantedPosterSettlement()
  local WantedPosterSettlementModule = self:GetOtherSubModule("WantedPosterSettlement")
  if WantedPosterSettlementModule then
    local SettlementParam = {
      EntryID = 10101,
      AwardFirst = {
        {ItemID = 11301001, ItemNum = 1},
        {ItemID = 11301002, ItemNum = 5}
      },
      AwardCommon = {
        {ItemID = 11301003, ItemNum = 2},
        {ItemID = 11301004, ItemNum = 10}
      },
      Resource = {
        BlessIDs = {
          1001,
          1002,
          1003
        },
        CoinsTotal = 9999,
        BionicsIDs = {8100101, 8100102},
        RelicIDs = {
          10001,
          10002,
          10003
        },
        Bonds = {
          {ID = 1, Point = 2},
          {ID = 2, Point = 2}
        }
      },
      FinishStep = 5,
      MaxStep = 5,
      Victory = true,
      FinishCount = 2,
      BattlePassID = 4001,
      BattlePassAddScore = 120,
      BattlePassTotalScore = 1320
    }
    WantedPosterSettlementModule:OpenWPSettlementUI(SettlementParam)
  end
end

function SM_UINT_FakeDataManager:WantedPosterCreatureObtain()
end

function SM_UINT_FakeDataManager:WantedPosterCreatureChoose()
end

function SM_UINT_FakeDataManager:OpenBag()
  _SP.SystemFunctionController:SwitchMutexGroup("MainHUD_BagShow", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "MainHUD_BagShow", {}, false)
end

function SM_UINT_FakeDataManager:OpenNewRoleUI()
  local FakeNetWork = self:GetOtherSubModule("FakeNetWork")
  if nil == FakeNetWork then
    return
  end
  local PreciousAward = FakeNetWork:GetSubModuleSystem("PreciousAward")
  if nil == PreciousAward then
    return
  end
  PreciousAward:NotifyPreciousAward({
    PreciousAward:BuildPreciousAward(29900003, true, {
      {item_id = 11201001, count = 1}
    }),
    PreciousAward:BuildPreciousAward(11041001, true, {
      {item_id = 11201001, count = 1}
    }),
    PreciousAward:BuildPreciousAward(11041003, true, {
      {item_id = 11201001, count = 1}
    }),
    PreciousAward:BuildPreciousAward(11041004, true, {
      {item_id = 11201001, count = 1}
    }),
    PreciousAward:BuildPreciousAward(11041006, true, {
      {item_id = 11201001, count = 1}
    }),
    PreciousAward:BuildPreciousAward(29900004, true, {
      {item_id = 11201001, count = 1}
    })
  }, _SP.MsgEnum.EnmItemReason.ENM_ITEM_CHANGE_GM)
end

function SM_UINT_FakeDataManager:FakeWorldLevelChange()
  local msgInfo = {result = 0, world_level = 2}
  _SP.NetWork:OnChangeWorldLevelRsp(msgInfo)
end

function SM_UINT_FakeDataManager:OpenSettingUI()
  _SP.SystemFunctionController:SwitchMutexGroup("GameSettingUI", _SP.SystemFunctionController.Config.SwitchReason.UserOperation, "GameSettingUI", {}, false)
end

function SM_UINT_FakeDataManager:OpenSCUI()
  local msg = {
    result = 0,
    in_battle_uniq_id = 0,
    item_list = {
      {
        silver_creature_data = {level = 20},
        item_id = 29900001,
        uniq_id = 1
      }
    }
  }
  _SP.ModuleManager.CurrentModule.SubModules.SilverCreatureSystem.SubSystems.SCData:OnReceiveSCList(msg)
  _SP.SystemFunctionController:SwitchMutexGroup("SilverCreatureUI", _SP.SystemFunctionController.Config.SwitchReason.SystemLogic, "SilverCreatureData", {}, false)
end

function SM_UINT_FakeDataManager:BuildRegionFakeData()
  if _SP.ModuleManager.CurrentModule.SubModules.MapExplorationManger then
    local msg = {
      result = 0,
      region_progress = {
        {
          region_id = 0,
          sub_region_progress = {
            {
              sub_region_id = 100001004001,
              claimed_progress_value = {},
              progress = {},
              security_level = 0,
              cur_progress = 10000
            }
          }
        },
        {
          region_id = 100001001,
          sub_region_progress = {
            {
              sub_region_id = 100001001001,
              claimed_progress_value = {},
              progress = {
                {count = 0, sequence_id = 8},
                {count = 1, sequence_id = 5}
              },
              security_level = 0,
              cur_progress = 10000
            },
            {
              sub_region_id = 100001004001,
              claimed_progress_value = {},
              progress = {
                {count = 0, sequence_id = 3},
                {count = 1, sequence_id = 112031002},
                {count = 1, sequence_id = 112031003}
              },
              security_level = 0,
              cur_progress = 10000
            },
            {
              sub_region_id = 100001001002,
              claimed_progress_value = {},
              progress = {},
              security_level = 0,
              cur_progress = 10000
            }
          }
        }
      }
    }
    _SP.ModuleManager.CurrentModule.SubModules.MapExplorationManger.SubSystems.RegionalProgressSystem:OnRegionalProgressRes(msg)
  end
end

function SM_UINT_FakeDataManager:OpenFakeAwardShow()
  local FakeNetWork = self:GetOtherSubModule("FakeNetWork")
  if nil == FakeNetWork then
    return
  end
  local PreciousAward = FakeNetWork:GetSubModuleSystem("PreciousAward")
  if nil == PreciousAward then
    return
  end
  local TimeCounter = 5
  self.DelayTimer:Bind(self, function()
    if TimeCounter < 0 then
      self.DelayTimer:Reset()
      return
    end
    PreciousAward:NotifyDefaultAward(PreciousAward:BuildDefaultItemAward())
    TimeCounter = TimeCounter - 1
  end)
  self.DelayTimer:Start(true, 0.01)
end

function SM_UINT_FakeDataManager:SetCompendiumState(InCompendiumID, InState)
  local FakeNetWork = self:GetOtherSubModule("FakeNetWork")
  if nil == FakeNetWork then
    return
  end
  local Compendium = FakeNetWork:GetSubModuleSystem("Compendium")
  if nil == Compendium then
    return
  end
  Compendium:SetCompendiumState(InCompendiumID, InState)
end

function SM_UINT_FakeDataManager:GetGemChainTestGemModule()
  return self:GetOtherSubModule("WantedPosterGemSystem")
end

function SM_UINT_FakeDataManager:GetGemChainTestFakeNetwork()
  local FakeNetWorkModule = self:GetOtherSubModule("FakeNetWork")
  if not FakeNetWorkModule then
    return nil
  end
  return FakeNetWorkModule:GetSubModuleSystem("WantedGemChain")
end

function SM_UINT_FakeDataManager:LogGemChainTest(Message, ...)
  if select("#", ...) > 0 then
    _SP.Logger.Log("[GemChainUnitTest] " .. string.format(Message, ...))
  else
    _SP.Logger.Log("[GemChainUnitTest] " .. tostring(Message))
  end
end

function SM_UINT_FakeDataManager:GemChainTestAssert(bCondition, Message, ...)
  local Result = self.GemChainTestResults[self.GemChainTestRunner.CurrentCase]
  if not Result then
    return false
  end
  local bPassed = true == bCondition
  local FormattedMessage = select("#", ...) > 0 and string.format(Message, ...) or tostring(Message)
  Result.AssertCount = Result.AssertCount + 1
  if not bPassed then
    Result.FailCount = Result.FailCount + 1
    Result.Status = "Fail"
    Result.Failures[#Result.Failures + 1] = FormattedMessage
    _SP.Logger.LogWarn("[GemChainUnitTest] [FAIL] %s: %s", tostring(self.GemChainTestRunner.CurrentCase), FormattedMessage)
  else
    self:LogGemChainTest("[PASS] %s: %s", tostring(self.GemChainTestRunner.CurrentCase), FormattedMessage)
  end
  return bPassed
end

function SM_UINT_FakeDataManager:BuildGemChainTestFixtureForRun(GroupName, SourceGemID)
  self.GemChainTestFixture = nil
  local bRequireCompendiumMapping = "CompendiumByGem" == GroupName or "GemByCompendium" == GroupName or "IsNewCompendium" == GroupName
  local Fixture, ErrorMessage = self:BuildGemChainTestFixture(SourceGemID, bRequireCompendiumMapping)
  if not Fixture then
    self:LogGemChainTest("fixture unavailable: %s", tostring(ErrorMessage))
    return false
  end
  self.GemChainTestFixture = Fixture
  self:LogGemChainTest("fixture source_gem_id=%s evolve_edges=%s merge_edges=%s compendium_id=%s", tostring(Fixture.SourceGemID), tostring(#Fixture.FullEvolveEdges), tostring(#Fixture.FullMergeEdges), tostring(Fixture.GemIDToCompendiumID[Fixture.SourceGemID]))
  return true
end

function SM_UINT_FakeDataManager:PrepareGemChainFullResponse(Result, EvolveEdges, MergeEdges)
  local FakeGemChain = self:GetGemChainTestFakeNetwork()
  local GemModule = self:GetGemChainTestGemModule()
  if not FakeGemChain or not GemModule then
    return false
  end
  FakeGemChain:Reset()
  FakeGemChain:SetFullResponse(Result, EvolveEdges, MergeEdges)
  return true
end

function SM_UINT_FakeDataManager:RequestGemChainFullSnapshot(bForce)
  local GemModule = self:GetGemChainTestGemModule()
  return nil ~= GemModule and GemModule:RequestGemChainIfNeed(true == bForce) or false
end

function SM_UINT_FakeDataManager:GetGemChainView(GemID)
  local GemModule = self:GetGemChainTestGemModule()
  return GemModule and GemModule:GetGemChainViewData(GemID) or nil
end

function SM_UINT_FakeDataManager:FindGemChainEdge(ViewData, EdgeKey)
  for _, Edge in ipairs(ViewData and ViewData.OrderedEdges or {}) do
    if Edge.EdgeKey == EdgeKey then
      return Edge
    end
  end
  return nil
end

function SM_UINT_FakeDataManager:NotifyGemChainTestIncrement(FakeGemChain, Edge)
  if not FakeGemChain or not Edge then
    return
  end
  if Edge.src_gem_id then
    FakeGemChain:NotifyIncrement({
      src_gem_id = Edge.src_gem_id,
      target_gem_id = Edge.target_gem_id
    }, nil)
  else
    FakeGemChain:NotifyIncrement(nil, {
      source_gem_ids = self:CopyArray(Edge.source_gem_ids),
      target_gem_id = Edge.target_gem_id
    })
  end
end

function SM_UINT_FakeDataManager:OnGemChainTestChanged(Payload)
  self.GemChainTestContext.LastChangedPayload = _SP.DeepCopyTable(Payload or {}, {})
end

function SM_UINT_FakeDataManager:StartGemChainTests(GroupName, SourceGemID)
  if self.GemChainTestRunner and self.GemChainTestRunner.Active then
    _SP.Logger.LogWarn("[GemChainUnitTest] another test suite is running")
    return
  end
  if not self:BuildGemChainTestFixtureForRun(GroupName, SourceGemID) then
    self.GemChainTestResults = {
      Fixture = {
        Status = "Fail",
        AssertCount = 1,
        FailCount = 1,
        Failures = {
          "test fixture is unavailable"
        }
      }
    }
    self:PrintGemChainTestReport()
    return
  end
  local CaseNames = GemChainTestGroups[GroupName]
  if not CaseNames then
    _SP.Logger.LogWarn("[GemChainUnitTest] unknown test group=%s", tostring(GroupName))
    return
  end
  self.GemChainTestResults = {}
  self.GemChainTestContext = {}
  self.GemChainTestRunner = {
    Active = true,
    GroupName = GroupName,
    CaseNames = CaseNames,
    CaseIndex = 0,
    StepIndex = 0,
    WaitFrames = 0,
    CurrentCase = nil
  }
  self:StartNextGemChainTestCase()
end

function SM_UINT_FakeDataManager:StartNextGemChainTestCase()
  local Runner = self.GemChainTestRunner
  Runner.CaseIndex = Runner.CaseIndex + 1
  local CaseName = Runner.CaseNames[Runner.CaseIndex]
  if not CaseName then
    Runner.Active = false
    self:PrintGemChainTestReport()
    return
  end
  Runner.CurrentCase = CaseName
  Runner.StepIndex = 1
  self.GemChainTestContext = {}
  self.GemChainTestResults[CaseName] = {
    Status = "Pass",
    AssertCount = 0,
    FailCount = 0,
    Failures = {}
  }
  self:LogGemChainTest("---- start %s (%d/%d) ----", CaseName, Runner.CaseIndex, #Runner.CaseNames)
  self:ExecuteGemChainTestStep()
end

function SM_UINT_FakeDataManager:ExecuteGemChainTestStep()
  local Runner = self.GemChainTestRunner
  local TestCase = GemChainTestCases[Runner.CurrentCase]
  local Step = TestCase and TestCase[Runner.StepIndex]
  if not Step then
    self:FinishGemChainTestCase()
    return
  end
  local Method = self[Step.Method]
  if type(Method) ~= "function" then
    self:GemChainTestAssert(false, "missing test method %s", tostring(Step.Method))
  else
    Method(self)
  end
  Runner.WaitFrames = Step.WaitFrames or 0
end

function SM_UINT_FakeDataManager:TickGemChainTests()
  local Runner = self.GemChainTestRunner
  if not Runner or not Runner.Active then
    return
  end
  if Runner.WaitFrames > 0 then
    Runner.WaitFrames = Runner.WaitFrames - 1
    return
  end
  Runner.StepIndex = Runner.StepIndex + 1
  self:ExecuteGemChainTestStep()
end

function SM_UINT_FakeDataManager:FinishGemChainTestCase()
  local Runner = self.GemChainTestRunner
  local Result = self.GemChainTestResults[Runner.CurrentCase]
  if Result.FailCount > 0 then
    Result.Status = "Fail"
  else
    Result.Status = "Pass"
  end
  self:LogGemChainTest("---- finish %s: %s ----", Runner.CurrentCase, Result.Status)
  self:StartNextGemChainTestCase()
end

function SM_UINT_FakeDataManager:StopGemChainTests()
  if self.GemChainTestRunner then
    self.GemChainTestRunner.Active = false
  end
  self.GemChainTestRunner = nil
end

function SM_UINT_FakeDataManager:SetupGemChainViewDataTest()
  local Fixture = self.GemChainTestFixture
  local bPrepared = self:PrepareGemChainFullResponse(0, Fixture.FullEvolveEdges, Fixture.FullMergeEdges)
  self.GemChainTestContext.RequestSent = bPrepared and self:RequestGemChainFullSnapshot(true) or false
end

function SM_UINT_FakeDataManager:VerifyGemChainViewDataTest()
  local Fixture = self.GemChainTestFixture
  local ViewData = self:GetGemChainView(Fixture.SourceGemID)
  self:GemChainTestAssert(self.GemChainTestContext.RequestSent == true, "GetGemChainViewData test request is sent")
  self:GemChainTestAssert(nil ~= ViewData and ViewData.LoadState == "Ready", "GetGemChainViewData returns Ready data")
  self:GemChainTestAssert(nil ~= ViewData and true == ViewData.bConfigReady and true == ViewData.bServerSnapshotReady and true == ViewData.bHasUsableSnapshot, "ViewData exposes a usable config and server snapshot")
  self:GemChainTestAssert(nil ~= ViewData and ViewData.CurrentGemID == Fixture.SourceGemID, "ViewData.CurrentGemID matches query GemID")
  self:GemChainTestAssert(nil ~= ViewData and #ViewData.OrderedEdges == Fixture.ExpectedEdgeCount, "source-side query returns all %s configured edges", tostring(Fixture.ExpectedEdgeCount))
  for _, EvolveEdge in ipairs(Fixture.FullEvolveEdges) do
    self:GemChainTestAssert(nil ~= self:FindGemChainEdge(ViewData, EvolveEdge.EdgeKey), "source-side query contains evolve edge %s", tostring(EvolveEdge.EdgeKey))
  end
  for _, MergeEdge in ipairs(Fixture.FullMergeEdges) do
    self:GemChainTestAssert(nil ~= self:FindGemChainEdge(ViewData, MergeEdge.EdgeKey), "source-side query contains merge edge %s", tostring(MergeEdge.EdgeKey))
  end
  local TargetEdge = Fixture.FullEvolveEdges[1] or Fixture.FullMergeEdges[1]
  if TargetEdge then
    local TargetViewData = self:GetGemChainView(TargetEdge.target_gem_id)
    local TargetSideEdge = self:FindGemChainEdge(TargetViewData, TargetEdge.EdgeKey)
    local SourceSideEdge = self:FindGemChainEdge(ViewData, TargetEdge.EdgeKey)
    self:GemChainTestAssert(nil == TargetSideEdge, "target-side query does not return an edge when the Gem is not one of its sources")
    self:GemChainTestAssert(nil ~= SourceSideEdge and SourceSideEdge.CurrentGemRole == "Source", "source-side query marks the current Gem role as Source")
    self:GemChainTestAssert(nil ~= SourceSideEdge and nil ~= SourceSideEdge.TargetNode and SourceSideEdge.TargetNode.GemID == TargetEdge.target_gem_id and SourceSideEdge.TargetNode.NodeRole == "Target", "chain node ViewData contains stable relation identifiers")
    self:GemChainTestAssert(nil ~= SourceSideEdge and nil ~= SourceSideEdge.TargetNode and nil == SourceSideEdge.TargetNode.Name and nil == SourceSideEdge.TargetNode.Icon and nil == SourceSideEdge.TargetNode.ModeType and nil == SourceSideEdge.TargetNode.GemType and nil == SourceSideEdge.TargetNode.Tags, "chain node ViewData does not duplicate static display config")
  end
  local GemModule = self:GetGemChainTestGemModule()
  local UnsupportedType = _SP.DataManager.DataEnumTypeConfig.CompendiumType.WantedBless
  local UnsupportedData = GemModule and GemModule:GetCompendiumGemChainViewData(UnsupportedType, Fixture.SourceGemID) or nil
  self:GemChainTestAssert(nil ~= UnsupportedData and UnsupportedData.bSupported == false and UnsupportedData.ErrorCode == "Unsupported", "non-WantedGem compendium type returns explicit Unsupported")
  if ViewData and ViewData.OrderedEdges[1] then
    local OriginalEdgeKey = ViewData.OrderedEdges[1].EdgeKey
    ViewData.OrderedEdges[1].EdgeKey = "TestMutation"
    local RequeryData = self:GetGemChainView(Fixture.SourceGemID)
    self:GemChainTestAssert(RequeryData.OrderedEdges[1].EdgeKey == OriginalEdgeKey, "ViewData mutation does not change the cached chain data")
  end
end

function SM_UINT_FakeDataManager:SetupGemChainIncrementAffectedTest()
  local Fixture = self.GemChainTestFixture
  self:PrepareGemChainFullResponse(0, {}, {})
  self.GemChainTestContext.RequestSent = self:RequestGemChainFullSnapshot(true)
  local FakeGemChain = self:GetGemChainTestFakeNetwork()
  local Edge = Fixture.EvolveEdge or Fixture.MergeEdge
  self.GemChainTestContext.IncrementEdge = Edge
  self:NotifyGemChainTestIncrement(FakeGemChain, Edge)
end

function SM_UINT_FakeDataManager:VerifyGemChainIncrementAffectedTest()
  local Edge = self.GemChainTestContext.IncrementEdge
  local SourceGemIDs = Edge and (Edge.source_gem_ids or {
    Edge.src_gem_id
  }) or {}
  local ViewData = SourceGemIDs[1] and self:GetGemChainView(SourceGemIDs[1]) or nil
  local AffectedSet = {}
  for _, GemID in ipairs(ViewData and ViewData.AffectedGemIDs or {}) do
    AffectedSet[GemID] = true
  end
  self:GemChainTestAssert(true == self.GemChainTestContext.RequestSent and nil ~= Edge, "increment affected test has a valid edge and full snapshot")
  if not Edge then
    return
  end
  self:GemChainTestAssert(true ~= AffectedSet[Edge.target_gem_id], "AffectedGemIDs does not contain the target-only GemID")
  for _, SourceGemID in ipairs(SourceGemIDs) do
    self:GemChainTestAssert(true == AffectedSet[SourceGemID], "AffectedGemIDs contains source GemID %s", tostring(SourceGemID))
  end
end

function SM_UINT_FakeDataManager:SetupGemChainEarlyIncrementTest()
  local Fixture = self.GemChainTestFixture
  local FakeGemChain = self:GetGemChainTestFakeNetwork()
  local GemModule = self:GetGemChainTestGemModule()
  local Edge = Fixture.EvolveEdge or Fixture.MergeEdge
  self:PrepareGemChainFullResponse(0, {}, {})
  if FakeGemChain then
    FakeGemChain:SetHoldFullResponse(true)
  end
  self.GemChainTestContext.IncrementEdge = Edge
  self.GemChainTestContext.ChangedBindID = GemModule and GemModule:RegisterGemChainChangedEvent(self, self.OnGemChainTestChanged) or nil
  local BeforeRequestView = Edge and self:GetGemChainView(Edge.target_gem_id) or nil
  self.GemChainTestContext.VersionBeforeEarlyIncrement = BeforeRequestView and BeforeRequestView.DataVersion or nil
  self.GemChainTestContext.RequestSent = self:RequestGemChainFullSnapshot(true)
  self:NotifyGemChainTestIncrement(FakeGemChain, Edge)
end

function SM_UINT_FakeDataManager:ReleaseGemChainEarlyIncrementFullResponse()
  local FakeGemChain = self:GetGemChainTestFakeNetwork()
  local Edge = self.GemChainTestContext.IncrementEdge
  local SourceGemIDs = Edge and (Edge.source_gem_ids or {
    Edge.src_gem_id
  }) or {}
  self.GemChainTestContext.BeforeReleaseView = SourceGemIDs[1] and self:GetGemChainView(SourceGemIDs[1]) or nil
  self.GemChainTestContext.ResponseReleased = FakeGemChain and FakeGemChain:ReleaseFullResponse() or false
end

function SM_UINT_FakeDataManager:VerifyGemChainEarlyIncrementTest()
  local Context = self.GemChainTestContext
  local Edge = Context.IncrementEdge
  local SourceGemIDs = Edge and (Edge.source_gem_ids or {
    Edge.src_gem_id
  }) or {}
  local ViewData = SourceGemIDs[1] and self:GetGemChainView(SourceGemIDs[1]) or nil
  local AffectedSet = {}
  for _, GemID in ipairs(Context.LastChangedPayload and Context.LastChangedPayload.AffectedGemIDs or {}) do
    AffectedSet[GemID] = true
  end
  self:GemChainTestAssert(true == Context.RequestSent and true == Context.ResponseReleased, "early increment test holds and releases one full response")
  self:GemChainTestAssert(Context.BeforeReleaseView ~= nil and Context.BeforeReleaseView.LoadState == "Requesting" and Context.BeforeReleaseView.DataVersion == Context.VersionBeforeEarlyIncrement, "early increment remains pending before the full response")
  self:GemChainTestAssert(nil ~= ViewData and ViewData.LoadState == "Ready" and nil ~= self:FindGemChainEdge(ViewData, Edge and Edge.EdgeKey), "early increment is replayed after the full response")
  if Edge then
    self:GemChainTestAssert(true ~= AffectedSet[Edge.target_gem_id], "early increment change event excludes the target-only GemID")
    for _, SourceGemID in ipairs(SourceGemIDs) do
      self:GemChainTestAssert(true == AffectedSet[SourceGemID], "early increment change event contains source GemID %s", tostring(SourceGemID))
    end
  end
  local GemModule = self:GetGemChainTestGemModule()
  if GemModule and Context.ChangedBindID then
    GemModule:UnRegisterGemChainChangedEvent(Context.ChangedBindID)
  end
end

function SM_UINT_FakeDataManager:SetupGemChainDuplicateFullResponseTest()
  local Fixture = self.GemChainTestFixture
  self:PrepareGemChainFullResponse(0, Fixture.FullEvolveEdges, Fixture.FullMergeEdges)
  self.GemChainTestContext.RequestSent = self:RequestGemChainFullSnapshot(true)
end

function SM_UINT_FakeDataManager:RequestGemChainDuplicateFullResponse()
  local Fixture = self.GemChainTestFixture
  local BeforeView = self:GetGemChainView(Fixture.SourceGemID)
  self.GemChainTestContext.VersionBeforeDuplicate = BeforeView and BeforeView.DataVersion or nil
  self:PrepareGemChainFullResponse(0, Fixture.FullEvolveEdges, Fixture.FullMergeEdges)
  self.GemChainTestContext.RefreshRequestSent = self:RequestGemChainFullSnapshot(true)
end

function SM_UINT_FakeDataManager:VerifyGemChainDuplicateFullResponseTest()
  local Context = self.GemChainTestContext
  local ViewData = self:GetGemChainView(self.GemChainTestFixture.SourceGemID)
  self:GemChainTestAssert(Context.RequestSent == true and true == Context.RefreshRequestSent, "duplicate full response test sends initial and forced refresh requests")
  self:GemChainTestAssert(nil ~= ViewData and ViewData.LoadState == "Ready" and #ViewData.OrderedEdges == self.GemChainTestFixture.ExpectedEdgeCount, "duplicate requested full snapshot keeps the confirmed collection ready")
  self:GemChainTestAssert(nil ~= ViewData and ViewData.DataVersion == Context.VersionBeforeDuplicate, "duplicate requested full snapshot does not increment DataVersion")
  self:GemChainTestAssert(nil ~= ViewData and 0 == #ViewData.AffectedGemIDs, "duplicate requested full snapshot publishes no affected GemIDs")
end

function SM_UINT_FakeDataManager:SetupGemChainInvalidDualFieldIncrementTest()
  self:PrepareGemChainFullResponse(0, {}, {})
  self.GemChainTestContext.RequestSent = self:RequestGemChainFullSnapshot(true)
end

function SM_UINT_FakeDataManager:NotifyGemChainInvalidDualFieldIncrement()
  local Fixture = self.GemChainTestFixture
  local FakeGemChain = self:GetGemChainTestFakeNetwork()
  local EvolveEdge = Fixture.AnyEvolveEdge
  local MergeEdge = Fixture.AnyMergeEdge
  local BeforeView = self:GetGemChainView(Fixture.SourceGemID)
  self.GemChainTestContext.VersionBeforeInvalidIncrement = BeforeView and BeforeView.DataVersion or nil
  self.GemChainTestContext.InvalidEvolveEdge = EvolveEdge
  self.GemChainTestContext.InvalidMergeEdge = MergeEdge
  if FakeGemChain and EvolveEdge and MergeEdge then
    FakeGemChain:NotifyIncrement({
      src_gem_id = EvolveEdge.src_gem_id,
      target_gem_id = EvolveEdge.target_gem_id
    }, {
      source_gem_ids = self:CopyArray(MergeEdge.source_gem_ids),
      target_gem_id = MergeEdge.target_gem_id
    })
  end
end

function SM_UINT_FakeDataManager:VerifyGemChainInvalidDualFieldIncrementTest()
  local Context = self.GemChainTestContext
  local EvolveEdge = Context.InvalidEvolveEdge
  local MergeEdge = Context.InvalidMergeEdge
  local SourceView = self:GetGemChainView(self.GemChainTestFixture.SourceGemID)
  local EvolveView = EvolveEdge and self:GetGemChainView(EvolveEdge.src_gem_id) or nil
  local MergeView = MergeEdge and self:GetGemChainView(MergeEdge.source_gem_ids[1]) or nil
  self:GemChainTestAssert(Context.RequestSent == true and nil ~= EvolveEdge and nil ~= MergeEdge, "dual-field increment test has a ready empty snapshot and two valid edge types")
  self:GemChainTestAssert(nil ~= SourceView and SourceView.DataVersion == Context.VersionBeforeInvalidIncrement, "dual-field 22912 does not increment DataVersion")
  self:GemChainTestAssert(nil ~= EvolveView and nil == self:FindGemChainEdge(EvolveView, EvolveEdge and EvolveEdge.EdgeKey), "dual-field 22912 does not apply its evolve edge")
  self:GemChainTestAssert(nil ~= MergeView and nil == self:FindGemChainEdge(MergeView, MergeEdge and MergeEdge.EdgeKey), "dual-field 22912 does not apply its merge edge")
end

function SM_UINT_FakeDataManager:SetupGemChainRefreshFailureTest()
  local Fixture = self.GemChainTestFixture
  self:PrepareGemChainFullResponse(0, Fixture.FullEvolveEdges, Fixture.FullMergeEdges)
  self.GemChainTestContext.InitialRequestSent = self:RequestGemChainFullSnapshot(true)
end

function SM_UINT_FakeDataManager:RequestGemChainFailureRefresh()
  local Fixture = self.GemChainTestFixture
  local FakeGemChain = self:GetGemChainTestFakeNetwork()
  local BeforeView = self:GetGemChainView(Fixture.SourceGemID)
  self.GemChainTestContext.VersionBeforeFailure = BeforeView and BeforeView.DataVersion or nil
  if FakeGemChain then
    FakeGemChain:SetFullResponse(99001, {}, {})
  end
  self.GemChainTestContext.RefreshRequestSent = self:RequestGemChainFullSnapshot(true)
end

function SM_UINT_FakeDataManager:VerifyGemChainRefreshFailureTest()
  local Context = self.GemChainTestContext
  local Fixture = self.GemChainTestFixture
  local ViewData = self:GetGemChainView(Fixture.SourceGemID)
  local Edge = Fixture.EvolveEdge or Fixture.MergeEdge
  self:GemChainTestAssert(Context.InitialRequestSent == true and true == Context.RefreshRequestSent, "refresh failure test sends initial and forced refresh requests")
  self:GemChainTestAssert(nil ~= ViewData and ViewData.LoadState == "Failed" and ViewData.ErrorCode == 99001 and true == ViewData.bHasUsableSnapshot, "refresh failure keeps the previous usable snapshot")
  self:GemChainTestAssert(nil ~= ViewData and ViewData.DataVersion == Context.VersionBeforeFailure, "refresh failure does not increment DataVersion")
  self:GemChainTestAssert(nil ~= ViewData and nil ~= Edge and nil ~= self:FindGemChainEdge(ViewData, Edge.EdgeKey), "refresh failure retains previously unlocked edges")
end

function SM_UINT_FakeDataManager:SetupGemChainBriefDataTest()
  local Fixture = self.GemChainTestFixture
  self:PrepareGemChainFullResponse(0, Fixture.FullEvolveEdges, Fixture.FullMergeEdges)
  self.GemChainTestContext.RequestSent = self:RequestGemChainFullSnapshot(true)
end

function SM_UINT_FakeDataManager:VerifyGemChainBriefDataTest()
  local Fixture = self.GemChainTestFixture
  local ViewData = self:GetGemChainView(Fixture.SourceGemID)
  local GemModule = self:GetGemChainTestGemModule()
  self:GemChainTestAssert(nil ~= GemModule, "wanted poster gem module is available")
  if not GemModule then
    return
  end
  local BriefData = GemModule:GetGemChainBriefData(Fixture.SourceGemID)
  self:GemChainTestAssert(nil ~= BriefData and BriefData.CurrentGemID == Fixture.SourceGemID, "GetGemChainBriefData returns the queried GemID")
  self:GemChainTestAssert(nil ~= BriefData and nil ~= BriefData.MainEdge, "BriefData.MainEdge is available when OrderedEdges is not empty")
  if BriefData and BriefData.MainEdge and ViewData and ViewData.OrderedEdges[1] then
    self:GemChainTestAssert(BriefData.MainEdge.EdgeKey == ViewData.OrderedEdges[1].EdgeKey, "BriefData.MainEdge matches ViewData.OrderedEdges[1]")
    self:GemChainTestAssert(BriefData.AdditionalUnlockedCount == math.max(#ViewData.OrderedEdges - 1, 0), "BriefData.AdditionalUnlockedCount matches complete data")
  end
  self:GemChainTestAssert(nil ~= BriefData and BriefData.LoadState == "Ready", "BriefData.LoadState is Ready after full response")
end

function SM_UINT_FakeDataManager:SetupGemChainHasSourceTest()
  self:PrepareGemChainFullResponse(0, {}, {})
  self.GemChainTestContext.RequestSent = self:RequestGemChainFullSnapshot(true)
end

function SM_UINT_FakeDataManager:VerifyGemChainHasSourceTest()
  local Fixture = self.GemChainTestFixture
  local GemModule = self:GetGemChainTestGemModule()
  self:GemChainTestAssert(nil ~= GemModule, "wanted poster gem module is available")
  if not GemModule then
    return
  end
  self:GemChainTestAssert(GemModule:HasGemChainSource(Fixture.SourceGemID) == true, "HasGemChainSource returns true for a configured source")
  self:GemChainTestAssert(GemModule:HasGemChainSource(Fixture.UnknownGemID) == false, "HasGemChainSource returns false for an unknown GemID")
end

function SM_UINT_FakeDataManager:SetupGemChainCompendiumMappingTest()
end

function SM_UINT_FakeDataManager:GetGemChainTestCompendiumMapping()
  local Fixture = self.GemChainTestFixture
  return Fixture.SourceGemID, Fixture.GemIDToCompendiumID[Fixture.SourceGemID]
end

function SM_UINT_FakeDataManager:VerifyGemChainCompendiumByGemTest()
  local GemModule = self:GetGemChainTestGemModule()
  local CompendiumModule = self:GetOtherSubModule("Compendium")
  local GemID, CompendiumID = self:GetGemChainTestCompendiumMapping()
  self:GemChainTestAssert(nil ~= GemModule, "wanted poster gem module is available")
  self:GemChainTestAssert(nil ~= CompendiumModule, "compendium module is available")
  self:GemChainTestAssert(nil ~= GemID and nil ~= CompendiumID, "fixture contains a valid ContentParam[1] mapping")
  if GemModule and CompendiumModule and CompendiumModule.SubModuleConfig and GemID and CompendiumID then
    self:GemChainTestAssert(GemModule:GetCompendiumIDByGemID(GemID) == CompendiumID, "GetCompendiumIDByGemID returns the indexed CompendiumID")
    self:GemChainTestAssert(nil == GemModule:GetCompendiumIDByGemID(self.GemChainTestFixture.UnknownGemID), "unknown GemID does not fall back to a full table scan")
    local EntryViewData = CompendiumModule and CompendiumModule:GetWantedCompendiumEntryViewData(CompendiumID) or nil
    local WantedGemContentType = _SP.DataManager.DataEnumTypeConfig.CompendiumType.WantedGem
    self:GemChainTestAssert(nil ~= EntryViewData and EntryViewData.CompendiumType == _SP.DataManager.DataEnumTypeConfig.CompendiumType.WantedGem and EntryViewData.ContentType == WantedGemContentType and EntryViewData.ContentID == GemID, "WantedGem entry ViewData keeps page type and content type separate")
    self:GemChainTestAssert(nil ~= EntryViewData and CompendiumModule:GetCompendiumIDByContentID(EntryViewData.CompendiumType, EntryViewData.ContentType, EntryViewData.ContentID) == CompendiumID, "ContentType and ContentID composite lookup returns the CompendiumID")
    self:GemChainTestAssert(nil ~= EntryViewData and nil == EntryViewData.Name and nil == EntryViewData.Icon and nil == EntryViewData.SortKeys and nil == EntryViewData.DetailPayload, "WantedGem entry ViewData does not duplicate static display config")
  end
end

function SM_UINT_FakeDataManager:VerifyGemChainGemByCompendiumTest()
  local GemModule = self:GetGemChainTestGemModule()
  local GemID, CompendiumID = self:GetGemChainTestCompendiumMapping()
  self:GemChainTestAssert(nil ~= GemModule, "wanted poster gem module is available")
  self:GemChainTestAssert(nil ~= GemID and nil ~= CompendiumID, "fixture contains a valid ContentParam[1] mapping")
  if GemModule and GemID and CompendiumID then
    self:GemChainTestAssert(GemModule:GetGemIDByCompendiumID(CompendiumID) == GemID, "GetGemIDByCompendiumID returns the indexed GemID")
    self:GemChainTestAssert(nil == GemModule:GetGemIDByCompendiumID(self.GemChainTestFixture.UnknownGemID), "unknown CompendiumID does not return a GemID")
  end
end

function SM_UINT_FakeDataManager:VerifyGemIsNewCompendiumTest()
  local GemModule = self:GetGemChainTestGemModule()
  local CompendiumModule = self:GetOtherSubModule("Compendium")
  local FakeNetWorkModule = self:GetOtherSubModule("FakeNetWork")
  local FakeCompendium = FakeNetWorkModule and FakeNetWorkModule:GetSubModuleSystem("Compendium") or nil
  local GemID, CompendiumID = self:GetGemChainTestCompendiumMapping()
  self:GemChainTestAssert(nil ~= GemModule, "wanted poster gem module is available")
  self:GemChainTestAssert(nil ~= GemID and nil ~= CompendiumID, "fixture contains a valid ContentParam[1] mapping")
  self:GemChainTestAssert(nil ~= CompendiumModule and CompendiumModule:IsCompendiumDataReady(), "compendium snapshot is ready")
  self:GemChainTestAssert(nil ~= FakeCompendium, "fake compendium network is available")
  if not (GemModule and GemID and CompendiumID and CompendiumModule and CompendiumModule:IsCompendiumDataReady()) or not FakeCompendium then
    return
  end
  FakeCompendium:SetCompendiumState(CompendiumID, _SP.MsgEnum.EnmCompendiumUnlockState.ENM_CUS_LOCKED)
  local bIsNewWhenLocked, bLockedStateAvailable = GemModule:IsGemNewForCompendium(GemID)
  self:GemChainTestAssert(true == bLockedStateAvailable and true == bIsNewWhenLocked, "IsGemNewForCompendium returns true when the mapped compendium is locked")
  FakeCompendium:SetCompendiumState(CompendiumID, _SP.MsgEnum.EnmCompendiumUnlockState.ENM_CUS_UNLOCKED)
  local bIsNewWhenUnlocked, bUnlockedStateAvailable = GemModule:IsGemNewForCompendium(GemID)
  self:GemChainTestAssert(true == bUnlockedStateAvailable and false == bIsNewWhenUnlocked, "IsGemNewForCompendium returns false when the mapped compendium is unlocked")
  local GemSystem = GemModule.SubSystems and GemModule.SubSystems.GemSystem or nil
  self:GemChainTestAssert(nil ~= GemSystem, "wanted poster gem data system is available for new_gem_ids normalization")
  if not GemSystem then
    return
  end
  local SecondResultGemID = self.GemChainTestFixture.UnknownGemID
  local NonResultGemID = SecondResultGemID + 1
  local MixedNewGemIDSet = GemSystem:BuildNewGemIDSet({
    {gem_id = GemID},
    {gem_id = SecondResultGemID}
  }, {
    SecondResultGemID,
    SecondResultGemID,
    NonResultGemID,
    0
  })
  self:GemChainTestAssert(true ~= MixedNewGemIDSet[GemID] and true == MixedNewGemIDSet[SecondResultGemID] and true ~= MixedNewGemIDSet[NonResultGemID], "new_gem_ids keeps per-Gem mixed state and ignores duplicate or non-result IDs")
  local EmptyNewGemIDSet = GemSystem:BuildNewGemIDSet({
    {gem_id = GemID},
    {gem_id = SecondResultGemID}
  }, {})
  self:GemChainTestAssert(nil == next(EmptyNewGemIDSet), "empty new_gem_ids marks no result Gem as newly added to the compendium")
  local OldGemData = GemSystem._gem_data_map[GemID]
  GemSystem:Broadcast_GemDataOrSlot({
    {gem_id = GemID, level = 1}
  }, {
    [GemID] = true
  })
  local DirectRewardGemData = GemSystem:GetGemData(GemID)
  self:GemChainTestAssert(nil ~= DirectRewardGemData and true == DirectRewardGemData.is_new_compendium, "22903 normalized GemData uses new_gem_ids instead of the permanent compendium state")
  GemSystem:OnCompendiumEntriesChanged()
  DirectRewardGemData = GemSystem:GetGemData(GemID)
  self:GemChainTestAssert(nil ~= DirectRewardGemData and true == DirectRewardGemData.is_new_compendium, "permanent compendium updates do not overwrite the 22903 one-time result")
  GemSystem._gem_data_map[GemID] = OldGemData
end

function SM_UINT_FakeDataManager:RunGemChainViewDataTest(SourceGemID)
  self:StartGemChainTests("ViewData", SourceGemID)
end

function SM_UINT_FakeDataManager:RunGemChainBriefDataTest(SourceGemID)
  self:StartGemChainTests("BriefData", SourceGemID)
end

function SM_UINT_FakeDataManager:RunGemChainHasSourceTest(SourceGemID)
  self:StartGemChainTests("HasSource", SourceGemID)
end

function SM_UINT_FakeDataManager:RunGemChainCompendiumByGemTest(SourceGemID)
  self:StartGemChainTests("CompendiumByGem", SourceGemID)
end

function SM_UINT_FakeDataManager:RunGemChainGemByCompendiumTest(SourceGemID)
  self:StartGemChainTests("GemByCompendium", SourceGemID)
end

function SM_UINT_FakeDataManager:RunGemIsNewCompendiumTest(SourceGemID)
  self:StartGemChainTests("IsNewCompendium", SourceGemID)
end

function SM_UINT_FakeDataManager:RunGemChainIncrementAffectedTest(SourceGemID)
  self:StartGemChainTests("IncrementAffected", SourceGemID)
end

function SM_UINT_FakeDataManager:RunGemChainLifecycleTest(SourceGemID)
  self:StartGemChainTests("Lifecycle", SourceGemID)
end

function SM_UINT_FakeDataManager:PrintGemChainTestReport()
  local Passed = 0
  local Failed = 0
  local Total = 0
  for CaseName, Result in pairs(self.GemChainTestResults or {}) do
    Total = Total + 1
    if Result.Status == "Pass" then
      Passed = Passed + 1
    else
      Failed = Failed + 1
      for _, Failure in ipairs(Result.Failures or {}) do
        self:LogGemChainTest("failure detail [%s]: %s", CaseName, Failure)
      end
    end
    self:LogGemChainTest("case [%s] status=%s asserts=%d failures=%d", CaseName, tostring(Result.Status), Result.AssertCount or 0, Result.FailCount or 0)
  end
  self:LogGemChainTest("==== report group=%s total=%d passed=%d failed=%d ====", self.GemChainTestRunner and self.GemChainTestRunner.GroupName or "LastRun", Total, Passed, Failed)
end

function SM_UINT_FakeDataManager:GetCompendiumTestModule()
  return self:GetOtherSubModule("Compendium")
end

function SM_UINT_FakeDataManager:GetCompendiumTestFakeNetwork()
  local FakeNetWorkModule = self:GetOtherSubModule("FakeNetWork")
  if not FakeNetWorkModule then
    return nil
  end
  return FakeNetWorkModule:GetSubModuleSystem("Compendium")
end

function SM_UINT_FakeDataManager:GetCompendiumTestAwardClaimState(CompendiumModule, AwardID)
  if not CompendiumModule then
    return false, false
  end
  return CompendiumModule:IsCompendiumAwardClaimed(AwardID)
end

function SM_UINT_FakeDataManager:NormalizeCompendiumTestID(Value)
  local NumberValue = tonumber(Value)
  local IntegerValue = NumberValue and math.tointeger(NumberValue) or nil
  return IntegerValue and IntegerValue > 0 and IntegerValue or nil
end

function SM_UINT_FakeDataManager:BuildCompendiumTestFixture()
  local CompendiumTypeTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_CompendiumTypeTable)
  local CompendiumContentTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_CompendiumContentTable)
  local CompendiumAwardTable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_CompendiumAwardTable)
  if type(CompendiumTypeTable) ~= "table" or type(CompendiumContentTable) ~= "table" or type(CompendiumAwardTable) ~= "table" then
    return nil, "compendium type, content or award config is not ready"
  end
  local TypeConfigMap = {}
  local CompendiumTypeIdList = {}
  for _, TypeConfig in pairs(CompendiumTypeTable) do
    local CompendiumTypeId = self:NormalizeCompendiumTestID(TypeConfig and TypeConfig.ID)
    local CompendiumType = self:NormalizeCompendiumTestID(TypeConfig and TypeConfig.CompendiumType)
    if CompendiumTypeId and CompendiumType then
      TypeConfigMap[CompendiumTypeId] = {
        CompendiumTypeId = CompendiumTypeId,
        CompendiumType = CompendiumType,
        Order = tonumber(TypeConfig.Order) or 0
      }
      CompendiumTypeIdList[#CompendiumTypeIdList + 1] = CompendiumTypeId
    end
  end
  table.sort(CompendiumTypeIdList)
  local AllCompendiumIDs = {}
  local CompendiumIDToGroupID = {}
  local GroupToCompendiumIDs = {}
  local MaxCompendiumID = 0
  for _, ContentConfig in pairs(CompendiumContentTable) do
    local CompendiumID = self:NormalizeCompendiumTestID(ContentConfig and ContentConfig.ID)
    local CompendiumTypeId = self:NormalizeCompendiumTestID(ContentConfig and ContentConfig.CompendiumTypeId)
    if CompendiumID and CompendiumTypeId and TypeConfigMap[CompendiumTypeId] then
      AllCompendiumIDs[#AllCompendiumIDs + 1] = CompendiumID
      CompendiumIDToGroupID[CompendiumID] = CompendiumTypeId
      local GroupCompendiumIDs = GroupToCompendiumIDs[CompendiumTypeId]
      if not GroupCompendiumIDs then
        GroupCompendiumIDs = {}
        GroupToCompendiumIDs[CompendiumTypeId] = GroupCompendiumIDs
      end
      GroupCompendiumIDs[#GroupCompendiumIDs + 1] = CompendiumID
      MaxCompendiumID = math.max(MaxCompendiumID, CompendiumID)
    end
  end
  table.sort(AllCompendiumIDs)
  for _, GroupCompendiumIDs in pairs(GroupToCompendiumIDs) do
    table.sort(GroupCompendiumIDs)
  end
  if 0 == #AllCompendiumIDs then
    return nil, "P_CompendiumContentTable has no valid entries"
  end
  local AwardGroupTierMap = {}
  local MaxAwardID = 0
  for _, AwardConfig in pairs(CompendiumAwardTable) do
    local AwardID = self:NormalizeCompendiumTestID(AwardConfig and AwardConfig.ID)
    local CompendiumTypeId = self:NormalizeCompendiumTestID(AwardConfig and AwardConfig.CompendiumID)
    local Target = self:NormalizeCompendiumTestID(AwardConfig and AwardConfig.Target)
    if AwardID and CompendiumTypeId and Target and TypeConfigMap[CompendiumTypeId] then
      local TierList = AwardGroupTierMap[CompendiumTypeId]
      if not TierList then
        TierList = {}
        AwardGroupTierMap[CompendiumTypeId] = TierList
      end
      TierList[#TierList + 1] = {
        AwardID = AwardID,
        CompendiumTypeId = CompendiumTypeId,
        Target = Target
      }
      MaxAwardID = math.max(MaxAwardID, AwardID)
    end
  end
  for _, TierList in pairs(AwardGroupTierMap) do
    table.sort(TierList, function(Left, Right)
      if Left.Target ~= Right.Target then
        return Left.Target < Right.Target
      end
      return Left.AwardID < Right.AwardID
    end)
  end
  local AwardGroupID
  for _, CompendiumTypeId in ipairs(CompendiumTypeIdList) do
    local TierList = AwardGroupTierMap[CompendiumTypeId]
    local GroupCompendiumIDs = GroupToCompendiumIDs[CompendiumTypeId]
    if TierList and #TierList > 0 and GroupCompendiumIDs and TierList[1].Target <= #GroupCompendiumIDs then
      AwardGroupID = CompendiumTypeId
      break
    end
  end
  if not AwardGroupID then
    return nil, "no award group has enough configured entries to reach its first target"
  end
  local NoAwardGroupID
  for _, CompendiumTypeId in ipairs(CompendiumTypeIdList) do
    if not AwardGroupTierMap[CompendiumTypeId] then
      NoAwardGroupID = CompendiumTypeId
      break
    end
  end
  local CrossGroupCompendiumID
  for _, CompendiumID in ipairs(AllCompendiumIDs) do
    if CompendiumIDToGroupID[CompendiumID] ~= AwardGroupID then
      CrossGroupCompendiumID = CompendiumID
      break
    end
  end
  return {
    TypeConfigMap = TypeConfigMap,
    CompendiumTypeIdList = CompendiumTypeIdList,
    AllCompendiumIDs = AllCompendiumIDs,
    CompendiumIDToGroupID = CompendiumIDToGroupID,
    GroupToCompendiumIDs = GroupToCompendiumIDs,
    AwardGroupTierMap = AwardGroupTierMap,
    AwardGroupID = AwardGroupID,
    NoAwardGroupID = NoAwardGroupID,
    PrimaryCompendiumID = GroupToCompendiumIDs[AwardGroupID][1],
    CrossGroupCompendiumID = CrossGroupCompendiumID,
    UnknownCompendiumID = MaxCompendiumID + 1000000,
    UnknownAwardID = MaxAwardID + 1000000
  }
end

function SM_UINT_FakeDataManager:BuildCompendiumTestFullList(CollectedGroupID, CollectedCount)
  local Fixture = self.CompendiumTestFixture
  local CollectedIDSet = {}
  local GroupCompendiumIDs = Fixture and Fixture.GroupToCompendiumIDs[CollectedGroupID] or nil
  for Index = 1, math.min(tonumber(CollectedCount) or 0, #(GroupCompendiumIDs or {})) do
    CollectedIDSet[GroupCompendiumIDs[Index]] = true
  end
  local Result = {}
  for _, CompendiumID in ipairs(Fixture and Fixture.AllCompendiumIDs or {}) do
    Result[#Result + 1] = {
      compendium_id = CompendiumID,
      unlock_state = CollectedIDSet[CompendiumID] and _SP.MsgEnum.EnmCompendiumUnlockState.ENM_CUS_UNLOCKED or _SP.MsgEnum.EnmCompendiumUnlockState.ENM_CUS_LOCKED
    }
  end
  return Result
end

function SM_UINT_FakeDataManager:GetCompendiumTestClaimableAwardIDs(CollectedCount)
  local Fixture = self.CompendiumTestFixture
  local Result = {}
  for _, Tier in ipairs(Fixture and Fixture.AwardGroupTierMap[Fixture.AwardGroupID] or {}) do
    if CollectedCount >= Tier.Target then
      Result[#Result + 1] = Tier.AwardID
    end
  end
  return Result
end

function SM_UINT_FakeDataManager:LogCompendiumTest(Message, ...)
  if select("#", ...) > 0 then
    _SP.Logger.Log("[CompendiumUnitTest] " .. string.format(Message, ...))
  else
    _SP.Logger.Log("[CompendiumUnitTest] " .. tostring(Message))
  end
end

function SM_UINT_FakeDataManager:CompendiumTestAssert(bCondition, Message, ...)
  local Runner = self.CompendiumTestRunner
  local Result = Runner and self.CompendiumTestResults[Runner.CurrentCase] or nil
  if not Result then
    return false
  end
  local bPassed = true == bCondition
  local FormattedMessage = select("#", ...) > 0 and string.format(Message, ...) or tostring(Message)
  Result.AssertCount = Result.AssertCount + 1
  if bPassed then
    self:LogCompendiumTest("[PASS] %s: %s", tostring(Runner.CurrentCase), FormattedMessage)
  else
    Result.FailCount = Result.FailCount + 1
    Result.Status = "Fail"
    Result.Failures[#Result.Failures + 1] = FormattedMessage
    self:LogCompendiumTest("[FAIL] %s: %s", tostring(Runner.CurrentCase), FormattedMessage)
  end
  return bPassed
end

function SM_UINT_FakeDataManager:CompendiumTestSkip(Message, ...)
  local Runner = self.CompendiumTestRunner
  local Result = Runner and self.CompendiumTestResults[Runner.CurrentCase] or nil
  if not Result then
    return
  end
  local FormattedMessage = select("#", ...) > 0 and string.format(Message, ...) or tostring(Message)
  Result.SkipCount = Result.SkipCount + 1
  Result.Skips[#Result.Skips + 1] = FormattedMessage
  self:LogCompendiumTest("[SKIP] %s: %s", tostring(Runner.CurrentCase), FormattedMessage)
end

function SM_UINT_FakeDataManager:StartCompendiumTests(GroupName)
  if self.CompendiumTestRunner and self.CompendiumTestRunner.Active then
    self:LogCompendiumTest("test group is already running")
    return
  end
  if self.GemChainTestRunner and self.GemChainTestRunner.Active then
    self:LogCompendiumTest("gem chain test group is running")
    return
  end
  local CaseNames = self.CompendiumTestGroups[GroupName]
  if not CaseNames then
    self:LogCompendiumTest("unknown test group=%s", tostring(GroupName))
    return
  end
  local Fixture, ErrorMessage = self:BuildCompendiumTestFixture()
  if not Fixture then
    self.CompendiumTestResults = {}
    self:LogCompendiumTest("fixture unavailable: %s", tostring(ErrorMessage))
    return
  end
  self.CompendiumTestFixture = Fixture
  self.CompendiumTestResults = {}
  self.CompendiumTestContext = {}
  self.CompendiumTestRunner = {
    Active = true,
    GroupName = GroupName,
    CaseNames = self:CopyArray(CaseNames),
    CaseIndex = 0,
    CurrentCase = nil,
    StepIndex = 0,
    WaitFrames = 0
  }
  self:StartNextCompendiumTestCase()
end

function SM_UINT_FakeDataManager:StartNextCompendiumTestCase()
  local Runner = self.CompendiumTestRunner
  if not Runner or not Runner.Active then
    return
  end
  Runner.CaseIndex = Runner.CaseIndex + 1
  local CaseName = Runner.CaseNames[Runner.CaseIndex]
  if not CaseName then
    Runner.Active = false
    self:PrintCompendiumTestReport()
    return
  end
  Runner.CurrentCase = CaseName
  Runner.StepIndex = 0
  Runner.WaitFrames = 0
  self.CompendiumTestContext = {}
  self.CompendiumTestResults[CaseName] = {
    Status = "Pass",
    AssertCount = 0,
    FailCount = 0,
    SkipCount = 0,
    Failures = {},
    Skips = {}
  }
  self:LogCompendiumTest("---- start %s (%d/%d) ----", CaseName, Runner.CaseIndex, #Runner.CaseNames)
  self:ExecuteCompendiumTestStep()
end

function SM_UINT_FakeDataManager:ExecuteCompendiumTestStep()
  local Runner = self.CompendiumTestRunner
  if not Runner or not Runner.Active then
    return
  end
  local TestCase = self.CompendiumTestCases[Runner.CurrentCase]
  Runner.StepIndex = Runner.StepIndex + 1
  local Step = TestCase and TestCase[Runner.StepIndex] or nil
  if not Step then
    self:FinishCompendiumTestCase()
    return
  end
  local Method = self[Step.Method]
  if type(Method) ~= "function" then
    self:CompendiumTestAssert(false, "missing test method %s", tostring(Step.Method))
    self:FinishCompendiumTestCase()
    return
  end
  Method(self)
  Runner.WaitFrames = tonumber(Step.WaitFrames) or 0
  if Runner.WaitFrames <= 0 then
    self:ExecuteCompendiumTestStep()
  end
end

function SM_UINT_FakeDataManager:TickCompendiumTests()
  local Runner = self.CompendiumTestRunner
  if not (Runner and Runner.Active) or Runner.WaitFrames <= 0 then
    return
  end
  Runner.WaitFrames = Runner.WaitFrames - 1
  if Runner.WaitFrames <= 0 then
    self:ExecuteCompendiumTestStep()
  end
end

function SM_UINT_FakeDataManager:FinishCompendiumTestCase()
  local Context = self.CompendiumTestContext or {}
  local CompendiumModule = self:GetCompendiumTestModule()
  if Context.EntryChangedBindID and CompendiumModule then
    CompendiumModule:UnRegisterCompendiumEntryDetailedChangedEvent(Context.EntryChangedBindID)
    Context.EntryChangedBindID = nil
  end
  local Runner = self.CompendiumTestRunner
  local Result = Runner and self.CompendiumTestResults[Runner.CurrentCase] or nil
  if Runner and Result then
    self:LogCompendiumTest("---- finish %s: %s, skipped=%d ----", tostring(Runner.CurrentCase), tostring(Result.Status), Result.SkipCount or 0)
  end
  self:StartNextCompendiumTestCase()
end

function SM_UINT_FakeDataManager:StopCompendiumTests()
  local Context = self.CompendiumTestContext or {}
  local CompendiumModule = self:GetCompendiumTestModule()
  if Context.EntryChangedBindID and CompendiumModule then
    CompendiumModule:UnRegisterCompendiumEntryDetailedChangedEvent(Context.EntryChangedBindID)
  end
  if self.CompendiumTestRunner then
    self.CompendiumTestRunner.Active = false
  end
  self.CompendiumTestRunner = nil
  self.CompendiumTestContext = nil
end

function SM_UINT_FakeDataManager:OnCompendiumTestEntryChanged(EntryChanges)
  self.CompendiumTestContext.EntryChanges = _SP.DeepCopyTable(EntryChanges or {}, {})
end

function SM_UINT_FakeDataManager:RequestCompendiumTestFullSnapshot(CollectedCount, AwardClaimedIDs)
  local CompendiumModule = self:GetCompendiumTestModule()
  local FakeCompendium = self:GetCompendiumTestFakeNetwork()
  if not CompendiumModule or not FakeCompendium then
    return false
  end
  FakeCompendium:SetFullResponse(0, self:BuildCompendiumTestFullList(self.CompendiumTestFixture.AwardGroupID, CollectedCount), AwardClaimedIDs or {})
  return CompendiumModule:RequestCompendiumDataIfNeed(true)
end

function SM_UINT_FakeDataManager:SetupCompendiumFullSnapshotTest()
  local Fixture = self.CompendiumTestFixture
  local FakeCompendium = self:GetCompendiumTestFakeNetwork()
  self:CompendiumTestAssert(nil ~= FakeCompendium, "fake compendium system is available")
  if not FakeCompendium then
    return
  end
  FakeCompendium:Reset()
  local FirstTier = Fixture.AwardGroupTierMap[Fixture.AwardGroupID][1]
  self.CompendiumTestContext.FirstAwardID = FirstTier.AwardID
  self.CompendiumTestContext.RequestSent = self:RequestCompendiumTestFullSnapshot(FirstTier.Target, {
    FirstTier.AwardID
  })
end

function SM_UINT_FakeDataManager:VerifyCompendiumFullSnapshotTest()
  local CompendiumModule = self:GetCompendiumTestModule()
  self:CompendiumTestAssert(nil ~= CompendiumModule, "compendium module is available")
  if not CompendiumModule then
    return
  end
  local EntrySnapshot = CompendiumModule:GetCompendiumLoadSnapshot()
  local AwardSnapshot = CompendiumModule:GetCompendiumAwardLoadSnapshot()
  self:CompendiumTestAssert(self.CompendiumTestContext.RequestSent == true, "10930 full request is sent")
  self:CompendiumTestAssert(EntrySnapshot.LoadState == "Ready" and true == EntrySnapshot.bHasUsableSnapshot, "compendium entry snapshot is ready")
  self:CompendiumTestAssert(AwardSnapshot.LoadState == "Ready" and true == AwardSnapshot.bHasUsableSnapshot, "compendium award snapshot is independently ready")
  local bAwardStateAvailable, bAwardClaimed = self:GetCompendiumTestAwardClaimState(CompendiumModule, self.CompendiumTestContext.FirstAwardID)
  self:CompendiumTestAssert(bAwardStateAvailable and bAwardClaimed, "10931 award_claimed restores the claimed AwardID")
end

function SM_UINT_FakeDataManager:SetupCompendiumDuplicateFullSnapshotTest()
  local FirstTier = self.CompendiumTestFixture.AwardGroupTierMap[self.CompendiumTestFixture.AwardGroupID][1]
  local FakeCompendium = self:GetCompendiumTestFakeNetwork()
  if FakeCompendium then
    FakeCompendium:Reset()
  end
  self.CompendiumTestContext.FirstAwardID = FirstTier.AwardID
  self.CompendiumTestContext.InitialRequestSent = self:RequestCompendiumTestFullSnapshot(FirstTier.Target, {
    FirstTier.AwardID
  })
end

function SM_UINT_FakeDataManager:RequestCompendiumDuplicateFullSnapshot()
  local CompendiumModule = self:GetCompendiumTestModule()
  if not CompendiumModule then
    return
  end
  self.CompendiumTestContext.EntryVersionBefore = CompendiumModule:GetCompendiumLoadSnapshot().DataVersion
  self.CompendiumTestContext.AwardVersionBefore = CompendiumModule:GetCompendiumAwardLoadSnapshot().DataVersion
  local FirstTier = self.CompendiumTestFixture.AwardGroupTierMap[self.CompendiumTestFixture.AwardGroupID][1]
  self.CompendiumTestContext.DuplicateRequestSent = self:RequestCompendiumTestFullSnapshot(FirstTier.Target, {
    FirstTier.AwardID
  })
end

function SM_UINT_FakeDataManager:VerifyCompendiumDuplicateFullSnapshotTest()
  local CompendiumModule = self:GetCompendiumTestModule()
  local EntrySnapshot = CompendiumModule and CompendiumModule:GetCompendiumLoadSnapshot() or nil
  local AwardSnapshot = CompendiumModule and CompendiumModule:GetCompendiumAwardLoadSnapshot() or nil
  self:CompendiumTestAssert(self.CompendiumTestContext.InitialRequestSent == true and true == self.CompendiumTestContext.DuplicateRequestSent, "two identical 10931 requests are sent serially")
  self:CompendiumTestAssert(nil ~= EntrySnapshot and EntrySnapshot.LoadState == "Ready" and EntrySnapshot.DataVersion == self.CompendiumTestContext.EntryVersionBefore, "identical compendium_list does not increment entry DataVersion")
  self:CompendiumTestAssert(nil ~= AwardSnapshot and AwardSnapshot.LoadState == "Ready" and AwardSnapshot.DataVersion == self.CompendiumTestContext.AwardVersionBefore, "identical award_claimed does not increment award DataVersion")
end

function SM_UINT_FakeDataManager:SetupCompendiumEarlyIncrementTest()
  local Fixture = self.CompendiumTestFixture
  local FakeCompendium = self:GetCompendiumTestFakeNetwork()
  local CompendiumModule = self:GetCompendiumTestModule()
  self:CompendiumTestAssert(nil ~= FakeCompendium and nil ~= CompendiumModule, "compendium module and fake network are available")
  if not FakeCompendium or not CompendiumModule then
    return
  end
  FakeCompendium:Reset()
  FakeCompendium:SetFullResponse(0, self:BuildCompendiumTestFullList(nil, 0), {})
  FakeCompendium:SetHoldFullResponse(true)
  self.CompendiumTestContext.RequestSent = CompendiumModule:RequestCompendiumDataIfNeed(true)
  FakeCompendium:NotifyCompendiumUpdates({
    {
      compendium_id = Fixture.PrimaryCompendiumID,
      unlock_state = _SP.MsgEnum.EnmCompendiumUnlockState.ENM_CUS_COLLECTING
    }
  })
  FakeCompendium:NotifyCompendiumUpdates({
    {
      compendium_id = Fixture.PrimaryCompendiumID,
      unlock_state = _SP.MsgEnum.EnmCompendiumUnlockState.ENM_CUS_UNLOCKED
    }
  })
end

function SM_UINT_FakeDataManager:ReleaseCompendiumEarlyIncrementFullResponse()
  local FakeCompendium = self:GetCompendiumTestFakeNetwork()
  self.CompendiumTestContext.ResponseReleased = FakeCompendium and FakeCompendium:ReleaseFullResponse() or false
end

function SM_UINT_FakeDataManager:VerifyCompendiumEarlyIncrementTest()
  local CompendiumModule = self:GetCompendiumTestModule()
  local Fixture = self.CompendiumTestFixture
  self:CompendiumTestAssert(self.CompendiumTestContext.RequestSent == true and true == self.CompendiumTestContext.ResponseReleased, "10932 increments arrive before the held 10931 response")
  self:CompendiumTestAssert(nil ~= CompendiumModule and CompendiumModule:GetCompendiumStateById(Fixture.PrimaryCompendiumID) == _SP.MsgEnum.EnmCompendiumUnlockState.ENM_CUS_UNLOCKED, "the last valid early state overrides the older full snapshot")
end

function SM_UINT_FakeDataManager:SetupCompendiumIncrementEventTest()
  local FakeCompendium = self:GetCompendiumTestFakeNetwork()
  if FakeCompendium then
    FakeCompendium:Reset()
  end
  self.CompendiumTestContext.RequestSent = self:RequestCompendiumTestFullSnapshot(0, {})
end

function SM_UINT_FakeDataManager:NotifyCompendiumIncrementEvent()
  local CompendiumModule = self:GetCompendiumTestModule()
  local FakeCompendium = self:GetCompendiumTestFakeNetwork()
  if not CompendiumModule or not FakeCompendium then
    return
  end
  self.CompendiumTestContext.VersionBefore = CompendiumModule:GetCompendiumLoadSnapshot().DataVersion
  self.CompendiumTestContext.EntryChangedBindID = CompendiumModule:RegisterCompendiumEntryDetailedChangedEvent(self, self.OnCompendiumTestEntryChanged)
  FakeCompendium:NotifyCompendiumUpdates({
    {
      compendium_id = self.CompendiumTestFixture.PrimaryCompendiumID,
      unlock_state = _SP.MsgEnum.EnmCompendiumUnlockState.ENM_CUS_UNLOCKED
    }
  })
end

function SM_UINT_FakeDataManager:VerifyCompendiumIncrementEventTest()
  local EntryChange = self.CompendiumTestContext.EntryChanges and self.CompendiumTestContext.EntryChanges[1] or nil
  self:CompendiumTestAssert(nil ~= EntryChange, "10932 publishes one detailed entry change")
  self:CompendiumTestAssert(nil ~= EntryChange and EntryChange.CompendiumID == self.CompendiumTestFixture.PrimaryCompendiumID and EntryChange.OldState == _SP.MsgEnum.EnmCompendiumUnlockState.ENM_CUS_LOCKED and EntryChange.NewState == _SP.MsgEnum.EnmCompendiumUnlockState.ENM_CUS_UNLOCKED, "entry change contains the expected ID, old state and new state")
  self:CompendiumTestAssert(nil ~= EntryChange and EntryChange.DataVersion == self.CompendiumTestContext.VersionBefore + 1, "actual increment increases DataVersion exactly once")
end

function SM_UINT_FakeDataManager:SetupCompendiumAwardViewDataTest()
  local FakeCompendium = self:GetCompendiumTestFakeNetwork()
  if FakeCompendium then
    FakeCompendium:Reset()
  end
  local GroupCount = #self.CompendiumTestFixture.GroupToCompendiumIDs[self.CompendiumTestFixture.AwardGroupID]
  self.CompendiumTestContext.RequestSent = self:RequestCompendiumTestFullSnapshot(GroupCount, {})
end

function SM_UINT_FakeDataManager:VerifyCompendiumAwardViewDataTest()
  local CompendiumModule = self:GetCompendiumTestModule()
  local Fixture = self.CompendiumTestFixture
  if not self:CompendiumTestAssert(nil ~= CompendiumModule, "compendium module is available") then
    return
  end
  local GroupViewData = CompendiumModule:GetCompendiumAwardGroupViewData(Fixture.AwardGroupID)
  self:CompendiumTestAssert(nil ~= GroupViewData and GroupViewData.bHasAwardConfig == true, "configured award group returns award tiers")
  self:CompendiumTestAssert(nil ~= GroupViewData and true == GroupViewData.bProgressAvailable and nil ~= GroupViewData.ClaimableCount and GroupViewData.ClaimableCount > 0, "ready entry and award snapshots produce claimable tiers")
  local bContainsClaimable = false
  local bContainsUnreached = false
  for _, TierViewData in ipairs(GroupViewData and GroupViewData.AwardTierList or {}) do
    bContainsClaimable = bContainsClaimable or TierViewData.AwardState == "Claimable"
    bContainsUnreached = bContainsUnreached or TierViewData.AwardState == "Unreached"
  end
  self:CompendiumTestAssert(bContainsClaimable, "award tiers expose Claimable state")
  if #Fixture.AwardGroupTierMap[Fixture.AwardGroupID] > #self:GetCompendiumTestClaimableAwardIDs(GroupViewData.CollectedCount) then
    self:CompendiumTestAssert(bContainsUnreached, "award tiers expose Unreached state")
  end
  if Fixture.NoAwardGroupID then
    local EmptyGroupViewData = CompendiumModule:GetCompendiumAwardGroupViewData(Fixture.NoAwardGroupID)
    self:CompendiumTestAssert(nil ~= EmptyGroupViewData and EmptyGroupViewData.bHasAwardConfig == false and 0 == #EmptyGroupViewData.AwardTierList, "legal group without award config returns an empty non-tab group")
  else
    self:CompendiumTestSkip("current config has no legal group without award tiers")
  end
  local FirstTier = GroupViewData and GroupViewData.AwardTierList[1] or nil
  local OriginalState = FirstTier and FirstTier.AwardState or nil
  if FirstTier then
    FirstTier.AwardState = "MutatedByTest"
    GroupViewData.LoadSnapshot.LoadState = "MutatedByTest"
  end
  local Requery = CompendiumModule:GetCompendiumAwardGroupViewData(Fixture.AwardGroupID)
  self:CompendiumTestAssert(nil ~= Requery and Requery.LoadSnapshot.LoadState == "Ready" and Requery.AwardTierList[1].AwardState == OriginalState, "mutating returned group data does not change manager state")
  local bConfigRebuilt = CompendiumModule:RebuildCompendiumAwardConfig()
  local RebuiltGroupViewData = CompendiumModule:GetCompendiumAwardGroupViewData(Fixture.AwardGroupID)
  self:CompendiumTestAssert(true == bConfigRebuilt and nil ~= RebuiltGroupViewData and RebuiltGroupViewData.bHasAwardConfig == true, "rebuilding the same award config preserves the valid group index")
end

function SM_UINT_FakeDataManager:SetupCompendiumClaimSingleTest()
  local FakeCompendium = self:GetCompendiumTestFakeNetwork()
  if FakeCompendium then
    FakeCompendium:Reset()
  end
  local FirstTier = self.CompendiumTestFixture.AwardGroupTierMap[self.CompendiumTestFixture.AwardGroupID][1]
  self.CompendiumTestContext.FirstTier = FirstTier
  self.CompendiumTestContext.RequestSent = self:RequestCompendiumTestFullSnapshot(FirstTier.Target, {})
end

function SM_UINT_FakeDataManager:RequestCompendiumClaimSingle()
  local CompendiumModule = self:GetCompendiumTestModule()
  local FakeCompendium = self:GetCompendiumTestFakeNetwork()
  local Tier = self.CompendiumTestContext.FirstTier
  if not (CompendiumModule and FakeCompendium) or not Tier then
    return
  end
  FakeCompendium:SetClaimAwardResponse(0, nil)
  FakeCompendium:SetHoldClaimAwardResponse(true)
  self.CompendiumTestContext.VersionBefore = CompendiumModule:GetCompendiumAwardLoadSnapshot().DataVersion
  self.CompendiumTestContext.FirstClaimSent = CompendiumModule:RequestClaimCompendiumAward(Tier.AwardID)
  self.CompendiumTestContext.SecondClaimSent = CompendiumModule:RequestClaimAllCompendiumAwards(Tier.CompendiumTypeId)
  self.CompendiumTestContext.ClaimResponseReleased = FakeCompendium:ReleaseClaimAwardResponse()
end

function SM_UINT_FakeDataManager:VerifyCompendiumClaimSingleTest()
  local CompendiumModule = self:GetCompendiumTestModule()
  local Tier = self.CompendiumTestContext.FirstTier
  self:CompendiumTestAssert(self.CompendiumTestContext.FirstClaimSent == true and self.CompendiumTestContext.SecondClaimSent == false and true == self.CompendiumTestContext.ClaimResponseReleased, "global award InFlight accepts the first request and rejects the second")
  local bAwardStateAvailable, bAwardClaimed = self:GetCompendiumTestAwardClaimState(CompendiumModule, Tier and Tier.AwardID)
  self:CompendiumTestAssert(nil ~= Tier and bAwardStateAvailable and bAwardClaimed, "10934 success marks only the returned AwardID as claimed")
  local AwardSnapshot = CompendiumModule and CompendiumModule:GetCompendiumAwardLoadSnapshot() or nil
  self:CompendiumTestAssert(nil ~= AwardSnapshot and AwardSnapshot.LoadState == "Ready" and AwardSnapshot.DataVersion == self.CompendiumTestContext.VersionBefore + 1, "single claim success increments only the award DataVersion")
end

function SM_UINT_FakeDataManager:SetupCompendiumClaimAllTest()
  local FakeCompendium = self:GetCompendiumTestFakeNetwork()
  if FakeCompendium then
    FakeCompendium:Reset()
  end
  local GroupCount = #self.CompendiumTestFixture.GroupToCompendiumIDs[self.CompendiumTestFixture.AwardGroupID]
  self.CompendiumTestContext.CollectedCount = GroupCount
  self.CompendiumTestContext.ClaimableAwardIDs = self:GetCompendiumTestClaimableAwardIDs(GroupCount)
  self.CompendiumTestContext.RequestSent = self:RequestCompendiumTestFullSnapshot(GroupCount, {})
end

function SM_UINT_FakeDataManager:RequestCompendiumClaimAll()
  local CompendiumModule = self:GetCompendiumTestModule()
  local FakeCompendium = self:GetCompendiumTestFakeNetwork()
  if not CompendiumModule or not FakeCompendium then
    return
  end
  FakeCompendium:SetClaimAllResponse(0, self.CompendiumTestFixture.AwardGroupID, false)
  self.CompendiumTestContext.VersionBefore = CompendiumModule:GetCompendiumAwardLoadSnapshot().DataVersion
  self.CompendiumTestContext.ClaimAllSent = CompendiumModule:RequestClaimAllCompendiumAwards(self.CompendiumTestFixture.AwardGroupID)
end

function SM_UINT_FakeDataManager:VerifyCompendiumClaimAllTest()
  local CompendiumModule = self:GetCompendiumTestModule()
  self:CompendiumTestAssert(self.CompendiumTestContext.ClaimAllSent == true, "10935 sends the current P_CompendiumTypeTable.ID")
  local bAllClaimed = nil ~= CompendiumModule
  for _, AwardID in ipairs(self.CompendiumTestContext.ClaimableAwardIDs or {}) do
    local bStateAvailable, bClaimed = self:GetCompendiumTestAwardClaimState(CompendiumModule, AwardID)
    bAllClaimed = bAllClaimed and bStateAvailable and bClaimed
  end
  self:CompendiumTestAssert(bAllClaimed, "10936 success applies the saved ClaimableAwardIDs")
  local bGroupStateAvailable, bGroupIDClaimed = self:GetCompendiumTestAwardClaimState(CompendiumModule, self.CompendiumTestFixture.AwardGroupID)
  self:CompendiumTestAssert(bGroupStateAvailable and not bGroupIDClaimed, "10936 award_claimed group ID is not inserted into the AwardID set")
  local GroupViewData = CompendiumModule and CompendiumModule:GetCompendiumAwardGroupViewData(self.CompendiumTestFixture.AwardGroupID) or nil
  self:CompendiumTestAssert(nil ~= GroupViewData and 0 == GroupViewData.ClaimableCount, "claim all success recalculates ClaimableCount to zero")
end

function SM_UINT_FakeDataManager:SetupCompendiumClaimAllFailureTest()
  self:SetupCompendiumClaimAllTest()
end

function SM_UINT_FakeDataManager:RequestCompendiumClaimAllFailure()
  local CompendiumModule = self:GetCompendiumTestModule()
  local FakeCompendium = self:GetCompendiumTestFakeNetwork()
  if not CompendiumModule or not FakeCompendium then
    return
  end
  FakeCompendium:SetClaimAllResponse(7002, nil, true)
  self.CompendiumTestContext.AwardVersionBefore = CompendiumModule:GetCompendiumAwardLoadSnapshot().DataVersion
  self.CompendiumTestContext.ClaimAllSent = CompendiumModule:RequestClaimAllCompendiumAwards(self.CompendiumTestFixture.AwardGroupID)
end

function SM_UINT_FakeDataManager:VerifyCompendiumClaimAllFailureTest()
  local CompendiumModule = self:GetCompendiumTestModule()
  local AwardSnapshot = CompendiumModule and CompendiumModule:GetCompendiumAwardLoadSnapshot() or nil
  local bNoneClaimed = nil ~= CompendiumModule
  for _, AwardID in ipairs(self.CompendiumTestContext.ClaimableAwardIDs or {}) do
    local bStateAvailable, bClaimed = self:GetCompendiumTestAwardClaimState(CompendiumModule, AwardID)
    bNoneClaimed = bNoneClaimed and bStateAvailable and not bClaimed
  end
  self:CompendiumTestAssert(self.CompendiumTestContext.ClaimAllSent == true, "10935 failed-response test request is sent")
  self:CompendiumTestAssert(nil ~= AwardSnapshot and AwardSnapshot.LoadState == "Failed" and AwardSnapshot.ErrorCode == 7002 and AwardSnapshot.DataVersion == self.CompendiumTestContext.AwardVersionBefore, "10936 failure without award_claimed clears InFlight without incrementing DataVersion")
  self:CompendiumTestAssert(bNoneClaimed, "10936 failure does not predict any claimed AwardID")
end

function SM_UINT_FakeDataManager:SetupCompendiumClaimFailureTest()
  self:SetupCompendiumClaimSingleTest()
end

function SM_UINT_FakeDataManager:RequestCompendiumClaimFailure()
  local CompendiumModule = self:GetCompendiumTestModule()
  local FakeCompendium = self:GetCompendiumTestFakeNetwork()
  local Tier = self.CompendiumTestContext.FirstTier
  if not (CompendiumModule and FakeCompendium) or not Tier then
    return
  end
  FakeCompendium:SetClaimAwardResponse(7001, nil)
  self.CompendiumTestContext.EntryVersionBefore = CompendiumModule:GetCompendiumLoadSnapshot().DataVersion
  self.CompendiumTestContext.AwardVersionBefore = CompendiumModule:GetCompendiumAwardLoadSnapshot().DataVersion
  self.CompendiumTestContext.ClaimSent = CompendiumModule:RequestClaimCompendiumAward(Tier.AwardID)
end

function SM_UINT_FakeDataManager:VerifyCompendiumClaimFailureTest()
  local CompendiumModule = self:GetCompendiumTestModule()
  local Tier = self.CompendiumTestContext.FirstTier
  local EntrySnapshot = CompendiumModule and CompendiumModule:GetCompendiumLoadSnapshot() or nil
  local AwardSnapshot = CompendiumModule and CompendiumModule:GetCompendiumAwardLoadSnapshot() or nil
  self:CompendiumTestAssert(self.CompendiumTestContext.ClaimSent == true, "10933 failed-response test request is sent")
  self:CompendiumTestAssert(nil ~= AwardSnapshot and AwardSnapshot.LoadState == "Failed" and AwardSnapshot.ErrorCode == 7001 and true == AwardSnapshot.bHasUsableSnapshot and AwardSnapshot.DataVersion == self.CompendiumTestContext.AwardVersionBefore, "10934 failure retains award history and does not increment award DataVersion")
  self:CompendiumTestAssert(nil ~= EntrySnapshot and EntrySnapshot.LoadState == "Ready" and EntrySnapshot.DataVersion == self.CompendiumTestContext.EntryVersionBefore, "10934 failure does not change the compendium entry snapshot")
  local bAwardStateAvailable, bAwardClaimed = self:GetCompendiumTestAwardClaimState(CompendiumModule, Tier and Tier.AwardID)
  self:CompendiumTestAssert(nil ~= Tier and bAwardStateAvailable and not bAwardClaimed, "10934 failure does not predict a claimed reward")
end

function SM_UINT_FakeDataManager:SetupCompendiumClaimInFlightDisconnectTest()
  local FirstTier = self.CompendiumTestFixture.AwardGroupTierMap[self.CompendiumTestFixture.AwardGroupID][1]
  local FakeCompendium = self:GetCompendiumTestFakeNetwork()
  if FakeCompendium then
    FakeCompendium:Reset()
  end
  self.CompendiumTestContext.FirstTier = FirstTier
  self.CompendiumTestContext.RequestSent = self:RequestCompendiumTestFullSnapshot(FirstTier.Target, {})
end

function SM_UINT_FakeDataManager:RequestCompendiumHeldClaimAndDisconnect()
  local CompendiumModule = self:GetCompendiumTestModule()
  local FakeCompendium = self:GetCompendiumTestFakeNetwork()
  local Tier = self.CompendiumTestContext.FirstTier
  if not (CompendiumModule and FakeCompendium) or not Tier then
    return
  end
  FakeCompendium:SetHoldClaimAwardResponse(true)
  self.CompendiumTestContext.AwardVersionBefore = CompendiumModule:GetCompendiumAwardLoadSnapshot().DataVersion
  self.CompendiumTestContext.FirstClaimSent = CompendiumModule:RequestClaimCompendiumAward(Tier.AwardID)
  self.CompendiumTestContext.SecondClaimSent = CompendiumModule:RequestClaimAllCompendiumAwards(Tier.CompendiumTypeId)
  local NetworkSystem = CompendiumModule:GetSubModuleSystem("Compendium_NetWork")
  self.CompendiumTestContext.NetworkSystemAvailable = nil ~= NetworkSystem
  if NetworkSystem then
    NetworkSystem:OnDisconnected()
  end
end

function SM_UINT_FakeDataManager:ReleaseCompendiumLateClaimResponses()
  local FakeCompendium = self:GetCompendiumTestFakeNetwork()
  local Tier = self.CompendiumTestContext.FirstTier
  if not FakeCompendium or not Tier then
    return
  end
  self.CompendiumTestContext.LateSingleReleased = FakeCompendium:ReleaseClaimAwardResponse()
  FakeCompendium:NotifyClaimAllResponse(0, Tier.CompendiumTypeId)
end

function SM_UINT_FakeDataManager:VerifyCompendiumClaimInFlightDisconnectTest()
  local CompendiumModule = self:GetCompendiumTestModule()
  local Tier = self.CompendiumTestContext.FirstTier
  local AwardSnapshot = CompendiumModule and CompendiumModule:GetCompendiumAwardLoadSnapshot() or nil
  self:CompendiumTestAssert(self.CompendiumTestContext.RequestSent == true and true == self.CompendiumTestContext.FirstClaimSent, "the first 10933 request enters the global reward InFlight context")
  self:CompendiumTestAssert(self.CompendiumTestContext.SecondClaimSent == false, "a 10935 request is rejected while 10933 is in flight")
  self:CompendiumTestAssert(true == self.CompendiumTestContext.NetworkSystemAvailable and true == self.CompendiumTestContext.LateSingleReleased, "disconnect clears the context before the held 10934 is released")
  self:CompendiumTestAssert(nil ~= AwardSnapshot and AwardSnapshot.LoadState == "Ready" and AwardSnapshot.DataVersion == self.CompendiumTestContext.AwardVersionBefore, "late 10934 and 10936 responses without InFlight do not change the reward snapshot")
  local bAwardStateAvailable, bAwardClaimed = self:GetCompendiumTestAwardClaimState(CompendiumModule, Tier and Tier.AwardID)
  self:CompendiumTestAssert(nil ~= Tier and bAwardStateAvailable and not bAwardClaimed, "late responses do not add an unconfirmed AwardID")
  local NetworkSystem = CompendiumModule and CompendiumModule:GetSubModuleSystem("Compendium_NetWork") or nil
  if NetworkSystem then
    NetworkSystem:OnEstablished()
  end
end

function SM_UINT_FakeDataManager:SetupCompendiumClaimAllMismatchTest()
  self:SetupCompendiumClaimAllTest()
end

function SM_UINT_FakeDataManager:RequestCompendiumClaimAllMismatch()
  local CompendiumModule = self:GetCompendiumTestModule()
  local FakeCompendium = self:GetCompendiumTestFakeNetwork()
  if not CompendiumModule or not FakeCompendium then
    return
  end
  FakeCompendium:SetClaimAllResponse(0, self.CompendiumTestFixture.AwardGroupID + 1000000, false)
  self.CompendiumTestContext.AwardVersionBefore = CompendiumModule:GetCompendiumAwardLoadSnapshot().DataVersion
  self.CompendiumTestContext.ClaimAllSent = CompendiumModule:RequestClaimAllCompendiumAwards(self.CompendiumTestFixture.AwardGroupID)
end

function SM_UINT_FakeDataManager:VerifyCompendiumClaimAllMismatchTest()
  local CompendiumModule = self:GetCompendiumTestModule()
  local AwardSnapshot = CompendiumModule and CompendiumModule:GetCompendiumAwardLoadSnapshot() or nil
  local bNoneClaimed = nil ~= CompendiumModule
  for _, AwardID in ipairs(self.CompendiumTestContext.ClaimableAwardIDs or {}) do
    local bStateAvailable, bClaimed = self:GetCompendiumTestAwardClaimState(CompendiumModule, AwardID)
    bNoneClaimed = bNoneClaimed and bStateAvailable and not bClaimed
  end
  self:CompendiumTestAssert(nil ~= AwardSnapshot and AwardSnapshot.LoadState == "Failed" and AwardSnapshot.DataVersion == self.CompendiumTestContext.AwardVersionBefore, "mismatched 10936 group ID fails without incrementing award version")
  self:CompendiumTestAssert(bNoneClaimed, "mismatched 10936 group ID keeps the confirmed AwardID set unchanged")
end

function SM_UINT_FakeDataManager:SetupCompendiumIndependentSnapshotsTest()
  local FakeCompendium = self:GetCompendiumTestFakeNetwork()
  if FakeCompendium then
    FakeCompendium:Reset()
  end
  local FirstTier = self.CompendiumTestFixture.AwardGroupTierMap[self.CompendiumTestFixture.AwardGroupID][1]
  self.CompendiumTestContext.FirstAwardID = FirstTier.AwardID
  self.CompendiumTestContext.CollectedCount = FirstTier.Target
  self.CompendiumTestContext.InitialRequestSent = self:RequestCompendiumTestFullSnapshot(FirstTier.Target, {
    FirstTier.AwardID
  })
end

function SM_UINT_FakeDataManager:RequestCompendiumInvalidAwardHistory()
  local CompendiumModule = self:GetCompendiumTestModule()
  local FakeCompendium = self:GetCompendiumTestFakeNetwork()
  if not CompendiumModule or not FakeCompendium then
    return
  end
  self.CompendiumTestContext.AwardVersionBefore = CompendiumModule:GetCompendiumAwardLoadSnapshot().DataVersion
  FakeCompendium:SetFullResponse(0, self:BuildCompendiumTestFullList(self.CompendiumTestFixture.AwardGroupID, self.CompendiumTestContext.CollectedCount), {0})
  self.CompendiumTestContext.InvalidAwardRequestSent = CompendiumModule:RequestCompendiumDataIfNeed(true)
end

function SM_UINT_FakeDataManager:VerifyCompendiumIndependentSnapshotsTest()
  local CompendiumModule = self:GetCompendiumTestModule()
  local EntrySnapshot = CompendiumModule and CompendiumModule:GetCompendiumLoadSnapshot() or nil
  local AwardSnapshot = CompendiumModule and CompendiumModule:GetCompendiumAwardLoadSnapshot() or nil
  self:CompendiumTestAssert(self.CompendiumTestContext.InitialRequestSent == true and true == self.CompendiumTestContext.InvalidAwardRequestSent, "valid and invalid-award 10931 requests are both sent")
  self:CompendiumTestAssert(nil ~= EntrySnapshot and EntrySnapshot.LoadState == "Ready" and true == EntrySnapshot.bHasUsableSnapshot, "valid compendium_list commits when award history is invalid")
  self:CompendiumTestAssert(nil ~= AwardSnapshot and AwardSnapshot.LoadState == "Failed" and true == AwardSnapshot.bHasUsableSnapshot and AwardSnapshot.DataVersion == self.CompendiumTestContext.AwardVersionBefore, "invalid award history preserves the previous usable award snapshot")
  local bAwardStateAvailable, bAwardClaimed = self:GetCompendiumTestAwardClaimState(CompendiumModule, self.CompendiumTestContext.FirstAwardID)
  self:CompendiumTestAssert(bAwardStateAvailable and bAwardClaimed, "invalid award history does not clear confirmed claimed rewards")
end

function SM_UINT_FakeDataManager:SetupCompendiumInvalidEntryIndependentTest()
  local FakeCompendium = self:GetCompendiumTestFakeNetwork()
  if FakeCompendium then
    FakeCompendium:Reset()
  end
  local FirstTier = self.CompendiumTestFixture.AwardGroupTierMap[self.CompendiumTestFixture.AwardGroupID][1]
  self.CompendiumTestContext.FirstAwardID = FirstTier.AwardID
  self.CompendiumTestContext.InitialRequestSent = self:RequestCompendiumTestFullSnapshot(FirstTier.Target, {})
end

function SM_UINT_FakeDataManager:RequestCompendiumInvalidEntrySnapshot()
  local CompendiumModule = self:GetCompendiumTestModule()
  local FakeCompendium = self:GetCompendiumTestFakeNetwork()
  if not CompendiumModule or not FakeCompendium then
    return
  end
  self.CompendiumTestContext.EntryVersionBefore = CompendiumModule:GetCompendiumLoadSnapshot().DataVersion
  FakeCompendium:SetFullResponse(0, {
    {
      compendium_id = self.CompendiumTestFixture.UnknownCompendiumID,
      unlock_state = _SP.MsgEnum.EnmCompendiumUnlockState.ENM_CUS_UNLOCKED
    }
  }, {
    self.CompendiumTestContext.FirstAwardID
  })
  self.CompendiumTestContext.InvalidEntryRequestSent = CompendiumModule:RequestCompendiumDataIfNeed(true)
end

function SM_UINT_FakeDataManager:VerifyCompendiumInvalidEntryIndependentTest()
  local CompendiumModule = self:GetCompendiumTestModule()
  local EntrySnapshot = CompendiumModule and CompendiumModule:GetCompendiumLoadSnapshot() or nil
  local AwardSnapshot = CompendiumModule and CompendiumModule:GetCompendiumAwardLoadSnapshot() or nil
  self:CompendiumTestAssert(self.CompendiumTestContext.InitialRequestSent == true and true == self.CompendiumTestContext.InvalidEntryRequestSent, "valid and invalid-entry 10931 requests are both sent")
  self:CompendiumTestAssert(nil ~= EntrySnapshot and EntrySnapshot.LoadState == "Failed" and true == EntrySnapshot.bHasUsableSnapshot and EntrySnapshot.DataVersion == self.CompendiumTestContext.EntryVersionBefore, "invalid compendium_list preserves the previous entry snapshot atomically")
  self:CompendiumTestAssert(nil ~= AwardSnapshot and AwardSnapshot.LoadState == "Ready" and true == AwardSnapshot.bHasUsableSnapshot, "valid award_claimed commits when compendium_list is invalid")
  local bAwardStateAvailable, bAwardClaimed = self:GetCompendiumTestAwardClaimState(CompendiumModule, self.CompendiumTestContext.FirstAwardID)
  self:CompendiumTestAssert(bAwardStateAvailable and bAwardClaimed, "the independently valid AwardID is committed")
end

function SM_UINT_FakeDataManager:SetupCompendiumWantedHandlersTest()
  local FakeCompendium = self:GetCompendiumTestFakeNetwork()
  local CompendiumModule = self:GetCompendiumTestModule()
  if not FakeCompendium or not CompendiumModule then
    self:CompendiumTestAssert(false, "compendium module and fake network are available")
    return
  end
  FakeCompendium:Reset()
  local CompendiumList = {}
  local StateValues = {
    _SP.MsgEnum.EnmCompendiumUnlockState.ENM_CUS_LOCKED,
    _SP.MsgEnum.EnmCompendiumUnlockState.ENM_CUS_COLLECTING,
    _SP.MsgEnum.EnmCompendiumUnlockState.ENM_CUS_UNLOCKED
  }
  for Index, CompendiumID in ipairs(self.CompendiumTestFixture.AllCompendiumIDs) do
    CompendiumList[#CompendiumList + 1] = {
      compendium_id = CompendiumID,
      unlock_state = StateValues[(Index - 1) % #StateValues + 1]
    }
  end
  FakeCompendium:SetFullResponse(0, CompendiumList, {})
  self.CompendiumTestContext.RequestSent = CompendiumModule:RequestCompendiumDataIfNeed(true)
end

function SM_UINT_FakeDataManager:VerifyCompendiumWantedHandlersTest()
  local CompendiumModule = self:GetCompendiumTestModule()
  if not self:CompendiumTestAssert(nil ~= CompendiumModule, "compendium module is available") then
    return
  end
  local TypeEnum = _SP.DataManager.DataEnumTypeConfig.CompendiumType
  local WantedTypes = {
    TypeEnum.WantedBless,
    TypeEnum.WantedGem,
    TypeEnum.WantedRelic,
    TypeEnum.WantedStory,
    TypeEnum.WantedAdventure
  }
  for _, WantedType in ipairs(WantedTypes) do
    local ConfiguredGroupIDs = {}
    for CompendiumTypeId, TypeConfig in pairs(self.CompendiumTestFixture.TypeConfigMap) do
      if TypeConfig.CompendiumType == WantedType then
        ConfiguredGroupIDs[#ConfiguredGroupIDs + 1] = CompendiumTypeId
      end
    end
    if 0 == #ConfiguredGroupIDs then
      self:CompendiumTestSkip("CompendiumType=%s has no P_CompendiumTypeTable row; handler runtime assertions are pending config delivery", tostring(WantedType))
    else
      local ConfigSnapshot = CompendiumModule:GetWantedCompendiumConfigSnapshot(WantedType)
      local ViewDataList, Diagnostic = CompendiumModule:GetWantedCompendiumEntryViewDataList(WantedType, "All")
      self:CompendiumTestAssert(nil ~= ConfigSnapshot, "Wanted type %s exposes config snapshot", tostring(WantedType))
      self:CompendiumTestAssert(nil ~= Diagnostic and Diagnostic.ValidationState == "Valid", "Wanted type %s accepts the All filter", tostring(WantedType))
      for _, ViewData in ipairs(ViewDataList or {}) do
        self:CompendiumTestAssert(ViewData.bDataValid == true and ViewData.CompendiumType == WantedType and nil ~= ViewData.ContentID, "Wanted type %s returns runtime-only valid entry data", tostring(WantedType))
        if WantedType == TypeEnum.WantedStory or WantedType == TypeEnum.WantedAdventure then
          local ExpectedDisplayState = ViewData.State == _SP.MsgEnum.EnmCompendiumUnlockState.ENM_CUS_UNLOCKED and CompendiumModule.DisplayState.Collected or CompendiumModule.DisplayState.Uncollected
          self:CompendiumTestAssert(ViewData.DisplayState == ExpectedDisplayState, "Wanted Story/Adventure maps raw state 0/1 to Uncollected and 2 to Collected")
        end
      end
    end
  end
  local UnsupportedList, UnsupportedDiagnostic = CompendiumModule:GetWantedCompendiumEntryViewDataList(TypeEnum.WantedGem, {Type = "Quality", Quality = 1})
  self:CompendiumTestAssert(0 == #UnsupportedList and nil ~= UnsupportedDiagnostic and UnsupportedDiagnostic.ValidationState == "InvalidConfig", "WantedGem rejects unsupported quality/category inference")
  local InvalidQuality = 999999
  for _, WantedType in ipairs({
    TypeEnum.WantedBless,
    TypeEnum.WantedRelic
  }) do
    local InvalidQualityList, InvalidQualityDiagnostic = CompendiumModule:GetWantedCompendiumEntryViewDataList(WantedType, {Type = "Quality", Quality = InvalidQuality})
    self:CompendiumTestAssert(0 == #InvalidQualityList and nil ~= InvalidQualityDiagnostic and InvalidQualityDiagnostic.ValidationState == "InvalidConfig", "Wanted type %s rejects values outside WantedPosterQualityType", tostring(WantedType))
  end
end

function SM_UINT_FakeDataManager:RunCompendiumFullAndIncrementTests()
  self:StartCompendiumTests("FullAndIncrement")
end

function SM_UINT_FakeDataManager:RunCompendiumAwardViewDataTest()
  self:StartCompendiumTests("AwardViewData")
end

function SM_UINT_FakeDataManager:RunCompendiumClaimSingleTests()
  self:StartCompendiumTests("ClaimSingle")
end

function SM_UINT_FakeDataManager:RunCompendiumClaimAllTests()
  self:StartCompendiumTests("ClaimAll")
end

function SM_UINT_FakeDataManager:RunCompendiumIndependentSnapshotsTest()
  self:StartCompendiumTests("IndependentSnapshots")
end

function SM_UINT_FakeDataManager:RunCompendiumWantedHandlersTest()
  self:StartCompendiumTests("WantedHandlers")
end

function SM_UINT_FakeDataManager:RunAllCompendiumDataLayerTests()
  self:StartCompendiumTests("All")
end

function SM_UINT_FakeDataManager:PrintCompendiumTestReport()
  local Passed = 0
  local Failed = 0
  local Skipped = 0
  local Total = 0
  for CaseName, Result in pairs(self.CompendiumTestResults or {}) do
    Total = Total + 1
    Skipped = Skipped + (Result.SkipCount or 0)
    if Result.Status == "Pass" then
      Passed = Passed + 1
    else
      Failed = Failed + 1
      for _, Failure in ipairs(Result.Failures or {}) do
        self:LogCompendiumTest("failure detail [%s]: %s", CaseName, Failure)
      end
    end
    for _, SkipReason in ipairs(Result.Skips or {}) do
      self:LogCompendiumTest("skip detail [%s]: %s", CaseName, SkipReason)
    end
    self:LogCompendiumTest("case [%s] status=%s asserts=%d failures=%d skips=%d", CaseName, tostring(Result.Status), Result.AssertCount or 0, Result.FailCount or 0, Result.SkipCount or 0)
  end
  self:LogCompendiumTest("==== report group=%s total=%d passed=%d failed=%d skipped_assertions=%d ====", self.CompendiumTestRunner and self.CompendiumTestRunner.GroupName or "LastRun", Total, Passed, Failed, Skipped)
end

return SM_UINT_FakeDataManager
