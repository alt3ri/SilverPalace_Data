local s_CSM_GR_GachaResult = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)
local EnmGachaResultState
local ResultListIconWaitTimeout = 5

local function AddResultListIconPath(IconPaths, AddedPaths, Path)
  if Path and "" ~= Path and not AddedPaths[Path] then
    AddedPaths[Path] = true
    IconPaths[#IconPaths + 1] = Path
  end
end

function s_CSM_GR_GachaResult:OnConstruct()
  EnmGachaResultState = self.ParentSubModule.SubModuleConfig.EnmGachaResultState
  self.HandleProxy = self.ParentSubModule:InitializeSubSystemFunctionHandle(self, {
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.GachaResult
  })
  self.GachaHighestRare = 0
  self.GachaHighestMotiveRare = 0
  self.GachaResultSource = 0
  self.bShowCeremonySkipItems = false
  self.GachaResultItemList = {}
  self.CeremonySkipItemList = {}
  self.CurrState = EnmGachaResultState.None
  self.OnStartPerformGachaDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.OnEndPerformGachaDelegate = _SP.DeclarationUtil.LuaMultiCastDelegate()
  self.bNeedShowNeedShowAllItemList = false
  self.ItemTypeSortOrder = {}
  self.bWaitingObtainItemsUIClose = false
  self.CeremonyContext = nil
  self.CurrentCeremonySystem = nil
  self.CurrentCeremonyMode = nil
  self.bCeremonyFinished = false
  self._SpecialTopSkipUISwitcherHandle = nil
  self.ResultListIconGeneration = 0
  self.ResultListIconLoader = nil
  self.ResultListIconWaitTickHandle = nil
  self.ResultListIconCount = 0
  self.ResultListIconWaitTime = 0
  self.bResultListIconsReady = true
  self.bWaitingResultListIcons = false
end

function s_CSM_GR_GachaResult:OnInitialize()
  self._ScenarioCeremonySystem = self.ParentSubModule:GetGachaScenarioCeremonySystem()
  self._FirstScenarioStartedHandle = self._ScenarioCeremonySystem.OnFirstScenarioStartedDelegate:Register(self, self._OnFirstScenarioStarted)
  self.GachaModule = self.ParentSubModule:GetOtherSubModule("Gacha")
  if not self.GachaModule then
    _SP.Logger.LogError("[GaCha] s_CSM_GR_GachaResult:OnInitialize: Cant find GachaModule! GachaModule is nil")
  end
  self.GachaSystem = self.GachaModule and self.GachaModule:GetGachaSystem() or nil
  if not self.GachaSystem then
    _SP.Logger.LogError("[GaCha] s_CSM_GR_GachaResult:OnInitialize: Cant find GachaSystem! GachaSystem is nil")
  end
  self.ObtainRareItemsSystem = self.ParentSubModule:GetOtherSubModule("ObtainRareItemsPopup"):GetRareItemsSystem()
  if not self.ObtainRareItemsSystem then
    _SP.Logger.LogError("[GaCha] s_CSM_GR_GachaResult:OnInitialize: Cant find RareItemsSystem! RareItemsSystem is nil")
  end
  self.BindID_OnEndShowRareItems = self.ObtainRareItemsSystem and self.ObtainRareItemsSystem:RegisterOnEndShowRareItemsDelegate(self, self._OnEndShowRareItems) or nil
  self.ObtainItemsPopup = self.ParentSubModule:GetOtherSubModule("ObtainItemsPopup")
  if not self.ObtainItemsPopup then
    _SP.Logger.LogError("[GaCha] s_CSM_GR_GachaResult:OnInitialize: Cant find ObtainItemsPopup! ObtainItemsPopup is nil")
  end
  self.BindID_OnObtainItemsUIClosed = self.ObtainItemsPopup and self.ObtainItemsPopup:RegisterOnObtainItemsUIClosedDelegate(self, self._OnHiddenGachaAllItemList) or nil
  self:InitGachaResultConfigs()
  self:InitItemTypeSortOrder()
end

function s_CSM_GR_GachaResult:OnUnInitialize()
  if self._FirstScenarioStartedHandle and self._ScenarioCeremonySystem.OnFirstScenarioStartedDelegate then
    self._ScenarioCeremonySystem.OnFirstScenarioStartedDelegate:UnRegister(self._FirstScenarioStartedHandle)
    self._FirstScenarioStartedHandle = nil
  end
  self:_ClearCurrentCeremony()
  self:_ClearData()
  self:_SetPoolBackgroundPaused(false, "OnUnInitialize")
  if self.OnStartPerformGachaDelegate then
    self.OnStartPerformGachaDelegate:RemoveAll()
    self.OnStartPerformGachaDelegate = nil
  end
  if self.OnEndPerformGachaDelegate then
    self.OnEndPerformGachaDelegate:RemoveAll()
    self.OnEndPerformGachaDelegate = nil
  end
  if self.BindID_OnEndShowRareItems and self.ObtainRareItemsSystem then
    self.ObtainRareItemsSystem:UnRegisterOnEndShowRareItemsDelegate(self.BindID_OnEndShowRareItems)
    self.BindID_OnEndShowRareItems = nil
  end
  if self.BindID_OnObtainItemsUIClosed and self.ObtainItemsPopup then
    self.ObtainItemsPopup:UnRegisterOnObtainItemsUIClosedDelegate(self.BindID_OnObtainItemsUIClosed)
    self.BindID_OnObtainItemsUIClosed = nil
  end
  self:_ExitSpecialTopSkipUI()
end

function s_CSM_GR_GachaResult:OnSystemFunctionLoad(Params, WaitingList)
  _SP.Logger.LogFormat("[GachaResult] s_CSM_GR_GachaResult:OnSystemFunctionLoad")
  local LoadParams = Params and Params.LoadParams and Params.LoadParams.GachaResult
  local CeremonyContext = self:_BuildCeremonyContext(LoadParams and LoadParams.GachaResultItemList, LoadParams and LoadParams.GachaResultSource)
  self:_SelectCurrentCeremonySystem()
  self.CeremonyContext = CeremonyContext
  if self.CurrentCeremonySystem then
    self.CurrentCeremonySystem:LoadCeremony(self.CeremonyContext, WaitingList)
  else
    _SP.Logger.LogError("[GaCha] s_CSM_GR_GachaResult:OnSystemFunctionLoad CurrentCeremonySystem is nil")
  end
end

function s_CSM_GR_GachaResult:OnSystemFunctionActive(Params)
  _SP.Logger.LogFormat("[GachaResult] s_CSM_GR_GachaResult:OnSystemFunctionActive")
  local ActiveParams = Params.ActiveParams
  if ActiveParams and ActiveParams.GachaResult then
    local GachaResultItemList = ActiveParams.GachaResult.GachaResultItemList
    local GachaResultSource = ActiveParams.GachaResult.GachaResultSource
    self:OnRecvGachaResultItemList(GachaResultItemList, GachaResultSource)
  else
    _SP.Logger.LogError("[GachaResult] s_CSM_GR_GachaResult:OnSystemFunctionActive: ActiveParams is nil or ActiveParams.GachaResult is nil")
  end
  if self.CurrentCeremonyMode == self.ParentSubModule.SubModuleConfig.EnmGachaCeremonyMode.Scenario and self.HandleProxy then
    _SP.Logger.LogFormat("[Gacha][Scenario] s_CSM_GR_GachaResult:OnSystemFunctionActive report active finish")
    self.HandleProxy:OnSystemFunctionActiveFinish()
  end
end

function s_CSM_GR_GachaResult:OnSystemFunctionDeActive(Params)
  _SP.Logger.LogFormat("[GachaResult] s_CSM_GR_GachaResult:OnSystemFunctionDeActive")
  local bIsScenarioCeremony = self.CurrentCeremonyMode == self.ParentSubModule.SubModuleConfig.EnmGachaCeremonyMode.Scenario
  self:_ClearCurrentCeremony()
  self.ViewModel:CloseWidget("UMG_GachaUI_CeremonyResultShow")
  self:_ClearData()
  self.ViewModel:CloseWidget("UMG_GachaUI_ResultList_New")
  self.ViewModel:CloseWidget("UMG_GachaUI_ResultShow")
  self:_ExitSpecialTopSkipUI()
  self:_SetPoolBackgroundPaused(false, "DeActive")
  if bIsScenarioCeremony and self.HandleProxy then
    _SP.Logger.LogFormat("[Gacha][Scenario] s_CSM_GR_GachaResult:OnSystemFunctionDeActive report deactive finish")
    self.HandleProxy:OnSystemFunctionDeActiveFinish()
  end
end

function s_CSM_GR_GachaResult:TryExitSystem()
  if self.HandleProxy then
    self.HandleProxy:TryExitSystem()
  end
end

function s_CSM_GR_GachaResult:ShowSpecialTopSkipUI()
  if not self._SpecialTopSkipUISwitcherHandle then
    self._SpecialTopSkipUISwitcherHandle = _SP.SystemFunctionController:SwitchFloatingGroup("SpecialTopSkipUI", "SpecialTopSkipUI", {
      LuaObject = self,
      CallBack = self._OnSpecialTopSkipCallback
    })
  else
    local SkipModule = self.ParentSubModule:GetOtherSubModule("SpecialTopSkipUI")
    if SkipModule then
      SkipModule:OverrideSkipCallback(self, self._OnSpecialTopSkipCallback)
      SkipModule:ShowSkipUI()
    end
  end
end

function s_CSM_GR_GachaResult:HideSpecialTopSkipUI()
  local SkipModule = self.ParentSubModule:GetOtherSubModule("SpecialTopSkipUI")
  if SkipModule then
    SkipModule:HideSkipUI()
  end
end

function s_CSM_GR_GachaResult:_ExitSpecialTopSkipUI()
  if self._SpecialTopSkipUISwitcherHandle then
    self._SpecialTopSkipUISwitcherHandle:OnSystemExit()
    self._SpecialTopSkipUISwitcherHandle = nil
  end
end

function s_CSM_GR_GachaResult:_OnSpecialTopSkipCallback()
  self:HideSpecialTopSkipUI()
  if self.CurrentCeremonySystem and self.CurrentCeremonySystem.SkipCeremony then
    self.CurrentCeremonySystem:SkipCeremony()
  end
end

function s_CSM_GR_GachaResult:_BuildCeremonyContext(GachaResultItemList, GachaResultSource)
  local ItemCount = 0
  local HighestRare = 0
  local HighestMotiveRare = 0
  for _, PreciousAwardShowData in ipairs(GachaResultItemList or {}) do
    if PreciousAwardShowData.SystemFunctionGroup == "GachaResult" then
      for _, PreciousAwardData in ipairs(PreciousAwardShowData.AwardList or {}) do
        ItemCount = ItemCount + 1
        local Rare = tonumber(PreciousAwardData.Rare) or 0
        HighestRare = math.max(HighestRare, Rare)
        if PreciousAwardData.MotiveID and PreciousAwardData.MotiveID > 0 then
          HighestMotiveRare = math.max(HighestMotiveRare, Rare)
        end
      end
    end
  end
  return {
    IsSingle = ItemCount == self.ParentSubModule.SubModuleConfig.EDrawCountType.Single,
    DrawCount = ItemCount,
    HighestRare = HighestRare,
    HighestMotiveRare = HighestMotiveRare,
    HasSSR = HighestRare >= self.ParentSubModule.SubModuleConfig.EItemLevelType.SSR,
    GachaResultSource = GachaResultSource or 0
  }
end

function s_CSM_GR_GachaResult:_SelectCurrentCeremonySystem()
  self:_ClearCurrentCeremony()
  local SMC = self.ParentSubModule.SubModuleConfig
  local Mode = SMC.EnmGachaCeremonyMode.Video
  local GMOverride = SMC.EnmGachaCeremonyGMOverride.FollowConfig
  GMOverride = _SP.GMSystem and _SP.GMSystem.GetGachaCeremonyModeOverride and tonumber(_SP.GMSystem:GetGachaCeremonyModeOverride()) or GMOverride
  if GMOverride == SMC.EnmGachaCeremonyGMOverride.ForceScenario then
    Mode = SMC.EnmGachaCeremonyMode.Scenario
  elseif GMOverride ~= SMC.EnmGachaCeremonyGMOverride.ForceVideo then
    local Config = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_GachaConstConfig)
    if tonumber(Config and Config.CeremonyMode) == SMC.EnmGachaCeremonyMode.Scenario then
      Mode = SMC.EnmGachaCeremonyMode.Scenario
    end
  end
  self.CurrentCeremonyMode = Mode
  if Mode == SMC.EnmGachaCeremonyMode.Scenario then
    self.CurrentCeremonySystem = self.ParentSubModule:GetGachaScenarioCeremonySystem()
  else
    self.CurrentCeremonySystem = self.ParentSubModule:GetGachaVideoCeremonySystem()
  end
  self.bCeremonyFinished = false
  _SP.Logger.LogFormat("[GaCha] s_CSM_GR_GachaResult select ceremony mode=%d gmOverride=%d", Mode, GMOverride)
