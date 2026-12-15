local s_WP_WPVBB_BlessingBuild = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_WP_WPVBB_BlessingBuild:OnConstruct(waitingList)
  self.AudioIdTab = {14297}
  for _, audioId in pairs(self.AudioIdTab) do
    _SP.AudioUtil.LoadAudioEventAssetAsync(audioId)
  end
end

function s_WP_WPVBB_BlessingBuild:OnInitialize(waitingList)
  self.SwitcherHandle = nil
  self.WidgetName = nil
  self.SelectedLeftTabIndex = -1
  self.LeftTabListLen = 5
  self.LeftTabListData = nil
  self.LeftTabListLayout = {
    0,
    0,
    1,
    0,
    1
  }
  self.SelectedBondIndex = -1
  self.C_BondIcon = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_BondIconTable)
  self.P_WantedPosterBless = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_WantedPosterBlessTable)
  self.P_WantedPosterBlessBond = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_WantedPosterBlessBondTable)
  self.C_WantedPosterBlessBond = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_WantedPosterBlessBondTable)
  self.BlessingModule = self:GetOtherSubModule("Blessing")
  self.BondBlessingDataList = {}
  self.PrevSelectedBondTabIndex = -1
  self.CurrSelectedBondTabIndex = -1
end

function s_WP_WPVBB_BlessingBuild:OnInitializeNetworkData(waitingList)
end

function s_WP_WPVBB_BlessingBuild:OnActive()
end

function s_WP_WPVBB_BlessingBuild:OnClear(waitingList)
end

function s_WP_WPVBB_BlessingBuild:OnUnInitialize()
  for _, audioId in pairs(self.AudioIdTab) do
    _SP.AudioUtil.ReleaseAudioEventAsset(audioId)
  end
end

function s_WP_WPVBB_BlessingBuild:SetSelectedLeftTabIndex(Index)
  self.SelectedLeftTabIndex = Index
end

function s_WP_WPVBB_BlessingBuild:GetSelectedLeftTabIndex()
  return self.SelectedLeftTabIndex
end

function s_WP_WPVBB_BlessingBuild:SetSelectedBondIndex(Index)
  self.SelectedBondIndex = Index
end

function s_WP_WPVBB_BlessingBuild:GetSelectedBondIndex()
  return self.SelectedBondIndex
end

function s_WP_WPVBB_BlessingBuild:GetBondInfo(args)
  local P_WPBlessBond = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_WantedPosterBlessBondTable)
  if not P_WPBlessBond then
    return {}
  end
  local ResultList = {}
  local BondTypeFilter = args and args.BondType or nil
  local C_BondIcon = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_BondIconTable)
  local C_WPBlessBond = self.C_WantedPosterBlessBond
  for _, data in pairs(P_WPBlessBond) do
    local TempBondDict = {}
    if BondTypeFilter and data.BondType == BondTypeFilter then
      _SP.DeepCopyTable(data, TempBondDict)
      TempBondDict.IconPath = C_BondIcon[data.ID].IconPath
      TempBondDict.Name = C_WPBlessBond[data.ID].Name
      TempBondDict.Desc = C_WPBlessBond[data.ID].Desc
      TempBondDict.BlessingIDs = self:GetSortedBlessingIDs(self:GetBond2BlessingInfo(data.ID))
      ResultList[#ResultList + 1] = TempBondDict
    end
  end
  local Order = args and args.Order or nil
  if Order then
    table.sort(ResultList, function(a, b)
      return a.ID < b.ID
    end)
  else
    table.sort(ResultList, function(a, b)
      return a.ID > b.ID
    end)
  end
  return ResultList
end

function s_WP_WPVBB_BlessingBuild:GetBlessInfo(BlessID)
  local BlessInfo = {}
  local BlessUIConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_WantedPosterBlessTable, BlessID)
  if BlessUIConfig then
    BlessInfo.NameID = BlessUIConfig.Name
    BlessInfo.DescID = BlessUIConfig.Desc
    BlessInfo.DescValue = BlessUIConfig.DescValue
    BlessInfo.MainIconID = BlessUIConfig.MainIconId
    BlessInfo.SubIconID = BlessUIConfig.SubIconId
    BlessInfo.BlessingID = BlessID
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
    BlessInfo.Color = self:GetBlessingColor(BlessConfig.BlessType)
    BlessInfo.BondBGPath = self:GetBlessingBondBGPath(BlessConfig.BlessType)
  end
  BlessInfo.Blessing2BondInfo = self:GetBlessing2BondInfo()[BlessID]
  BlessInfo.DescText = _SP.MultiLanguageManager:GetLanguageTransData(BlessInfo.DescID)
  if BlessInfo.DescValue and #BlessInfo.DescValue > 0 then
    BlessInfo.DescText = _SP.LocalizeUtil.FormatText(BlessInfo.DescText, table.unpack(BlessInfo.DescValue))
  end
  return BlessInfo
