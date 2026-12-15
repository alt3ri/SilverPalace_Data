local s_CSM_WPEUI_WantedPosterEnterUI = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_CSM_WPEUI_WantedPosterEnterUI:OnConstruct(waitingList)
end

function s_CSM_WPEUI_WantedPosterEnterUI:OnInitialize(waitingList)
  self.CurWantedPosterID = 0
  self.EntryID = nil
  self.SelectIdx = 0
  self.WPInfo = {}
  self.AsyLoadAssetDelegateIdTab = {}
  self.AudioIdTab = {14033}
  for _, audioId in pairs(self.AudioIdTab) do
    _SP.AudioUtil.LoadAudioEventAssetAsync(audioId)
  end
  self.WantedPosterEnterModule = self:GetOtherSubModule("WantedPosterEnter")
  self:InitSystemFunctionControllerHandle()
end

function s_CSM_WPEUI_WantedPosterEnterUI:OnUnInitialize()
  self:UnInitSystemFunctionControllerHandle()
  for _, audioId in pairs(self.AudioIdTab) do
    _SP.AudioUtil.ReleaseAudioEventAsset(audioId)
  end
end

function s_CSM_WPEUI_WantedPosterEnterUI:OnInitializeNetworkData(waitingList)
  if self.AsyLoadAssetDelegateIdTab ~= nil then
    for _, v in pairs(self.AsyLoadAssetDelegateIdTab) do
      _SP.LoadManager:ReleaseLoadHandle(v)
    end
  end
end

function s_CSM_WPEUI_WantedPosterEnterUI:OnActive()
end

function s_CSM_WPEUI_WantedPosterEnterUI:OnClear(waitingList)
end

function s_CSM_WPEUI_WantedPosterEnterUI:InitSystemFunctionControllerHandle()
  self.HandleProxy = self.ParentSubModule:InitializeSubSystemFunctionHandle(self, {
    SystemFunctionType = _SP.SystemFunctionController.Config.SystemFunctionType.WantedPosterEnterUI,
    AudioID = 0
  })
end

function s_CSM_WPEUI_WantedPosterEnterUI:UnInitSystemFunctionControllerHandle()
end

function s_CSM_WPEUI_WantedPosterEnterUI:Exit()
  if self.HandleProxy ~= nil then
    self.HandleProxy:TryExitSystem()
    self.HandleProxy = nil
  end
end

function s_CSM_WPEUI_WantedPosterEnterUI:OnSystemFunctionActive(Params)
  if self.GuideParams then
    self.GuideParams = nil
    return
  end
  self.GuideParams = nil ~= Params.ObserverParams and Params.ObserverParams.Guide_Highlight or nil
  if self.GuideParams then
    return
  end
  self.EntryID = nil
  if Params.ActiveParams.WantedPosterEnterUI then
    self.EntryID = Params.ActiveParams.WantedPosterEnterUI.EntryID or 10102
  end
  if nil ~= self.WantedPosterEnterModule and not self.WantedPosterEnterModule:IsDataReady() then
    _SP.Logger.LogWarn("s_CSM_WPEUI_WantedPosterEnterUI:OnSystemFunctionActive WantedPosterEnter Data invalid")
    self:Exit()
    return
  end
  self:OpenWPEnterUI()
end

function s_CSM_WPEUI_WantedPosterEnterUI:OnGuideAction(ActionName)
  if self.GuideParams == nil or self.GuideParams.Params[1] ~= ActionName then
    return
  end
  self.GuideParams.Callback()
end

function s_CSM_WPEUI_WantedPosterEnterUI:OnSystemFunctionDeActive(Params)
  if Params.SwitcherHandle and Params.SwitcherHandle:IsSwitcherParamsValuable() and self.WPInfo[self.SelectIdx] then
    Params.SwitcherHandle:SetSwitcherParams(_SP.SystemFunctionController.Config.SystemFunctionType.WantedPosterEnterUI, {
      EntryID = self.WPInfo[self.SelectIdx].EntryID
    })
  end
  self.ViewModel:CloseWidget("UMG_BW_WPUI_Outsiders_Main")