end

function s_CSM_GR_GachaResult:_ClearCurrentCeremony()
  if self.CurrentCeremonySystem and self.CurrentCeremonySystem.ClearCeremony then
    self.CurrentCeremonySystem:ClearCeremony()
  end
  self.CurrentCeremonySystem = nil
  self.CurrentCeremonyMode = nil
  self.CeremonyContext = nil
  self.bCeremonyFinished = false
end

function s_CSM_GR_GachaResult:InitGachaResultConfigs()
  local C_GachaConstConfig = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_GachaConstConfig)
  if not C_GachaConstConfig then
    _SP.Logger.LogCfgError("C_GachaConstConfig", nil, nil, "s_CSM_GR_GachaResult:InitGachaResultConfigs C_GachaConstConfig is nil")
    return
  end
  local NeedShowAllItemList = tonumber(C_GachaConstConfig.NeedShowAllItemList) or 0
  self.bNeedShowAllItemList = NeedShowAllItemList >= 1
end

function s_CSM_GR_GachaResult:InitItemTypeSortOrder()
  self.ItemTypeSortOrder = {
    [_SP.DataManager.DataEnumTypeConfig.ItemType.CharacterCard] = 5,
    [_SP.DataManager.DataEnumTypeConfig.ItemType.Constellation] = 4,
    [_SP.DataManager.DataEnumTypeConfig.ItemType.Motive] = 3
  }
