local SM_WP_WantedPosterUIDispatcher = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase)
SM_WP_WantedPosterUIDispatcher.SubModuleConfig = _SP.MakeClass("Module/MainModule_WantedPoster/SM_WP_WantedPosterUIDispatcher/SMC_WP_WantedPosterUIDispatcher"):New()
SM_WP_WantedPosterUIDispatcher.SystemListConfig = _SP.MakeClass("Module/MainModule_WantedPoster/SM_WP_WantedPosterUIDispatcher/SL_WP_WantedPosterUIDispatcher"):New()

function SM_WP_WantedPosterUIDispatcher:OnInitialize(MainModuleConfig)
  self.MainSystem = self:GetSubModuleSystem("Main")
  self.Delegate_RewardTypeOpen = _SP.DeclarationUtil.LuaMultiCastDelegate()
end

function SM_WP_WantedPosterUIDispatcher:OnUnInitialize()
end

function SM_WP_WantedPosterUIDispatcher:NeedAutoTickSystem()
  return true
end

function SM_WP_WantedPosterUIDispatcher:RegisterRewardTypeOpen(LuaObject, Callback)
  return self.Delegate_RewardTypeOpen:Register(LuaObject, Callback)
end

function SM_WP_WantedPosterUIDispatcher:UnRegisterRewardTypeOpen(BindID)
  self.Delegate_RewardTypeOpen:UnRegister(BindID)
end

function SM_WP_WantedPosterUIDispatcher:OnRewardOpen(RewardType)
  self.Delegate_RewardTypeOpen:Broadcast(RewardType)
end

function SM_WP_WantedPosterUIDispatcher:GetBondInfoListByBlessID(BlessID)
  if not BlessID then
    return nil
  end
  local BlessConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WantedPosterBlessTable, BlessID)
  if BlessConfig and BlessConfig.Bond then
    local BondInfoList = {}
    local BondList = BlessConfig.Bond
    for _, BondLine in pairs(BondList) do
      local Array = _SP.SPUtil.split(tostring(BondLine), "=")
      local BondInfo = {}
      BondInfo.ID = tonumber(Array[1]) or 1
      BondInfo.BondPoint = tonumber(Array[2]) or 1
      BondInfoList[#BondInfoList + 1] = BondInfo
    end
    return BondInfoList
  else
    _SP.Logger.LogWarn(" SM_WP_WantedPosterUIDispatcher:GetBondInfoListByBlessID - Can not find BlessID", tostring(BlessID), "in P_WantedPosterBlessTable")
  end
  return nil
end

function SM_WP_WantedPosterUIDispatcher:GetBondIconPathListByBlessID(BlessID)
  local BondIconPathList = {}
  local BondIDList = {}
  local BondInfoList = self:GetBondInfoListByBlessID(BlessID)
  if BondInfoList then
    for _, BondInfo in pairs(BondInfoList) do
      BondIDList[#BondIDList + 1] = BondInfo.ID
    end
  end
  local MainBondID = BondIDList[1]
  local SubBondID = BondIDList[2]
  if MainBondID then
    local IconConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_BondIconTable, MainBondID)
    if IconConfig and IconConfig.IconPath then
      BondIconPathList[#BondIconPathList + 1] = IconConfig.IconPath
    end
  end
  if SubBondID then
    local IconConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_BondIconTable, SubBondID)
    if IconConfig and IconConfig.IconPath then
      BondIconPathList[#BondIconPathList + 1] = IconConfig.IconPath
    end
  end
  return BondIconPathList
end

function SM_WP_WantedPosterUIDispatcher:GetBondStageByBondPoint(BondID, BondPoint)
  local BondConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WantedPosterBlessBondTable, BondID)
  if not BondConfig or not BondConfig.Bond then
    return 0
  end
  local BondStageList = BondConfig.Bond
  local BondStage
  for index, StagePoint in pairs(BondStageList) do
    if BondPoint == StagePoint then
      BondStage = index
      break
    elseif StagePoint < BondPoint then
      if not BondStage then
        BondStage = index
      elseif BondPoint - BondStageList[BondStage] > BondPoint - StagePoint then
        BondStage = index
      end
    end
  end
  return BondStage or 0
end

function SM_WP_WantedPosterUIDispatcher:GetBondStageDescList(BondID, BondStage)
  local BondUIConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_WantedPosterBlessBondTable, BondID)
  if not BondUIConfig or not BondUIConfig.Desc then
    _SP.Logger.LogWarn("SM_WP_WantedPosterUIDispatcher:GetBondLevelByBondPoint - Can not find BondID", tostring(BondID), "in P_WantedPosterBlessBondTable")
    return {}
  end
  if not BondStage or BondStage < 1 then
    return {}
  end
  local CurBondStageDescConfig = BondUIConfig.Desc[BondStage]
  if not CurBondStageDescConfig then
    return {}
  end
  local BondStageDescList = {}
  local Array = _SP.SPUtil.split(tostring(CurBondStageDescConfig), ",")
  for Index, Desc in pairs(Array) do
    local DescText = _SP.MultiLanguageManager:GetLanguageTransData(tonumber(Desc))
    local DescValueKey = "DescValue" .. tostring(BondStage)
    if BondUIConfig[DescValueKey] and #BondUIConfig[DescValueKey] > 0 and BondUIConfig[DescValueKey][Index] then
      local ValueArray = _SP.SPUtil.split(tostring(BondUIConfig[DescValueKey][Index]), ",")
      if ValueArray and #ValueArray > 0 then
        DescText = _SP.LocalizeUtil.FormatText(DescText, table.unpack(ValueArray))
      end
    end
    BondStageDescList[#BondStageDescList + 1] = DescText
  end
  return BondStageDescList
end

function SM_WP_WantedPosterUIDispatcher:GetQualityColorByRewardName(RewardName, Quality)
  local LinearColor = UE.FLinearColor(1, 1, 1, 1)
  local CurWantedPosterQualityColor = self:GetQualityColorTypeByRewardName(RewardName, Quality)
  local WantedPosterQualityColorConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_WantedPosterQualityColorTable, CurWantedPosterQualityColor)
  if WantedPosterQualityColorConfig then
    if "Bond" == RewardName then
      if WantedPosterQualityColorConfig.BondColor then
        LinearColor = _SP.UIUtil.HexToFLinearColor(WantedPosterQualityColorConfig.BondColor .. "FF")
      end
    elseif WantedPosterQualityColorConfig.Color then
      LinearColor = _SP.UIUtil.HexToFLinearColor(WantedPosterQualityColorConfig.Color .. "FF")
    end
  end
  return LinearColor