end

function s_CSM_WPEUI_WantedPosterEnterUI:OnSystemFunctionLoad(Params, WaitingList)
  if self.WantedPosterEnterModule ~= nil then
    self.WantedPosterEnterModule:InitNetworkData(Params.LoadParams.WantedPosterEnterUI.Group, WaitingList)
  end
end

function s_CSM_WPEUI_WantedPosterEnterUI:OnSystemFunctionUnLoad(Params, WaitingList)
end

function s_CSM_WPEUI_WantedPosterEnterUI:InitWPData()
  local EntryData = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WantedPosterEntryTable, self.EntryID)
  if not EntryData then
    _SP.Logger.LogCfgError("P_WantedPosterEntryTable", self.EntryID, nil, "s_CSM_WPE_WantedPosterEnter:InitWPData: P_WantedPosterEntryTable not found self.EntryID:%q", self.EntryID)
    return
  end
  self.CurWantedPosterID = EntryData.WantedPosterID
  local WPETable = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_WantedPosterEntryTable)
  if not WPETable then
    _SP.Logger.LogCfgError("P_WantedPosterEntryTable", nil, nil, "s_CSM_WPE_WantedPosterEnter:InitWPTypeData: P_WantedPosterEntryTable not found")
    return
  end
  for _EntryID, WPEntry in pairs(WPETable) do
    if WPEntry.WantedPosterID == self.CurWantedPosterID then
      self.WPInfo[#self.WPInfo + 1] = {
        EntryID = _EntryID,
        Difficulty = WPEntry.Difficulty,
        UnlockCondition = WPEntry.UnlockCondition,
        FirstAwardDisplay = _SP.UIManager.UIFunctionLibrary:GetDropRewardShow(WPEntry.FirstAward),
        UnlockBlessDisplay = WPEntry.UnlockBlessDisplay,
        UnlockRelicDisplay = WPEntry.UnlockRelicDisplay,
        ExpAwardDisplay = WPEntry.ExpAwardDisplay,
        RecommendLevel = WPEntry.RecommendLevel,
        OptionalAwardDisplay = _SP.UIManager.UIFunctionLibrary:GetDropRewardShow(WPEntry.OptionalAward),
        bIsUnlock = self.WantedPosterEnterModule:IsEntryUnlocked(_EntryID),
        FinishCount = self.WantedPosterEnterModule:GetEntryFinishCount(_EntryID),
        NewUnlock = self.WantedPosterEnterModule:IsEntryUnlocked(_EntryID) and 0 == self.WantedPosterEnterModule:GetEntryFinishCount(_EntryID)
      }
    end
  end
  table.sort(self.WPInfo, function(a, b)
    local diffA = a.Difficulty or 0
    local diffB = b.Difficulty or 0
    return diffA < diffB
  end)
end

function s_CSM_WPEUI_WantedPosterEnterUI:GetEntryName()
  local EntryMainInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WantedPosterTable, self.CurWantedPosterID)
  if EntryMainInfo then
    return EntryMainInfo.Name or 1011100001
  end
  return 1011100001
end

function s_CSM_WPEUI_WantedPosterEnterUI:GetNewSubLevelText()
  for i, v in ipairs(self.WPInfo) do
    if v.NewUnlock then
      return self:Trans2Roman(v.Difficulty)
    end
  end
  return -1
end

function s_CSM_WPEUI_WantedPosterEnterUI:IsWPHasNewSub()
  return self.WantedPosterEnterModule:IsWPHasNewSub(self.CurWantedPosterID)
end

function s_CSM_WPEUI_WantedPosterEnterUI:GetHighestLevel()
  if not self.WPInfo or 0 == #self.WPInfo then
    return 1
  end
  local HighestDifficulty = 1
  for i = 1, #self.WPInfo do
    local entry = self.WPInfo[i]
    if self.EntryID ~= nil then
      if entry.EntryID == self.EntryID then
        return entry.Difficulty
      end
    elseif entry.bIsUnlock and HighestDifficulty < entry.Difficulty then
      HighestDifficulty = entry.Difficulty
    end
  end
  return HighestDifficulty