end

function s_CSM_GR_GachaResult:_ClearData()
  self:_ClearResultListIconPreload()
  self.GachaHighestRare = 0
  self.GachaHighestMotiveRare = 0
  self.GachaResultSource = 0
  self.GachaResultItemList = {}
  self.CeremonySkipItemList = {}
  self.bWaitingObtainItemsUIClose = false
  self.CurrState = EnmGachaResultState.None
  self.bShowCeremonySkipItems = false
end

function s_CSM_GR_GachaResult:_ClearResultListIconPreload()
  self.ResultListIconGeneration = (self.ResultListIconGeneration or 0) + 1
  self.bWaitingResultListIcons = false
  self.bResultListIconsReady = true
  self.ResultListIconCount = 0
  self.ResultListIconWaitTime = 0
  if self.ResultListIconWaitTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.ResultListIconWaitTickHandle)
    self.ResultListIconWaitTickHandle = nil
  end
  if self.ResultListIconLoader then
    self.ResultListIconLoader:UnInitializeIconLoader()
    self.ResultListIconLoader = nil
  end
end

function s_CSM_GR_GachaResult:_PreloadResultListIcons()
  self:_ClearResultListIconPreload()
  if #self.GachaResultItemList <= 1 then
    return
  end
  local PlayerDetailDataModule = self.ParentSubModule:GetOtherSubModule("PlayerDetailDataModule")
  if not PlayerDetailDataModule then
    _SP.Logger.LogError("[GaCha] ResultList icon preload: PlayerDetailDataModule is nil")
    return
  end
  local IconPaths = {}
  local AddedPaths = {}
  for _, AwardData in ipairs(self.GachaResultItemList) do
    if (AwardData.CharacterID or 0) > 0 then
      AddResultListIconPath(IconPaths, AddedPaths, PlayerDetailDataModule:GetCharacterPortraitImgPathFromTable(AwardData.CharacterID))
    elseif (AwardData.MotiveID or 0) > 0 then
      AddResultListIconPath(IconPaths, AddedPaths, PlayerDetailDataModule:GetMotivePortraitPathByTableID(AwardData.MotiveID))
      AddResultListIconPath(IconPaths, AddedPaths, PlayerDetailDataModule:GetMotiveSurfacePathByTableID(AwardData.MotiveID))
    end
  end
  if 0 == #IconPaths then
    return
  end
  self.ResultListIconLoader = _SP.UIManager:CreateIconLoader("GachaResultListPreload")
  self.ResultListIconCount = #IconPaths
  self.bResultListIconsReady = false
  local Handle = self.ResultListIconLoader:LoadIconList(IconPaths, self, self._OnResultListIconsLoaded, self.ResultListIconGeneration)
  if not Handle or Handle <= 0 then
    _SP.Logger.LogWarn("[GaCha] ResultList icon preload could not start; use original display flow")
    self.bResultListIconsReady = true
  end