end

function s_WP_WPVBB_BlessingBuild:GetBond2BlessingInfo(BondID)
  local Bond2BlessingIDs = {}
  local PlayerBlessingInfos = self:GetPlayerBlessingInfo()
  for _, P_WPBlessInfo in pairs(self.P_WantedPosterBless) do
    local BondID2Point = P_WPBlessInfo.Bond or {}
    for _, bond in pairs(BondID2Point) do
      local SplitResult = _SP.SPUtil.split(bond, "=")
      if tonumber(SplitResult[1]) == tonumber(BondID) and _SP.SPUtil.TableContains(PlayerBlessingInfos, P_WPBlessInfo.ID) then
        Bond2BlessingIDs[#Bond2BlessingIDs + 1] = P_WPBlessInfo.ID
      end
    end
  end
  return Bond2BlessingIDs
end

function s_WP_WPVBB_BlessingBuild:GetBlessing2BondInfo()
  local PlayerBlessingInfos = self:GetPlayerBlessingInfo()
  local BlessingID2Bonds = {}
  for key, BlessingID in pairs(PlayerBlessingInfos) do
    local P_WPBlessInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WantedPosterBlessTable, BlessingID)
    local BondID2Point = P_WPBlessInfo.Bond or {}
    local BlessingID2Bond = {}
    for b_Index, bond in pairs(BondID2Point) do
      local SplitResult = _SP.SPUtil.split(bond, "=")
      BlessingID2Bond[#BlessingID2Bond + 1] = tonumber(SplitResult[1])
    end
    BlessingID2Bonds[BlessingID] = BlessingID2Bond
  end
  return BlessingID2Bonds
end

function s_WP_WPVBB_BlessingBuild:GetPlayerBondInfo()
  return self.BlessingModule and self.BlessingModule:GetWPBondInfo() or {}
end

function s_WP_WPVBB_BlessingBuild:GetPlayerBlessingInfo()
  local playerBlessingInfo = {}
  if self.BlessingModule ~= nil then
    playerBlessingInfo = _SP.SPUtil.clone(self.BlessingModule:GetWPBlessInfo())
    return self:GetSortedBlessingIDs(playerBlessingInfo)
  end
  return playerBlessingInfo
end

function s_WP_WPVBB_BlessingBuild:BuildLeftTabListData()
  local Index2Title = {
    [1] = _SP.MultiLanguageManager:GetLanguageTransData(1910000115),
    [2] = _SP.MultiLanguageManager:GetLanguageTransData(1910000116),
    [4] = _SP.MultiLanguageManager:GetLanguageTransData(1910000117)
  }
  local Index2BondType = {
    [3] = _SP.DataManager.DataEnumTypeConfig.BondType.Main,
    [5] = _SP.DataManager.DataEnumTypeConfig.BondType.Deputy
  }
  self.LeftTabListData = {}
  for i = 1, #self.LeftTabListLayout do
    local TabListData = {}
    local Title, BondType = Index2Title[i], Index2BondType[i]
    local BondInfo = self:GetBondInfo({BondType = BondType, Order = true})
    TabListData.Title = Title
    TabListData.BondInfo = BondInfo
    self.LeftTabListData[i] = TabListData
  end
end

function s_WP_WPVBB_BlessingBuild:GetLeftTabListData()
  if self.LeftTabListData == nil then
    self:BuildLeftTabListData()
  end
  return self.LeftTabListData
end

function s_WP_WPVBB_BlessingBuild:GetPaddedString(str, length)
  local CharLen = _SP.SPUtil.GetUtf8StringLength(str) or 0
  local PadLength = math.max(0, length - CharLen)
  local LeftPad = math.floor(PadLength / 2)
  local rightPad = PadLength - LeftPad
  return string.rep(" ", LeftPad) .. str .. string.rep(" ", rightPad)
end

function s_WP_WPVBB_BlessingBuild:GetPaddedBondDesc(bondDesc)
  local MaxLen = -1
  local ResultList = {}
  local SplitList = _SP.SPUtil.split(bondDesc, ",")
  if _SP.SPUtil.CountTableNum(SplitList) > 0 then
    for index, descNo in pairs(SplitList) do
      local descStr = _SP.MultiLanguageManager:GetLanguageTransData(tonumber(descNo))
      local descLen = _SP.SPUtil.GetUtf8StringLength(descStr)
      if MaxLen < descLen then
        MaxLen = descLen
      end
      ResultList[#ResultList + 1] = descStr
    end
    for index, descStr in pairs(ResultList) do
      local resultStr = self:GetPaddedString(descStr, MaxLen)
      ResultList[index] = resultStr
    end
  end
  return table.concat(ResultList, "\n")
end

function s_WP_WPVBB_BlessingBuild:GetSortedBlessingIDs(BlessingIDs)
  table.sort(BlessingIDs, function(BlessingID_1, BlessingID_2)
    local BlessingInfo_1 = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WantedPosterBlessTable, BlessingID_1)
    local BlessingInfo_2 = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WantedPosterBlessTable, BlessingID_2)
    if not BlessingInfo_1 then
      return false
    end
    if not BlessingInfo_2 then
      return true
    end
    local BlessingType_1 = BlessingInfo_1.BlessType
    local BlessingType_2 = BlessingInfo_2.BlessType
    if BlessingType_1 ~= BlessingType_2 then
      return BlessingType_1 > BlessingType_2
    else
      return BlessingID_1 < BlessingID_2
    end
  end)
  return BlessingIDs