end

function s_CSM_WPEUI_WantedPosterEnterUI:SetSelectIdx(Index)
  self.SelectIdx = Index
end

function s_CSM_WPEUI_WantedPosterEnterUI:SetIconAsync(IconPath, IconObject, ImgWidget, ImgWidgetIconName)
  if not (IconPath and IconObject and ImgWidget) or not ImgWidgetIconName then
    return
  end
  local IconPathHere = IconPath
  self.AsyLoadAssetDelegateIdTab[#self.AsyLoadAssetDelegateIdTab + 1] = _SP.LoadManager:AsyncLoadAsset(IconPathHere, IconObject, self.OnLoadIcon, {ImgWidget, ImgWidgetIconName}, "WantedPosterEnterUI")
end

function s_CSM_WPEUI_WantedPosterEnterUI:OnLoadIcon(DelegateID, IconObject, ImgWidget, ImgWidgetIconName, ErrorCode)
  if nil ~= ErrorCode and ErrorCode ~= _SP.LoadManager.LoadError.Success then
    _SP.Logger.LogError("s_CSM_WPEUI_WantedPosterEnterUI:OnLoadIcon load failed, ImgWidgetIconName=%s, ErrorCode=%s", tostring(ImgWidgetIconName), tostring(ErrorCode))
    return
  end
  if nil == IconObject then
    _SP.Logger.LogError("s_CSM_WPEUI_WantedPosterEnterUI:OnLoadIcon IconObject is nil, ImgWidgetIconName=%s", tostring(ImgWidgetIconName))
    return
  end
  if ImgWidget then
    ImgWidget[ImgWidgetIconName]:SetBrushFromTexture(IconObject)
  end
end

function s_CSM_WPEUI_WantedPosterEnterUI:GetBlessInfo(BlessID)
  local BlessInfo = {}
  BlessInfo.NameID = -1
  BlessInfo.DescID = -1
  BlessInfo.MainIconID = 1
  BlessInfo.SubIconID = 1
  local BlessUIConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_WantedPosterBlessTable, BlessID)
  if BlessUIConfig then
    BlessInfo.NameID = BlessUIConfig.Name
    BlessInfo.DescID = BlessUIConfig.Desc
    BlessInfo.MainIconID = BlessUIConfig.MainIconId
    BlessInfo.SubIconID = BlessUIConfig.SubIconId
  end
  local MainIconConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_BlessMainIconTable, BlessInfo.MainIconID)
  if MainIconConfig then
    BlessInfo.MainIconPath = MainIconConfig.IconPath
  end
  local SubIconConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_BlessSubIconTable, BlessInfo.SubIconID)
  if SubIconConfig then
    BlessInfo.SubIconPath = SubIconConfig.IconPath
  end
  local BlessConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WantedPosterBlessTable, BlessID)
  if BlessConfig then
    BlessInfo.BlessType = BlessConfig.BlessType
  end
  return BlessInfo
end

function s_CSM_WPEUI_WantedPosterEnterUI:GetRelicInfo(ID)
  local RelicInfo = {}
  local RelicA = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WantedPosterRelicTable, ID)
  if RelicA then
    RelicInfo.Quality = RelicA.Quality + 1
  else
    _SP.Logger.LogWarn("s_CSM_WPEUI_WantedPosterEnterUI: GetRelicInfo ID :" .. ID)
  end
  local RelicB = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_WantedPosterRelic, ID)
  if RelicB then
    RelicInfo.IconPath = RelicB.IconPath
  end
  return RelicInfo
end