end

function s_CSM_GR_GachaResult:_OnResultListIconsLoaded(Textures, Generation)
  if Generation ~= self.ResultListIconGeneration then
    return
  end
  if not Textures or #Textures < self.ResultListIconCount then
    _SP.Logger.LogWarn("[GaCha] ResultList icon preload incomplete; use original display flow")
  end
  self:_FinishResultListIconWait()
end

function s_CSM_GR_GachaResult:_FinishResultListIconWait()
  self.bResultListIconsReady = true
  if self.ResultListIconWaitTickHandle then
    _SP.LuaCoreTicker:UnRegisterLuaCoreTick(self.ResultListIconWaitTickHandle)
    self.ResultListIconWaitTickHandle = nil
  end
  local bWasWaiting = self.bWaitingResultListIcons
  self.bWaitingResultListIcons = false
  if bWasWaiting and self.CurrState == EnmGachaResultState.ShowGachaCharacterMotiveList then
    self:_OnShowGachaCharacterMotiveList()
  end
end

function s_CSM_GR_GachaResult:_OnResultListIconWaitTick(DeltaTime)
  self.ResultListIconWaitTime = self.ResultListIconWaitTime + DeltaTime
  if self.CurrState ~= EnmGachaResultState.ShowGachaCharacterMotiveList or self.ResultListIconWaitTime >= ResultListIconWaitTimeout then
    _SP.Logger.LogWarn("[GaCha] ResultList icon wait ended, State=%s, Seconds=%s", tostring(self.CurrState), tostring(self.ResultListIconWaitTime))
    self:_FinishResultListIconWait()
  end
end