end

function s_WP_WPVBB_BlessingBuild:GetBond2BlessingData(BondID)
  local Bond2BlessingData = {}
  local Bond2BlessingIDList = self:GetBond2BlessingInfo(BondID)
  for Index, BlessingID in pairs(Bond2BlessingIDList) do
    local BlessingInfo = self:GetBlessInfo(BlessingID)
    BlessingInfo.BGPath = self:GetBlessingBGPath(BlessingInfo.BlessType)
    Bond2BlessingData[Index] = BlessingInfo
  end
  return Bond2BlessingData
end

function s_WP_WPVBB_BlessingBuild:BuildBondBlessingDataList()
  self.BondBlessingDataList = {}
  local PlayerBondInfoList = self:GetPlayerBondInfo()
  for Index, C_WPBlessBond in pairs(self.C_WantedPosterBlessBond) do
    local BondID = C_WPBlessBond.ID
    local P_WPBlessBond = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WantedPosterBlessBondTable, BondID)
    local C_BondIcon = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_BondIconTable, BondID)
    local PlayerBondInfo = PlayerBondInfoList[BondID]
    self.BondBlessingDataList[Index] = {
      BondID = BondID,
      BondPoint = PlayerBondInfo and PlayerBondInfo.BondPoint or 0,
      BondLevel = PlayerBondInfo and PlayerBondInfo.BondLevel or 0,
      BondNameID = C_WPBlessBond.Name,
      BondDescList = C_WPBlessBond.Desc,
      BondType = P_WPBlessBond and P_WPBlessBond.BondType or nil,
      BondPointStages = P_WPBlessBond and P_WPBlessBond.Bond or nil,
      BondIconPath = C_BondIcon and C_BondIcon.IconPath or nil,
      BlessingIDList = self:GetBond2BlessingInfo(BondID),
      BlessingDataList = self:GetBond2BlessingData(BondID),
      BondStageAffixList = self:GetBondStageAffixList(BondID)
    }
    self.BondBlessingDataList[Index].BondColor = self:GetBondColor(self.BondBlessingDataList[Index].BondLevel)
  end
