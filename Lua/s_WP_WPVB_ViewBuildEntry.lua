local s_WP_WPVB_ViewBuildEntry = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleSystemBase)

function s_WP_WPVB_ViewBuildEntry:OnConstruct(waitingList)
end

function s_WP_WPVB_ViewBuildEntry:OnInitialize(waitingList)
  self.SystemFunctionControllerModule = self:GetOtherSubModule("SystemFunctionController")
  self.SystemFunctionHandle = self.SystemFunctionControllerModule:RequestSystemFunctionHandle(_SP.SystemFunctionController.Config.SystemFunctionType.WantedPosterViewBuild)
  self.SystemFunctionHandle:RegisterOnSystemFunctionActive(self, self.OnViewBuildHandleActive)
  self.SystemFunctionHandle:RegisterOnSystemFunctionDeActive(self, self.OnViewBuildHandleDeActive)
  self.SwitcherHandle = nil
  self.StartUpArgs = {}
  self.SubPageList = self.SubModuleConfig.SubPageList
  self.TabSelectedIndex = -1
  self.RelicDataSubModule = self:GetOtherSubModule("Relic")
  self.BlessingModule = self:GetOtherSubModule("Blessing")
  self.BondBlessingDataList = {}
  self.C_WantedPosterBlessBond = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.C_WantedPosterBlessBondTable)
  self.P_WantedPosterBless = _SP.DataManager:GetTable(_SP.DataManager.DBConfig.TableType.P_WantedPosterBlessTable)
end

function s_WP_WPVB_ViewBuildEntry:OnInitializeNetworkData(waitingList)
end

function s_WP_WPVB_ViewBuildEntry:OnActive()
end

function s_WP_WPVB_ViewBuildEntry:OnClear(waitingList)
end

function s_WP_WPVB_ViewBuildEntry:OnUnInitialize()
  self.SystemFunctionHandle:UnRegisterOnSystemFunctionActive()
  self.SystemFunctionHandle:UnRegisterOnSystemFunctionDeActive()
  self.SystemFunctionHandle = nil
end

function s_WP_WPVB_ViewBuildEntry:OnViewBuildHandleActive(Params)
  self.SwitcherHandle = Params.SwitcherHandle
  self.StartUpArgs = {Page = 2}
  if Params.ActiveParams.OpenViewBuild then
    self.StartUpArgs = Params.ActiveParams.OpenViewBuild
  elseif Params.ActiveParams.WPViewBuildJump then
    self.StartUpArgs = {
      Page = Params.ActiveParams.WPViewBuildJump.IntArgs[1]
    }
  end
  self.ParentSubModule:SetBlessingUIShow(true)
end

function s_WP_WPVB_ViewBuildEntry:OnViewBuildHandleDeActive(Params)
  self.ParentSubModule:SetBlessingUIShow(false)
end

function s_WP_WPVB_ViewBuildEntry:GetSelectedTabIndex()
  return self.TabSelectedIndex
end

function s_WP_WPVB_ViewBuildEntry:SetSelectedTabIndex(Index)
  self.TabSelectedIndex = Index
end

function s_WP_WPVB_ViewBuildEntry:GetStartUpArgs()
  return self.StartUpArgs
end

function s_WP_WPVB_ViewBuildEntry:GetSubPageInfo(Index)
  return self.SubPageList and self.SubPageList[Index] or nil
end

function s_WP_WPVB_ViewBuildEntry:TryExitSystem()
  if self.SwitcherHandle ~= nil then
    self.SwitcherHandle:OnSystemExit()
    self.SwitcherHandle = nil
  end
end

function s_WP_WPVB_ViewBuildEntry:GetPlayerRelicIDList()
  local PlayerRelicInfo = {}
  if self.RelicDataSubModule then
    PlayerRelicInfo = self.RelicDataSubModule:GetRelicList()
  end
  table.sort(PlayerRelicInfo, function(a, b)
    local QualityA = a.Quality
    local QualityB = b.Quality
    if QualityA ~= QualityB then
      return QualityA > QualityB
    end
    return a.RelicID < b.RelicID
  end)
  return PlayerRelicInfo
end

