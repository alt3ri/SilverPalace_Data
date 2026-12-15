local s_CSM_GDSUI_DungeonSettlementUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_GDSUI_DungeonSettlementUI:OnConstruct(waitingList)
end

function s_CSM_GDSUI_DungeonSettlementUI:OnInitialize(waitingList)
  self.HandleProxy = self.ParentSubModule:InitializeSubSystemFunctionHandle(self, {
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.SFT_GameDungeonSettlementUI,
    AudioID = 0
  })
  self.Delegate_InitInfoWithOpenUI = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.WorldLevelBossSettlementData = {}
  self.RepeatableDungeonSystemModule = self:GetOtherSubModule("RepeatableDungeonSystem")
end

function s_CSM_GDSUI_DungeonSettlementUI:OnUnInitialize()
  if self.Delegate_InitInfoWithOpenUI then
    self.Delegate_InitInfoWithOpenUI:RemoveAll()
  end
  if self.IconLoader then
    self.IconLoader:UnInitializeIconLoader()
    self.IconLoader = nil
  end
  self.HandleProxy = nil
end

function s_CSM_GDSUI_DungeonSettlementUI:OnSystemFunctionLoad(Params, waitingList)
  self.IconLoader = _SP.UIManager:CreateIconLoader("GameDungeonSettlementUI")
  self:InitAsyncLoadAssets(waitingList)
end

function s_CSM_GDSUI_DungeonSettlementUI:OnSystemFunctionActive(Params, SystemFunctionType)
  _SP.Logger.Log("s_CSM_GDSUI_DungeonSettlementUI:OnSystemFunctionActive")
  self.CurrWidgetName = nil
  local ParamsVars = Params.ActiveParams.active_reason
  if ParamsVars then
    local DungeonData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_RepeatableDungeonsTable, ParamsVars.DungeonID)
    if not DungeonData then
      _SP.Logger.LogCfgError("P_RepeatableDungeonsTable", ParamsVars.DungeonID, nil, "s_CSM_GDSUI_DungeonSettlementUI:OnSystemFunctionActive, Invalid DungeonID :%q in ParamsVars", ParamsVars.DungeonID)
      self.HandleProxy:TryExitSystem()
      return
    end
    local DungeonSettlementDataSys = self:GetSubModuleOtherSystem("GameDungeonSettlementData")
    DungeonSettlementDataSys:InitDataByDungeonsSys(ParamsVars.DungeonID, DungeonData.DungeonTypeID)
    if ParamsVars.DungeonType == _SP.DataManager.DataEnumTypeConfig.DungeonType.WorldLevelBoss and ParamsVars.Victory == true then
      self:BuildWorldLevelBossSettlementData(ParamsVars)
      self.ParentSubModule:OpenWidget("UMG_Dungeon_WorldLevel")
      self.CurrWidgetName = "UMG_Dungeon_WorldLevel"
    else
      if not ParamsVars.Victory then
        _SP.Logger.LogError("s_CSM_GDSUI_DungeonSettlementUI:OnSystemFunctionActive ParamsVars.Victory is false , False Settlement Not Here ,Pls Check")
        self.HandleProxy:TryExitSystem()
        return
      end
      self.Delegate_InitInfoWithOpenUI:Broadcast(ParamsVars)
      local CurrWidgetName = "UMG_Dungeon_Settlement_Victory"
      self.ParentSubModule:OpenWidget(CurrWidgetName)
      self.CurrWidgetName = CurrWidgetName
    end
  end
end

function s_CSM_GDSUI_DungeonSettlementUI:OnSystemFunctionDeActive(Params)
  _SP.Logger.Log("s_CSM_GDSUI_DungeonSettlementUI:OnSystemFunctionDeActive")
  if _SP.ModuleManager.CurrentModuleType ~= _SP.CommonDefine.ModuleType.Dungeon and self.CurrWidgetName then
    self.ParentSubModule:CloseWidget(self.CurrWidgetName)
    self.CurrWidgetName = nil
  end
end