end

function SM_WP_WantedPosterUIDispatcher:GetBondStageAffixList(BondID, BondStage)
  local BondUIConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_WantedPosterBlessBondTable, BondID)
  if not BondUIConfig then
    _SP.Logger.LogWarn("Can not find BondID", tostring(BondID), "in P_WantedPosterBlessBondTable")
    return {}
  end
  if not BondStage or BondStage < 1 or not BondUIConfig.AffixInfo then
    return {}
  end
  local CurBondStageAffixConfig = BondUIConfig.AffixInfo[BondStage]
  if not CurBondStageAffixConfig then
    return {}
  end
  local BondStageAffixList = {}
  local Array = _SP.SPUtil.split(tostring(CurBondStageAffixConfig), ",")
  local BondStageDescList = self:GetBondStageDescList(BondID, BondStage)
  for index, Affix in pairs(Array) do
    local TempAffix = tonumber(Affix)
    if TempAffix and 0 ~= TempAffix then
      if BondStageDescList[index] then
        local TransText = BondStageDescList[index]
        if string.match(TransText, "<hyperlink(.-)>(.-)</>") then
          BondStageAffixList[#BondStageAffixList + 1] = TempAffix
        end
      else
        BondStageAffixList[#BondStageAffixList + 1] = TempAffix
      end
    end
  end
  return BondStageAffixList
end

function SM_WP_WantedPosterUIDispatcher:GetQualityColorTypeByRewardName(RewardName, Quality)
  local CurWantedPosterQualityColor = _SP.DataManager.DataEnumTypeConfig.WantedPosterQualityColor.White
  if "Bless" == RewardName or "Relic" == RewardName then
    if Quality == _SP.DataManager.DataEnumTypeConfig.WantedPosterQualityType.Negative then
      CurWantedPosterQualityColor = _SP.DataManager.DataEnumTypeConfig.WantedPosterQualityColor.Red
    elseif Quality == _SP.DataManager.DataEnumTypeConfig.WantedPosterQualityType.Blue then
      CurWantedPosterQualityColor = _SP.DataManager.DataEnumTypeConfig.WantedPosterQualityColor.Blue
    elseif Quality == _SP.DataManager.DataEnumTypeConfig.WantedPosterQualityType.Purple then
      CurWantedPosterQualityColor = _SP.DataManager.DataEnumTypeConfig.WantedPosterQualityColor.Purple
    elseif Quality == _SP.DataManager.DataEnumTypeConfig.WantedPosterQualityType.Gold then
      CurWantedPosterQualityColor = _SP.DataManager.DataEnumTypeConfig.WantedPosterQualityColor.Gold
    end
  elseif "Creature" == RewardName then
    if Quality == _SP.DataManager.DataEnumTypeConfig.WantedPosterCreatureQualityType.White then
      CurWantedPosterQualityColor = _SP.DataManager.DataEnumTypeConfig.WantedPosterQualityColor.White
    elseif Quality == _SP.DataManager.DataEnumTypeConfig.WantedPosterCreatureQualityType.Green then
      CurWantedPosterQualityColor = _SP.DataManager.DataEnumTypeConfig.WantedPosterQualityColor.Green
    elseif Quality == _SP.DataManager.DataEnumTypeConfig.WantedPosterCreatureQualityType.Blue then
      CurWantedPosterQualityColor = _SP.DataManager.DataEnumTypeConfig.WantedPosterQualityColor.Blue
    elseif Quality == _SP.DataManager.DataEnumTypeConfig.WantedPosterCreatureQualityType.Purple then
      CurWantedPosterQualityColor = _SP.DataManager.DataEnumTypeConfig.WantedPosterQualityColor.Purple
    elseif Quality == _SP.DataManager.DataEnumTypeConfig.WantedPosterCreatureQualityType.Gold then
      CurWantedPosterQualityColor = _SP.DataManager.DataEnumTypeConfig.WantedPosterQualityColor.Gold
    end
  elseif "Bond" == RewardName then
    CurWantedPosterQualityColor = Quality
  end
  return CurWantedPosterQualityColor
end

function SM_WP_WantedPosterUIDispatcher:GetBgColorByRewardName(RewardName, Quality)
  local LinearColor = UE.FLinearColor(1, 1, 1, 1)
  local WantedPosterQualityColorType = self:GetQualityColorTypeByRewardName(RewardName, Quality)
  local WantedPosterQualityColorConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_WantedPosterQualityColorTable, WantedPosterQualityColorType)
  if WantedPosterQualityColorConfig and WantedPosterQualityColorConfig.BackgroundColor then
    LinearColor = _SP.UIUtil.HexToFLinearColor(WantedPosterQualityColorConfig.BackgroundColor .. "FF")
  end
  return LinearColor
end

function SM_WP_WantedPosterUIDispatcher:GetBondBGPathByRewardName(RewardName, Quality)
  local BondBGPath
  local WantedPosterQualityColorType = self:GetQualityColorTypeByRewardName(RewardName, Quality)
  local WantedPosterQualityColorConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_WantedPosterQualityColorTable, WantedPosterQualityColorType)
  if WantedPosterQualityColorConfig and WantedPosterQualityColorConfig.BondBGPath then
    BondBGPath = WantedPosterQualityColorConfig.BondBGPath
  end
  return BondBGPath
end

function SM_WP_WantedPosterUIDispatcher:OnEventEnd(EventID, bIsFinish)
  local MainSystem = self:GetSubModuleSystem("Main")
  if MainSystem then
    MainSystem:OnEventEnd(EventID, bIsFinish)
  end
end

function SM_WP_WantedPosterUIDispatcher:TrySettlement()
end

return SM_WP_WantedPosterUIDispatcher
