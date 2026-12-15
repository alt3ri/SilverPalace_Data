local SM_WP_WantedPosterDetailDesc = _SP.MakeClass(_SP.CommonDefine.LuaFilePath.SubModuleBase_UI)
SM_WP_WantedPosterDetailDesc.SubModuleConfig = _SP.MakeClass("Module/MainModule_WantedPoster/SM_WP_WantedPosterDetailDesc/SMC_WP_WantedPosterDetailDesc"):New()
SM_WP_WantedPosterDetailDesc.SystemListConfig = _SP.MakeClass("Module/MainModule_WantedPoster/SM_WP_WantedPosterDetailDesc/SL_WP_WantedPosterDetailDesc"):New()

function SM_WP_WantedPosterDetailDesc:OnInitialize(MainModuleConfig)
end

function SM_WP_WantedPosterDetailDesc:OnUnInitialize()
end

function SM_WP_WantedPosterDetailDesc:Exit()
  local MainSystem = self:GetSubModuleSystem("Main")
  if MainSystem then
    MainSystem:Exit()
  end
end

function SM_WP_WantedPosterDetailDesc:GetBondStageByBondPoint(BondID, BondPoint)
  local BondConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.P_WantedPosterBlessBondTable, BondID)
  if not BondConfig or not BondConfig.Bond then
    _SP.Logger.Log(" Can not find BondID", tostring(BondID), "in P_WantedPosterBlessBondTable")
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

function SM_WP_WantedPosterDetailDesc:GetBondStageDescList(BondID, BondStage)
  local BondUIConfig = _SP.DataManager:GetTableRowByID(_SP.DataManager.DBConfig.TableType.C_WantedPosterBlessBondTable, BondID)
  if not BondUIConfig or not BondUIConfig.Desc then
    _SP.Logger.LogWarn("Can not find BondID", tostring(BondID), "in P_WantedPosterBlessBondTable")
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

function SM_WP_WantedPosterDetailDesc:GetQualityColorByRewardName(RewardName, Quality)
  local LinearColor = UE.FLinearColor(1, 1, 1, 1)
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

function SM_WP_WantedPosterDetailDesc:GetBondStageAffixList(BondID, BondStage)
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
        local TransText = _SP.MultiLanguageManager:GetLanguageTransData(BondStageDescList[index])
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

return SM_WP_WantedPosterDetailDesc