function s_CSM_GDSUI_DungeonSettlementUI:InitAsyncLoadAssets(WaitingList)
  local C_WorldLevelSettlementUI = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_WorldLevelSettlementUI)
  local IconPathList = {}
  for _, data in pairs(C_WorldLevelSettlementUI) do
    IconPathList[#IconPathList + 1] = data.IconPath
  end
  self.IconLoader:LoadIconList(IconPathList, self, self.OnLoadIconFinish)
  if WaitingList then
    self.WaitingHandle_LoadIcon = WaitingList:RegisterWaitingList("DungeonsSettlementUI_LoadIcon")
  end
end

function s_CSM_GDSUI_DungeonSettlementUI:OnLoadIconFinish(TextureList, IconPaths)
  _SP.Logger.Log("s_CSM_GDSUI_DungeonSettlementUI:OnLoadIconFinish")
  if self.WaitingHandle_LoadIcon then
    self.WaitingHandle_LoadIcon:OnWaitingOver()
    self.WaitingHandle_LoadIcon = nil
  end
end

function s_CSM_GDSUI_DungeonSettlementUI:CloseThisWidget(Reason)
  if self.HandleProxy then
    self.HandleProxy:TryExitSystem("DungeonSettlementUI", {Reason = Reason})
  end
end

function s_CSM_GDSUI_DungeonSettlementUI:BuildWorldLevelBossSettlementData(ParamsVars)
  local P_WorldLevel = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_WorldLevelTable)
  local C_WorldLevelSettlementUI = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_WorldLevelSettlementUI)
  local PrevWorldLevelData, CurrWorldLevelData
  for _, WorldLevelData in pairs(P_WorldLevel) do
    if WorldLevelData.ID == ParamsVars.PrevWorldLevel then
      PrevWorldLevelData = WorldLevelData
    end
    if WorldLevelData.ID == ParamsVars.CurrentWorldLevel then
      CurrWorldLevelData = WorldLevelData
    end
  end
  local WorldLevelBossUIData = {PrevWorldLevelData = PrevWorldLevelData, CurrWorldLevelData = CurrWorldLevelData}
  for k, v in pairs(ParamsVars) do
    if not WorldLevelBossUIData[k] then
      WorldLevelBossUIData[k] = v
    end
  end
  table.sort(WorldLevelBossUIData.RewardList, function(RewardItem_1, RewardItem_2)
    local RewardItemInfo_1 = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_ItemTable, RewardItem_1.item_id)
    local RewardItemInfo_2 = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_ItemTable, RewardItem_2.item_id)
    if not RewardItemInfo_1 then
      return false
    end
    if not RewardItemInfo_2 then
      return true
    end
    if RewardItemInfo_1.Rare ~= RewardItemInfo_2.Rare then
      return RewardItemInfo_1.Rare > RewardItemInfo_2.Rare
    else
      return RewardItemInfo_1.ID < RewardItemInfo_2.ID
    end
  end)
  local RewardIDList = {}
  for index, reward_data in pairs(WorldLevelBossUIData.RewardList) do
    RewardIDList[index] = reward_data.item_id
  end
  WorldLevelBossUIData.RewardIDList = RewardIDList
  local UpgradeItemDataList = {}
  for _, data in pairs(C_WorldLevelSettlementUI) do
    if data.Attr then
      local UpgradeItemData = {}
      UpgradeItemData.IconPath = data.IconPath
      UpgradeItemData.Attr = data.Attr
      UpgradeItemData.PrevAttr = PrevWorldLevelData and PrevWorldLevelData[data.Attr] or 0
      UpgradeItemData.CurrAttr = CurrWorldLevelData and CurrWorldLevelData[data.Attr] or 0
      UpgradeItemData.TitleTextID = data.TitleTextID
      if UpgradeItemData.PrevAttr ~= UpgradeItemData.CurrAttr then
        UpgradeItemDataList[#UpgradeItemDataList + 1] = UpgradeItemData
      end
    end
  end
  WorldLevelBossUIData.UpgradeItemDataList = UpgradeItemDataList
  self.WorldLevelBossSettlementData = WorldLevelBossUIData
end

function s_CSM_GDSUI_DungeonSettlementUI:GetWorldLevelBossSettlementData()
  return self.WorldLevelBossSettlementData
end

function s_CSM_GDSUI_DungeonSettlementUI:GetUpgradeItemDataList()
  return self.WorldLevelBossSettlementData.UpgradeItemDataList
end

function s_CSM_GDSUI_DungeonSettlementUI:GetRewardItemDataByIndex(Index)
  local RewardList = self.WorldLevelBossSettlementData.RewardList
  return RewardList and RewardList[Index] or nil
end

function s_CSM_GDSUI_DungeonSettlementUI:GetRewardItemIDList()
  return self.WorldLevelBossSettlementData.RewardIDList
end

function s_CSM_GDSUI_DungeonSettlementUI:GetCurrencyItemImgID(CurrencyID)
  local CostRichText = {
    [770003] = "icon_item_770003"
  }
  return CostRichText[CurrencyID]
end

return s_CSM_GDSUI_DungeonSettlementUI