function s_CSM_WPEUI_WantedPosterEnterUI:AnalysisReward(InAwardList)
  local AwardList = {}
  for _, AwardInfo in pairs(InAwardList) do
    local Array = _SP.SPUtil.split(tostring(AwardInfo), "=")
    local AwardInfo = {}
    AwardInfo.ItemID = Array[1] or 1
    AwardInfo.Num = Array[2] or 1
    AwardList[#AwardList + 1] = AwardInfo
  end
  return AwardList
end

function s_CSM_WPEUI_WantedPosterEnterUI:Trans2Roman(Num)
  if Num <= 0 or Num >= 4000 then
    _SP.Logger.LogWarn("c_UMG_BW_WPUI_Content : Trans2Roman Num is Over Range")
    return "I"
  end
  local RomanNumerals = {
    {1000, "M"},
    {900, "CM"},
    {500, "D"},
    {400, "CD"},
    {100, "C"},
    {90, "XC"},
    {50, "L"},
    {40, "XL"},
    {10, "X"},
    {9, "IX"},
    {5, "V"},
    {4, "IV"},
    {1, "I"}
  }
  local Result = ""
  for _, pair in ipairs(RomanNumerals) do
    local value, symbol = pair[1], pair[2]
    while Num >= value do
      Result = Result .. symbol
      Num = Num - value
    end
  end
  return Result
end

function s_CSM_WPEUI_WantedPosterEnterUI:GetBattlePassDate()
  local BattlePassID = 1001
  local BattlePassModule = self:GetOtherSubModule("BattlePass")
  local DataInfo = {}
  DataInfo.Level = BattlePassModule:GetBattlePassLevel(BattlePassID)
  DataInfo.ClaimLevel = BattlePassModule:GetBattlePassClaimedRewardLevel(BattlePassID)
  DataInfo.CurExp = BattlePassModule:GetBattlePassLevelExp(BattlePassID)
  DataInfo.MaxExp = BattlePassModule:GetBattlePassLevelTotalExp(BattlePassID)
  DataInfo.MaxLevel = BattlePassModule:GetBattlePassMaxLevel(BattlePassID)
  DataInfo.Vis_Grade = DataInfo.Level - DataInfo.ClaimLevel > 0 and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  DataInfo.Vis_MaxLevel = DataInfo.MaxLevel ~= DataInfo.Level and UE.ESlateVisibility.SelfHitTestInvisible or UE.ESlateVisibility.Collapsed
  DataInfo.PromptVis = DataInfo.Level == DataInfo.ClaimLevel and UE.ESlateVisibility.Collapsed or UE.ESlateVisibility.SelfHitTestInvisible
  return DataInfo
end

function s_CSM_WPEUI_WantedPosterEnterUI:GetQualityColorByRewardName(Quality)
  local LinearColor = UE.FLinearColor(1, 1, 1, 1)
  local CurWantedPosterQualityColor = _SP.DataManager.DataEnumTypeConfig.WantedPosterQualityColor.White
  if Quality == _SP.DataManager.DataEnumTypeConfig.WantedPosterQualityType.Negative then
    CurWantedPosterQualityColor = _SP.DataManager.DataEnumTypeConfig.WantedPosterQualityColor.Red
  elseif Quality == _SP.DataManager.DataEnumTypeConfig.WantedPosterQualityType.Blue then
    CurWantedPosterQualityColor = _SP.DataManager.DataEnumTypeConfig.WantedPosterQualityColor.Blue
  elseif Quality == _SP.DataManager.DataEnumTypeConfig.WantedPosterQualityType.Purple then
    CurWantedPosterQualityColor = _SP.DataManager.DataEnumTypeConfig.WantedPosterQualityColor.Purple
  elseif Quality == _SP.DataManager.DataEnumTypeConfig.WantedPosterQualityType.Gold then
    CurWantedPosterQualityColor = _SP.DataManager.DataEnumTypeConfig.WantedPosterQualityColor.Gold
  end
  local WantedPosterQualityColorConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_WantedPosterQualityColorTable, CurWantedPosterQualityColor)
  if WantedPosterQualityColorConfig and WantedPosterQualityColorConfig.Color then
    LinearColor = _SP.UIUtil.HexToFLinearColor(WantedPosterQualityColorConfig.Color .. "FF")
  end
  return LinearColor
end

function s_CSM_WPEUI_WantedPosterEnterUI:OpenWPEnterUI()
  self:InitWPData()
  self.ViewModel:OpenWidget("UMG_BW_WPUI_Outsiders_Main")
end

return s_CSM_WPEUI_WantedPosterEnterUI