function s_WP_WPVB_ViewBuildEntry:GetRelicInfo(RelicID)
  local RelicInfo = {}
  local C_RelicConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_WantedPosterRelic, RelicID)
  if C_RelicConfig then
    RelicInfo.NameID = C_RelicConfig.Name
    RelicInfo.IconPath = C_RelicConfig.IconPath
    local DescText = _SP.MultiLanguageManager:GetLanguageTransData(C_RelicConfig.Desc)
    local DescValue = C_RelicConfig.DescValue
    if DescValue and #DescValue > 0 then
      DescText = _SP.LocalizeUtil.FormatText(DescText, table.unpack(DescValue))
    end
    RelicInfo.DescText = DescText
  else
    return RelicInfo, false
  end
  local P_RelicConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WantedPosterRelicTable, RelicID)
  if P_RelicConfig then
    RelicInfo.Quality = P_RelicConfig.Quality
  else
    return RelicInfo, false
  end
  return RelicInfo, true
end

function s_WP_WPVB_ViewBuildEntry:GetPlayerBondInfo()
  return self.BlessingModule and self.BlessingModule:GetWPBondInfo() or {}
end

function s_WP_WPVB_ViewBuildEntry:GetBond2BlessingInfo(BondID)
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

function s_WP_WPVB_ViewBuildEntry:GetBlessingBGPath(BlessingType)
  local BGPath = self.SubModuleConfig.BlessingBGPath[BlessingType] or "/Game/UI/Common/Atlas/Icon/WantedPoster/Shop_Bg/img_bg_shop_gold_grey.img_bg_shop_gold_grey"
  return BGPath
end

function s_WP_WPVB_ViewBuildEntry:GetBond2BlessingData(BondID)
  local Bond2BlessingData = {}
  local Bond2BlessingIDList = self:GetBond2BlessingInfo(BondID)
  for Index, BlessingID in pairs(Bond2BlessingIDList) do
    local BlessingInfo = self:GetBlessInfo(BlessingID)
    BlessingInfo.BGPath = self:GetBlessingBGPath(BlessingInfo.BlessType)
    Bond2BlessingData[Index] = BlessingInfo
  end
  return Bond2BlessingData
end

function s_WP_WPVB_ViewBuildEntry:GetBondStageAffixList(BondID)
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

function s_WP_WPVB_ViewBuildEntry:GetBondColor(Level)
  local LinearColor = UE.FLinearColor(1, 1, 1, 1)
  local ColorInfo = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_WantedPosterQualityColorTable, Level) or {}
  local BondColor = ColorInfo.BondColor
  if BondColor then
    LinearColor = _SP.UIUtil.HexToFLinearColor(BondColor .. "FF")
  end
  return LinearColor
end

function s_WP_WPVB_ViewBuildEntry:BuildBondBlessingDataList()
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

function s_WP_WPVB_ViewBuildEntry:GetPlayerBlessingInfo()
  local playerBlessingInfo = {}
  if self.BlessingModule ~= nil then
    playerBlessingInfo = _SP.SPUtil.clone(self.BlessingModule:GetWPBlessInfo())
    return self:GetSortedBlessingIDs(playerBlessingInfo)
  end
  return playerBlessingInfo
end

function s_WP_WPVB_ViewBuildEntry:GetSortedBlessingIDs(BlessingIDs)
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

function s_WP_WPVB_ViewBuildEntry:GetBlessingBondBGPath(Type)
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

function s_WP_WPVB_ViewBuildEntry:GetBlessInfo(BlessID)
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
    BlessInfo.BondBGPath = self:GetBlessingBondBGPath(BlessConfig.BlessType)
  end
  BlessInfo.DescText = _SP.MultiLanguageManager:GetLanguageTransData(BlessInfo.DescID)
  if BlessInfo.DescValue and #BlessInfo.DescValue > 0 then
    BlessInfo.DescText = _SP.LocalizeUtil.FormatText(BlessInfo.DescText, table.unpack(BlessInfo.DescValue))
  end
  return BlessInfo
end

function s_WP_WPVB_ViewBuildEntry:GetPlayerBlessingDataList()
  local PlayerBlessingDataList = {}
  local PlayerBlessingIDList = self:GetPlayerBlessingInfo()
  for Index, BlessingID in pairs(PlayerBlessingIDList) do
    local BlessingInfo = self:GetBlessInfo(BlessingID)
    PlayerBlessingDataList[Index] = BlessingInfo
  end
  return {BlessingDataList = PlayerBlessingDataList}
end

function s_WP_WPVB_ViewBuildEntry:GetBondBlessingDataList(Index)
  return Index and self.BondBlessingDataList[Index] or self.BondBlessingDataList
end

return s_WP_WPVB_ViewBuildEntry