function s_CSM_GR_GachaResult:_BuildCeremonySkipItemList()
  local ResultItemList = {}
  local ObtainRareItemsPopupModule = self.ParentSubModule:GetOtherSubModule("ObtainRareItemsPopup")
  if not ObtainRareItemsPopupModule then
    _SP.Logger.LogError("[GaCha] s_CSM_GR_GachaResult:_BuildCeremonySkipItemList: ObtainRareItemsPopupModule is nil")
  end
  local ItemRare = _SP.DataManager.DataEnumTypeConfig.ItemRare
  for _, PreciousAwardData in ipairs(self.GachaResultItemList) do
    local Rare = tonumber(PreciousAwardData.Rare) or 0
    local bKeepDisplay = Rare >= ItemRare.Gold
    if not bKeepDisplay and (Rare == ItemRare.Blue or Rare == ItemRare.Purple) and ObtainRareItemsPopupModule then
      bKeepDisplay = ObtainRareItemsPopupModule:GetObtainRareItemPerformPolicy(PreciousAwardData)
    end
    if bKeepDisplay then
      ResultItemList[#ResultItemList + 1] = _SP.DeepCopyTable(PreciousAwardData, {})
    end
  end
  return ResultItemList
end

function s_CSM_GR_GachaResult:_PreloadObtainRareItemsSequence()
  self.ObtainRareItemsSystem = self.ParentSubModule:GetOtherSubModule("ObtainRareItemsPopup"):GetRareItemsSystem()
  if not self.ObtainRareItemsSystem then
    _SP.Logger.LogWarn("[GaCha] s_CSM_GR_GachaResult:_PreloadObtainRareItemsSequence: Cant find RareItemsSystem! RareItemsSystem is nil")
  else
    self.ObtainRareItemsSystem:StartPreloadSequences(self.GachaResultItemList)
  end
end

function s_CSM_GR_GachaResult:_GetItemTypeSortOrder(ItemType)
  return self.ItemTypeSortOrder[ItemType] or 0
end

function s_CSM_GR_GachaResult:_ProcessGachaResultData()
  if not self.GachaResultItemList or _SP.SPUtil.CountTableNum(self.GachaResultItemList) <= 0 then
    _SP.Logger.LogError("[GaCha] s_CSM_GR_GachaResult:_ProcessGachaResultData: GachaResultItemList is nil or empty")
    return
  end
  local PlayerDetailDataModule = self:GetOtherSubModule("PlayerDetailDataModule")
  if not PlayerDetailDataModule then
    _SP.Logger.LogWarn("[GaCha] s_CSM_GR_GachaResult:_ProcessGachaResultData: PlayerDetailDataModule is nil")
    return
  end
  local ItemTableReader = self.ParentSubModule:GetOtherSubModule("ItemTableReader")
  if not ItemTableReader then
    _SP.Logger.LogWarn("[GaCha] s_CSM_GR_GachaResult:_ProcessGachaResultData: ItemTableReader is nil")
    return
  end
  local CharacterItemIDMap = {}
  local ItemIDNumMap = {}
  local AllItemDataList = {}
  for _, AwardItemData in ipairs(self.GachaResultItemList) do
    local PreciousAwardData = AwardItemData
    if PreciousAwardData.ItemID > 0 then
      local ItemData = ItemTableReader:GetItemInfoById(PreciousAwardData.ItemID)
      if ItemData then
        local GachaResultItemData = {
          ItemID = PreciousAwardData.ItemID,
          Count = 1,
          ItemType = ItemData.ItemType,
          Rare = PreciousAwardData.Rare,
          SortOrder = self:_GetItemTypeSortOrder(ItemData.ItemType)
        }
        if AwardItemData.CharacterID > 0 and not CharacterItemIDMap[AwardItemData.CharacterID] then
          CharacterItemIDMap[AwardItemData.CharacterID] = true
          if AwardItemData.IsNew then
            AllItemDataList[#AllItemDataList + 1] = GachaResultItemData
          end
        elseif AwardItemData.MotiveID > 0 then
          AllItemDataList[#AllItemDataList + 1] = GachaResultItemData
        end
      else
        _SP.Logger.LogError("[GaCha] s_CSM_GR_GachaResult:_ProcessGachaResultData: ItemData is nil for itemID = %d", PreciousAwardData.ItemID)
      end
      if PreciousAwardData.ConvertAwardList and #PreciousAwardData.ConvertAwardList > 0 then
        for _, ConvertAwardData in ipairs(PreciousAwardData.ConvertAwardList) do
          local ItemID = ConvertAwardData.ItemID
          local Count = ConvertAwardData.Count
          if ItemID > 0 and Count > 0 then
            if ItemIDNumMap[ItemID] then
              ItemIDNumMap[ItemID] = ItemIDNumMap[ItemID] + Count
            else
              ItemIDNumMap[ItemID] = Count
            end
          else
            _SP.Logger.LogWarn("[GaCha] s_CSM_GR_GachaResult:_ProcessGachaResultData: ItemID or Count is invalid for ItemID = %d, Count = %d", ItemID, Count)
          end
        end
      end
      if PreciousAwardData.ExtraAwardList and #PreciousAwardData.ExtraAwardList > 0 then
        for _, ExtraAwardData in ipairs(PreciousAwardData.ExtraAwardList) do
          local ItemID = ExtraAwardData.ItemID
          local Count = ExtraAwardData.Count
          if ItemID > 0 and Count > 0 then
            if ItemIDNumMap[ItemID] then
              ItemIDNumMap[ItemID] = ItemIDNumMap[ItemID] + Count
            else
              ItemIDNumMap[ItemID] = Count
            end
          else
            _SP.Logger.LogWarn("[GaCha] s_CSM_GR_GachaResult:_ProcessGachaResultData: ItemID or Count is invalid for ItemID = %d, Count = %d", ItemID, Count)
          end
        end
      end
    end
  end
  for ItemID, Count in pairs(ItemIDNumMap) do
    local ItemData = ItemTableReader:GetItemInfoById(ItemID)
    if ItemData then
      local GachaResultItemData = {
        ItemID = ItemID,
        Count = Count,
        ItemType = ItemData.ItemType,
        Rare = ItemData.Rare,
        SortOrder = self:_GetItemTypeSortOrder(ItemData.ItemType)
      }
      AllItemDataList[#AllItemDataList + 1] = GachaResultItemData
    else
      _SP.Logger.LogWarn("[GaCha] s_CSM_GR_GachaResult:_ProcessGachaResultData: ItemData is nil for ItemID = %d", ItemID)
    end
  end
  table.sort(AllItemDataList, function(A, B)
    if not A or not B then
      return false
    end
    if A.SortOrder ~= B.SortOrder then
      return A.SortOrder > B.SortOrder
    elseif A.Rare ~= B.Rare then
      return A.Rare > B.Rare
    else
      return A.ItemID < B.ItemID
    end
  end)
  return AllItemDataList
end

function s_CSM_GR_GachaResult:OnRecvGachaResultItemList(GachaResultItemList, GachaResultSource)
  if GachaResultSource ~= _SP.MsgEnum.EnmItemReason.ENM_ITEM_CHANGE_GACHA_REWARD then
    _SP.Logger.LogFormat("[GaCha] s_CSM_GR_GachaResult:OnPreciousAwardShow: GachaResultSource:%d is not GachaResult", GachaResultSource)
    return
  end
  if not GachaResultItemList or _SP.SPUtil.CountTableNum(GachaResultItemList) <= 0 then
    _SP.Logger.LogWarn("[GaCha] s_CSM_GR_GachaResult:OnPreciousAwardShow: PreciousAwardShowDataList is nil or empty")
    return
  end
  self.GachaHighestRare = 0
  self.GachaHighestMotiveRare = 0
  self.GachaResultSource = GachaResultSource
  self.GachaResultItemList = {}
  self.bShowCeremonySkipItems = false
  self.CeremonySkipItemList = {}
  for _, PreciousAwardShowData in ipairs(GachaResultItemList) do
    if PreciousAwardShowData.SystemFunctionGroup == "GachaResult" then
      for _, PreciousAwardData in ipairs(PreciousAwardShowData.AwardList) do
        if PreciousAwardData.Rare > self.GachaHighestRare then
          self.GachaHighestRare = PreciousAwardData.Rare
        end
        if PreciousAwardData.MotiveID and PreciousAwardData.MotiveID > 0 and PreciousAwardData.Rare > self.GachaHighestMotiveRare then
          self.GachaHighestMotiveRare = PreciousAwardData.Rare
        end
        self.GachaResultItemList[#self.GachaResultItemList + 1] = _SP.DeepCopyTable(PreciousAwardData, {})
      end
    end
  end
  self.CeremonyContext = {
    IsSingle = #self.GachaResultItemList == self.ParentSubModule.SubModuleConfig.EDrawCountType.Single,
    DrawCount = #self.GachaResultItemList,
    HighestRare = self.GachaHighestRare,
    HighestMotiveRare = self.GachaHighestMotiveRare,
    HasSSR = self.GachaHighestRare >= self.ParentSubModule.SubModuleConfig.EItemLevelType.SSR,
    GachaResultSource = self.GachaResultSource
  }
  self:_PreloadResultListIcons()
  self:_OnStartPerformGacha()
end

function s_CSM_GR_GachaResult:_SetGachaResultState(State)
  if self.CurrState == State then
    return
  end
  _SP.Logger.LogFormat("[GaCha] s_CSM_GR_GachaResult:_SetGachaResultState: GachaResultState:%d", self.CurrState)
  self.CurrState = State
  self:_HandleGachaResultState()
end

function s_CSM_GR_GachaResult:_HandleGachaResultState()
  if self.CurrState == EnmGachaResultState.PerformGachaCeremony then
    self:_OnStartPerformGachaCeremony()
  elseif self.CurrState == EnmGachaResultState.PerformGachaResult then
    self:_OnStartPerformGachaResult()
  elseif self.CurrState == EnmGachaResultState.ShowGachaCharacterMotiveList then
    self:_OnShowGachaCharacterMotiveList()
  elseif self.CurrState == EnmGachaResultState.ShowGachaAllItemList then
    self:_OnShowGachaAllItemList()
  elseif self.CurrState == EnmGachaResultState.EndPerformGacha then
    self:_OnEndPerformGacha()
  end
end

function s_CSM_GR_GachaResult:_OnStartPerformGacha()
  _SP.Logger.LogFormat("[GaCha] s_CSM_GR_GachaResult:_OnStartPerformGacha: GachaResultState:%d", self.CurrState)
  self:_SetGachaResultState(EnmGachaResultState.PerformGachaCeremony)
  self.OnStartPerformGachaDelegate:Broadcast()
  self:_NotifyGachaUIPerformState(true)
  self:_PreloadObtainRareItemsSequence()
end

function s_CSM_GR_GachaResult:_OnEndPerformGacha()
  _SP.Logger.LogFormat("[GaCha] s_CSM_GR_GachaResult:_OnEndPerformGacha: GachaResultState:%d", self.CurrState)
  self:_SetGachaResultState(EnmGachaResultState.EndPerformGacha)
  self.OnEndPerformGachaDelegate:Broadcast()
  self:_NotifyGachaUIPerformState(false)
  self:_SetPoolBackgroundPaused(false, "EndPerformGacha")
  self:TryExitSystem()
end

function s_CSM_GR_GachaResult:_OnFirstScenarioStarted()
  self:_SetPoolBackgroundPaused(true, "ScenarioStart")
end

function s_CSM_GR_GachaResult:_SetPoolBackgroundPaused(bPaused, Reason)
  local GachaUIModule = self.ParentSubModule:GetOtherSubModule("GachaUI")
  if GachaUIModule then
    GachaUIModule:SetPoolBackgroundPaused(bPaused, Reason)
  end
end

function s_CSM_GR_GachaResult:_NotifyGachaUIPerformState(bStart)
  local GachaUIModule = self.ParentSubModule:GetOtherSubModule("GachaUI")
  if not GachaUIModule then
    _SP.Logger.LogWarn("[GaCha] s_CSM_GR_GachaResult:_NotifyGachaUIPerformState GachaUIModule not found")
    return
  end
  if bStart then
    local bIsScenarioCeremony = self.CurrentCeremonyMode == self.ParentSubModule.SubModuleConfig.EnmGachaCeremonyMode.Scenario
    GachaUIModule:OnStartPerformGacha(bIsScenarioCeremony)
  else
    GachaUIModule:OnEndPerformGacha()
  end
end

function s_CSM_GR_GachaResult:_OnStartPerformGachaCeremony()
  _SP.Logger.LogFormat("[GaCha] s_CSM_GR_GachaResult:_OnStartPerformGachaCeremony: GachaResultState:%d", self.CurrState)
  if not self.CurrentCeremonySystem then
    _SP.Logger.LogError("[GaCha] s_CSM_GR_GachaResult:_OnStartPerformGachaCeremony CurrentCeremonySystem is nil")
    self:OnCeremonyFinished(false)
    return
  end
  self.CurrentCeremonySystem:StartCeremony(self.CeremonyContext)
end

function s_CSM_GR_GachaResult:_OnEndPerformGachaCeremony(bSkip)
  bSkip = bSkip or false
  _SP.Logger.LogFormat("[GaCha] s_CSM_GR_GachaResult:_OnEndPerformGachaCeremony: GachaResultState:%d bSkip:%s", self.CurrState, tostring(bSkip))
  if bSkip then
    if self:IsSingleGacha() then
      self.bShowCeremonySkipItems = false
      self:_SetGachaResultState(EnmGachaResultState.PerformGachaResult)
    else
      self.CeremonySkipItemList = self:_BuildCeremonySkipItemList()
      if #self.CeremonySkipItemList > 0 then
        self.bShowCeremonySkipItems = true
        self:_SetGachaResultState(EnmGachaResultState.PerformGachaResult)
      else
        self.bShowCeremonySkipItems = false
        self:_OnEndPerformGachaResult()
      end
    end
  else
    self.bShowCeremonySkipItems = false
    self:_SetGachaResultState(EnmGachaResultState.PerformGachaResult)
  end
end

function s_CSM_GR_GachaResult:_OnStartPerformGachaResult()
  _SP.Logger.LogFormat("[GaCha] s_CSM_GR_GachaResult:_OnStartPerformGachaResult: GachaResultState:%d", self.CurrState)
  self:_OnGachaResultPopupShow()
end

function s_CSM_GR_GachaResult:_OnGachaResultPopupShow(OutParams)
  _SP.Logger.LogFormat("[GaCha] s_CSM_GR_GachaResult:_OnGachaResultPopupShow: GachaResultState:%d, GachaResultSource:%d", self.CurrState, self.GachaResultSource)
  if OutParams then
    OutParams.SwitchGroupName = "ObtainRareItemsPopup"
  end
  local SystemFunctionController = self:GetOtherSubModule("SystemFunctionController")
  if not SystemFunctionController then
    _SP.Logger.LogError("[GaCha] s_CSM_GR_GachaResult:_OnGachaResultPopupShow: Cant find SystemFunctionController! SystemFunctionController is nil")
    return
  end
  local ActiveParams = {
    RareItemList = self.bShowCeremonySkipItems and self.CeremonySkipItemList or self.GachaResultItemList,
    RareItemSource = self.GachaResultSource
  }
  SystemFunctionController:SwitchGroupBySystemLogic("ObtainRareItemsPopup", ActiveParams, "RareItemsPopup")
end

function s_CSM_GR_GachaResult:_OnEndShowRareItems(RareItemSource)
  if RareItemSource ~= self.GachaResultSource then
    _SP.Logger.LogFormat("[GaCha] s_CSM_GR_GachaResult:_OnEndShowRareItems: RareItemSource:%d is not GachaResultSource:%d", RareItemSource, self.GachaResultSource)
    return
  end
  _SP.Logger.LogFormat("[GaCha] s_CSM_GR_GachaResult:_OnEndShowRareItems: GachaResultState:%d RareItemSource:%d", self.CurrState, RareItemSource)
  self:_OnEndPerformGachaResult()
end

function s_CSM_GR_GachaResult:_OnEndPerformGachaResult()
  _SP.Logger.LogFormat("[GaCha] s_CSM_GR_GachaResult:_OnEndPerformGachaResult: GachaResultState:%d", self.CurrState)
  self:_SetGachaResultState(EnmGachaResultState.ShowGachaCharacterMotiveList)
end

function s_CSM_GR_GachaResult:_OnShowGachaCharacterMotiveList()
  _SP.Logger.LogFormat("[GaCha] s_CSM_GR_GachaResult:_OnShowGachaCharacterMotiveList: GachaResultState:%d, IsSingleGacha:%s", self.CurrState, tostring(self:IsSingleGacha()))
  if self:IsSingleGacha() then
    self:_OnHiddenGachaCharacterMotiveList()
  else
    if self.bResultListIconsReady == false then
      if not self.bWaitingResultListIcons then
        self.bWaitingResultListIcons = true
        self.ResultListIconWaitTime = 0
        self.ResultListIconWaitTickHandle = _SP.LuaCoreTicker:RegisterLuaCoreTick(self, self._OnResultListIconWaitTick)
        _SP.Logger.LogFormat("[GaCha] ResultList waiting for portrait preload")
      end
      return
    end
    self.ViewModel:OpenWidget("UMG_GachaUI_ResultList_New")
  end
end

function s_CSM_GR_GachaResult:_OnHiddenGachaCharacterMotiveList()
  _SP.Logger.LogFormat("[GaCha] s_CSM_GR_GachaResult:_OnHiddenGachaCharacterMotiveList: GachaResultState:%d", self.CurrState)
  if self.bNeedShowAllItemList then
    self:_SetGachaResultState(EnmGachaResultState.ShowGachaAllItemList)
  else
    self:_SetGachaResultState(EnmGachaResultState.EndPerformGacha)
  end
end

function s_CSM_GR_GachaResult:_OnShowGachaAllItemList()
  _SP.Logger.LogFormat("[GaCha] s_CSM_GR_GachaResult:_OnShowGachaAllItemList: GachaResultState:%d", self.CurrState)
  local AllItemDataList = self:_ProcessGachaResultData()
  if not AllItemDataList then
    _SP.Logger.LogError("[GaCha] s_CSM_GR_GachaResult:_OnShowGachaAllItemList: AllItemDataList is nil")
    self:_OnHiddenGachaAllItemList()
    return
  end
  self.ObtainItemDataList = {}
  for _, GachaResultItemData in ipairs(AllItemDataList) do
    local ObtainItemData = {
      id = GachaResultItemData.ItemID,
      num = GachaResultItemData.Count,
      Rare = GachaResultItemData.Rare,
      SortOrder = GachaResultItemData.SortOrder
    }
    self.ObtainItemDataList[#self.ObtainItemDataList + 1] = ObtainItemData
  end
  self:_OnGachaAllItemListPopupShow()
end

function s_CSM_GR_GachaResult:_OnGachaAllItemListPopupShow(OutParams)
  _SP.Logger.LogFormat("[GaCha] s_CSM_GR_GachaResult:_OnGachaAllItemListPopupShow: GachaResultState:%d", self.CurrState)
  if OutParams then
    OutParams.SwitchGroupName = "ObtainItemsPopup"
  end
  local SystemFunctionController = self:GetOtherSubModule("SystemFunctionController")
  if not SystemFunctionController then
    _SP.Logger.LogError("[GaCha] s_CSM_GR_GachaResult:_OnGachaAllItemListPopupShow: Cant find SystemFunctionController! SystemFunctionController is nil")
    self:_OnHiddenGachaAllItemList()
    return
  end
  self.bWaitingObtainItemsUIClose = true
  SystemFunctionController:SwitchGroupBySystemLogic("ObtainItemsPopup", self.ObtainItemDataList, "ObtainItemsUI")
end

function s_CSM_GR_GachaResult:_OnHiddenGachaAllItemList()
  if self.bWaitingObtainItemsUIClose then
    self.bWaitingObtainItemsUIClose = false
  end
  _SP.Logger.LogFormat("[GaCha] s_CSM_GR_GachaResult:_OnHiddenGachaAllItemList: GachaResultState:%d", self.CurrState)
  self:_SetGachaResultState(EnmGachaResultState.EndPerformGacha)
end

function s_CSM_GR_GachaResult:RegisterOnStartPerformGachaDelegate(LuaObject, Callback, ...)
  return self.OnStartPerformGachaDelegate:Register(LuaObject, Callback, ...)
end

function s_CSM_GR_GachaResult:UnRegisterOnStartPerformGachaDelegate(BindID)
  self.OnStartPerformGachaDelegate:UnRegister(BindID)
end

function s_CSM_GR_GachaResult:RegisterOnEndPerformGachaDelegate(LuaObject, Callback, ...)
  return self.OnEndPerformGachaDelegate:Register(LuaObject, Callback, ...)
end

function s_CSM_GR_GachaResult:UnRegisterOnEndPerformGachaDelegate(BindID)
  self.OnEndPerformGachaDelegate:UnRegister(BindID)
end

function s_CSM_GR_GachaResult:GetGachaResultItemList()
  return _SP.DeepCopyTable(self.GachaResultItemList, {})
end

function s_CSM_GR_GachaResult:GetGachaHighestRare()
  return self.GachaHighestRare
end

function s_CSM_GR_GachaResult:GetGachaHighestMotiveRare()
  return self.GachaHighestMotiveRare
end

function s_CSM_GR_GachaResult:IsNeedShowAllItemList()
  return self.bNeedShowAllItemList
end

function s_CSM_GR_GachaResult:GetGachaResultState()
  return self.CurrState
end

function s_CSM_GR_GachaResult:OnCeremonyFinished(bSkip)
  if self.bCeremonyFinished or self.CurrState ~= EnmGachaResultState.PerformGachaCeremony then
    return
  end
  self.bCeremonyFinished = true
  self:HideSpecialTopSkipUI()
  _SP.Logger.LogFormat("[GaCha] s_CSM_GR_GachaResult:OnCeremonyFinished: GachaResultState:%d bSkip:%s", self.CurrState, tostring(bSkip))
  self:_ApplyAwardMusicPreset()
  self:_OnEndPerformGachaCeremony(bSkip)
end

function s_CSM_GR_GachaResult:_ApplyAwardMusicPreset()
  local EItemLevelType = self.ParentSubModule.SubModuleConfig.EItemLevelType
  local PresetName = (self.GachaHighestMotiveRare or 0) >= EItemLevelType.SSR and "AwardUpWeapon" or "AwardCommon"
  _SP.Logger.LogFormat("[GaCha] s_CSM_GR_GachaResult:_ApplyAwardMusicPreset HighestMotiveRare:%s Preset:%s", tostring(self.GachaHighestMotiveRare), PresetName)
  _SP.UIAudioManager:UsePreset("UMG_GachaUI_Main", PresetName)
end

function s_CSM_GR_GachaResult:OnHiddenGachaCharacterMotiveList()
  _SP.Logger.LogFormat("[GaCha] s_CSM_GR_GachaResult:OnHiddenGachaCharacterMotiveList: GachaResultState:%d", self.CurrState)
  self.ViewModel:CloseWidget("UMG_GachaUI_ResultList_New")
  self:_OnHiddenGachaCharacterMotiveList()
end

function s_CSM_GR_GachaResult:IsSingleGacha()
  local TempLen = #self.GachaResultItemList
  if not _SP.SPUtil.TableContains(self.ParentSubModule.SubModuleConfig.EDrawCountType, TempLen) then
    _SP.Logger.LogError("s_CSM_GR_GachaResult:IsSingleGacha: Invalid GachaResultItemList Length = %s", tostring(TempLen))
    return false
  end
  local IsSingle = TempLen == self.ParentSubModule.SubModuleConfig.EDrawCountType.Single
  return IsSingle
end

function s_CSM_GR_GachaResult:IsMultiGacha()
  return not self:IsSingleGacha()
end

return s_CSM_GR_GachaResult