end

function s_WP_WPVBB_BlessingBuild:GetBondBlessingDataList(Index)
  return Index and self.BondBlessingDataList[Index] or self.BondBlessingDataList
end

function s_WP_WPVBB_BlessingBuild:GetPlayerBlessingDataList()
  local PlayerBlessingDataList = {}
  local PlayerBlessingIDList = self:GetPlayerBlessingInfo()
  for Index, BlessingID in pairs(PlayerBlessingIDList) do
    local BlessingInfo = self:GetBlessInfo(BlessingID)
    BlessingInfo.BGPath = self:GetBlessingBGPath(BlessingInfo.BlessType)
    PlayerBlessingDataList[Index] = BlessingInfo
  end
  return {BlessingDataList = PlayerBlessingDataList}
end

function s_WP_WPVBB_BlessingBuild:SetBondTabSelectedState(BondTabIndex)
  self.PrevSelectedBondTabIndex = self.CurrSelectedBondTabIndex
  self.CurrSelectedBondTabIndex = BondTabIndex
end

function s_WP_WPVBB_BlessingBuild:GetBondTabSelectedState()
  return self.PrevSelectedBondTabIndex, self.CurrSelectedBondTabIndex
end

function s_WP_WPVBB_BlessingBuild:GetCurrSelectedBondBlessingData()
  if not self.CurrSelectedBondTabIndex then
    return nil
  end
  if self.CurrSelectedBondTabIndex > 0 then
    return self:GetBondBlessingDataList(self.CurrSelectedBondTabIndex)
  else
    return self:GetPlayerBlessingDataList()
  end
end

function s_WP_WPVBB_BlessingBuild:GetPrevSelectedBondBlessingData()
  if not self.PrevSelectedBondTabIndex then
    return nil
  end
  if self.PrevSelectedBondTabIndex > 0 then
    return self:GetBondBlessingDataList(self.PrevSelectedBondTabIndex)
  else
    return self:GetPlayerBlessingDataList()
  end
end

function s_WP_WPVBB_BlessingBuild:GetBlessingBGPath(BlessingType)
  local BGPath = self.SubModuleConfig.BlessingBGPath[BlessingType] or "/Game/UI/Common/Atlas/Icon/WantedPoster/Shop_Bg/img_bg_shop_gold_grey.img_bg_shop_gold_grey"
  return BGPath
end

function s_WP_WPVBB_BlessingBuild:GetBondColor(Level)
  local LinearColor = UE.FLinearColor(1, 1, 1, 1)
  local ColorInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_WantedPosterQualityColorTable, Level) or {}
  local BondColor = ColorInfo.BondColor
  if BondColor then
    LinearColor = _SP.UIUtil.HexToFLinearColor(BondColor .. "FF")
  end
  return LinearColor
end

function s_WP_WPVBB_BlessingBuild:GetBlessingColor(Type)
  local LinearColor = UE.FLinearColor(1, 1, 1, 1)
  local Quality2ColorMap = {
    [_SP.DataManager.DataEnumTypeConfig.WantedPosterQualityType.Negative] = _SP.DataManager.DataEnumTypeConfig.WantedPosterQualityColor.Red,
    [_SP.DataManager.DataEnumTypeConfig.WantedPosterQualityType.Blue] = _SP.DataManager.DataEnumTypeConfig.WantedPosterQualityColor.Blue,
    [_SP.DataManager.DataEnumTypeConfig.WantedPosterQualityType.Purple] = _SP.DataManager.DataEnumTypeConfig.WantedPosterQualityColor.Purple,
    [_SP.DataManager.DataEnumTypeConfig.WantedPosterQualityType.Gold] = _SP.DataManager.DataEnumTypeConfig.WantedPosterQualityColor.Gold
  }
  local QualityColor = Quality2ColorMap[Type] or _SP.DataManager.DataEnumTypeConfig.WantedPosterQualityColor.White
  local ColorInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_WantedPosterQualityColorTable, QualityColor) or {}
  local BlessingColor = ColorInfo.Color
  if BlessingColor then
    LinearColor = _SP.UIUtil.HexToFLinearColor(BlessingColor .. "FF")
  end
  return LinearColor
end

function s_WP_WPVBB_BlessingBuild:GetBlessingBondBGPath(Type)
  local BondBGPath
  local Quality2ColorMap = {
    [_SP.DataManager.DataEnumTypeConfig.WantedPosterQualityType.Negative] = _SP.DataManager.DataEnumTypeConfig.WantedPosterQualityColor.Red,
    [_SP.DataManager.DataEnumTypeConfig.WantedPosterQualityType.Blue] = _SP.DataManager.DataEnumTypeConfig.WantedPosterQualityColor.Blue,
    [_SP.DataManager.DataEnumTypeConfig.WantedPosterQualityType.Purple] = _SP.DataManager.DataEnumTypeConfig.WantedPosterQualityColor.Purple,
    [_SP.DataManager.DataEnumTypeConfig.WantedPosterQualityType.Gold] = _SP.DataManager.DataEnumTypeConfig.WantedPosterQualityColor.Gold
  }
  local QualityColor = Quality2ColorMap[Type] or _SP.DataManager.DataEnumTypeConfig.WantedPosterQualityColor.White
  local ColorInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_WantedPosterQualityColorTable, QualityColor) or {}
  local BlessingColor = ColorInfo.BondBGPath
  if BlessingColor then
    BondBGPath = ColorInfo.BondBGPath
  end
  return BondBGPath
end

function s_WP_WPVBB_BlessingBuild:GetBondStageAffixList(BondID)
  local BondUIConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_WantedPosterBlessBondTable, BondID)
  if not BondUIConfig then
    _SP.Logger.LogWarn("Can not find BondID", tostring(BondID), "in C_WantedPosterBlessBondTable")
    return {}
  end
  local AffixInfo = BondUIConfig.AffixInfo or {}
  local BondStageAffixList = {}
  local BondDescConfigList = BondUIConfig.Desc or {}
  for Stage, Affix in pairs(AffixInfo) do
    local BondStageAffixMap = {}
    local AffixList = _SP.SPUtil.split(tostring(Affix), ",")
    local BondDescConfig = BondDescConfigList[Stage]
    local BondStageDescList = _SP.SPUtil.split(BondDescConfig, ",")
    for index, Affix in pairs(AffixList) do
      local TempAffix = tonumber(Affix)
      if TempAffix and 0 ~= TempAffix then
        if BondStageDescList[index] then
          local TransText = _SP.MultiLanguageManager:GetLanguageTransData(tonumber(BondStageDescList[index]))
          if string.match(TransText, "<hyperlink(.-)>(.-)</>") then
            BondStageAffixMap[#BondStageAffixMap + 1] = TempAffix
          end
        else
          BondStageAffixMap[#BondStageAffixMap + 1] = TempAffix
        end
      end
    end
    BondStageAffixList[Stage] = BondStageAffixMap
  end
  return BondStageAffixList
end

return s_WP_WPVBB_BlessingBuild
